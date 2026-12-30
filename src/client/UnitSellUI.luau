--!strict

-- Translucent Classic-Stud Unit Sell Shop Modal (EXACTLY Matching Sketch 3!)
--  * Vertical list of horizontal Hero Row Cards -> Hero Portrait + Info + Direct "Sell" Button on the RIGHT!
--  * Bottom bar has "Sell All" button on the bottom-right!
--  * Clicking "Sell All" opens a clean Confirmation Popup:
--    "Are you sure you want to sell all of the units? You will get $[amount]" -> CANCEL / YES, SELL ALL!

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Traits = require(Shared:WaitForChild("Traits"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local UnitSellUI = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local COIN_STACK_ICON = "rbxassetid://17368061789"
local COIN_ICON = "rbxassetid://17368060122"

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

-- Exact Sell Value matching server formula (65% of buy price + invested upgrade levels!)
function UnitSellUI.ComputeSellPrice(unitId: string, level: number): number
	local invested = Units.GetBuyPrice(unitId, 1)
	local lvl = math.max(1, math.floor(level or 1))
	for l = 1, lvl - 1 do
		invested += Units.GetUpgradeCost(unitId, l)
	end
	return math.max(10, math.floor(invested * Constants.SELL_REFUND_RATIO))
end

function UnitSellUI.Build(opts: {
	Parent: Instance,
	OnAction: (action: string, arg1: any?, arg2: any?) -> (),
	OnClose: () -> (),
})
	local modal = Instance.new("Frame")
	modal.Name = "UnitSellModal"
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Size = UDim2.fromOffset(660, 520)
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
	-- HEADER BAR (Golden-Yellow Classic Stud Header!)
	-- ============================================================
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 60)
	header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	header.BorderSizePixel = 0
	header.ClipsDescendants = true
	header.ZIndex = 7
	header.Parent = modal
	corner(header, 14)
	setGradient(header, Color3.fromRGB(255, 222, 62), Color3.fromRGB(224, 134, 22))
	addStudOverlay(header, 18, 0.78, 14)

	local hDiv = Instance.new("Frame")
	hDiv.Size = UDim2.new(1, 0, 0, 4)
	hDiv.Position = UDim2.new(0, 0, 1, -4)
	hDiv.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
	hDiv.BorderSizePixel = 0
	hDiv.ZIndex = 8
	hDiv.Parent = header

	local hIcon = Instance.new("ImageLabel")
	hIcon.Size = UDim2.fromOffset(44, 44)
	hIcon.Position = UDim2.new(0, 14, 0.5, -22)
	hIcon.BackgroundTransparency = 1
	hIcon.Image = COIN_STACK_ICON
	hIcon.ScaleType = Enum.ScaleType.Fit
	hIcon.ZIndex = 9
	hIcon.Parent = header

	local hTitle = Instance.new("TextLabel")
	hTitle.Size = UDim2.fromOffset(240, 40)
	hTitle.Position = UDim2.new(0, 66, 0.5, -20)
	hTitle.BackgroundTransparency = 1
	hTitle.FontFace = Constants.GAME_FONT
	hTitle.Text = "Sell Heroes"
	hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	hTitle.TextXAlignment = Enum.TextXAlignment.Left
	hTitle.TextScaled = true
	hTitle.ZIndex = 9
	hTitle.Parent = header
	textOutline(hTitle, 3.0)

	local coinPill = Instance.new("Frame")
	coinPill.AnchorPoint = Vector2.new(1, 0.5)
	coinPill.Size = UDim2.fromOffset(162, 40)
	coinPill.Position = UDim2.new(1, -64, 0.5, -1)
	coinPill.BackgroundColor3 = Color3.fromRGB(26, 20, 14)
	coinPill.BackgroundTransparency = 0.22
	coinPill.ZIndex = 9
	coinPill.Parent = header
	corner(coinPill, 10)
	stroke(coinPill, Color3.fromRGB(255, 232, 92), 2.5)

	local cIco = Instance.new("ImageLabel")
	cIco.Size = UDim2.fromOffset(30, 30)
	cIco.Position = UDim2.new(0, 8, 0.5, -15)
	cIco.BackgroundTransparency = 1
	cIco.Image = COIN_ICON
	cIco.ScaleType = Enum.ScaleType.Fit
	cIco.ZIndex = 10
	cIco.Parent = coinPill

	local coinLbl = Instance.new("TextLabel")
	coinLbl.Size = UDim2.new(1, -46, 1, -4)
	coinLbl.Position = UDim2.new(0, 42, 0, 2)
	coinLbl.BackgroundTransparency = 1
	coinLbl.FontFace = Constants.GAME_FONT
	coinLbl.Text = "$0"
	coinLbl.TextColor3 = Color3.fromRGB(255, 232, 92)
	coinLbl.TextXAlignment = Enum.TextXAlignment.Left
	coinLbl.TextScaled = true
	coinLbl.ZIndex = 10
	coinLbl.Parent = coinPill
	textOutline(coinLbl, 2.2)

	local closeBtn = Instance.new("TextButton")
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
	closeBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		opts.OnClose()
	end)

	-- ============================================================
	-- VERTICAL LIST OF HORIZONTAL HERO ROW CARDS (Direct "Sell" button on RIGHT!)
	-- ============================================================
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -24, 1, -148)
	scroll.Position = UDim2.new(0, 12, 0, 68)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Color3.fromRGB(255, 212, 62)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.Active = true
	scroll.ZIndex = 7
	scroll.Parent = modal

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 10)
	listLayout.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.Parent = scroll

	local emptyLbl = Instance.new("TextLabel")
	emptyLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	emptyLbl.Size = UDim2.new(0.84, 0, 0, 74)
	emptyLbl.Position = UDim2.fromScale(0.5, 0.45)
	emptyLbl.BackgroundTransparency = 1
	emptyLbl.FontFace = Constants.GAME_FONT
	emptyLbl.Text = "Your Backpack is empty!\n(Deployed Battle heroes are safe and won't appear here.)"
	emptyLbl.TextColor3 = Color3.fromRGB(204, 214, 238)
	emptyLbl.TextWrapped = true
	emptyLbl.TextScaled = true
	emptyLbl.Visible = false
	emptyLbl.ZIndex = 9
	emptyLbl.Parent = modal
	textOutline(emptyLbl, 2.2)

	-- ============================================================
	-- BOTTOM BAR WITH "Sell All" BUTTON ON BOTTOM-RIGHT (EXACTLY SKETCH 3!)
	-- ============================================================
	local bottomBar = Instance.new("Frame")
	bottomBar.Size = UDim2.new(1, -24, 0, 64)
	bottomBar.Position = UDim2.new(0, 12, 1, -72)
	bottomBar.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	bottomBar.BackgroundTransparency = 0.24
	bottomBar.ZIndex = 8
	bottomBar.Parent = modal
	corner(bottomBar, 12)
	stroke(bottomBar, Color3.fromRGB(78, 86, 112), 2.5)

	local summaryLbl = Instance.new("TextLabel")
	summaryLbl.Size = UDim2.new(1, -230, 1, -12)
	summaryLbl.Position = UDim2.new(0, 14, 0, 6)
	summaryLbl.BackgroundTransparency = 1
	summaryLbl.FontFace = Constants.GAME_FONT
	summaryLbl.Text = "0 Backpack Heroes"
	summaryLbl.TextColor3 = Color3.fromRGB(224, 232, 250)
	summaryLbl.TextXAlignment = Enum.TextXAlignment.Left
	summaryLbl.TextScaled = true
	summaryLbl.ZIndex = 9
	summaryLbl.Parent = bottomBar
	textOutline(summaryLbl, 2.0)

	local sellAllBtn = Instance.new("TextButton")
	sellAllBtn.AnchorPoint = Vector2.new(1, 0.5)
	sellAllBtn.Size = UDim2.fromOffset(204, 48)
	sellAllBtn.Position = UDim2.new(1, -10, 0.5, 0)
	sellAllBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sellAllBtn.Text = ""
	sellAllBtn.AutoButtonColor = true
	sellAllBtn.ClipsDescendants = true
	sellAllBtn.ZIndex = 10
	sellAllBtn.Parent = bottomBar
	corner(sellAllBtn, 11)
	stroke(sellAllBtn, Color3.fromRGB(16, 20, 28), 3.0)
	setGradient(sellAllBtn, Color3.fromRGB(255, 108, 72), Color3.fromRGB(214, 44, 44))
	addStudOverlay(sellAllBtn, 16, 0.78, 11)

	local sellAllLbl = Instance.new("TextLabel")
	sellAllLbl.Size = UDim2.new(1, -12, 1, -6)
	sellAllLbl.Position = UDim2.fromOffset(6, 3)
	sellAllLbl.BackgroundTransparency = 1
	sellAllLbl.FontFace = Constants.GAME_FONT
	sellAllLbl.Text = "Sell All"
	sellAllLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	sellAllLbl.TextScaled = true
	sellAllLbl.ZIndex = 11
	sellAllLbl.Parent = sellAllBtn
	textOutline(sellAllLbl, 2.4)

	-- ============================================================
	-- SELL ALL CONFIRMATION POPUP OVERLAY!
	-- "Are you sure want to sell all of the units? You will get $[amount]"
	-- ============================================================
	local confirmOverlay = Instance.new("TextButton")
	confirmOverlay.Name = "SellAllConfirmOverlay"
	confirmOverlay.Size = UDim2.fromScale(1, 1)
	confirmOverlay.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
	confirmOverlay.BackgroundTransparency = 0.25
	confirmOverlay.Text = ""
	confirmOverlay.AutoButtonColor = false
	confirmOverlay.Visible = false
	confirmOverlay.ZIndex = 20
	confirmOverlay.Parent = modal
	corner(confirmOverlay, 16)

	local confirmBox = Instance.new("Frame")
	confirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
	confirmBox.Size = UDim2.fromOffset(460, 232)
	confirmBox.Position = UDim2.fromScale(0.5, 0.5)
	confirmBox.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
	confirmBox.BackgroundTransparency = 0.08
	confirmBox.ZIndex = 21
	confirmBox.Parent = confirmOverlay
	corner(confirmBox, 14)
	stroke(confirmBox, Color3.fromRGB(255, 206, 62), 3.6)
	addStudOverlay(confirmBox, 18, 0.86, 14)

	local cScale = Instance.new("UIScale")
	cScale.Scale = 1
	cScale.Parent = confirmBox

	local cTitle = Instance.new("TextLabel")
	cTitle.Size = UDim2.new(1, -24, 0, 34)
	cTitle.Position = UDim2.new(0, 12, 0, 14)
	cTitle.BackgroundTransparency = 1
	cTitle.FontFace = Constants.GAME_FONT
	cTitle.Text = "Confirm Sell All"
	cTitle.TextColor3 = Color3.fromRGB(255, 224, 86)
	cTitle.TextScaled = true
	cTitle.ZIndex = 22
	cTitle.Parent = confirmBox
	textOutline(cTitle, 2.6)

	local cBody = Instance.new("TextLabel")
	cBody.Size = UDim2.new(1, -32, 0, 82)
	cBody.Position = UDim2.new(0, 16, 0, 56)
	cBody.BackgroundTransparency = 1
	cBody.FontFace = Constants.GAME_FONT
	cBody.Text = "Are you sure you want to sell all of the units?\nYou will get $0!"
	cBody.TextColor3 = Color3.fromRGB(255, 255, 255)
	cBody.TextWrapped = true
	cBody.TextScaled = true
	cBody.ZIndex = 22
	cBody.Parent = confirmBox
	textOutline(cBody, 2.2)

	local cancelBtn = Instance.new("TextButton")
	cancelBtn.Size = UDim2.fromOffset(188, 52)
	cancelBtn.Position = UDim2.new(0, 24, 1, -66)
	cancelBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	cancelBtn.FontFace = Constants.GAME_FONT
	cancelBtn.Text = "CANCEL"
	cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	cancelBtn.TextScaled = true
	cancelBtn.ClipsDescendants = true
	cancelBtn.ZIndex = 22
	cancelBtn.Parent = confirmBox
	corner(cancelBtn, 11)
	stroke(cancelBtn, Color3.fromRGB(14, 16, 24), 3.0)
	setGradient(cancelBtn, Color3.fromRGB(146, 154, 174), Color3.fromRGB(94, 102, 122))
	addStudOverlay(cancelBtn, 14, 0.80, 11)
	textOutline(cancelBtn, 2.4)

	local yesSellBtn = Instance.new("TextButton")
	yesSellBtn.AnchorPoint = Vector2.new(1, 0)
	yesSellBtn.Size = UDim2.fromOffset(206, 52)
	yesSellBtn.Position = UDim2.new(1, -24, 1, -66)
	yesSellBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	yesSellBtn.FontFace = Constants.GAME_FONT
	yesSellBtn.Text = "YES, SELL ALL"
	yesSellBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	yesSellBtn.TextScaled = true
	yesSellBtn.ClipsDescendants = true
	yesSellBtn.ZIndex = 22
	yesSellBtn.Parent = confirmBox
	corner(yesSellBtn, 11)
	stroke(yesSellBtn, Color3.fromRGB(14, 16, 24), 3.0)
	setGradient(yesSellBtn, Color3.fromRGB(96, 242, 110), Color3.fromRGB(34, 176, 52))
	addStudOverlay(yesSellBtn, 14, 0.78, 11)
	textOutline(yesSellBtn, 2.4)

	-- ============================================================
	-- LIVE STATE & DIRECT SELL / SELL ALL LOGIC
	-- ============================================================
	local allBackpackIds: { string } = {}
	local allBackpackTotalGold = 0
	local lastRenderKey = "__INIT__"

	local function closeConfirm()
		confirmOverlay.Visible = false
	end

	cancelBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		closeConfirm()
	end)
	confirmOverlay.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		closeConfirm()
	end)

	sellAllBtn.MouseButton1Click:Connect(function()
		if #allBackpackIds == 0 then
			SoundController.PlayError()
			return
		end
		SoundController.PlayModalOpen()
		cBody.Text = string.format(
			"Are you sure you want to sell all of the units?\nYou will get $%s!",
			Constants.FormatNumber(allBackpackTotalGold)
		)
		confirmOverlay.Visible = true
		cScale.Scale = 0.88
		TweenService:Create(cScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end)

	yesSellBtn.MouseButton1Click:Connect(function()
		if #allBackpackIds == 0 then
			closeConfirm()
			return
		end
		local payload = table.clone(allBackpackIds)
		SoundController.PlayBuyMoney()
		closeConfirm()
		opts.OnAction("SellUnits", payload)
	end)

	modal:GetPropertyChangedSignal("Visible"):Connect(function()
		if not modal.Visible then
			confirmOverlay.Visible = false
		end
	end)

	local function render(profile: any)
		if not profile then return end
		coinLbl.Text = "$" .. Constants.FormatNumber(profile.Coins or 0)

		local inv = profile.InventoryUnits or {}
		local keyParts = {}
		for _, inst in ipairs(inv) do
			table.insert(keyParts, string.format("%s:%s:%d:%s", inst.InstanceId, inst.UnitId, inst.Level or 1, tostring(inst.TraitId or "")))
		end
		local newKey = table.concat(keyParts, "|")
		if newKey == lastRenderKey then return end
		lastRenderKey = newKey

		for _, ch in ipairs(scroll:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end
		table.clear(allBackpackIds)
		allBackpackTotalGold = 0

		-- Sort lowest rarity first so Common/Uncommon dupes appear at top!
		local sorted = {}
		for _, inst in ipairs(inv) do
			if Units.ById[inst.UnitId] then
				table.insert(sorted, inst)
			end
		end
		table.sort(sorted, function(a, b)
			local ua = Units.ById[a.UnitId]
			local ub = Units.ById[b.UnitId]
			local ra = if ua then (Units.RarityRank[ua.Rarity] or 1) else 1
			local rb = if ub then (Units.RarityRank[ub.Rarity] or 1) else 1
			if ra ~= rb then return ra < rb end
			return (a.Level or 1) < (b.Level or 1)
		end)

		emptyLbl.Visible = (#sorted == 0)

		for idx, inst in ipairs(sorted) do
			local u = Units.ById[inst.UnitId]
			local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
			local rarCol = Units.RarityColors[u.Rarity] or Color3.fromRGB(200, 210, 224)
			local sellPrice = UnitSellUI.ComputeSellPrice(inst.UnitId, inst.Level or 1)
			local tDef = Traits.Get(inst.TraitId)

			table.insert(allBackpackIds, inst.InstanceId)
			allBackpackTotalGold += sellPrice

			-- Full-Width Horizontal Hero Card Row with direct "Sell" button on RIGHT!
			local row = Instance.new("Frame")
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, 0, 0, 92)
			row.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
			row.BackgroundTransparency = 0.18
			row.ClipsDescendants = true
			row.ZIndex = 8
			row.Parent = scroll
			corner(row, 12)
			stroke(row, rarCol, 2.6)
			addStudOverlay(row, 16, 0.86, 12)

			-- Left Hero Portrait Card
			local pBox = Instance.new("Frame")
			pBox.Size = UDim2.fromOffset(72, 72)
			pBox.Position = UDim2.new(0, 10, 0.5, -36)
			pBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			pBox.ClipsDescendants = true
			pBox.ZIndex = 9
			pBox.Parent = row
			corner(pBox, 10)
			stroke(pBox, rarCol, 2.2)
			setGradient(pBox, pal.Top, pal.Bottom)
			addStudOverlay(pBox, 14, 0.82, 10)

			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(1, -8, 1, -8)
			img.Position = UDim2.fromOffset(4, 4)
			img.BackgroundTransparency = 1
			img.Image = u.Icon
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = 10
			img.Parent = pBox

			-- Center Info: Hero Name + Level + Rarity/Trait + Gold Value!
			local nmLbl = Instance.new("TextLabel")
			nmLbl.Size = UDim2.new(1, -248, 0, 28)
			nmLbl.Position = UDim2.new(0, 92, 0, 10)
			nmLbl.BackgroundTransparency = 1
			nmLbl.FontFace = Constants.GAME_FONT
			nmLbl.Text = string.format("%s  Lv.%d", u.Name, inst.Level or 1)
			nmLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nmLbl.TextXAlignment = Enum.TextXAlignment.Left
			nmLbl.TextScaled = true
			nmLbl.ZIndex = 10
			nmLbl.Parent = row
			textOutline(nmLbl, 2.2)

			local subLbl = Instance.new("TextLabel")
			subLbl.Size = UDim2.new(1, -248, 0, 18)
			subLbl.Position = UDim2.new(0, 92, 0, 38)
			subLbl.BackgroundTransparency = 1
			subLbl.FontFace = Constants.GAME_FONT
			subLbl.Text = if tDef then string.format("%s  -  %s", string.upper(u.Rarity), tDef.Name) else string.upper(u.Rarity)
			subLbl.TextColor3 = if tDef then tDef.Color else rarCol
			subLbl.TextXAlignment = Enum.TextXAlignment.Left
			subLbl.TextScaled = true
			subLbl.ZIndex = 10
			subLbl.Parent = row
			textOutline(subLbl, 1.8)

			local valLbl = Instance.new("TextLabel")
			valLbl.Size = UDim2.new(1, -248, 0, 22)
			valLbl.Position = UDim2.new(0, 92, 0, 60)
			valLbl.BackgroundTransparency = 1
			valLbl.FontFace = Constants.GAME_FONT
			valLbl.Text = "+$" .. Constants.FormatNumber(sellPrice)
			valLbl.TextColor3 = Color3.fromRGB(132, 255, 138)
			valLbl.TextXAlignment = Enum.TextXAlignment.Left
			valLbl.TextScaled = true
			valLbl.ZIndex = 10
			valLbl.Parent = row
			textOutline(valLbl, 2.0)

			-- Right Direct "Sell" Button (EXACTLY SKETCH 3!)
			local sBtn = Instance.new("TextButton")
			sBtn.AnchorPoint = Vector2.new(1, 0.5)
			sBtn.Size = UDim2.fromOffset(136, 48)
			sBtn.Position = UDim2.new(1, -12, 0.5, 0)
			sBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			sBtn.Text = ""
			sBtn.AutoButtonColor = true
			sBtn.ClipsDescendants = true
			sBtn.ZIndex = 10
			sBtn.Parent = row
			corner(sBtn, 10)
			stroke(sBtn, Color3.fromRGB(14, 18, 24), 2.8)
			setGradient(sBtn, Color3.fromRGB(98, 242, 112), Color3.fromRGB(36, 176, 52))
			addStudOverlay(sBtn, 14, 0.78, 10)

			local sLbl = Instance.new("TextLabel")
			sLbl.Size = UDim2.new(1, -10, 1, -6)
			sLbl.Position = UDim2.fromOffset(5, 3)
			sLbl.BackgroundTransparency = 1
			sLbl.FontFace = Constants.GAME_FONT
			sLbl.Text = "Sell"
			sLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			sLbl.TextScaled = true
			sLbl.ZIndex = 11
			sLbl.Parent = sBtn
			textOutline(sLbl, 2.4)

			local instId = inst.InstanceId
			sBtn.MouseButton1Click:Connect(function()
				SoundController.PlayBuyMoney()
				opts.OnAction("SellUnits", { instId })
			end)
		end

		if #allBackpackIds > 0 then
			summaryLbl.Text = string.format("%d Hero%s  (Total: $%s)", #allBackpackIds, if #allBackpackIds > 1 then "es" else "", Constants.FormatNumber(allBackpackTotalGold))
			setGradient(sellAllBtn, Color3.fromRGB(255, 108, 72), Color3.fromRGB(214, 44, 44))
		else
			summaryLbl.Text = "0 Backpack Heroes"
			setGradient(sellAllBtn, Color3.fromRGB(128, 134, 152), Color3.fromRGB(82, 88, 104))
		end
	end

	return {
		Modal = modal,
		Render = render,
	}
end

return UnitSellUI
