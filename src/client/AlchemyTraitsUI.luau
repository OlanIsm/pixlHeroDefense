--!strict

-- Simple Translucent Classic-Stud Alchemy Traits Menu!
-- Left: Select Hero (Battle + Backpack) | Center: Hero Altar, Trait Badge, Live Stats & Reroll | Right: Trait Chances List

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Traits = require(Shared:WaitForChild("Traits"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local AlchemyTraitsUI = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, thickness: number)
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
	s.Thickness = thickness or 2.2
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

local function addStudOverlay(parent: GuiObject, tilePx: number?, transparency: number?, radius: number?)
	local ov = Instance.new("ImageLabel")
	ov.Name = "StudTexture"
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundTransparency = 1
	ov.Image = STUD_UI_TEX
	ov.ScaleType = Enum.ScaleType.Tile
	ov.TileSize = UDim2.fromOffset(tilePx or 18, tilePx or 18)
	ov.ImageColor3 = Color3.fromRGB(0, 0, 0)
	ov.ImageTransparency = transparency or 0.80
	ov.ZIndex = 1
	ov.Parent = parent
	if radius and radius > 0 then
		corner(ov, radius)
	end
	return ov
end

type CandidateHero = {
	Id: string,
	UnitId: string,
	Level: number,
	TraitId: string?,
	InBattle: boolean,
}

function AlchemyTraitsUI.Build(opts: {
	Parent: Instance,
	OnAction: (action: string, arg1: any?, arg2: any?) -> (),
	OnClose: () -> (),
})
	-- Main Translucent Modal (matches Index, Troops, LeaderShop & Rewards!)
	local modal = Instance.new("Frame")
	modal.Name = "AlchemyTraitsModal"
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Size = UDim2.fromOffset(846, 512)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
	modal.BackgroundTransparency = 0.34
	modal.Visible = false
	modal.ZIndex = 6
	modal.Parent = opts.Parent
	corner(modal, 16)
	stroke(modal, Color3.fromRGB(10, 12, 18), 4.5)

	local modalScale = Instance.new("UIScale")
	modalScale.Name = "PopupScale"
	modalScale.Scale = 1
	modalScale.Parent = modal

	-- ============================================================
	-- HEADER BAR (Magical Arcane Purple-Magenta Stud Texture!)
	-- ============================================================
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 56)
	header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	header.BorderSizePixel = 0
	header.ClipsDescendants = true
	header.ZIndex = 7
	header.Parent = modal
	corner(header, 14)
	setGradient(header, Color3.fromRGB(186, 84, 255), Color3.fromRGB(110, 34, 198))
	addStudOverlay(header, 18, 0.78, 14)

	local hDiv = Instance.new("Frame")
	hDiv.Size = UDim2.new(1, 0, 0, 4)
	hDiv.Position = UDim2.new(0, 0, 1, -4)
	hDiv.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
	hDiv.BorderSizePixel = 0
	hDiv.ZIndex = 8
	hDiv.Parent = header

	local hIcon = Instance.new("ImageLabel")
	hIcon.Size = UDim2.fromOffset(40, 40)
	hIcon.Position = UDim2.new(0, 12, 0.5, -20)
	hIcon.BackgroundTransparency = 1
	hIcon.Image = Traits.CRYSTAL_ICON
	hIcon.ScaleType = Enum.ScaleType.Fit
	hIcon.ZIndex = 9
	hIcon.Parent = header

	local hTitle = Instance.new("TextLabel")
	hTitle.Size = UDim2.fromOffset(290, 40)
	hTitle.Position = UDim2.new(0, 58, 0.5, -20)
	hTitle.BackgroundTransparency = 1
	hTitle.FontFace = Constants.GAME_FONT
	hTitle.Text = "Alchemy Traits"
	hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	hTitle.TextXAlignment = Enum.TextXAlignment.Left
	hTitle.TextScaled = true
	hTitle.ZIndex = 9
	hTitle.Parent = header
	textOutline(hTitle, 3.0)

	-- Crystal Balance Pill in Header (left of X button!)
	local crystalPill = Instance.new("Frame")
	crystalPill.AnchorPoint = Vector2.new(1, 0.5)
	crystalPill.Size = UDim2.fromOffset(146, 38)
	crystalPill.Position = UDim2.new(1, -62, 0.5, -1)
	crystalPill.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
	crystalPill.BackgroundTransparency = 0.22
	crystalPill.ZIndex = 9
	crystalPill.Parent = header
	corner(crystalPill, 10)
	stroke(crystalPill, Color3.fromRGB(234, 152, 255), 2.5)

	local cpIcon = Instance.new("ImageLabel")
	cpIcon.Size = UDim2.fromOffset(30, 30)
	cpIcon.Position = UDim2.new(0, 8, 0.5, -15)
	cpIcon.BackgroundTransparency = 1
	cpIcon.Image = Traits.CRYSTAL_ICON
	cpIcon.ScaleType = Enum.ScaleType.Fit
	cpIcon.ZIndex = 10
	cpIcon.Parent = crystalPill

	local crystalCountLbl = Instance.new("TextLabel")
	crystalCountLbl.Size = UDim2.new(1, -44, 1, -4)
	crystalCountLbl.Position = UDim2.new(0, 40, 0, 2)
	crystalCountLbl.BackgroundTransparency = 1
	crystalCountLbl.FontFace = Constants.GAME_FONT
	crystalCountLbl.Text = "0"
	crystalCountLbl.TextColor3 = Color3.fromRGB(246, 206, 255)
	crystalCountLbl.TextXAlignment = Enum.TextXAlignment.Left
	crystalCountLbl.TextScaled = true
	crystalCountLbl.ZIndex = 10
	crystalCountLbl.Parent = crystalPill
	textOutline(crystalCountLbl, 2.2)

	-- Red Stud Close Button
	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseAlchemyBtn"
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.Size = UDim2.fromOffset(40, 40)
	closeBtn.Position = UDim2.new(1, -10, 0.5, -1)
	closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.FontFace = Constants.GAME_FONT
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.TextScaled = true
	closeBtn.ZIndex = 10
	closeBtn.Parent = header
	corner(closeBtn, 10)
	stroke(closeBtn, Color3.fromRGB(16, 18, 26), 3.0)
	setGradient(closeBtn, Color3.fromRGB(255, 92, 92), Color3.fromRGB(204, 34, 42))
	addStudOverlay(closeBtn, 14, 0.78, 10)
	textOutline(closeBtn, 2.4)
	closeBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		opts.OnClose()
	end)

	-- ============================================================
	-- LEFT COLUMN: HERO PICKER (Battle + Backpack Heroes)
	-- ============================================================
	local leftPane = Instance.new("Frame")
	leftPane.Size = UDim2.new(0, 248, 1, -72)
	leftPane.Position = UDim2.new(0, 12, 0, 64)
	leftPane.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	leftPane.BackgroundTransparency = 0.36
	leftPane.ZIndex = 7
	leftPane.Parent = modal
	corner(leftPane, 12)
	stroke(leftPane, Color3.fromRGB(54, 46, 86), 2.5)

	local leftHeader = Instance.new("TextLabel")
	leftHeader.Size = UDim2.new(1, -16, 0, 24)
	leftHeader.Position = UDim2.new(0, 8, 0, 6)
	leftHeader.BackgroundTransparency = 1
	leftHeader.FontFace = Constants.GAME_FONT
	leftHeader.Text = "Select Hero"
	leftHeader.TextColor3 = Color3.fromRGB(224, 214, 255)
	leftHeader.TextScaled = true
	leftHeader.ZIndex = 8
	leftHeader.Parent = leftPane
	textOutline(leftHeader, 2.0)

	local heroScroll = Instance.new("ScrollingFrame")
	heroScroll.Size = UDim2.new(1, -12, 1, -38)
	heroScroll.Position = UDim2.new(0, 6, 0, 32)
	heroScroll.BackgroundTransparency = 1
	heroScroll.BorderSizePixel = 0
	heroScroll.ScrollBarThickness = 5
	heroScroll.ScrollBarImageColor3 = Color3.fromRGB(192, 118, 255)
	heroScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	heroScroll.CanvasSize = UDim2.fromOffset(0, 0)
	heroScroll.Active = true
	heroScroll.ZIndex = 8
	heroScroll.Parent = leftPane

	local heroGrid = Instance.new("UIGridLayout")
	heroGrid.CellSize = UDim2.fromOffset(106, 114)
	heroGrid.CellPadding = UDim2.fromOffset(8, 8)
	heroGrid.SortOrder = Enum.SortOrder.LayoutOrder
	heroGrid.Parent = heroScroll

	local heroPad = Instance.new("UIPadding")
	heroPad.PaddingLeft = UDim.new(0, 4)
	heroPad.PaddingTop = UDim.new(0, 4)
	heroPad.PaddingBottom = UDim.new(0, 8)
	heroPad.Parent = heroScroll

	-- ============================================================
	-- CENTER COLUMN: ENCHANTING ALTAR & REROLL BUTTON
	-- ============================================================
	local centerPane = Instance.new("Frame")
	centerPane.Size = UDim2.new(0, 314, 1, -72)
	centerPane.Position = UDim2.new(0, 268, 0, 64)
	centerPane.BackgroundColor3 = Color3.fromRGB(18, 16, 32)
	centerPane.BackgroundTransparency = 0.34
	centerPane.ZIndex = 7
	centerPane.Parent = modal
	corner(centerPane, 12)
	stroke(centerPane, Color3.fromRGB(134, 78, 224), 2.8)

	local selNameLbl = Instance.new("TextLabel")
	selNameLbl.Size = UDim2.new(1, -16, 0, 28)
	selNameLbl.Position = UDim2.new(0, 8, 0, 8)
	selNameLbl.BackgroundTransparency = 1
	selNameLbl.FontFace = Constants.GAME_FONT
	selNameLbl.Text = "Select a Hero"
	selNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	selNameLbl.TextScaled = true
	selNameLbl.ZIndex = 8
	selNameLbl.Parent = centerPane
	textOutline(selNameLbl, 2.4)

	local selSubLbl = Instance.new("TextLabel")
	selSubLbl.Size = UDim2.new(1, -16, 0, 18)
	selSubLbl.Position = UDim2.new(0, 8, 0, 36)
	selSubLbl.BackgroundTransparency = 1
	selSubLbl.FontFace = Constants.GAME_FONT
	selSubLbl.Text = "Roll or deploy a hero to enchant!"
	selSubLbl.TextColor3 = Color3.fromRGB(186, 198, 224)
	selSubLbl.TextScaled = true
	selSubLbl.ZIndex = 8
	selSubLbl.Parent = centerPane
	textOutline(selSubLbl, 1.8)

	-- Hero Portrait Box
	local portCard = Instance.new("Frame")
	portCard.AnchorPoint = Vector2.new(0.5, 0)
	portCard.Size = UDim2.fromOffset(132, 132)
	portCard.Position = UDim2.new(0.5, 0, 0, 60)
	portCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	portCard.ClipsDescendants = true
	portCard.ZIndex = 8
	portCard.Parent = centerPane
	corner(portCard, 14)
	local portStroke = stroke(portCard, Color3.fromRGB(168, 174, 188), 3.4)
	setGradient(portCard, Color3.fromRGB(70, 74, 92), Color3.fromRGB(36, 40, 54))
	addStudOverlay(portCard, 16, 0.80, 14)

	local portScale = Instance.new("UIScale")
	portScale.Scale = 1
	portScale.Parent = portCard

	local portImg = Instance.new("ImageLabel")
	portImg.Size = UDim2.new(1, -10, 1, -10)
	portImg.Position = UDim2.new(0, 5, 0, 5)
	portImg.BackgroundTransparency = 1
	portImg.Image = ""
	portImg.ScaleType = Enum.ScaleType.Fit
	portImg.ZIndex = 9
	portImg.Parent = portCard

	-- Current Trait Badge (stud pill!)
	local traitBadge = Instance.new("Frame")
	traitBadge.AnchorPoint = Vector2.new(0.5, 0)
	traitBadge.Size = UDim2.new(1, -24, 0, 62)
	traitBadge.Position = UDim2.new(0.5, 0, 0, 202)
	traitBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	traitBadge.ClipsDescendants = true
	traitBadge.ZIndex = 8
	traitBadge.Parent = centerPane
	corner(traitBadge, 11)
	local traitBadgeStroke = stroke(traitBadge, Color3.fromRGB(58, 66, 88), 2.8)
	setGradient(traitBadge, Color3.fromRGB(36, 42, 58), Color3.fromRGB(22, 26, 38))
	addStudOverlay(traitBadge, 16, 0.82, 11)

	local traitScale = Instance.new("UIScale")
	traitScale.Scale = 1
	traitScale.Parent = traitBadge

	local traitNameLbl = Instance.new("TextLabel")
	traitNameLbl.Size = UDim2.new(1, -14, 0, 30)
	traitNameLbl.Position = UDim2.new(0, 7, 0, 4)
	traitNameLbl.BackgroundTransparency = 1
	traitNameLbl.FontFace = Constants.GAME_FONT
	traitNameLbl.Text = "NO TRAIT"
	traitNameLbl.TextColor3 = Color3.fromRGB(190, 198, 218)
	traitNameLbl.TextScaled = true
	traitNameLbl.ZIndex = 9
	traitNameLbl.Parent = traitBadge
	textOutline(traitNameLbl, 2.4)

	local traitDescLbl = Instance.new("TextLabel")
	traitDescLbl.Size = UDim2.new(1, -14, 0, 22)
	traitDescLbl.Position = UDim2.new(0, 7, 0, 34)
	traitDescLbl.BackgroundTransparency = 1
	traitDescLbl.FontFace = Constants.GAME_FONT
	traitDescLbl.Text = "Use a Trait Crystal to enchant!"
	traitDescLbl.TextColor3 = Color3.fromRGB(224, 232, 248)
	traitDescLbl.TextScaled = true
	traitDescLbl.ZIndex = 9
	traitDescLbl.Parent = traitBadge
	textOutline(traitDescLbl, 1.8)

	-- Live Hero Stats Summary (reflects Trait multipliers!)
	local statsBox = Instance.new("Frame")
	statsBox.Size = UDim2.new(1, -24, 0, 62)
	statsBox.Position = UDim2.new(0, 12, 0, 274)
	statsBox.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
	statsBox.BackgroundTransparency = 0.34
	statsBox.ZIndex = 8
	statsBox.Parent = centerPane
	corner(statsBox, 10)
	stroke(statsBox, Color3.fromRGB(48, 56, 76), 2.2)

	local statsLbl = Instance.new("TextLabel")
	statsLbl.Size = UDim2.new(1, -16, 1, -8)
	statsLbl.Position = UDim2.new(0, 8, 0, 4)
	statsLbl.BackgroundTransparency = 1
	statsLbl.FontFace = Constants.GAME_FONT
	statsLbl.RichText = true
	statsLbl.Text = "DMG: -   |   SPD: -   |   RNG: -"
	statsLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	statsLbl.TextScaled = true
	statsLbl.ZIndex = 9
	statsLbl.Parent = statsBox
	textOutline(statsLbl, 2.0)

	-- Big Golden-Purple Stud REROLL Button with Trait Crystal Icon!
	local rerollBtn = Instance.new("TextButton")
	rerollBtn.Name = "RerollTraitBtn"
	rerollBtn.Size = UDim2.new(1, -24, 0, 56)
	rerollBtn.Position = UDim2.new(0, 12, 1, -68)
	rerollBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	rerollBtn.Text = ""
	rerollBtn.AutoButtonColor = true
	rerollBtn.ClipsDescendants = true
	rerollBtn.ZIndex = 9
	rerollBtn.Parent = centerPane
	corner(rerollBtn, 12)
	stroke(rerollBtn, Color3.fromRGB(24, 14, 42), 3.6)
	setGradient(rerollBtn, Color3.fromRGB(204, 104, 255), Color3.fromRGB(118, 42, 224))
	addStudOverlay(rerollBtn, 18, 0.76, 12)

	local rrScale = Instance.new("UIScale")
	rrScale.Scale = 1
	rrScale.Parent = rerollBtn

	local rrContent = Instance.new("Frame")
	rrContent.Size = UDim2.fromScale(1, 1)
	rrContent.BackgroundTransparency = 1
	rrContent.ZIndex = 10
	rrContent.Parent = rerollBtn

	local rrLayout = Instance.new("UIListLayout")
	rrLayout.FillDirection = Enum.FillDirection.Horizontal
	rrLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rrLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	rrLayout.Padding = UDim.new(0, 8)
	rrLayout.Parent = rrContent

	local rrIcon = Instance.new("ImageLabel")
	rrIcon.Size = UDim2.fromOffset(36, 36)
	rrIcon.BackgroundTransparency = 1
	rrIcon.Image = Traits.CRYSTAL_ICON
	rrIcon.ScaleType = Enum.ScaleType.Fit
	rrIcon.LayoutOrder = 1
	rrIcon.ZIndex = 11
	rrIcon.Parent = rrContent

	local rrText = Instance.new("TextLabel")
	rrText.Size = UDim2.fromOffset(175, 36)
	rrText.BackgroundTransparency = 1
	rrText.FontFace = Constants.GAME_FONT
	rrText.Text = "REROLL  (1)"
	rrText.TextColor3 = Color3.fromRGB(255, 255, 255)
	rrText.TextScaled = true
	rrText.LayoutOrder = 2
	rrText.ZIndex = 11
	rrText.Parent = rrContent
	textOutline(rrText, 2.8)

	-- ============================================================
	-- RIGHT COLUMN: TRAIT CHANCES TABLE (Strength I .. All for One 0.5%!)
	-- ============================================================
	local rightPane = Instance.new("Frame")
	rightPane.Size = UDim2.new(0, 244, 1, -72)
	rightPane.Position = UDim2.new(1, -256, 0, 64)
	rightPane.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	rightPane.BackgroundTransparency = 0.36
	rightPane.ZIndex = 7
	rightPane.Parent = modal
	corner(rightPane, 12)
	stroke(rightPane, Color3.fromRGB(54, 46, 86), 2.5)

	local rightHeader = Instance.new("TextLabel")
	rightHeader.Size = UDim2.new(1, -16, 0, 24)
	rightHeader.Position = UDim2.new(0, 8, 0, 6)
	rightHeader.BackgroundTransparency = 1
	rightHeader.FontFace = Constants.GAME_FONT
	rightHeader.Text = "Trait Chances"
	rightHeader.TextColor3 = Color3.fromRGB(255, 224, 112)
	rightHeader.TextScaled = true
	rightHeader.ZIndex = 8
	rightHeader.Parent = rightPane
	textOutline(rightHeader, 2.0)

	local oddsScroll = Instance.new("ScrollingFrame")
	oddsScroll.Size = UDim2.new(1, -10, 1, -38)
	oddsScroll.Position = UDim2.new(0, 5, 0, 32)
	oddsScroll.BackgroundTransparency = 1
	oddsScroll.BorderSizePixel = 0
	oddsScroll.ScrollBarThickness = 5
	oddsScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 212, 92)
	oddsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	oddsScroll.CanvasSize = UDim2.fromOffset(0, 0)
	oddsScroll.Active = true
	oddsScroll.ZIndex = 8
	oddsScroll.Parent = rightPane

	local oddsLayout = Instance.new("UIListLayout")
	oddsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	oddsLayout.Padding = UDim.new(0, 6)
	oddsLayout.Parent = oddsScroll

	local oddsPad = Instance.new("UIPadding")
	oddsPad.PaddingLeft = UDim.new(0, 4)
	oddsPad.PaddingRight = UDim.new(0, 6)
	oddsPad.PaddingTop = UDim.new(0, 3)
	oddsPad.PaddingBottom = UDim.new(0, 8)
	oddsPad.Parent = oddsScroll

	-- Populate Static Trait Odds Rows (12 Traits: Strength I -> All for One 0.5%!)
	for idx, tDef in ipairs(Traits.List) do
		local isChase = tDef.UniquePerUnitType
		local row = Instance.new("Frame")
		row.LayoutOrder = idx
		row.Size = UDim2.new(1, 0, 0, if isChase then 56 else 44)
		row.BackgroundColor3 = if isChase then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(22, 26, 40)
		row.BackgroundTransparency = if isChase then 0.08 else 0.25
		row.ClipsDescendants = true
		row.ZIndex = 9
		row.Parent = oddsScroll
		corner(row, 9)
		stroke(row, if isChase then Color3.fromRGB(255, 214, 78) else tDef.Color, if isChase then 2.8 else 1.8)
		if isChase then
			setGradient(row, tDef.TopColor, tDef.BottomColor)
			addStudOverlay(row, 14, 0.80, 9)
		end

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(0.68, -6, 0, 22)
		nm.Position = UDim2.new(0, 8, 0, 3)
		nm.BackgroundTransparency = 1
		nm.FontFace = Constants.GAME_FONT
		nm.Text = tDef.Name
		nm.TextColor3 = if isChase then Color3.fromRGB(255, 244, 152) else tDef.Color
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.TextScaled = true
		nm.ZIndex = 10
		nm.Parent = row
		textOutline(nm, 2.0)

		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(0.72, -6, 0, if isChase then 26 else 16)
		desc.Position = UDim2.new(0, 8, 0, 24)
		desc.BackgroundTransparency = 1
		desc.FontFace = Constants.GAME_FONT
		desc.Text = tDef.ShortDesc
		desc.TextColor3 = Color3.fromRGB(235, 240, 252)
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.TextScaled = true
		desc.ZIndex = 10
		desc.Parent = row
		textOutline(desc, 1.6)

		local ch = Instance.new("TextLabel")
		ch.AnchorPoint = Vector2.new(1, 0.5)
		ch.Size = UDim2.new(0.30, -6, 0, 24)
		ch.Position = UDim2.new(1, -8, 0.5, 0)
		ch.BackgroundTransparency = 1
		ch.FontFace = Constants.GAME_FONT
		ch.Text = Traits.FormatChance(tDef.Chance)
		ch.TextColor3 = if isChase then Color3.fromRGB(255, 232, 92) else Color3.fromRGB(255, 255, 255)
		ch.TextXAlignment = Enum.TextXAlignment.Right
		ch.TextScaled = true
		ch.ZIndex = 10
		ch.Parent = row
		textOutline(ch, 2.0)
	end

	-- ============================================================
	-- LIVE STATE & RENDER LOGIC
	-- ============================================================
	local lastProfile: any = nil
	local selectedHeroId: string? = nil
	local lastListKey = "__INIT__"
	local rerollingBusy = false

	local function collectAllHeroes(profile: any): { CandidateHero }
		local list: { CandidateHero } = {}
		for _, pe in ipairs(profile.PlacedUnits or {}) do
			if Units.ById[pe.UnitId] then
				table.insert(list, {
					Id = pe.Id,
					UnitId = pe.UnitId,
					Level = pe.Level or 1,
					TraitId = pe.TraitId,
					InBattle = true,
				})
			end
		end
		for _, inst in ipairs(profile.InventoryUnits or {}) do
			if Units.ById[inst.UnitId] then
				table.insert(list, {
					Id = inst.InstanceId,
					UnitId = inst.UnitId,
					Level = inst.Level or 1,
					TraitId = inst.TraitId,
					InBattle = false,
				})
			end
		end
		return list
	end

	local function refreshAltar(hero: CandidateHero?)
		local crystals = if lastProfile then (lastProfile.TraitCrystals or 0) else 0
		crystalCountLbl.Text = Constants.FormatNumber(crystals)

		if not hero then
			selectedHeroId = nil
			selNameLbl.Text = "No Heroes Yet"
			selSubLbl.Text = "Roll & buy a hero first!"
			selSubLbl.TextColor3 = Color3.fromRGB(186, 198, 224)
			portImg.Image = ""
			setGradient(portCard, Color3.fromRGB(58, 62, 78), Color3.fromRGB(32, 36, 48))
			portStroke.Color = Color3.fromRGB(120, 128, 148)
			traitNameLbl.Text = "NO TRAIT"
			traitNameLbl.TextColor3 = Color3.fromRGB(190, 198, 218)
			traitDescLbl.Text = "Select a hero to enchant"
			setGradient(traitBadge, Color3.fromRGB(36, 42, 58), Color3.fromRGB(22, 26, 38))
			traitBadgeStroke.Color = Color3.fromRGB(58, 66, 88)
			statsLbl.Text = "DMG: -   |   SPD: -   |   RNG: -"
			rerollBtn.Visible = false
			return
		end

		selectedHeroId = hero.Id
		local u = Units.ById[hero.UnitId] or Units.List[1]
		local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
		local tDef = Traits.Get(hero.TraitId)

		selNameLbl.Text = string.format("%s  Lv.%d", u.Name, hero.Level)
		selSubLbl.Text = string.format("%s  -  %s", string.upper(u.Rarity), if hero.InBattle then "IN BATTLE" else "BACKPACK")
		selSubLbl.TextColor3 = Units.RarityColors[u.Rarity] or Color3.fromRGB(255, 255, 255)

		portImg.Image = u.Icon
		setGradient(portCard, pal.Top, pal.Bottom)
		portStroke.Color = Units.RarityColors[u.Rarity] or Color3.fromRGB(255, 255, 255)

		local baseSt = Units.GetStatsAtLevel(hero.UnitId, hero.Level)
		local finalSt = Traits.ApplyToStats(baseSt, hero.TraitId)

		if tDef then
			traitNameLbl.Text = string.upper(tDef.Name)
			traitNameLbl.TextColor3 = if tDef.UniquePerUnitType then Color3.fromRGB(255, 244, 152) else Color3.fromRGB(255, 255, 255)
			traitDescLbl.Text = tDef.ShortDesc
			setGradient(traitBadge, tDef.TopColor, tDef.BottomColor)
			traitBadgeStroke.Color = if tDef.UniquePerUnitType then Color3.fromRGB(255, 218, 86) else tDef.Color
		else
			traitNameLbl.Text = "NO TRAIT"
			traitNameLbl.TextColor3 = Color3.fromRGB(190, 198, 218)
			traitDescLbl.Text = "Roll a Trait Crystal to enchant!"
			setGradient(traitBadge, Color3.fromRGB(36, 42, 58), Color3.fromRGB(22, 26, 38))
			traitBadgeStroke.Color = Color3.fromRGB(58, 66, 88)
		end

		local dmgCol = if tDef and tDef.DamageMult > 1.001 then "#74FF7E" else "#FFFFFF"
		local spdCol = if tDef and tDef.SpeedMult > 1.001 then "#74FF7E" else "#FFFFFF"
		local rngCol = if tDef and tDef.RangeMult > 1.001 then "#74FF7E" else "#FFFFFF"
		statsLbl.Text = string.format(
			'DMG: <font color="%s">%s</font>   |   SPD: <font color="%s">%.2fs</font>\nRANGE: <font color="%s">%d</font>',
			dmgCol, Constants.FormatNumber(finalSt.Damage),
			spdCol, finalSt.Cooldown,
			rngCol, math.floor(finalSt.Range)
		)

		rerollBtn.Visible = true
		if crystals >= Traits.REROLL_COST then
			setGradient(rerollBtn, Color3.fromRGB(204, 104, 255), Color3.fromRGB(118, 42, 224))
			rrText.Text = string.format("REROLL  (%d)", Traits.REROLL_COST)
		else
			setGradient(rerollBtn, Color3.fromRGB(142, 148, 166), Color3.fromRGB(92, 98, 114))
			rrText.Text = "NO CRYSTALS"
		end
	end

	rerollBtn.MouseButton1Click:Connect(function()
		if rerollingBusy or not selectedHeroId then return end
		local crystals = if lastProfile then (lastProfile.TraitCrystals or 0) else 0
		if crystals < Traits.REROLL_COST then
			SoundController.PlayError()
			opts.OnAction("RerollUnitTrait", selectedHeroId)
			return
		end
		rerollingBusy = true
		SoundController.PlayClick()
		TweenService:Create(rrScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.92 }):Play()
		task.delay(0.09, function()
			TweenService:Create(rrScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		end)
		opts.OnAction("RerollUnitTrait", selectedHeroId)
		-- Safety unlock in case of lag
		task.delay(0.65, function()
			rerollingBusy = false
		end)
	end)

	local function render(profile: any)
		if not profile then return end
		lastProfile = profile
		crystalCountLbl.Text = Constants.FormatNumber(profile.TraitCrystals or 0)

		local allHeroes = collectAllHeroes(profile)
		local keyParts = { tostring(profile.TraitCrystals or 0) }
		for _, h in ipairs(allHeroes) do
			table.insert(keyParts, string.format("%s:%s:%d:%s:%s", h.Id, h.UnitId, h.Level, tostring(h.TraitId or ""), tostring(h.InBattle)))
		end
		local newKey = table.concat(keyParts, "|")
		if newKey == lastListKey then return end
		lastListKey = newKey

		for _, ch in ipairs(heroScroll:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end

		local selectedCandidate: CandidateHero? = nil
		for idx, h in ipairs(allHeroes) do
			if h.Id == selectedHeroId then
				selectedCandidate = h
			end
			local u = Units.ById[h.UnitId] or Units.List[1]
			local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
			local tDef = Traits.Get(h.TraitId)

			local card = Instance.new("TextButton")
			card.LayoutOrder = idx
			card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			card.Text = ""
			card.ClipsDescendants = true
			card.ZIndex = 9
			card.Parent = heroScroll
			corner(card, 10)
			setGradient(card, pal.Top, pal.Bottom)
			addStudOverlay(card, 14, 0.82, 10)
			local isSel = (h.Id == selectedHeroId)
			stroke(card, if isSel then Color3.fromRGB(255, 255, 255) else Units.RarityColors[u.Rarity], if isSel then 3.5 else 2.2)

			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(1, -12, 0, 68)
			img.Position = UDim2.new(0, 6, 0, 18)
			img.BackgroundTransparency = 1
			img.Image = u.Icon
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = 10
			img.Parent = card

			local topTag = Instance.new("TextLabel")
			topTag.Size = UDim2.new(1, -8, 0, 16)
			topTag.Position = UDim2.new(0, 4, 0, 2)
			topTag.BackgroundTransparency = 1
			topTag.FontFace = Constants.GAME_FONT
			topTag.Text = if h.InBattle then ("BATTLE Lv." .. tostring(h.Level)) else ("Lv." .. tostring(h.Level))
			topTag.TextColor3 = if h.InBattle then Color3.fromRGB(255, 234, 96) else Color3.fromRGB(235, 240, 255)
			topTag.TextScaled = true
			topTag.ZIndex = 11
			topTag.Parent = card
			textOutline(topTag, 1.8)

			local botTag = Instance.new("TextLabel")
			botTag.Size = UDim2.new(1, -6, 0, 22)
			botTag.Position = UDim2.new(0, 3, 1, -24)
			botTag.BackgroundTransparency = 1
			botTag.FontFace = Constants.GAME_FONT
			botTag.Text = if tDef then tDef.Name else u.Name
			botTag.TextColor3 = if tDef then tDef.Color else Color3.fromRGB(255, 255, 255)
			botTag.TextScaled = true
			botTag.ZIndex = 11
			botTag.Parent = card
			textOutline(botTag, 2.0)

			card.MouseButton1Click:Connect(function()
				SoundController.PlayClick()
				selectedHeroId = h.Id
				lastListKey = "__RESELECT__"
				render(lastProfile)
			end)
		end

		if selectedCandidate then
			refreshAltar(selectedCandidate)
		elseif #allHeroes > 0 then
			selectedHeroId = allHeroes[1].Id
			refreshAltar(allHeroes[1])
		else
			refreshAltar(nil)
		end
	end

	local function playRerollReveal(targetId: string, traitId: string)
		rerollingBusy = false
		selectedHeroId = targetId
		local tDef = Traits.Get(traitId)
		if tDef then
			if tDef.Tier == "Mythic" or tDef.Tier == "Legendary" then
				SoundController.PlayGachaReveal("Legendary")
			elseif tDef.Tier == "Epic" or tDef.Tier == "Rare" then
				SoundController.PlayGachaReveal("Epic")
			else
				SoundController.PlayUpgrade()
			end
		end

		-- Juicy Enchant Pop on Portrait & Trait Badge!
		portScale.Scale = 1.14
		traitScale.Scale = 1.24
		TweenService:Create(portScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		TweenService:Create(traitScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end

	return {
		Modal = modal,
		Render = render,
		PlayRerollReveal = playRerollReveal,
	}
end

return AlchemyTraitsUI
