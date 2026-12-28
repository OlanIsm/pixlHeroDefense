--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))
local SoundController = require(script.Parent:WaitForChild("SoundController"))

local UIBuilder = {}

-- Classic 1x1 Roblox Stud Pattern for ALL UI panels, cards, & buttons!
local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"

-- Verified High-Res Marketplace Icons (Berry Basic UI + Simulator Icon Pack)
local ICONS = {
	Play = "rbxassetid://104915011936755",
	Units = "rbxassetid://95338657327605",
	Summon = "rbxassetid://15402896733",     -- Glossy Gem Treasure Chest
	Store = "rbxassetid://132000942692847",  -- Glossy Shop Basket
	Areas = "rbxassetid://128940707580259",  -- Glossy Teleport Portal
	PurpleGem = "rbxassetid://15402880202",  -- Transparent outlined purple gem
	Coins = "rbxassetid://132123388448433",  -- Transparent outlined gold coins
	Trophy = "rbxassetid://122400187905753",
	SmallGem = "rbxassetid://15402880202",
	GemPile = "rbxassetid://15402885986",
	GemBag = "rbxassetid://15402892798",
	GemChest = "rbxassetid://15402896733",
	Gift = "rbxassetid://98765217070709",
	Upgrade = "rbxassetid://113532507482722",
	Home = "rbxassetid://100186608972356",
}

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function borderStroke(parent: Instance, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

local function textOutline(label: GuiObject, thickness: number?)
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(14, 16, 24)
	s.Thickness = thickness or 2.5
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = label
end

-- Stamps the classic tiled Roblox stud pattern inside any GUI frame/button/card!
local function addStudOverlay(parent: GuiObject, tilePx: number?, transparency: number?, radius: number?, tint: Color3?)
	local existing = parent:FindFirstChild("StudOverlay")
	if existing then existing:Destroy() end
	local overlay = Instance.new("ImageLabel")
	overlay.Name = "StudOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 1
	overlay.Image = STUD_UI_TEX
	overlay.ScaleType = Enum.ScaleType.Tile
	overlay.TileSize = UDim2.fromOffset(tilePx or 20, tilePx or 20)
	overlay.ImageColor3 = tint or Color3.fromRGB(0, 0, 0)
	overlay.ImageTransparency = transparency or 0.78
	overlay.ZIndex = 1
	overlay.Parent = parent
	if radius and radius > 0 then
		corner(overlay, radius)
	end
	return overlay
end

-- Helper to derive bright top & rich deep bottom vertical gradient from a base color (Stud Button look!)
local function addButtonGradient(parent: GuiObject, topCol: Color3, botCol: Color3?)
	local existing = parent:FindFirstChildOfClass("UIGradient")
	if existing then existing:Destroy() end
	local h, s, v = topCol:ToHSV()
	local brightTop = if botCol then topCol else Color3.fromHSV(h, math.clamp(s * 0.92, 0, 1), math.clamp(v * 1.15, 0, 1))
	local deepBot = botCol or Color3.fromHSV(h, math.clamp(s * 1.08, 0, 1), math.clamp(v * 0.76, 0, 1))
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(brightTop, deepBot)
	g.Rotation = 90
	g.Parent = parent
end

-- Attach a UIScale to any modal frame so we can spring-pop it open & closed smoothly!
local function ensureModalScale(frame: Frame): UIScale
	local existing = frame:FindFirstChild("PopupScale")
	if existing and existing:IsA("UIScale") then
		return existing
	end
	local sc = Instance.new("UIScale")
	sc.Name = "PopupScale"
	sc.Scale = 1
	sc.Parent = frame
	return sc
end

-- Live 3D Stud Minifigure Preview inside a ViewportFrame
local function createHeroViewport(parent: Instance, unitId: string, size: UDim2, pos: UDim2, locked: boolean?)
	local vp = Instance.new("ViewportFrame")
	vp.Name = "HeroPreview"
	vp.Size = size
	vp.Position = pos
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(185, 195, 215)
	vp.LightColor = Color3.fromRGB(255, 248, 232)
	vp.LightDirection = Vector3.new(-1, -1.4, -1)
	vp.ImageColor3 = if locked then Color3.fromRGB(45, 48, 60) else Color3.fromRGB(255, 255, 255)
	vp.Parent = parent

	local wm = Instance.new("WorldModel")
	wm.Parent = vp

	local hero = HeroModels.BuildCharacter(unitId, Vector3.new(0, 0, 0))
	hero.Parent = wm

	local cam = Instance.new("Camera")
	cam.FieldOfView = 36
	cam.CFrame = CFrame.lookAt(Vector3.new(3.2, 4.4, -7.8), Vector3.new(0, 3.1, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam

	return vp
end

-- Square Glossy Marketplace Nav Tile with Icon-Colored Outline + Spring Hover/Press!
local function makeGridTile(props: {
	Name: string,
	Label: string,
	IconImage: string,
	OutlineColor: Color3,
	TopColor: Color3,
	BottomColor: Color3,
	Order: number,
	Parent: Instance,
}): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = props.Name
	btn.LayoutOrder = props.Order
	btn.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.Parent = props.Parent
	corner(btn, 12)
	borderStroke(btn, props.OutlineColor, 4)

	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -6, 1, -6)
	inner.Position = UDim2.new(0, 3, 0, 3)
	inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	inner.Parent = btn
	corner(inner, 8)
	borderStroke(inner, Color3.fromRGB(16, 18, 26), 2.5)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(props.TopColor, props.BottomColor)
	grad.Rotation = 90
	grad.Parent = inner
	addStudOverlay(inner, 18, 0.78, 8, Color3.fromRGB(0, 0, 0))

	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.fromOffset(46, 46)
	icon.Position = UDim2.new(0.5, -23, 0, 4)
	icon.BackgroundTransparency = 1
	icon.Image = props.IconImage
	icon.ScaleType = Enum.ScaleType.Fit
	icon.ZIndex = 3
	icon.Parent = inner

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Label"
	lbl.Size = UDim2.new(1, -4, 0, 22)
	lbl.Position = UDim2.new(0, 2, 1, -24)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = props.Label
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextScaled = true
	lbl.ZIndex = 3
	lbl.Parent = inner
	textOutline(lbl, 2.4)

	local sc = Instance.new("UIScale")
	sc.Scale = 1
	sc.Parent = btn
	btn.MouseEnter:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.08 }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		SoundController.PlayClick()
		TweenService:Create(sc, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.93 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
	end)

	return btn
end

-- Borderless Clean Currency Indicator Row (Big Transparent Outlined Icon + Bold Outlined Number!)
local function makeCleanStatRow(parent: Instance, name: string, iconImage: string, textColor: Color3, initialText: string, order: number, iconSize: number?): TextLabel
	local sz = iconSize or 48
	local row = Instance.new("Frame")
	row.Name = name
	row.LayoutOrder = order
	row.Size = UDim2.fromOffset(200, sz + 4)
	row.BackgroundTransparency = 1
	row.Parent = parent

	for _, off in ipairs({ Vector2.new(-2, 0), Vector2.new(2, 0), Vector2.new(0, -2), Vector2.new(0, 2) }) do
		local outlineIco = Instance.new("ImageLabel")
		outlineIco.Size = UDim2.fromOffset(sz, sz)
		outlineIco.Position = UDim2.new(0, off.X, 0.5, -sz / 2 + off.Y)
		outlineIco.BackgroundTransparency = 1
		outlineIco.Image = iconImage
		outlineIco.ImageColor3 = Color3.fromRGB(16, 16, 24)
		outlineIco.ScaleType = Enum.ScaleType.Fit
		outlineIco.ZIndex = 1
		outlineIco.Parent = row
	end

	local ico = Instance.new("ImageLabel")
	ico.Name = "Icon"
	ico.Size = UDim2.fromOffset(sz, sz)
	ico.Position = UDim2.new(0, 0, 0.5, -sz / 2)
	ico.BackgroundTransparency = 1
	ico.Image = iconImage
	ico.ScaleType = Enum.ScaleType.Fit
	ico.ZIndex = 2
	ico.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Value"
	lbl.Size = UDim2.new(1, -(sz + 10), 0, 38)
	lbl.Position = UDim2.new(0, sz + 10, 0.5, -19)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = initialText
	lbl.TextColor3 = textColor
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextScaled = true
	lbl.ZIndex = 2
	lbl.Parent = row
	textOutline(lbl, 3.2)

	return lbl
end

local function makeButton(props: {
	Name: string,
	Text: string,
	Size: UDim2,
	Position: UDim2?,
	Color: Color3,
	BottomColor: Color3?,
	OutlineColor: Color3?,
	Parent: Instance,
	Order: number?,
}): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = props.Name
	btn.Size = props.Size
	if props.Position then btn.Position = props.Position end
	if props.Order then btn.LayoutOrder = props.Order end
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.FredokaOne
	btn.Text = props.Text
	btn.TextTransparency = 1
	btn.AutoButtonColor = true
	btn.ClipsDescendants = true
	btn.Parent = props.Parent
	corner(btn, 12)
	borderStroke(btn, props.OutlineColor or Color3.fromRGB(18, 22, 34), 3.8)
	addButtonGradient(btn, props.Color, props.BottomColor)
	addStudOverlay(btn, 18, 0.76, 12, Color3.fromRGB(0, 0, 0))

	-- Crisp FredokaOne label above StudOverlay (auto-syncs whenever btn.Text changes!)
	local btnLabel = Instance.new("TextLabel")
	btnLabel.Name = "BtnText"
	btnLabel.Size = UDim2.new(1, -16, 1, -8)
	btnLabel.Position = UDim2.new(0, 8, 0, 4)
	btnLabel.BackgroundTransparency = 1
	btnLabel.Font = Enum.Font.FredokaOne
	btnLabel.Text = props.Text
	btnLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	btnLabel.TextScaled = true
	btnLabel.ZIndex = 3
	btnLabel.Parent = btn
	textOutline(btnLabel, 3.0)

	btn:GetPropertyChangedSignal("Text"):Connect(function()
		btnLabel.Text = btn.Text
	end)

	local sc = Instance.new("UIScale")
	sc.Scale = 1
	sc.Parent = btn
	btn.MouseEnter:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		SoundController.PlayClick()
		TweenService:Create(sc, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.94 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.03 }):Play()
	end)

	return btn
end

local CARD_GRADIENTS: { [string]: { Color3 } } = {
	Common = { Color3.fromRGB(154, 174, 202), Color3.fromRGB(98, 114, 142) },
	Rare = { Color3.fromRGB(82, 186, 255), Color3.fromRGB(36, 112, 212) },
	Epic = { Color3.fromRGB(214, 112, 255), Color3.fromRGB(132, 48, 198) },
	Legendary = { Color3.fromRGB(255, 218, 78), Color3.fromRGB(238, 134, 32) },
}

function UIBuilder.Create(callbacks: {
	OnAction: (action: string, arg: any?) -> (),
	OnToggleCamera: () -> (),
	OnSummonQuick: () -> (),
	OnCloseInspector: () -> (),
	OnGachaRevealFx: (() -> ())?,
})
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local existing = playerGui:FindFirstChild("PixelHeroesUI")
	if existing then existing:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PixelHeroesUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	-- Soft Dark Vignette Backdrop behind open Modals (Edge-to-edge, click outside to close!)
	local modalBackdrop = Instance.new("TextButton")
	modalBackdrop.Name = "ModalBackdrop"
	modalBackdrop.Size = UDim2.new(1, 0, 1, 100)
	modalBackdrop.Position = UDim2.new(0, 0, 0, -60)
	modalBackdrop.BackgroundColor3 = Color3.fromRGB(10, 12, 22)
	modalBackdrop.BackgroundTransparency = 1
	modalBackdrop.Text = ""
	modalBackdrop.AutoButtonColor = false
	modalBackdrop.Visible = false
	modalBackdrop.ZIndex = 4
	modalBackdrop.Parent = gui

	-- ============================================================
	-- STAGE TOP BAR
	-- ============================================================
	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, -24, 0, 54)
	topBar.Position = UDim2.new(0, 12, 0, 10)
	topBar.BackgroundTransparency = 1
	topBar.Visible = false
	topBar.Parent = gui

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Horizontal
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topLayout.Padding = UDim.new(0, 24)
	topLayout.Parent = topBar

	local coinsLbl = makeCleanStatRow(topBar, "CoinsStat", ICONS.Coins, Color3.fromRGB(255, 224, 72), "150", 1, 44)
	local stageGemsLbl = makeCleanStatRow(topBar, "StageGemsStat", ICONS.PurpleGem, Color3.fromRGB(208, 134, 255), "300", 2, 44)

	local hpLbl = Instance.new("TextLabel")
	hpLbl.Name = "HPStat"
	hpLbl.LayoutOrder = 3
	hpLbl.Size = UDim2.fromOffset(135, 38)
	hpLbl.BackgroundTransparency = 1
	hpLbl.Font = Enum.Font.FredokaOne
	hpLbl.Text = "❤️ 20/20"
	hpLbl.TextColor3 = Color3.fromRGB(255, 108, 118)
	hpLbl.TextScaled = true
	hpLbl.Parent = topBar
	textOutline(hpLbl, 3)

	local waveLbl = Instance.new("TextLabel")
	waveLbl.Name = "WaveStat"
	waveLbl.LayoutOrder = 4
	waveLbl.Size = UDim2.fromOffset(170, 38)
	waveLbl.BackgroundTransparency = 1
	waveLbl.Font = Enum.Font.FredokaOne
	waveLbl.Text = "Wave 0/10"
	waveLbl.TextColor3 = Color3.fromRGB(168, 224, 255)
	waveLbl.TextScaled = true
	waveLbl.Parent = topBar
	textOutline(waveLbl, 3)

	-- ============================================================
	-- LOBBY TOP-CENTER QUICK ACTION BUTTONS: GREEN "EQUIP BEST" & BLUE "BASE"
	-- ============================================================
	local lobbyTopCenter = Instance.new("Frame")
	lobbyTopCenter.Name = "LobbyTopCenter"
	lobbyTopCenter.AnchorPoint = Vector2.new(0.5, 0)
	lobbyTopCenter.Size = UDim2.fromOffset(336, 54)
	lobbyTopCenter.Position = UDim2.new(0.5, 0, 0, 10)
	lobbyTopCenter.BackgroundTransparency = 1
	lobbyTopCenter.Parent = gui

	local ltcLayout = Instance.new("UIListLayout")
	ltcLayout.FillDirection = Enum.FillDirection.Horizontal
	ltcLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	ltcLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	ltcLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ltcLayout.Padding = UDim.new(0, 14)
	ltcLayout.Parent = lobbyTopCenter

	local equipBestBtn = makeButton({
		Name = "EquipBestBtn",
		Text = "Equip Best",
		Size = UDim2.fromOffset(168, 48),
		Color = Color3.fromRGB(92, 246, 98),
		BottomColor = Color3.fromRGB(32, 174, 46),
		OutlineColor = Color3.fromRGB(16, 44, 18),
		Parent = lobbyTopCenter,
		Order = 1,
	})
	local backToBaseBtn = makeButton({
		Name = "BackToBaseBtn",
		Text = "Base",
		Size = UDim2.fromOffset(148, 48),
		Color = Color3.fromRGB(54, 224, 255),
		BottomColor = Color3.fromRGB(26, 114, 244),
		OutlineColor = Color3.fromRGB(14, 28, 62),
		Parent = lobbyTopCenter,
		Order = 2,
	})

	-- ============================================================
	-- LOBBY LEFT PANEL: 2x3 Marketplace Icon Grid + Big Borderless Purple Gems & Coins
	-- ============================================================
	local lobbyLeft = Instance.new("Frame")
	lobbyLeft.Name = "LobbyLeft"
	lobbyLeft.Size = UDim2.fromOffset(210, 420)
	lobbyLeft.Position = UDim2.new(0, 16, 0.5, -210)
	lobbyLeft.BackgroundTransparency = 1
	lobbyLeft.Parent = gui

	local navGrid = Instance.new("Frame")
	navGrid.Name = "NavGrid"
	navGrid.Size = UDim2.fromOffset(172, 266)
	navGrid.BackgroundTransparency = 1
	navGrid.Parent = lobbyLeft

	local navGridLayout = Instance.new("UIGridLayout")
	navGridLayout.CellSize = UDim2.fromOffset(80, 82)
	navGridLayout.CellPadding = UDim2.fromOffset(10, 10)
	navGridLayout.FillDirection = Enum.FillDirection.Horizontal
	navGridLayout.FillDirectionMaxCells = 2
	navGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	navGridLayout.Parent = navGrid

	local playNavBtn = makeGridTile({ Name = "PlayTile", Label = "Play", IconImage = ICONS.Play, OutlineColor = Color3.fromRGB(92, 245, 118), TopColor = Color3.fromRGB(72, 206, 92), BottomColor = Color3.fromRGB(32, 134, 54), Order = 1, Parent = navGrid })
	local unitsNavBtn = makeGridTile({ Name = "UnitsTile", Label = "Units", IconImage = ICONS.Units, OutlineColor = Color3.fromRGB(82, 206, 255), TopColor = Color3.fromRGB(68, 174, 248), BottomColor = Color3.fromRGB(30, 96, 198), Order = 2, Parent = navGrid })
	local summonNavBtn = makeGridTile({ Name = "SummonTile", Label = "Summon", IconImage = ICONS.Summon, OutlineColor = Color3.fromRGB(204, 112, 255), TopColor = Color3.fromRGB(178, 86, 244), BottomColor = Color3.fromRGB(106, 38, 182), Order = 3, Parent = navGrid })
	local storeNavBtn = makeGridTile({ Name = "StoreTile", Label = "Store", IconImage = ICONS.Store, OutlineColor = Color3.fromRGB(255, 102, 168), TopColor = Color3.fromRGB(246, 84, 148), BottomColor = Color3.fromRGB(176, 36, 94), Order = 4, Parent = navGrid })
	local areasNavBtn = makeGridTile({ Name = "AreasTile", Label = "Areas", IconImage = ICONS.Areas, OutlineColor = Color3.fromRGB(255, 198, 66), TopColor = Color3.fromRGB(248, 174, 52), BottomColor = Color3.fromRGB(194, 102, 28), Order = 5, Parent = navGrid })

	local statsStack = Instance.new("Frame")
	statsStack.Name = "StatsStack"
	statsStack.Size = UDim2.fromOffset(205, 118)
	statsStack.Position = UDim2.new(0, 0, 0, 294)
	statsStack.BackgroundTransparency = 1
	statsStack.Parent = lobbyLeft

	local statsLayout = Instance.new("UIListLayout")
	statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	statsLayout.Padding = UDim.new(0, 8)
	statsLayout.Parent = statsStack

	local gemsRow = makeCleanStatRow(statsStack, "PurpleGemsStat", ICONS.PurpleGem, Color3.fromRGB(218, 138, 255), "300", 1, 50)
	local lobbyCoinsRow = makeCleanStatRow(statsStack, "LobbyCoinsStat", ICONS.Coins, Color3.fromRGB(255, 224, 72), "500", 2, 50)

	-- ============================================================
	-- LOBBY BOTTOM 6-SLOT PARTY NAVBAR
	-- ============================================================
	local lobbyPartyBar = Instance.new("Frame")
	lobbyPartyBar.Name = "LobbyPartyBar"
	lobbyPartyBar.Size = UDim2.fromOffset(520, 96)
	lobbyPartyBar.Position = UDim2.new(0.5, -260, 1, -108)
	lobbyPartyBar.BackgroundColor3 = Color3.fromRGB(28, 36, 54)
	lobbyPartyBar.BackgroundTransparency = 0.08
	lobbyPartyBar.Parent = gui
	corner(lobbyPartyBar, 16)
	borderStroke(lobbyPartyBar, Color3.fromRGB(18, 22, 34), 4.2)
	addStudOverlay(lobbyPartyBar, 22, 0.86, 16, Color3.fromRGB(255, 255, 255))

	local lobbyPartySlots = Instance.new("Frame")
	lobbyPartySlots.Name = "Slots"
	lobbyPartySlots.Size = UDim2.new(1, -20, 1, -14)
	lobbyPartySlots.Position = UDim2.new(0, 10, 0, 7)
	lobbyPartySlots.BackgroundTransparency = 1
	lobbyPartySlots.ZIndex = 2
	lobbyPartySlots.Parent = lobbyPartyBar

	local lpsLayout = Instance.new("UIListLayout")
	lpsLayout.FillDirection = Enum.FillDirection.Horizontal
	lpsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lpsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	lpsLayout.Padding = UDim.new(0, 8)
	lpsLayout.Parent = lobbyPartySlots

	-- ============================================================
	-- STAGE CONTROLS (Top-Right & Bottom 6-Slot Party + Summon Dock)
	-- ============================================================
	local stageRight = Instance.new("Frame")
	stageRight.Name = "StageRight"
	stageRight.Size = UDim2.fromOffset(156, 256)
	stageRight.Position = UDim2.new(1, -172, 0, 74)
	stageRight.BackgroundTransparency = 1
	stageRight.Visible = false
	stageRight.Parent = gui

	local srLayout = Instance.new("UIListLayout")
	srLayout.SortOrder = Enum.SortOrder.LayoutOrder
	srLayout.Padding = UDim.new(0, 8)
	srLayout.Parent = stageRight

	local startWaveBtn = makeButton({ Name = "StartWaveBtn", Text = "START WAVE", Size = UDim2.fromOffset(152, 46), Color = Color3.fromRGB(72, 204, 86), OutlineColor = Color3.fromRGB(142, 255, 152), Parent = stageRight, Order = 1 })
	local speedBtn = makeButton({ Name = "SpeedBtn", Text = "SPEED: 1x", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(245, 166, 46), OutlineColor = Color3.fromRGB(255, 218, 108), Parent = stageRight, Order = 2 })
	local autoBtn = makeButton({ Name = "AutoBtn", Text = "AUTO: OFF", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(118, 128, 148), OutlineColor = Color3.fromRGB(178, 190, 212), Parent = stageRight, Order = 3 })
	local camBtn = makeButton({ Name = "CamBtn", Text = "CAM: TD", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(76, 146, 238), OutlineColor = Color3.fromRGB(134, 204, 255), Parent = stageRight, Order = 4 })
	local lobbyBtn = makeButton({ Name = "LobbyBtn", Text = "LOBBY", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(224, 78, 86), OutlineColor = Color3.fromRGB(255, 134, 142), Parent = stageRight, Order = 5 })

	local stageBottom = Instance.new("Frame")
	stageBottom.Name = "StageBottom"
	stageBottom.Size = UDim2.fromOffset(724, 108)
	stageBottom.Position = UDim2.new(0.5, -362, 1, -120)
	stageBottom.BackgroundColor3 = Color3.fromRGB(28, 36, 54)
	stageBottom.BackgroundTransparency = 0.06
	stageBottom.Visible = false
	stageBottom.Parent = gui
	corner(stageBottom, 16)
	borderStroke(stageBottom, Color3.fromRGB(18, 22, 34), 4.2)
	addStudOverlay(stageBottom, 22, 0.86, 16, Color3.fromRGB(255, 255, 255))

	local partySlotsFrame = Instance.new("Frame")
	partySlotsFrame.Name = "PartySlots"
	partySlotsFrame.Size = UDim2.new(0, 496, 1, -16)
	partySlotsFrame.Position = UDim2.new(0, 12, 0, 8)
	partySlotsFrame.BackgroundTransparency = 1
	partySlotsFrame.ZIndex = 2
	partySlotsFrame.Parent = stageBottom

	local psLayout = Instance.new("UIListLayout")
	psLayout.FillDirection = Enum.FillDirection.Horizontal
	psLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	psLayout.Padding = UDim.new(0, 8)
	psLayout.Parent = partySlotsFrame

	local quickSummonBtn = makeButton({ Name = "QuickSummonBtn", Text = "SUMMON\n50 Gold", Size = UDim2.new(0, 194, 1, -16), Position = UDim2.new(1, -206, 0, 8), Color = Color3.fromRGB(76, 206, 92), OutlineColor = Color3.fromRGB(148, 255, 162), Parent = stageBottom })

	-- ============================================================
	-- TOWER INSPECTOR POPUP (Spring Animated!)
	-- ============================================================
	local inspector = Instance.new("Frame")
	inspector.Name = "TowerInspector"
	inspector.Size = UDim2.fromOffset(252, 212)
	inspector.Position = UDim2.new(0, 16, 1, -228)
	inspector.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
	inspector.Visible = false
	inspector.ZIndex = 6
	inspector.Parent = gui
	corner(inspector, 14)
	borderStroke(inspector, Color3.fromRGB(255, 206, 68), 3.8)
	addStudOverlay(inspector, 22, 0.86, 14, Color3.fromRGB(255, 255, 255))
	local inspScale = ensureModalScale(inspector)

	local inspTitle = Instance.new("TextLabel")
	inspTitle.Size = UDim2.new(1, -46, 0, 32)
	inspTitle.Position = UDim2.new(0, 12, 0, 8)
	inspTitle.BackgroundTransparency = 1
	inspTitle.Font = Enum.Font.FredokaOne
	inspTitle.Text = "Hero Lv.1"
	inspTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	inspTitle.TextXAlignment = Enum.TextXAlignment.Left
	inspTitle.TextScaled = true
	inspTitle.Parent = inspector
	textOutline(inspTitle, 2)

	local inspClose = makeButton({ Name = "Close", Text = "X", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -38, 0, 8), Color = Color3.fromRGB(215, 70, 76), Parent = inspector })

	local inspStats = Instance.new("TextLabel")
	inspStats.Size = UDim2.new(1, -24, 0, 68)
	inspStats.Position = UDim2.new(0, 12, 0, 44)
	inspStats.BackgroundTransparency = 1
	inspStats.Font = Enum.Font.GothamBold
	inspStats.Text = ""
	inspStats.TextColor3 = Color3.fromRGB(214, 228, 248)
	inspStats.TextXAlignment = Enum.TextXAlignment.Left
	inspStats.TextYAlignment = Enum.TextYAlignment.Top
	inspStats.TextWrapped = true
	inspStats.TextSize = 14
	inspStats.Parent = inspector

	local upgradeBtn = makeButton({ Name = "UpgradeBtn", Text = "UPGRADE", Size = UDim2.new(1, -24, 0, 40), Position = UDim2.new(0, 12, 0, 114), Color = Color3.fromRGB(68, 198, 92), Parent = inspector })
	local sellBtn = makeButton({ Name = "SellBtn", Text = "SELL", Size = UDim2.new(1, -24, 0, 38), Position = UDim2.new(0, 12, 0, 162), Color = Color3.fromRGB(224, 82, 82), Parent = inspector })

	-- ============================================================
	-- MODAL 1: HERO SUMMON (GACHA) MODAL
	-- ============================================================
	local gachaModal = Instance.new("Frame")
	gachaModal.Name = "GachaModal"
	gachaModal.Size = UDim2.fromOffset(620, 470)
	gachaModal.Position = UDim2.new(0.5, -310, 0.5, -235)
	gachaModal.BackgroundColor3 = Color3.fromRGB(36, 28, 62)
	gachaModal.Visible = false
	gachaModal.ZIndex = 6
	gachaModal.Parent = gui
	corner(gachaModal, 18)
	borderStroke(gachaModal, Color3.fromRGB(204, 112, 255), 4.5)
	addStudOverlay(gachaModal, 24, 0.86, 18, Color3.fromRGB(255, 255, 255))
	ensureModalScale(gachaModal)

	local gTitle = Instance.new("TextLabel")
	gTitle.Size = UDim2.new(1, -70, 0, 42)
	gTitle.Position = UDim2.new(0, 18, 0, 10)
	gTitle.BackgroundTransparency = 1
	gTitle.Font = Enum.Font.FredokaOne
	gTitle.Text = "HERO SUMMON GACHA"
	gTitle.TextColor3 = Color3.fromRGB(224, 152, 255)
	gTitle.TextXAlignment = Enum.TextXAlignment.Left
	gTitle.TextScaled = true
	gTitle.Parent = gachaModal
	textOutline(gTitle, 2.5)

	local gClose = makeButton({ Name = "CloseGacha", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = gachaModal })

	local oddsGrid = Instance.new("Frame")
	oddsGrid.Size = UDim2.new(1, -32, 0, 286)
	oddsGrid.Position = UDim2.new(0, 16, 0, 58)
	oddsGrid.BackgroundTransparency = 1
	oddsGrid.Parent = gachaModal

	local oddsLayout = Instance.new("UIGridLayout")
	oddsLayout.CellSize = UDim2.fromOffset(188, 138)
	oddsLayout.CellPadding = UDim2.fromOffset(10, 10)
	oddsLayout.Parent = oddsGrid

	for _, unit in ipairs(Units.List) do
		local card = Instance.new("Frame")
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.Parent = oddsGrid
		corner(card, 12)
		borderStroke(card, Color3.fromRGB(16, 18, 26), 3.5)

		local cg = Instance.new("UIGradient")
		local cols = CARD_GRADIENTS[unit.Rarity] or CARD_GRADIENTS.Common
		cg.Color = ColorSequence.new(cols[1], cols[2])
		cg.Rotation = 90
		cg.Parent = card
		addStudOverlay(card, 18, 0.78, 12, Color3.fromRGB(0, 0, 0))

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -8, 0, 24)
		nameLbl.Position = UDim2.new(0, 4, 0, 2)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.FredokaOne
		nameLbl.Text = unit.Name
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.TextScaled = true
		nameLbl.ZIndex = 3
		nameLbl.Parent = card
		textOutline(nameLbl, 2.2)

		createHeroViewport(card, unit.Id, UDim2.new(1, -12, 0, 82), UDim2.new(0, 6, 0, 22), false)

		local oddLbl = Instance.new("TextLabel")
		oddLbl.Size = UDim2.new(1, -8, 0, 26)
		oddLbl.Position = UDim2.new(0, 4, 1, -28)
		oddLbl.BackgroundTransparency = 1
		oddLbl.Font = Enum.Font.FredokaOne
		oddLbl.Text = string.format("%s • %.1f%%", unit.Rarity, unit.Odds)
		oddLbl.TextColor3 = Color3.fromRGB(255, 246, 198)
		oddLbl.TextScaled = true
		oddLbl.ZIndex = 3
		oddLbl.Parent = card
		textOutline(oddLbl, 2.2)
	end

	local gachaResultBox = Instance.new("TextLabel")
	gachaResultBox.Size = UDim2.new(1, -32, 0, 40)
	gachaResultBox.Position = UDim2.new(0, 16, 0, 354)
	gachaResultBox.BackgroundColor3 = Color3.fromRGB(16, 16, 32)
	gachaResultBox.Font = Enum.Font.FredokaOne
	gachaResultBox.Text = "Open the Giant Amethyst Chest to unlock Classic Stud Heroes!"
	gachaResultBox.TextColor3 = Color3.fromRGB(255, 232, 118)
	gachaResultBox.TextWrapped = true
	gachaResultBox.TextScaled = true
	gachaResultBox.Parent = gachaModal
	corner(gachaResultBox, 10)

	local roll1Btn = makeButton({ Name = "Roll1Btn", Text = string.format("ROLL 1x (%d Gems)", Constants.GACHA_SINGLE_COST), Size = UDim2.fromOffset(280, 54), Position = UDim2.new(0, 16, 1, -66), Color = Color3.fromRGB(64, 176, 255), OutlineColor = Color3.fromRGB(142, 220, 255), Parent = gachaModal })
	local roll5Btn = makeButton({ Name = "Roll5Btn", Text = string.format("ROLL 5x (%d Gems)", Constants.GACHA_MULTI_COST), Size = UDim2.fromOffset(280, 54), Position = UDim2.new(1, -296, 1, -66), Color = Color3.fromRGB(186, 86, 248), OutlineColor = Color3.fromRGB(232, 164, 255), Parent = gachaModal })

	-- ============================================================
	-- EPIC GACHA ROLL REVEAL POP-UP OVERLAY (Animated Card-by-Card Reveal!)
	-- ============================================================
	local revealModal = Instance.new("Frame")
	revealModal.Name = "GachaRevealModal"
	revealModal.Size = UDim2.fromOffset(660, 340)
	revealModal.Position = UDim2.new(0.5, -330, 0.5, -170)
	revealModal.BackgroundColor3 = Color3.fromRGB(30, 26, 56)
	revealModal.Visible = false
	revealModal.ZIndex = 12
	revealModal.Parent = gui
	corner(revealModal, 20)
	local revealStroke = Instance.new("UIStroke")
	revealStroke.Color = Color3.fromRGB(255, 214, 72)
	revealStroke.Thickness = 5
	revealStroke.Parent = revealModal
	addStudOverlay(revealModal, 24, 0.86, 20, Color3.fromRGB(255, 255, 255))
	ensureModalScale(revealModal)

	local revealTitle = Instance.new("TextLabel")
	revealTitle.Size = UDim2.new(1, -24, 0, 48)
	revealTitle.Position = UDim2.new(0, 12, 0, 12)
	revealTitle.BackgroundTransparency = 1
	revealTitle.Font = Enum.Font.FredokaOne
	revealTitle.Text = "HEROES SUMMONED!"
	revealTitle.TextColor3 = Color3.fromRGB(255, 226, 92)
	revealTitle.TextScaled = true
	revealTitle.Parent = revealModal
	textOutline(revealTitle, 3)

	local revealRow = Instance.new("Frame")
	revealRow.Size = UDim2.new(1, -28, 0, 190)
	revealRow.Position = UDim2.new(0, 14, 0, 68)
	revealRow.BackgroundTransparency = 1
	revealRow.Parent = revealModal

	local revealLayout = Instance.new("UIListLayout")
	revealLayout.FillDirection = Enum.FillDirection.Horizontal
	revealLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	revealLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	revealLayout.Padding = UDim.new(0, 10)
	revealLayout.Parent = revealRow

	local revealOkBtn = makeButton({ Name = "RevealOkBtn", Text = "AWESOME!", Size = UDim2.fromOffset(220, 50), Position = UDim2.new(0.5, -110, 1, -66), Color = Color3.fromRGB(76, 208, 92), OutlineColor = Color3.fromRGB(154, 255, 166), Parent = revealModal })

	-- ============================================================
	-- MODAL 2: MY UNITS & PARTY MODAL
	-- ============================================================
	local partyModal = Instance.new("Frame")
	partyModal.Name = "PartyModal"
	partyModal.Size = UDim2.fromOffset(620, 420)
	partyModal.Position = UDim2.new(0.5, -310, 0.5, -210)
	partyModal.BackgroundColor3 = Color3.fromRGB(208, 152, 68)
	partyModal.Visible = false
	partyModal.ZIndex = 6
	partyModal.Parent = gui
	corner(partyModal, 18)
	borderStroke(partyModal, Color3.fromRGB(56, 36, 16), 4.5)
	addStudOverlay(partyModal, 24, 0.78, 18, Color3.fromRGB(0, 0, 0))
	ensureModalScale(partyModal)

	local pTitle = Instance.new("TextLabel")
	pTitle.Size = UDim2.new(1, -70, 0, 40)
	pTitle.Position = UDim2.new(0, 18, 0, 10)
	pTitle.BackgroundTransparency = 1
	pTitle.Font = Enum.Font.FredokaOne
	pTitle.Text = "MY UNITS & PARTY (Max 6)"
	pTitle.TextColor3 = Color3.fromRGB(146, 224, 255)
	pTitle.TextXAlignment = Enum.TextXAlignment.Left
	pTitle.TextScaled = true
	pTitle.Parent = partyModal
	textOutline(pTitle, 2.5)

	local pClose = makeButton({ Name = "CloseParty", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = partyModal })

	local partyHint = Instance.new("TextLabel")
	partyHint.Size = UDim2.new(1, -32, 0, 24)
	partyHint.Position = UDim2.new(0, 18, 0, 54)
	partyHint.BackgroundTransparency = 1
	partyHint.Font = Enum.Font.GothamBold
	partyHint.Text = "Click owned units to equip/unequip. Stage Summon picks randomly from your Party!"
	partyHint.TextColor3 = Color3.fromRGB(255, 246, 214)
	partyHint.TextXAlignment = Enum.TextXAlignment.Left
	partyHint.TextScaled = true
	partyHint.ZIndex = 3
	partyHint.Parent = partyModal
	textOutline(partyHint, 1.8)

	local partyGrid = Instance.new("Frame")
	partyGrid.Size = UDim2.new(1, -32, 0, 318)
	partyGrid.Position = UDim2.new(0, 16, 0, 86)
	partyGrid.BackgroundTransparency = 1
	partyGrid.Parent = partyModal

	local pGridLayout = Instance.new("UIGridLayout")
	pGridLayout.CellSize = UDim2.fromOffset(188, 152)
	pGridLayout.CellPadding = UDim2.fromOffset(10, 10)
	pGridLayout.Parent = partyGrid

	local unitCardRefs: { [string]: { Card: TextButton, Status: TextLabel, Stroke: UIStroke, Viewport: ViewportFrame } } = {}
	for _, unit in ipairs(Units.List) do
		local card = Instance.new("TextButton")
		card.Name = "Card_" .. unit.Id
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.Text = ""
		card.Parent = partyGrid
		corner(card, 12)

		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(16, 18, 26)
		st.Thickness = 4
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = card

		local cg = Instance.new("UIGradient")
		local cols = CARD_GRADIENTS[unit.Rarity] or CARD_GRADIENTS.Common
		cg.Color = ColorSequence.new(cols[1], cols[2])
		cg.Rotation = 90
		cg.Parent = card
		addStudOverlay(card, 18, 0.78, 12, Color3.fromRGB(0, 0, 0))

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(1, -8, 0, 24)
		nm.Position = UDim2.new(0, 4, 0, 2)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.FredokaOne
		nm.Text = unit.Name
		nm.TextColor3 = Color3.fromRGB(255, 255, 255)
		nm.TextScaled = true
		nm.ZIndex = 3
		nm.Parent = card
		textOutline(nm, 2.2)

		local vp = createHeroViewport(card, unit.Id, UDim2.new(1, -12, 0, 88), UDim2.new(0, 6, 0, 24), false)

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Size = UDim2.new(1, -10, 0, 28)
		statusLbl.Position = UDim2.new(0, 5, 1, -32)
		statusLbl.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
		statusLbl.BackgroundTransparency = 0.25
		statusLbl.Font = Enum.Font.FredokaOne
		statusLbl.Text = "LOCKED"
		statusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		statusLbl.TextScaled = true
		statusLbl.ZIndex = 3
		statusLbl.Parent = card
		corner(statusLbl, 6)
		textOutline(statusLbl, 2)

		card.MouseButton1Click:Connect(function()
			SoundController.PlayClick()
			callbacks.OnAction("ToggleParty", unit.Id)
		end)

		unitCardRefs[unit.Id] = { Card = card, Status = statusLbl, Stroke = st, Viewport = vp }
	end

	-- ============================================================
	-- MODAL 3: AREAS FAST-TELEPORT POPUP
	-- ============================================================
	local areasModal = Instance.new("Frame")
	areasModal.Name = "AreasModal"
	areasModal.Size = UDim2.fromOffset(480, 360)
	areasModal.Position = UDim2.new(0.5, -240, 0.5, -180)
	areasModal.BackgroundColor3 = Color3.fromRGB(208, 152, 68)
	areasModal.Visible = false
	areasModal.ZIndex = 6
	areasModal.Parent = gui
	corner(areasModal, 18)
	borderStroke(areasModal, Color3.fromRGB(56, 36, 16), 4.5)
	addStudOverlay(areasModal, 24, 0.78, 18, Color3.fromRGB(0, 0, 0))
	ensureModalScale(areasModal)

	local aTitle = Instance.new("TextLabel")
	aTitle.Size = UDim2.new(1, -70, 0, 40)
	aTitle.Position = UDim2.new(0, 18, 0, 10)
	aTitle.BackgroundTransparency = 1
	aTitle.Font = Enum.Font.FredokaOne
	aTitle.Text = "FAST TELEPORT AREAS"
	aTitle.TextColor3 = Color3.fromRGB(255, 224, 96)
	aTitle.TextXAlignment = Enum.TextXAlignment.Left
	aTitle.TextScaled = true
	aTitle.Parent = areasModal
	textOutline(aTitle, 2.5)

	local aClose = makeButton({ Name = "CloseAreas", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = areasModal })

	local areasList = Instance.new("Frame")
	areasList.Size = UDim2.new(1, -32, 1, -72)
	areasList.Position = UDim2.new(0, 16, 0, 58)
	areasList.BackgroundTransparency = 1
	areasList.Parent = areasModal

	local aLayout = Instance.new("UIListLayout")
	aLayout.SortOrder = Enum.SortOrder.LayoutOrder
	aLayout.Padding = UDim.new(0, 10)
	aLayout.Parent = areasList

	local areaDefs = {
		{ Id = "MainLobby", Title = "Sacred Tree Hub", Sub = "Center Lobby — Shops, Raids & Leaderboard", Icon = ICONS.Home, Color = Color3.fromRGB(64, 168, 245), Outline = Color3.fromRGB(136, 218, 255) },
		{ Id = "MyPlot", Title = "My Plot (TD Base)", Sub = "Your Personal Plot — Roll, Upgrade & Defend!", Icon = ICONS.Areas, Color = Color3.fromRGB(246, 164, 48), Outline = Color3.fromRGB(255, 216, 112) },
		{ Id = "Waterfall", Title = "Waterfall Sanctuary", Sub = "NW Mountain Cliff — Sunken Moving Lagoon", Icon = ICONS.Summon, Color = Color3.fromRGB(48, 188, 232), Outline = Color3.fromRGB(142, 236, 255) },
		{ Id = "Stage1", Title = "Classic TD Stage 1", Sub = "Quick Battle — Emerald Sky Keep", Icon = ICONS.Play, Color = Color3.fromRGB(72, 204, 88), Outline = Color3.fromRGB(142, 255, 154) },
	}

	-- ============================================================
	-- MODAL 4: STORE POPUP (DUMMY ROBUX GEM & PACK TOP-UP SHOP)
	-- ============================================================
	local storeModal = Instance.new("Frame")
	storeModal.Name = "StoreModal"
	storeModal.Size = UDim2.fromOffset(620, 440)
	storeModal.Position = UDim2.new(0.5, -310, 0.5, -220)
	storeModal.BackgroundColor3 = Color3.fromRGB(208, 152, 68)
	storeModal.Visible = false
	storeModal.ZIndex = 6
	storeModal.Parent = gui
	corner(storeModal, 18)
	borderStroke(storeModal, Color3.fromRGB(56, 36, 16), 4.5)
	addStudOverlay(storeModal, 24, 0.78, 18, Color3.fromRGB(0, 0, 0))
	ensureModalScale(storeModal)

	local sTitle = Instance.new("TextLabel")
	sTitle.Size = UDim2.new(1, -70, 0, 40)
	sTitle.Position = UDim2.new(0, 18, 0, 10)
	sTitle.BackgroundTransparency = 1
	sTitle.Font = Enum.Font.FredokaOne
	sTitle.Text = "GEM STORE & PACKS (DEMO)"
	sTitle.TextColor3 = Color3.fromRGB(255, 148, 198)
	sTitle.TextXAlignment = Enum.TextXAlignment.Left
	sTitle.TextScaled = true
	sTitle.Parent = storeModal
	textOutline(sTitle, 2.5)

	local sClose = makeButton({ Name = "CloseStore", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = storeModal })

	local storeGrid = Instance.new("Frame")
	storeGrid.Size = UDim2.new(1, -32, 1, -76)
	storeGrid.Position = UDim2.new(0, 16, 0, 60)
	storeGrid.BackgroundTransparency = 1
	storeGrid.Parent = storeModal

	local sGridLayout = Instance.new("UIGridLayout")
	sGridLayout.CellSize = UDim2.fromOffset(188, 174)
	sGridLayout.CellPadding = UDim2.fromOffset(10, 12)
	sGridLayout.Parent = storeGrid

	local storeItems = {
		{ Name = "500 Gems", Price = "R$ 49", Tag = "STARTER", Icon = ICONS.SmallGem, Top = Color3.fromRGB(168, 86, 245), Bot = Color3.fromRGB(96, 40, 172), Border = Color3.fromRGB(218, 148, 255) },
		{ Name = "1,500 Gems", Price = "R$ 129", Tag = "POPULAR", Icon = ICONS.GemPile, Top = Color3.fromRGB(186, 82, 248), Bot = Color3.fromRGB(110, 38, 182), Border = Color3.fromRGB(234, 152, 255) },
		{ Name = "4,000 Gems", Price = "R$ 299", Tag = "+25% BONUS", Icon = ICONS.GemBag, Top = Color3.fromRGB(214, 74, 224), Bot = Color3.fromRGB(128, 34, 168), Border = Color3.fromRGB(255, 146, 242) },
		{ Name = "12,000 Gems", Price = "R$ 799", Tag = "BEST VALUE", Icon = ICONS.GemChest, Top = Color3.fromRGB(255, 194, 52), Bot = Color3.fromRGB(214, 114, 28), Border = Color3.fromRGB(255, 232, 120) },
		{ Name = "2x Luck Pass", Price = "R$ 199", Tag = "GAMEPASS", Icon = ICONS.Upgrade, Top = Color3.fromRGB(72, 206, 98), Bot = Color3.fromRGB(34, 134, 62), Border = Color3.fromRGB(142, 255, 158) },
		{ Name = "Hero Starter Pack", Price = "R$ 99", Tag = "LIMITED", Icon = ICONS.Gift, Top = Color3.fromRGB(248, 88, 146), Bot = Color3.fromRGB(178, 38, 92), Border = Color3.fromRGB(255, 154, 194) },
	}

	local showToastRef: ((string, Color3?) -> ())? = nil
	for _, item in ipairs(storeItems) do
		local card = Instance.new("Frame")
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.Parent = storeGrid
		corner(card, 14)
		borderStroke(card, item.Border, 3.5)

		local cg = Instance.new("UIGradient")
		cg.Color = ColorSequence.new(item.Top, item.Bot)
		cg.Rotation = 90
		cg.Parent = card
		addStudOverlay(card, 18, 0.78, 14, Color3.fromRGB(0, 0, 0))

		local tag = Instance.new("TextLabel")
		tag.Size = UDim2.new(1, -12, 0, 20)
		tag.Position = UDim2.new(0, 6, 0, 4)
		tag.BackgroundTransparency = 1
		tag.Font = Enum.Font.GothamBlack
		tag.Text = item.Tag
		tag.TextColor3 = Color3.fromRGB(255, 242, 150)
		tag.TextScaled = true
		tag.ZIndex = 3
		tag.Parent = card
		textOutline(tag, 1.8)

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(66, 66)
		ico.Position = UDim2.new(0.5, -33, 0, 24)
		ico.BackgroundTransparency = 1
		ico.Image = item.Icon
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 3
		ico.Parent = card

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(1, -10, 0, 26)
		nm.Position = UDim2.new(0, 5, 0, 94)
		nm.BackgroundTransparency = 1
		nm.Font = Enum.Font.FredokaOne
		nm.Text = item.Name
		nm.TextColor3 = Color3.fromRGB(255, 255, 255)
		nm.TextScaled = true
		nm.ZIndex = 3
		nm.Parent = card
		textOutline(nm, 2.2)

		local buyBtn = makeButton({ Name = "BuyBtn", Text = item.Price, Size = UDim2.new(1, -20, 0, 38), Position = UDim2.new(0, 10, 1, -46), Color = Color3.fromRGB(64, 206, 92), OutlineColor = Color3.fromRGB(16, 22, 32), Parent = card })
		buyBtn.ZIndex = 4
		buyBtn.MouseButton1Click:Connect(function()
			if showToastRef then
				showToastRef(string.format("[Demo Store] %s (%s) — Ready for Robux DevProduct!", item.Name, item.Price), Color3.fromRGB(255, 212, 92))
			end
		end)
	end

	-- ============================================================
	-- VICTORY / DEFEAT OVERLAY & TOAST
	-- ============================================================
	local resultModal = Instance.new("Frame")
	resultModal.Name = "ResultModal"
	resultModal.Size = UDim2.fromOffset(420, 230)
	resultModal.Position = UDim2.new(0.5, -210, 0.5, -115)
	resultModal.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
	resultModal.Visible = false
	resultModal.ZIndex = 10
	resultModal.Parent = gui
	corner(resultModal, 18)
	borderStroke(resultModal, Color3.fromRGB(255, 212, 64), 4.2)
	addStudOverlay(resultModal, 22, 0.86, 18, Color3.fromRGB(255, 255, 255))
	ensureModalScale(resultModal)

	local resultTitle = Instance.new("TextLabel")
	resultTitle.Size = UDim2.new(1, -24, 0, 58)
	resultTitle.Position = UDim2.new(0, 12, 0, 18)
	resultTitle.BackgroundTransparency = 1
	resultTitle.Font = Enum.Font.FredokaOne
	resultTitle.Text = "VICTORY!"
	resultTitle.TextColor3 = Color3.fromRGB(255, 220, 72)
	resultTitle.TextScaled = true
	resultTitle.Parent = resultModal
	textOutline(resultTitle, 3)

	local resultSub = Instance.new("TextLabel")
	resultSub.Size = UDim2.new(1, -24, 0, 42)
	resultSub.Position = UDim2.new(0, 12, 0, 84)
	resultSub.BackgroundTransparency = 1
	resultSub.Font = Enum.Font.GothamBold
	resultSub.Text = "You defended Emerald Sky Keep!"
	resultSub.TextColor3 = Color3.fromRGB(220, 232, 250)
	resultSub.TextScaled = true
	resultSub.Parent = resultModal

	local replayBtn = makeButton({ Name = "ReplayBtn", Text = "PLAY AGAIN", Size = UDim2.fromOffset(180, 54), Position = UDim2.new(0, 20, 1, -72), Color = Color3.fromRGB(72, 204, 88), Parent = resultModal })
	local backLobbyBtn = makeButton({ Name = "BackLobbyBtn", Text = "LOBBY", Size = UDim2.fromOffset(180, 54), Position = UDim2.new(1, -200, 1, -72), Color = Color3.fromRGB(68, 152, 240), Parent = resultModal })

	local toastLbl = Instance.new("TextLabel")
	toastLbl.Name = "Toast"
	toastLbl.Size = UDim2.fromOffset(520, 42)
	toastLbl.Position = UDim2.new(0.5, -260, 0, 68)
	toastLbl.BackgroundColor3 = Color3.fromRGB(26, 32, 48)
	toastLbl.BackgroundTransparency = 0.06
	toastLbl.Font = Enum.Font.FredokaOne
	toastLbl.Text = ""
	toastLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	toastLbl.TextScaled = true
	toastLbl.Visible = false
	toastLbl.ZIndex = 20
	toastLbl.Parent = gui
	corner(toastLbl, 12)
	borderStroke(toastLbl, Color3.fromRGB(255, 255, 255), 3)
	textOutline(toastLbl, 2.2)
	addStudOverlay(toastLbl, 18, 0.85, 12, Color3.fromRGB(255, 255, 255))

	-- ============================================================
	-- SPRING POP-UP MODAL ANIMATOR!
	-- ============================================================
	local lobbyModals = { gachaModal, partyModal, areasModal, storeModal }
	local currentModal: Frame? = nil

	local function updateBackdrop(show: boolean)
		if show then
			modalBackdrop.Visible = true
			TweenService:Create(modalBackdrop, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 0.48,
			}):Play()
		else
			local tw = TweenService:Create(modalBackdrop, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				BackgroundTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				if currentModal == nil and not revealModal.Visible then
					modalBackdrop.Visible = false
				end
			end)
		end
	end

	local function closeModalInstant(m: Frame)
		m.Visible = false
		ensureModalScale(m).Scale = 1
	end

	local function closeModalAnimated(m: Frame)
		if not m.Visible then return end
		local sc = ensureModalScale(m)
		local tw = TweenService:Create(sc, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.84 })
		tw:Play()
		tw.Completed:Connect(function()
			if currentModal ~= m then
				m.Visible = false
				sc.Scale = 1
			end
		end)
	end

	local function closeAllLobbyModals(forceCloseReveal: boolean?)
		local prev = currentModal
		currentModal = nil
		for _, m in ipairs(lobbyModals) do
			if m == prev then
				closeModalAnimated(m)
			else
				closeModalInstant(m)
			end
		end
		if forceCloseReveal then
			revealModal.Visible = false
			ensureModalScale(revealModal).Scale = 1
		end
		if not revealModal.Visible then
			updateBackdrop(false)
		end
	end

	local function openModalAnimated(m: Frame)
		if currentModal == m and m.Visible then return end
		for _, other in ipairs(lobbyModals) do
			if other ~= m then closeModalInstant(other) end
		end
		currentModal = m
		local sc = ensureModalScale(m)
		sc.Scale = 0.74
		m.Visible = true
		SoundController.PlayModalOpen()
		updateBackdrop(true)
		TweenService:Create(sc, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end

	-- Wire Area rows now that closeAllLobbyModals exists!
	for idx, area in ipairs(areaDefs) do
		local rowBtn = Instance.new("TextButton")
		rowBtn.Name = "Area_" .. area.Id
		rowBtn.LayoutOrder = idx
		rowBtn.Size = UDim2.new(1, 0, 0, 62)
		rowBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		rowBtn.Text = ""
		rowBtn.AutoButtonColor = true
		rowBtn.ClipsDescendants = true
		rowBtn.Parent = areasList
		corner(rowBtn, 12)
		borderStroke(rowBtn, Color3.fromRGB(18, 22, 34), 3.5)
		addButtonGradient(rowBtn, area.Color)
		addStudOverlay(rowBtn, 18, 0.77, 12, Color3.fromRGB(0, 0, 0))

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(44, 44)
		ico.Position = UDim2.new(0, 12, 0.5, -22)
		ico.BackgroundTransparency = 1
		ico.Image = area.Icon
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 3
		ico.Parent = rowBtn

		local t1 = Instance.new("TextLabel")
		t1.Size = UDim2.new(1, -140, 0, 28)
		t1.Position = UDim2.new(0, 66, 0, 6)
		t1.BackgroundTransparency = 1
		t1.Font = Enum.Font.FredokaOne
		t1.Text = area.Title
		t1.TextColor3 = Color3.fromRGB(255, 255, 255)
		t1.TextXAlignment = Enum.TextXAlignment.Left
		t1.TextScaled = true
		t1.ZIndex = 3
		t1.Parent = rowBtn
		textOutline(t1, 2.2)

		local t2 = Instance.new("TextLabel")
		t2.Size = UDim2.new(1, -140, 0, 20)
		t2.Position = UDim2.new(0, 66, 0, 35)
		t2.BackgroundTransparency = 1
		t2.Font = Enum.Font.GothamBold
		t2.Text = area.Sub
		t2.TextColor3 = Color3.fromRGB(242, 248, 255)
		t2.TextXAlignment = Enum.TextXAlignment.Left
		t2.TextScaled = true
		t2.ZIndex = 3
		t2.Parent = rowBtn
		textOutline(t2, 1.4)

		local tpBadge = Instance.new("TextLabel")
		tpBadge.Size = UDim2.fromOffset(64, 34)
		tpBadge.Position = UDim2.new(1, -76, 0.5, -17)
		tpBadge.BackgroundColor3 = Color3.fromRGB(20, 26, 40)
		tpBadge.Font = Enum.Font.FredokaOne
		tpBadge.Text = "GO"
		tpBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
		tpBadge.TextScaled = true
		tpBadge.ZIndex = 3
		tpBadge.Parent = rowBtn
		corner(tpBadge, 8)
		borderStroke(tpBadge, area.Outline, 2)
		textOutline(tpBadge, 2)

		rowBtn.MouseButton1Click:Connect(function()
			SoundController.PlayClick()
			closeAllLobbyModals()
			callbacks.OnAction("TeleportArea", area.Id)
		end)
	end

	-- Nav & Modal Wiring
	equipBestBtn.MouseButton1Click:Connect(function()
		callbacks.OnAction("EquipBest")
	end)
	backToBaseBtn.MouseButton1Click:Connect(function()
		closeAllLobbyModals()
		callbacks.OnAction("TeleportArea", "MyPlot")
	end)
	modalBackdrop.MouseButton1Click:Connect(function()
		if not revealModal.Visible then
			closeAllLobbyModals()
		end
	end)
	playNavBtn.MouseButton1Click:Connect(function()
		closeAllLobbyModals()
		callbacks.OnAction("EnterStage")
	end)
	unitsNavBtn.MouseButton1Click:Connect(function()
		if currentModal == partyModal then closeAllLobbyModals() else openModalAnimated(partyModal) end
	end)
	summonNavBtn.MouseButton1Click:Connect(function()
		if currentModal == gachaModal then closeAllLobbyModals() else openModalAnimated(gachaModal) end
	end)
	storeNavBtn.MouseButton1Click:Connect(function()
		if currentModal == storeModal then closeAllLobbyModals() else openModalAnimated(storeModal) end
	end)
	areasNavBtn.MouseButton1Click:Connect(function()
		if currentModal == areasModal then closeAllLobbyModals() else openModalAnimated(areasModal) end
	end)

	gClose.MouseButton1Click:Connect(closeAllLobbyModals)
	pClose.MouseButton1Click:Connect(closeAllLobbyModals)
	aClose.MouseButton1Click:Connect(closeAllLobbyModals)
	sClose.MouseButton1Click:Connect(closeAllLobbyModals)

	revealOkBtn.MouseButton1Click:Connect(function()
		local sc = ensureModalScale(revealModal)
		local tw = TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.82 })
		tw:Play()
		tw.Completed:Connect(function()
			revealModal.Visible = false
			sc.Scale = 1
			if currentModal == nil then
				updateBackdrop(false)
			end
		end)
	end)

	roll1Btn.MouseButton1Click:Connect(function() callbacks.OnAction("RollGacha", 1) end)
	roll5Btn.MouseButton1Click:Connect(function() callbacks.OnAction("RollGacha", Constants.GACHA_MULTI_COUNT) end)
	startWaveBtn.MouseButton1Click:Connect(function() callbacks.OnAction("StartWave") end)
	speedBtn.MouseButton1Click:Connect(function() callbacks.OnAction("ToggleSpeed") end)
	autoBtn.MouseButton1Click:Connect(function() callbacks.OnAction("ToggleAutoWave") end)
	camBtn.MouseButton1Click:Connect(function() callbacks.OnToggleCamera() end)
	lobbyBtn.MouseButton1Click:Connect(function() callbacks.OnAction("LeaveStage") end)
	quickSummonBtn.MouseButton1Click:Connect(function() callbacks.OnSummonQuick() end)
	replayBtn.MouseButton1Click:Connect(function() callbacks.OnAction("ReplayStage") end)
	backLobbyBtn.MouseButton1Click:Connect(function() callbacks.OnAction("LeaveStage") end)
	inspClose.MouseButton1Click:Connect(function() callbacks.OnCloseInspector() end)

	local selectedPadForInspector: number? = nil
	upgradeBtn.MouseButton1Click:Connect(function()
		if selectedPadForInspector then
			SoundController.PlayUpgrade()
			callbacks.OnAction("UpgradeTower", selectedPadForInspector)
		end
	end)
	sellBtn.MouseButton1Click:Connect(function()
		if selectedPadForInspector then
			callbacks.OnAction("SellTower", selectedPadForInspector)
			callbacks.OnCloseInspector()
		end
	end)

	local toastToken = 0
	local api = {}

	function api.ShowToast(text: string, color: Color3?)
		toastToken += 1
		local myToken = toastToken
		toastLbl.Text = text
		toastLbl.TextColor3 = color or Color3.fromRGB(255, 255, 255)
		toastLbl.Visible = true
		toastLbl.Position = UDim2.new(0.5, -260, 0, 56)
		TweenService:Create(toastLbl, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -260, 0, 70),
		}):Play()
		task.delay(2.8, function()
			if toastToken == myToken then toastLbl.Visible = false end
		end)
	end
	showToastRef = api.ShowToast

	function api.OpenGacha()
		openModalAnimated(gachaModal)
	end

	function api.CloseGacha()
		if currentModal == gachaModal then
			closeAllLobbyModals()
		end
	end

	function api.OpenParty()
		openModalAnimated(partyModal)
	end

	-- EPIC ANIMATED CARD-BY-CARD GACHA REVEAL POP-UP!
	function api.ShowGachaResults(results: { { UnitId: string, IsNew: boolean } })
		if callbacks.OnGachaRevealFx then
			callbacks.OnGachaRevealFx()
		end

		local names = {}
		local bestRank = 1
		local rankMap = { Common = 1, Rare = 2, Epic = 3, Legendary = 4 }
		local bestRarity = "Common"
		for _, r in ipairs(results) do
			local u = Units.ById[r.UnitId]
			if u then
				table.insert(names, string.format("%s%s", u.Name, if r.IsNew then " [NEW!]" else ""))
				if (rankMap[u.Rarity] or 1) > bestRank then
					bestRank = rankMap[u.Rarity] or 1
					bestRarity = u.Rarity
				end
			end
		end
		gachaResultBox.Text = "Pulled: " .. table.concat(names, "  •  ")

		-- Clear old reveal cards
		for _, child in ipairs(revealRow:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end

		revealStroke.Color = Units.RarityColors[bestRarity] or Color3.fromRGB(255, 214, 72)
		revealTitle.Text = if #results > 1 then "5x SUMMON REVEAL!" else "HERO SUMMONED!"
		revealTitle.TextColor3 = Units.RarityColors[bestRarity] or Color3.fromRGB(255, 226, 92)

		local rsc = ensureModalScale(revealModal)
		rsc.Scale = 0.72
		revealModal.Visible = true
		updateBackdrop(true)
		TweenService:Create(rsc, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()

		local cardW = if #results > 1 then 116 else 188
		local cardH = if #results > 1 then 166 else 184

		task.spawn(function()
			for _, r in ipairs(results) do
				local u = Units.ById[r.UnitId]
				if u then
					local card = Instance.new("Frame")
					card.Size = UDim2.fromOffset(cardW, cardH)
					card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					card.Parent = revealRow
					corner(card, 14)
					borderStroke(card, Units.RarityColors[u.Rarity], 4)

					local cg = Instance.new("UIGradient")
					local cols = CARD_GRADIENTS[u.Rarity] or CARD_GRADIENTS.Common
					cg.Color = ColorSequence.new(cols[1], cols[2])
					cg.Rotation = 90
					cg.Parent = card

					local nm = Instance.new("TextLabel")
					nm.Size = UDim2.new(1, -6, 0, 24)
					nm.Position = UDim2.new(0, 3, 0, 4)
					nm.BackgroundTransparency = 1
					nm.Font = Enum.Font.FredokaOne
					nm.Text = u.Name
					nm.TextColor3 = Color3.fromRGB(255, 255, 255)
					nm.TextScaled = true
					nm.ZIndex = 3
					nm.Parent = card
					textOutline(nm, 2)

					createHeroViewport(card, u.Id, UDim2.new(1, -8, 0, cardH - 64), UDim2.new(0, 4, 0, 26), false)

					local rl = Instance.new("TextLabel")
					rl.Size = UDim2.new(1, -6, 0, 24)
					rl.Position = UDim2.new(0, 3, 1, -28)
					rl.BackgroundTransparency = 1
					rl.Font = Enum.Font.FredokaOne
					rl.Text = u.Rarity
					rl.TextColor3 = Color3.fromRGB(255, 244, 186)
					rl.TextScaled = true
					rl.ZIndex = 3
					rl.Parent = card
					textOutline(rl, 2)

					if r.IsNew then
						local badge = Instance.new("TextLabel")
						badge.Size = UDim2.fromOffset(56, 22)
						badge.Position = UDim2.new(1, -58, 0, -8)
						badge.BackgroundColor3 = Color3.fromRGB(255, 206, 48)
						badge.Font = Enum.Font.FredokaOne
						badge.Text = "NEW!"
						badge.TextColor3 = Color3.fromRGB(255, 255, 255)
						badge.TextScaled = true
						badge.ZIndex = 5
						badge.Parent = card
						corner(badge, 6)
						borderStroke(badge, Color3.fromRGB(24, 24, 34), 2)
						textOutline(badge, 1.8)
					end

					local csc = Instance.new("UIScale")
					csc.Scale = 0.25
					csc.Parent = card
					SoundController.PlayGachaReveal(u.Rarity)
					TweenService:Create(csc, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
					task.wait(0.16)
				end
			end
		end)
	end

	function api.SetCameraModeLabel(isTD: boolean)
		camBtn.Text = if isTD then "CAM: TD" else "CAM: FREE"
	end

	function api.ShowInspector(towerData: { PadId: number, UnitId: string, Level: number, TotalSpent: number }?)
		if not towerData then
			selectedPadForInspector = nil
			inspector.Visible = false
			return
		end
		local wasHidden = not inspector.Visible or selectedPadForInspector ~= towerData.PadId
		selectedPadForInspector = towerData.PadId
		local def = Units.ById[towerData.UnitId]
		local stats = Units.GetStatsAtLevel(towerData.UnitId, towerData.Level)
		inspTitle.Text = string.format("%s Lv.%d", def.Name, towerData.Level)
		inspStats.Text = string.format("DMG: %d   RNG: %d   CD: %.2fs\n%s", stats.Damage, math.floor(stats.Range), stats.Cooldown, def.Description)
		if towerData.Level >= Constants.MAX_TOWER_LEVEL then
			upgradeBtn.Text = "MAX LEVEL"
			addButtonGradient(upgradeBtn, Color3.fromRGB(130, 140, 160))
		else
			upgradeBtn.Text = string.format("UPGRADE (%d Gold)", stats.UpgradeCost)
			addButtonGradient(upgradeBtn, Color3.fromRGB(68, 198, 92))
		end
		local refund = math.floor(towerData.TotalSpent * Constants.SELL_REFUND_RATIO)
		sellBtn.Text = string.format("SELL (+%d Gold)", refund)
		inspector.Visible = true
		if wasHidden then
			inspScale.Scale = 0.8
			TweenService:Create(inspScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		end
	end

	local lastPartyKey = ""
	local lastMatchResult = "None"

	function api.RenderState(state: any)
		local profile = state.Profile
		local m = state.Match
		local inStage = state.InStage == true

		gemsRow.Text = tostring(profile.Gems)
		stageGemsLbl.Text = tostring(profile.Gems)
		lobbyCoinsRow.Text = tostring(profile.Coins or 0)
		coinsLbl.Text = tostring(m.Coins)
		hpLbl.Text = string.format("❤️ %d/%d", m.BaseHP, m.MaxBaseHP)
		waveLbl.Text = string.format("Wave %d/%d", m.Wave, m.TotalWaves)

		topBar.Visible = inStage
		lobbyTopCenter.Visible = not inStage
		lobbyLeft.Visible = not inStage
		lobbyPartyBar.Visible = not inStage
		stageRight.Visible = inStage
		stageBottom.Visible = inStage
		if not inStage then
			inspector.Visible = false
			resultModal.Visible = false
		else
			closeAllLobbyModals(true)
		end

		startWaveBtn.Text = if m.WaveInProgress then "FIGHTING..." else "START WAVE"
		addButtonGradient(startWaveBtn, if m.WaveInProgress then Color3.fromRGB(110, 120, 140) else Color3.fromRGB(72, 204, 86))
		speedBtn.Text = string.format("SPEED: %dx", m.GameSpeed)
		autoBtn.Text = if m.AutoWave then "AUTO: ON" else "AUTO: OFF"
		addButtonGradient(autoBtn, if m.AutoWave then Color3.fromRGB(68, 186, 255) else Color3.fromRGB(118, 128, 148))
		quickSummonBtn.Text = string.format("SUMMON\n%d Gold", m.SummonCost)
		addButtonGradient(quickSummonBtn, if m.Coins >= m.SummonCost then Color3.fromRGB(76, 206, 92) else Color3.fromRGB(130, 96, 96))

		if inStage and m.MatchResult ~= "None" then
			if lastMatchResult == "None" then
				local rsc = ensureModalScale(resultModal)
				rsc.Scale = 0.72
				resultModal.Visible = true
				TweenService:Create(rsc, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			end
			if m.MatchResult == "Victory" then
				resultTitle.Text = "VICTORY!"
				resultTitle.TextColor3 = Color3.fromRGB(255, 220, 72)
				resultSub.Text = "Emerald Sky Keep Saved! Purple Gems & Coins awarded!"
			else
				resultTitle.Text = "DEFEAT"
				resultTitle.TextColor3 = Color3.fromRGB(255, 96, 102)
				resultSub.Text = string.format("Reached Wave %d — Roll stronger heroes on Summon Island!", m.Wave)
			end
		else
			resultModal.Visible = false
		end
		lastMatchResult = m.MatchResult

		for _, unit in ipairs(Units.List) do
			local ref = unitCardRefs[unit.Id]
			if ref then
				local count = profile.OwnedUnits[unit.Id] or 0
				local equipped = table.find(profile.Party, unit.Id) ~= nil
				ref.Viewport.ImageColor3 = if count > 0 then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(36, 40, 52)
				if equipped then
					ref.Stroke.Color = Color3.fromRGB(92, 255, 118)
					ref.Status.Text = "EQUIPPED"
					ref.Status.TextColor3 = Color3.fromRGB(118, 255, 138)
				elseif count > 0 then
					ref.Stroke.Color = Color3.fromRGB(16, 18, 26)
					ref.Status.Text = string.format("Owned x%d", count)
					ref.Status.TextColor3 = Color3.fromRGB(255, 255, 255)
				else
					ref.Stroke.Color = Color3.fromRGB(16, 18, 26)
					ref.Status.Text = "LOCKED"
					ref.Status.TextColor3 = Color3.fromRGB(170, 178, 198)
				end
			end
		end

		local partyKey = table.concat(profile.Party, ",")
		if partyKey ~= lastPartyKey then
			lastPartyKey = partyKey
			local function populatePartyBar(container: Frame, isLobbyBar: boolean)
				for _, child in ipairs(container:GetChildren()) do
					if child:IsA("GuiObject") then child:Destroy() end
				end
				for i = 1, Constants.MAX_PARTY_SIZE do
					local uid = profile.Party[i]
					local slot = Instance.new("TextButton")
					slot.Size = UDim2.fromOffset(76, 82)
					slot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					slot.Text = ""
					slot.AutoButtonColor = isLobbyBar
					slot.ClipsDescendants = true
					slot.Parent = container
					corner(slot, 10)

					local num = Instance.new("TextLabel")
					num.Size = UDim2.fromOffset(18, 18)
					num.Position = UDim2.new(0, 3, 0, 2)
					num.BackgroundTransparency = 1
					num.Font = Enum.Font.FredokaOne
					num.Text = tostring(i)
					num.TextColor3 = Color3.fromRGB(220, 234, 255)
					num.TextScaled = true
					num.ZIndex = 4
					num.Parent = slot
					textOutline(num, 1.5)

					if uid and Units.ById[uid] then
						local u = Units.ById[uid]
						local cols = CARD_GRADIENTS[u.Rarity] or CARD_GRADIENTS.Common
						addButtonGradient(slot, cols[1], cols[2])
						addStudOverlay(slot, 16, 0.78, 10, Color3.fromRGB(0, 0, 0))
						borderStroke(slot, Units.RarityColors[u.Rarity], 3.5)
						local vp = createHeroViewport(slot, uid, UDim2.new(1, -4, 0, 56), UDim2.new(0, 2, 0, 2), false)
						vp.ZIndex = 2

						local nm = Instance.new("TextLabel")
						nm.Size = UDim2.new(1, -6, 0, 22)
						nm.Position = UDim2.new(0, 3, 1, -24)
						nm.BackgroundTransparency = 1
						nm.Font = Enum.Font.FredokaOne
						nm.Text = u.Name
						nm.TextColor3 = Color3.fromRGB(255, 255, 255)
						nm.TextScaled = true
						nm.ZIndex = 3
						nm.Parent = slot
						textOutline(nm, 2)
					else
						slot.BackgroundColor3 = Color3.fromRGB(38, 48, 70)
						addStudOverlay(slot, 16, 0.86, 10, Color3.fromRGB(255, 255, 255))
						borderStroke(slot, Color3.fromRGB(72, 86, 112), 2.5)
						local emptyLbl = Instance.new("TextLabel")
						emptyLbl.Size = UDim2.fromScale(1, 1)
						emptyLbl.BackgroundTransparency = 1
						emptyLbl.Font = Enum.Font.FredokaOne
						emptyLbl.Text = "+"
						emptyLbl.TextColor3 = Color3.fromRGB(118, 136, 168)
						emptyLbl.TextScaled = true
						emptyLbl.ZIndex = 3
						emptyLbl.Parent = slot
					end

					if isLobbyBar then
						slot.MouseButton1Click:Connect(function()
							SoundController.PlayClick()
							api.OpenParty()
						end)
					end
				end
			end

			populatePartyBar(lobbyPartySlots, true)
			populatePartyBar(partySlotsFrame, false)
		end

		if selectedPadForInspector then
			api.ShowInspector(m.Towers[tostring(selectedPadForInspector)])
		end
	end

	return api
end

return UIBuilder
