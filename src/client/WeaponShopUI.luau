--!strict

-- Translucent Classic-Stud Weapon Shop Modal (EXACTLY Matching Sketch 1 & 2!)
--  * Horizontal Scrolling Tall Showcase Cards!
--  * Top Pill Box right above each weapon: [Sword Icon] DMG value!
--  * Center: HUGE Live 3D Classic-Stud Weapon ViewportFrame (unique 3D model per weapon!)
--  * Bottom Full-Width Stud Button: BUY $X (Gold) -> EQUIP (Green) -> EQUIPPED (Grey)!

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))
local WeaponModels = require(Shared:WaitForChild("WeaponModels"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local WeaponShopUI = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local SWORD_HEADER_ICON = "rbxassetid://17368087730"
local COIN_ICON = "rbxassetid://17368060122"
local STAT_DMG_ICON = "rbxassetid://93040452328562"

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
	modal.Size = UDim2.fromOffset(790, 514)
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
	-- HORIZONTAL SCROLLING TALL WEAPON SHOWCASE CARDS (EXACTLY SKETCH 1 & 2!)
	-- ============================================================
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -24, 1, -76)
	scroll.Position = UDim2.new(0, 12, 0, 68)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.ScrollBarThickness = 8
	scroll.ScrollBarImageColor3 = Color3.fromRGB(255, 196, 72)
	scroll.Active = true
	scroll.ZIndex = 7
	scroll.Parent = modal

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Horizontal
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 14)
	listLayout.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 14)
	pad.Parent = scroll

	type CardRef = {
		WeaponId: string,
		Btn: TextButton,
		BtnLbl: TextLabel,
		CardStroke: UIStroke,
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
					CFrame.Angles(0, t * 0.75, 0)
					* CFrame.Angles(math.rad(-22), 0, math.rad(14))
					* CFrame.new(-entry.Center)
				)
			end
		end
	end)

	for idx, wId in ipairs(Constants.WEAPON_ORDER) do
		local w = Constants.WEAPONS[wId]
		if not w then continue end
		local rarCol = Units.RarityColors[w.Rarity] or Color3.fromRGB(200, 210, 224)
		local pal = Units.RarityCardPalettes[w.Rarity] or Units.RarityCardPalettes.Common

		local card = Instance.new("Frame")
		card.LayoutOrder = idx
		card.Size = UDim2.fromOffset(236, 412)
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.ClipsDescendants = true
		card.ZIndex = 8
		card.Parent = scroll
		corner(card, 14)
		local cStroke = stroke(card, rarCol, 3.2)
		setGradient(card, pal.Top:Lerp(Color3.fromRGB(20, 24, 38), 0.52), pal.Bottom:Lerp(Color3.fromRGB(12, 16, 26), 0.62))
		addStudOverlay(card, 16, 0.82, 14)

		-- TOP DAMAGE PILL RIGHT ABOVE THE WEAPON (Sketch 2!)
		local dmgPill = Instance.new("Frame")
		dmgPill.AnchorPoint = Vector2.new(0.5, 0)
		dmgPill.Size = UDim2.new(1, -24, 0, 38)
		dmgPill.Position = UDim2.new(0.5, 0, 0, 12)
		dmgPill.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
		dmgPill.BackgroundTransparency = 0.22
		dmgPill.ZIndex = 10
		dmgPill.Parent = card
		corner(dmgPill, 10)
		stroke(dmgPill, rarCol, 2.4)

		local dpLayout = Instance.new("UIListLayout")
		dpLayout.FillDirection = Enum.FillDirection.Horizontal
		dpLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		dpLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		dpLayout.Padding = UDim.new(0, 6)
		dpLayout.Parent = dmgPill

		local dpIco = Instance.new("ImageLabel")
		dpIco.Size = UDim2.fromOffset(24, 24)
		dpIco.BackgroundTransparency = 1
		dpIco.Image = STAT_DMG_ICON
		dpIco.ScaleType = Enum.ScaleType.Fit
		dpIco.LayoutOrder = 1
		dpIco.ZIndex = 11
		dpIco.Parent = dmgPill

		local dpLbl = Instance.new("TextLabel")
		dpLbl.Size = UDim2.new(0, 0, 0, 26)
		dpLbl.AutomaticSize = Enum.AutomaticSize.X
		dpLbl.BackgroundTransparency = 1
		dpLbl.FontFace = Constants.GAME_FONT
		dpLbl.Text = Constants.FormatNumber(w.Damage) .. " DMG"
		dpLbl.TextColor3 = Color3.fromRGB(255, 224, 112)
		dpLbl.TextSize = 22
		dpLbl.LayoutOrder = 2
		dpLbl.ZIndex = 11
		dpLbl.Parent = dmgPill
		textOutline(dpLbl, 2.4)

		-- CENTER HUGE 3D WEAPON SHOWCASE AREA!
		local previewWrap = Instance.new("Frame")
		previewWrap.Size = UDim2.new(1, -16, 0, 248)
		previewWrap.Position = UDim2.new(0, 8, 0, 56)
		previewWrap.BackgroundTransparency = 1
		previewWrap.ZIndex = 9
		previewWrap.Parent = card

		if w.Shape == "Fist" then
			local fistImg = Instance.new("ImageLabel")
			fistImg.AnchorPoint = Vector2.new(0.5, 0.5)
			fistImg.Position = UDim2.fromScale(0.5, 0.5)
			fistImg.Size = UDim2.fromOffset(144, 144)
			fistImg.BackgroundTransparency = 1
			fistImg.Image = w.Icon
			fistImg.ScaleType = Enum.ScaleType.Fit
			fistImg.ZIndex = 10
			fistImg.Parent = previewWrap
		else
			local vp = WeaponModels.MountViewport(previewWrap, wId, 10)
			if vp then
				local wm = vp:FindFirstChildOfClass("WorldModel")
				local m = if wm then wm:FindFirstChildOfClass("Model") else nil
				if m then
					local bbCF = m:GetBoundingBox()
					table.insert(spinningModels, { Model = m, Center = bbCF.Position })
				end
			end
		end

		-- Weapon Name + Rarity cleanly above the Buy/Equip button!
		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -16, 0, 26)
		nameLbl.Position = UDim2.new(0, 8, 1, -94)
		nameLbl.BackgroundTransparency = 1
		nameLbl.FontFace = Constants.GAME_FONT
		nameLbl.Text = w.Name
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.TextScaled = true
		nameLbl.ZIndex = 10
		nameLbl.Parent = card
		textOutline(nameLbl, 2.4)

		local rarLbl = Instance.new("TextLabel")
		rarLbl.Size = UDim2.new(1, -16, 0, 17)
		rarLbl.Position = UDim2.new(0, 8, 1, -68)
		rarLbl.BackgroundTransparency = 1
		rarLbl.FontFace = Constants.GAME_FONT
		rarLbl.Text = string.upper(w.Rarity)
		rarLbl.TextColor3 = rarCol
		rarLbl.TextScaled = true
		rarLbl.ZIndex = 10
		rarLbl.Parent = card
		textOutline(rarLbl, 1.8)

		-- BOTTOM FULL-WIDTH STUD BUTTON: BUY $X / EQUIP (Green) / EQUIPPED (Grey)!
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -22, 0, 44)
		btn.Position = UDim2.new(0, 11, 1, -50)
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = ""
		btn.AutoButtonColor = true
		btn.ClipsDescendants = true
		btn.ZIndex = 10
		btn.Parent = card
		corner(btn, 10)
		stroke(btn, Color3.fromRGB(16, 18, 26), 3.0)
		addStudOverlay(btn, 14, 0.78, 10)

		local bScale = Instance.new("UIScale")
		bScale.Scale = 1
		bScale.Parent = btn

		local btnLbl = Instance.new("TextLabel")
		btnLbl.Size = UDim2.new(1, -10, 1, -6)
		btnLbl.Position = UDim2.fromOffset(5, 3)
		btnLbl.BackgroundTransparency = 1
		btnLbl.FontFace = Constants.GAME_FONT
		btnLbl.Text = "BUY"
		btnLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnLbl.TextScaled = true
		btnLbl.ZIndex = 11
		btnLbl.Parent = btn
		textOutline(btnLbl, 2.4)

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
				setGradient(ref.Btn, Color3.fromRGB(134, 142, 160), Color3.fromRGB(84, 92, 110))
				ref.CardStroke.Thickness = 4.2
			elseif isOwned then
				ref.Btn:SetAttribute("BtnState", "Equip")
				ref.BtnLbl.Text = "EQUIP"
				setGradient(ref.Btn, Color3.fromRGB(98, 246, 116), Color3.fromRGB(34, 178, 52))
				ref.CardStroke.Thickness = 3.0
			else
				local canAfford = coins >= w.Price
				ref.Btn:SetAttribute("BtnState", if canAfford then "Buy" else "Locked")
				ref.BtnLbl.Text = "BUY  " .. Constants.FormatNumber(w.Price)
				if canAfford then
					setGradient(ref.Btn, Color3.fromRGB(255, 212, 62), Color3.fromRGB(224, 134, 22))
				else
					setGradient(ref.Btn, Color3.fromRGB(142, 146, 162), Color3.fromRGB(92, 96, 112))
				end
				ref.CardStroke.Thickness = 3.0
			end
		end
	end

	return {
		Modal = modal,
		Render = render,
	}
end

return WeaponShopUI
