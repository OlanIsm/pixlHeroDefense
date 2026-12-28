--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local SoundController = require(script.Parent:WaitForChild("SoundController"))

local PlotBoardController = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local CLOVER_ICON = "rbxthumb://type=Asset&id=8975696466&w=150&h=150"
local COINS_ICON  = "rbxassetid://132123388448433"

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function stroke(parent: Instance, col: Color3, thick: number, mode: Enum.ApplyStrokeMode?)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = thick
	s.ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function addStudOverlay(parent: GuiObject, tilePx: number, transp: number, r: number, tint: Color3?)
	local ov = Instance.new("ImageLabel")
	ov.Name = "StudOverlay"
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundTransparency = 1
	ov.Image = STUD_UI_TEX
	ov.ScaleType = Enum.ScaleType.Tile
	ov.TileSize = UDim2.fromOffset(tilePx, tilePx)
	ov.ImageColor3 = tint or Color3.fromRGB(0, 0, 0)
	ov.ImageTransparency = transp
	ov.ZIndex = 1
	ov.Parent = parent
	corner(ov, r)
end

local surfaceGui: SurfaceGui? = nil
local luckMultLbl: TextLabel? = nil
local luckCostLbl: TextLabel? = nil
local luckBtnRef: TextButton? = nil
local coinMultLbl: TextLabel? = nil
local coinCostLbl: TextLabel? = nil
local coinBtnRef: TextButton? = nil
local boundPlotId: number? = nil
local onBuyCallback: ((string) -> ())? = nil

local function buildRow(parent: Instance, props: {
	Name: string,
	Order: number,
	Icon: string,
	CardTop: Color3,
	CardBot: Color3,
	CardBorder: Color3,
	BtnTop: Color3,
	BtnBot: Color3,
	BtnBorder: Color3,
	MultColor: Color3,
	Kind: string,
})
	local row = Instance.new("Frame")
	row.Name = props.Name
	row.LayoutOrder = props.Order
	row.Size = UDim2.new(1, 0, 0.46, 0)
	row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	row.ClipsDescendants = true
	row.Parent = parent
	corner(row, 18)
	stroke(row, props.CardBorder, 5)

	local cg = Instance.new("UIGradient")
	cg.Color = ColorSequence.new(props.CardTop, props.CardBot)
	cg.Rotation = 90
	cg.Parent = row
	addStudOverlay(row, 26, 0.78, 18, Color3.fromRGB(0, 0, 0))

	-- Left Side: Big Icon + Multiplier directly below it ("x1 → x2")!
	local leftBox = Instance.new("Frame")
	leftBox.Size = UDim2.new(0.42, 0, 1, -12)
	leftBox.Position = UDim2.new(0, 10, 0, 6)
	leftBox.BackgroundTransparency = 1
	leftBox.ZIndex = 3
	leftBox.Parent = row

	local ico = Instance.new("ImageLabel")
	ico.Size = UDim2.fromOffset(78, 78)
	ico.Position = UDim2.new(0.5, -39, 0, 2)
	ico.BackgroundTransparency = 1
	ico.Image = props.Icon
	ico.ScaleType = Enum.ScaleType.Fit
	ico.ZIndex = 3
	ico.Parent = leftBox

	local multLbl = Instance.new("TextLabel")
	multLbl.Name = "MultLabel"
	multLbl.Size = UDim2.new(1, 0, 0, 38)
	multLbl.Position = UDim2.new(0, 0, 1, -40)
	multLbl.BackgroundTransparency = 1
	multLbl.Font = Enum.Font.FredokaOne
	multLbl.Text = "x1 → x2"
	multLbl.TextColor3 = props.MultColor
	multLbl.TextScaled = true
	multLbl.ZIndex = 4
	multLbl.Parent = leftBox
	stroke(multLbl, Color3.fromRGB(14, 16, 22), 3.5, Enum.ApplyStrokeMode.Contextual)

	-- Right Side: Clean Stud Cost Button showing ONLY currency amount needed!
	local btn = Instance.new("TextButton")
	btn.Name = props.Kind .. "UpgradeBtn"
	btn.Size = UDim2.new(0.53, -10, 0.74, 0)
	btn.Position = UDim2.new(0.45, 0, 0.13, 0)
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.ClipsDescendants = true
	btn.ZIndex = 4
	btn.Parent = row
	corner(btn, 16)
	stroke(btn, props.BtnBorder, 5)

	local bg = Instance.new("UIGradient")
	bg.Color = ColorSequence.new(props.BtnTop, props.BtnBot)
	bg.Rotation = 90
	bg.Parent = btn
	addStudOverlay(btn, 22, 0.74, 16, Color3.fromRGB(0, 0, 0))

	local costLbl = Instance.new("TextLabel")
	costLbl.Name = "CostLabel"
	costLbl.Size = UDim2.new(1, -20, 1, -12)
	costLbl.Position = UDim2.new(0, 10, 0, 6)
	costLbl.BackgroundTransparency = 1
	costLbl.Font = Enum.Font.FredokaOne
	costLbl.Text = "100"
	costLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	costLbl.TextScaled = true
	costLbl.ZIndex = 5
	costLbl.Parent = btn
	stroke(costLbl, Color3.fromRGB(16, 18, 26), 4, Enum.ApplyStrokeMode.Contextual)

	local sc = Instance.new("UIScale")
	sc.Scale = 1
	sc.Parent = btn
	btn.MouseButton1Down:Connect(function()
		SoundController.PlayClick()
		TweenService:Create(sc, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.93 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end)
	btn.MouseButton1Click:Connect(function()
		if onBuyCallback then
			onBuyCallback(props.Kind)
		end
	end)

	return multLbl, costLbl, btn
end

local function mountOnPlot(plotId: number)
	if boundPlotId == plotId and surfaceGui and surfaceGui.Parent and surfaceGui.Adornee then
		return
	end
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local plot = if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) else nil
	local upgStation = if plot then plot:FindFirstChild("UpgradeStation") else nil
	local boardFace = if upgStation then upgStation:FindFirstChild("UpgradeBoardFace") else nil
	if not boardFace or not boardFace:IsA("BasePart") then
		return
	end

	-- Hide the static placeholder SurfaceGui on the player's OWN board so our clickable SurfaceGui takes over cleanly!
	for _, ch in ipairs(boardFace:GetChildren()) do
		if ch:IsA("SurfaceGui") then
			ch.Enabled = false
		end
	end

	if surfaceGui then
		surfaceGui:Destroy()
	end

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local sg = Instance.new("SurfaceGui")
	sg.Name = "PlotUpgradeBoardInteractive"
	sg.Adornee = boardFace
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(540, 320)
	sg.LightInfluence = 0
	sg.Brightness = 1.15
	sg.MaxDistance = 85
	sg.ResetOnSpawn = false
	sg.Parent = playerGui

	local root = Instance.new("Frame")
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Color3.fromRGB(214, 160, 74)
	root.ClipsDescendants = true
	root.Parent = sg
	addStudOverlay(root, 26, 0.78, 0, Color3.fromRGB(0, 0, 0))

	-- Separate rowsContainer so UIListLayout NEVER pushes StudOverlay!
	local rowsContainer = Instance.new("Frame")
	rowsContainer.Name = "Rows"
	rowsContainer.Size = UDim2.fromScale(1, 1)
	rowsContainer.BackgroundTransparency = 1
	rowsContainer.ZIndex = 2
	rowsContainer.Parent = root

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 18)
	pad.PaddingRight = UDim.new(0, 18)
	pad.PaddingTop = UDim.new(0, 16)
	pad.PaddingBottom = UDim.new(0, 16)
	pad.Parent = rowsContainer

	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 16)
	list.Parent = rowsContainer

	-- Row 1: GREEN LUCK UPGRADE (Clover + "x1 → x2" + Green Cost Button)
	luckMultLbl, luckCostLbl, luckBtnRef = buildRow(rowsContainer, {
		Name = "LuckRow",
		Order = 1,
		Icon = CLOVER_ICON,
		CardTop = Color3.fromRGB(82, 224, 96),
		CardBot = Color3.fromRGB(34, 152, 54),
		CardBorder = Color3.fromRGB(16, 68, 24),
		BtnTop = Color3.fromRGB(108, 250, 114),
		BtnBot = Color3.fromRGB(38, 178, 56),
		BtnBorder = Color3.fromRGB(14, 58, 20),
		MultColor = Color3.fromRGB(238, 255, 224),
		Kind = "Luck",
	})

	-- Row 2: GOLD COINS UPGRADE (Coins + "x1 → x2" + Gold Cost Button)
	coinMultLbl, coinCostLbl, coinBtnRef = buildRow(rowsContainer, {
		Name = "CoinsRow",
		Order = 2,
		Icon = COINS_ICON,
		CardTop = Color3.fromRGB(255, 214, 68),
		CardBot = Color3.fromRGB(224, 134, 24),
		CardBorder = Color3.fromRGB(92, 50, 10),
		BtnTop = Color3.fromRGB(255, 232, 92),
		BtnBot = Color3.fromRGB(238, 154, 26),
		BtnBorder = Color3.fromRGB(82, 42, 8),
		MultColor = Color3.fromRGB(255, 248, 206),
		Kind = "Coins",
	})

	surfaceGui = sg
	boundPlotId = plotId
end

function PlotBoardController.Start(onBuy: (kind: string) -> ())
	onBuyCallback = onBuy
	local player = Players.LocalPlayer
	local function tryBind()
		local pid = player:GetAttribute("AssignedPlotId")
		if type(pid) == "number" then
			mountOnPlot(pid)
		end
	end
	player:GetAttributeChangedSignal("AssignedPlotId"):Connect(tryBind)
	task.defer(tryBind)
end

function PlotBoardController.Render(profile: any)
	local pid = Players.LocalPlayer:GetAttribute("AssignedPlotId")
	if type(pid) == "number" then
		mountOnPlot(pid)
	end
	if not profile then return end

	local luckLvl = profile.LuckLevel or 1
	local coinLvl = profile.CoinLevel or 1
	local coins = profile.Coins or 0

	if luckMultLbl and luckCostLbl and luckBtnRef then
		if luckLvl >= Constants.UPGRADE_MAX_LEVEL then
			luckMultLbl.Text = string.format("x%d MAX", luckLvl)
			luckCostLbl.Text = "MAX"
			luckBtnRef.BackgroundTransparency = 0.25
		else
			local cost = Constants.GetUpgradeCost("Luck", luckLvl)
			luckMultLbl.Text = string.format("x%d → x%d", luckLvl, luckLvl + 1)
			luckCostLbl.Text = Constants.FormatNumber(cost)
			luckBtnRef.BackgroundTransparency = if coins >= cost then 0 else 0.35
		end
	end

	if coinMultLbl and coinCostLbl and coinBtnRef then
		if coinLvl >= Constants.UPGRADE_MAX_LEVEL then
			coinMultLbl.Text = string.format("x%d MAX", coinLvl)
			coinCostLbl.Text = "MAX"
			coinBtnRef.BackgroundTransparency = 0.25
		else
			local cost = Constants.GetUpgradeCost("Coins", coinLvl)
			coinMultLbl.Text = string.format("x%d → x%d", coinLvl, coinLvl + 1)
			coinCostLbl.Text = Constants.FormatNumber(cost)
			coinBtnRef.BackgroundTransparency = if coins >= cost then 0 else 0.35
		end
	end
end

return PlotBoardController
