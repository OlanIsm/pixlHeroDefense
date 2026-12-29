--!strict

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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
	Units = "rbxassetid://95338657327605",
	Store = "rbxassetid://132000942692847",   -- Glossy Shop Basket
	Areas = "rbxassetid://128940707580259",   -- Glossy Teleport Portal
	Index = "rbxassetid://127110909372919",   -- Glossy Index Book (Simulator Icon Pack!)
	Quests = "rbxassetid://17368118782",      -- Glossy Quest Scroll / Note Icon (Simulator Icon Pack!)
	BossHeart = "rbxassetid://109869490475403", -- Custom Boss Heart currency icon
	PurpleGem = "rbxassetid://15402880202",   -- Transparent outlined purple gem
	Coins = "rbxassetid://132123388448433",   -- Transparent outlined gold coins
	SmallGem = "rbxassetid://15402880202",
	GemPile = "rbxassetid://15402885986",
	GemBag = "rbxassetid://15402892798",
	GemChest = "rbxassetid://15402896733",
	Gift = "rbxassetid://98765217070709",
	Upgrade = "rbxassetid://113532507482722",
	Home = "rbxassetid://100186608972356",
	Waterfall = "rbxassetid://15402896733",
	SettingsGear = "rbxthumb://type=Asset&id=7059346386&w=150&h=150", -- Crisp transparent Gear / Cogwheel icon!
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
local function createHeroViewport(parent: Instance, unitId: string, size: UDim2, pos: UDim2, silhouette: boolean?)
	local vp = Instance.new("ViewportFrame")
	vp.Name = "HeroPreview"
	vp.Size = size
	vp.Position = pos
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(185, 195, 215)
	vp.LightColor = Color3.fromRGB(255, 248, 232)
	vp.LightDirection = Vector3.new(-1, -1.4, -1)
	vp.ImageColor3 = if silhouette then Color3.fromRGB(18, 20, 28) else Color3.fromRGB(255, 255, 255)
	vp.ZIndex = 2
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

local function makeGridTile(props: {
	Name: string,
	Label: string,
	IconImage: string,
	OutlineColor: Color3,
	TopColor: Color3,
	BottomColor: Color3,
	Order: number?,
	Size: UDim2?,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Parent: Instance,
}): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = props.Name
	if props.Order then btn.LayoutOrder = props.Order end
	if props.Size then btn.Size = props.Size end
	if props.Position then btn.Position = props.Position end
	if props.AnchorPoint then btn.AnchorPoint = props.AnchorPoint end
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
	icon.Size = UDim2.fromOffset(48, 48)
	icon.Position = UDim2.new(0.5, -24, 0, 4)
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

type CurrencyTracker = {
	Row: Frame,
	Label: TextLabel,
	BaseLabelPos: UDim2,
	RowScale: UIScale,
	IconScale: UIScale,
	BaseColor: Color3,
	Displayed: number,
	Target: number,
	ServerValue: number,
	Deferred: number,
	ReserveId: number,
	AnimToken: number,
	Initialized: boolean,
}

local function makeCleanStatRow(parent: Instance, name: string, iconImage: string, textColor: Color3, initialText: string, order: number, iconSize: number?): CurrencyTracker
	local sz = iconSize or 62
	local row = Instance.new("Frame")
	row.Name = name
	row.LayoutOrder = order
	row.Size = UDim2.fromOffset(260, sz + 4)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local rowScale = Instance.new("UIScale")
	rowScale.Scale = 1
	rowScale.Parent = row

	local iconWrap = Instance.new("Frame")
	iconWrap.Name = "IconWrap"
	iconWrap.AnchorPoint = Vector2.new(0.5, 0.5)
	iconWrap.Size = UDim2.fromOffset(sz, sz)
	iconWrap.Position = UDim2.new(0, sz * 0.5, 0.5, 0)
	iconWrap.BackgroundTransparency = 1
	iconWrap.Parent = row

	local iconScale = Instance.new("UIScale")
	iconScale.Scale = 1
	iconScale.Parent = iconWrap

	for _, off in ipairs({ Vector2.new(-2.5, 0), Vector2.new(2.5, 0), Vector2.new(0, -2.5), Vector2.new(0, 2.5) }) do
		local outlineIco = Instance.new("ImageLabel")
		outlineIco.Size = UDim2.fromScale(1, 1)
		outlineIco.Position = UDim2.fromOffset(off.X, off.Y)
		outlineIco.BackgroundTransparency = 1
		outlineIco.Image = iconImage
		outlineIco.ImageColor3 = Color3.fromRGB(16, 16, 24)
		outlineIco.ScaleType = Enum.ScaleType.Fit
		outlineIco.ZIndex = 1
		outlineIco.Parent = iconWrap
	end

	local ico = Instance.new("ImageLabel")
	ico.Name = "Icon"
	ico.Size = UDim2.fromScale(1, 1)
	ico.BackgroundTransparency = 1
	ico.Image = iconImage
	ico.ScaleType = Enum.ScaleType.Fit
	ico.ZIndex = 2
	ico.Parent = iconWrap

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Value"
	lbl.Size = UDim2.new(1, -(sz + 12), 0, 48)
	lbl.Position = UDim2.new(0, sz + 12, 0.5, -24)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = initialText
	lbl.TextColor3 = textColor
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextScaled = true
	lbl.ZIndex = 2
	lbl.Parent = row
	textOutline(lbl, 3.8)

	return {
		Row = row,
		Label = lbl,
		BaseLabelPos = lbl.Position,
		RowScale = rowScale,
		IconScale = iconScale,
		BaseColor = textColor,
		Displayed = 0,
		Target = 0,
		ServerValue = 0,
		Deferred = 0,
		ReserveId = 0,
		AnimToken = 0,
		Initialized = false,
	}
end

-- Juicy Fast Count-Up + Elastic "BOING!" Pop-Out animation whenever a currency increases!
local function animateTrackerTo(tr: CurrencyTracker, newValue: number, durationSec: number?)
	if not tr.Initialized then
		tr.Initialized = true
		tr.Displayed = newValue
		tr.Target = newValue
		tr.ServerValue = newValue
		tr.Label.Text = Constants.FormatNumber(newValue)
		return
	end

	if newValue == tr.Target then return end
	local gained = newValue > tr.Target
	local startVal = tr.Displayed
	tr.Target = newValue
	tr.AnimToken += 1
	local myToken = tr.AnimToken

	if not gained then
		-- Instant clean deduct (tiny subtle dip)
		tr.Displayed = newValue
		tr.Label.Text = Constants.FormatNumber(newValue)
		TweenService:Create(tr.RowScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.94 }):Play()
		task.delay(0.08, function()
			if tr.AnimToken == myToken then
				TweenService:Create(tr.RowScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			end
		end)
		return
	end

	-- Gained currency! Crisp fast count-up + elastic BOING pop-out on hit!
	task.spawn(function()
		tr.Label.TextColor3 = Color3.fromRGB(255, 255, 255)
		TweenService:Create(tr.RowScale, TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.24 }):Play()
		TweenService:Create(tr.IconScale, TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.32 }):Play()

		local dur = durationSec or 0.20
		local t0 = os.clock()
		while tr.AnimToken == myToken do
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			local eased = 1 - (1 - a) * (1 - a) * (1 - a)
			local cur = math.floor(startVal + (newValue - startVal) * eased + 0.5)
			tr.Displayed = cur
			tr.Label.Text = Constants.FormatNumber(cur)
			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end

		if tr.AnimToken == myToken then
			tr.Displayed = newValue
			tr.Label.Text = Constants.FormatNumber(newValue)
			-- Elastic spring settle back to 1.0 + warm color restore!
			TweenService:Create(tr.RowScale, TweenInfo.new(0.30, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			TweenService:Create(tr.IconScale, TweenInfo.new(0.30, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			TweenService:Create(tr.Label, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = tr.BaseColor }):Play()
		end
	end)
end

local function updateCurrencyTracker(tr: CurrencyTracker, serverValue: number)
	tr.ServerValue = serverValue
	if not tr.Initialized then
		animateTrackerTo(tr, serverValue, 0)
		return
	end
	-- Hold back any deferred flying pickup amount until each floating icon actually enters the player's body!
	local visibleTarget = math.max(0, serverValue - tr.Deferred)
	animateTrackerTo(tr, visibleTarget, 0.26)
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
		if props.Text ~= "X" then
			SoundController.PlayClick()
		end
		TweenService:Create(sc, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.94 }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.03 }):Play()
	end)

	return btn
end

local CARD_GRADIENTS: { [string]: { Color3 } } = {
	Common = { Color3.fromRGB(160, 178, 204), Color3.fromRGB(98, 114, 142) },
	Uncommon = { Color3.fromRGB(92, 226, 114), Color3.fromRGB(38, 144, 62) },
	Rare = { Color3.fromRGB(82, 186, 255), Color3.fromRGB(34, 108, 212) },
	Epic = { Color3.fromRGB(214, 112, 255), Color3.fromRGB(128, 44, 198) },
	Legendary = { Color3.fromRGB(255, 218, 78), Color3.fromRGB(234, 132, 28) },
	Mythic = { Color3.fromRGB(255, 86, 142), Color3.fromRGB(168, 24, 78) },
	Secret = { Color3.fromRGB(52, 248, 234), Color3.fromRGB(26, 52, 128) },
}

function UIBuilder.Create(callbacks: {
	OnAction: (action: string, arg: any?) -> (),
	OnHotbarSlotClick: ((slotIndex: number) -> ())?,
})
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local existing = playerGui:FindFirstChild("RollHeroesUI")
	if existing then existing:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RollHeroesUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	-- Soft Dark Vignette Backdrop behind open Modals (Click outside to close)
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
	-- TOP-CENTER QUICK ACTION BUTTONS: GREEN "EQUIP BEST" & BLUE "BASE" (Raised higher!)
	-- ============================================================
	local lobbyTopCenter = Instance.new("Frame")
	lobbyTopCenter.Name = "LobbyTopCenter"
	lobbyTopCenter.AnchorPoint = Vector2.new(0.5, 0)
	lobbyTopCenter.Size = UDim2.fromOffset(330, 48)
	lobbyTopCenter.Position = UDim2.new(0.5, 0, 0, -34)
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
		Size = UDim2.fromOffset(164, 44),
		Color = Color3.fromRGB(92, 246, 98),
		BottomColor = Color3.fromRGB(32, 174, 46),
		OutlineColor = Color3.fromRGB(16, 44, 18),
		Parent = lobbyTopCenter,
		Order = 1,
	})
	local backToBaseBtn = makeButton({
		Name = "BackToBaseBtn",
		Text = "Base",
		Size = UDim2.fromOffset(142, 44),
		Color = Color3.fromRGB(54, 224, 255),
		BottomColor = Color3.fromRGB(26, 114, 244),
		OutlineColor = Color3.fromRGB(14, 28, 62),
		Parent = lobbyTopCenter,
		Order = 2,
	})

	-- ============================================================
	-- TOP-RIGHT CORNER: CLASSIC-STUD GEAR SETTINGS BUTTON!
	-- ============================================================
	local settingsBtn = Instance.new("TextButton")
	settingsBtn.Name = "SettingsBtn"
	settingsBtn.AnchorPoint = Vector2.new(1, 0)
	settingsBtn.Size = UDim2.fromOffset(58, 58)
	settingsBtn.Position = UDim2.new(1, -16, 0, 10)
	settingsBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
	settingsBtn.Text = ""
	settingsBtn.AutoButtonColor = true
	settingsBtn.Parent = gui
	corner(settingsBtn, 14)
	borderStroke(settingsBtn, Color3.fromRGB(178, 214, 255), 3.8)

	local settingsInner = Instance.new("Frame")
	settingsInner.Size = UDim2.new(1, -6, 1, -6)
	settingsInner.Position = UDim2.new(0, 3, 0, 3)
	settingsInner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	settingsInner.Parent = settingsBtn
	corner(settingsInner, 10)
	borderStroke(settingsInner, Color3.fromRGB(16, 18, 26), 2.5)
	addButtonGradient(settingsInner, Color3.fromRGB(118, 142, 180), Color3.fromRGB(58, 74, 108))
	addStudOverlay(settingsInner, 18, 0.78, 10, Color3.fromRGB(0, 0, 0))

	local gearIcon = Instance.new("ImageLabel")
	gearIcon.Name = "GearIcon"
	gearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	gearIcon.Position = UDim2.fromScale(0.5, 0.5)
	gearIcon.Size = UDim2.fromOffset(38, 38)
	gearIcon.BackgroundTransparency = 1
	gearIcon.Image = ICONS.SettingsGear
	gearIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
	gearIcon.ScaleType = Enum.ScaleType.Fit
	gearIcon.ZIndex = 3
	gearIcon.Parent = settingsInner

	local settingsScale = Instance.new("UIScale")
	settingsScale.Scale = 1
	settingsScale.Parent = settingsBtn
	settingsBtn.MouseEnter:Connect(function()
		TweenService:Create(settingsScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.09 }):Play()
		TweenService:Create(gearIcon, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 45 }):Play()
	end)
	settingsBtn.MouseLeave:Connect(function()
		TweenService:Create(settingsScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		TweenService:Create(gearIcon, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
	end)
	settingsBtn.MouseButton1Down:Connect(function()
		SoundController.PlayClick()
		TweenService:Create(settingsScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.92 }):Play()
	end)
	settingsBtn.MouseButton1Up:Connect(function()
		TweenService:Create(settingsScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
	end)

	-- ============================================================
	-- LEFT PANEL: Unified 2-Column Nav Grid (Units, Index, Quests, Store, Areas)
	-- ============================================================
	local lobbyLeft = Instance.new("Frame")
	lobbyLeft.Name = "LobbyLeft"
	lobbyLeft.AnchorPoint = Vector2.new(0, 0.5)
	lobbyLeft.Size = UDim2.fromOffset(176, 270)
	lobbyLeft.Position = UDim2.new(0, 16, 0.44, 0)
	lobbyLeft.BackgroundTransparency = 1
	lobbyLeft.Parent = gui

	local navGrid = Instance.new("Frame")
	navGrid.Name = "NavGrid"
	navGrid.Size = UDim2.fromScale(1, 1)
	navGrid.BackgroundTransparency = 1
	navGrid.Parent = lobbyLeft

	local navGridLayout = Instance.new("UIGridLayout")
	navGridLayout.CellSize = UDim2.fromOffset(80, 82)
	navGridLayout.CellPadding = UDim2.fromOffset(10, 10)
	navGridLayout.FillDirection = Enum.FillDirection.Horizontal
	navGridLayout.FillDirectionMaxCells = 2
	navGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	navGridLayout.Parent = navGrid

	local unitsNavBtn = makeGridTile({ Name = "UnitsTile", Label = "Units", IconImage = ICONS.Units, OutlineColor = Color3.fromRGB(82, 206, 255), TopColor = Color3.fromRGB(68, 174, 248), BottomColor = Color3.fromRGB(30, 96, 198), Order = 1, Parent = navGrid })
	local indexNavBtn = makeGridTile({ Name = "IndexTile", Label = "Index", IconImage = ICONS.Index, OutlineColor = Color3.fromRGB(204, 116, 255), TopColor = Color3.fromRGB(174, 82, 246), BottomColor = Color3.fromRGB(102, 34, 184), Order = 2, Parent = navGrid })
	local questsNavBtn = makeGridTile({ Name = "QuestsTile", Label = "Quests", IconImage = ICONS.Quests, OutlineColor = Color3.fromRGB(104, 242, 134), TopColor = Color3.fromRGB(72, 208, 102), BottomColor = Color3.fromRGB(32, 138, 58), Order = 3, Parent = navGrid })
	local storeNavBtn = makeGridTile({ Name = "StoreTile", Label = "Store", IconImage = ICONS.Store, OutlineColor = Color3.fromRGB(255, 102, 168), TopColor = Color3.fromRGB(246, 84, 148), BottomColor = Color3.fromRGB(176, 36, 94), Order = 4, Parent = navGrid })
	local areasNavBtn = makeGridTile({ Name = "AreasTile", Label = "Areas", IconImage = ICONS.Areas, OutlineColor = Color3.fromRGB(255, 198, 66), TopColor = Color3.fromRGB(248, 174, 52), BottomColor = Color3.fromRGB(194, 102, 28), Order = 5, Parent = navGrid })

	-- ============================================================
	-- BOTTOM-LEFT CORNER: BIG BORDERLESS CURRENCY STACK (BossHearts, Gems, Coins)
	-- ============================================================
	local statsStack = Instance.new("Frame")
	statsStack.Name = "StatsStack"
	statsStack.AnchorPoint = Vector2.new(0, 1)
	statsStack.Size = UDim2.fromOffset(265, 224)
	statsStack.Position = UDim2.new(0, 18, 1, -14)
	statsStack.BackgroundTransparency = 1
	statsStack.Parent = gui

	local statsLayout = Instance.new("UIListLayout")
	statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	statsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	statsLayout.Padding = UDim.new(0, 8)
	statsLayout.Parent = statsStack

	local bossHeartsRow = makeCleanStatRow(statsStack, "BossHeartsStat", ICONS.BossHeart, Color3.fromRGB(255, 92, 112), "0", 1, 64)
	local gemsRow = makeCleanStatRow(statsStack, "PurpleGemsStat", ICONS.PurpleGem, Color3.fromRGB(218, 138, 255), "300", 2, 64)
	local lobbyCoinsRow = makeCleanStatRow(statsStack, "LobbyCoinsStat", ICONS.Coins, Color3.fromRGB(255, 224, 72), "500", 3, 64)

	-- ============================================================
	-- BOTTOM 6-SLOT PARTY NAVBAR (Starts completely empty until player buys heroes!)
	-- ============================================================
	local lobbyPartyBar = Instance.new("Frame")
	lobbyPartyBar.Name = "LobbyPartyBar"
	lobbyPartyBar.AnchorPoint = Vector2.new(0.5, 1)
	lobbyPartyBar.Size = UDim2.fromOffset(520, 96)
	lobbyPartyBar.Position = UDim2.new(0.5, 0, 1, -12)
	lobbyPartyBar.BackgroundColor3 = Color3.fromRGB(28, 36, 54)
	lobbyPartyBar.BackgroundTransparency = 0.08
	lobbyPartyBar.Parent = gui
	corner(lobbyPartyBar, 16)
	borderStroke(lobbyPartyBar, Color3.fromRGB(18, 22, 34), 4.2)
	addStudOverlay(lobbyPartyBar, 22, 0.86, 16, Color3.fromRGB(255, 255, 255))

	local partyBarScale = Instance.new("UIScale")
	partyBarScale.Scale = 1
	partyBarScale.Parent = lobbyPartyBar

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
	-- MODAL 1: HERO INDEX MODAL (ALL 7 RARITIES: Common -> Secret, Centered!)
	-- ============================================================
	local indexModal = Instance.new("Frame")
	indexModal.Name = "IndexModal"
	indexModal.AnchorPoint = Vector2.new(0.5, 0.5)
	indexModal.Size = UDim2.fromOffset(660, 490)
	indexModal.Position = UDim2.fromScale(0.5, 0.5)
	indexModal.BackgroundColor3 = Color3.fromRGB(48, 28, 86)
	indexModal.Visible = false
	indexModal.ZIndex = 6
	indexModal.Parent = gui
	corner(indexModal, 18)
	borderStroke(indexModal, Color3.fromRGB(204, 116, 255), 4.5)
	addStudOverlay(indexModal, 24, 0.84, 18, Color3.fromRGB(255, 255, 255))
	ensureModalScale(indexModal)

	local idxTitle = Instance.new("TextLabel")
	idxTitle.Size = UDim2.new(0, 260, 0, 40)
	idxTitle.Position = UDim2.new(0, 18, 0, 10)
	idxTitle.BackgroundTransparency = 1
	idxTitle.Font = Enum.Font.FredokaOne
	idxTitle.Text = "HERO INDEX"
	idxTitle.TextColor3 = Color3.fromRGB(228, 164, 255)
	idxTitle.TextXAlignment = Enum.TextXAlignment.Left
	idxTitle.TextScaled = true
	idxTitle.ZIndex = 3
	idxTitle.Parent = indexModal
	textOutline(idxTitle, 2.5)

	local idxCountLbl = Instance.new("TextLabel")
	idxCountLbl.Size = UDim2.new(0, 260, 0, 32)
	idxCountLbl.Position = UDim2.new(1, -320, 0, 14)
	idxCountLbl.BackgroundColor3 = Color3.fromRGB(24, 16, 46)
	idxCountLbl.Font = Enum.Font.FredokaOne
	idxCountLbl.Text = string.format("Discovered: 0 / %d", #Units.List)
	idxCountLbl.TextColor3 = Color3.fromRGB(255, 230, 96)
	idxCountLbl.TextScaled = true
	idxCountLbl.ZIndex = 3
	idxCountLbl.Parent = indexModal
	corner(idxCountLbl, 10)
	borderStroke(idxCountLbl, Color3.fromRGB(186, 98, 255), 2.5)
	textOutline(idxCountLbl, 2)

	local idxClose = makeButton({ Name = "CloseIndex", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 11), Color = Color3.fromRGB(224, 72, 78), Parent = indexModal })
	idxClose.ZIndex = 4

	local indexScroll = Instance.new("ScrollingFrame")
	indexScroll.Name = "IndexScroll"
	indexScroll.Size = UDim2.new(1, -28, 1, -68)
	indexScroll.Position = UDim2.new(0, 14, 0, 58)
	indexScroll.BackgroundTransparency = 1
	indexScroll.BorderSizePixel = 0
	indexScroll.ScrollBarThickness = 8
	indexScroll.ScrollBarImageColor3 = Color3.fromRGB(204, 116, 255)
	indexScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	indexScroll.CanvasSize = UDim2.fromOffset(0, 0)
	indexScroll.ZIndex = 2
	indexScroll.Parent = indexModal

	local idxScrollLayout = Instance.new("UIListLayout")
	idxScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
	idxScrollLayout.Padding = UDim.new(0, 12)
	idxScrollLayout.Parent = indexScroll

	local indexCardRefs: { [string]: { NameLbl: TextLabel, SubLbl: TextLabel, PriceLbl: TextLabel, Viewport: ViewportFrame, Stroke: UIStroke } } = {}

	for rOrder, rarity in ipairs(Units.RarityOrder) do
		local unitsInRarity = {}
		for _, u in ipairs(Units.List) do
			if u.Rarity == rarity then
				table.insert(unitsInRarity, u)
			end
		end
		if #unitsInRarity == 0 then continue end

		local rCol = Units.RarityColors[rarity] or Color3.fromRGB(200, 200, 200)
		local cols = CARD_GRADIENTS[rarity] or CARD_GRADIENTS.Common

		local section = Instance.new("Frame")
		section.Name = "RaritySection_" .. rarity
		section.LayoutOrder = rOrder
		section.Size = UDim2.new(1, -12, 0, 0)
		section.AutomaticSize = Enum.AutomaticSize.Y
		section.BackgroundTransparency = 1
		section.Parent = indexScroll

		local secLayout = Instance.new("UIListLayout")
		secLayout.SortOrder = Enum.SortOrder.LayoutOrder
		secLayout.Padding = UDim.new(0, 8)
		secLayout.Parent = section

		-- Rarity Banner Header
		local header = Instance.new("Frame")
		header.LayoutOrder = 1
		header.Size = UDim2.new(1, 0, 0, 32)
		header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		header.Parent = section
		corner(header, 8)
		borderStroke(header, Color3.fromRGB(18, 20, 32), 2.5)
		addButtonGradient(header, cols[1], cols[2])
		addStudOverlay(header, 16, 0.78, 8, Color3.fromRGB(0, 0, 0))

		local hLbl = Instance.new("TextLabel")
		hLbl.Size = UDim2.new(1, -16, 1, -4)
		hLbl.Position = UDim2.new(0, 10, 0, 2)
		hLbl.BackgroundTransparency = 1
		hLbl.Font = Enum.Font.FredokaOne
		hLbl.Text = string.upper(rarity)
		hLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		hLbl.TextXAlignment = Enum.TextXAlignment.Left
		hLbl.TextScaled = true
		hLbl.ZIndex = 3
		hLbl.Parent = header
		textOutline(hLbl, 2.2)

		-- Grid of Heroes in this Rarity
		local grid = Instance.new("Frame")
		grid.LayoutOrder = 2
		grid.Size = UDim2.new(1, 0, 0, 0)
		grid.AutomaticSize = Enum.AutomaticSize.Y
		grid.BackgroundTransparency = 1
		grid.Parent = section

		local gLayout = Instance.new("UIGridLayout")
		gLayout.CellSize = UDim2.fromOffset(192, 162)
		gLayout.CellPadding = UDim2.fromOffset(10, 10)
		gLayout.SortOrder = Enum.SortOrder.LayoutOrder
		gLayout.Parent = grid

		for uIdx, unit in ipairs(unitsInRarity) do
			local card = Instance.new("Frame")
			card.Name = "IdxCard_" .. unit.Id
			card.LayoutOrder = uIdx
			card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			card.Parent = grid
			corner(card, 12)

			local st = Instance.new("UIStroke")
			st.Color = rCol
			st.Thickness = 3.5
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = card

			addButtonGradient(card, cols[1], cols[2])
			addStudOverlay(card, 16, 0.78, 12, Color3.fromRGB(0, 0, 0))

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.new(1, -10, 0, 24)
			nm.Position = UDim2.new(0, 5, 0, 4)
			nm.BackgroundTransparency = 1
			nm.Font = Enum.Font.FredokaOne
			nm.Text = "???"
			nm.TextColor3 = Color3.fromRGB(255, 255, 255)
			nm.TextScaled = true
			nm.ZIndex = 3
			nm.Parent = card
			textOutline(nm, 2.2)

			local vp = createHeroViewport(card, unit.Id, UDim2.new(1, -12, 0, 88), UDim2.new(0, 6, 0, 26), true)

			local sub = Instance.new("TextLabel")
			sub.Size = UDim2.new(1, -10, 0, 20)
			sub.Position = UDim2.new(0, 5, 1, -46)
			sub.BackgroundTransparency = 1
			sub.Font = Enum.Font.GothamBold
			sub.Text = string.format("%.2f%% Chance", unit.Odds)
			sub.TextColor3 = Color3.fromRGB(238, 244, 255)
			sub.TextScaled = true
			sub.ZIndex = 3
			sub.Parent = card
			textOutline(sub, 1.8)

			local price = Instance.new("TextLabel")
			price.Size = UDim2.new(1, -12, 0, 22)
			price.Position = UDim2.new(0, 6, 1, -26)
			price.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
			price.BackgroundTransparency = 0.25
			price.Font = Enum.Font.FredokaOne
			price.Text = string.format("Base: %s Coins", Constants.FormatNumber(unit.BasePrice))
			price.TextColor3 = Color3.fromRGB(255, 224, 72)
			price.TextScaled = true
			price.ZIndex = 3
			price.Parent = card
			corner(price, 6)
			textOutline(price, 1.8)

			indexCardRefs[unit.Id] = {
				NameLbl = nm,
				SubLbl = sub,
				PriceLbl = price,
				Viewport = vp,
				Stroke = st,
			}
		end
	end

	-- ============================================================
	-- MODAL 2: MY UNITS & PARTY MODAL (Scrollable for all 14 units, Centered!)
	-- ============================================================
	local partyModal = Instance.new("Frame")
	partyModal.Name = "PartyModal"
	partyModal.AnchorPoint = Vector2.new(0.5, 0.5)
	partyModal.Size = UDim2.fromOffset(640, 460)
	partyModal.Position = UDim2.fromScale(0.5, 0.5)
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
	pTitle.Text = "MY UNITS (Equip up to 5)"
	pTitle.TextColor3 = Color3.fromRGB(146, 224, 255)
	pTitle.TextXAlignment = Enum.TextXAlignment.Left
	pTitle.TextScaled = true
	pTitle.ZIndex = 3
	pTitle.Parent = partyModal
	textOutline(pTitle, 2.5)

	local pClose = makeButton({ Name = "CloseParty", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = partyModal })
	pClose.ZIndex = 4

	local partyHint = Instance.new("TextLabel")
	partyHint.Size = UDim2.new(1, -32, 0, 24)
	partyHint.Position = UDim2.new(0, 18, 0, 52)
	partyHint.BackgroundTransparency = 1
	partyHint.Font = Enum.Font.GothamBold
	partyHint.Text = "Click an owned unit to Equip / Unequip it to your Hotbar, then hold & place it in battle!"
	partyHint.TextColor3 = Color3.fromRGB(255, 246, 214)
	partyHint.TextXAlignment = Enum.TextXAlignment.Left
	partyHint.TextScaled = true
	partyHint.ZIndex = 3
	partyHint.Parent = partyModal
	textOutline(partyHint, 1.8)

	local partyScroll = Instance.new("ScrollingFrame")
	partyScroll.Size = UDim2.new(1, -28, 1, -94)
	partyScroll.Position = UDim2.new(0, 14, 0, 82)
	partyScroll.BackgroundTransparency = 1
	partyScroll.BorderSizePixel = 0
	partyScroll.ScrollBarThickness = 8
	partyScroll.ScrollBarImageColor3 = Color3.fromRGB(56, 36, 16)
	partyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	partyScroll.CanvasSize = UDim2.fromOffset(0, 0)
	partyScroll.ZIndex = 2
	partyScroll.Parent = partyModal

	local pGridLayout = Instance.new("UIGridLayout")
	pGridLayout.CellSize = UDim2.fromOffset(188, 152)
	pGridLayout.CellPadding = UDim2.fromOffset(10, 10)
	pGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pGridLayout.Parent = partyScroll

	local unitCardRefs: { [string]: { Card: TextButton, Status: TextLabel, Stroke: UIStroke, Viewport: ViewportFrame } } = {}
	for idx, unit in ipairs(Units.List) do
		local card = Instance.new("TextButton")
		card.Name = "Card_" .. unit.Id
		card.LayoutOrder = idx
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.Text = ""
		card.Parent = partyScroll
		corner(card, 12)

		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(16, 18, 26)
		st.Thickness = 4
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = card

		local cols = CARD_GRADIENTS[unit.Rarity] or CARD_GRADIENTS.Common
		addButtonGradient(card, cols[1], cols[2])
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

		local vp = createHeroViewport(card, unit.Id, UDim2.new(1, -12, 0, 88), UDim2.new(0, 6, 0, 24), true)

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Size = UDim2.new(1, -10, 0, 28)
		statusLbl.Position = UDim2.new(0, 5, 1, -32)
		statusLbl.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
		statusLbl.BackgroundTransparency = 0.25
		statusLbl.Font = Enum.Font.FredokaOne
		statusLbl.Text = "LOCKED"
		statusLbl.TextColor3 = Color3.fromRGB(170, 178, 198)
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
	-- MODAL 3: AREAS FAST-TELEPORT POPUP (Centered, Stage1 REMOVED!)
	-- ============================================================
	local areasModal = Instance.new("Frame")
	areasModal.Name = "AreasModal"
	areasModal.AnchorPoint = Vector2.new(0.5, 0.5)
	areasModal.Size = UDim2.fromOffset(480, 300)
	areasModal.Position = UDim2.fromScale(0.5, 0.5)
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
	aTitle.ZIndex = 3
	aTitle.Parent = areasModal
	textOutline(aTitle, 2.5)

	local aClose = makeButton({ Name = "CloseAreas", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = areasModal })
	aClose.ZIndex = 4

	local areasList = Instance.new("Frame")
	areasList.Size = UDim2.new(1, -32, 1, -72)
	areasList.Position = UDim2.new(0, 16, 0, 58)
	areasList.BackgroundTransparency = 1
	areasList.ZIndex = 2
	areasList.Parent = areasModal

	local aLayout = Instance.new("UIListLayout")
	aLayout.SortOrder = Enum.SortOrder.LayoutOrder
	aLayout.Padding = UDim.new(0, 10)
	aLayout.Parent = areasList

	local areaDefs = {
		{ Id = "MainLobby", Title = "Sacred Tree Hub", Sub = "Center Lobby — Shops, Raids & Leaderboard", Icon = ICONS.Home, Color = Color3.fromRGB(64, 168, 245), Outline = Color3.fromRGB(136, 218, 255) },
		{ Id = "MyPlot", Title = "My Plot (TD Base)", Sub = "Your Personal Plot — Roll, Upgrade & Defend!", Icon = ICONS.Areas, Color = Color3.fromRGB(246, 164, 48), Outline = Color3.fromRGB(255, 216, 112) },
		{ Id = "Waterfall", Title = "Waterfall Sanctuary", Sub = "NW Mountain Cliff — Sunken Moving Lagoon", Icon = ICONS.Waterfall, Color = Color3.fromRGB(48, 188, 232), Outline = Color3.fromRGB(142, 236, 255) },
	}

	-- ============================================================
	-- MODAL 4: STORE POPUP (Centered!)
	-- ============================================================
	local storeModal = Instance.new("Frame")
	storeModal.Name = "StoreModal"
	storeModal.AnchorPoint = Vector2.new(0.5, 0.5)
	storeModal.Size = UDim2.fromOffset(620, 440)
	storeModal.Position = UDim2.fromScale(0.5, 0.5)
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
	sTitle.ZIndex = 3
	sTitle.Parent = storeModal
	textOutline(sTitle, 2.5)

	local sClose = makeButton({ Name = "CloseStore", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = storeModal })
	sClose.ZIndex = 4

	local storeGrid = Instance.new("Frame")
	storeGrid.Size = UDim2.new(1, -32, 1, -76)
	storeGrid.Position = UDim2.new(0, 16, 0, 60)
	storeGrid.BackgroundTransparency = 1
	storeGrid.ZIndex = 2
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
		addButtonGradient(card, item.Top, item.Bot)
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
				showToastRef("Coming Soon!")
			end
		end)
	end

	-- ============================================================
	-- BORDERLESS FLOATING FEEDBACK LAYER (Pure WHITE text + BLACK outline ONLY — ZERO box!)
	-- ============================================================
	local floatNotifLayer = Instance.new("Frame")
	floatNotifLayer.Name = "FloatingNotifLayer"
	floatNotifLayer.Size = UDim2.fromScale(1, 1)
	floatNotifLayer.BackgroundTransparency = 1
	floatNotifLayer.ZIndex = 22
	floatNotifLayer.Parent = gui

	-- ============================================================
	-- MODAL 5: QUESTS MODAL (Centered!)
	-- ============================================================
	local questsModal = Instance.new("Frame")
	questsModal.Name = "QuestsModal"
	questsModal.AnchorPoint = Vector2.new(0.5, 0.5)
	questsModal.Size = UDim2.fromOffset(540, 410)
	questsModal.Position = UDim2.fromScale(0.5, 0.5)
	questsModal.BackgroundColor3 = Color3.fromRGB(36, 74, 48)
	questsModal.Visible = false
	questsModal.ZIndex = 6
	questsModal.Parent = gui
	corner(questsModal, 18)
	borderStroke(questsModal, Color3.fromRGB(104, 242, 134), 4.5)
	addStudOverlay(questsModal, 24, 0.82, 18, Color3.fromRGB(255, 255, 255))
	ensureModalScale(questsModal)

	local qTitle = Instance.new("TextLabel")
	qTitle.Size = UDim2.new(1, -70, 0, 40)
	qTitle.Position = UDim2.new(0, 18, 0, 10)
	qTitle.BackgroundTransparency = 1
	qTitle.Font = Enum.Font.FredokaOne
	qTitle.Text = "DAILY QUESTS"
	qTitle.TextColor3 = Color3.fromRGB(142, 255, 162)
	qTitle.TextXAlignment = Enum.TextXAlignment.Left
	qTitle.TextScaled = true
	qTitle.ZIndex = 3
	qTitle.Parent = questsModal
	textOutline(qTitle, 2.5)

	local qClose = makeButton({ Name = "CloseQuests", Text = "X", Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -48, 0, 12), Color = Color3.fromRGB(224, 72, 78), Parent = questsModal })
	qClose.ZIndex = 4

	local questsList = Instance.new("Frame")
	questsList.Size = UDim2.new(1, -32, 1, -72)
	questsList.Position = UDim2.new(0, 16, 0, 58)
	questsList.BackgroundTransparency = 1
	questsList.ZIndex = 2
	questsList.Parent = questsModal

	local qLayout = Instance.new("UIListLayout")
	qLayout.SortOrder = Enum.SortOrder.LayoutOrder
	qLayout.Padding = UDim.new(0, 10)
	qLayout.Parent = questsList

	local questDefs = {
		{ Id = "q_hero", Title = "Recruit Your First Hero", Reward = "+100 Gems", Goal = 1, GetVal = function(p: any) local c = 0 for _ in pairs(p.OwnedUnits or {}) do c += 1 end return c end },
		{ Id = "q_slots", Title = "Upgrade Roll Slots to Lv.2", Reward = "+250 Coins", Goal = 2, GetVal = function(p: any) return p.RollSlotsLevel or 1 end },
		{ Id = "q_luck", Title = "Upgrade Luck Boost to x3", Reward = "+150 Gems", Goal = 3, GetVal = function(p: any) return p.LuckLevel or 1 end },
		{ Id = "q_index", Title = "Discover 5 Heroes in Index", Reward = "+300 Gems", Goal = 5, GetVal = function(p: any) local c = 0 for _ in pairs(p.DiscoveredUnits or {}) do c += 1 end return c end },
	}
	local questRowRefs: { { ProgLbl: TextLabel, BarFill: Frame, GetVal: (any) -> number, Goal: number } } = {}
	for idx, qd in ipairs(questDefs) do
		local qCard = Instance.new("Frame")
		qCard.LayoutOrder = idx
		qCard.Size = UDim2.new(1, 0, 0, 72)
		qCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		qCard.ClipsDescendants = true
		qCard.Parent = questsList
		corner(qCard, 12)
		borderStroke(qCard, Color3.fromRGB(18, 28, 22), 3.2)
		addButtonGradient(qCard, Color3.fromRGB(68, 178, 92), Color3.fromRGB(36, 114, 56))
		addStudOverlay(qCard, 18, 0.80, 12, Color3.fromRGB(0, 0, 0))

		local qt = Instance.new("TextLabel")
		qt.Size = UDim2.new(0.68, 0, 0, 26)
		qt.Position = UDim2.new(0, 14, 0, 8)
		qt.BackgroundTransparency = 1
		qt.Font = Enum.Font.FredokaOne
		qt.Text = qd.Title
		qt.TextColor3 = Color3.fromRGB(255, 255, 255)
		qt.TextXAlignment = Enum.TextXAlignment.Left
		qt.TextScaled = true
		qt.ZIndex = 3
		qt.Parent = qCard
		textOutline(qt, 2.0)

		local rew = Instance.new("TextLabel")
		rew.Size = UDim2.new(0.28, -12, 0, 26)
		rew.Position = UDim2.new(0.72, 0, 0, 8)
		rew.BackgroundTransparency = 1
		rew.Font = Enum.Font.FredokaOne
		rew.Text = qd.Reward
		rew.TextColor3 = Color3.fromRGB(255, 232, 92)
		rew.TextXAlignment = Enum.TextXAlignment.Right
		rew.TextScaled = true
		rew.ZIndex = 3
		rew.Parent = qCard
		textOutline(rew, 2.0)

		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, -28, 0, 22)
		barBg.Position = UDim2.new(0, 14, 1, -30)
		barBg.BackgroundColor3 = Color3.fromRGB(18, 28, 22)
		barBg.ClipsDescendants = true
		barBg.ZIndex = 3
		barBg.Parent = qCard
		corner(barBg, 7)
		borderStroke(barBg, Color3.fromRGB(14, 20, 16), 2)

		local barFill = Instance.new("Frame")
		barFill.Size = UDim2.fromScale(0, 1)
		barFill.BackgroundColor3 = Color3.fromRGB(118, 255, 134)
		barFill.BorderSizePixel = 0
		barFill.ZIndex = 3
		barFill.Parent = barBg
		corner(barFill, 7)

		local progLbl = Instance.new("TextLabel")
		progLbl.Size = UDim2.fromScale(1, 1)
		progLbl.BackgroundTransparency = 1
		progLbl.Font = Enum.Font.FredokaOne
		progLbl.Text = string.format("0 / %d", qd.Goal)
		progLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		progLbl.TextScaled = true
		progLbl.ZIndex = 4
		progLbl.Parent = barBg
		textOutline(progLbl, 1.8)

		table.insert(questRowRefs, { ProgLbl = progLbl, BarFill = barFill, GetVal = qd.GetVal, Goal = qd.Goal })
	end

	-- ============================================================
	-- MODAL 6: SETTINGS MODAL (Centered Classic-Stud Audio & Graphics Controls!)
	-- ============================================================
	local settingsModal = Instance.new("Frame")
	settingsModal.Name = "SettingsModal"
	settingsModal.AnchorPoint = Vector2.new(0.5, 0.5)
	settingsModal.Size = UDim2.fromOffset(490, 390)
	settingsModal.Position = UDim2.fromScale(0.5, 0.5)
	settingsModal.BackgroundColor3 = Color3.fromRGB(40, 52, 76)
	settingsModal.Visible = false
	settingsModal.ZIndex = 6
	settingsModal.Parent = gui
	corner(settingsModal, 18)
	borderStroke(settingsModal, Color3.fromRGB(178, 214, 255), 4.5)
	addStudOverlay(settingsModal, 24, 0.84, 18, Color3.fromRGB(255, 255, 255))
	ensureModalScale(settingsModal)

	local setTitle = Instance.new("TextLabel")
	setTitle.Size = UDim2.new(1, -90, 0, 46)
	setTitle.Position = UDim2.new(0, 22, 0, 10)
	setTitle.BackgroundTransparency = 1
	setTitle.Font = Enum.Font.FredokaOne
	setTitle.Text = "SETTINGS"
	setTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	setTitle.TextXAlignment = Enum.TextXAlignment.Left
	setTitle.TextScaled = true
	setTitle.ZIndex = 3
	setTitle.Parent = settingsModal
	textOutline(setTitle, 2.5)

	local setClose = makeButton({ Name = "Close", Text = "X", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -54, 0, 12), Color = Color3.fromRGB(246, 78, 92), OutlineColor = Color3.fromRGB(18, 22, 32), Parent = settingsModal })
	setClose.ZIndex = 3

	local setList = Instance.new("Frame")
	setList.Size = UDim2.new(1, -36, 1, -76)
	setList.Position = UDim2.new(0, 18, 0, 62)
	setList.BackgroundTransparency = 1
	setList.ZIndex = 3
	setList.Parent = settingsModal

	local setListLayout = Instance.new("UIListLayout")
	setListLayout.Padding = UDim.new(0, 10)
	setListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	setListLayout.Parent = setList

	local function makeSettingCard(order: number, height: number): Frame
		local card = Instance.new("Frame")
		card.LayoutOrder = order
		card.Size = UDim2.new(1, 0, 0, height)
		card.BackgroundColor3 = Color3.fromRGB(54, 70, 102)
		card.ZIndex = 3
		card.Parent = setList
		corner(card, 12)
		borderStroke(card, Color3.fromRGB(20, 26, 38), 3)
		addStudOverlay(card, 18, 0.84, 12, Color3.fromRGB(0, 0, 0))
		return card
	end

	-- Row 1: Jazz Music Toggle + Volume Stepper (- / % / +)
	local musicCard = makeSettingCard(1, 88)
	local musicLbl = Instance.new("TextLabel")
	musicLbl.Size = UDim2.new(0.55, 0, 0, 30)
	musicLbl.Position = UDim2.new(0, 14, 0, 8)
	musicLbl.BackgroundTransparency = 1
	musicLbl.Font = Enum.Font.FredokaOne
	musicLbl.Text = "Jazz Music"
	musicLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	musicLbl.TextXAlignment = Enum.TextXAlignment.Left
	musicLbl.TextScaled = true
	musicLbl.ZIndex = 4
	musicLbl.Parent = musicCard
	textOutline(musicLbl, 2)

	local musicToggle = makeButton({
		Name = "MusicToggle",
		Text = "ON",
		Size = UDim2.fromOffset(84, 34),
		Position = UDim2.new(1, -96, 0, 6),
		Color = Color3.fromRGB(82, 232, 108),
		BottomColor = Color3.fromRGB(34, 162, 56),
		OutlineColor = Color3.fromRGB(16, 22, 32),
		Parent = musicCard,
	})
	musicToggle.ZIndex = 4

	local volDown = makeButton({ Name = "VolDown", Text = "-", Size = UDim2.fromOffset(38, 32), Position = UDim2.new(0, 14, 1, -40), Color = Color3.fromRGB(110, 134, 174), OutlineColor = Color3.fromRGB(16, 22, 32), Parent = musicCard })
	volDown.ZIndex = 4
	local volUp = makeButton({ Name = "VolUp", Text = "+", Size = UDim2.fromOffset(38, 32), Position = UDim2.new(1, -52, 1, -40), Color = Color3.fromRGB(110, 134, 174), OutlineColor = Color3.fromRGB(16, 22, 32), Parent = musicCard })
	volUp.ZIndex = 4

	local volBarBg = Instance.new("Frame")
	volBarBg.Size = UDim2.new(1, -120, 0, 24)
	volBarBg.Position = UDim2.new(0, 60, 1, -36)
	volBarBg.BackgroundColor3 = Color3.fromRGB(22, 28, 42)
	volBarBg.ClipsDescendants = true
	volBarBg.ZIndex = 4
	volBarBg.Parent = musicCard
	corner(volBarBg, 8)
	borderStroke(volBarBg, Color3.fromRGB(14, 18, 28), 2)

	local volBarFill = Instance.new("Frame")
	volBarFill.Size = UDim2.fromScale(SoundController.GetMusicVolume(), 1)
	volBarFill.BackgroundColor3 = Color3.fromRGB(92, 214, 255)
	volBarFill.BorderSizePixel = 0
	volBarFill.ZIndex = 4
	volBarFill.Parent = volBarBg
	corner(volBarFill, 8)

	local volPctLbl = Instance.new("TextLabel")
	volPctLbl.Size = UDim2.fromScale(1, 1)
	volPctLbl.BackgroundTransparency = 1
	volPctLbl.Font = Enum.Font.FredokaOne
	volPctLbl.Text = string.format("%d%%", math.floor(SoundController.GetMusicVolume() * 100 + 0.5))
	volPctLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	volPctLbl.TextScaled = true
	volPctLbl.ZIndex = 5
	volPctLbl.Parent = volBarBg
	textOutline(volPctLbl, 1.8)

	local function refreshMusicControls()
		local on = SoundController.IsMusicEnabled()
		local v = SoundController.GetMusicVolume()
		musicToggle.Text = if on then "ON" else "OFF"
		addButtonGradient(musicToggle,
			if on then Color3.fromRGB(82, 232, 108) else Color3.fromRGB(246, 78, 92),
			if on then Color3.fromRGB(34, 162, 56) else Color3.fromRGB(174, 34, 48))
		volBarFill.Size = UDim2.fromScale(if on then v else 0, 1)
		volPctLbl.Text = if on then string.format("%d%%", math.floor(v * 100 + 0.5)) else "MUTED"
	end

	musicToggle.MouseButton1Click:Connect(function()
		SoundController.SetMusicEnabled(not SoundController.IsMusicEnabled())
		refreshMusicControls()
	end)
	volDown.MouseButton1Click:Connect(function()
		SoundController.SetMusicVolume(SoundController.GetMusicVolume() - 0.1)
		refreshMusicControls()
	end)
	volUp.MouseButton1Click:Connect(function()
		SoundController.SetMusicVolume(SoundController.GetMusicVolume() + 0.1)
		refreshMusicControls()
	end)

	-- Row 2: Now Playing + Skip Jazz Track button
	local trackCard = makeSettingCard(2, 64)
	local trackHeader = Instance.new("TextLabel")
	trackHeader.Size = UDim2.new(1, -126, 0, 20)
	trackHeader.Position = UDim2.new(0, 14, 0, 6)
	trackHeader.BackgroundTransparency = 1
	trackHeader.Font = Enum.Font.GothamBold
	trackHeader.Text = "NOW PLAYING"
	trackHeader.TextColor3 = Color3.fromRGB(176, 208, 255)
	trackHeader.TextXAlignment = Enum.TextXAlignment.Left
	trackHeader.TextScaled = true
	trackHeader.ZIndex = 4
	trackHeader.Parent = trackCard

	local trackNameLbl = Instance.new("TextLabel")
	trackNameLbl.Size = UDim2.new(1, -126, 0, 28)
	trackNameLbl.Position = UDim2.new(0, 14, 0, 28)
	trackNameLbl.BackgroundTransparency = 1
	trackNameLbl.Font = Enum.Font.FredokaOne
	trackNameLbl.Text = SoundController.GetCurrentTrackName()
	trackNameLbl.TextColor3 = Color3.fromRGB(255, 240, 152)
	trackNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	trackNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	trackNameLbl.TextScaled = true
	trackNameLbl.ZIndex = 4
	trackNameLbl.Parent = trackCard
	textOutline(trackNameLbl, 1.8)

	local skipBtn = makeButton({
		Name = "SkipTrack",
		Text = "Next >>",
		Size = UDim2.fromOffset(96, 40),
		Position = UDim2.new(1, -108, 0.5, -20),
		Color = Color3.fromRGB(66, 204, 255),
		BottomColor = Color3.fromRGB(30, 122, 224),
		OutlineColor = Color3.fromRGB(16, 22, 32),
		Parent = trackCard,
	})
	skipBtn.ZIndex = 4
	skipBtn.MouseButton1Click:Connect(function()
		SoundController.SkipTrack()
	end)
	SoundController.OnTrackChanged(function(name: string)
		trackNameLbl.Text = name
	end)

	-- Row 3: Sound Effects (SFX) Toggle
	local sfxCard = makeSettingCard(3, 58)
	local sfxLbl = Instance.new("TextLabel")
	sfxLbl.Size = UDim2.new(0.62, 0, 0, 32)
	sfxLbl.Position = UDim2.new(0, 14, 0.5, -16)
	sfxLbl.BackgroundTransparency = 1
	sfxLbl.Font = Enum.Font.FredokaOne
	sfxLbl.Text = "Sound Effects (SFX)"
	sfxLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	sfxLbl.TextXAlignment = Enum.TextXAlignment.Left
	sfxLbl.TextScaled = true
	sfxLbl.ZIndex = 4
	sfxLbl.Parent = sfxCard
	textOutline(sfxLbl, 2)

	local sfxToggle = makeButton({
		Name = "SfxToggle",
		Text = "ON",
		Size = UDim2.fromOffset(84, 36),
		Position = UDim2.new(1, -96, 0.5, -18),
		Color = Color3.fromRGB(82, 232, 108),
		BottomColor = Color3.fromRGB(34, 162, 56),
		OutlineColor = Color3.fromRGB(16, 22, 32),
		Parent = sfxCard,
	})
	sfxToggle.ZIndex = 4
	sfxToggle.MouseButton1Click:Connect(function()
		local nextOn = not SoundController.IsSfxEnabled()
		SoundController.SetSfxEnabled(nextOn)
		sfxToggle.Text = if nextOn then "ON" else "OFF"
		addButtonGradient(sfxToggle,
			if nextOn then Color3.fromRGB(82, 232, 108) else Color3.fromRGB(246, 78, 92),
			if nextOn then Color3.fromRGB(34, 162, 56) else Color3.fromRGB(174, 34, 48))
	end)

	-- Row 4: Shadows Toggle (Performance option)
	local shadCard = makeSettingCard(4, 58)
	local shadLbl = Instance.new("TextLabel")
	shadLbl.Size = UDim2.new(0.62, 0, 0, 32)
	shadLbl.Position = UDim2.new(0, 14, 0.5, -16)
	shadLbl.BackgroundTransparency = 1
	shadLbl.Font = Enum.Font.FredokaOne
	shadLbl.Text = "Shadows"
	shadLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	shadLbl.TextXAlignment = Enum.TextXAlignment.Left
	shadLbl.TextScaled = true
	shadLbl.ZIndex = 4
	shadLbl.Parent = shadCard
	textOutline(shadLbl, 2)

	local shadToggle = makeButton({
		Name = "ShadowToggle",
		Text = if Lighting.GlobalShadows then "ON" else "OFF",
		Size = UDim2.fromOffset(84, 36),
		Position = UDim2.new(1, -96, 0.5, -18),
		Color = if Lighting.GlobalShadows then Color3.fromRGB(82, 232, 108) else Color3.fromRGB(246, 78, 92),
		BottomColor = if Lighting.GlobalShadows then Color3.fromRGB(34, 162, 56) else Color3.fromRGB(174, 34, 48),
		OutlineColor = Color3.fromRGB(16, 22, 32),
		Parent = shadCard,
	})
	shadToggle.ZIndex = 4
	shadToggle.MouseButton1Click:Connect(function()
		Lighting.GlobalShadows = not Lighting.GlobalShadows
		local on = Lighting.GlobalShadows
		shadToggle.Text = if on then "ON" else "OFF"
		addButtonGradient(shadToggle,
			if on then Color3.fromRGB(82, 232, 108) else Color3.fromRGB(246, 78, 92),
			if on then Color3.fromRGB(34, 162, 56) else Color3.fromRGB(174, 34, 48))
	end)

	-- ============================================================
	-- CENTER-POP SPRING MODAL ANIMATOR (Every modal pops from dead center!)
	-- ============================================================
	local allModals = { indexModal, questsModal, partyModal, areasModal, storeModal, settingsModal }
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
				if currentModal == nil then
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
		local tw = TweenService:Create(sc, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.80 })
		tw:Play()
		tw.Completed:Connect(function()
			if currentModal ~= m then
				m.Visible = false
				sc.Scale = 1
			end
		end)
	end

	local function closeAllModals()
		local prev = currentModal
		currentModal = nil
		if prev ~= nil then
			SoundController.PlayClose()
		end
		for _, m in ipairs(allModals) do
			if m == prev then
				closeModalAnimated(m)
			else
				closeModalInstant(m)
			end
		end
		updateBackdrop(false)
	end

	local function openModalAnimated(m: Frame)
		if currentModal == m and m.Visible then return end
		for _, other in ipairs(allModals) do
			if other ~= m then closeModalInstant(other) end
		end
		currentModal = m
		-- Always strictly centered so UIScale pops directly from the middle of the screen!
		m.AnchorPoint = Vector2.new(0.5, 0.5)
		m.Position = UDim2.fromScale(0.5, 0.5)
		local sc = ensureModalScale(m)
		sc.Scale = 0.72
		m.Visible = true
		SoundController.PlayModalOpen()
		updateBackdrop(true)
		TweenService:Create(sc, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end

	-- Wire Area rows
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
			closeAllModals()
			callbacks.OnAction("TeleportArea", area.Id)
		end)
	end

	-- Nav & Modal Wiring
	equipBestBtn.MouseButton1Click:Connect(function()
		callbacks.OnAction("EquipBest")
	end)
	backToBaseBtn.MouseButton1Click:Connect(function()
		closeAllModals()
		callbacks.OnAction("TeleportArea", "MyPlot")
	end)
	modalBackdrop.MouseButton1Click:Connect(closeAllModals)

	indexNavBtn.MouseButton1Click:Connect(function()
		if currentModal == indexModal then closeAllModals() else openModalAnimated(indexModal) end
	end)
	questsNavBtn.MouseButton1Click:Connect(function()
		if currentModal == questsModal then closeAllModals() else openModalAnimated(questsModal) end
	end)
	unitsNavBtn.MouseButton1Click:Connect(function()
		if currentModal == partyModal then closeAllModals() else openModalAnimated(partyModal) end
	end)
	storeNavBtn.MouseButton1Click:Connect(function()
		if currentModal == storeModal then closeAllModals() else openModalAnimated(storeModal) end
	end)
	areasNavBtn.MouseButton1Click:Connect(function()
		if currentModal == areasModal then closeAllModals() else openModalAnimated(areasModal) end
	end)
	settingsBtn.MouseButton1Click:Connect(function()
		if currentModal == settingsModal then
			closeAllModals()
		else
			trackNameLbl.Text = SoundController.GetCurrentTrackName()
			refreshMusicControls()
			openModalAnimated(settingsModal)
		end
	end)

	idxClose.MouseButton1Click:Connect(closeAllModals)
	qClose.MouseButton1Click:Connect(closeAllModals)
	pClose.MouseButton1Click:Connect(closeAllModals)
	aClose.MouseButton1Click:Connect(closeAllModals)
	sClose.MouseButton1Click:Connect(closeAllModals)
	setClose.MouseButton1Click:Connect(closeAllModals)

	local api = {}

	-- Clean borderless White Text + Thick Black Outline floating popup (NO box, NO hologram!)
	function api.ShowToast(text: string, _color: Color3?)
		if not text or text == "" then return end

		-- Push any existing floating messages up gently so rapid upgrades stack cleanly
		for _, ch in ipairs(floatNotifLayer:GetChildren()) do
			if ch:IsA("TextLabel") then
				TweenService:Create(ch, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = ch.Position - UDim2.fromOffset(0, 38),
				}):Play()
			end
		end

		local lbl = Instance.new("TextLabel")
		lbl.Name = "CleanFloatMsg"
		lbl.AnchorPoint = Vector2.new(0.5, 0.5)
		lbl.Size = UDim2.fromOffset(560, 40)
		lbl.Position = UDim2.new(0.5, 0, 0, 92)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.FredokaOne
		lbl.Text = text
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255) -- Pure crisp white text!
		lbl.TextScaled = true
		lbl.ZIndex = 22
		lbl.Parent = floatNotifLayer

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(12, 12, 18) -- Thick black outline only!
		stroke.Thickness = 4.2
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		stroke.Parent = lbl

		local sc = Instance.new("UIScale")
		sc.Scale = 0.35
		sc.Parent = lbl

		-- Elastic BOING pop-in + gentle float upward
		TweenService:Create(sc, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		TweenService:Create(lbl, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 0, 74),
		}):Play()

		task.delay(1.35, function()
			if not lbl.Parent then return end
			TweenService:Create(lbl, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = lbl.Position - UDim2.fromOffset(0, 26),
				TextTransparency = 1,
			}):Play()
			TweenService:Create(stroke, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Transparency = 1,
			}):Play()
			task.delay(0.35, function()
				if lbl.Parent then lbl:Destroy() end
			end)
		end)
	end
	showToastRef = api.ShowToast

	local trackersByKey: { [string]: CurrencyTracker } = {
		Coins = lobbyCoinsRow,
		Gems = gemsRow,
		BossHearts = bossHeartsRow,
	}

	-- Visual red shake + flash on the bottom-left HUD currency counter when player doesn't have enough!
	function api.PulseCurrencyInsufficient(currencyKey: string)
		local tr = trackersByKey[currencyKey]
		if not tr then return end
		tr.Label.TextColor3 = Color3.fromRGB(255, 72, 72)
		TweenService:Create(tr.RowScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.18 }):Play()
		TweenService:Create(tr.IconScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.24 }):Play()

		local baseX = tr.BaseLabelPos.X.Offset
		local baseY = tr.BaseLabelPos.Y.Offset
		task.spawn(function()
			for _, dx in ipairs({ -9, 9, -7, 6, -3, 0 }) do
				if not tr.Label.Parent then break end
				tr.Label.Position = UDim2.new(0, baseX + dx, 0.5, baseY)
				task.wait(0.035)
			end
			if tr.Label.Parent then
				tr.Label.Position = tr.BaseLabelPos
			end
			TweenService:Create(tr.RowScale, TweenInfo.new(0.22, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			TweenService:Create(tr.IconScale, TweenInfo.new(0.22, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			TweenService:Create(tr.Label, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextColor3 = tr.BaseColor }):Play()
		end)
	end

	function api.PulsePartyBar()
		partyBarScale.Scale = 1.07
		TweenService:Create(partyBarScale, TweenInfo.new(0.28, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
	end

	function api.OpenParty()
		openModalAnimated(partyModal)
	end

	local lastPartyKey = "__INIT__"
	local hotbarSlotRefs: { [number]: { Btn: TextButton, Scale: UIScale, Stroke: UIStroke, BaseStrokeCol: Color3 } } = {}
	local activeHotbarSlot: number? = nil

	function api.SetActiveHotbarSlot(slotIndex: number?)
		activeHotbarSlot = slotIndex
		for idx, sref in pairs(hotbarSlotRefs) do
			local isActive = (idx == slotIndex)
			TweenService:Create(sref.Scale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = if isActive then 1.09 else 1.0,
			}):Play()
			sref.Stroke.Color = if isActive then Color3.fromRGB(255, 255, 255) else sref.BaseStrokeCol
			sref.Stroke.Thickness = if isActive then 4.5 else 3.2
		end
	end

	function api.ReserveCurrencyPickup(currencyKey: string, amount: number)
		local tr = trackersByKey[currencyKey]
		if not tr or amount <= 0 then return end
		tr.Deferred += amount
		tr.ReserveId += 1
		local myRes = tr.ReserveId
		-- Safety valve: if player resets mid-flight, flush any remaining deferred balance after 3.5s
		task.delay(3.5, function()
			if tr.ReserveId == myRes and tr.Deferred > 0 then
				tr.Deferred = 0
				animateTrackerTo(tr, tr.ServerValue, 0.22)
			end
		end)
	end

	function api.DeliverCurrencyChunk(currencyKey: string, chunkAmount: number)
		local tr = trackersByKey[currencyKey]
		if not tr or chunkAmount <= 0 then return end
		tr.Deferred = math.max(0, tr.Deferred - chunkAmount)
		local vis = math.max(0, tr.ServerValue - tr.Deferred)
		animateTrackerTo(tr, vis, 0.16)
	end

	function api.RenderState(state: any)
		local profile = state.Profile
		if not profile then return end

		updateCurrencyTracker(bossHeartsRow, profile.BossHearts or 0)
		updateCurrencyTracker(gemsRow, profile.Gems or 0)
		updateCurrencyTracker(lobbyCoinsRow, profile.Coins or 0)

		local ownedMap = profile.OwnedUnits or {}
		local levelsMap = profile.UnitLevels or {}
		local discoveredMap = profile.DiscoveredUnits or {}
		local partyList = profile.Party or {}

		-- Update Index Modal cards & Discovered count!
		local discoveredCount = 0
		for _, unit in ipairs(Units.List) do
			local isDiscovered = discoveredMap[unit.Id] == true or (ownedMap[unit.Id] or 0) > 0
			if isDiscovered then
				discoveredCount += 1
			end
			local iref = indexCardRefs[unit.Id]
			if iref then
				if isDiscovered then
					local lvl = levelsMap[unit.Id] or 1
					iref.Viewport.ImageColor3 = Color3.fromRGB(255, 255, 255)
					iref.NameLbl.Text = unit.Name
					iref.SubLbl.Text = string.format("Lv.%d  •  DMG %d", lvl, Units.GetStatsAtLevel(unit.Id, lvl).Damage)
					iref.PriceLbl.Text = string.format("Base: %s Coins", Constants.FormatNumber(unit.BasePrice))
				else
					iref.Viewport.ImageColor3 = Color3.fromRGB(16, 18, 26)
					iref.NameLbl.Text = "???"
					iref.SubLbl.Text = string.format("%.2f%% Chance", unit.Odds)
					iref.PriceLbl.Text = string.format("Base: %s Coins", Constants.FormatNumber(unit.BasePrice))
				end
			end

			-- Update Units Inventory Modal cards (EQUIPPED vs UNEQUIPPED vs LOCKED — no Party system!)
			local ref = unitCardRefs[unit.Id]
			if ref then
				local count = ownedMap[unit.Id] or 0
				local lvl = levelsMap[unit.Id] or 1
				local equipped = table.find(partyList, unit.Id) ~= nil
				ref.Viewport.ImageColor3 = if count > 0 then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(20, 22, 32)
				if equipped then
					ref.Stroke.Color = Color3.fromRGB(92, 255, 118)
					ref.Status.Text = string.format("EQUIPPED (Lv.%d)", lvl)
					ref.Status.TextColor3 = Color3.fromRGB(118, 255, 138)
				elseif count > 0 then
					ref.Stroke.Color = Color3.fromRGB(16, 18, 26)
					ref.Status.Text = string.format("UNEQUIPPED • Lv.%d", lvl)
					ref.Status.TextColor3 = Color3.fromRGB(235, 240, 255)
				else
					ref.Stroke.Color = Color3.fromRGB(16, 18, 26)
					ref.Status.Text = "LOCKED"
					ref.Status.TextColor3 = Color3.fromRGB(170, 178, 198)
				end
			end
		end
		idxCountLbl.Text = string.format("Discovered: %d / %d", discoveredCount, #Units.List)

		-- Update Quests Modal live progress bars!
		for _, qr in ipairs(questRowRefs) do
			local cur = math.min(qr.Goal, qr.GetVal(profile))
			qr.BarFill.Size = UDim2.fromScale(math.clamp(cur / math.max(1, qr.Goal), 0, 1), 1)
			qr.ProgLbl.Text = if cur >= qr.Goal then "COMPLETED!" else string.format("%d / %d", cur, qr.Goal)
		end

		-- Rebuild 6-slot bottom HOTBAR:
		-- Slot 1 = Weapon (starts as Fist for punching Bosses, upgradeable in Shop!)
		-- Slots 2..6 = 5 Equipped Units (click or press 2..6 to HOLD in hand & place in battle!)
		local weaponId = profile.WeaponId or Constants.STARTER_WEAPON
		local weaponDef = Constants.WEAPONS[weaponId] or Constants.WEAPONS.Fist
		local keyParts = { "W:" .. weaponId }
		for _, uid in ipairs(partyList) do
			table.insert(keyParts, uid .. ":" .. tostring(levelsMap[uid] or 1))
		end
		local partyKey = table.concat(keyParts, ",")
		if partyKey ~= lastPartyKey then
			lastPartyKey = partyKey
			table.clear(hotbarSlotRefs)
			for _, child in ipairs(lobbyPartySlots:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end

			for slotIdx = 1, 6 do
				local slot = Instance.new("TextButton")
				slot.LayoutOrder = slotIdx
				slot.Size = UDim2.fromOffset(76, 82)
				slot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				slot.Text = ""
				slot.AutoButtonColor = true
				slot.ClipsDescendants = true
				slot.Parent = lobbyPartySlots
				corner(slot, 10)

				local slotScale = Instance.new("UIScale")
				slotScale.Scale = 1
				slotScale.Parent = slot

				local num = Instance.new("TextLabel")
				num.Size = UDim2.fromOffset(18, 18)
				num.Position = UDim2.new(0, 3, 0, 2)
				num.BackgroundTransparency = 1
				num.Font = Enum.Font.FredokaOne
				num.Text = tostring(slotIdx)
				num.TextColor3 = Color3.fromRGB(220, 234, 255)
				num.TextScaled = true
				num.ZIndex = 4
				num.Parent = slot
				textOutline(num, 1.5)

				local baseStrokeCol = Color3.fromRGB(72, 86, 112)
				local slotStroke: UIStroke

				if slotIdx == 1 then
					-- SLOT 1: WEAPON (Fist -> upgradeable in Weapon Shop!)
					addButtonGradient(slot, Color3.fromRGB(255, 198, 72), Color3.fromRGB(214, 118, 28))
					addStudOverlay(slot, 16, 0.78, 10, Color3.fromRGB(0, 0, 0))
					baseStrokeCol = Color3.fromRGB(255, 224, 96)
					slotStroke = Instance.new("UIStroke")
					slotStroke.Color = baseStrokeCol
					slotStroke.Thickness = 3.2
					slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					slotStroke.Parent = slot

					local wIco = Instance.new("ImageLabel")
					wIco.Size = UDim2.fromOffset(48, 48)
					wIco.Position = UDim2.new(0.5, -24, 0, 6)
					wIco.BackgroundTransparency = 1
					wIco.Image = weaponDef.Icon
					wIco.ScaleType = Enum.ScaleType.Fit
					wIco.ZIndex = 3
					wIco.Parent = slot

					local nm = Instance.new("TextLabel")
					nm.Size = UDim2.new(1, -6, 0, 22)
					nm.Position = UDim2.new(0, 3, 1, -24)
					nm.BackgroundTransparency = 1
					nm.Font = Enum.Font.FredokaOne
					nm.Text = weaponDef.Name
					nm.TextColor3 = Color3.fromRGB(255, 255, 255)
					nm.TextScaled = true
					nm.ZIndex = 3
					nm.Parent = slot
					textOutline(nm, 2)
				else
					-- SLOTS 2..6: EQUIPPED UNITS (Holdable & Placeable in Battle!)
					local uid = partyList[slotIdx - 1]
					if uid and Units.ById[uid] then
						local u = Units.ById[uid]
						local cols = CARD_GRADIENTS[u.Rarity] or CARD_GRADIENTS.Common
						addButtonGradient(slot, cols[1], cols[2])
						addStudOverlay(slot, 16, 0.78, 10, Color3.fromRGB(0, 0, 0))
						baseStrokeCol = Units.RarityColors[u.Rarity]
						slotStroke = Instance.new("UIStroke")
						slotStroke.Color = baseStrokeCol
						slotStroke.Thickness = 3.2
						slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						slotStroke.Parent = slot

						local vp = createHeroViewport(slot, uid, UDim2.new(1, -4, 0, 56), UDim2.new(0, 2, 0, 2), false)
						vp.ZIndex = 2

						local lvlBadge = Instance.new("TextLabel")
						lvlBadge.Size = UDim2.fromOffset(32, 16)
						lvlBadge.Position = UDim2.new(1, -34, 0, 2)
						lvlBadge.BackgroundColor3 = Color3.fromRGB(16, 20, 34)
						lvlBadge.BackgroundTransparency = 0.25
						lvlBadge.Font = Enum.Font.FredokaOne
						lvlBadge.Text = "Lv." .. tostring(levelsMap[uid] or 1)
						lvlBadge.TextColor3 = Color3.fromRGB(255, 232, 92)
						lvlBadge.TextScaled = true
						lvlBadge.ZIndex = 4
						lvlBadge.Parent = slot
						corner(lvlBadge, 4)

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
						slotStroke = Instance.new("UIStroke")
						slotStroke.Color = baseStrokeCol
						slotStroke.Thickness = 2.5
						slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						slotStroke.Parent = slot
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
				end

				hotbarSlotRefs[slotIdx] = {
					Btn = slot,
					Scale = slotScale,
					Stroke = slotStroke,
					BaseStrokeCol = baseStrokeCol,
				}

				slot.MouseButton1Click:Connect(function()
					SoundController.PlayClick()
					if slotIdx > 1 and not partyList[slotIdx - 1] then
						api.OpenParty()
					elseif callbacks.OnHotbarSlotClick then
						callbacks.OnHotbarSlotClick(slotIdx)
					end
				end)
			end
			api.SetActiveHotbarSlot(activeHotbarSlot)
		end
	end

	return api
end

return UIBuilder
