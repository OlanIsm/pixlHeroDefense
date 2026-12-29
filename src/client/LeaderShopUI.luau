--!strict

-- Leader Shop Modal (1:1 Wizard-Shop-style Stud UI!) + "My Leaders" Podium Manager & Gacha Roll Reveal Overlay!
-- Displays 5 Progressive Leader Carts (each with 5 Leaders, drop %, buff tags, hover breakdown, x1/x5/x10 Gem buy!)
-- plus full Upgrade-Only (No Traits) Leader Podium Management.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Leaders = require(Shared:WaitForChild("Leaders"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local LeaderShopUI = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local ICON_GEM    = "rbxassetid://17368064384" -- DevJoob Gems/GemIcon
local ICON_ROBUX  = "rbxassetid://17368048685" -- DevJoob Misc/Bobux2
local ICON_CROWN  = "rbxassetid://16912465495" -- DevJoob Menus/VIP Crown (Leader emblem!)

local MODAL_BG_COLOR = Color3.fromRGB(16, 22, 30)
local MODAL_BG_ALPHA = 0.34

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function borderStroke(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function textOutline(label: GuiObject, thickness: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(12, 14, 22)
	s.Thickness = thickness or 2.6
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = label
	return s
end

local function setGradient(parent: GuiObject, topCol: Color3, botCol: Color3)
	local existing = parent:FindFirstChildOfClass("UIGradient")
	if existing then existing:Destroy() end
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(topCol, botCol)
	g.Rotation = 90
	g.Parent = parent
end

local function addStudOverlay(parent: GuiObject, tilePx: number?, transparency: number?, radius: number?)
	local existing = parent:FindFirstChild("StudOverlay")
	if existing then existing:Destroy() end
	local overlay = Instance.new("ImageLabel")
	overlay.Name = "StudOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 1
	overlay.Image = STUD_UI_TEX
	overlay.ScaleType = Enum.ScaleType.Tile
	overlay.TileSize = UDim2.fromOffset(tilePx or 18, tilePx or 18)
	overlay.ImageColor3 = Color3.fromRGB(0, 0, 0)
	overlay.ImageTransparency = transparency or 0.78
	overlay.ZIndex = parent.ZIndex
	overlay.Parent = parent
	if radius and radius > 0 then
		corner(overlay, radius)
	end
	return overlay
end

function LeaderShopUI.Build(params: {
	Parent: ScreenGui,
	OnAction: (action: string, arg1: any?, arg2: any?) -> (),
	OnClose: () -> (),
	OnToast: (text: string) -> (),
})
	local modal = Instance.new("Frame")
	modal.Name = "LeaderShopModal"
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Size = UDim2.fromOffset(780, 520)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.BackgroundColor3 = MODAL_BG_COLOR
	modal.BackgroundTransparency = MODAL_BG_ALPHA
	modal.Active = true
	modal.Visible = false
	modal.ZIndex = 6
	modal.Parent = params.Parent
	corner(modal, 10)
	borderStroke(modal, Color3.fromRGB(10, 12, 18), 4.5)

	local popupScale = Instance.new("UIScale")
	popupScale.Name = "PopupScale"
	popupScale.Scale = 1
	popupScale.Parent = modal

	-- ============================================================
	-- PURPLE STUD HEADER BAR (Exact Match to Wizard Shop Reference!)
	-- ============================================================
	local hdr = Instance.new("Frame")
	hdr.Name = "LeaderShopHeader"
	hdr.Size = UDim2.new(1, 0, 0, 64)
	hdr.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	hdr.ClipsDescendants = true
	hdr.ZIndex = 8
	hdr.Parent = modal
	corner(hdr, 8)
	setGradient(hdr, Color3.fromRGB(204, 114, 255), Color3.fromRGB(132, 46, 218))
	addStudOverlay(hdr, 20, 0.78, 8)

	local hdrDiv = Instance.new("Frame")
	hdrDiv.Size = UDim2.new(1, 0, 0, 4)
	hdrDiv.Position = UDim2.new(0, 0, 1, -4)
	hdrDiv.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
	hdrDiv.BorderSizePixel = 0
	hdrDiv.ZIndex = 10
	hdrDiv.Parent = hdr

	local hdrIco = Instance.new("ImageLabel")
	hdrIco.Size = UDim2.fromOffset(48, 48)
	hdrIco.Position = UDim2.new(0, 14, 0.5, -24)
	hdrIco.BackgroundTransparency = 1
	hdrIco.Image = ICON_CROWN
	hdrIco.ScaleType = Enum.ScaleType.Fit
	hdrIco.ZIndex = 9
	hdrIco.Parent = hdr

	local hdrTitle = Instance.new("TextLabel")
	hdrTitle.Size = UDim2.fromOffset(230, 44)
	hdrTitle.Position = UDim2.new(0, 70, 0.5, -22)
	hdrTitle.BackgroundTransparency = 1
	hdrTitle.FontFace = Constants.GAME_FONT
	hdrTitle.Text = "Leader Shop"
	hdrTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	hdrTitle.TextXAlignment = Enum.TextXAlignment.Left
	hdrTitle.TextScaled = true
	hdrTitle.ZIndex = 9
	hdrTitle.Parent = hdr
	textOutline(hdrTitle, 3.8)

	-- Mode Switcher Pills inside Header ("Carts" | "My Leaders")
	local tabWrap = Instance.new("Frame")
	tabWrap.Size = UDim2.fromOffset(216, 38)
	tabWrap.Position = UDim2.new(0, 308, 0.5, -19)
	tabWrap.BackgroundTransparency = 1
	tabWrap.ZIndex = 10
	tabWrap.Parent = hdr

	local function makeModeTab(name: string, label: string, xPos: number, w: number): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.Size = UDim2.fromOffset(w, 36)
		b.Position = UDim2.fromOffset(xPos, 1)
		b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		b.Text = ""
		b.AutoButtonColor = true
		b.ClipsDescendants = true
		b.ZIndex = 10
		b.Parent = tabWrap
		corner(b, 8)
		borderStroke(b, Color3.fromRGB(10, 12, 18), 3.0)
		addStudOverlay(b, 16, 0.80, 8)

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -10, 1, -6)
		t.Position = UDim2.fromOffset(5, 3)
		t.BackgroundTransparency = 1
		t.FontFace = Constants.GAME_FONT
		t.Text = label
		t.TextColor3 = Color3.fromRGB(255, 255, 255)
		t.TextScaled = true
		t.ZIndex = 11
		t.Parent = b
		textOutline(t, 2.4)
		return b
	end

	local cartsTabBtn = makeModeTab("CartsTabBtn", "Carts", 0, 92)
	local podiumTabBtn = makeModeTab("MyLeadersTabBtn", "My Leaders", 100, 116)

	-- Live Gems Balance + Purple Gem Icon right in Header (exact match to Reference!)
	local gemsBalLbl = Instance.new("TextLabel")
	gemsBalLbl.Size = UDim2.fromOffset(122, 38)
	gemsBalLbl.Position = UDim2.new(1, -234, 0.5, -19)
	gemsBalLbl.BackgroundTransparency = 1
	gemsBalLbl.FontFace = Constants.GAME_FONT
	gemsBalLbl.Text = "0"
	gemsBalLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	gemsBalLbl.TextXAlignment = Enum.TextXAlignment.Right
	gemsBalLbl.TextScaled = true
	gemsBalLbl.ZIndex = 9
	gemsBalLbl.Parent = hdr
	textOutline(gemsBalLbl, 3.4)

	local gemsBalIco = Instance.new("ImageLabel")
	gemsBalIco.Size = UDim2.fromOffset(44, 44)
	gemsBalIco.Position = UDim2.new(1, -108, 0.5, -22)
	gemsBalIco.BackgroundTransparency = 1
	gemsBalIco.Image = ICON_GEM
	gemsBalIco.ScaleType = Enum.ScaleType.Fit
	gemsBalIco.ZIndex = 9
	gemsBalIco.Parent = hdr

	-- Red Stud Close Button
	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseLeaderShop"
	closeBtn.Size = UDim2.fromOffset(44, 44)
	closeBtn.Position = UDim2.new(1, -56, 0.5, -22)
	closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Text = ""
	closeBtn.AutoButtonColor = true
	closeBtn.ClipsDescendants = true
	closeBtn.ZIndex = 10
	closeBtn.Parent = hdr
	corner(closeBtn, 8)
	borderStroke(closeBtn, Color3.fromRGB(10, 12, 18), 3.6)
	setGradient(closeBtn, Color3.fromRGB(255, 96, 96), Color3.fromRGB(214, 42, 46))
	addStudOverlay(closeBtn, 16, 0.78, 8)

	local closeX = Instance.new("TextLabel")
	closeX.Size = UDim2.fromScale(1, 1)
	closeX.BackgroundTransparency = 1
	closeX.FontFace = Constants.GAME_FONT
	closeX.Text = "X"
	closeX.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeX.TextScaled = true
	closeX.ZIndex = 11
	closeX.Parent = closeBtn
	textOutline(closeX, 2.8)
	closeBtn.MouseButton1Click:Connect(params.OnClose)

	-- ============================================================
	-- PAGE A: 5 LEADER CARTS SHOP VIEW (1:1 Wizard Shop Layout!)
	-- ============================================================
	local shopPage = Instance.new("Frame")
	shopPage.Name = "CartsPage"
	shopPage.Size = UDim2.new(1, -20, 1, -76)
	shopPage.Position = UDim2.fromOffset(10, 70)
	shopPage.BackgroundTransparency = 1
	shopPage.ZIndex = 7
	shopPage.Parent = modal

	-- Live Hover Info Strip at bottom of Carts view so hovering any Leader shows full buff stats!
	local hoverBar = Instance.new("Frame")
	hoverBar.Size = UDim2.new(1, -6, 0, 32)
	hoverBar.Position = UDim2.new(0, 3, 1, -34)
	hoverBar.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
	hoverBar.BackgroundTransparency = 0.25
	hoverBar.ZIndex = 9
	hoverBar.Parent = shopPage
	corner(hoverBar, 6)
	borderStroke(hoverBar, Color3.fromRGB(10, 12, 18), 2.5)

	local hoverInfoLbl = Instance.new("TextLabel")
	hoverInfoLbl.Size = UDim2.new(1, -16, 1, -4)
	hoverInfoLbl.Position = UDim2.fromOffset(8, 2)
	hoverInfoLbl.BackgroundTransparency = 1
	hoverInfoLbl.FontFace = Constants.GAME_FONT
	hoverInfoLbl.Text = "Hover any Leader to inspect buffs! Leaders stand HUGE on your Rear Podium (Upgrade Only • No Traits)"
	hoverInfoLbl.TextColor3 = Color3.fromRGB(255, 238, 138)
	hoverInfoLbl.TextScaled = true
	hoverInfoLbl.ZIndex = 10
	hoverInfoLbl.Parent = hoverBar
	textOutline(hoverInfoLbl, 2.2)

	local cartsScroll = Instance.new("ScrollingFrame")
	cartsScroll.Name = "CartsScroll"
	cartsScroll.Size = UDim2.new(1, 0, 1, -40)
	cartsScroll.Position = UDim2.fromOffset(0, 0)
	cartsScroll.BackgroundTransparency = 1
	cartsScroll.BorderSizePixel = 0
	cartsScroll.Active = true
	cartsScroll.ScrollBarThickness = 8
	cartsScroll.ScrollBarImageColor3 = Color3.fromRGB(196, 118, 255)
	cartsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	cartsScroll.CanvasSize = UDim2.fromOffset(0, 0)
	cartsScroll.ZIndex = 8
	cartsScroll.Parent = shopPage

	local cartsPad = Instance.new("UIPadding")
	cartsPad.PaddingTop = UDim.new(0, 4)
	cartsPad.PaddingBottom = UDim.new(0, 10)
	cartsPad.PaddingLeft = UDim.new(0, 4)
	cartsPad.PaddingRight = UDim.new(0, 12)
	cartsPad.Parent = cartsScroll

	local cartsLayout = Instance.new("UIListLayout")
	cartsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	cartsLayout.Padding = UDim.new(0, 12)
	cartsLayout.Parent = cartsScroll

	type CartBuyRefs = {
		Cart: Leaders.LeaderCartDef,
		Buy1Btn: TextButton,
		Buy5Btn: TextButton,
		Buy10Btn: TextButton,
	}
	local cartBuyRefs: { CartBuyRefs } = {}

	for _, cart in ipairs(Leaders.Carts) do
		local card = Instance.new("Frame")
		card.Name = "Cart_" .. cart.Id
		card.LayoutOrder = cart.Order
		card.Size = UDim2.new(1, 0, 0, 204)
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.ClipsDescendants = true
		card.ZIndex = 8
		card.Parent = cartsScroll
		corner(card, 6)
		borderStroke(card, Color3.fromRGB(10, 12, 18), 3.6)
		setGradient(card, cart.CardTop, cart.CardBot)
		addStudOverlay(card, 18, 0.78, 6)

		-- LEFT COLUMN: Cart Title + Giant Cart/Chest Icon + Subtitle
		local cTitle = Instance.new("TextLabel")
		cTitle.Size = UDim2.fromOffset(184, 32)
		cTitle.Position = UDim2.fromOffset(10, 6)
		cTitle.BackgroundTransparency = 1
		cTitle.FontFace = Constants.GAME_FONT
		cTitle.Text = cart.Name
		cTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
		cTitle.TextXAlignment = Enum.TextXAlignment.Center
		cTitle.TextScaled = true
		cTitle.ZIndex = 10
		cTitle.Parent = card
		textOutline(cTitle, 3.0)

		local cIco = Instance.new("ImageLabel")
		cIco.Size = UDim2.fromOffset(122, 122)
		cIco.Position = UDim2.fromOffset(41, 40)
		cIco.BackgroundTransparency = 1
		cIco.Image = cart.Icon
		cIco.ScaleType = Enum.ScaleType.Fit
		cIco.ZIndex = 10
		cIco.Parent = card

		local cSub = Instance.new("TextLabel")
		cSub.Size = UDim2.fromOffset(184, 24)
		cSub.Position = UDim2.new(0, 10, 1, -30)
		cSub.BackgroundTransparency = 1
		cSub.FontFace = Constants.GAME_FONT
		cSub.Text = cart.Subtitle
		cSub.TextColor3 = Color3.fromRGB(255, 244, 178)
		cSub.TextScaled = true
		cSub.ZIndex = 10
		cSub.Parent = card
		textOutline(cSub, 2.2)

		-- RIGHT TOP: 5 LEADER PREVIEW MINI-CARDS SIDE-BY-SIDE!
		local previewRow = Instance.new("Frame")
		previewRow.Size = UDim2.new(1, -206, 0, 130)
		previewRow.Position = UDim2.fromOffset(198, 8)
		previewRow.BackgroundTransparency = 1
		previewRow.ZIndex = 9
		previewRow.Parent = card

		local prLayout = Instance.new("UIListLayout")
		prLayout.FillDirection = Enum.FillDirection.Horizontal
		prLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		prLayout.SortOrder = Enum.SortOrder.LayoutOrder
		prLayout.Padding = UDim.new(0, 5)
		prLayout.Parent = previewRow

		for lIdx, lid in ipairs(cart.LeaderIds) do
			local lDef = Leaders.ById[lid]
			if lDef then
				local pal = Units.RarityCardPalettes[lDef.Rarity] or Units.RarityCardPalettes.Rare
				local lCard = Instance.new("TextButton")
				lCard.Name = "Preview_" .. lid
				lCard.LayoutOrder = lIdx
				lCard.Size = UDim2.new(0.2, -4, 1, 0)
				lCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				lCard.Text = ""
				lCard.AutoButtonColor = false
				lCard.ClipsDescendants = true
				lCard.ZIndex = 10
				lCard.Parent = previewRow
				corner(lCard, 4)
				borderStroke(lCard, if lDef.IsBest then Color3.fromRGB(255, 232, 72) else Color3.fromRGB(10, 12, 18), if lDef.IsBest then 3.2 else 2.6)
				setGradient(lCard, pal.Top, pal.Bottom)
				addStudOverlay(lCard, 14, 0.80, 4)

				local lName = Instance.new("TextLabel")
				lName.Size = UDim2.new(1, -6, 0, 26)
				lName.Position = UDim2.fromOffset(3, 2)
				lName.BackgroundTransparency = 1
				lName.FontFace = Constants.GAME_FONT
				lName.Text = lDef.Name
				lName.TextColor3 = if lDef.IsBest then Color3.fromRGB(255, 242, 118) else Color3.fromRGB(255, 255, 255)
				lName.TextWrapped = true
				lName.TextScaled = true
				lName.ZIndex = 12
				lName.Parent = lCard
				textOutline(lName, 2.2)

				local lImg = Instance.new("ImageLabel")
				lImg.Size = UDim2.new(1, -10, 0, 68)
				lImg.Position = UDim2.fromOffset(5, 28)
				lImg.BackgroundTransparency = 1
				lImg.Image = lDef.Icon
				lImg.ScaleType = Enum.ScaleType.Fit
				lImg.ZIndex = 11
				lImg.Parent = lCard

				-- Buff Tag (bottom-left)
				local bTag = Instance.new("TextLabel")
				bTag.Size = UDim2.new(1, -6, 0, 16)
				bTag.Position = UDim2.new(0, 3, 1, -34)
				bTag.BackgroundTransparency = 1
				bTag.FontFace = Constants.GAME_FONT
				bTag.Text = Leaders.FormatShortTag(lDef.Id)
				bTag.TextColor3 = if lDef.IsBest then Color3.fromRGB(255, 232, 72) else Color3.fromRGB(168, 255, 162)
				bTag.TextScaled = true
				bTag.ZIndex = 12
				bTag.Parent = lCard
				textOutline(bTag, 2.0)

				-- Drop Chance % (bottom-right, exact Wizard Shop style!)
				local chLbl = Instance.new("TextLabel")
				chLbl.Size = UDim2.new(1, -6, 0, 18)
				chLbl.Position = UDim2.new(0, 3, 1, -19)
				chLbl.BackgroundTransparency = 1
				chLbl.FontFace = Constants.GAME_FONT
				chLbl.Text = (if lDef.IsBest then "★ " else "") .. tostring(lDef.Chance) .. "%"
				chLbl.TextColor3 = if lDef.IsBest then Color3.fromRGB(255, 232, 72) else Color3.fromRGB(255, 255, 255)
				chLbl.TextXAlignment = Enum.TextXAlignment.Right
				chLbl.TextScaled = true
				chLbl.ZIndex = 12
				chLbl.Parent = lCard
				textOutline(chLbl, 2.4)

				local function showHoverStats()
					local tag = if lDef.IsBest then " ★ BEST CHASE" else ""
					hoverInfoLbl.Text = string.format(
						"%s [%s%s • %d%%]  |  Lv.1: %s   ->   Lv.10: %s",
						lDef.Name,
						lDef.Rarity,
						tag,
						lDef.Chance,
						Leaders.FormatBuffSummary(lDef.Id, 1),
						Leaders.FormatBuffSummary(lDef.Id, Leaders.MAX_LEVEL)
					)
				end
				lCard.MouseEnter:Connect(showHoverStats)
				lCard.MouseButton1Click:Connect(showHoverStats)
			end
		end

		-- RIGHT BOTTOM ACTION ROW (Robux Button + Green Gem Buy Button + Stacked x5 / x10 Pills!)
		local actRow = Instance.new("Frame")
		actRow.Size = UDim2.new(1, -206, 0, 52)
		actRow.Position = UDim2.new(0, 198, 1, -58)
		actRow.BackgroundTransparency = 1
		actRow.ZIndex = 10
		actRow.Parent = card

		-- Optional Robux Button (left side of action row, matching reference!)
		local rbxBtn = Instance.new("TextButton")
		rbxBtn.Name = "RobuxBuyBtn"
		rbxBtn.Size = UDim2.fromOffset(136, 48)
		rbxBtn.Position = UDim2.fromOffset(66, 2)
		rbxBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		rbxBtn.Text = ""
		rbxBtn.AutoButtonColor = true
		rbxBtn.ClipsDescendants = true
		rbxBtn.ZIndex = 10
		rbxBtn.Parent = actRow
		corner(rbxBtn, 6)
		borderStroke(rbxBtn, Color3.fromRGB(10, 12, 18), 3.2)
		setGradient(rbxBtn, Color3.fromRGB(255, 232, 62), Color3.fromRGB(238, 162, 22))
		addStudOverlay(rbxBtn, 16, 0.78, 6)

		local rbxRow = Instance.new("Frame")
		rbxRow.Size = UDim2.fromScale(1, 1)
		rbxRow.BackgroundTransparency = 1
		rbxRow.ZIndex = 11
		rbxRow.Parent = rbxBtn
		local rrL = Instance.new("UIListLayout")
		rrL.FillDirection = Enum.FillDirection.Horizontal
		rrL.HorizontalAlignment = Enum.HorizontalAlignment.Center
		rrL.VerticalAlignment = Enum.VerticalAlignment.Center
		rrL.Padding = UDim.new(0, 5)
		rrL.Parent = rbxRow

		local rIco = Instance.new("ImageLabel")
		rIco.Size = UDim2.fromOffset(26, 26)
		rIco.BackgroundTransparency = 1
		rIco.Image = ICON_ROBUX
		rIco.ScaleType = Enum.ScaleType.Fit
		rIco.ZIndex = 12
		rIco.Parent = rbxRow

		local rLbl = Instance.new("TextLabel")
		rLbl.Size = UDim2.fromOffset(62, 30)
		rLbl.BackgroundTransparency = 1
		rLbl.FontFace = Constants.GAME_FONT
		rLbl.Text = tostring(cart.RobuxPrice)
		rLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		rLbl.TextXAlignment = Enum.TextXAlignment.Left
		rLbl.TextScaled = true
		rLbl.ZIndex = 12
		rLbl.Parent = rbxRow
		textOutline(rLbl, 2.8)

		rbxBtn.MouseButton1Click:Connect(function()
			SoundController.PlayClick()
			params.OnToast("Robux Cart coming soon! Buy with Gems!")
		end)

		-- Primary Green Stud Gem Buy Button (1x)
		local gemBtn = Instance.new("TextButton")
		gemBtn.Name = "GemBuy1Btn"
		gemBtn.Size = UDim2.fromOffset(216, 48)
		gemBtn.Position = UDim2.new(1, -298, 0, 2)
		gemBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		gemBtn.Text = ""
		gemBtn.AutoButtonColor = true
		gemBtn.ClipsDescendants = true
		gemBtn.ZIndex = 10
		gemBtn.Parent = actRow
		corner(gemBtn, 6)
		borderStroke(gemBtn, Color3.fromRGB(10, 12, 18), 3.2)
		setGradient(gemBtn, Color3.fromRGB(122, 252, 62), Color3.fromRGB(46, 198, 42))
		addStudOverlay(gemBtn, 16, 0.78, 6)

		local gRow = Instance.new("Frame")
		gRow.Size = UDim2.fromScale(1, 1)
		gRow.BackgroundTransparency = 1
		gRow.ZIndex = 11
		gRow.Parent = gemBtn
		local grL = Instance.new("UIListLayout")
		grL.FillDirection = Enum.FillDirection.Horizontal
		grL.HorizontalAlignment = Enum.HorizontalAlignment.Center
		grL.VerticalAlignment = Enum.VerticalAlignment.Center
		grL.Padding = UDim.new(0, 6)
		grL.Parent = gRow

		local gIco = Instance.new("ImageLabel")
		gIco.Size = UDim2.fromOffset(32, 32)
		gIco.BackgroundTransparency = 1
		gIco.Image = ICON_GEM
		gIco.ScaleType = Enum.ScaleType.Fit
		gIco.ZIndex = 12
		gIco.Parent = gRow

		local gLbl = Instance.new("TextLabel")
		gLbl.Size = UDim2.fromOffset(118, 32)
		gLbl.BackgroundTransparency = 1
		gLbl.FontFace = Constants.GAME_FONT
		gLbl.Text = Constants.FormatNumber(cart.GemCost)
		gLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		gLbl.TextXAlignment = Enum.TextXAlignment.Left
		gLbl.TextScaled = true
		gLbl.ZIndex = 12
		gLbl.Parent = gRow
		textOutline(gLbl, 3.0)

		-- Stacked x5 & x10 Green Stud Multi-Buy Buttons (exact right edge style!)
		local function makeMultiBtn(name: string, text: string, yPos: number, countVal: number): TextButton
			local mb = Instance.new("TextButton")
			mb.Name = name
			mb.Size = UDim2.fromOffset(74, 22)
			mb.Position = UDim2.new(1, -76, 0, yPos)
			mb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			mb.Text = ""
			mb.AutoButtonColor = true
			mb.ClipsDescendants = true
			mb.ZIndex = 10
			mb.Parent = actRow
			corner(mb, 5)
			borderStroke(mb, Color3.fromRGB(10, 12, 18), 2.4)
			setGradient(mb, Color3.fromRGB(122, 252, 62), Color3.fromRGB(46, 198, 42))
			addStudOverlay(mb, 12, 0.80, 5)

			local ml = Instance.new("TextLabel")
			ml.Size = UDim2.fromScale(1, 1)
			ml.BackgroundTransparency = 1
			ml.FontFace = Constants.GAME_FONT
			ml.Text = text
			ml.TextColor3 = Color3.fromRGB(255, 255, 255)
			ml.TextScaled = true
			ml.ZIndex = 11
			ml.Parent = mb
			textOutline(ml, 2.2)

			mb.MouseButton1Click:Connect(function()
				SoundController.PlayClick()
				params.OnAction("BuyLeaderCart", cart.Id, countVal)
			end)
			return mb
		end

		local buy5Btn = makeMultiBtn("Buy5Btn", "x5", 2, 5)
		local buy10Btn = makeMultiBtn("Buy10Btn", "x10", 28, 10)

		gemBtn.MouseButton1Click:Connect(function()
			SoundController.PlayClick()
			params.OnAction("BuyLeaderCart", cart.Id, 1)
		end)

		table.insert(cartBuyRefs, {
			Cart = cart,
			Buy1Btn = gemBtn,
			Buy5Btn = buy5Btn,
			Buy10Btn = buy10Btn,
		})
	end

	-- ============================================================
	-- PAGE B: MY LEADERS & PODIUM MANAGER (Equip on Rear Podium & Upgrade Only!)
	-- ============================================================
	local podiumPage = Instance.new("Frame")
	podiumPage.Name = "MyLeadersPage"
	podiumPage.Size = UDim2.new(1, -24, 1, -78)
	podiumPage.Position = UDim2.fromOffset(12, 72)
	podiumPage.BackgroundTransparency = 1
	podiumPage.Visible = false
	podiumPage.ZIndex = 7
	podiumPage.Parent = modal

	-- Left Side: Grid of Owned Leaders
	local ownedScroll = Instance.new("ScrollingFrame")
	ownedScroll.Name = "OwnedLeadersScroll"
	ownedScroll.Size = UDim2.new(0.56, -8, 1, -8)
	ownedScroll.Position = UDim2.fromOffset(0, 4)
	ownedScroll.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
	ownedScroll.BackgroundTransparency = 0.36
	ownedScroll.BorderSizePixel = 0
	ownedScroll.Active = true
	ownedScroll.ScrollBarThickness = 6
	ownedScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ownedScroll.CanvasSize = UDim2.fromOffset(0, 0)
	ownedScroll.ZIndex = 8
	ownedScroll.Parent = podiumPage
	corner(ownedScroll, 10)
	borderStroke(ownedScroll, Color3.fromRGB(10, 12, 18), 2.8)

	local oPad = Instance.new("UIPadding")
	oPad.PaddingTop = UDim.new(0, 8); oPad.PaddingBottom = UDim.new(0, 8); oPad.PaddingLeft = UDim.new(0, 8); oPad.PaddingRight = UDim.new(0, 8)
	oPad.Parent = ownedScroll

	local oGrid = Instance.new("UIGridLayout")
	oGrid.CellSize = UDim2.fromOffset(122, 136)
	oGrid.CellPadding = UDim2.fromOffset(8, 8)
	oGrid.SortOrder = Enum.SortOrder.LayoutOrder
	oGrid.Parent = ownedScroll

	local emptyOwnedLbl = Instance.new("TextLabel")
	emptyOwnedLbl.Size = UDim2.new(0.56, -24, 0, 96)
	emptyOwnedLbl.Position = UDim2.new(0, 8, 0.5, -48)
	emptyOwnedLbl.BackgroundTransparency = 1
	emptyOwnedLbl.FontFace = Constants.GAME_FONT
	emptyOwnedLbl.Text = "No Leaders Yet!\nOpen a Leader Cart with Gems in the Carts tab!"
	emptyOwnedLbl.TextColor3 = Color3.fromRGB(224, 232, 246)
	emptyOwnedLbl.TextWrapped = true
	emptyOwnedLbl.TextScaled = true
	emptyOwnedLbl.ZIndex = 10
	emptyOwnedLbl.Parent = podiumPage
	textOutline(emptyOwnedLbl, 2.4)

	-- Right Side: Selected Leader Inspector (Equip on Podium + Upgrade Level — NO TRAITS!)
	local insp = Instance.new("Frame")
	insp.Name = "LeaderInspector"
	insp.Size = UDim2.new(0.44, -6, 1, -8)
	insp.Position = UDim2.new(0.56, 6, 0, 4)
	insp.BackgroundColor3 = Color3.fromRGB(14, 20, 28)
	insp.BackgroundTransparency = 0.34
	insp.ZIndex = 8
	insp.Parent = podiumPage
	corner(insp, 10)
	borderStroke(insp, Color3.fromRGB(10, 12, 18), 3.0)

	local inspName = Instance.new("TextLabel")
	inspName.Size = UDim2.new(1, -16, 0, 32)
	inspName.Position = UDim2.fromOffset(8, 8)
	inspName.BackgroundTransparency = 1
	inspName.FontFace = Constants.GAME_FONT
	inspName.Text = "Select a Leader"
	inspName.TextColor3 = Color3.fromRGB(255, 255, 255)
	inspName.TextScaled = true
	inspName.ZIndex = 10
	inspName.Parent = insp
	textOutline(inspName, 2.8)

	local inspSub = Instance.new("TextLabel")
	inspSub.Size = UDim2.new(1, -16, 0, 20)
	inspSub.Position = UDim2.fromOffset(8, 40)
	inspSub.BackgroundTransparency = 1
	inspSub.FontFace = Constants.GAME_FONT
	inspSub.Text = "Upgrade Only • No Traits"
	inspSub.TextColor3 = Color3.fromRGB(255, 218, 92)
	inspSub.TextScaled = true
	inspSub.ZIndex = 10
	inspSub.Parent = insp
	textOutline(inspSub, 2.0)

	local inspImg = Instance.new("ImageLabel")
	inspImg.Size = UDim2.fromOffset(124, 124)
	inspImg.AnchorPoint = Vector2.new(0.5, 0)
	inspImg.Position = UDim2.new(0.5, 0, 0, 62)
	inspImg.BackgroundTransparency = 1
	inspImg.ScaleType = Enum.ScaleType.Fit
	inspImg.ZIndex = 10
	inspImg.Parent = insp

	local inspBuffBox = Instance.new("Frame")
	inspBuffBox.Size = UDim2.new(1, -20, 0, 102)
	inspBuffBox.Position = UDim2.fromOffset(10, 192)
	inspBuffBox.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
	inspBuffBox.BackgroundTransparency = 0.28
	inspBuffBox.ZIndex = 9
	inspBuffBox.Parent = insp
	corner(inspBuffBox, 8)
	borderStroke(inspBuffBox, Color3.fromRGB(48, 56, 78), 2.2)

	local inspBuffLbl = Instance.new("TextLabel")
	inspBuffLbl.Size = UDim2.new(1, -14, 1, -10)
	inspBuffLbl.Position = UDim2.fromOffset(7, 5)
	inspBuffLbl.BackgroundTransparency = 1
	inspBuffLbl.FontFace = Constants.GAME_FONT
	inspBuffLbl.Text = "Equip a Leader on your Rear Podium\nto activate huge global plot buffs!"
	inspBuffLbl.TextColor3 = Color3.fromRGB(178, 255, 168)
	inspBuffLbl.TextWrapped = true
	inspBuffLbl.TextScaled = true
	inspBuffLbl.ZIndex = 10
	inspBuffLbl.Parent = inspBuffBox
	textOutline(inspBuffLbl, 2.2)

	local function makeInspBtn(name: string, text: string, yOff: number, topC: Color3, botC: Color3): (TextButton, TextLabel)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Size = UDim2.new(1, -20, 0, 44)
		b.Position = UDim2.new(0, 10, 1, yOff)
		b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		b.Text = ""
		b.AutoButtonColor = true
		b.ClipsDescendants = true
		b.Visible = false
		b.ZIndex = 10
		b.Parent = insp
		corner(b, 8)
		borderStroke(b, Color3.fromRGB(10, 12, 18), 3.2)
		setGradient(b, topC, botC)
		addStudOverlay(b, 16, 0.78, 8)

		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -12, 1, -8)
		l.Position = UDim2.fromOffset(6, 4)
		l.BackgroundTransparency = 1
		l.FontFace = Constants.GAME_FONT
		l.Text = text
		l.TextColor3 = Color3.fromRGB(255, 255, 255)
		l.TextScaled = true
		l.ZIndex = 11
		l.Parent = b
		textOutline(l, 2.6)
		return b, l
	end

	local inspEquipBtn, inspEquipLbl = makeInspBtn("EquipLeaderBtn", "EQUIP ON PODIUM", -104, Color3.fromRGB(78, 212, 255), Color3.fromRGB(28, 122, 232))
	local inspUpgradeBtn, inspUpgradeLbl = makeInspBtn("UpgradeLeaderBtn", "UPGRADE", -52, Color3.fromRGB(118, 252, 72), Color3.fromRGB(42, 188, 46))

	-- ============================================================
	-- GACHA OPENING REVEAL OVERLAY (pops right over Leader Shop!)
	-- ============================================================
	local revealOverlay = Instance.new("Frame")
	revealOverlay.Name = "LeaderRollOverlay"
	revealOverlay.Size = UDim2.fromScale(1, 1)
	revealOverlay.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
	revealOverlay.BackgroundTransparency = 0.20
	revealOverlay.Active = true
	revealOverlay.Visible = false
	revealOverlay.ZIndex = 20
	revealOverlay.Parent = modal
	corner(revealOverlay, 10)

	local revTitle = Instance.new("TextLabel")
	revTitle.Size = UDim2.new(1, -40, 0, 44)
	revTitle.Position = UDim2.fromOffset(20, 16)
	revTitle.BackgroundTransparency = 1
	revTitle.FontFace = Constants.GAME_FONT
	revTitle.Text = "LEADER UNLOCKED!"
	revTitle.TextColor3 = Color3.fromRGB(255, 232, 78)
	revTitle.TextScaled = true
	revTitle.ZIndex = 22
	revTitle.Parent = revealOverlay
	textOutline(revTitle, 3.6)

	local revGridWrap = Instance.new("ScrollingFrame")
	revGridWrap.Size = UDim2.new(1, -40, 1, -148)
	revGridWrap.Position = UDim2.fromOffset(20, 68)
	revGridWrap.BackgroundTransparency = 1
	revGridWrap.BorderSizePixel = 0
	revGridWrap.ScrollBarThickness = 6
	revGridWrap.AutomaticCanvasSize = Enum.AutomaticSize.Y
	revGridWrap.CanvasSize = UDim2.fromOffset(0, 0)
	revGridWrap.ZIndex = 22
	revGridWrap.Parent = revealOverlay

	local revGrid = Instance.new("UIGridLayout")
	revGrid.CellSize = UDim2.fromOffset(132, 162)
	revGrid.CellPadding = UDim2.fromOffset(10, 10)
	revGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
	revGrid.SortOrder = Enum.SortOrder.LayoutOrder
	revGrid.Parent = revGridWrap

	local revOkBtn = Instance.new("TextButton")
	revOkBtn.Size = UDim2.fromOffset(186, 48)
	revOkBtn.AnchorPoint = Vector2.new(0.5, 1)
	revOkBtn.Position = UDim2.new(0.5, 0, 1, -18)
	revOkBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	revOkBtn.Text = ""
	revOkBtn.ClipsDescendants = true
	revOkBtn.ZIndex = 23
	revOkBtn.Parent = revealOverlay
	corner(revOkBtn, 8)
	borderStroke(revOkBtn, Color3.fromRGB(10, 12, 18), 3.4)
	setGradient(revOkBtn, Color3.fromRGB(118, 252, 72), Color3.fromRGB(42, 188, 46))
	addStudOverlay(revOkBtn, 16, 0.78, 8)

	local revOkLbl = Instance.new("TextLabel")
	revOkLbl.Size = UDim2.fromScale(1, 1)
	revOkLbl.BackgroundTransparency = 1
	revOkLbl.FontFace = Constants.GAME_FONT
	revOkLbl.Text = "AWESOME!"
	revOkLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	revOkLbl.TextScaled = true
	revOkLbl.ZIndex = 24
	revOkLbl.Parent = revOkBtn
	textOutline(revOkLbl, 2.8)
	revOkBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClick()
		revealOverlay.Visible = false
	end)

	-- ============================================================
	-- STATE & VIEW MANAGEMENT
	-- ============================================================
	local currentMode: "Shop" | "Podium" = "Shop"
	local lastProfile: any = nil
	local selectedLeaderId: string? = nil

	local function setMode(mode: "Shop" | "Podium")
		currentMode = mode
		shopPage.Visible = (mode == "Shop")
		podiumPage.Visible = (mode == "Podium")
		hdrTitle.Text = if mode == "Shop" then "Leader Shop" else "My Leaders"
		if mode == "Shop" then
			setGradient(cartsTabBtn, Color3.fromRGB(255, 224, 62), Color3.fromRGB(238, 146, 22))
			setGradient(podiumTabBtn, Color3.fromRGB(122, 82, 168), Color3.fromRGB(78, 46, 118))
		else
			setGradient(cartsTabBtn, Color3.fromRGB(122, 82, 168), Color3.fromRGB(78, 46, 118))
			setGradient(podiumTabBtn, Color3.fromRGB(255, 224, 62), Color3.fromRGB(238, 146, 22))
		end
	end
	cartsTabBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClick()
		setMode("Shop")
	end)
	podiumTabBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClick()
		setMode("Podium")
	end)
	setMode("Shop")

	local function refreshInspector()
		if not lastProfile or not selectedLeaderId then
			inspName.Text = "Select a Leader"
			inspSub.Text = "Upgrade Only • No Traits"
			inspImg.Image = ""
			inspBuffLbl.Text = "Equip a Leader on your Rear Podium\nto activate huge global plot buffs!"
			inspEquipBtn.Visible = false
			inspUpgradeBtn.Visible = false
			return
		end
		local def = Leaders.ById[selectedLeaderId]
		local owned = if lastProfile.OwnedLeaders then lastProfile.OwnedLeaders[selectedLeaderId] else nil
		if not def or not owned then
			selectedLeaderId = nil
			refreshInspector()
			return
		end

		local lvl = owned.Level or 1
		local isEq = (lastProfile.EquippedLeaderId == selectedLeaderId)
		local isMax = (lvl >= Leaders.MAX_LEVEL)
		local gems = lastProfile.Gems or 0

		inspName.Text = string.format("%s (Lv.%d)", def.Name, lvl)
		inspName.TextColor3 = Units.RarityColors[def.Rarity] or Color3.fromRGB(255, 255, 255)
		inspSub.Text = string.format("%s • Owned x%d • No Traits", def.Rarity, owned.Count or 1)
		inspImg.Image = def.Icon

		if isMax then
			inspBuffLbl.Text = string.format("ACTIVE BUFFS (MAX Lv.%d):\n%s", lvl, Leaders.FormatBuffSummary(def.Id, lvl))
		else
			inspBuffLbl.Text = string.format(
				"Lv.%d: %s\nNext Lv.%d: %s",
				lvl, Leaders.FormatBuffSummary(def.Id, lvl),
				lvl + 1, Leaders.FormatBuffSummary(def.Id, lvl + 1)
			)
		end

		inspEquipBtn.Visible = true
		if isEq then
			inspEquipLbl.Text = "UNEQUIP FROM PODIUM"
			setGradient(inspEquipBtn, Color3.fromRGB(248, 114, 92), Color3.fromRGB(186, 46, 46))
		else
			inspEquipLbl.Text = "EQUIP ON PODIUM"
			setGradient(inspEquipBtn, Color3.fromRGB(72, 214, 255), Color3.fromRGB(26, 122, 232))
		end

		inspUpgradeBtn.Visible = true
		if isMax then
			inspUpgradeLbl.Text = "MAX LEVEL"
			setGradient(inspUpgradeBtn, Color3.fromRGB(156, 164, 178), Color3.fromRGB(102, 110, 124))
		else
			local cost = Leaders.GetUpgradeGemCost(def.Id, lvl)
			inspUpgradeLbl.Text = "UPGRADE (" .. Constants.FormatNumber(cost) .. " Gems)"
			if gems >= cost then
				setGradient(inspUpgradeBtn, Color3.fromRGB(118, 252, 72), Color3.fromRGB(42, 188, 46))
			else
				setGradient(inspUpgradeBtn, Color3.fromRGB(156, 164, 178), Color3.fromRGB(102, 110, 124))
			end
		end
	end

	inspEquipBtn.MouseButton1Click:Connect(function()
		if not selectedLeaderId or not lastProfile then return end
		SoundController.PlayClick()
		if lastProfile.EquippedLeaderId == selectedLeaderId then
			params.OnAction("EquipLeader", "")
		else
			params.OnAction("EquipLeader", selectedLeaderId)
		end
	end)
	inspUpgradeBtn.MouseButton1Click:Connect(function()
		if not selectedLeaderId then return end
		SoundController.PlayClick()
		params.OnAction("UpgradeLeader", selectedLeaderId)
	end)

	local lastOwnedKey = "__INIT__"

	local function updateState(profile: any)
		lastProfile = profile
		local gems = profile.Gems or 0
		gemsBalLbl.Text = Constants.FormatNumber(gems)

		-- Refresh Cart button affordability colors (Green when affordable, Grey when short!)
		for _, cref in ipairs(cartBuyRefs) do
			local function styleBtn(btn: TextButton, mult: number)
				if gems >= cref.Cart.GemCost * mult then
					setGradient(btn, Color3.fromRGB(122, 252, 62), Color3.fromRGB(46, 198, 42))
				else
					setGradient(btn, Color3.fromRGB(152, 160, 174), Color3.fromRGB(98, 106, 120))
				end
			end
			styleBtn(cref.Buy1Btn, 1)
			styleBtn(cref.Buy5Btn, 5)
			styleBtn(cref.Buy10Btn, 10)
		end

		-- Rebuild My Leaders grid when OwnedLeaders or EquippedLeaderId changes
		local ownedMap = profile.OwnedLeaders or {}
		local eqId = profile.EquippedLeaderId or ""
		local keyParts = { "EQ:" .. eqId }
		local ownedList: { { Def: Leaders.LeaderDef, Level: number, Count: number } } = {}
		for _, def in ipairs(Leaders.List) do
			local entry = ownedMap[def.Id]
			if entry then
				table.insert(ownedList, { Def = def, Level = entry.Level or 1, Count = entry.Count or 1 })
				table.insert(keyParts, def.Id .. ":" .. tostring(entry.Level) .. ":" .. tostring(entry.Count))
			end
		end

		local curKey = table.concat(keyParts, ",")
		if curKey ~= lastOwnedKey then
			lastOwnedKey = curKey
			for _, ch in ipairs(ownedScroll:GetChildren()) do
				if ch:IsA("GuiObject") then ch:Destroy() end
			end
			emptyOwnedLbl.Visible = (#ownedList == 0)

			-- Sort strongest / equipped first
			table.sort(ownedList, function(a, b)
				if a.Def.Id == eqId then return true end
				if b.Def.Id == eqId then return false end
				local ra = Units.RarityRank[a.Def.Rarity] or 1
				local rb = Units.RarityRank[b.Def.Rarity] or 1
				if ra ~= rb then return ra > rb end
				return a.Def.UpgradeBaseGems > b.Def.UpgradeBaseGems
			end)

			for idx, item in ipairs(ownedList) do
				local pal = Units.RarityCardPalettes[item.Def.Rarity] or Units.RarityCardPalettes.Rare
				local isEq = (item.Def.Id == eqId)
				local tile = Instance.new("TextButton")
				tile.LayoutOrder = idx
				tile.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				tile.Text = ""
				tile.ClipsDescendants = true
				tile.ZIndex = 9
				tile.Parent = ownedScroll
				corner(tile, 8)
				borderStroke(tile, if isEq then Color3.fromRGB(98, 255, 118) else Color3.fromRGB(10, 12, 18), if isEq then 3.6 else 2.6)
				setGradient(tile, pal.Top, pal.Bottom)
				addStudOverlay(tile, 16, 0.80, 8)

				local nm = Instance.new("TextLabel")
				nm.Size = UDim2.new(1, -6, 0, 22); nm.Position = UDim2.fromOffset(3, 2)
				nm.BackgroundTransparency = 1; nm.FontFace = Constants.GAME_FONT; nm.Text = item.Def.Name
				nm.TextColor3 = Color3.fromRGB(255, 255, 255); nm.TextScaled = true; nm.ZIndex = 11; nm.Parent = tile
				textOutline(nm, 2.2)

				local img = Instance.new("ImageLabel")
				img.Size = UDim2.new(1, -12, 0, 72); img.Position = UDim2.fromOffset(6, 24)
				img.BackgroundTransparency = 1; img.Image = item.Def.Icon; img.ScaleType = Enum.ScaleType.Fit
				img.ZIndex = 10; img.Parent = tile

				local lv = Instance.new("TextLabel")
				lv.Size = UDim2.new(1, -6, 0, 18); lv.Position = UDim2.new(0, 3, 1, -36)
				lv.BackgroundTransparency = 1; lv.FontFace = Constants.GAME_FONT
				lv.Text = "Lv." .. tostring(item.Level) .. "  •  " .. Leaders.FormatShortTag(item.Def.Id)
				lv.TextColor3 = Color3.fromRGB(255, 238, 108); lv.TextScaled = true; lv.ZIndex = 11; lv.Parent = tile
				textOutline(lv, 2.0)

				local st = Instance.new("TextLabel")
				st.Size = UDim2.new(1, -6, 0, 18); st.Position = UDim2.new(0, 3, 1, -19)
				st.BackgroundTransparency = 1; st.FontFace = Constants.GAME_FONT
				st.Text = if isEq then "★ ON PODIUM" else ("x" .. tostring(item.Count))
				st.TextColor3 = if isEq then Color3.fromRGB(118, 255, 112) else Color3.fromRGB(240, 246, 255)
				st.TextScaled = true; st.ZIndex = 11; st.Parent = tile
				textOutline(st, 2.0)

				tile.MouseButton1Click:Connect(function()
					SoundController.PlayClick()
					selectedLeaderId = item.Def.Id
					refreshInspector()
				end)
			end

			if not selectedLeaderId or not ownedMap[selectedLeaderId] then
				selectedLeaderId = if eqId ~= "" and ownedMap[eqId] then eqId elseif #ownedList > 0 then ownedList[1].Def.Id else nil
			end
		end
		refreshInspector()
	end

	local function showRollReveal(cartId: string, results: { { LeaderId: string, IsNew: boolean, Level: number } })
		for _, ch in ipairs(revGridWrap:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end
		local cart = Leaders.CartById[cartId]
		revTitle.Text = if #results == 1
			then (if cart then cart.Name .. " Opened!" else "Leader Unlocked!")
			else string.format("Opened %dx %s!", #results, if cart then cart.Name else "Leader Cart")

		local bestRank = 1
		for idx, res in ipairs(results) do
			local def = Leaders.ById[res.LeaderId]
			if def then
				local rk = Units.RarityRank[def.Rarity] or 1
				if rk > bestRank then bestRank = rk end
				local pal = Units.RarityCardPalettes[def.Rarity] or Units.RarityCardPalettes.Rare

				local c = Instance.new("Frame")
				c.LayoutOrder = idx
				c.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				c.ClipsDescendants = true
				c.ZIndex = 23
				c.Parent = revGridWrap
				corner(c, 8)
				borderStroke(c, if def.IsBest then Color3.fromRGB(255, 232, 72) else Color3.fromRGB(10, 12, 18), if def.IsBest then 3.6 else 2.8)
				setGradient(c, pal.Top, pal.Bottom)
				addStudOverlay(c, 16, 0.80, 8)

				local nm = Instance.new("TextLabel")
				nm.Size = UDim2.new(1, -8, 0, 24); nm.Position = UDim2.fromOffset(4, 4)
				nm.BackgroundTransparency = 1; nm.FontFace = Constants.GAME_FONT; nm.Text = def.Name
				nm.TextColor3 = Color3.fromRGB(255, 255, 255); nm.TextScaled = true; nm.ZIndex = 25; nm.Parent = c
				textOutline(nm, 2.4)

				local im = Instance.new("ImageLabel")
				im.Size = UDim2.new(1, -14, 0, 82); im.Position = UDim2.fromOffset(7, 28)
				im.BackgroundTransparency = 1; im.Image = def.Icon; im.ScaleType = Enum.ScaleType.Fit
				im.ZIndex = 24; im.Parent = c

				local bf = Instance.new("TextLabel")
				bf.Size = UDim2.new(1, -8, 0, 22); bf.Position = UDim2.new(0, 4, 1, -46)
				bf.BackgroundTransparency = 1; bf.FontFace = Constants.GAME_FONT; bf.Text = Leaders.FormatShortTag(def.Id)
				bf.TextColor3 = Color3.fromRGB(255, 238, 108); bf.TextScaled = true; bf.ZIndex = 25; bf.Parent = c
				textOutline(bf, 2.2)

				local tg = Instance.new("TextLabel")
				tg.Size = UDim2.new(1, -8, 0, 20); tg.Position = UDim2.new(0, 4, 1, -22)
				tg.BackgroundTransparency = 1; tg.FontFace = Constants.GAME_FONT
				tg.Text = if res.IsNew then "★ NEW LEADER!" else def.Rarity
				tg.TextColor3 = if res.IsNew then Color3.fromRGB(122, 255, 118) else (Units.RarityColors[def.Rarity] or Color3.fromRGB(255, 255, 255))
				tg.TextScaled = true; tg.ZIndex = 25; tg.Parent = c
				textOutline(tg, 2.2)
			end
		end

		revealOverlay.Visible = true
		SoundController.PlayGachaReveal(if bestRank >= 5 then "Legendary" elseif bestRank == 4 then "Epic" else "Rare")
	end

	return {
		Modal = modal,
		SetMode = setMode,
		UpdateState = updateState,
		ShowRollReveal = showRollReveal,
	}
end

return LeaderShopUI
