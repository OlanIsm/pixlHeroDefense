--!strict

-- Mandatory New-Player Guided Tutorial:
-- * Clean Text-Only Green Classic-Stud Floating Box (NO character portrait, NO Skip, ZERO overlap!)
-- * Marching Glowing Dashed 3D Light Path + Sharp Arrowhead (BulkMoveTo @30Hz)
-- * Bouncing 3D Target Arrow + 2D Hotbar Slot 2 Pointer Arrow
-- * Strict Step-by-Step Interaction Guard so new players can never get lost or soft-locked!
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))
local IntroCutsceneController = require(script.Parent:WaitForChild("IntroCutsceneController"))

local TutorialController = {}

local localPlayer = Players.LocalPlayer

-- Exact circular-peg Classic Roblox Stud Texture used on Equip Best / Base buttons!
local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local DOWN_ARROW_ICON = "rbxassetid://17368169201" -- DevJoob Down Arrow icon

type TutorialCallbacks = {
	GetHotbarSlotButton: (slotIdx: number) -> TextButton?,
	SetHudLockState: (isActive: boolean, showHotbar: boolean) -> (),
	SetBoardsVisible: (visible: boolean, animateReveal: boolean?) -> (),
	OpenRewards: () -> (),
	OnComplete: () -> (),
}

local callbacksRef: TutorialCallbacks? = nil
local tutorialGui: ScreenGui? = nil
local active = false
local introPending = false
local completed = false
local currentStep = 0 -- 1=Roll Lever, 2=Buy Hero, 3=Equip&Place(U-Turn), 4=ClaimCoins, 5=UpgradeCoins, 6=Done
local hasPulledLever = false
local hasClaimedCoins = false
local currentActiveSlot: number? = nil
local lastProfile: any = nil
local lastSubMessage = ""
local typeSeqId = 0

-- UI elements
local chatWrap: Frame? = nil
local chatScale: UIScale? = nil
local stepBadgeLbl: TextLabel? = nil
local bodyLbl: TextLabel? = nil
local guiArrowWrap: Frame? = nil

-- 3D Marching Dashed Light Path + Arrowhead + Bouncing 3D Target Arrow
local MAX_DASHES = 10
local pathFolder: Folder? = nil
local dashParts: { Part } = {}
local headWingL: Part? = nil
local headWingR: Part? = nil
local targetAnchorPart: Part? = nil
local worldArrowGui: BillboardGui? = nil
local bulkParts: { BasePart } = {}
local bulkCFrames: { CFrame } = {}
local renderConn: RBXScriptConnection? = nil

local function getMyPlot(): Folder?
	local pid = localPlayer:GetAttribute("AssignedPlotId")
	if type(pid) ~= "number" then return nil end
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local pf = if plots then plots:FindFirstChild("Plot_" .. tostring(pid)) else nil
	return if pf and pf:IsA("Folder") then pf else nil
end

local function hasCoinUpgrade(profile: any): boolean
	if type(profile) ~= "table" then return false end
	return (profile.CoinLevel or 1) > 1
end

-- Find the TowerPad inside the U-Turn closest to the Enemy Portal (PlateIndex 1 on every plot!)
local function findClosestPortalPad(plot: Folder): (BasePart?, number?)
	local arena = plot:FindFirstChild("TDArena")
	local pads = if arena then arena:FindFirstChild("TowerPads") else nil
	if not pads then return nil, nil end

	local portal = arena:FindFirstChild("EnemyPortal")
	local portalPos = if portal and portal:IsA("Model") then portal:GetPivot().Position else nil

	local occupied: { [number]: boolean } = {}
	if lastProfile and type(lastProfile.PlacedUnits) == "table" then
		for _, pe in ipairs(lastProfile.PlacedUnits) do
			if type(pe.PlateIndex) == "number" then
				occupied[pe.PlateIndex] = true
			end
		end
	end

	local bestCore: BasePart? = nil
	local bestIdx: number? = nil
	local bestDist = math.huge
	for _, pad in ipairs(pads:GetChildren()) do
		local idx = pad:GetAttribute("PlateIndex")
		if type(idx) == "number" and not occupied[idx] then
			local core = pad:FindFirstChild("PadCore")
			if core and core:IsA("BasePart") then
				local d = if portalPos then (core.Position - portalPos).Magnitude else idx
				if d < bestDist then
					bestDist = d
					bestCore = core
					bestIdx = idx
				end
			end
		end
	end
	return bestCore, bestIdx
end

local function applyTutorialGates(animateBoardsReveal: boolean?)
	if not callbacksRef then return end
	if completed then
		callbacksRef.SetHudLockState(false, true)
		callbacksRef.SetBoardsVisible(true, false)
	elseif introPending or active then
		local showHotbar = active and (currentStep >= 3)
		local showBoards = active and (currentStep >= 5)
		callbacksRef.SetHudLockState(true, showHotbar)
		callbacksRef.SetBoardsVisible(showBoards, animateBoardsReveal == true)
	end
end

-- Strict Interaction Guards (queried by CustomPromptController, HotbarController & PlotBoardController!)
function TutorialController.IsActive(): boolean
	return (active or introPending) and not completed
end

function TutorialController.IsHotbarAllowed(): boolean
	if completed then return true end
	if introPending then return false end
	if not active then return true end
	return currentStep >= 3
end

function TutorialController.IsBackpackAllowed(): boolean
	if completed then return true end
	if active or introPending then return false end
	return true
end

function TutorialController.GetAllowedPlateIndex(): number?
	if completed or not active then return nil end
	if currentStep == 3 then
		local plot = getMyPlot()
		if plot then
			local _, idx = findClosestPortalPad(plot)
			return idx or 1
		end
		return 1
	end
	return nil
end

function TutorialController.IsUpgradeAllowed(kind: string?): boolean
	if completed then return true end
	if introPending then return false end
	if not active then return true end
	if currentStep < 5 then return false end
	if kind ~= nil then
		return kind == "Coins" -- Strictly require Coin Generation upgrade on Step 5!
	end
	return true
end

function TutorialController.IsPromptAllowed(prompt: ProximityPrompt): boolean
	if completed then return true end
	if introPending or IntroCutsceneController.IsPlaying() then return false end
	if not active then return true end
	local myPlot = getMyPlot()
	if not myPlot or not prompt:IsDescendantOf(myPlot) then
		return false -- Keep focus strictly on player's own plot during onboarding!
	end
	if currentStep == 1 then
		return (not hasPulledLever) and prompt.Name == "PullLeverPrompt"
	elseif currentStep == 2 then
		return prompt.Name == "ClaimHeroPrompt"
	elseif currentStep == 3 then
		if prompt.Name ~= "PlacePlatePrompt" then return false end
		local forcedIdx = TutorialController.GetAllowedPlateIndex()
		local pIdx = prompt:GetAttribute("PlateIndex")
		return forcedIdx == nil or pIdx == forcedIdx
	end
	-- Steps 4 & 5 use CoinCollector step-on & Blue Upgrade Board Coin Generation!
	return false
end

local function addClassicStudOverlay(parent: GuiObject, alpha: number?)
	local img = Instance.new("ImageLabel")
	img.Name = "StudOverlay"
	img.Size = UDim2.fromScale(1, 1)
	img.BackgroundTransparency = 1
	img.Image = STUD_UI_TEX
	img.ImageColor3 = Color3.fromRGB(0, 0, 0)
	img.ImageTransparency = alpha or 0.80
	img.ScaleType = Enum.ScaleType.Tile
	img.TileSize = UDim2.fromOffset(22, 22)
	img.ZIndex = parent.ZIndex
	img.Parent = parent
end

local function destroy3DGuide()
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	if pathFolder then pathFolder:Destroy(); pathFolder = nil end
	table.clear(dashParts)
	headWingL = nil
	headWingR = nil
	targetAnchorPart = nil
	worldArrowGui = nil
end

local function makeGlowBar(parent: Instance, name: string, size: Vector3, col: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = col
	p.Transparency = 0.12
	p.Size = size
	p.CFrame = CFrame.new(0, -500, 0)
	p.Parent = parent
	return p
end

local function ensure3DGuide()
	if pathFolder and pathFolder.Parent then return end

	local folder = Instance.new("Folder")
	folder.Name = "TutorialDashedPathFX"
	folder.Parent = Workspace
	pathFolder = folder

	table.clear(dashParts)
	for i = 1, MAX_DASHES do
		local bar = makeGlowBar(folder, "Dash_" .. tostring(i), Vector3.new(0.46, 0.14, 2.3), Color3.fromRGB(255, 240, 118))
		table.insert(dashParts, bar)
	end

	-- Sharp glowing 3D chevron Arrowhead at the front of the dashed path!
	headWingL = makeGlowBar(folder, "ArrowWingL", Vector3.new(0.46, 0.16, 1.85), Color3.fromRGB(255, 224, 64))
	headWingR = makeGlowBar(folder, "ArrowWingR", Vector3.new(0.46, 0.16, 1.85), Color3.fromRGB(255, 224, 64))

	local anchor = Instance.new("Part")
	anchor.Name = "TutorialGuideTarget"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = Vector3.new(0, -500, 0)
	anchor.Parent = folder
	targetAnchorPart = anchor

	-- Crisp bouncing golden 3D arrow above the target object!
	local bb = Instance.new("BillboardGui")
	bb.Name = "TutorialWorldArrow"
	bb.Adornee = anchor
	bb.AlwaysOnTop = true
	bb.Size = UDim2.fromScale(4.2, 4.2)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 5.4, 0)
	bb.MaxDistance = 260
	bb.Parent = anchor
	worldArrowGui = bb

	local img = Instance.new("ImageLabel")
	img.Name = "Arrow"
	img.Size = UDim2.fromScale(1, 1)
	img.BackgroundTransparency = 1
	img.Image = DOWN_ARROW_ICON
	img.ImageColor3 = Color3.fromRGB(255, 255, 255)
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = bb
end

local function hideDashedPath()
	local off = CFrame.new(0, -500, 0)
	table.clear(bulkParts)
	table.clear(bulkCFrames)
	for _, d in ipairs(dashParts) do
		table.insert(bulkParts, d)
		table.insert(bulkCFrames, off)
	end
	if headWingL then
		table.insert(bulkParts, headWingL)
		table.insert(bulkCFrames, off)
	end
	if headWingR then
		table.insert(bulkParts, headWingR)
		table.insert(bulkCFrames, off)
	end
	if #bulkParts > 0 then
		Workspace:BulkMoveTo(bulkParts, bulkCFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function updateDashedPath(fromPos: Vector3, toPos: Vector3, t: number)
	local flatFrom = Vector3.new(fromPos.X, fromPos.Y, fromPos.Z)
	local flatTo = Vector3.new(toPos.X, math.max(41.2, toPos.Y), toPos.Z)
	local diff = flatTo - flatFrom
	local dist = diff.Magnitude
	if dist < 5.5 then
		hideDashedPath()
		return
	end

	local dir = diff.Unit
	local lookCF = CFrame.lookAt(Vector3.zero, dir)
	local off = CFrame.new(0, -500, 0)

	-- Keep dashes crisp with steady ~4.2 stud spacing, gliding smoothly toward target!
	local startPad = 2.6
	local endPad = 2.8
	local usable = math.max(0, dist - startPad - endPad)
	local spacing = 4.2
	local march = (t * 7.5) % spacing -- Smooth forward marching motion!

	table.clear(bulkParts)
	table.clear(bulkCFrames)

	for i, d in ipairs(dashParts) do
		local along = startPad + ((i - 1) * spacing) + march
		table.insert(bulkParts, d)
		if along < dist - endPad - 0.8 then
			local pos = flatFrom + dir * along
			-- Slight elevation curve so dashes stay cleanly above ground & studs!
			local alpha = math.clamp(along / dist, 0, 1)
			local y = flatFrom.Y * (1 - alpha) + flatTo.Y * alpha + 0.35
			table.insert(bulkCFrames, CFrame.new(pos.X, y, pos.Z) * lookCF)
		else
			table.insert(bulkCFrames, off)
		end
	end

	-- Sharp glowing Arrowhead (`>`) right at the target end of the dashed line!
	local tipPos = flatFrom + dir * math.max(startPad + 1.0, dist - endPad)
	local tipAlpha = math.clamp((dist - endPad) / dist, 0, 1)
	local tipY = flatFrom.Y * (1 - tipAlpha) + flatTo.Y * tipAlpha + 0.38
	local tipCF = CFrame.new(tipPos.X, tipY, tipPos.Z) * lookCF
	if headWingL then
		table.insert(bulkParts, headWingL)
		table.insert(bulkCFrames, tipCF * CFrame.new(-0.56, 0, 0.56) * CFrame.Angles(0, math.rad(38), 0))
	end
	if headWingR then
		table.insert(bulkParts, headWingR)
		table.insert(bulkCFrames, tipCF * CFrame.new(0.56, 0, 0.56) * CFrame.Angles(0, math.rad(-38), 0))
	end

	Workspace:BulkMoveTo(bulkParts, bulkCFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function findStep3DTarget(): (Vector3?, number)
	local plot = getMyPlot()
	if not plot then return nil, 5.2 end

	if currentStep == 1 then
		-- Point DEAD-CENTER on the RED LEVER (`PullLeverPrompt` / `LeverKnob`)!
		local rm = plot:FindFirstChild("PlotRollMachine")
		if rm then
			local leverPrompt = rm:FindFirstChild("PullLeverPrompt", true)
			if leverPrompt and leverPrompt.Parent and leverPrompt.Parent:IsA("BasePart") then
				return leverPrompt.Parent.Position, 4.4
			end
			local knob = rm:FindFirstChild("LeverKnob", true)
			if knob and knob:IsA("BasePart") then
				return knob.Position, 4.4
			end
		end
	elseif currentStep == 2 then
		-- Point directly to the enabled ClaimHeroPrompt pedestal!
		local rm = plot:FindFirstChild("PlotRollMachine")
		if rm then
			for _, d in ipairs(rm:GetDescendants()) do
				if d:IsA("ProximityPrompt") and d.Name == "ClaimHeroPrompt" and d.Enabled then
					local host = d.Parent
					if host and host:IsA("BasePart") then
						return host.Position + Vector3.new(0, 1.5, 0), 5.8
					end
				end
			end
			-- Fallback while roll animation is still spinning: point to pedestal 5 center
			local slot5 = rm:FindFirstChild("RollSlot_5", true) or rm:FindFirstChild("PadOuter", true)
			if slot5 and slot5:IsA("BasePart") then
				return slot5.Position + Vector3.new(0, 1.5, 0), 5.8
			end
		end
	elseif currentStep == 3 then
		-- Strictly point to the Green Plate inside the U-Turn closest to the Enemy Portal!
		local core = findClosestPortalPad(plot)
		if core then
			return core.Position + Vector3.new(0, 1.0, 0), 5.4
		end
	elseif currentStep == 4 then
		-- Point to CoinCollector ClaimPad!
		local col = plot:FindFirstChild("CoinCollector")
		if col then
			local pad = col:FindFirstChild("CoinPileAnchor") or col:FindFirstChild("ClaimPad")
			if pad and pad:IsA("BasePart") then
				return pad.Position + Vector3.new(0, 1.4, 0), 6.2
			end
		end
	elseif currentStep == 5 then
		-- Guide player straight to the Blue Upgrade Board to upgrade Coin Generation!
		local coinCost = Constants.GetUpgradeCost("Coins", 1)
		local coins = if lastProfile then (lastProfile.Coins or 0) else 0
		if coins < coinCost then
			local col = plot:FindFirstChild("CoinCollector")
			if col then
				local pad = col:FindFirstChild("CoinPileAnchor") or col:FindFirstChild("ClaimPad")
				if pad and pad:IsA("BasePart") then
					return pad.Position + Vector3.new(0, 1.4, 0), 6.2
				end
			end
		end
		local st = plot:FindFirstChild("UpgradeStation_Blue")
		if st then
			local face = st:FindFirstChild("UpgradeBoardFace", true)
			if face and face:IsA("BasePart") then
				return face.Position, 7.2
			end
		end
	end

	return nil, 5.2
end

local function setDialogueText(stepLabel: string, message: string)
	if stepBadgeLbl then
		stepBadgeLbl.Text = stepLabel
	end
	if message == lastSubMessage then return end
	lastSubMessage = message

	if not bodyLbl then return end
	typeSeqId += 1
	local mySeq = typeSeqId
	bodyLbl.Text = ""
	task.spawn(function()
		local len = #message
		for i = 1, len do
			if typeSeqId ~= mySeq or not bodyLbl or not bodyLbl.Parent then return end
			bodyLbl.Text = string.sub(message, 1, i)
			if i % 2 == 0 then
				task.wait(0.013)
			end
		end
	end)
end

local function finishTutorial()
	if completed then return end
	completed = true
	active = false
	introPending = false
	destroy3DGuide()
	if guiArrowWrap then
		guiArrowWrap.Visible = false
	end

	-- Unlock all HUD menus & guarantee Upgrade Boards are fully visible!
	applyTutorialGates(false)

	if callbacksRef then
		callbacksRef.OnComplete()
	end

	SoundController.PlayUpgrade()

	-- Show celebratory completion message & wait for player to click anywhere to continue -> auto-open Rewards!
	if not tutorialGui or not tutorialGui.Parent then
		if callbacksRef then callbacksRef.OpenRewards() end
		return
	end

	if chatWrap and chatWrap.Parent then
		TweenService:Create(chatWrap, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 1, -110),
		}):Play()
	end
	if stepBadgeLbl and stepBadgeLbl.Parent and stepBadgeLbl.Parent:IsA("Frame") then
		stepBadgeLbl.Parent.Size = UDim2.fromOffset(172, 26)
	end
	setDialogueText("TUTORIAL COMPLETE!", "Tutorial Complete! Roll heroes, upgrade map and battle with friends!")

	-- Crisp pulsing "Click anywhere to continue" prompt tucked cleanly under the completion box!
	local continueHint = Instance.new("TextLabel")
	continueHint.Name = "ClickToContinueHint"
	continueHint.AnchorPoint = Vector2.new(0.5, 0)
	continueHint.Size = UDim2.new(1, 0, 0, 24)
	continueHint.Position = UDim2.new(0.5, 0, 1, 8)
	continueHint.BackgroundTransparency = 1
	continueHint.FontFace = Constants.GAME_FONT
	continueHint.Text = "Click anywhere to continue..."
	continueHint.TextColor3 = Color3.fromRGB(255, 244, 152)
	continueHint.TextSize = 18
	continueHint.ZIndex = 12
	continueHint.Parent = chatWrap
	local chStroke = Instance.new("UIStroke")
	chStroke.Color = Color3.fromRGB(12, 20, 14)
	chStroke.Thickness = 2.6
	chStroke.Parent = continueHint

	task.spawn(function()
		while continueHint.Parent do
			TweenService:Create(continueHint, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				TextTransparency = 0.42,
			}):Play()
			task.wait(0.55)
			if not continueHint.Parent then break end
			TweenService:Create(continueHint, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				TextTransparency = 0,
			}):Play()
			task.wait(0.55)
		end
	end)

	-- Full-screen transparent click catcher (activates after brief 0.35s guard so accidental click on Buy Upgrade doesn't auto-skip!)
	local clickCatcher = Instance.new("TextButton")
	clickCatcher.Name = "TutorialCompleteContinueBtn"
	clickCatcher.Size = UDim2.fromScale(1, 1)
	clickCatcher.BackgroundTransparency = 1
	clickCatcher.Text = ""
	clickCatcher.AutoButtonColor = false
	clickCatcher.Active = false
	clickCatcher.ZIndex = 30
	clickCatcher.Parent = tutorialGui

	task.delay(0.35, function()
		if clickCatcher.Parent then
			clickCatcher.Active = true
		end
	end)

	local dismissed = false
	clickCatcher.MouseButton1Click:Connect(function()
		if dismissed or not clickCatcher.Active then return end
		dismissed = true
		SoundController.PlayClick()
		clickCatcher:Destroy()

		if chatScale and chatScale.Parent then
			TweenService:Create(chatScale, TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Scale = 0.01,
			}):Play()
			task.delay(0.22, function()
				if tutorialGui then
					tutorialGui:Destroy()
					tutorialGui = nil
				end
				if callbacksRef then
					callbacksRef.OpenRewards()
				end
			end)
		else
			if tutorialGui then
				tutorialGui:Destroy()
				tutorialGui = nil
			end
			if callbacksRef then
				callbacksRef.OpenRewards()
			end
		end
	end)
end

local function buildTutorialGui()
	if tutorialGui and tutorialGui.Parent then return end
	local pg = localPlayer:WaitForChild("PlayerGui")

	local sg = Instance.new("ScreenGui")
	sg.Name = "TutorialStudGuide"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 18
	sg.Parent = pg
	tutorialGui = sg

	-- ============================================================
	-- CLEAN TEXT-ONLY LIGHT-GREEN CLASSIC-STUD FLOATING BOX
	-- Positioned neatly ABOVE the Navbar/Hotbar at bottom-center so it NEVER blocks center gameplay!
	-- ============================================================
	local wrap = Instance.new("Frame")
	wrap.Name = "StudGuideBox"
	wrap.AnchorPoint = Vector2.new(0.5, 1)
	wrap.Position = UDim2.new(0.5, 0, 1, -24)
	wrap.Size = UDim2.new(0.62, 0, 0, 74)
	wrap.BackgroundTransparency = 1
	wrap.Parent = sg
	chatWrap = wrap

	local szCon = Instance.new("UISizeConstraint")
	szCon.MinSize = Vector2.new(290, 64)
	szCon.MaxSize = Vector2.new(490, 80)
	szCon.Parent = wrap

	local sc = Instance.new("UIScale")
	sc.Scale = 0.01
	sc.Parent = wrap
	chatScale = sc

	-- Lighter fresh-green 3D stud shadow underneath
	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.fromScale(1, 1)
	shadow.Position = UDim2.fromOffset(0, 5)
	shadow.BackgroundColor3 = Color3.fromRGB(48, 146, 58)
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 1
	shadow.Parent = wrap
	local shC = Instance.new("UICorner"); shC.CornerRadius = UDim.new(0, 16); shC.Parent = shadow

	-- Brighter Fresh Light-Green Classic-Stud Floating Card!
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = Color3.fromRGB(118, 240, 126)
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.ZIndex = 2
	card.Parent = wrap
	local cC = Instance.new("UICorner"); cC.CornerRadius = UDim.new(0, 16); cC.Parent = card
	local cGrad = Instance.new("UIGradient")
	cGrad.Color = ColorSequence.new(Color3.fromRGB(146, 250, 152), Color3.fromRGB(84, 218, 96))
	cGrad.Rotation = 90
	cGrad.Parent = card
	local cStroke = Instance.new("UIStroke")
	cStroke.Color = Color3.fromRGB(14, 24, 16)
	cStroke.Thickness = 4
	cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	cStroke.Parent = card
	addClassicStudOverlay(card, 0.84)

	-- Clean centered Step Pill perched cleanly on top edge
	local stepPill = Instance.new("Frame")
	stepPill.AnchorPoint = Vector2.new(0.5, 0)
	stepPill.Size = UDim2.fromOffset(104, 24)
	stepPill.Position = UDim2.new(0.5, 0, 0, -12)
	stepPill.BackgroundColor3 = Color3.fromRGB(255, 210, 48)
	stepPill.BorderSizePixel = 0
	stepPill.ZIndex = 8
	stepPill.Parent = wrap
	local spC = Instance.new("UICorner"); spC.CornerRadius = UDim.new(0, 8); spC.Parent = stepPill
	local spS = Instance.new("UIStroke"); spS.Color = Color3.fromRGB(14, 24, 16); spS.Thickness = 3; spS.Parent = stepPill
	addClassicStudOverlay(stepPill, 0.80)

	local stLbl = Instance.new("TextLabel")
	stLbl.Size = UDim2.fromScale(1, 1)
	stLbl.BackgroundTransparency = 1
	stLbl.FontFace = Constants.GAME_FONT
	stLbl.Text = "STEP 1/5"
	stLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	stLbl.TextSize = 14
	stLbl.ZIndex = 9
	stLbl.Parent = stepPill
	local slS = Instance.new("UIStroke"); slS.Color = Color3.fromRGB(14, 24, 16); slS.Thickness = 2.4; slS.Parent = stLbl
	stepBadgeLbl = stLbl

	-- Strict Mandatory Tutorial: NO Skip Button (prevents skipping & sequence breaking!)
	-- Centered Crisp White Dialogue Text with Black Outline
	local bLbl = Instance.new("TextLabel")
	bLbl.Name = "DialogueText"
	bLbl.Position = UDim2.fromOffset(16, 14)
	bLbl.Size = UDim2.new(1, -32, 1, -20)
	bLbl.BackgroundTransparency = 1
	bLbl.FontFace = Constants.GAME_FONT
	bLbl.Text = ""
	bLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	bLbl.TextSize = 21
	bLbl.TextWrapped = true
	bLbl.TextXAlignment = Enum.TextXAlignment.Center
	bLbl.TextYAlignment = Enum.TextYAlignment.Center
	bLbl.ZIndex = 5
	bLbl.Parent = card
	local bS = Instance.new("UIStroke"); bS.Color = Color3.fromRGB(12, 22, 14); bS.Thickness = 2.8; bS.Parent = bLbl
	bodyLbl = bLbl

	-- ============================================================
	-- 2D BOUNCING GUI POINTER ARROW (Points right at Hotbar Slot 2!)
	-- ============================================================
	local aWrap = Instance.new("Frame")
	aWrap.Name = "GuiPointerArrow"
	aWrap.AnchorPoint = Vector2.new(0.5, 1)
	aWrap.Size = UDim2.fromOffset(116, 88)
	aWrap.BackgroundTransparency = 1
	aWrap.Visible = false
	aWrap.ZIndex = 25
	aWrap.Parent = sg
	guiArrowWrap = aWrap

	local aTag = Instance.new("TextLabel")
	aTag.Name = "PointerTag"
	aTag.Size = UDim2.new(1, 0, 0, 28)
	aTag.Position = UDim2.fromOffset(0, 0)
	aTag.BackgroundTransparency = 1
	aTag.FontFace = Constants.GAME_FONT
	aTag.Text = "PRESS [2]!"
	aTag.TextColor3 = Color3.fromRGB(255, 226, 62)
	aTag.TextSize = 20
	aTag.ZIndex = 26
	aTag.Parent = aWrap
	local atS = Instance.new("UIStroke"); atS.Color = Color3.fromRGB(14, 18, 28); atS.Thickness = 3.2; atS.Parent = aTag

	local aImg = Instance.new("ImageLabel")
	aImg.Name = "ArrowImg"
	aImg.AnchorPoint = Vector2.new(0.5, 1)
	aImg.Position = UDim2.new(0.5, 0, 1, 0)
	aImg.Size = UDim2.fromOffset(58, 58)
	aImg.BackgroundTransparency = 1
	aImg.Image = DOWN_ARROW_ICON
	aImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
	aImg.ScaleType = Enum.ScaleType.Fit
	aImg.ZIndex = 26
	aImg.Parent = aWrap

	TweenService:Create(sc, TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1.0,
	}):Play()
end

local lastGuideOffsetY = -24
local function repositionGuideBox()
	if not chatWrap or not chatWrap.Parent then return end
	local showHotbar = (currentStep >= 3)
	local showingSlot2Arrow = (currentStep == 3 and (currentActiveSlot == nil or currentActiveSlot <= 1))
	local targetY = if showingSlot2Arrow then -174 elseif showHotbar then -96 else -24
	if targetY ~= lastGuideOffsetY then
		lastGuideOffsetY = targetY
		TweenService:Create(chatWrap, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 1, targetY),
		}):Play()
	end
end

local function updateStepPresentation()
	if not active or completed then return end
	repositionGuideBox()

	if currentStep == 1 then
		setDialogueText("STEP 1/5", "Follow the arrow to the Red Lever and press [E] to roll your first Hero for FREE!")
	elseif currentStep == 2 then
		setDialogueText("STEP 2/5", "Walk up to your rolled Hero on the pedestal and press [E] to buy them!")
	elseif currentStep == 3 then
		local holdingHero = (currentActiveSlot ~= nil and currentActiveSlot > 1)
		if not holdingHero then
			setDialogueText("STEP 3/5", "Click Slot 2 (or press [2]) below to equip your Hero!")
		else
			setDialogueText("STEP 3/5", "Follow the arrow to the Green Plate inside the U-Turn near the Portal and press [E]!")
		end
	elseif currentStep == 4 then
		setDialogueText("STEP 4/5", "Your Hero is battling! Step onto the Coin Collector pad to collect your Coins!")
	elseif currentStep == 5 then
		local coinCost = Constants.GetUpgradeCost("Coins", 1)
		local coins = if lastProfile then (lastProfile.Coins or 0) else 0
		if coins >= coinCost then
			setDialogueText("STEP 5/5", "The Upgrade Board appeared! Click Coin Generation on the Blue Board to upgrade!")
		else
			setDialogueText("STEP 5/5", string.format("Collect %s Coins, then upgrade Coin Generation on the Blue Upgrade Board!", Constants.FormatNumber(coinCost)))
		end
	end
end

local function evaluateProgress()
	if not active or completed or not lastProfile then return end
	local invCount = if type(lastProfile.InventoryUnits) == "table" then #lastProfile.InventoryUnits else 0
	local placedCount = if type(lastProfile.PlacedUnits) == "table" then #lastProfile.PlacedUnits else 0
	local upgradedCoins = hasCoinUpgrade(lastProfile)

	local nextStep = currentStep
	if upgradedCoins and placedCount >= 1 then
		nextStep = 6
	elseif currentStep == 1 then
		if placedCount >= 1 then
			nextStep = 4
		elseif invCount >= 1 then
			nextStep = 3
		elseif hasPulledLever then
			nextStep = 2
		end
	elseif currentStep == 2 then
		if placedCount >= 1 then
			nextStep = 4
		elseif invCount >= 1 then
			nextStep = 3
		end
	elseif currentStep == 3 then
		if placedCount >= 1 then
			nextStep = 4
		end
	elseif currentStep == 4 then
		if hasClaimedCoins then
			nextStep = if upgradedCoins then 6 else 5
		end
	elseif currentStep == 5 then
		if upgradedCoins then
			nextStep = 6
		end
	end

	if nextStep >= 6 then
		finishTutorial()
		return
	end

	local prevStep = currentStep
	if nextStep ~= currentStep then
		currentStep = nextStep
		SoundController.PlayClick()
	end
	local justUnlockedBoards = (prevStep < 5 and currentStep >= 5)
	applyTutorialGates(justUnlockedBoards)
	updateStepPresentation()
end

local function startTutorialFlow()
	if active or completed then return end
	active = true
	currentStep = 1
	buildTutorialGui()
	ensure3DGuide()
	evaluateProgress()

	-- Lightweight 30Hz driver for Marching Dashed 3D Light Path, Bouncing 3D Arrow & 2D Hotbar Arrow!
	local accum = 0
	renderConn = RunService.RenderStepped:Connect(function(dt: number)
		if not active or completed then return end
		accum += dt
		if accum < 0.033 then return end
		accum = 0

		local t = os.clock()
		local bounce = math.sin(t * 6.5)

		-- 1. 2D Bouncing Pointer Arrow directly over Hotbar Slot 2 on Step 3A!
		local show2D = (currentStep == 3 and (currentActiveSlot == nil or currentActiveSlot <= 1))
		if guiArrowWrap then
			if show2D and callbacksRef then
				local slotBtn = callbacksRef.GetHotbarSlotButton(2)
				if slotBtn and slotBtn.Parent and slotBtn.AbsoluteSize.X > 1 then
					local cx = slotBtn.AbsolutePosition.X + slotBtn.AbsoluteSize.X * 0.5
					local topY = slotBtn.AbsolutePosition.Y - 12 + bounce * 9
					guiArrowWrap.Position = UDim2.fromOffset(cx, topY)
					guiArrowWrap.Visible = true
				else
					guiArrowWrap.Visible = false
				end
			else
				guiArrowWrap.Visible = false
			end
		end

		-- 2. Marching Glowing Dashed 3D Light Path + Floating Bouncing 3D Arrow!
		local targetPos, arrowHeight = findStep3DTarget()
		local char = localPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil

		if targetPos and targetAnchorPart and worldArrowGui then
			targetAnchorPart.Position = targetPos
			worldArrowGui.Enabled = true
			worldArrowGui.StudsOffsetWorldSpace = Vector3.new(0, arrowHeight + bounce * 0.85, 0)

			if hrp and hrp:IsA("BasePart") then
				local feetPos = Vector3.new(hrp.Position.X, hrp.Position.Y - 2.3, hrp.Position.Z)
				updateDashedPath(feetPos, targetPos, t)
			else
				hideDashedPath()
			end
		else
			hideDashedPath()
			if worldArrowGui then worldArrowGui.Enabled = false end
		end
	end)
end

function TutorialController.OnStateSync(profile: any)
	lastProfile = profile
	if type(profile) ~= "table" then return end

	if profile.TutorialCompleted == true then
		if active and not completed then
			-- Player just finished Step 5 live (server auto-marked TutorialCompleted) -> show Celebration + Click to Continue -> Open Rewards!
			finishTutorial()
			return
		end
		completed = true
		introPending = false
		applyTutorialGates(false)
		return
	end

	-- Auto-complete for returning players who already deployed units & upgraded Coins!
	local placedCount = if type(profile.PlacedUnits) == "table" then #profile.PlacedUnits else 0
	local invCount = if type(profile.InventoryUnits) == "table" then #profile.InventoryUnits else 0
	if not active and placedCount >= 1 and hasCoinUpgrade(profile) then
		completed = true
		applyTutorialGates(false)
		if callbacksRef then callbacksRef.OnComplete() end
		return
	end

	if not active and not completed and not introPending then
		-- Brand-new player with 0 heroes: lock UI & boards IMMEDIATELY, play Silent Opening Movie Cutscene first!
		introPending = true
		applyTutorialGates(false)
		if placedCount == 0 and invCount == 0 and not IntroCutsceneController.HasPlayed() then
			IntroCutsceneController.Play(function()
				introPending = false
				if not completed then
					startTutorialFlow()
				end
			end)
		else
			introPending = false
			startTutorialFlow()
		end
	elseif active then
		evaluateProgress()
	end
end

function TutorialController.OnActiveHotbarSlotChanged(slotIndex: number?)
	currentActiveSlot = slotIndex
	if active and currentStep == 3 then
		updateStepPresentation()
	end
end

function TutorialController.Start(callbacks: TutorialCallbacks)
	callbacksRef = callbacks

	local PlotRollFx = Remotes.Get("PlotRollFx")
	PlotRollFx.OnClientEvent:Connect(function(plotId: number)
		local myPid = localPlayer:GetAttribute("AssignedPlotId")
		if myPid == plotId and active then
			hasPulledLever = true
			evaluateProgress()
		end
	end)

	local PlotCoinUpdate = Remotes.Get("PlotCoinUpdate")
	PlotCoinUpdate.OnClientEvent:Connect(function(plotId: number, _pending: number, _delta: number, claimedAmount: number?, claimerUserId: number?)
		local myPid = localPlayer:GetAttribute("AssignedPlotId")
		if myPid == plotId and active and claimedAmount and claimedAmount > 0 then
			if claimerUserId == nil or claimerUserId == localPlayer.UserId then
				hasClaimedCoins = true
				evaluateProgress()
			end
		end
	end)
end

return TutorialController
