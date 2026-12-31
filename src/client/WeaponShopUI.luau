--!strict

-- Blacksmith / Weapon Shop Modal (EXACTLY matching the Blacksmith Classic-Stud Reference!)
--  * Bright Cyan-Blue Stud Header with Weapon Icon, Title, Coin Balance, & Red Square [X]
--  * Category Tabs below Header: [Close Combat] (Red Stud) & [Ranged] (Orange Stud)
--  * Horizontal Scrolling Vibrant Rarity-Colored Stud Cards with Crisp White Inner Border:
--      - Top: Bold Weapon Name + "#N Rarity"
--      - Center: Big Weapon Showcase (custom 2D PNG when provided, else live 3D ViewportFrame!)
--      - Below Weapon: Dark Rounded Pill "X Damage"
--      - Bottom: Crisp Lime-Green "$Price" (Red if unaffordable) / "EQUIP" / Grey "EQUIPPED"

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local WeaponModels = require(Shared:WaitForChild("WeaponModels"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local WeaponShopUI = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local SWORD_HEADER_ICON = "rbxassetid://17368087730"
local COIN_ICON = "rbxassetid://17368060122"

-- Vibrant Full-Card Stud Palettes matching the Blacksmith Reference (Village/Royal/Elemental/Arcane/Divine/Legendary!)
local CARD_PALETTES: { [string]: { Top: Color3, Bottom: Color3, PillBg: Color3 } } = {
	Common = {
		Top = Color3.fromRGB(206, 214, 228),
		Bottom = Color3.fromRGB(152, 164, 186),
		PillBg = Color3.fromRGB(64, 72, 88),
	},
	Uncommon = {
		Top = Color3.fromRGB(108, 242, 120),
		Bottom = Color3.fromRGB(48, 202, 74),
		PillBg = Color3.fromRGB(26, 86, 40),
	},
	Rare = {
		Top = Color3.fromRGB(98, 198, 255),
		Bottom = Color3.fromRGB(42, 134, 236),
		PillBg = Color3.fromRGB(24, 58, 110),
	},
	Epic = {
		Top = Color3.fromRGB(196, 124, 255),
		Bottom = Color3.fromRGB(142, 72, 236),
		PillBg = Color3.fromRGB(64, 34, 114),
	},
	Legendary = {
		Top = Color3.fromRGB(255, 224, 104),
		Bottom = Color3.fromRGB(242, 168, 34),
		PillBg = Color3.fromRGB(112, 74, 18),
	},
	Mythic = {
		Top = Color3.fromRGB(248, 96, 222),
		Bottom = Color3.fromRGB(178, 38, 196),
		PillBg = Color3.fromRGB(96, 24, 108),
	},
	Secret = {
		Top = Color3.fromRGB(86, 94, 116),
		Bottom = Color3.fromRGB(36, 42, 58),
		PillBg = Color3.fromRGB(20, 24, 36),
	},
	Divine = {
		Top = Color3.fromRGB(255, 224, 104),
		Bottom = Color3.fromRGB(242, 168, 34),
		PillBg = Color3.fromRGB(112, 74, 18),
	},
}

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function textOutline(lbl: TextLabel | TextButton, thickness: number?)
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(10, 12, 18)
	s.Thickness = thickness or 2.6
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = lbl
	return s
end

local function setGradient(parent: GuiObject, topCol: Color3, botCol: Color3)
	local existing = parent:FindFirstChildOfClass("UIGradient")
	if existing then existing:Destroy() end
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(topCol, botCol)
	g.Rotation = 90
	g.Parent = parent
	return g
end

local function addStudOverlay(parent: GuiObject, tilePx: number?, transparency: number?, radius: number?, zIndex: number?)
	local ov = Instance.new("ImageLabel")
	ov.Name = "StudTexture"
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundTransparency = 1
	ov.Image = STUD_UI_TEX
	ov.ScaleType = Enum.ScaleType.Tile
	ov.TileSize = UDim2.fromOffset(tilePx or 18, tilePx or 18)
	ov.ImageColor3 = Color3.fromRGB(0, 0, 0)
	ov.ImageTransparency = transparency or 0.84
	ov.ZIndex = zIndex or 1
	ov.Parent = parent
	if radius and radius > 0 then
		corner(ov, radius)
	end
	return ov
end

function WeaponShopUI.Build(opts: {
	Parent: Instance,
	OnAction: (action: string, arg1: any?, arg2: any?) -> (),
	OnClose: () -> (),
})
	-- Outer Dark Translucent Modal Shell
	local modal = Instance.new("Frame")
	modal.Name = "WeaponShopModal"
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Size = UDim2.fromOffset(880, 524)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
	modal.BackgroundTransparency = 0.22
	modal.Visible = false
	modal.ZIndex = 6
	modal.Parent = opts.Parent
	corner(modal, 10)
	stroke(modal, Color3.fromRGB(8, 10, 14), 4.5)

	local modalScale = Instance.new("UIScale")
	modalScale.Name = "PopupScale"
	modalScale.Scale = 1
	modalScale.Parent = modal

	-- ============================================================
	-- HEADER BAR (Bright Cyan-Blue Classic Stud Bar!)
	-- ============================================================
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 58)
	header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	header.BorderSizePixel = 0
	header.ClipsDescendants = true
	header.ZIndex = 7
	header.Parent = modal
	corner(header, 8)
	setGradient(header, Color3.fromRGB(48, 224, 255), Color3.fromRGB(22, 138, 246))
	addStudOverlay(header, 16, 0.84, 8, 7)

	-- Sharp bottom edge on header so it sits flush over body
	local hFlatBot = Instance.new("Frame")
	hFlatBot.Size = UDim2.new(1, 0, 0, 10)
	hFlatBot.Position = UDim2.new(0, 0, 1, -10)
	hFlatBot.BackgroundColor3 = Color3.fromRGB(22, 138, 246)
	hFlatBot.BorderSizePixel = 0
	hFlatBot.ZIndex = 6
	hFlatBot.Parent = header

	local hDiv = Instance.new("Frame")
	hDiv.Size = UDim2.new(1, 0, 0, 4)
	hDiv.Position = UDim2.new(0, 0, 1, -4)
	hDiv.BackgroundColor3 = Color3.fromRGB(8, 10, 14)
	hDiv.BorderSizePixel = 0
	hDiv.ZIndex = 9
	hDiv.Parent = header

	local hIcon = Instance.new("ImageLabel")
	hIcon.Size = UDim2.fromOffset(42, 42)
	hIcon.Position = UDim2.new(0, 14, 0.5, -22)
	hIcon.BackgroundTransparency = 1
	hIcon.Image = SWORD_HEADER_ICON
	hIcon.ScaleType = Enum.ScaleType.Fit
	hIcon.ZIndex = 9
	hIcon.Parent = header

	local hTitle = Instance.new("TextLabel")
	hTitle.Size = UDim2.fromOffset(280, 38)
	hTitle.Position = UDim2.new(0, 64, 0.5, -20)
	hTitle.BackgroundTransparency = 1
	hTitle.FontFace = Constants.GAME_FONT
	hTitle.Text = "Blacksmith"
	hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	hTitle.TextXAlignment = Enum.TextXAlignment.Left
	hTitle.TextScaled = true
	hTitle.ZIndex = 9
	hTitle.Parent = header
	textOutline(hTitle, 3.0)

	-- Coin Balance Pill (neat right-side readout before Close button)
	local coinPill = Instance.new("Frame")
	coinPill.AnchorPoint = Vector2.new(1, 0.5)
	coinPill.Size = UDim2.fromOffset(164, 36)
	coinPill.Position = UDim2.new(1, -64, 0.5, -1)
	coinPill.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
	coinPill.BackgroundTransparency = 0.20
	coinPill.ZIndex = 9
	coinPill.Parent = header
	corner(coinPill, 8)
	stroke(coinPill, Color3.fromRGB(255, 224, 82), 2.4)

	local cIco = Instance.new("ImageLabel")
	cIco.Size = UDim2.fromOffset(26, 26)
	cIco.Position = UDim2.new(0, 8, 0.5, -13)
	cIco.BackgroundTransparency = 1
	cIco.Image = COIN_ICON
	cIco.ScaleType = Enum.ScaleType.Fit
	cIco.ZIndex = 10
	cIco.Parent = coinPill

	local coinLbl = Instance.new("TextLabel")
	coinLbl.Size = UDim2.new(1, -42, 1, -4)
	coinLbl.Position = UDim2.new(0, 38, 0, 2)
	coinLbl.BackgroundTransparency = 1
	coinLbl.FontFace = Constants.GAME_FONT
	coinLbl.Text = "$0"
	coinLbl.TextColor3 = Color3.fromRGB(255, 236, 102)
	coinLbl.TextXAlignment = Enum.TextXAlignment.Left
	coinLbl.TextScaled = true
	coinLbl.ZIndex = 10
	coinLbl.Parent = coinPill
	textOutline(coinLbl, 2.2)

	-- Square Red Close Button [X] matching Reference!
	local closeBtn = Instance.new("TextButton")
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Size = UDim2.fromOffset(40, 40)
	closeBtn.Position = UDim2.new(1, -12, 0.5, -1)
	closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.FontFace = Constants.GAME_FONT
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextScaled = true
	closeBtn.ZIndex = 10
	closeBtn.Parent = header
	corner(closeBtn, 4)
	stroke(closeBtn, Color3.fromRGB(10, 12, 16), 3.0)
	setGradient(closeBtn, Color3.fromRGB(255, 108, 108), Color3.fromRGB(224, 52, 62))
	textOutline(closeBtn, 2.4)
	closeBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		opts.OnClose()
	end)

	-- ============================================================
	-- CATEGORY TABS: [Close Combat] (Red Stud) & [Ranged] (Orange Stud)
	-- ============================================================
	local tabBar = Instance.new("Frame")
	tabBar.AnchorPoint = Vector2.new(0.5, 0)
	tabBar.Size = UDim2.fromOffset(448, 44)
	tabBar.Position = UDim2.new(0.5, 0, 0, 68)
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 8
	tabBar.Parent = modal

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabLayout.Padding = UDim.new(0, 16)
	tabLayout.Parent = tabBar

	local activeTab = "CloseCombat"

	local function makeCategoryTab(name: string, label: string, order: number, activeTop: Color3, activeBot: Color3, idleTop: Color3, idleBot: Color3): (TextButton, UIStroke, Color3, Color3, Color3, Color3)
		local tab = Instance.new("TextButton")
		tab.Name = name
		tab.LayoutOrder = order
		tab.Size = UDim2.fromOffset(214, 42)
		tab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		tab.Text = ""
		tab.AutoButtonColor = true
		tab.ClipsDescendants = true
		tab.ZIndex = 8
		tab.Parent = tabBar
		corner(tab, 4)
		local tStroke = stroke(tab, Color3.fromRGB(10, 12, 16), 3.0)
		addStudOverlay(tab, 14, 0.80, 4, 8)

		-- Crisp inner bevel rim like Reference!
		local rim = Instance.new("Frame")
		rim.Size = UDim2.new(1, -6, 1, -6)
		rim.Position = UDim2.fromOffset(3, 3)
		rim.BackgroundTransparency = 1
		rim.ZIndex = 9
		rim.Parent = tab
		local rimStroke = stroke(rim, Color3.fromRGB(255, 255, 255), 1.6)
		rimStroke.Transparency = 0.45

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -12, 1, -8)
		lbl.Position = UDim2.fromOffset(6, 4)
		lbl.BackgroundTransparency = 1
		lbl.FontFace = Constants.GAME_FONT
		lbl.Text = label
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextScaled = true
		lbl.ZIndex = 10
		lbl.Parent = tab
		textOutline(lbl, 2.5)

		return tab, tStroke, activeTop, activeBot, idleTop, idleBot
	end

	local closeTab, closeStroke = makeCategoryTab(
		"CloseCombatTab",
		"Close Combat",
		1,
		Color3.fromRGB(214, 52, 62), Color3.fromRGB(142, 22, 32),
		Color3.fromRGB(255, 168, 42), Color3.fromRGB(224, 118, 18)
	)
	local rangedTab, rangedStroke = makeCategoryTab(
		"RangedTab",
		"Ranged",
		2,
		Color3.fromRGB(214, 52, 62), Color3.fromRGB(142, 22, 32),
		Color3.fromRGB(255, 178, 52), Color3.fromRGB(232, 126, 22)
	)

	-- ============================================================
	-- HORIZONTAL SCROLLING CARD TRAY
	-- ============================================================
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -24, 1, -132)
	scroll.Position = UDim2.new(0, 12, 0, 122)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.ScrollBarThickness = 8
	scroll.ScrollBarImageColor3 = Color3.fromRGB(68, 198, 255)
	scroll.Active = true
	scroll.ZIndex = 7
	scroll.Parent = modal

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Horizontal
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 12)
	listLayout.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.Parent = scroll

	-- Empty state for Ranged tab until ranged weapons are added
	local emptyRanged = Instance.new("TextLabel")
	emptyRanged.Name = "EmptyRangedNotice"
	emptyRanged.AnchorPoint = Vector2.new(0.5, 0.5)
	emptyRanged.Size = UDim2.fromOffset(520, 90)
	emptyRanged.Position = UDim2.new(0.5, 0, 0.5, 42)
	emptyRanged.BackgroundTransparency = 1
	emptyRanged.FontFace = Constants.GAME_FONT
	emptyRanged.Text = "Ranged Weapons Coming Soon!\nCheck back after the Blacksmith forges new Bows & Staves."
	emptyRanged.TextColor3 = Color3.fromRGB(220, 232, 248)
	emptyRanged.TextWrapped = true
	emptyRanged.TextSize = 24
	emptyRanged.Visible = false
	emptyRanged.ZIndex = 9
	emptyRanged.Parent = modal
	textOutline(emptyRanged, 2.4)

	type CardRef = {
		WeaponId: string,
		Category: string,
		Card: Frame,
		Btn: TextButton,
		BtnLbl: TextLabel,
	}
	local cardRefs: { CardRef } = {}
	local spinningModels: { { Model: Model, Center: Vector3 } } = {}

	-- Gentle showroom spin on 3D Weapon Viewports ONLY while Weapon Shop is open!
	RunService.RenderStepped:Connect(function()
		if not modal.Visible then return end
		local t = os.clock()
		for _, entry in ipairs(spinningModels) do
			if entry.Model.Parent then
				entry.Model:PivotTo(
					CFrame.Angles(0, t * 0.70, 0)
					* CFrame.Angles(math.rad(-24), 0, math.rad(14))
					* CFrame.new(-entry.Center)
				)
			end
		end
	end)

	local function getWeaponCategory(w: any): string
		if w.Category == "Ranged" or w.Shape == "Bow" or w.Shape == "Staff" or w.Shape == "Crossbow" then
			return "Ranged"
		end
		return "CloseCombat"
	end

	local function applyTabVisuals()
		local isClose = (activeTab == "CloseCombat")
		if isClose then
			setGradient(closeTab, Color3.fromRGB(204, 42, 54), Color3.fromRGB(132, 18, 28))
			setGradient(rangedTab, Color3.fromRGB(255, 186, 56), Color3.fromRGB(234, 126, 22))
			closeStroke.Thickness = 3.6
			rangedStroke.Thickness = 2.8
		else
			setGradient(closeTab, Color3.fromRGB(255, 186, 56), Color3.fromRGB(234, 126, 22))
			setGradient(rangedTab, Color3.fromRGB(204, 42, 54), Color3.fromRGB(132, 18, 28))
			closeStroke.Thickness = 2.8
			rangedStroke.Thickness = 3.6
		end

		local visibleCount = 0
		for _, ref in ipairs(cardRefs) do
			local show = (ref.Category == activeTab)
			ref.Card.Visible = show
			if show then
				visibleCount += 1
			end
		end
		scroll.CanvasPosition = Vector2.zero
		emptyRanged.Visible = (visibleCount == 0)
	end

	closeTab.MouseButton1Click:Connect(function()
		if activeTab == "CloseCombat" then return end
		SoundController.PlayClick()
		activeTab = "CloseCombat"
		applyTabVisuals()
	end)
	rangedTab.MouseButton1Click:Connect(function()
		if activeTab == "Ranged" then return end
		SoundController.PlayClick()
		activeTab = "Ranged"
		applyTabVisuals()
	end)

	-- Build Weapon Cards (EXACT Blacksmith Card Anatomy!)
	for idx, wId in ipairs(Constants.WEAPON_ORDER) do
		local w = Constants.WEAPONS[wId]
		if not w then continue end
		local pal = CARD_PALETTES[w.Rarity] or CARD_PALETTES.Common
		local category = getWeaponCategory(w)

		-- Outer White Rim Frame (exact crisp white border around the stud card!)
		local card = Instance.new("Frame")
		card.Name = "Card_" .. wId
		card.LayoutOrder = idx
		card.Size = UDim2.fromOffset(224, 372)
		card.BackgroundColor3 = Color3.fromRGB(248, 250, 255)
		card.BorderSizePixel = 0
		card.ClipsDescendants = true
		card.ZIndex = 8
		card.Parent = scroll
		stroke(card, Color3.fromRGB(8, 10, 14), 3.2)

		-- Inner Vibrant Rarity-Colored Stud Plate!
		local inner = Instance.new("Frame")
		inner.Size = UDim2.new(1, -8, 1, -8)
		inner.Position = UDim2.fromOffset(4, 4)
		inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		inner.BorderSizePixel = 0
		inner.ClipsDescendants = true
		inner.ZIndex = 8
		inner.Parent = card
		setGradient(inner, pal.Top, pal.Bottom)
		addStudOverlay(inner, 18, 0.84, 0, 8)

		-- 1) TOP: Bold Weapon Name
		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -12, 0, 34)
		nameLbl.Position = UDim2.new(0, 6, 0, 8)
		nameLbl.BackgroundTransparency = 1
		nameLbl.FontFace = Constants.GAME_FONT
		nameLbl.Text = w.Name
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.TextScaled = true
		nameLbl.ZIndex = 10
		nameLbl.Parent = inner
		textOutline(nameLbl, 3.0)

		-- 2) SUBTITLE: "#N Rarity"
		local subLbl = Instance.new("TextLabel")
		subLbl.Size = UDim2.new(1, -12, 0, 22)
		subLbl.Position = UDim2.new(0, 6, 0, 42)
		subLbl.BackgroundTransparency = 1
		subLbl.FontFace = Constants.GAME_FONT
		subLbl.Text = string.format("#%d %s", idx, w.Rarity)
		subLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		subLbl.TextScaled = true
		subLbl.ZIndex = 10
		subLbl.Parent = inner
		textOutline(subLbl, 2.2)

		-- 3) CENTER: Big Weapon Display (prefers custom 2D ShopIcon when set, else live 3D ViewportFrame!)
		local artWrap = Instance.new("Frame")
		artWrap.Size = UDim2.new(1, -16, 0, 184)
		artWrap.Position = UDim2.new(0, 8, 0, 68)
		artWrap.BackgroundTransparency = 1
		artWrap.ZIndex = 9
		artWrap.Parent = inner

		local customShopIcon = (w :: any).ShopIcon
		if type(customShopIcon) == "string" and customShopIcon ~= "" then
			local img = Instance.new("ImageLabel")
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.Position = UDim2.fromScale(0.5, 0.5)
			img.Size = UDim2.fromOffset(168, 168)
			img.BackgroundTransparency = 1
			img.Image = customShopIcon
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = 10
			img.Parent = artWrap
		elseif w.Shape == "Fist" then
			local fistImg = Instance.new("ImageLabel")
			fistImg.AnchorPoint = Vector2.new(0.5, 0.5)
			fistImg.Position = UDim2.fromScale(0.5, 0.5)
			fistImg.Size = UDim2.fromOffset(138, 138)
			fistImg.BackgroundTransparency = 1
			fistImg.Image = w.Icon
			fistImg.ScaleType = Enum.ScaleType.Fit
			fistImg.ZIndex = 10
			fistImg.Parent = artWrap
		else
			local vp = WeaponModels.MountViewport(artWrap, wId, 10)
			if vp then
				local wm = vp:FindFirstChildOfClass("WorldModel")
				local m = if wm then wm:FindFirstChildOfClass("Model") else nil
				if m then
					local bbCF = m:GetBoundingBox()
					table.insert(spinningModels, { Model = m, Center = bbCF.Position })
				end
			end
		end

		-- 4) BELOW WEAPON: Dark Rounded Capsule "X Damage" (exact Blacksmith style!)
		local dmgPill = Instance.new("Frame")
		dmgPill.AnchorPoint = Vector2.new(0.5, 0)
		dmgPill.Size = UDim2.new(1, -18, 0, 34)
		dmgPill.Position = UDim2.new(0.5, 0, 1, -98)
		dmgPill.BackgroundColor3 = pal.PillBg
		dmgPill.BackgroundTransparency = 0.14
		dmgPill.ZIndex = 10
		dmgPill.Parent = inner
		corner(dmgPill, 10)
		stroke(dmgPill, Color3.fromRGB(10, 12, 16), 2.4)

		local dmgLbl = Instance.new("TextLabel")
		dmgLbl.Size = UDim2.new(1, -12, 1, -6)
		dmgLbl.Position = UDim2.fromOffset(6, 3)
		dmgLbl.BackgroundTransparency = 1
		dmgLbl.FontFace = Constants.GAME_FONT
		dmgLbl.Text = Constants.FormatNumber(w.Damage) .. " Damage"
		dmgLbl.TextColor3 = Color3.fromRGB(255, 224, 118)
		dmgLbl.TextScaled = true
		dmgLbl.ZIndex = 11
		dmgLbl.Parent = dmgPill
		textOutline(dmgLbl, 2.4)

		-- 5) BOTTOM: Sharp-Cornered Full-Width Action Button ($Price / EQUIP / EQUIPPED)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -16, 0, 44)
		btn.Position = UDim2.new(0, 8, 1, -54)
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = ""
		btn.AutoButtonColor = true
		btn.ClipsDescendants = true
		btn.ZIndex = 10
		btn.Parent = inner
		corner(btn, 3)
		stroke(btn, Color3.fromRGB(10, 12, 16), 2.8)

		local bScale = Instance.new("UIScale")
		bScale.Scale = 1
		bScale.Parent = btn

		local btnLbl = Instance.new("TextLabel")
		btnLbl.Size = UDim2.new(1, -10, 1, -8)
		btnLbl.Position = UDim2.fromOffset(5, 4)
		btnLbl.BackgroundTransparency = 1
		btnLbl.FontFace = Constants.GAME_FONT
		btnLbl.Text = "$0"
		btnLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnLbl.TextScaled = true
		btnLbl.ZIndex = 11
		btnLbl.Parent = btn
		textOutline(btnLbl, 2.6)

		btn.MouseButton1Click:Connect(function()
			local state = btn:GetAttribute("BtnState")
			if state == "Equipped" then return end
			TweenService:Create(bScale, TweenInfo.new(0.08), { Scale = 0.93 }):Play()
			task.delay(0.08, function()
				TweenService:Create(bScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			end)
			if state == "Equip" then
				SoundController.PlayClick()
				opts.OnAction("EquipWeapon", wId)
			elseif state == "Buy" then
				SoundController.PlayBuy()
				opts.OnAction("BuyWeapon", wId)
			else
				SoundController.PlayError()
				opts.OnAction("BuyWeapon", wId)
			end
		end)

		table.insert(cardRefs, {
			WeaponId = wId,
			Category = category,
			Card = card,
			Btn = btn,
			BtnLbl = btnLbl,
		})
	end

	applyTabVisuals()

	local function render(profile: any)
		if not profile then return end
		local coins = profile.Coins or 0
		coinLbl.Text = "$" .. Constants.FormatNumber(coins)

		local owned = profile.OwnedWeapons or { [Constants.STARTER_WEAPON] = true }
		local equipped = profile.WeaponId or Constants.STARTER_WEAPON

		for _, ref in ipairs(cardRefs) do
			local w = Constants.WEAPONS[ref.WeaponId]
			if not w then continue end
			local isEq = (equipped == ref.WeaponId)
			local isOwned = (owned[ref.WeaponId] == true) or (w.Price <= 0)

			if isEq then
				ref.Btn:SetAttribute("BtnState", "Equipped")
				ref.BtnLbl.Text = "EQUIPPED"
				setGradient(ref.Btn, Color3.fromRGB(154, 162, 178), Color3.fromRGB(102, 110, 126))
			elseif isOwned then
				ref.Btn:SetAttribute("BtnState", "Equip")
				ref.BtnLbl.Text = "EQUIP"
				setGradient(ref.Btn, Color3.fromRGB(148, 255, 42), Color3.fromRGB(36, 212, 22))
			else
				local canAfford = coins >= w.Price
				ref.Btn:SetAttribute("BtnState", if canAfford then "Buy" else "Locked")
				ref.BtnLbl.Text = "$" .. Constants.FormatNumber(w.Price)
				if canAfford then
					setGradient(ref.Btn, Color3.fromRGB(148, 255, 42), Color3.fromRGB(36, 212, 22))
				else
					setGradient(ref.Btn, Color3.fromRGB(255, 114, 114), Color3.fromRGB(218, 56, 62))
				end
			end
		end
	end

	return {
		Modal = modal,
		Render = render,
	}
end

return WeaponShopUI
