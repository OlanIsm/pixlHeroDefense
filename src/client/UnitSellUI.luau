--!strict

-- Translucent Classic-Stud Unit Sell Shop Modal (Matches Index / Alchemy / Weapon Shop Style!)
--  * Golden-Yellow Stud Header matching the "Sell" Area tile!
--  * Lists Backpack Heroes ONLY (Deployed Battle troops are protected from accidental selling!)
--  * Multi-select individual cards OR one-click Quick-Select Common / Uncommon / Rare (safely skips Rare+ Traits!)
--  * Refunds 65% of total invested Buy + Upgrade Coins with live Gold preview!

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
	modal.Size = UDim2.fromOffset(760, 520)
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
	hTitle.Size = UDim2.fromOffset(290, 40)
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
	coinPill.Size = UDim2.fromOffset(172, 40)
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
	-- BACKPACK HERO SELECTION GRID
	-- ============================================================
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -24, 1, -150)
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

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(132, 142)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.Parent = scroll

	local emptyLbl = Instance.new("TextLabel")
	emptyLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	emptyLbl.Size = UDim2.new(0.85, 0, 0, 68)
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
	-- BOTTOM BULK-SELECT & SELL ACTION BAR
	-- ============================================================
	local bottomBar = Instance.new("Frame")
	bottomBar.Size = UDim2.new(1, -24, 0, 66)
	bottomBar.Position = UDim2.new(0, 12, 1, -74)
	bottomBar.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	bottomBar.BackgroundTransparency = 0.25
	bottomBar.ZIndex = 8
	bottomBar.Parent = modal
	corner(bottomBar, 12)
	stroke(bottomBar, Color3.fromRGB(78, 86, 112), 2.5)

	local quickWrap = Instance.new("Frame")
	quickWrap.Size = UDim2.new(0.56, 0, 1, -12)
	quickWrap.Position = UDim2.new(0, 10, 0, 6)
	quickWrap.BackgroundTransparency = 1
	quickWrap.ZIndex = 9
	quickWrap.Parent = bottomBar

	local ql = Instance.new("UIListLayout")
	ql.FillDirection = Enum.FillDirection.Horizontal
	ql.VerticalAlignment = Enum.VerticalAlignment.Center
	ql.Padding = UDim.new(0, 8)
	ql.Parent = quickWrap

	local function makeQuickBtn(text: string, topCol: Color3, botCol: Color3, order: number): TextButton
		local b = Instance.new("TextButton")
		b.LayoutOrder = order
		b.Size = UDim2.fromOffset(90, 44)
		b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		b.FontFace = Constants.GAME_FONT
		b.Text = text
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.TextScaled = true
		b.ClipsDescendants = true
		b.ZIndex = 10
		b.Parent = quickWrap
		corner(b, 9)
		stroke(b, Color3.fromRGB(14, 16, 24), 2.5)
		setGradient(b, topCol, botCol)
		addStudOverlay(b, 14, 0.80, 9)
		textOutline(b, 2.0)
		return b
	end

	local selCommonBtn = makeQuickBtn("Common", Color3.fromRGB(178, 186, 200), Color3.fromRGB(116, 124, 142), 1)
	local selUncommonBtn = makeQuickBtn("Uncommon", Color3.fromRGB(92, 232, 110), Color3.fromRGB(36, 168, 52), 2)
	local selRareBtn = makeQuickBtn("Rare", Color3.fromRGB(78, 178, 255), Color3.fromRGB(34, 108, 214), 3)
	local clearBtn = makeQuickBtn("Clear", Color3.fromRGB(238, 92, 92), Color3.fromRGB(174, 38, 44), 4)

	local sellBtn = Instance.new("TextButton")
	sellBtn.AnchorPoint = Vector2.new(1, 0.5)
	sellBtn.Size = UDim2.fromOffset(290, 50)
	sellBtn.Position = UDim2.new(1, -10, 0.5, 0)
	sellBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sellBtn.Text = ""
	sellBtn.AutoButtonColor = true
	sellBtn.ClipsDescendants = true
	sellBtn.ZIndex = 10
	sellBtn.Parent = bottomBar
	corner(sellBtn, 11)
	stroke(sellBtn, Color3.fromRGB(16, 20, 28), 3.2)
	setGradient(sellBtn, Color3.fromRGB(128, 134, 152), Color3.fromRGB(82, 88, 104))
	addStudOverlay(sellBtn, 16, 0.78, 11)

	local sellScale = Instance.new("UIScale")
	sellScale.Scale = 1
	sellScale.Parent = sellBtn

	local sellLbl = Instance.new("TextLabel")
	sellLbl.Size = UDim2.new(1, -12, 1, -6)
	sellLbl.Position = UDim2.fromOffset(6, 3)
	sellLbl.BackgroundTransparency = 1
	sellLbl.FontFace = Constants.GAME_FONT
	sellLbl.Text = "SELECT HEROES TO SELL"
	sellLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	sellLbl.TextScaled = true
	sellLbl.ZIndex = 11
	sellLbl.Parent = sellBtn
	textOutline(sellLbl, 2.4)

	-- ============================================================
	-- LIVE STATE & MULTI-SELECT LOGIC
	-- ============================================================
	local lastProfile: any = nil
	local selectedIds: { [string]: boolean } = {}
	local cardMeta: { [string]: { Stroke: UIStroke, Check: Frame, BaseCol: Color3, Price: number } } = {}
	local lastRenderKey = "__INIT__"

	local function refreshSummary()
		local count = 0
		local totalGold = 0
		for id, isSel in pairs(selectedIds) do
			local meta = cardMeta[id]
			if isSel and meta then
				count += 1
				totalGold += meta.Price
				meta.Stroke.Color = Color3.fromRGB(255, 232, 72)
				meta.Stroke.Thickness = 4.0
				meta.Check.Visible = true
			elseif meta then
				meta.Stroke.Color = meta.BaseCol
				meta.Stroke.Thickness = 2.6
				meta.Check.Visible = false
			end
		end
		if count > 0 then
			sellLbl.Text = string.format("SELL %d  (+$%s)", count, Constants.FormatNumber(totalGold))
			setGradient(sellBtn, Color3.fromRGB(98, 242, 110), Color3.fromRGB(36, 178, 52))
		else
			sellLbl.Text = "SELECT HEROES TO SELL"
			setGradient(sellBtn, Color3.fromRGB(128, 134, 152), Color3.fromRGB(82, 88, 104))
		end
	end

	local function selectByRarity(targetRarity: string)
		if not lastProfile then return end
		SoundController.PlayClick()
		for _, inst in ipairs(lastProfile.InventoryUnits or {}) do
			local u = Units.ById[inst.UnitId]
			if u and u.Rarity == targetRarity then
				-- Protect heroes with Legendary / Mythic / Secret traits (like All for One!) from bulk-select!
				local tDef = Traits.Get(inst.TraitId)
				local protectedTrait = tDef ~= nil and (tDef.Tier == "Legendary" or tDef.Tier == "Mythic" or tDef.Tier == "Secret")
				if not protectedTrait and cardMeta[inst.InstanceId] then
					selectedIds[inst.InstanceId] = true
				end
			end
		end
		refreshSummary()
	end

	selCommonBtn.MouseButton1Click:Connect(function() selectByRarity("Common") end)
	selUncommonBtn.MouseButton1Click:Connect(function() selectByRarity("Uncommon") end)
	selRareBtn.MouseButton1Click:Connect(function() selectByRarity("Rare") end)
	clearBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		table.clear(selectedIds)
		refreshSummary()
	end)

	sellBtn.MouseButton1Click:Connect(function()
		local toSell = {}
		for id, isSel in pairs(selectedIds) do
			if isSel and cardMeta[id] then
				table.insert(toSell, id)
			end
		end
		if #toSell == 0 then
			SoundController.PlayError()
			return
		end
		SoundController.PlayBuyMoney()
		TweenService:Create(sellScale, TweenInfo.new(0.08), { Scale = 0.93 }):Play()
		task.delay(0.08, function()
			TweenService:Create(sellScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		end)
		table.clear(selectedIds)
		refreshSummary()
		opts.OnAction("SellUnits", toSell)
	end)

	modal:GetPropertyChangedSignal("Visible"):Connect(function()
		if not modal.Visible then
			table.clear(selectedIds)
			refreshSummary()
		end
	end)

	local function render(profile: any)
		if not profile then return end
		lastProfile = profile
		coinLbl.Text = "$" .. Constants.FormatNumber(profile.Coins or 0)

		local inv = profile.InventoryUnits or {}
		local keyParts = {}
		for _, inst in ipairs(inv) do
			table.insert(keyParts, string.format("%s:%s:%d:%s", inst.InstanceId, inst.UnitId, inst.Level or 1, tostring(inst.TraitId or "")))
		end
		local newKey = table.concat(keyParts, "|")
		if newKey == lastRenderKey then
			refreshSummary()
			return
		end
		lastRenderKey = newKey

		for _, ch in ipairs(scroll:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end
		table.clear(cardMeta)

		-- Sort lowest rarity first so Common/Uncommon dupes are right at the top ready to sell!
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

		-- Prune any previously selected IDs that no longer exist
		local validSet: { [string]: boolean } = {}
		for _, inst in ipairs(sorted) do
			validSet[inst.InstanceId] = true
		end
		for id in pairs(selectedIds) do
			if not validSet[id] then selectedIds[id] = nil end
		end

		for idx, inst in ipairs(sorted) do
			local u = Units.ById[inst.UnitId]
			local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
			local rarCol = Units.RarityColors[u.Rarity] or Color3.fromRGB(200, 210, 224)
			local sellPrice = UnitSellUI.ComputeSellPrice(inst.UnitId, inst.Level or 1)
			local tDef = Traits.Get(inst.TraitId)

			local card = Instance.new("TextButton")
			card.LayoutOrder = idx
			card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			card.Text = ""
			card.ClipsDescendants = true
			card.ZIndex = 9
			card.Parent = scroll
			corner(card, 11)
			setGradient(card, pal.Top, pal.Bottom)
			addStudOverlay(card, 14, 0.82, 11)
			local cStroke = stroke(card, rarCol, 2.6)

			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(1, -16, 0, 74)
			img.Position = UDim2.new(0, 8, 0, 20)
			img.BackgroundTransparency = 1
			img.Image = u.Icon
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = 10
			img.Parent = card

			local topLbl = Instance.new("TextLabel")
			topLbl.Size = UDim2.new(1, -10, 0, 18)
			topLbl.Position = UDim2.new(0, 5, 0, 2)
			topLbl.BackgroundTransparency = 1
			topLbl.FontFace = Constants.GAME_FONT
			topLbl.Text = if tDef then string.format("Lv.%d [%s]", inst.Level or 1, tDef.Name) else ("Lv." .. tostring(inst.Level or 1))
			topLbl.TextColor3 = if tDef then tDef.Color else Color3.fromRGB(255, 236, 118)
			topLbl.TextScaled = true
			topLbl.ZIndex = 11
			topLbl.Parent = card
			textOutline(topLbl, 1.8)

			local nmLbl = Instance.new("TextLabel")
			nmLbl.Size = UDim2.new(1, -8, 0, 18)
			nmLbl.Position = UDim2.new(0, 4, 1, -40)
			nmLbl.BackgroundTransparency = 1
			nmLbl.FontFace = Constants.GAME_FONT
			nmLbl.Text = u.Name
			nmLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			nmLbl.TextScaled = true
			nmLbl.ZIndex = 11
			nmLbl.Parent = card
			textOutline(nmLbl, 1.8)

			local priceLbl = Instance.new("TextLabel")
			priceLbl.Size = UDim2.new(1, -8, 0, 20)
			priceLbl.Position = UDim2.new(0, 4, 1, -22)
			priceLbl.BackgroundTransparency = 1
			priceLbl.FontFace = Constants.GAME_FONT
			priceLbl.Text = "+$" .. Constants.FormatNumber(sellPrice)
			priceLbl.TextColor3 = Color3.fromRGB(132, 255, 138)
			priceLbl.TextScaled = true
			priceLbl.ZIndex = 11
			priceLbl.Parent = card
			textOutline(priceLbl, 2.0)

			-- Bright Gold Checkmark Badge when selected!
			local check = Instance.new("Frame")
			check.AnchorPoint = Vector2.new(1, 0)
			check.Size = UDim2.fromOffset(26, 26)
			check.Position = UDim2.new(1, -4, 0, 4)
			check.BackgroundColor3 = Color3.fromRGB(255, 218, 48)
			check.Visible = false
			check.ZIndex = 13
			check.Parent = card
			corner(check, 13)
			stroke(check, Color3.fromRGB(14, 18, 24), 2.4)
			local ckLbl = Instance.new("TextLabel")
			ckLbl.Size = UDim2.fromScale(1, 1)
			ckLbl.BackgroundTransparency = 1
			ckLbl.FontFace = Constants.GAME_FONT
			ckLbl.Text = "OK"
			ckLbl.TextColor3 = Color3.fromRGB(16, 22, 16)
			ckLbl.TextScaled = true
			ckLbl.ZIndex = 14
			ckLbl.Parent = check

			cardMeta[inst.InstanceId] = {
				Stroke = cStroke,
				Check = check,
				BaseCol = rarCol,
				Price = sellPrice,
			}

			card.MouseButton1Click:Connect(function()
				SoundController.PlayClick()
				selectedIds[inst.InstanceId] = not selectedIds[inst.InstanceId]
				refreshSummary()
			end)
		end

		refreshSummary()
	end

	return {
		Modal = modal,
		Render = render,
	}
end

return UnitSellUI
