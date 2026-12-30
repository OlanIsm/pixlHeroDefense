--!strict

-- Translucent Classic-Stud Weapon Shop Modal (Matches Index / Alchemy / Leader Shop Style!)
--  * Orange-Gold Stud Header matching the "Weapon Shop" Area tile!
--  * 8 Progressive Player Melee Weapons (Fist -> Wood Sword -> ... -> Divine Sunblade)
--  * Shows Rarity Card, DMG / SPD / RNG icons, Price, and BUY / EQUIP / EQUIPPED buttons!

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local WeaponShopUI = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local SWORD_HEADER_ICON = "rbxassetid://17368087730"
local COIN_ICON = "rbxassetid://17368060122"
local STAT_DMG_ICON = "rbxassetid://93040452328562"
local STAT_SPD_ICON = "rbxassetid://93186191093585"
local STAT_RNG_ICON = "rbxassetid://92638767085319"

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

function WeaponShopUI.Build(opts: {
	Parent: Instance,
	OnAction: (action: string, arg1: any?, arg2: any?) -> (),
	OnClose: () -> (),
})
	local modal = Instance.new("Frame")
	modal.Name = "WeaponShopModal"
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
	-- HEADER BAR (Fiery Blacksmith Orange-Gold Stud Header!)
	-- ============================================================
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 60)
	header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	header.BorderSizePixel = 0
	header.ClipsDescendants = true
	header.ZIndex = 7
	header.Parent = modal
	corner(header, 14)
	setGradient(header, Color3.fromRGB(255, 168, 56), Color3.fromRGB(216, 92, 22))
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
	hIcon.Image = SWORD_HEADER_ICON
	hIcon.ScaleType = Enum.ScaleType.Fit
	hIcon.ZIndex = 9
	hIcon.Parent = header

	local hTitle = Instance.new("TextLabel")
	hTitle.Size = UDim2.fromOffset(290, 40)
	hTitle.Position = UDim2.new(0, 66, 0.5, -20)
	hTitle.BackgroundTransparency = 1
	hTitle.FontFace = Constants.GAME_FONT
	hTitle.Text = "Weapon Shop"
	hTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	hTitle.TextXAlignment = Enum.TextXAlignment.Left
	hTitle.TextScaled = true
	hTitle.ZIndex = 9
	hTitle.Parent = header
	textOutline(hTitle, 3.0)

	-- Coin Balance Pill
	local coinPill = Instance.new("Frame")
	coinPill.AnchorPoint = Vector2.new(1, 0.5)
	coinPill.Size = UDim2.fromOffset(172, 40)
	coinPill.Position = UDim2.new(1, -64, 0.5, -1)
	coinPill.BackgroundColor3 = Color3.fromRGB(26, 20, 14)
	coinPill.BackgroundTransparency = 0.22
	coinPill.ZIndex = 9
	coinPill.Parent = header
	corner(coinPill, 10)
	stroke(coinPill, Color3.fromRGB(255, 218, 72), 2.5)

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

	-- Red Stud Close Button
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
	-- WEAPON GRID (2 Columns x 4 Rows, Scrollable!)
	-- ============================================================
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -24, 1, -78)
	scroll.Position = UDim2.new(0, 12, 0, 68)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Color3.fromRGB(255, 186, 68)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.Active = true
	scroll.ZIndex = 7
	scroll.Parent = modal

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(352, 134)
	grid.CellPadding = UDim2.fromOffset(12, 12)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.Parent = scroll

	type CardRef = {
		WeaponId: string,
		Btn: TextButton,
		BtnLbl: TextLabel,
		CardStroke: UIStroke,
	}
	local cardRefs: { CardRef } = {}

	local function addStatMini(parent: Frame, order: number, iconId: string, textVal: string, col: Color3)
		local wrap = Instance.new("Frame")
		wrap.LayoutOrder = order
		wrap.Size = UDim2.new(0, 0, 1, 0)
		wrap.AutomaticSize = Enum.AutomaticSize.X
		wrap.BackgroundTransparency = 1
		wrap.ZIndex = 10
		wrap.Parent = parent

		local wl = Instance.new("UIListLayout")
		wl.FillDirection = Enum.FillDirection.Horizontal
		wl.VerticalAlignment = Enum.VerticalAlignment.Center
		wl.Padding = UDim.new(0, 3)
		wl.Parent = wrap

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(18, 18)
		ico.BackgroundTransparency = 1
		ico.Image = iconId
		ico.ScaleType = Enum.ScaleType.Fit
		ico.LayoutOrder = 1
		ico.ZIndex = 10
		ico.Parent = wrap

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0, 0, 1, 0)
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.BackgroundTransparency = 1
		lbl.FontFace = Constants.GAME_FONT
		lbl.Text = textVal
		lbl.TextColor3 = col
		lbl.TextSize = 16
		lbl.LayoutOrder = 2
		lbl.ZIndex = 10
		lbl.Parent = wrap
		textOutline(lbl, 1.8)
	end

	for idx, wId in ipairs(Constants.WEAPON_ORDER) do
		local w = Constants.WEAPONS[wId]
		if not w then continue end
		local rarCol = Units.RarityColors[w.Rarity] or Color3.fromRGB(200, 210, 224)
		local pal = Units.RarityCardPalettes[w.Rarity] or Units.RarityCardPalettes.Common

		local card = Instance.new("Frame")
		card.LayoutOrder = idx
		card.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
		card.BackgroundTransparency = 0.20
		card.ClipsDescendants = true
		card.ZIndex = 8
		card.Parent = scroll
		corner(card, 12)
		local cStroke = stroke(card, rarCol, 2.8)
		addStudOverlay(card, 16, 0.86, 12)

		-- Left Weapon Icon Emblem Box
		local icoBox = Instance.new("Frame")
		icoBox.Size = UDim2.fromOffset(88, 88)
		icoBox.Position = UDim2.new(0, 10, 0, 10)
		icoBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		icoBox.ClipsDescendants = true
		icoBox.ZIndex = 9
		icoBox.Parent = card
		corner(icoBox, 11)
		stroke(icoBox, rarCol, 2.6)
		setGradient(icoBox, pal.Top, pal.Bottom)
		addStudOverlay(icoBox, 14, 0.80, 11)

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.new(1, -14, 1, -14)
		ico.Position = UDim2.fromOffset(7, 7)
		ico.BackgroundTransparency = 1
		ico.Image = w.Icon
		ico.ImageColor3 = if w.Shape == "Fist" then Color3.fromRGB(255, 255, 255) else w.Accent
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 10
		ico.Parent = icoBox

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -112, 0, 26)
		nameLbl.Position = UDim2.new(0, 106, 0, 8)
		nameLbl.BackgroundTransparency = 1
		nameLbl.FontFace = Constants.GAME_FONT
		nameLbl.Text = w.Name
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextScaled = true
		nameLbl.ZIndex = 10
		nameLbl.Parent = card
		textOutline(nameLbl, 2.2)

		local rarLbl = Instance.new("TextLabel")
		rarLbl.Size = UDim2.new(1, -112, 0, 17)
		rarLbl.Position = UDim2.new(0, 106, 0, 34)
		rarLbl.BackgroundTransparency = 1
		rarLbl.FontFace = Constants.GAME_FONT
		rarLbl.Text = string.upper(w.Rarity)
		rarLbl.TextColor3 = rarCol
		rarLbl.TextXAlignment = Enum.TextXAlignment.Left
		rarLbl.TextScaled = true
		rarLbl.ZIndex = 10
		rarLbl.Parent = card
		textOutline(rarLbl, 1.8)

		-- Crisp Icon Stat Row: DMG | SPD | RNG
		local statRow = Instance.new("Frame")
		statRow.Size = UDim2.new(1, -112, 0, 24)
		statRow.Position = UDim2.new(0, 106, 0, 56)
		statRow.BackgroundTransparency = 1
		statRow.ZIndex = 10
		statRow.Parent = card

		local srLayout = Instance.new("UIListLayout")
		srLayout.FillDirection = Enum.FillDirection.Horizontal
		srLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		srLayout.Padding = UDim.new(0, 10)
		srLayout.Parent = statRow

		addStatMini(statRow, 1, STAT_DMG_ICON, Constants.FormatNumber(w.Damage), Color3.fromRGB(255, 138, 128))
		addStatMini(statRow, 2, STAT_SPD_ICON, string.format("%.2fs", w.Cooldown), Color3.fromRGB(118, 232, 255))
		addStatMini(statRow, 3, STAT_RNG_ICON, tostring(w.Range), Color3.fromRGB(132, 250, 146))

		-- Action Button (BUY $X / EQUIP / EQUIPPED)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -114, 0, 36)
		btn.Position = UDim2.new(0, 106, 1, -44)
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = ""
		btn.AutoButtonColor = true
		btn.ClipsDescendants = true
		btn.ZIndex = 10
		btn.Parent = card
		corner(btn, 9)
		stroke(btn, Color3.fromRGB(16, 18, 26), 2.8)
		addStudOverlay(btn, 14, 0.78, 9)

		local bScale = Instance.new("UIScale")
		bScale.Scale = 1
		bScale.Parent = btn

		local btnLbl = Instance.new("TextLabel")
		btnLbl.Size = UDim2.new(1, -8, 1, -4)
		btnLbl.Position = UDim2.fromOffset(4, 2)
		btnLbl.BackgroundTransparency = 1
		btnLbl.FontFace = Constants.GAME_FONT
		btnLbl.Text = "BUY"
		btnLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnLbl.TextScaled = true
		btnLbl.ZIndex = 11
		btnLbl.Parent = btn
		textOutline(btnLbl, 2.2)

		btn.MouseButton1Click:Connect(function()
			local state = btn:GetAttribute("BtnState")
			if state == "Equipped" then return end
			TweenService:Create(bScale, TweenInfo.new(0.08), { Scale = 0.92 }):Play()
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
			Btn = btn,
			BtnLbl = btnLbl,
			CardStroke = cStroke,
		})
	end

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
				setGradient(ref.Btn, Color3.fromRGB(132, 140, 158), Color3.fromRGB(84, 92, 110))
				ref.CardStroke.Thickness = 3.8
			elseif isOwned then
				ref.Btn:SetAttribute("BtnState", "Equip")
				ref.BtnLbl.Text = "EQUIP"
				setGradient(ref.Btn, Color3.fromRGB(92, 242, 110), Color3.fromRGB(34, 174, 52))
				ref.CardStroke.Thickness = 2.6
			else
				local canAfford = coins >= w.Price
				ref.Btn:SetAttribute("BtnState", if canAfford then "Buy" else "Locked")
				ref.BtnLbl.Text = "BUY  $" .. Constants.FormatNumber(w.Price)
				if canAfford then
					setGradient(ref.Btn, Color3.fromRGB(255, 212, 62), Color3.fromRGB(224, 134, 22))
				else
					setGradient(ref.Btn, Color3.fromRGB(142, 146, 162), Color3.fromRGB(92, 96, 112))
				end
				ref.CardStroke.Thickness = 2.6
			end
		end
	end

	return {
		Modal = modal,
		Render = render,
	}
end

return WeaponShopUI
