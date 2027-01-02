--!strict

-- Clean 2-Column Translucent Classic-Stud Alchemy Traits Menu!
--  * Left: Select Hero Altar — Clickable (+) slot opens Backpack Hero Picker overlay!
--          Shows Hero Portrait + Trait Name + Buff Received + Big Crystal REROLL Button!
--  * Right: Clustered Trait Chances with exact Tier Outlines (Grey / Green / Blue / Yellow / Animated Black-White Shing!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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

-- Glossy Black & White Animated "Slash Shing" UIGradient sequence (for Secret "All for One" outline & sheen!)
local SHING_COLOR_SEQ = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(16, 16, 20)),
	ColorSequenceKeypoint.new(0.32, Color3.fromRGB(28, 30, 36)),
	ColorSequenceKeypoint.new(0.47, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.53, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.68, Color3.fromRGB(28, 30, 36)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(16, 16, 20)),
})

local SHING_GLOSS_SEQ = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)),
	ColorSequenceKeypoint.new(0.42, Color3.fromRGB(20, 20, 24)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.58, Color3.fromRGB(20, 20, 24)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 0, 0)),
})

local SHING_GLOSS_TRANSP = NumberSequence.new({
	NumberSequenceKeypoint.new(0.00, 1),
	NumberSequenceKeypoint.new(0.40, 1),
	NumberSequenceKeypoint.new(0.50, 0.25),
	NumberSequenceKeypoint.new(0.60, 1),
	NumberSequenceKeypoint.new(1.00, 1),
})

type CandidateHero = {
	Id: string,
	UnitId: string,
	Level: number,
	TraitId: string?,
}

function AlchemyTraitsUI.Build(opts: {
	Parent: Instance,
	OnAction: (action: string, arg1: any?, arg2: any?) -> (),
	OnClose: () -> (),
})
	-- Track all Secret "Slash Shing" animated gradients so one lightweight loop drives them cleanly when modal is visible!
	local shingGradients: { UIGradient } = {}

	local function attachShingOutline(targetStroke: UIStroke): UIGradient
		targetStroke.Color = Color3.fromRGB(255, 255, 255)
		local g = Instance.new("UIGradient")
		g.Name = "SecretShingGrad"
		g.Color = SHING_COLOR_SEQ
		g.Rotation = 35
		g.Parent = targetStroke
		table.insert(shingGradients, g)
		return g
	end

	local function attachGlossSlashOverlay(parent: Frame, zIndex: number): (Frame, UIGradient)
		local ov = Instance.new("Frame")
		ov.Name = "SecretGlossSlash"
		ov.Size = UDim2.fromScale(1, 1)
		ov.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ov.BorderSizePixel = 0
		ov.ZIndex = zIndex
		ov.Parent = parent
		local g = Instance.new("UIGradient")
		g.Color = SHING_GLOSS_SEQ
		g.Transparency = SHING_GLOSS_TRANSP
		g.Rotation = 32
		g.Parent = ov
		table.insert(shingGradients, g)
		return ov, g
	end

	-- Main Compact 2-Column Translucent Modal (Select Hero + Trait Chances)
	local modal = Instance.new("Frame")
	modal.Name = "AlchemyTraitsModal"
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Size = UDim2.fromOffset(644, 514)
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

	-- Lightweight shing animator (ONLY ticks while Alchemy modal is open!)
	RunService.RenderStepped:Connect(function()
		if not modal.Visible then return end
		local cycle = (os.clock() * 0.72) % 1.0
		local offsetX = -1.2 + cycle * 2.4
		for i = #shingGradients, 1, -1 do
			local g = shingGradients[i]
			if not g or not g.Parent then
				table.remove(shingGradients, i)
			elseif g.Enabled then
				g.Offset = Vector2.new(offsetX, 0)
			end
		end
	end)

	-- ============================================================
	-- HEADER BAR (Magical Arcane Purple Stud Texture + Big Crystal Icon!)
	-- ============================================================
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 60)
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
	hIcon.Size = UDim2.fromOffset(50, 50)
	hIcon.Position = UDim2.new(0, 10, 0.5, -25)
	hIcon.BackgroundTransparency = 1
	hIcon.Image = Traits.CRYSTAL_ICON
	hIcon.ScaleType = Enum.ScaleType.Fit
	hIcon.ZIndex = 9
	hIcon.Parent = header

	local hTitle = Instance.new("TextLabel")
	hTitle.Size = UDim2.fromOffset(260, 40)
	hTitle.Position = UDim2.new(0, 64, 0.5, -20)
	hTitle.BackgroundTransparency = 1
	hTitle.FontFace = Constants.GAME_FONT
	hTitle.Text = "Alchemy Traits"
	hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	hTitle.TextXAlignment = Enum.TextXAlignment.Left
	hTitle.TextScaled = true
	hTitle.ZIndex = 9
	hTitle.Parent = header
	textOutline(hTitle, 3.0)

	-- Crystal Balance Pill
	local crystalPill = Instance.new("Frame")
	crystalPill.AnchorPoint = Vector2.new(1, 0.5)
	crystalPill.Size = UDim2.fromOffset(146, 42)
	crystalPill.Position = UDim2.new(1, -64, 0.5, -1)
	crystalPill.BackgroundColor3 = Color3.fromRGB(22, 16, 38)
	crystalPill.BackgroundTransparency = 0.22
	crystalPill.ZIndex = 9
	crystalPill.Parent = header
	corner(crystalPill, 10)
	stroke(crystalPill, Color3.fromRGB(234, 152, 255), 2.5)

	local cpIcon = Instance.new("ImageLabel")
	cpIcon.Size = UDim2.fromOffset(38, 38)
	cpIcon.Position = UDim2.new(0, 6, 0.5, -19)
	cpIcon.BackgroundTransparency = 1
	cpIcon.Image = Traits.CRYSTAL_ICON
	cpIcon.ScaleType = Enum.ScaleType.Fit
	cpIcon.ZIndex = 10
	cpIcon.Parent = crystalPill

	local crystalCountLbl = Instance.new("TextLabel")
	crystalCountLbl.Size = UDim2.new(1, -50, 1, -4)
	crystalCountLbl.Position = UDim2.new(0, 46, 0, 2)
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
	closeBtn.Size = UDim2.fromOffset(42, 42)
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
	closeBtn.MouseEnter:Connect(function()
		SoundController.PlayHover()
	end)
	closeBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		opts.OnClose()
	end)

	-- ============================================================
	-- LEFT COLUMN: SELECT HERO ALTAR (Clickable (+) Slot -> Opens Backpack Picker!)
	-- ============================================================
	local altarPane = Instance.new("Frame")
	altarPane.Size = UDim2.new(0, 336, 1, -76)
	altarPane.Position = UDim2.new(0, 12, 0, 68)
	altarPane.BackgroundColor3 = Color3.fromRGB(18, 16, 32)
	altarPane.BackgroundTransparency = 0.34
	altarPane.ZIndex = 7
	altarPane.Parent = modal
	corner(altarPane, 12)
	stroke(altarPane, Color3.fromRGB(134, 78, 224), 2.8)

	local selNameLbl = Instance.new("TextLabel")
	selNameLbl.Size = UDim2.new(1, -16, 0, 30)
	selNameLbl.Position = UDim2.new(0, 8, 0, 10)
	selNameLbl.BackgroundTransparency = 1
	selNameLbl.FontFace = Constants.GAME_FONT
	selNameLbl.Text = "Select Hero"
	selNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	selNameLbl.TextScaled = true
	selNameLbl.ZIndex = 8
	selNameLbl.Parent = altarPane
	textOutline(selNameLbl, 2.4)

	local selSubLbl = Instance.new("TextLabel")
	selSubLbl.Size = UDim2.new(1, -16, 0, 18)
	selSubLbl.Position = UDim2.new(0, 8, 0, 40)
	selSubLbl.BackgroundTransparency = 1
	selSubLbl.FontFace = Constants.GAME_FONT
	selSubLbl.Text = "Click (+) to pick a hero from Backpack!"
	selSubLbl.TextColor3 = Color3.fromRGB(186, 198, 224)
	selSubLbl.TextScaled = true
	selSubLbl.ZIndex = 8
	selSubLbl.Parent = altarPane
	textOutline(selSubLbl, 1.8)

	-- Clickable Centered Hero Slot Button (shows "+" before selection, or Hero Portrait + tap-to-swap!)
	local portBtn = Instance.new("TextButton")
	portBtn.Name = "SelectHeroSlotBtn"
	portBtn.AnchorPoint = Vector2.new(0.5, 0)
	portBtn.Size = UDim2.fromOffset(166, 166)
	portBtn.Position = UDim2.new(0.5, 0, 0, 66)
	portBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	portBtn.Text = ""
	portBtn.AutoButtonColor = false
	portBtn.ClipsDescendants = true
	portBtn.ZIndex = 8
	portBtn.Parent = altarPane
	corner(portBtn, 16)
	local portStroke = stroke(portBtn, Color3.fromRGB(134, 148, 182), 3.6)
	setGradient(portBtn, Color3.fromRGB(46, 52, 72), Color3.fromRGB(24, 28, 42))
	addStudOverlay(portBtn, 16, 0.80, 16)

	local portScale = Instance.new("UIScale")
	portScale.Scale = 1
	portScale.Parent = portBtn

	local portImg = Instance.new("ImageLabel")
	portImg.Size = UDim2.new(1, -14, 1, -24)
	portImg.Position = UDim2.new(0, 7, 0, 4)
	portImg.BackgroundTransparency = 1
	portImg.Image = ""
	portImg.ScaleType = Enum.ScaleType.Fit
	portImg.ZIndex = 9
	portImg.Parent = portBtn

	-- Big crisp "+" Placeholder shown when NO hero is selected!
	local plusPlaceholder = Instance.new("TextLabel")
	plusPlaceholder.Name = "PlusPlaceholder"
	plusPlaceholder.Size = UDim2.fromScale(1, 1)
	plusPlaceholder.BackgroundTransparency = 1
	plusPlaceholder.FontFace = Constants.GAME_FONT
	plusPlaceholder.Text = "+"
	plusPlaceholder.TextColor3 = Color3.fromRGB(198, 212, 245)
	plusPlaceholder.TextTransparency = 0.08
	plusPlaceholder.TextScaled = true
	plusPlaceholder.ZIndex = 10
	plusPlaceholder.Parent = portBtn
	textOutline(plusPlaceholder, 3.4)

	-- Subtle bottom pill when a hero IS selected so player knows tapping again swaps hero!
	local swapHint = Instance.new("TextLabel")
	swapHint.Name = "SwapHint"
	swapHint.AnchorPoint = Vector2.new(0.5, 1)
	swapHint.Size = UDim2.new(1, -14, 0, 20)
	swapHint.Position = UDim2.new(0.5, 0, 1, -4)
	swapHint.BackgroundColor3 = Color3.fromRGB(12, 14, 24)
	swapHint.BackgroundTransparency = 0.35
	swapHint.FontFace = Constants.GAME_FONT
	swapHint.Text = "CLICK TO CHANGE"
	swapHint.TextColor3 = Color3.fromRGB(224, 232, 255)
	swapHint.TextScaled = true
	swapHint.Visible = false
	swapHint.ZIndex = 11
	swapHint.Parent = portBtn
	corner(swapHint, 6)
	textOutline(swapHint, 1.6)

	portBtn.MouseEnter:Connect(function()
		SoundController.PlayHover()
		TweenService:Create(portScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.04 }):Play()
	end)
	portBtn.MouseLeave:Connect(function()
		TweenService:Create(portScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end)

	-- Current Trait & Buff Badge (ONLY Trait Name + Buff Received!)
	local traitBadge = Instance.new("Frame")
	traitBadge.AnchorPoint = Vector2.new(0.5, 0)
	traitBadge.Size = UDim2.new(1, -24, 0, 92)
	traitBadge.Position = UDim2.new(0.5, 0, 0, 246)
	traitBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	traitBadge.ClipsDescendants = true
	traitBadge.ZIndex = 8
	traitBadge.Parent = altarPane
	corner(traitBadge, 12)
	local traitBadgeStroke = stroke(traitBadge, Color3.fromRGB(68, 76, 98), 3.4)
	local traitStrokeShing = attachShingOutline(traitBadgeStroke)
	traitStrokeShing.Enabled = false
	setGradient(traitBadge, Color3.fromRGB(36, 42, 58), Color3.fromRGB(22, 26, 38))
	addStudOverlay(traitBadge, 16, 0.82, 12)

	local badgeGlossFrame, badgeGlossGrad = attachGlossSlashOverlay(traitBadge, 8)
	badgeGlossFrame.Visible = false
	badgeGlossGrad.Enabled = false

	local traitScale = Instance.new("UIScale")
	traitScale.Scale = 1
	traitScale.Parent = traitBadge

	local traitNameLbl = Instance.new("TextLabel")
	traitNameLbl.Size = UDim2.new(1, -16, 0, 38)
	traitNameLbl.Position = UDim2.new(0, 8, 0, 8)
	traitNameLbl.BackgroundTransparency = 1
	traitNameLbl.FontFace = Constants.GAME_FONT
	traitNameLbl.Text = "NO TRAIT"
	traitNameLbl.TextColor3 = Color3.fromRGB(190, 198, 218)
	traitNameLbl.TextScaled = true
	traitNameLbl.ZIndex = 10
	traitNameLbl.Parent = traitBadge
	textOutline(traitNameLbl, 2.6)

	local traitDescLbl = Instance.new("TextLabel")
	traitDescLbl.Size = UDim2.new(1, -16, 0, 34)
	traitDescLbl.Position = UDim2.new(0, 8, 0, 48)
	traitDescLbl.BackgroundTransparency = 1
	traitDescLbl.FontFace = Constants.GAME_FONT
	traitDescLbl.Text = "Click (+) to pick a hero!"
	traitDescLbl.TextColor3 = Color3.fromRGB(235, 242, 255)
	traitDescLbl.TextScaled = true
	traitDescLbl.ZIndex = 10
	traitDescLbl.Parent = traitBadge
	textOutline(traitDescLbl, 2.0)

	-- Big Purple Stud REROLL Button with BIG 54x54 Trait Crystal Icon!
	local rerollBtn = Instance.new("TextButton")
	rerollBtn.Name = "RerollTraitBtn"
	rerollBtn.Size = UDim2.new(1, -24, 0, 66)
	rerollBtn.Position = UDim2.new(0, 12, 1, -78)
	rerollBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	rerollBtn.Text = ""
	rerollBtn.AutoButtonColor = true
	rerollBtn.ClipsDescendants = true
	rerollBtn.ZIndex = 9
	rerollBtn.Parent = altarPane
	corner(rerollBtn, 14)
	stroke(rerollBtn, Color3.fromRGB(24, 14, 42), 3.8)
	setGradient(rerollBtn, Color3.fromRGB(204, 104, 255), Color3.fromRGB(118, 42, 224))
	addStudOverlay(rerollBtn, 18, 0.76, 14)

	local rrScale = Instance.new("UIScale")
	rrScale.Scale = 1
	rrScale.Parent = rerollBtn

	rerollBtn.MouseEnter:Connect(function()
		SoundController.PlayHover()
	end)

	local rrContent = Instance.new("Frame")
	rrContent.Size = UDim2.fromScale(1, 1)
	rrContent.BackgroundTransparency = 1
	rrContent.ZIndex = 10
	rrContent.Parent = rerollBtn

	local rrLayout = Instance.new("UIListLayout")
	rrLayout.FillDirection = Enum.FillDirection.Horizontal
	rrLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rrLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	rrLayout.Padding = UDim.new(0, 10)
	rrLayout.Parent = rrContent

	local rrIcon = Instance.new("ImageLabel")
	rrIcon.Size = UDim2.fromOffset(54, 54)
	rrIcon.BackgroundTransparency = 1
	rrIcon.Image = Traits.CRYSTAL_ICON
	rrIcon.ScaleType = Enum.ScaleType.Fit
	rrIcon.LayoutOrder = 1
	rrIcon.ZIndex = 11
	rrIcon.Parent = rrContent

	local rrText = Instance.new("TextLabel")
	rrText.Size = UDim2.fromOffset(186, 42)
	rrText.BackgroundTransparency = 1
	rrText.FontFace = Constants.GAME_FONT
	rrText.Text = "SELECT HERO"
	rrText.TextColor3 = Color3.fromRGB(255, 255, 255)
	rrText.TextScaled = true
	rrText.LayoutOrder = 2
	rrText.ZIndex = 11
	rrText.Parent = rrContent
	textOutline(rrText, 3.0)

	-- ============================================================
	-- RIGHT COLUMN: CLUSTERED TRAIT CHANCES (Exact Tier Outlines + Secret Black-White Shing!)
	-- ============================================================
	local rightPane = Instance.new("Frame")
	rightPane.Size = UDim2.new(0, 276, 1, -76)
	rightPane.Position = UDim2.new(1, -288, 0, 68)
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

	for idx, tDef in ipairs(Traits.List) do
		local isSecret = tDef.IsSecretShing
		local row = Instance.new("Frame")
		row.LayoutOrder = idx
		row.Size = UDim2.new(1, 0, 0, if isSecret then 58 else 46)
		row.BackgroundColor3 = if isSecret then Color3.fromRGB(16, 16, 22) else Color3.fromRGB(20, 24, 36)
		row.BackgroundTransparency = if isSecret then 0.04 else 0.22
		row.ClipsDescendants = true
		row.ZIndex = 9
		row.Parent = oddsScroll
		corner(row, 9)

		local rowStroke = stroke(row, tDef.Color, if isSecret then 3.2 else 2.2)
		if isSecret then
			setGradient(row, tDef.TopColor, tDef.BottomColor)
			addStudOverlay(row, 14, 0.78, 9)
			attachShingOutline(rowStroke)
			attachGlossSlashOverlay(row, 9)
		end

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(0.68, -6, 0, 22)
		nm.Position = UDim2.new(0, 8, 0, 3)
		nm.BackgroundTransparency = 1
		nm.FontFace = Constants.GAME_FONT
		nm.Text = tDef.Name
		nm.TextColor3 = if isSecret then Color3.fromRGB(255, 255, 255) else tDef.Color
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.TextScaled = true
		nm.ZIndex = 11
		nm.Parent = row
		textOutline(nm, 2.0)

		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(0.70, -6, 0, if isSecret then 26 else 16)
		desc.Position = UDim2.new(0, 8, 0, 25)
		desc.BackgroundTransparency = 1
		desc.FontFace = Constants.GAME_FONT
		desc.Text = tDef.ShortDesc
		desc.TextColor3 = Color3.fromRGB(230, 236, 248)
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.TextScaled = true
		desc.ZIndex = 11
		desc.Parent = row
		textOutline(desc, 1.6)

		local ch = Instance.new("TextLabel")
		ch.AnchorPoint = Vector2.new(1, 0.5)
		ch.Size = UDim2.new(0.32, -6, 0, 24)
		ch.Position = UDim2.new(1, -8, 0.5, 0)
		ch.BackgroundTransparency = 1
		ch.FontFace = Constants.GAME_FONT
		ch.Text = Traits.FormatChance(tDef.Chance)
		ch.TextColor3 = if isSecret then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(245, 248, 255)
		ch.TextXAlignment = Enum.TextXAlignment.Right
		ch.TextScaled = true
		ch.ZIndex = 11
		ch.Parent = row
		textOutline(ch, 2.0)
	end

	-- ============================================================
	-- POPUP BACKPACK HERO PICKER OVERLAY (Opens ONLY when player clicks (+) / hero slot!)
	-- ============================================================
	local pickerOverlay = Instance.new("TextButton")
	pickerOverlay.Name = "BackpackPickerOverlay"
	pickerOverlay.Size = UDim2.fromScale(1, 1)
	pickerOverlay.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
	pickerOverlay.BackgroundTransparency = 0.28
	pickerOverlay.Text = ""
	pickerOverlay.AutoButtonColor = false
	pickerOverlay.Visible = false
	pickerOverlay.ZIndex = 20
	pickerOverlay.Parent = modal
	corner(pickerOverlay, 16)

	local pickerBox = Instance.new("Frame")
	pickerBox.Name = "PickerPanel"
	pickerBox.AnchorPoint = Vector2.new(0.5, 0.5)
	pickerBox.Size = UDim2.fromOffset(586, 434)
	pickerBox.Position = UDim2.fromScale(0.5, 0.5)
	pickerBox.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
	pickerBox.BackgroundTransparency = 0.14
	pickerBox.ZIndex = 21
	pickerBox.Parent = pickerOverlay
	corner(pickerBox, 14)
	stroke(pickerBox, Color3.fromRGB(166, 94, 255), 3.6)

	local pickerScale = Instance.new("UIScale")
	pickerScale.Scale = 1
	pickerScale.Parent = pickerBox

	local pHeader = Instance.new("Frame")
	pHeader.Size = UDim2.new(1, 0, 0, 50)
	pHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	pHeader.BorderSizePixel = 0
	pHeader.ClipsDescendants = true
	pHeader.ZIndex = 22
	pHeader.Parent = pickerBox
	corner(pHeader, 12)
	setGradient(pHeader, Color3.fromRGB(168, 78, 245), Color3.fromRGB(98, 34, 188))
	addStudOverlay(pHeader, 16, 0.78, 12)

	local pHeadDiv = Instance.new("Frame")
	pHeadDiv.Size = UDim2.new(1, 0, 0, 3)
	pHeadDiv.Position = UDim2.new(0, 0, 1, -3)
	pHeadDiv.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
	pHeadDiv.BorderSizePixel = 0
	pHeadDiv.ZIndex = 23
	pHeadDiv.Parent = pHeader

	local pTitle = Instance.new("TextLabel")
	pTitle.Size = UDim2.new(1, -64, 0, 32)
	pTitle.Position = UDim2.new(0, 14, 0.5, -16)
	pTitle.BackgroundTransparency = 1
	pTitle.FontFace = Constants.GAME_FONT
	pTitle.Text = "Select Backpack Hero"
	pTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	pTitle.TextXAlignment = Enum.TextXAlignment.Left
	pTitle.TextScaled = true
	pTitle.ZIndex = 23
	pTitle.Parent = pHeader
	textOutline(pTitle, 2.4)

	local pCloseBtn = Instance.new("TextButton")
	pCloseBtn.AnchorPoint = Vector2.new(1, 0.5)
	pCloseBtn.Size = UDim2.fromOffset(36, 36)
	pCloseBtn.Position = UDim2.new(1, -8, 0.5, -1)
	pCloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	pCloseBtn.FontFace = Constants.GAME_FONT
	pCloseBtn.Text = "X"
	pCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	pCloseBtn.TextScaled = true
	pCloseBtn.ZIndex = 24
	pCloseBtn.Parent = pHeader
	corner(pCloseBtn, 9)
	stroke(pCloseBtn, Color3.fromRGB(16, 18, 26), 2.6)
	setGradient(pCloseBtn, Color3.fromRGB(255, 92, 92), Color3.fromRGB(204, 34, 42))
	addStudOverlay(pCloseBtn, 14, 0.78, 9)
	textOutline(pCloseBtn, 2.0)

	local pickerScroll = Instance.new("ScrollingFrame")
	pickerScroll.Size = UDim2.new(1, -16, 1, -84)
	pickerScroll.Position = UDim2.new(0, 8, 0, 56)
	pickerScroll.BackgroundTransparency = 1
	pickerScroll.BorderSizePixel = 0
	pickerScroll.ScrollBarThickness = 6
	pickerScroll.ScrollBarImageColor3 = Color3.fromRGB(192, 118, 255)
	pickerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pickerScroll.CanvasSize = UDim2.fromOffset(0, 0)
	pickerScroll.Active = true
	pickerScroll.ZIndex = 22
	pickerScroll.Parent = pickerBox

	local pickerGrid = Instance.new("UIGridLayout")
	pickerGrid.CellSize = UDim2.fromOffset(128, 136)
	pickerGrid.CellPadding = UDim2.fromOffset(10, 10)
	pickerGrid.SortOrder = Enum.SortOrder.LayoutOrder
	pickerGrid.Parent = pickerScroll

	local pickerPad = Instance.new("UIPadding")
	pickerPad.PaddingLeft = UDim.new(0, 6)
	pickerPad.PaddingTop = UDim.new(0, 6)
	pickerPad.PaddingBottom = UDim.new(0, 10)
	pickerPad.Parent = pickerScroll

	local pickerEmptyLbl = Instance.new("TextLabel")
	pickerEmptyLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	pickerEmptyLbl.Size = UDim2.new(0.85, 0, 0, 72)
	pickerEmptyLbl.Position = UDim2.fromScale(0.5, 0.52)
	pickerEmptyLbl.BackgroundTransparency = 1
	pickerEmptyLbl.FontFace = Constants.GAME_FONT
	pickerEmptyLbl.Text = "Your Backpack is empty!\nPick up a Battle hero first to enchant."
	pickerEmptyLbl.TextColor3 = Color3.fromRGB(204, 214, 240)
	pickerEmptyLbl.TextWrapped = true
	pickerEmptyLbl.TextScaled = true
	pickerEmptyLbl.Visible = false
	pickerEmptyLbl.ZIndex = 24
	pickerEmptyLbl.Parent = pickerBox
	textOutline(pickerEmptyLbl, 2.2)

	local pickerFooterHint = Instance.new("TextLabel")
	pickerFooterHint.Size = UDim2.new(1, -16, 0, 20)
	pickerFooterHint.Position = UDim2.new(0, 8, 1, -24)
	pickerFooterHint.BackgroundTransparency = 1
	pickerFooterHint.FontFace = Constants.GAME_FONT
	pickerFooterHint.Text = "Only Backpack heroes can be enchanted (pick up Battle troops first!)"
	pickerFooterHint.TextColor3 = Color3.fromRGB(178, 192, 224)
	pickerFooterHint.TextScaled = true
	pickerFooterHint.ZIndex = 23
	pickerFooterHint.Parent = pickerBox
	textOutline(pickerFooterHint, 1.6)

	local function closePicker()
		pickerOverlay.Visible = false
	end

	local function openPicker()
		SoundController.PlayModalOpen()
		pickerOverlay.Visible = true
		pickerScale.Scale = 0.90
		TweenService:Create(pickerScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		}):Play()
	end

	pCloseBtn.MouseEnter:Connect(function()
		SoundController.PlayHover()
	end)
	pCloseBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		closePicker()
	end)
	pickerOverlay.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		closePicker()
	end)

	-- Auto-close picker when main Alchemy modal is hidden
	modal:GetPropertyChangedSignal("Visible"):Connect(function()
		if not modal.Visible then
			pickerOverlay.Visible = false
		end
	end)

	-- ============================================================
	-- LIVE STATE & RENDER LOGIC (Backpack Heroes Only + Clickable "+" Slot!)
	-- ============================================================
	local lastProfile: any = nil
	local selectedHeroId: string? = nil
	local lastListKey = "__INIT__"
	local rerollingBusy = false

	local function collectBackpackHeroes(profile: any): { CandidateHero }
		local list: { CandidateHero } = {}
		for _, inst in ipairs(profile.InventoryUnits or {}) do
			if Units.ById[inst.UnitId] then
				table.insert(list, {
					Id = inst.InstanceId,
					UnitId = inst.UnitId,
					Level = inst.Level or 1,
					TraitId = inst.TraitId,
				})
			end
		end
		table.sort(list, function(a, b)
			local ua = Units.ById[a.UnitId]
			local ub = Units.ById[b.UnitId]
			local ra = if ua then (Units.RarityRank[ua.Rarity] or 1) else 1
			local rb = if ub then (Units.RarityRank[ub.Rarity] or 1) else 1
			if ra ~= rb then return ra > rb end
			if a.Level ~= b.Level then return a.Level > b.Level end
			return a.UnitId < b.UnitId
		end)
		return list
	end

	local function refreshAltar(hero: CandidateHero?)
		local crystals = if lastProfile then (lastProfile.TraitCrystals or 0) else 0
		crystalCountLbl.Text = Constants.FormatNumber(crystals)

		if not hero then
			selectedHeroId = nil
			local hasBattleHeroes = lastProfile and #(lastProfile.PlacedUnits or {}) > 0
			local hasBackpackHeroes = lastProfile and #(lastProfile.InventoryUnits or {}) > 0
			selNameLbl.Text = "Select Hero"
			selSubLbl.Text = if hasBackpackHeroes
				then "Click (+) to pick a hero from Backpack!"
				elseif hasBattleHeroes then "Pick up a Battle hero first to enchant!"
				else "Roll & buy a hero first!"
			selSubLbl.TextColor3 = Color3.fromRGB(186, 198, 224)

			portImg.Image = ""
			plusPlaceholder.Visible = true
			swapHint.Visible = false
			setGradient(portBtn, Color3.fromRGB(44, 50, 70), Color3.fromRGB(22, 26, 40))
			portStroke.Color = Color3.fromRGB(134, 148, 182)

			traitNameLbl.Text = "NO HERO SELECTED"
			traitNameLbl.TextColor3 = Color3.fromRGB(178, 188, 212)
			traitDescLbl.Text = "Click (+) above to choose a hero!"
			traitBadgeStroke.Color = Color3.fromRGB(68, 76, 98)
			traitStrokeShing.Enabled = false
			badgeGlossFrame.Visible = false
			badgeGlossGrad.Enabled = false
			setGradient(traitBadge, Color3.fromRGB(36, 42, 58), Color3.fromRGB(22, 26, 38))

			setGradient(rerollBtn, Color3.fromRGB(132, 138, 156), Color3.fromRGB(84, 90, 108))
			rrText.Text = "SELECT HERO"
			return
		end

		selectedHeroId = hero.Id
		local u = Units.ById[hero.UnitId] or Units.List[1]
		local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
		local tDef = Traits.Get(hero.TraitId)

		selNameLbl.Text = string.format("%s  Lv.%d", u.Name, hero.Level)
		selSubLbl.Text = string.upper(u.Rarity)
		selSubLbl.TextColor3 = Units.RarityColors[u.Rarity] or Color3.fromRGB(255, 255, 255)

		portImg.Image = u.Icon
		plusPlaceholder.Visible = false
		swapHint.Visible = true
		setGradient(portBtn, pal.Top, pal.Bottom)
		portStroke.Color = Units.RarityColors[u.Rarity] or Color3.fromRGB(255, 255, 255)

		if tDef then
			traitNameLbl.Text = string.upper(tDef.Name)
			traitNameLbl.TextColor3 = if tDef.IsSecretShing then Color3.fromRGB(255, 255, 255) else tDef.Color
			traitDescLbl.Text = tDef.ShortDesc
			setGradient(traitBadge, tDef.TopColor, tDef.BottomColor)
			if tDef.IsSecretShing then
				traitBadgeStroke.Color = Color3.fromRGB(255, 255, 255)
				traitStrokeShing.Enabled = true
				badgeGlossFrame.Visible = true
				badgeGlossGrad.Enabled = true
			else
				traitBadgeStroke.Color = tDef.Color
				traitStrokeShing.Enabled = false
				badgeGlossFrame.Visible = false
				badgeGlossGrad.Enabled = false
			end
		else
			traitNameLbl.Text = "NO TRAIT"
			traitNameLbl.TextColor3 = Color3.fromRGB(190, 198, 218)
			traitDescLbl.Text = "Press REROLL to enchant!"
			traitBadgeStroke.Color = Color3.fromRGB(68, 76, 98)
			traitStrokeShing.Enabled = false
			badgeGlossFrame.Visible = false
			badgeGlossGrad.Enabled = false
			setGradient(traitBadge, Color3.fromRGB(36, 42, 58), Color3.fromRGB(22, 26, 38))
		end

		if crystals >= Traits.REROLL_COST then
			setGradient(rerollBtn, Color3.fromRGB(204, 104, 255), Color3.fromRGB(118, 42, 224))
			rrText.Text = string.format("REROLL  (%d)", Traits.REROLL_COST)
		else
			setGradient(rerollBtn, Color3.fromRGB(142, 148, 166), Color3.fromRGB(92, 98, 114))
			rrText.Text = "NO CRYSTALS"
		end
	end

	-- Clicking (+) slot OR Hero Portrait opens the Backpack Picker!
	local rebuildPickerCards: (() -> ())? = nil
	portBtn.MouseButton1Click:Connect(function()
		openPicker()
		if rebuildPickerCards then
			rebuildPickerCards()
		end
	end)

	rerollBtn.MouseButton1Click:Connect(function()
		if rerollingBusy then return end
		if not selectedHeroId then
			-- Conveniently open the Backpack Picker if they press SELECT HERO!
			openPicker()
			if rebuildPickerCards then
				rebuildPickerCards()
			end
			return
		end
		local crystals = if lastProfile then (lastProfile.TraitCrystals or 0) else 0
		if crystals < Traits.REROLL_COST then
			SoundController.PlayError()
			opts.OnAction("RerollUnitTrait", selectedHeroId)
			return
		end
		rerollingBusy = true
		SoundController.PlayClick()
		-- Instant optimistic crystal decrement in UI cache so rapid clicking feels 0ms responsive!
		if lastProfile then
			lastProfile.TraitCrystals = math.max(0, crystals - Traits.REROLL_COST)
			crystalCountLbl.Text = Constants.FormatNumber(lastProfile.TraitCrystals)
		end
		TweenService:Create(rrScale, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.93 }):Play()
		task.delay(0.06, function()
			TweenService:Create(rrScale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		end)
		opts.OnAction("RerollUnitTrait", selectedHeroId)
		-- Tiny safety fallback only (normally unlocked immediately by PlayRerollReveal in ~1 frame!)
		task.delay(0.18, function()
			rerollingBusy = false
		end)
	end)

	local function findSelectedCandidate(profile: any): CandidateHero?
		if not profile or not selectedHeroId then return nil end
		for _, inst in ipairs(profile.InventoryUnits or {}) do
			if inst.InstanceId == selectedHeroId and Units.ById[inst.UnitId] then
				return {
					Id = inst.InstanceId,
					UnitId = inst.UnitId,
					Level = inst.Level or 1,
					TraitId = inst.TraitId,
				}
			end
		end
		return nil
	end

	local function render(profile: any)
		if not profile then return end
		lastProfile = profile
		crystalCountLbl.Text = Constants.FormatNumber(profile.TraitCrystals or 0)

		-- Always update the Altar immediately (O(1) zero-allocation!)
		refreshAltar(findSelectedCandidate(profile))

		-- LAZY PICKER: Do NOT destroy & rebuild 50+ Backpack Picker cards while the picker overlay is closed!
		if not pickerOverlay.Visible then
			lastListKey = "__DIRTY__"
			return
		end

		local backpackHeroes = collectBackpackHeroes(profile)
		local keyParts = { tostring(profile.TraitCrystals or 0), tostring(selectedHeroId or ""), tostring(#(profile.PlacedUnits or {})) }
		for _, h in ipairs(backpackHeroes) do
			table.insert(keyParts, string.format("%s:%s:%d:%s", h.Id, h.UnitId, h.Level, tostring(h.TraitId or "")))
		end
		local newKey = table.concat(keyParts, "|")
		if newKey == lastListKey then return end
		lastListKey = newKey

		for _, ch in ipairs(pickerScroll:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end

		pickerEmptyLbl.Visible = (#backpackHeroes == 0)

		for idx, h in ipairs(backpackHeroes) do
			local u = Units.ById[h.UnitId] or Units.List[1]
			local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
			local tDef = Traits.Get(h.TraitId)

			local card = Instance.new("TextButton")
			card.LayoutOrder = idx
			card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			card.Text = ""
			card.ClipsDescendants = true
			card.ZIndex = 23
			card.Parent = pickerScroll
			corner(card, 12)
			setGradient(card, pal.Top, pal.Bottom)
			addStudOverlay(card, 14, 0.82, 12)
			local isSel = (h.Id == selectedHeroId)
			local cardStroke = stroke(card, if isSel then Color3.fromRGB(255, 255, 255) elseif tDef then tDef.Color else Units.RarityColors[u.Rarity], if isSel then 3.8 else 2.6)
			if not isSel and tDef and tDef.IsSecretShing then
				attachShingOutline(cardStroke)
			end

			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(1, -14, 0, 82)
			img.Position = UDim2.new(0, 7, 0, 20)
			img.BackgroundTransparency = 1
			img.Image = u.Icon
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = 24
			img.Parent = card

			local topTag = Instance.new("TextLabel")
			topTag.Size = UDim2.new(1, -10, 0, 18)
			topTag.Position = UDim2.new(0, 5, 0, 3)
			topTag.BackgroundTransparency = 1
			topTag.FontFace = Constants.GAME_FONT
			topTag.Text = "Lv." .. tostring(h.Level)
			topTag.TextColor3 = Color3.fromRGB(255, 234, 112)
			topTag.TextScaled = true
			topTag.ZIndex = 25
			topTag.Parent = card
			textOutline(topTag, 1.8)

			local botTag = Instance.new("TextLabel")
			botTag.Size = UDim2.new(1, -8, 0, 26)
			botTag.Position = UDim2.new(0, 4, 1, -28)
			botTag.BackgroundTransparency = 1
			botTag.FontFace = Constants.GAME_FONT
			botTag.Text = if tDef then tDef.Name else u.Name
			botTag.TextColor3 = if tDef then tDef.Color else Color3.fromRGB(255, 255, 255)
			botTag.TextScaled = true
			botTag.ZIndex = 25
			botTag.Parent = card
			textOutline(botTag, 2.0)

			card.MouseEnter:Connect(function()
				SoundController.PlayHover()
			end)
			card.MouseButton1Click:Connect(function()
				SoundController.PlayClick()
				selectedHeroId = h.Id
				closePicker()
				lastListKey = "__RESELECT__"
				refreshAltar(findSelectedCandidate(lastProfile))
			end)
		end
	end

	rebuildPickerCards = function()
		if lastProfile then
			render(lastProfile)
		end
	end

	local function playRerollReveal(targetId: string, traitId: string, remainingCrystals: number?)
		rerollingBusy = false
		selectedHeroId = targetId

		-- Patch local client cache & update Altar IMMEDIATELY without waiting for full StateSync!
		if lastProfile then
			if type(remainingCrystals) == "number" then
				lastProfile.TraitCrystals = remainingCrystals
			end
			for _, inst in ipairs(lastProfile.InventoryUnits or {}) do
				if inst.InstanceId == targetId then
					inst.TraitId = traitId
					break
				end
			end
			lastListKey = "__DIRTY__"
			refreshAltar(findSelectedCandidate(lastProfile))
		end

		local tDef = Traits.Get(traitId)
		if tDef then
			if tDef.Tier == "Secret" or tDef.Tier == "Mythic" or tDef.Tier == "Legendary" then
				SoundController.PlayGachaReveal("Legendary")
			elseif tDef.Tier == "Rare" then
				SoundController.PlayGachaReveal("Epic")
			else
				SoundController.PlayUpgrade()
			end
		end

		portScale.Scale = 1.12
		traitScale.Scale = 1.22
		TweenService:Create(portScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		TweenService:Create(traitScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end

	return {
		Modal = modal,
		Render = render,
		PlayRerollReveal = playRerollReveal,
	}
end

return AlchemyTraitsUI
