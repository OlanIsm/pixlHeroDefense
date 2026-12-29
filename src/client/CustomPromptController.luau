--!strict

-- Custom ProximityPrompt UI (1:1 Sleek Translucent Dark Pill + Crisp White-Bordered Black Key Square!)
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local CustomPromptController = {}

local localPlayer = Players.LocalPlayer
local promptContainer: ScreenGui? = nil
local activePrompts: { [ProximityPrompt]: { Gui: BillboardGui, Cleanup: () -> () } } = {}
local promptFilterFn: ((ProximityPrompt) -> boolean)? = nil

local function getContainer(): ScreenGui
	if promptContainer and promptContainer.Parent then
		return promptContainer
	end
	local pg = localPlayer:WaitForChild("PlayerGui")
	local existing = pg:FindFirstChild("CustomProximityPrompts")
	if existing and existing:IsA("ScreenGui") then
		promptContainer = existing
		return existing
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "CustomProximityPrompts"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 15
	sg.Parent = pg
	promptContainer = sg
	return sg
end

local function formatKeyLabel(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType): string
	if inputType == Enum.ProximityPromptInputType.Touch then
		return "TAP"
	elseif inputType == Enum.ProximityPromptInputType.Gamepad then
		local raw = prompt.GamepadKeyCode.Name
		raw = string.gsub(raw, "^Button", "")
		return raw
	else
		local name = prompt.KeyboardKeyCode.Name
		local shortMap: { [string]: string } = {
			One = "1", Two = "2", Three = "3", Four = "4", Five = "5",
			Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
			Space = "SPC", Return = "ENT", LeftShift = "SHF",
		}
		return shortMap[name] or name
	end
end

local function createPromptGui(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType)
	-- Clean up any existing GUI for this prompt first
	if activePrompts[prompt] then
		activePrompts[prompt].Cleanup()
		activePrompts[prompt] = nil
	end

	local adornee = prompt.Parent
	if not adornee then return end

	local bb = Instance.new("BillboardGui")
	bb.Name = "CustomPrompt_" .. prompt.Name
	bb.Adornee = adornee :: any
	bb.AlwaysOnTop = true
	bb.Active = true
	bb.ResetOnSpawn = false
	bb.Size = UDim2.fromOffset(320, 66)
	bb.StudsOffset = Vector3.new(0, 1.2, 0)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 0.4, 0)
	bb.MaxDistance = math.max(24, prompt.MaxActivationDistance + 18)
	bb.Parent = getContainer()

	-- Center wrapper so pill hugs its exact content width!
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.fromScale(1, 1)
	wrap.BackgroundTransparency = 1
	wrap.Parent = bb

	local wrapLayout = Instance.new("UIListLayout")
	wrapLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	wrapLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	wrapLayout.Parent = wrap

	-- Sleek translucent dark rounded pill (1:1 reference!)
	local pill = Instance.new("TextButton")
	pill.Name = "PromptPill"
	pill.AutomaticSize = Enum.AutomaticSize.X
	pill.Size = UDim2.fromOffset(0, 56)
	pill.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
	pill.BackgroundTransparency = 0.34
	pill.BorderSizePixel = 0
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.ClipsDescendants = true
	pill.Parent = wrap

	local pillCorner = Instance.new("UICorner")
	pillCorner.CornerRadius = UDim.new(0, 14)
	pillCorner.Parent = pill

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Color = Color3.fromRGB(10, 12, 18)
	pillStroke.Thickness = 2
	pillStroke.Transparency = 0.25
	pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pillStroke.Parent = pill

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.78
	uiScale.Parent = pill

	-- Optional Hold Progress Fill (smooth sweep when HoldDuration > 0)
	local holdFill = Instance.new("Frame")
	holdFill.Name = "HoldFill"
	holdFill.Size = UDim2.fromScale(0, 1)
	holdFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	holdFill.BackgroundTransparency = 0.80
	holdFill.BorderSizePixel = 0
	holdFill.ZIndex = 1
	holdFill.Parent = pill

	-- Content row inside pill
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.AutomaticSize = Enum.AutomaticSize.X
	content.Size = UDim2.fromOffset(0, 56)
	content.BackgroundTransparency = 1
	content.ZIndex = 2
	content.Parent = pill

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 18)
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = content

	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Left
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.Padding = UDim.new(0, 13)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = content

	-- Crisp Black Rounded Key Square with Bright White Outline!
	local keyBox = Instance.new("Frame")
	keyBox.Name = "KeyBox"
	keyBox.Size = UDim2.fromOffset(38, 38)
	keyBox.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
	keyBox.BackgroundTransparency = 0.04
	keyBox.BorderSizePixel = 0
	keyBox.LayoutOrder = 1
	keyBox.ZIndex = 3
	keyBox.Parent = content

	local keyCorner = Instance.new("UICorner")
	keyCorner.CornerRadius = UDim.new(0, 9)
	keyCorner.Parent = keyBox

	local keyStroke = Instance.new("UIStroke")
	keyStroke.Color = Color3.fromRGB(255, 255, 255)
	keyStroke.Thickness = 2.6
	keyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	keyStroke.Parent = keyBox

	local keyLbl = Instance.new("TextLabel")
	keyLbl.Name = "KeyText"
	keyLbl.Size = UDim2.fromScale(1, 1)
	keyLbl.BackgroundTransparency = 1
	keyLbl.FontFace = Constants.GAME_FONT
	keyLbl.Text = formatKeyLabel(prompt, inputType)
	keyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	keyLbl.TextSize = if #keyLbl.Text > 2 then 14 else 21
	keyLbl.ZIndex = 4
	keyLbl.Parent = keyBox

	-- Bold White Action Text
	local actionLbl = Instance.new("TextLabel")
	actionLbl.Name = "ActionText"
	actionLbl.AutomaticSize = Enum.AutomaticSize.X
	actionLbl.Size = UDim2.fromOffset(0, 38)
	actionLbl.BackgroundTransparency = 1
	actionLbl.FontFace = Constants.GAME_FONT
	actionLbl.Text = if prompt.ActionText ~= "" then prompt.ActionText else "Interact"
	actionLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	actionLbl.TextSize = 25
	actionLbl.TextXAlignment = Enum.TextXAlignment.Left
	actionLbl.LayoutOrder = 2
	actionLbl.ZIndex = 3
	actionLbl.Parent = content

	local actionStroke = Instance.new("UIStroke")
	actionStroke.Color = Color3.fromRGB(10, 12, 16)
	actionStroke.Thickness = 2.0
	actionStroke.Transparency = 0.25
	actionStroke.Parent = actionLbl

	-- Pop-in spring tween!
	TweenService:Create(uiScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1.0,
	}):Play()

	local conns: { RBXScriptConnection } = {}
	local holdTween: Tween? = nil

	-- Keep text synced if script dynamically updates prompt.ActionText!
	table.insert(conns, prompt:GetPropertyChangedSignal("ActionText"):Connect(function()
		actionLbl.Text = if prompt.ActionText ~= "" then prompt.ActionText else "Interact"
	end))

	-- Mobile / Click-to-Interact support!
	local holdingViaBtn = false
	table.insert(conns, pill.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			holdingViaBtn = true
			prompt:InputHoldBegin()
		end
	end))
	table.insert(conns, pill.InputEnded:Connect(function(inp)
		if holdingViaBtn and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			holdingViaBtn = false
			prompt:InputHoldEnd()
		end
	end))

	table.insert(conns, prompt.PromptButtonHoldBegan:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = 0.94,
		}):Play()
		if prompt.HoldDuration > 0 then
			holdFill.Size = UDim2.fromScale(0, 1)
			holdTween = TweenService:Create(holdFill, TweenInfo.new(prompt.HoldDuration, Enum.EasingStyle.Linear), {
				Size = UDim2.fromScale(1, 1),
			})
			holdTween:Play()
		end
	end))

	table.insert(conns, prompt.PromptButtonHoldEnded:Connect(function()
		if holdTween then
			holdTween:Cancel()
			holdTween = nil
		end
		holdFill.Size = UDim2.fromScale(0, 1)
		TweenService:Create(uiScale, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = 1.0,
		}):Play()
	end))

	table.insert(conns, prompt.Triggered:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = 1.08,
		}):Play()
		task.delay(0.09, function()
			if uiScale.Parent then
				TweenService:Create(uiScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Scale = 1.0,
				}):Play()
			end
		end)
	end))

	local cleaned = false
	local function cleanup()
		if cleaned then return end
		cleaned = true
		for _, c in ipairs(conns) do
			c:Disconnect()
		end
		table.clear(conns)
		if holdTween then
			holdTween:Cancel()
			holdTween = nil
		end
		if bb.Parent then
			local outTw = TweenService:Create(uiScale, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Scale = 0.72,
			})
			outTw:Play()
			task.delay(0.12, function()
				if bb.Parent then
					bb:Destroy()
				end
			end)
		end
	end

	activePrompts[prompt] = {
		Gui = bb,
		Cleanup = cleanup,
	}
end

local function adoptPrompt(inst: Instance)
	if inst:IsA("ProximityPrompt") then
		inst.Style = Enum.ProximityPromptStyle.Custom
	end
end

function CustomPromptController.Start(isPromptAllowed: ((ProximityPrompt) -> boolean)?)
	promptFilterFn = isPromptAllowed

	-- Adopt every existing & future ProximityPrompt in Workspace so ALL use our sleek custom pill!
	for _, d in ipairs(Workspace:GetDescendants()) do
		adoptPrompt(d)
	end
	Workspace.DescendantAdded:Connect(adoptPrompt)

	ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt, inputType: Enum.ProximityPromptInputType)
		if promptFilterFn and not promptFilterFn(prompt) then
			return -- Blocked during guided tutorial step!
		end
		if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
			prompt.Style = Enum.ProximityPromptStyle.Custom
		end
		local resolvedType = inputType
		if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
			resolvedType = Enum.ProximityPromptInputType.Touch
		end
		createPromptGui(prompt, resolvedType)
	end)

	ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
		local entry = activePrompts[prompt]
		if entry then
			activePrompts[prompt] = nil
			entry.Cleanup()
		end
	end)
end

return CustomPromptController
