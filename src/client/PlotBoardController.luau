--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local SoundController = require(script.Parent:WaitForChild("SoundController"))

local PlotBoardController = {}

local STUD_UI_TEX      = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local CLOVER_ICON      = "rbxthumb://type=Asset&id=8975696466&w=150&h=150"
local COINS_STACK_ICON = "rbxassetid://132123388448433"

-- Crisp 100% Scale circular glossy single gold coin (zero white JPG box!)
local function addSingleCoinBadge(parent: Instance, size: UDim2, pos: UDim2, zBase: number)
	local wrap = Instance.new("Frame")
	wrap.Name = "SingleCoinIcon"
	wrap.Size = size
	wrap.Position = pos
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = zBase
	wrap.Parent = parent

	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = wrap

	local coin = Instance.new("Frame")
	coin.Size = UDim2.fromScale(0.92, 0.92)
	coin.Position = UDim2.fromScale(0.04, 0.04)
	coin.BackgroundColor3 = Color3.fromRGB(255, 224, 68)
	coin.ZIndex = zBase
	coin.Parent = wrap
	local cc = Instance.new("UICorner")
	cc.CornerRadius = UDim.new(0.5, 0)
	cc.Parent = coin
	local cs = Instance.new("UIStroke")
	cs.Color = Color3.fromRGB(24, 18, 12)
	cs.Thickness = 4
	cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	cs.Parent = coin
	local cg = Instance.new("UIGradient")
	cg.Color = ColorSequence.new(Color3.fromRGB(255, 240, 112), Color3.fromRGB(232, 148, 22))
	cg.Rotation = 90
	cg.Parent = coin

	local innerRing = Instance.new("Frame")
	innerRing.Size = UDim2.fromScale(0.72, 0.72)
	innerRing.Position = UDim2.fromScale(0.14, 0.14)
	innerRing.BackgroundColor3 = Color3.fromRGB(255, 214, 56)
	innerRing.ZIndex = zBase + 1
	innerRing.Parent = coin
	local ic = Instance.new("UICorner")
	ic.CornerRadius = UDim.new(0.5, 0)
	ic.Parent = innerRing
	local is = Instance.new("UIStroke")
	is.Color = Color3.fromRGB(168, 96, 12)
	is.Thickness = 2.5
	is.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	is.Parent = innerRing

	local shine = Instance.new("Frame")
	shine.Size = UDim2.fromScale(0.32, 0.22)
	shine.Position = UDim2.fromScale(0.20, 0.16)
	shine.BackgroundColor3 = Color3.fromRGB(255, 252, 224)
	shine.BackgroundTransparency = 0.25
	shine.BorderSizePixel = 0
	shine.ZIndex = zBase + 2
	shine.Parent = innerRing
	local sc = Instance.new("UICorner")
	sc.CornerRadius = UDim.new(0.5, 0)
	sc.Parent = shine

	return wrap
end

local function corner(parent: Instance, scaleR: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(scaleR, 0)
	c.Parent = parent
end

local function stroke(parent: Instance, col: Color3, thick: number, mode: Enum.ApplyStrokeMode?)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = thick
	s.ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function addStudOverlay(parent: GuiObject, tileScaleX: number, tileScaleY: number, transp: number, cornerR: number)
	local ov = Instance.new("ImageLabel")
	ov.Name = "StudOverlay"
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundTransparency = 1
	ov.Image = STUD_UI_TEX
	ov.ScaleType = Enum.ScaleType.Tile
	ov.TileSize = UDim2.fromScale(tileScaleX, tileScaleY)
	ov.ImageColor3 = Color3.fromRGB(0, 0, 0)
	ov.ImageTransparency = transp
	ov.ZIndex = 1
	ov.Parent = parent
	if cornerR > 0 then
		corner(ov, cornerR)
	end
end

-- Renders an icon with crisp dark outline copies behind it (100% Scale-based!)
local function addOutlinedIcon(parent: Instance, img: string, size: UDim2, pos: UDim2, zBase: number)
	local wrap = Instance.new("Frame")
	wrap.Size = size
	wrap.Position = pos
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = zBase
	wrap.Parent = parent

	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = wrap

	local d = 0.045
	for _, off in ipairs({
		Vector2.new(-d, 0), Vector2.new(d, 0),
		Vector2.new(0, -d), Vector2.new(0, d),
		Vector2.new(-d * 0.7, -d * 0.7), Vector2.new(d * 0.7, -d * 0.7),
		Vector2.new(-d * 0.7,  d * 0.7), Vector2.new(d * 0.7,  d * 0.7),
	}) do
		local ol = Instance.new("ImageLabel")
		ol.Size = UDim2.fromScale(1, 1)
		ol.Position = UDim2.fromScale(off.X, off.Y)
		ol.BackgroundTransparency = 1
		ol.Image = img
		ol.ImageColor3 = Color3.fromRGB(16, 20, 26)
		ol.ScaleType = Enum.ScaleType.Fit
		ol.ZIndex = zBase
		ol.Parent = wrap
	end

	local main = Instance.new("ImageLabel")
	main.Name = "Icon"
	main.Size = UDim2.fromScale(1, 1)
	main.BackgroundTransparency = 1
	main.Image = img
	main.ScaleType = Enum.ScaleType.Fit
	main.ZIndex = zBase + 1
	main.Parent = wrap
	return wrap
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
	Title: string,
	Icon: string,
	CardTop: Color3,
	CardBot: Color3,
	NeonBorder: Color3,
	InnerDarkBorder: Color3,
	BtnTop: Color3,
	BtnBot: Color3,
	BtnShadowColor: Color3,
	BtnBorder: Color3,
	Kind: string,
})
	-- Outer Neon Glow Card Frame (100% Scale!)
	local row = Instance.new("Frame")
	row.Name = props.Name
	row.LayoutOrder = props.Order
	row.Size = UDim2.fromScale(1, 0.465)
	row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	row.ClipsDescendants = false
	row.Parent = parent
	corner(row, 0.14)
	stroke(row, props.NeonBorder, 6)

	local innerCard = Instance.new("Frame")
	innerCard.Name = "CardBody"
	innerCard.Size = UDim2.fromScale(1, 1)
	innerCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	innerCard.ClipsDescendants = true
	innerCard.Parent = row
	corner(innerCard, 0.14)
	stroke(innerCard, props.InnerDarkBorder, 3)

	local cg = Instance.new("UIGradient")
	cg.Color = ColorSequence.new(props.CardTop, props.CardBot)
	cg.Rotation = 90
	cg.Parent = innerCard
	addStudOverlay(innerCard, 0.052, 0.18, 0.78, 0.14)

	-- LEFT COLUMN: Big Outlined Icon + "LUCK BOOST"/"COIN BOOST" + "x1 → x2" (100% Scale!)
	local leftBox = Instance.new("Frame")
	leftBox.Size = UDim2.fromScale(0.41, 0.92)
	leftBox.Position = UDim2.fromScale(0.02, 0.04)
	leftBox.BackgroundTransparency = 1
	leftBox.ZIndex = 3
	leftBox.Parent = innerCard

	addOutlinedIcon(leftBox, props.Icon, UDim2.fromScale(0.46, 0.50), UDim2.fromScale(0.27, 0.02), 3)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "BoostTitle"
	titleLbl.Size = UDim2.fromScale(0.96, 0.24)
	titleLbl.Position = UDim2.fromScale(0.02, 0.51)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.FredokaOne
	titleLbl.Text = props.Title
	titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLbl.TextScaled = true
	titleLbl.ZIndex = 5
	titleLbl.Parent = leftBox
	stroke(titleLbl, Color3.fromRGB(14, 16, 22), 3.5, Enum.ApplyStrokeMode.Contextual)

	local multLbl = Instance.new("TextLabel")
	multLbl.Name = "MultLabel"
	multLbl.Size = UDim2.fromScale(0.96, 0.23)
	multLbl.Position = UDim2.fromScale(0.02, 0.75)
	multLbl.BackgroundTransparency = 1
	multLbl.Font = Enum.Font.FredokaOne
	multLbl.Text = "x1 → x2"
	multLbl.TextColor3 = Color3.fromRGB(255, 252, 224)
	multLbl.TextScaled = true
	multLbl.ZIndex = 5
	multLbl.Parent = leftBox
	stroke(multLbl, Color3.fromRGB(14, 16, 22), 3.2, Enum.ApplyStrokeMode.Contextual)

	-- RIGHT COLUMN: Raised 3D-Effect Button with Drop Shadow Underneath! (100% Scale!)
	local btnHolder = Instance.new("Frame")
	btnHolder.Name = "BtnHolder"
	btnHolder.Size = UDim2.fromScale(0.52, 0.74)
	btnHolder.Position = UDim2.fromScale(0.45, 0.14)
	btnHolder.BackgroundTransparency = 1
	btnHolder.ZIndex = 4
	btnHolder.Parent = innerCard

	-- Dark 3D Drop Shadow resting beneath the raised button
	local shadow = Instance.new("Frame")
	shadow.Name = "BtnShadow"
	shadow.Size = UDim2.fromScale(1, 0.92)
	shadow.Position = UDim2.fromScale(0, 0.08)
	shadow.BackgroundColor3 = props.BtnShadowColor
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 4
	shadow.Parent = btnHolder
	corner(shadow, 0.18)
	stroke(shadow, Color3.fromRGB(14, 16, 22), 3.5)

	local btn = Instance.new("TextButton")
	btn.Name = props.Kind .. "UpgradeBtn"
	btn.Size = UDim2.fromScale(1, 0.90)
	btn.Position = UDim2.fromScale(0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.ClipsDescendants = true
	btn.ZIndex = 5
	btn.Parent = btnHolder
	corner(btn, 0.18)
	stroke(btn, props.BtnBorder, 4)

	local bg = Instance.new("UIGradient")
	bg.Color = ColorSequence.new(props.BtnTop, props.BtnBot)
	bg.Rotation = 90
	bg.Parent = btn
	addStudOverlay(btn, 0.085, 0.24, 0.76, 0.18)

	-- Top subtle glossy highlight bar for raised 3D look
	local shine = Instance.new("Frame")
	shine.Size = UDim2.fromScale(0.92, 0.18)
	shine.Position = UDim2.fromScale(0.04, 0.05)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.78
	shine.BorderSizePixel = 0
	shine.ZIndex = 6
	shine.Parent = btn
	corner(shine, 0.5)

	-- Centered Price + Single Gold Coin Icon on the RIGHT of the price! (100% Scale!)
	local content = Instance.new("Frame")
	content.Size = UDim2.fromScale(0.88, 0.76)
	content.Position = UDim2.fromScale(0.06, 0.12)
	content.BackgroundTransparency = 1
	content.ZIndex = 7
	content.Parent = btn

	local costLbl = Instance.new("TextLabel")
	costLbl.Name = "CostLabel"
	costLbl.Size = UDim2.fromScale(0.64, 1)
	costLbl.Position = UDim2.fromScale(0.02, 0)
	costLbl.BackgroundTransparency = 1
	costLbl.Font = Enum.Font.FredokaOne
	costLbl.Text = "100"
	costLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	costLbl.TextXAlignment = Enum.TextXAlignment.Right
	costLbl.TextScaled = true
	costLbl.ZIndex = 7
	costLbl.Parent = content
	stroke(costLbl, Color3.fromRGB(14, 16, 22), 4.2, Enum.ApplyStrokeMode.Contextual)

	addSingleCoinBadge(content, UDim2.fromScale(0.30, 0.84), UDim2.fromScale(0.69, 0.08), 7)

	-- Tactile press animation (button physically presses DOWN into its drop shadow!)
	btn.MouseButton1Down:Connect(function()
		SoundController.PlayClick()
		TweenService:Create(btn, TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0, 0.06),
		}):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0, 0),
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0, 0),
		}):Play()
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
	sg.CanvasSize = Vector2.new(640, 380)
	sg.LightInfluence = 0
	sg.Brightness = 1.18
	sg.MaxDistance = 85
	sg.ResetOnSpawn = false
	sg.Parent = playerGui

	local root = Instance.new("Frame")
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Color3.fromRGB(64, 42, 28)
	root.ClipsDescendants = true
	root.Parent = sg
	addStudOverlay(root, 0.055, 0.095, 0.72, 0)

	local rowsContainer = Instance.new("Frame")
	rowsContainer.Name = "Rows"
	rowsContainer.Size = UDim2.fromScale(0.94, 0.90)
	rowsContainer.Position = UDim2.fromScale(0.03, 0.05)
	rowsContainer.BackgroundTransparency = 1
	rowsContainer.ZIndex = 2
	rowsContainer.Parent = root

	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0.06, 0)
	list.Parent = rowsContainer

	luckMultLbl, luckCostLbl, luckBtnRef = buildRow(rowsContainer, {
		Name = "LuckRow",
		Order = 1,
		Title = "LUCK BOOST",
		Icon = CLOVER_ICON,
		CardTop = Color3.fromRGB(78, 224, 92),
		CardBot = Color3.fromRGB(32, 152, 54),
		NeonBorder = Color3.fromRGB(168, 255, 172),
		InnerDarkBorder = Color3.fromRGB(18, 72, 26),
		BtnTop = Color3.fromRGB(112, 252, 118),
		BtnBot = Color3.fromRGB(38, 186, 56),
		BtnShadowColor = Color3.fromRGB(18, 92, 28),
		BtnBorder = Color3.fromRGB(14, 62, 22),
		Kind = "Luck",
	})

	coinMultLbl, coinCostLbl, coinBtnRef = buildRow(rowsContainer, {
		Name = "CoinsRow",
		Order = 2,
		Title = "COIN BOOST",
		Icon = COINS_STACK_ICON,
		CardTop = Color3.fromRGB(255, 214, 68),
		CardBot = Color3.fromRGB(218, 134, 24),
		NeonBorder = Color3.fromRGB(255, 244, 146),
		InnerDarkBorder = Color3.fromRGB(98, 54, 12),
		BtnTop = Color3.fromRGB(255, 236, 98),
		BtnBot = Color3.fromRGB(238, 156, 26),
		BtnShadowColor = Color3.fromRGB(132, 74, 12),
		BtnBorder = Color3.fromRGB(84, 44, 8),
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
			luckBtnRef.BackgroundTransparency = if coins >= cost then 0 else 0.30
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
			coinBtnRef.BackgroundTransparency = if coins >= cost then 0 else 0.30
		end
	end
end

return PlotBoardController
