--!strict

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local SoundController = require(script.Parent:WaitForChild("SoundController"))

local PlotBoardController = {}

local STUD_UI_TEX      = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local CLOVER_ICON      = "rbxassetid://17368084270" -- DevJoob Luck/NormalLuck
local COIN_SINGLE_ICON = "rbxassetid://17368060122" -- DevJoob Coins/CoinIcon
local COINS_STACK_ICON = "rbxassetid://17368061789" -- DevJoob Coins/CoinStackIcon
local SWORD_ICON       = "rbxassetid://17368087730" -- DevJoob Stats/Power2
local HEALTH_ICON      = "rbxassetid://17368075795" -- DevJoob Stats/Health
local SPEED_ARROW_ICON = "rbxassetid://17368052918" -- DevJoob Stats/Speed
local PLAYER_SLOT_ICON = "rbxassetid://92109681457452" -- DevJoob Misc/Player
local BOSS_LEVEL_ICON  = "rbxassetid://98045667920759" -- Custom bossLevel.png
local BOSS_HEART_ICON  = "rbxassetid://109869490475403" -- Custom bossHeart.png
local PURPLE_GEM_ICON  = "rbxassetid://15402880202" -- DevJoob Gems/SmallGemIcon

type RowRef = {
	Kind: string,
	MultLbl: TextLabel,
	CostLbl: TextLabel,
	Btn: TextButton,
	BtnGrad: UIGradient,
	BtnShadow: Frame,
	BtnStroke: UIStroke,
	CurrencyWrap: Instance?,
	OrigBtnTop: Color3,
	OrigBtnBot: Color3,
	OrigShadow: Color3,
	OrigBorder: Color3,
}

local mountedGuis: { SurfaceGui } = {}
local mountedByModel: { [string]: SurfaceGui } = {}
local rowRefs: { [string]: RowRef } = {}
local boundPlotId: number? = nil
local lastRenderedProfile: any = nil
local onBuyCallback: ((string) -> ())? = nil
local boardRestPivots: { [Model]: CFrame } = {}
local boardAnimTokens: { [Model]: number } = {}
local boardsVisibleForTutorial = true
local savedPartVisuals: { [BasePart]: { Transparency: number, CanCollide: boolean } } = {}

local KIND_TO_STATION: { [string]: string } = {
	BossLevel = "UpgradeStation_Red",
	GameSpeed = "UpgradeStation_Red",
	Luck = "UpgradeStation_Green",
	RollSlots = "UpgradeStation_Green",
	Damage = "UpgradeStation_Blue",
	Coins = "UpgradeStation_Blue",
	BaseHp = "UpgradeStation_Blue",
}

-- Crisp 100% Scale Base Castle Heart-Shield Icon for "Increase Base HP" (zero CDN lag!)
local function addBaseHpBadge(parent: Instance, size: UDim2, pos: UDim2, zBase: number)
	local wrap = Instance.new("Frame")
	wrap.Name = "BaseHpBadge"
	wrap.Size = size
	wrap.Position = pos
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = zBase
	wrap.Parent = parent

	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = wrap

	local shield = Instance.new("Frame")
	shield.Size = UDim2.fromScale(0.86, 0.88)
	shield.Position = UDim2.fromScale(0.07, 0.06)
	shield.BackgroundColor3 = Color3.fromRGB(255, 86, 108)
	shield.ZIndex = zBase
	shield.Parent = wrap
	local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0.28, 0); sc.Parent = shield
	local ss = Instance.new("UIStroke"); ss.Color = Color3.fromRGB(16, 18, 24); ss.Thickness = 4.5; ss.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; ss.Parent = shield
	local sg = Instance.new("UIGradient"); sg.Color = ColorSequence.new(Color3.fromRGB(255, 134, 152), Color3.fromRGB(214, 38, 66)); sg.Rotation = 90; sg.Parent = shield

	local crossV = Instance.new("Frame")
	crossV.Size = UDim2.fromScale(0.24, 0.56)
	crossV.Position = UDim2.fromScale(0.38, 0.22)
	crossV.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	crossV.BorderSizePixel = 0
	crossV.ZIndex = zBase + 2
	crossV.Parent = shield
	local cvc = Instance.new("UICorner"); cvc.CornerRadius = UDim.new(0.25, 0); cvc.Parent = crossV

	local crossH = Instance.new("Frame")
	crossH.Size = UDim2.fromScale(0.56, 0.24)
	crossH.Position = UDim2.fromScale(0.22, 0.38)
	crossH.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	crossH.BorderSizePixel = 0
	crossH.ZIndex = zBase + 2
	crossH.Parent = shield
	local chc = Instance.new("UICorner"); chc.CornerRadius = UDim.new(0.25, 0); chc.Parent = crossH

	return wrap
end

local STAR_SPARKLE_TEX = "rbxassetid://17368097932" -- DevJoob Stars/Star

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

-- Crisp 100% Scale Stacked Gold Star Coins Icon (zero CDN lag, bold dark outline, matches HUD Coins!)
local function addStackedCoinsBadge(parent: Instance, size: UDim2, pos: UDim2, zBase: number)
	local wrap = Instance.new("Frame")
	wrap.Name = "StackedCoinsIcon"
	wrap.Size = size
	wrap.Position = pos
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = zBase
	wrap.Parent = parent

	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = wrap

	local function makeCoinDisc(cSize: UDim2, cPos: UDim2, z: number, withStar: boolean)
		local c = Instance.new("Frame")
		c.Size = cSize
		c.Position = cPos
		c.BackgroundColor3 = Color3.fromRGB(255, 214, 48)
		c.ZIndex = z
		c.Parent = wrap
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0.5, 0)
		cc.Parent = c
		local cs = Instance.new("UIStroke")
		cs.Color = Color3.fromRGB(18, 14, 10)
		cs.Thickness = 4.5
		cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		cs.Parent = c
		local cg = Instance.new("UIGradient")
		cg.Color = ColorSequence.new(Color3.fromRGB(255, 244, 128), Color3.fromRGB(228, 134, 16))
		cg.Rotation = 90
		cg.Parent = c

		local inner = Instance.new("Frame")
		inner.Size = UDim2.fromScale(0.74, 0.74)
		inner.Position = UDim2.fromScale(0.13, 0.13)
		inner.BackgroundColor3 = Color3.fromRGB(255, 206, 44)
		inner.ZIndex = z + 1
		inner.Parent = c
		local ic = Instance.new("UICorner")
		ic.CornerRadius = UDim.new(0.5, 0)
		ic.Parent = inner
		local is = Instance.new("UIStroke")
		is.Color = Color3.fromRGB(162, 86, 10)
		is.Thickness = 2.8
		is.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		is.Parent = inner

		if withStar then
			local star = Instance.new("TextLabel")
			star.Size = UDim2.fromScale(0.92, 0.92)
			star.Position = UDim2.fromScale(0.04, 0.02)
			star.BackgroundTransparency = 1
			star.FontFace = Constants.GAME_FONT
			star.Text = "★"
			star.TextColor3 = Color3.fromRGB(255, 246, 152)
			star.TextScaled = true
			star.ZIndex = z + 2
			star.Parent = inner
			local ss = Instance.new("UIStroke")
			ss.Color = Color3.fromRGB(142, 72, 8)
			ss.Thickness = 3
			ss.Parent = star
		end
	end

	-- Back-left coin + front-right star coin!
	makeCoinDisc(UDim2.fromScale(0.64, 0.64), UDim2.fromScale(0.04, 0.30), zBase, false)
	makeCoinDisc(UDim2.fromScale(0.76, 0.76), UDim2.fromScale(0.20, 0.08), zBase + 3, true)
	return wrap
end

local function corner(parent: Instance, scaleR: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(scaleR, 0)
	c.Parent = parent
end

local function stroke(parent: Instance, col: Color3, thick: number, mode: Enum.ApplyStrokeMode?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = thick
	s.ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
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

local function addStudOverlayPx(parent: GuiObject, tilePx: number, transp: number, cornerR: number)
	local ov = Instance.new("ImageLabel")
	ov.Name = "StudOverlay"
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundTransparency = 1
	ov.Image = STUD_UI_TEX
	ov.ScaleType = Enum.ScaleType.Tile
	ov.TileSize = UDim2.fromOffset(tilePx, tilePx)
	ov.ImageColor3 = Color3.fromRGB(0, 0, 0)
	ov.ImageTransparency = transp
	ov.ZIndex = 6
	ov.Parent = parent
	if cornerR > 0 then
		corner(ov, cornerR)
	end
end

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

local function addCleanIcon(parent: Instance, img: string, size: UDim2, pos: UDim2, zBase: number)
	local wrap = Instance.new("Frame")
	wrap.Size = size
	wrap.Position = pos
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = zBase
	wrap.Parent = parent

	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = wrap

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

type RowSpec = {
	Name: string,
	Order: number,
	Title: string,
	Icon: string,
	NoOutline: boolean?,
	CardTop: Color3,
	CardBot: Color3,
	NeonBorder: Color3,
	InnerDarkBorder: Color3,
	BtnTop: Color3,
	BtnBot: Color3,
	BtnShadowColor: Color3,
	BtnBorder: Color3,
	Kind: string,
	Currency: ("Coins" | "BossHearts" | "Gems")?,
}

local function buildRow(parent: Instance, props: RowSpec, rowHeightScale: number?): RowRef
	local row = Instance.new("Frame")
	row.Name = props.Name
	row.LayoutOrder = props.Order
	row.Size = UDim2.fromScale(1, rowHeightScale or 0.465)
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

	local leftBox = Instance.new("Frame")
	-- ============================================================
	-- NEW CLEAN LAYOUT (1:1 Reference):
	-- [  BIG ICON (Left)  ]  [      Title Upgrade (Top-Right)      ]
	-- [                   ]  [  x1 -> x2  ]  [   100 [Icon] / MAX  ]
	-- ============================================================
	local iconBox = Instance.new("Frame")
	iconBox.Name = "BigIconBox"
	iconBox.Size = UDim2.fromScale(0.22, 0.88)
	iconBox.Position = UDim2.fromScale(0.02, 0.06)
	iconBox.BackgroundTransparency = 1
	iconBox.ZIndex = 3
	iconBox.Parent = innerCard

	if props.NoOutline then
		addCleanIcon(iconBox, props.Icon, UDim2.fromScale(0.94, 0.94), UDim2.fromScale(0.03, 0.03), 3)
	else
		addOutlinedIcon(iconBox, props.Icon, UDim2.fromScale(0.94, 0.94), UDim2.fromScale(0.03, 0.03), 3)
	end

	-- Top-Right Title ("Increase Damage", "Increase Roll Luck", etc.)
	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "BoostTitle"
	titleLbl.Size = UDim2.fromScale(0.72, 0.38)
	titleLbl.Position = UDim2.fromScale(0.26, 0.05)
	titleLbl.BackgroundTransparency = 1
	titleLbl.FontFace = Constants.GAME_FONT
	titleLbl.Text = props.Title
	titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextScaled = true
	titleLbl.ZIndex = 5
	titleLbl.Parent = innerCard
	stroke(titleLbl, Color3.fromRGB(14, 16, 22), 3.8, Enum.ApplyStrokeMode.Contextual)

	-- Bottom-Middle Multiplier ("x1 -> x2", or final maxed value like "x15" when MAX!)
	local multLbl = Instance.new("TextLabel")
	multLbl.Name = "MultLabel"
	multLbl.Size = UDim2.fromScale(0.32, 0.44)
	multLbl.Position = UDim2.fromScale(0.26, 0.49)
	multLbl.BackgroundTransparency = 1
	multLbl.FontFace = Constants.GAME_FONT
	multLbl.Text = "x1 → x2"
	multLbl.TextColor3 = Color3.fromRGB(142, 255, 118)
	multLbl.TextXAlignment = Enum.TextXAlignment.Center
	multLbl.TextScaled = true
	multLbl.ZIndex = 5
	multLbl.Parent = innerCard
	stroke(multLbl, Color3.fromRGB(14, 16, 22), 3.8, Enum.ApplyStrokeMode.Contextual)

	-- Bottom-Right Raised Buy / MAX Button
	local btnHolder = Instance.new("Frame")
	btnHolder.Name = "BtnHolder"
	btnHolder.Size = UDim2.fromScale(0.38, 0.47)
	btnHolder.Position = UDim2.fromScale(0.60, 0.47)
	btnHolder.BackgroundTransparency = 1
	btnHolder.ZIndex = 4
	btnHolder.Parent = innerCard

	local shadow = Instance.new("Frame")
	shadow.Name = "BtnShadow"
	shadow.Size = UDim2.fromScale(1, 0.90)
	shadow.Position = UDim2.fromScale(0, 0.10)
	shadow.BackgroundColor3 = props.BtnShadowColor
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 4
	shadow.Parent = btnHolder
	corner(shadow, 0.22)
	stroke(shadow, Color3.fromRGB(14, 16, 22), 3.5)

	local btn = Instance.new("TextButton")
	btn.Name = props.Kind .. "UpgradeBtn"
	btn.Size = UDim2.fromScale(1, 0.88)
	btn.Position = UDim2.fromScale(0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.ClipsDescendants = true
	btn.ZIndex = 5
	btn.Parent = btnHolder
	corner(btn, 0.22)
	local btnStroke = stroke(btn, props.BtnBorder, 3.8)

	local bg = Instance.new("UIGradient")
	bg.Color = ColorSequence.new(props.BtnTop, props.BtnBot)
	bg.Rotation = 90
	bg.Parent = btn
	addStudOverlayPx(btn, 18, 0.72, 0.22) -- Crisp 1:1 classic stud pattern matching HUD buttons!

	local shine = Instance.new("Frame")
	shine.Size = UDim2.fromScale(0.92, 0.20)
	shine.Position = UDim2.fromScale(0.04, 0.05)
	shine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	shine.BackgroundTransparency = 0.78
	shine.BorderSizePixel = 0
	shine.ZIndex = 7
	shine.Parent = btn
	corner(shine, 0.5)

	local content = Instance.new("Frame")
	content.Size = UDim2.fromScale(0.90, 0.80)
	content.Position = UDim2.fromScale(0.05, 0.10)
	content.BackgroundTransparency = 1
	content.ZIndex = 8
	content.Parent = btn

	local costLbl = Instance.new("TextLabel")
	costLbl.Name = "CostLabel"
	costLbl.Size = UDim2.fromScale(0.64, 1)
	costLbl.Position = UDim2.fromScale(0.02, 0)
	costLbl.BackgroundTransparency = 1
	costLbl.FontFace = Constants.GAME_FONT
	costLbl.Text = "100"
	costLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	costLbl.TextXAlignment = Enum.TextXAlignment.Right
	costLbl.TextScaled = true
	costLbl.ZIndex = 8
	costLbl.Parent = content
	stroke(costLbl, Color3.fromRGB(14, 16, 22), 3.8, Enum.ApplyStrokeMode.Contextual)

	local currencyWrap: Instance? = nil
	if props.Currency == "BossHearts" then
		currencyWrap = addCleanIcon(content, BOSS_HEART_ICON, UDim2.fromScale(0.30, 0.88), UDim2.fromScale(0.68, 0.06), 8)
	elseif props.Currency == "Gems" then
		currencyWrap = addCleanIcon(content, PURPLE_GEM_ICON, UDim2.fromScale(0.30, 0.88), UDim2.fromScale(0.68, 0.06), 8)
	else
		currencyWrap = addCleanIcon(content, COIN_SINGLE_ICON, UDim2.fromScale(0.30, 0.88), UDim2.fromScale(0.68, 0.06), 8)
	end

	btn.MouseButton1Down:Connect(function()
		-- Server result plays Buy SFX (success) or duolingo wrong (fail) cleanly without double click!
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
	local lastClickAt = 0
	local function triggerBuy()
		local now = os.clock()
		if now - lastClickAt < 0.14 then return end
		lastClickAt = now
		if onBuyCallback then
			onBuyCallback(props.Kind)
		end
	end
	btn.Activated:Connect(triggerBuy)
	btn.MouseButton1Click:Connect(triggerBuy)

	return {
		Kind = props.Kind,
		MultLbl = multLbl,
		CostLbl = costLbl,
		Btn = btn,
		BtnGrad = bg,
		BtnShadow = shadow,
		BtnStroke = btnStroke,
		CurrencyWrap = currencyWrap,
		OrigBtnTop = props.BtnTop,
		OrigBtnBot = props.BtnBot,
		OrigShadow = props.BtnShadowColor,
		OrigBorder = props.BtnBorder,
	}
end

-- All 3 Color-Coded Boards (Left = PURPLE, Center = GREEN, Right = BLUE)
local BOARD_SPECS: { { ModelName: string, BgColor: Color3, Rows: { RowSpec } } } = {
	-- LEFT: UNGU MUDA BOARD (Increase Boss Level + Increase Game Speed)
	{
		ModelName = "UpgradeStation_Red",
		BgColor = Color3.fromRGB(108, 52, 168),
		Rows = {
			{
				Name = "BossLevelRow",
				Order = 1,
				Title = "Increase Boss Level",
				Icon = BOSS_LEVEL_ICON,
				CardTop = Color3.fromRGB(196, 118, 255),
				CardBot = Color3.fromRGB(134, 58, 218),
				NeonBorder = Color3.fromRGB(228, 186, 255),
				InnerDarkBorder = Color3.fromRGB(68, 24, 118),
				BtnTop = Color3.fromRGB(212, 138, 255),
				BtnBot = Color3.fromRGB(148, 66, 228),
				BtnShadowColor = Color3.fromRGB(76, 28, 128),
				BtnBorder = Color3.fromRGB(58, 20, 102),
				Kind = "BossLevel",
				Currency = "BossHearts",
			},
			{
				Name = "GameSpeedRow",
				Order = 2,
				Title = "Increase Game Speed",
				Icon = SPEED_ARROW_ICON,
				NoOutline = true,
				CardTop = Color3.fromRGB(218, 134, 255),
				CardBot = Color3.fromRGB(154, 68, 226),
				NeonBorder = Color3.fromRGB(238, 198, 255),
				InnerDarkBorder = Color3.fromRGB(76, 26, 122),
				BtnTop = Color3.fromRGB(228, 152, 255),
				BtnBot = Color3.fromRGB(168, 76, 236),
				BtnShadowColor = Color3.fromRGB(84, 30, 134),
				BtnBorder = Color3.fromRGB(62, 22, 104),
				Kind = "GameSpeed",
				Currency = "Coins",
			},
		},
	},
	-- CENTER: HIJAU MUDA BOARD (Increase Roll Luck + Increase Roll Slots)
	{
		ModelName = "UpgradeStation_Green",
		BgColor = Color3.fromRGB(58, 144, 72),
		Rows = {
			{
				Name = "LuckRow",
				Order = 1,
				Title = "Increase Roll Luck",
				Icon = CLOVER_ICON,
				NoOutline = true,
				CardTop = Color3.fromRGB(134, 246, 142),
				CardBot = Color3.fromRGB(68, 198, 86),
				NeonBorder = Color3.fromRGB(204, 255, 206),
				InnerDarkBorder = Color3.fromRGB(32, 102, 42),
				BtnTop = Color3.fromRGB(152, 255, 158),
				BtnBot = Color3.fromRGB(72, 212, 88),
				BtnShadowColor = Color3.fromRGB(34, 118, 46),
				BtnBorder = Color3.fromRGB(22, 82, 30),
				Kind = "Luck",
			},
			{
				Name = "RollSlotsRow",
				Order = 2,
				Title = "Increase Roll Slots",
				Icon = PLAYER_SLOT_ICON,
				NoOutline = true,
				CardTop = Color3.fromRGB(112, 246, 198),
				CardBot = Color3.fromRGB(52, 188, 146),
				NeonBorder = Color3.fromRGB(192, 255, 232),
				InnerDarkBorder = Color3.fromRGB(24, 96, 74),
				BtnTop = Color3.fromRGB(134, 255, 212),
				BtnBot = Color3.fromRGB(58, 204, 158),
				BtnShadowColor = Color3.fromRGB(28, 112, 86),
				BtnBorder = Color3.fromRGB(18, 78, 58),
				Kind = "RollSlots",
			},
		},
	},
	-- RIGHT: BIRU MUDA BOARD (Increase Damage + Increase Coin Boost)
	{
		ModelName = "UpgradeStation_Blue",
		BgColor = Color3.fromRGB(56, 128, 194),
		Rows = {
			{
				Name = "DamageRow",
				Order = 1,
				Title = "Increase Damage",
				Icon = SWORD_ICON,
				NoOutline = true,
				CardTop = Color3.fromRGB(134, 218, 255),
				CardBot = Color3.fromRGB(68, 158, 242),
				NeonBorder = Color3.fromRGB(204, 240, 255),
				InnerDarkBorder = Color3.fromRGB(28, 78, 134),
				BtnTop = Color3.fromRGB(152, 228, 255),
				BtnBot = Color3.fromRGB(78, 174, 248),
				BtnShadowColor = Color3.fromRGB(34, 92, 156),
				BtnBorder = Color3.fromRGB(22, 64, 112),
				Kind = "Damage",
			},
			{
				Name = "CoinsRow",
				Order = 2,
				Title = "Increase Coins",
				Icon = COINS_STACK_ICON,
				NoOutline = true,
				CardTop = Color3.fromRGB(255, 226, 98),
				CardBot = Color3.fromRGB(234, 162, 42),
				NeonBorder = Color3.fromRGB(255, 248, 176),
				InnerDarkBorder = Color3.fromRGB(112, 68, 18),
				BtnTop = Color3.fromRGB(255, 240, 122),
				BtnBot = Color3.fromRGB(242, 174, 46),
				BtnShadowColor = Color3.fromRGB(142, 84, 18),
				BtnBorder = Color3.fromRGB(92, 52, 12),
				Kind = "Coins",
			},
			{
				Name = "BaseHpRow",
				Order = 3,
				Title = "Increase Base HP",
				Icon = HEALTH_ICON,
				NoOutline = true,
				CardTop = Color3.fromRGB(255, 132, 152),
				CardBot = Color3.fromRGB(218, 56, 86),
				NeonBorder = Color3.fromRGB(255, 206, 214),
				InnerDarkBorder = Color3.fromRGB(118, 24, 42),
				BtnTop = Color3.fromRGB(255, 152, 168),
				BtnBot = Color3.fromRGB(224, 64, 92),
				BtnShadowColor = Color3.fromRGB(132, 28, 48),
				BtnBorder = Color3.fromRGB(88, 18, 32),
				Kind = "BaseHp",
				Currency = "Coins",
			},
		},
	},
}

local function mountOnPlot(plotId: number)
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local plot = if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) else nil
	if not plot then return end

	-- If switched to a different plot, clear old mounted GUIs cleanly
	if boundPlotId ~= plotId then
		for _, g in ipairs(mountedGuis) do
			g:Destroy()
		end
		table.clear(mountedGuis)
		table.clear(mountedByModel)
		table.clear(rowRefs)
		boundPlotId = plotId
	end

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local mountedNew = false

	-- StreamingEnabled-safe per-board mount: mounts each board the instant it streams in!
	for _, spec in ipairs(BOARD_SPECS) do
		local upgStation = plot:FindFirstChild(spec.ModelName)
		local boardFace = if upgStation then upgStation:FindFirstChild("UpgradeBoardFace", true) else nil
		if boardFace and boardFace:IsA("BasePart") then
			-- Always ensure static Edit-mode PreviewBoardGui is disabled & non-blocking!
			for _, ch in ipairs(boardFace:GetChildren()) do
				if ch:IsA("SurfaceGui") then
					ch.Enabled = false
					ch.Active = false
				end
			end

			local existingSg = mountedByModel[spec.ModelName]
			if existingSg and existingSg.Parent == playerGui and existingSg.Adornee == boardFace then
				continue
			end
			if existingSg then
				existingSg:Destroy()
				mountedByModel[spec.ModelName] = nil
			end

			local is3Row = #spec.Rows >= 3
			local sg = Instance.new("SurfaceGui")
			sg.Name = "Interactive_" .. spec.ModelName
			sg.Adornee = boardFace
			sg.Face = Enum.NormalId.Front
			sg.Active = true
			sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			sg.CanvasSize = if is3Row then Vector2.new(640, 580) else Vector2.new(640, 380)
			sg.LightInfluence = 0
			sg.Brightness = 1.18
			sg.MaxDistance = 120
			sg.ResetOnSpawn = false
			sg.Parent = playerGui

			local root = Instance.new("Frame")
			root.Size = UDim2.fromScale(1, 1)
			root.BackgroundColor3 = spec.BgColor
			root.ClipsDescendants = true
			root.Parent = sg
			addStudOverlay(root, 0.055, if is3Row then 0.062 else 0.095, 0.72, 0)

			local rowsContainer = Instance.new("Frame")
			rowsContainer.Name = "Rows"
			rowsContainer.Size = UDim2.fromScale(0.94, 0.92)
			rowsContainer.Position = UDim2.fromScale(0.03, 0.04)
			rowsContainer.BackgroundTransparency = 1
			rowsContainer.ZIndex = 2
			rowsContainer.Parent = root

			local list = Instance.new("UIListLayout")
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.Padding = UDim.new(if is3Row then 0.036 else 0.06, 0)
			list.Parent = rowsContainer

			local rowH = if is3Row then 0.295 else 0.465
			for _, rSpec in ipairs(spec.Rows) do
				rowRefs[rSpec.Kind] = buildRow(rowsContainer, rSpec, rowH)
			end

			mountedByModel[spec.ModelName] = sg
			table.insert(mountedGuis, sg)
			mountedNew = true
		end
	end

	-- Re-apply latest profile immediately once streamed-in boards mount so button costs/colors are 100% live!
	if mountedNew and lastRenderedProfile then
		PlotBoardController.Render(lastRenderedProfile)
	end
	if not boardsVisibleForTutorial then
		PlotBoardController.SetTutorialBoardVisibility(false, false)
	end
end

-- Hide Upgrade Boards during early Strict Tutorial Steps (1-4) and pop them dramatically into view at Step 5!
function PlotBoardController.SetTutorialBoardVisibility(visible: boolean, animateReveal: boolean?)
	local wasVisible = boardsVisibleForTutorial
	boardsVisibleForTutorial = visible

	local pid = boundPlotId or Players.LocalPlayer:GetAttribute("AssignedPlotId")
	if type(pid) ~= "number" then return end
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local plot = if plots then plots:FindFirstChild("Plot_" .. tostring(pid)) else nil
	if not plot then return end

	local stationNames = { "UpgradeStation_Blue", "UpgradeStation_Green", "UpgradeStation_Red" }
	for _, sName in ipairs(stationNames) do
		local station = plot:FindFirstChild(sName)
		if station and station:IsA("Model") then
			if not boardRestPivots[station] then
				boardRestPivots[station] = station:GetPivot()
			end
			local restCF = boardRestPivots[station]

			for _, d in ipairs(station:GetDescendants()) do
				if d:IsA("BasePart") then
					if not savedPartVisuals[d] then
						savedPartVisuals[d] = { Transparency = d.Transparency, CanCollide = d.CanCollide }
					end
					if visible then
						d.Transparency = savedPartVisuals[d].Transparency
						d.CanCollide = savedPartVisuals[d].CanCollide
					else
						d.Transparency = 1
						d.CanCollide = false
					end
				elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
					if not visible then
						d.Enabled = false
					end
				end
			end

			local sg = mountedByModel[sName]
			if sg and sg.Parent then
				sg.Enabled = visible
				sg.Active = visible
			end

			-- Dramatic rise-from-the-ground + elastic bounce + sparkles when boards unlock on Step 5!
			if visible and not wasVisible and animateReveal then
				boardAnimTokens[station] = (boardAnimTokens[station] or 0) + 1
				local myToken = boardAnimTokens[station]
				station:PivotTo(restCF * CFrame.new(0, -11, 0))
				task.spawn(function()
					local dur = 0.62
					local t0 = os.clock()
					while station.Parent and boardAnimTokens[station] == myToken do
						local a = math.clamp((os.clock() - t0) / dur, 0, 1)
						-- Smooth Back-Out overshoot curve!
						local c1 = 1.70158
						local c3 = c1 + 1
						local u = a - 1
						local back = 1 + c3 * (u * u * u) + c1 * (u * u)
						local yOff = -11 * (1 - back)
						station:PivotTo(restCF * CFrame.new(0, yOff, 0))
						if a >= 1 then break end
						RunService.RenderStepped:Wait()
					end
					if station.Parent and boardAnimTokens[station] == myToken then
						station:PivotTo(restCF)
					end
				end)

				if sName == "UpgradeStation_Blue" then
					local face = station:FindFirstChild("UpgradeBoardFace", true)
					if face and face:IsA("BasePart") then
						local att = Instance.new("Attachment")
						att.Position = Vector3.new(0, 1.8, 0)
						att.Parent = face
						local pe = Instance.new("ParticleEmitter")
						pe.Texture = STAR_SPARKLE_TEX
						pe.Color = ColorSequence.new(Color3.fromRGB(255, 240, 118), Color3.fromRGB(118, 224, 255))
						pe.LightEmission = 0.75
						pe.Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.25),
							NumberSequenceKeypoint.new(0.45, 1.15),
							NumberSequenceKeypoint.new(1, 0),
						})
						pe.Lifetime = NumberRange.new(0.55, 1.0)
						pe.Speed = NumberRange.new(8, 18)
						pe.SpreadAngle = Vector2.new(80, 80)
						pe.Drag = 3
						pe.Rate = 0
						pe.Parent = att
						pe:Emit(28)
						Debris:AddItem(att, 1.5)
					end
				end
			elseif visible then
				station:PivotTo(restCF)
			end
		end
	end

	if visible and not wasVisible and animateReveal then
		SoundController.PlayUpgrade()
	end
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

	-- StreamingEnabled self-healing watcher: guarantees all 3 boards mount even if they stream in after spawn!
	task.spawn(function()
		while true do
			task.wait(0.6)
			local pid = player:GetAttribute("AssignedPlotId")
			if type(pid) == "number" then
				mountOnPlot(pid)
			end
		end
	end)
end

local function updateRowUI(kind: string, curLvl: number, balance: number, formatVal: (number) -> string)
	local ref = rowRefs[kind]
	if not ref then return end
	local maxLvl = Constants.GetMaxUpgradeLevel(kind)
	if curLvl >= maxLvl then
		-- When MAX: show ONLY the maxed multiplier value (e.g. "x15", "3.0x", "6"), sleek grey MAX button, hide currency icon!
		ref.MultLbl.Text = formatVal(curLvl)
		ref.CostLbl.Text = "MAX"
		ref.CostLbl.Size = UDim2.fromScale(0.96, 1)
		ref.CostLbl.Position = UDim2.fromScale(0.02, 0)
		ref.CostLbl.TextXAlignment = Enum.TextXAlignment.Center
		if ref.CurrencyWrap and ref.CurrencyWrap:IsA("GuiObject") then
			ref.CurrencyWrap.Visible = false
		end
		ref.BtnGrad.Color = ColorSequence.new(Color3.fromRGB(172, 182, 200), Color3.fromRGB(118, 128, 146))
		ref.BtnShadow.BackgroundColor3 = Color3.fromRGB(68, 76, 92)
		ref.BtnStroke.Color = Color3.fromRGB(36, 42, 54)
		ref.Btn.BackgroundTransparency = 0
	else
		local cost = Constants.GetUpgradeCost(kind, curLvl)
		ref.MultLbl.Text = string.format("%s → %s", formatVal(curLvl), formatVal(curLvl + 1))
		ref.CostLbl.Text = Constants.FormatNumber(cost)
		ref.CostLbl.Size = UDim2.fromScale(0.64, 1)
		ref.CostLbl.Position = UDim2.fromScale(0.02, 0)
		ref.CostLbl.TextXAlignment = Enum.TextXAlignment.Right
		if ref.CurrencyWrap and ref.CurrencyWrap:IsA("GuiObject") then
			ref.CurrencyWrap.Visible = true
		end
		if balance >= cost then
			-- Affordable -> Vibrant colored classic-stud button!
			ref.BtnGrad.Color = ColorSequence.new(ref.OrigBtnTop, ref.OrigBtnBot)
			ref.BtnShadow.BackgroundColor3 = ref.OrigShadow
			ref.BtnStroke.Color = ref.OrigBorder
		else
			-- Not enough currency -> Crisp grey classic-stud button!
			ref.BtnGrad.Color = ColorSequence.new(Color3.fromRGB(156, 164, 180), Color3.fromRGB(100, 108, 124))
			ref.BtnShadow.BackgroundColor3 = Color3.fromRGB(56, 62, 74)
			ref.BtnStroke.Color = Color3.fromRGB(32, 36, 46)
		end
		ref.Btn.BackgroundTransparency = 0
	end
end

function PlotBoardController.Render(profile: any)
	if profile then
		lastRenderedProfile = profile
	end
	local pid = Players.LocalPlayer:GetAttribute("AssignedPlotId")
	if type(pid) == "number" then
		mountOnPlot(pid)
	end
	if not profile then return end

	local coins = profile.Coins or 0
	local hearts = profile.BossHearts or 0
	local has2x = profile.Has2xSpeedPass == true
	-- Purple Left Board
	updateRowUI("BossLevel", profile.BossLevel or 1, hearts, function(n) return "Lv." .. tostring(n) end)
	updateRowUI("GameSpeed", profile.GameSpeedLevel or 1, coins, function(n) return string.format("%.2fx", Constants.GetGameSpeedMultiplier(n, has2x)) end)
	-- Green Right Board
	updateRowUI("Luck", profile.LuckLevel or 1, coins, function(n) return Constants.FormatMultiplier(Constants.GetLuckMultiplier(n)) end)
	updateRowUI("RollSlots", profile.RollSlotsLevel or 1, coins, function(n) return tostring(n) end)
	-- Tall Blue Center Board (3 Rows!)
	updateRowUI("Damage", profile.DamageLevel or 1, coins, function(n) return Constants.FormatMultiplier(Constants.GetDamageMultiplier(n)) end)
	updateRowUI("Coins", profile.CoinLevel or 1, coins, function(n) return Constants.FormatMultiplier(Constants.GetCoinMultiplier(n)) end)
	updateRowUI("BaseHp", profile.BaseHpLevel or 1, coins, function(n) return Constants.FormatNumber(Constants.GetBaseMaxHp(n)) .. " HP" end)
end

-- Physical 3D Upgrade Board Juice:
-- Success -> Board literally JUMPS UP with joyful bounce + star sparkles + button pop!
-- Failure -> Board shakes side-to-side + row button flashes red!
function PlotBoardController.PlayUpgradeFx(plotId: number, kind: string, success: boolean)
	local stationName = KIND_TO_STATION[kind]
	if not stationName then return end

	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local plot = if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) else nil
	local station = if plot then plot:FindFirstChild(stationName) else nil

	-- 1. Row button UI pop or red shake (for local player's mounted board)
	local ref = rowRefs[kind]
	if ref and ref.Btn and ref.Btn.Parent then
		local origCol = ref.Btn.BackgroundColor3
		if success then
			ref.Btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			TweenService:Create(ref.Btn, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = origCol,
			}):Play()
		else
			ref.Btn.BackgroundColor3 = Color3.fromRGB(255, 76, 76)
			TweenService:Create(ref.Btn, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = origCol,
			}):Play()
		end
	end

	-- 2. Physical 3D Board JUMPY bounce (success) or side-to-side SHAKE (fail)!
	if not station or not station:IsA("Model") then return end

	if not boardRestPivots[station] then
		boardRestPivots[station] = station:GetPivot()
	end
	local restCF = boardRestPivots[station]
	boardAnimTokens[station] = (boardAnimTokens[station] or 0) + 1
	local myToken = boardAnimTokens[station]

	if success then
		-- Emit crisp star sparkles right above the board!
		local face = station:FindFirstChild("UpgradeBoardFace")
		if face and face:IsA("BasePart") then
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(0, 1.5, 0)
			att.Parent = face
			local pe = Instance.new("ParticleEmitter")
			pe.Texture = STAR_SPARKLE_TEX
			pe.Color = ColorSequence.new(Color3.fromRGB(255, 242, 128), Color3.fromRGB(255, 255, 255))
			pe.LightEmission = 0.65
			pe.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(0.4, 0.85),
				NumberSequenceKeypoint.new(1, 0),
			})
			pe.Lifetime = NumberRange.new(0.45, 0.85)
			pe.Speed = NumberRange.new(6, 14)
			pe.SpreadAngle = Vector2.new(75, 75)
			pe.Drag = 3
			pe.Rate = 0
			pe.Parent = att
			pe:Emit(18)
			Debris:AddItem(att, 1.4)
		end

		-- Snappy 2-hop jumpy celebration animation!
		task.spawn(function()
			local dur = 0.44
			local t0 = os.clock()
			while station.Parent and boardAnimTokens[station] == myToken do
				local a = math.clamp((os.clock() - t0) / dur, 0, 1)
				local yOff = 0
				local pitch = 0
				if a < 0.62 then
					-- Big joyful main hop up & down!
					local u = a / 0.62
					yOff = math.sin(u * math.pi) * 1.95
					pitch = math.sin(u * math.pi * 2) * math.rad(3.2)
				else
					-- Cute secondary mini-bounce settle!
					local u = (a - 0.62) / 0.38
					yOff = math.sin(u * math.pi) * 0.46
					pitch = math.sin(u * math.pi) * math.rad(-1.4)
				end
				station:PivotTo(restCF * CFrame.new(0, yOff, 0) * CFrame.Angles(pitch, 0, 0))
				if a >= 1 then break end
				RunService.RenderStepped:Wait()
			end
			if station.Parent and boardAnimTokens[station] == myToken then
				station:PivotTo(restCF)
			end
		end)
	else
		-- Snappy side-to-side head shake on fail!
		task.spawn(function()
			local dur = 0.26
			local t0 = os.clock()
			while station.Parent and boardAnimTokens[station] == myToken do
				local a = math.clamp((os.clock() - t0) / dur, 0, 1)
				local decay = 1 - a
				local xShake = math.sin(a * math.pi * 5) * 0.58 * decay
				local roll = math.sin(a * math.pi * 5) * math.rad(2.2) * decay
				station:PivotTo(restCF * CFrame.new(xShake, 0, 0) * CFrame.Angles(0, 0, roll))
				if a >= 1 then break end
				RunService.RenderStepped:Wait()
			end
			if station.Parent and boardAnimTokens[station] == myToken then
				station:PivotTo(restCF)
			end
		end)
	end
end

return PlotBoardController
