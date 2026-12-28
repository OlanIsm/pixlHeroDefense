--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))

local UIBuilder = {}

-- Use rbxthumb Asset URLs for verified Marketplace Decal icons (guarantees valid Image loading in ImageLabel!)
local function getMarketplaceIconUrl(assetId: number): string
	return string.format("rbxthumb://type=Asset&id=%d&w=150&h=150", assetId)
end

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

-- Helper: 3D Stud Hero Preview inside a ViewportFrame (matches Image 6 unit cards!)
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

-- Helper: 2-Row Square Classic Roblox Nav Tile (Icon on top, Name on bottom — Image 7 style!)
local function makeSquareNavTile(props: {
	Name: string,
	Label: string,
	IconImage: string,
	TopColor: Color3,
	BottomColor: Color3,
	BorderTint: Color3,
	Order: number,
	Parent: Instance,
}): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = props.Name
	btn.LayoutOrder = props.Order
	btn.Size = UDim2.fromOffset(88, 92)
	btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.Parent = props.Parent
	corner(btn, 10)
	borderStroke(btn, Color3.fromRGB(16, 18, 26), 4)

	-- Inner colored frame with glossy gradient (just like Image 7!)
	local inner = Instance.new("Frame")
	inner.Size = UDim2.new(1, -6, 1, -6)
	inner.Position = UDim2.new(0, 3, 0, 3)
	inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	inner.Parent = btn
	corner(inner, 7)
	borderStroke(inner, props.BorderTint, 3)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(props.TopColor, props.BottomColor)
	grad.Rotation = 90
	grad.Parent = inner

	-- Row 1 (Top): Marketplace Icon
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.fromOffset(52, 52)
	icon.Position = UDim2.new(0.5, -26, 0, 6)
	icon.BackgroundTransparency = 1
	icon.Image = props.IconImage
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = inner

	-- Row 2 (Bottom): Label text with bold black outline
	local lbl = Instance.new("TextLabel")
	lbl.Name = "Label"
	lbl.Size = UDim2.new(1, -6, 0, 24)
	lbl.Position = UDim2.new(0, 3, 1, -26)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = props.Label
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextScaled = true
	lbl.Parent = inner
	textOutline(lbl, 2.5)

	return btn
end

local function makeButton(props: {
	Name: string,
	Text: string,
	Size: UDim2,
	Position: UDim2?,
	Color: Color3,
	Parent: Instance,
	Order: number?,
}): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = props.Name
	btn.Size = props.Size
	if props.Position then btn.Position = props.Position end
	if props.Order then btn.LayoutOrder = props.Order end
	btn.BackgroundColor3 = props.Color
	btn.Font = Enum.Font.FredokaOne
	btn.Text = props.Text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextScaled = true
	btn.AutoButtonColor = true
	btn.Parent = props.Parent
	corner(btn, 10)
	borderStroke(btn, Color3.fromRGB(18, 22, 34), 3.5)
	textOutline(btn, 2.2)
	return btn
end

local function makePill(parent: Instance, name: string, color: Color3, initialText: string, order: number): TextLabel
	local pill = Instance.new("Frame")
	pill.Name = name
	pill.LayoutOrder = order
	pill.Size = UDim2.fromOffset(156, 44)
	pill.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
	pill.Parent = parent
	corner(pill, 12)
	borderStroke(pill, color, 3)

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Value"
	lbl.Size = UDim2.new(1, -14, 1, -6)
	lbl.Position = UDim2.new(0, 7, 0, 3)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = initialText
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextScaled = true
	lbl.Parent = pill
	textOutline(lbl, 2)
	return lbl
end

-- Rarity background colors for Image 6-style Unit Cards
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
})
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local existing = playerGui:FindFirstChild("PixelHeroesUI")
	if existing then existing:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PixelHeroesUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.Parent = playerGui

	local gachaIconTex = getMarketplaceIconUrl(10168237291) -- Daily Reward Treasure Chest Icon (Marketplace)
	local unitsIconTex = getMarketplaceIconUrl(7485051733)  -- White Sword Icon (Marketplace)
	local playIconTex = getMarketplaceIconUrl(12684121195)  -- Controller Icon (Marketplace)

	-- ============================================================
	-- STAGE TOP BAR (Only visible in Stage; Lobby uses sleek left stats!)
	-- ============================================================
	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, -24, 0, 52)
	topBar.Position = UDim2.new(0, 12, 0, 10)
	topBar.BackgroundTransparency = 1
	topBar.Visible = false
	topBar.Parent = gui

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Horizontal
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topLayout.Padding = UDim.new(0, 10)
	topLayout.Parent = topBar

	local coinsLbl = makePill(topBar, "CoinsPill", Color3.fromRGB(255, 208, 66), "💰 150", 1)
	local hpLbl = makePill(topBar, "HPPill", Color3.fromRGB(255, 92, 108), "❤️ 20/20", 2)
	local waveLbl = makePill(topBar, "WavePill", Color3.fromRGB(168, 118, 255), "🌊 Wave 0/10", 3)

	-- ============================================================
	-- LOBBY LEFT SIDEBAR (2-Row Square Tiles + Clean Stat Counters — Image 7!)
	-- ============================================================
	local lobbyLeft = Instance.new("Frame")
	lobbyLeft.Name = "LobbyLeft"
	lobbyLeft.Size = UDim2.fromOffset(180, 400)
	lobbyLeft.Position = UDim2.new(0, 18, 0.5, -195)
	lobbyLeft.BackgroundTransparency = 1
	lobbyLeft.Parent = gui

	local leftLayout = Instance.new("UIListLayout")
	leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
	leftLayout.Padding = UDim.new(0, 10)
	leftLayout.Parent = lobbyLeft

	local gachaNavBtn = makeSquareNavTile({
		Name = "GachaTile",
		Label = "Gacha",
		IconImage = gachaIconTex,
		TopColor = Color3.fromRGB(255, 198, 72),
		BottomColor = Color3.fromRGB(224, 116, 36),
		BorderTint = Color3.fromRGB(255, 232, 134),
		Order = 1,
		Parent = lobbyLeft,
	})
	local unitsNavBtn = makeSquareNavTile({
		Name = "UnitsTile",
		Label = "Units",
		IconImage = unitsIconTex,
		TopColor = Color3.fromRGB(78, 188, 255),
		BottomColor = Color3.fromRGB(34, 108, 214),
		BorderTint = Color3.fromRGB(154, 224, 255),
		Order = 2,
		Parent = lobbyLeft,
	})
	local playNavBtn = makeSquareNavTile({
		Name = "PlayTile",
		Label = "Play",
		IconImage = playIconTex,
		TopColor = Color3.fromRGB(92, 224, 104),
		BottomColor = Color3.fromRGB(38, 152, 62),
		BorderTint = Color3.fromRGB(162, 255, 168),
		Order = 3,
		Parent = lobbyLeft,
	})

	-- Clean Currency & Wins readout directly underneath (Image 7 style!)
	local gemsRow = Instance.new("TextLabel")
	gemsRow.Name = "GemsStat"
	gemsRow.LayoutOrder = 4
	gemsRow.Size = UDim2.fromOffset(175, 34)
	gemsRow.BackgroundTransparency = 1
	gemsRow.Font = Enum.Font.FredokaOne
	gemsRow.Text = "💎 300"
	gemsRow.TextColor3 = Color3.fromRGB(118, 232, 255)
	gemsRow.TextXAlignment = Enum.TextXAlignment.Left
	gemsRow.TextScaled = true
	gemsRow.Parent = lobbyLeft
	textOutline(gemsRow, 3)

	local winsRow = Instance.new("TextLabel")
	winsRow.Name = "WinsStat"
	winsRow.LayoutOrder = 5
	winsRow.Size = UDim2.fromOffset(175, 30)
	winsRow.BackgroundTransparency = 1
	winsRow.Font = Enum.Font.FredokaOne
	winsRow.Text = "🏆 0 Wins"
	winsRow.TextColor3 = Color3.fromRGB(255, 224, 86)
	winsRow.TextXAlignment = Enum.TextXAlignment.Left
	winsRow.TextScaled = true
	winsRow.Parent = lobbyLeft
	textOutline(winsRow, 3)

	-- ============================================================
	-- STAGE CONTROLS (Top-Right & Bottom Party/Summon Dock)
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

	local startWaveBtn = makeButton({ Name = "StartWaveBtn", Text = "▶ START WAVE", Size = UDim2.fromOffset(152, 46), Color = Color3.fromRGB(72, 204, 86), Parent = stageRight, Order = 1 })
	local speedBtn = makeButton({ Name = "SpeedBtn", Text = "⚡ SPEED: 1x", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(245, 166, 46), Parent = stageRight, Order = 2 })
	local autoBtn = makeButton({ Name = "AutoBtn", Text = "🔁 AUTO: OFF", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(118, 128, 148), Parent = stageRight, Order = 3 })
	local camBtn = makeButton({ Name = "CamBtn", Text = "📷 CAM: TD", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(76, 146, 238), Parent = stageRight, Order = 4 })
	local lobbyBtn = makeButton({ Name = "LobbyBtn", Text = "🏠 LOBBY", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(224, 78, 86), Parent = stageRight, Order = 5 })

	local stageBottom = Instance.new("Frame")
	stageBottom.Name = "StageBottom"
	stageBottom.Size = UDim2.fromOffset(640, 108)
	stageBottom.Position = UDim2.new(0.5, -320, 1, -120)
	stageBottom.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
	stageBottom.BackgroundTransparency = 0.08
	stageBottom.Visible = false
	stageBottom.Parent = gui
	corner(stageBottom, 16)
	borderStroke(stageBottom, Color3.fromRGB(18, 22, 34), 4)

	local partySlotsFrame = Instance.new("Frame")
	partySlotsFrame.Name = "PartySlots"
	partySlotsFrame.Size = UDim2.new(0, 412, 1, -16)
	partySlotsFrame.Position = UDim2.new(0, 12, 0, 8)
	partySlotsFrame.BackgroundTransparency = 1
	partySlotsFrame.Parent = stageBottom

	local psLayout = Instance.new("UIListLayout")
	psLayout.FillDirection = Enum.FillDirection.Horizontal
	psLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	psLayout.Padding = UDim.new(0, 8)
	psLayout.Parent = partySlotsFrame

	local quickSummonBtn = makeButton({
		Name = "QuickSummonBtn",
		Text = "🎲 SUMMON\n50 💰",
		Size = UDim2.new(0, 194, 1, -16),
		Position = UDim2.new(1, -206, 0, 8),
		Color = Color3.fromRGB(76, 206, 92),
		Parent = stageBottom,
	})

	-- ============================================================
	-- TOWER INSPECTOR POPUP (Bottom-Left in Stage)
	-- ============================================================
	local inspector = Instance.new("Frame")
	inspector.Name = "TowerInspector"
	inspector.Size = UDim2.fromOffset(252, 212)
	inspector.Position = UDim2.new(0, 16, 1, -228)
	inspector.BackgroundColor3 = Color3.fromRGB(26, 32, 48)
	inspector.Visible = false
	inspector.Parent = gui
	corner(inspector, 14)
	borderStroke(inspector, Color3.fromRGB(255, 206, 68), 3.5)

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

	local upgradeBtn = makeButton({ Name = "UpgradeBtn", Text = "⬆ UPGRADE", Size = UDim2.new(1, -24, 0, 40), Position = UDim2.new(0, 12, 0, 114), Color = Color3.fromRGB(68, 198, 92), Parent = inspector })
	local sellBtn = makeButton({ Name = "SellBtn", Text = "💰 SELL", Size = UDim2.new(1, -24, 0, 38), Position = UDim2.new(0, 12, 0, 162), Color = Color3.fromRGB(224, 82, 82), Parent = inspector })

	-- ============================================================
	-- GACHA MODAL (Image 6-style 3D Stud Hero Cards + Exact % Odds!)
	-- ============================================================
	local gachaModal = Instance.new("Frame")
	gachaModal.Name = "GachaModal"
	gachaModal.Size = UDim2.fromOffset(620, 470)
	gachaModal.Position = UDim2.new(0.5, -310, 0.5, -235)
	gachaModal.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
	gachaModal.Visible = false
	gachaModal.Parent = gui
	corner(gachaModal, 18)
	borderStroke(gachaModal, Color3.fromRGB(255, 208, 66), 4.5)

	local gTitle = Instance.new("TextLabel")
	gTitle.Size = UDim2.new(1, -70, 0, 42)
	gTitle.Position = UDim2.new(0, 18, 0, 10)
	gTitle.BackgroundTransparency = 1
	gTitle.Font = Enum.Font.FredokaOne
	gTitle.Text = "✨ HERO SUMMON GACHA"
	gTitle.TextColor3 = Color3.fromRGB(255, 232, 112)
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

		-- Name at top (Image 6 style!)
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

		-- Live 3D Stud Minifigure Preview in center!
		createHeroViewport(card, unit.Id, UDim2.new(1, -12, 0, 82), UDim2.new(0, 6, 0, 22), false)

		-- Rarity & % Odds at bottom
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
	gachaResultBox.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
	gachaResultBox.Font = Enum.Font.FredokaOne
	gachaResultBox.Text = "Roll the Giant Chest to unlock Classic Stud Heroes!"
	gachaResultBox.TextColor3 = Color3.fromRGB(255, 232, 118)
	gachaResultBox.TextWrapped = true
	gachaResultBox.TextScaled = true
	gachaResultBox.Parent = gachaModal
	corner(gachaResultBox, 10)

	local roll1Btn = makeButton({
		Name = "Roll1Btn",
		Text = string.format("🎲 ROLL 1x (%d 💎)", Constants.GACHA_SINGLE_COST),
		Size = UDim2.fromOffset(280, 54),
		Position = UDim2.new(0, 16, 1, -66),
		Color = Color3.fromRGB(64, 176, 255),
		Parent = gachaModal,
	})
	local roll5Btn = makeButton({
		Name = "Roll5Btn",
		Text = string.format("✨ ROLL 5x (%d 💎)", Constants.GACHA_MULTI_COST),
		Size = UDim2.fromOffset(280, 54),
		Position = UDim2.new(1, -296, 1, -66),
		Color = Color3.fromRGB(192, 92, 255),
		Parent = gachaModal,
	})

	-- ============================================================
	-- UNITS / PARTY MODAL (Image 6-style 3D Stud Hero Cards!)
	-- ============================================================
	local partyModal = Instance.new("Frame")
	partyModal.Name = "PartyModal"
	partyModal.Size = UDim2.fromOffset(620, 420)
	partyModal.Position = UDim2.new(0.5, -310, 0.5, -210)
	partyModal.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
	partyModal.Visible = false
	partyModal.Parent = gui
	corner(partyModal, 18)
	borderStroke(partyModal, Color3.fromRGB(78, 188, 255), 4.5)

	local pTitle = Instance.new("TextLabel")
	pTitle.Size = UDim2.new(1, -70, 0, 40)
	pTitle.Position = UDim2.new(0, 18, 0, 10)
	pTitle.BackgroundTransparency = 1
	pTitle.Font = Enum.Font.FredokaOne
	pTitle.Text = "⚔️ MY UNITS & PARTY (Equip up to 5)"
	pTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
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
	partyHint.TextColor3 = Color3.fromRGB(185, 214, 248)
	partyHint.TextXAlignment = Enum.TextXAlignment.Left
	partyHint.TextScaled = true
	partyHint.Parent = partyModal

	local partyGrid = Instance.new("Frame")
	partyGrid.Size = UDim2.new(1, -32, 0, 318)
	partyGrid.Position = UDim2.new(0, 16, 0, 86)
	partyGrid.BackgroundTransparency = 1
	partyGrid.Parent = partyModal

	local pGridLayout = Instance.new("UIGridLayout")
	pGridLayout.CellSize = UDim2.fromOffset(188, 152)
	pGridLayout.CellPadding = UDim2.fromOffset(10, 10)
	pGridLayout.Parent = partyGrid

	-- Pre-build Unit Cards once (so 3D Viewports don't rebuild on every state tick!)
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
			callbacks.OnAction("ToggleParty", unit.Id)
		end)

		unitCardRefs[unit.Id] = { Card = card, Status = statusLbl, Stroke = st, Viewport = vp }
	end

	-- ============================================================
	-- VICTORY / DEFEAT OVERLAY
	-- ============================================================
	local resultModal = Instance.new("Frame")
	resultModal.Name = "ResultModal"
	resultModal.Size = UDim2.fromOffset(420, 230)
	resultModal.Position = UDim2.new(0.5, -210, 0.5, -115)
	resultModal.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
	resultModal.Visible = false
	resultModal.Parent = gui
	corner(resultModal, 18)
	borderStroke(resultModal, Color3.fromRGB(255, 212, 64), 4)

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

	local replayBtn = makeButton({ Name = "ReplayBtn", Text = "🔄 PLAY AGAIN", Size = UDim2.fromOffset(180, 54), Position = UDim2.new(0, 20, 1, -72), Color = Color3.fromRGB(72, 204, 88), Parent = resultModal })
	local backLobbyBtn = makeButton({ Name = "BackLobbyBtn", Text = "🏠 LOBBY", Size = UDim2.fromOffset(180, 54), Position = UDim2.new(1, -200, 1, -72), Color = Color3.fromRGB(68, 152, 240), Parent = resultModal })

	-- ============================================================
	-- TOAST BANNER
	-- ============================================================
	local toastLbl = Instance.new("TextLabel")
	toastLbl.Name = "Toast"
	toastLbl.Size = UDim2.fromOffset(480, 42)
	toastLbl.Position = UDim2.new(0.5, -240, 0, 70)
	toastLbl.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
	toastLbl.BackgroundTransparency = 0.08
	toastLbl.Font = Enum.Font.FredokaOne
	toastLbl.Text = ""
	toastLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	toastLbl.TextScaled = true
	toastLbl.Visible = false
	toastLbl.Parent = gui
	corner(toastLbl, 10)
	borderStroke(toastLbl, Color3.fromRGB(255, 255, 255), 2.5)
	textOutline(toastLbl, 2)

	-- Button Wiring
	gachaNavBtn.MouseButton1Click:Connect(function()
		partyModal.Visible = false
		gachaModal.Visible = not gachaModal.Visible
	end)
	unitsNavBtn.MouseButton1Click:Connect(function()
		gachaModal.Visible = false
		partyModal.Visible = not partyModal.Visible
	end)
	playNavBtn.MouseButton1Click:Connect(function()
		gachaModal.Visible = false
		partyModal.Visible = false
		callbacks.OnAction("EnterStage")
	end)
	gClose.MouseButton1Click:Connect(function() gachaModal.Visible = false end)
	pClose.MouseButton1Click:Connect(function() partyModal.Visible = false end)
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
		if selectedPadForInspector then callbacks.OnAction("UpgradeTower", selectedPadForInspector) end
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
		toastLbl.Position = UDim2.new(0.5, -240, 0, 62)
		TweenService:Create(toastLbl, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -240, 0, 72),
		}):Play()
		task.delay(2.6, function()
			if toastToken == myToken then toastLbl.Visible = false end
		end)
	end

	function api.OpenGacha()
		partyModal.Visible = false
		gachaModal.Visible = true
	end

	function api.CloseGacha()
		gachaModal.Visible = false
	end

	function api.OpenParty()
		gachaModal.Visible = false
		partyModal.Visible = true
	end

	function api.ShowGachaResults(results: { { UnitId: string, IsNew: boolean } })
		local names = {}
		for _, r in ipairs(results) do
			local u = Units.ById[r.UnitId]
			if u then
				table.insert(names, string.format("%s%s", u.Name, if r.IsNew then " [NEW!]" else ""))
			end
		end
		gachaResultBox.Text = "Pulled: " .. table.concat(names, "  •  ")
	end

	function api.SetCameraModeLabel(isTD: boolean)
		camBtn.Text = if isTD then "📷 CAM: TD" else "📷 CAM: FREE"
	end

	function api.ShowInspector(towerData: { PadId: number, UnitId: string, Level: number, TotalSpent: number }?)
		if not towerData then
			selectedPadForInspector = nil
			inspector.Visible = false
			return
		end
		selectedPadForInspector = towerData.PadId
		local def = Units.ById[towerData.UnitId]
		local stats = Units.GetStatsAtLevel(towerData.UnitId, towerData.Level)
		inspTitle.Text = string.format("%s Lv.%d", def.Name, towerData.Level)
		inspStats.Text = string.format("DMG: %d   RNG: %d   CD: %.2fs\n%s", stats.Damage, math.floor(stats.Range), stats.Cooldown, def.Description)
		if towerData.Level >= Constants.MAX_TOWER_LEVEL then
			upgradeBtn.Text = "★ MAX LEVEL ★"
			upgradeBtn.BackgroundColor3 = Color3.fromRGB(130, 140, 160)
		else
			upgradeBtn.Text = string.format("⬆ UPGRADE (%d 💰)", stats.UpgradeCost)
			upgradeBtn.BackgroundColor3 = Color3.fromRGB(68, 198, 92)
		end
		local refund = math.floor(towerData.TotalSpent * Constants.SELL_REFUND_RATIO)
		sellBtn.Text = string.format("💰 SELL (+%d 💰)", refund)
		inspector.Visible = true
	end

	local lastPartyKey = ""

	function api.RenderState(state: any)
		local profile = state.Profile
		local m = state.Match
		local inStage = state.InStage == true

		gemsRow.Text = "💎 " .. tostring(profile.Gems)
		winsRow.Text = "🏆 " .. tostring(profile.Wins) .. " Wins"
		coinsLbl.Text = "💰 " .. tostring(m.Coins)
		hpLbl.Text = string.format("❤️ %d/%d", m.BaseHP, m.MaxBaseHP)
		waveLbl.Text = string.format("🌊 Wave %d/%d", m.Wave, m.TotalWaves)

		topBar.Visible = inStage
		lobbyLeft.Visible = not inStage
		stageRight.Visible = inStage
		stageBottom.Visible = inStage
		if not inStage then
			inspector.Visible = false
			resultModal.Visible = false
		else
			gachaModal.Visible = false
			partyModal.Visible = false
		end

		startWaveBtn.Text = if m.WaveInProgress then "⚔️ FIGHTING..." else "▶ START WAVE"
		startWaveBtn.BackgroundColor3 = if m.WaveInProgress then Color3.fromRGB(110, 120, 140) else Color3.fromRGB(72, 204, 86)
		speedBtn.Text = string.format("⚡ SPEED: %dx", m.GameSpeed)
		autoBtn.Text = if m.AutoWave then "🔁 AUTO: ON" else "🔁 AUTO: OFF"
		autoBtn.BackgroundColor3 = if m.AutoWave then Color3.fromRGB(68, 186, 255) else Color3.fromRGB(118, 128, 148)
		quickSummonBtn.Text = string.format("🎲 SUMMON\n%d 💰", m.SummonCost)
		quickSummonBtn.BackgroundColor3 = if m.Coins >= m.SummonCost then Color3.fromRGB(76, 206, 92) else Color3.fromRGB(130, 96, 96)

		if inStage and m.MatchResult ~= "None" then
			resultModal.Visible = true
			if m.MatchResult == "Victory" then
				resultTitle.Text = "🏆 VICTORY!"
				resultTitle.TextColor3 = Color3.fromRGB(255, 220, 72)
				resultSub.Text = "Emerald Sky Keep Saved! Gems awarded!"
			else
				resultTitle.Text = "💀 DEFEAT"
				resultTitle.TextColor3 = Color3.fromRGB(255, 96, 102)
				resultSub.Text = string.format("Reached Wave %d — Roll stronger heroes in Lobby!", m.Wave)
			end
		else
			resultModal.Visible = false
		end

		-- Update pre-built Unit Cards in Units/Party Modal
		for _, unit in ipairs(Units.List) do
			local ref = unitCardRefs[unit.Id]
			if ref then
				local count = profile.OwnedUnits[unit.Id] or 0
				local equipped = table.find(profile.Party, unit.Id) ~= nil
				ref.Viewport.ImageColor3 = if count > 0 then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(36, 40, 52)
				if equipped then
					ref.Stroke.Color = Color3.fromRGB(92, 255, 118)
					ref.Status.Text = "✓ EQUIPPED"
					ref.Status.TextColor3 = Color3.fromRGB(118, 255, 138)
				elseif count > 0 then
					ref.Stroke.Color = Color3.fromRGB(16, 18, 26)
					ref.Status.Text = string.format("Owned x%d", count)
					ref.Status.TextColor3 = Color3.fromRGB(255, 255, 255)
				else
					ref.Stroke.Color = Color3.fromRGB(16, 18, 26)
					ref.Status.Text = "🔒 LOCKED"
					ref.Status.TextColor3 = Color3.fromRGB(170, 178, 198)
				end
			end
		end

		-- Rebuild Bottom Party Slots only when Party changes
		local partyKey = table.concat(profile.Party, ",")
		if partyKey ~= lastPartyKey then
			lastPartyKey = partyKey
			for _, child in ipairs(partySlotsFrame:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end
			for i = 1, Constants.MAX_PARTY_SIZE do
				local uid = profile.Party[i]
				local slot = Instance.new("Frame")
				slot.Size = UDim2.fromOffset(74, 88)
				slot.BackgroundColor3 = Color3.fromRGB(38, 46, 66)
				slot.Parent = partySlotsFrame
				corner(slot, 10)

				if uid and Units.ById[uid] then
					local u = Units.ById[uid]
					borderStroke(slot, Units.RarityColors[u.Rarity], 3)
					createHeroViewport(slot, uid, UDim2.new(1, -4, 0, 58), UDim2.new(0, 2, 0, 2), false)

					local nm = Instance.new("TextLabel")
					nm.Size = UDim2.new(1, -6, 0, 24)
					nm.Position = UDim2.new(0, 3, 1, -26)
					nm.BackgroundTransparency = 1
					nm.Font = Enum.Font.FredokaOne
					nm.Text = u.Name
					nm.TextColor3 = Color3.fromRGB(255, 255, 255)
					nm.TextScaled = true
					nm.ZIndex = 3
					nm.Parent = slot
					textOutline(nm, 2)
				else
					borderStroke(slot, Color3.fromRGB(64, 72, 92), 2)
					local emptyLbl = Instance.new("TextLabel")
					emptyLbl.Size = UDim2.fromScale(1, 1)
					emptyLbl.BackgroundTransparency = 1
					emptyLbl.Font = Enum.Font.FredokaOne
					emptyLbl.Text = "+"
					emptyLbl.TextColor3 = Color3.fromRGB(96, 108, 130)
					emptyLbl.TextScaled = true
					emptyLbl.Parent = slot
				end
			end
		end

		if selectedPadForInspector then
			api.ShowInspector(m.Towers[tostring(selectedPadForInspector)])
		end
	end

	return api
end

return UIBuilder
