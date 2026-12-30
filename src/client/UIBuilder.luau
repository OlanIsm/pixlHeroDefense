--!strict

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Leaders = require(Shared:WaitForChild("Leaders"))
local Traits = require(Shared:WaitForChild("Traits"))
local Units = require(Shared:WaitForChild("Units"))
local WeaponModels = require(Shared:WaitForChild("WeaponModels"))
local SoundController = require(script.Parent:WaitForChild("SoundController"))
local SprintController = require(script.Parent:WaitForChild("SprintController"))
local RewardsAndOfflineUI = require(script.Parent:WaitForChild("RewardsAndOfflineUI"))
local LeaderShopUI = require(script.Parent:WaitForChild("LeaderShopUI"))
local AlchemyTraitsUI = require(script.Parent:WaitForChild("AlchemyTraitsUI"))
local WeaponShopUI = require(script.Parent:WaitForChild("WeaponShopUI"))
local UnitSellUI = require(script.Parent:WaitForChild("UnitSellUI"))

local UIBuilder = {}

-- Classic 1x1 Roblox Stud Pattern for ALL UI panels, cards, & buttons!
local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"

-- Unified DevJoob Simulator Icon Pack (+ custom Troops helmet, BossHeart, & 56 Hero Portraits!)
local ICONS = {
	Troops = "rbxassetid://107597280163164",                     -- Custom Outlined Knight Helmet (assets/icons/troops)
	Backpack = "rbxassetid://15402958715",                       -- DevJoob Menus/Inventory
	Store = "rbxassetid://15403066964",                          -- DevJoob Menus/Store
	Areas = "rbxassetid://17368164592",                          -- DevJoob Menus/Portal
	Index = "rbxassetid://127110909372919",                      -- DevJoob Menus/Index
	Rewards = "rbxassetid://17368068524",                        -- DevJoob Menus/Rewards
	Quests = "rbxassetid://17368118782",                         -- DevJoob Menus/Quests
	BossHeart = "rbxassetid://109869490475403",                  -- Custom Boss Heart currency icon
	PurpleGem = "rbxassetid://17368064384",                      -- DevJoob Gems/GemIcon (alternate big gem!)
	Coins = "rbxassetid://17368060122",                          -- DevJoob Coins/CoinIcon
	SmallGem = "rbxassetid://15402880202",                       -- DevJoob Gems/SmallGemIcon
	GemPile = "rbxassetid://15402885986",                        -- DevJoob Gems/GemPile
	GemBag = "rbxassetid://15402892798",                         -- DevJoob Gems/GemBag
	GemChest = "rbxassetid://15402896733",                       -- DevJoob Gems/GemChest
	Gift = "rbxassetid://15402967660",                           -- DevJoob Gifts/Gift
	Upgrade = "rbxassetid://17368085294",                        -- DevJoob Luck/UltraLuck
	Home = "rbxassetid://15403180857",                           -- DevJoob Misc/House
	Waterfall = "rbxassetid://136316479415717",                  -- DevJoob Menus/Teleport
	SettingsGear = "rbxassetid://17368089841",                   -- DevJoob Menus/Settings
	WeaponSword = "rbxassetid://17368087730",                    -- DevJoob Stats/Power2
	LeaderCrown = "rbxassetid://16912465495",                    -- DevJoob Menus/VIP Crown
	TraitsPotion = "rbxassetid://15403263527",                   -- DevJoob Potions/PurplePotion
	RaidSkull = "rbxassetid://17368093079",                      -- DevJoob Stats/Kills
	RaidShopBag = "rbxassetid://17368217589",                    -- DevJoob Menus/Shop
	CoinStack = "rbxassetid://15402844695",                      -- DevJoob Coins/CoinStack
	Trophy = "rbxassetid://12129301834",                         -- DevJoob Stats/Trophies/Wins
	StatDmg = "rbxassetid://136312469685469",                    -- Custom Damage (Sword) stat icon
	StatAtkSpd = "rbxassetid://136326608548032",                 -- Custom Attack Speed (Claw) stat icon
	StatRange = "rbxassetid://131796384769312",                  -- Custom Range (Arrow) stat icon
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

local function addCardSunburst(parent: GuiObject, rayColor: Color3, transparency: number?)
	local holder = Instance.new("Frame")
	holder.Name = "Sunburst"
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.ZIndex = 1
	holder.Parent = parent

	for i = 0, 5 do
		local beam = Instance.new("Frame")
		beam.AnchorPoint = Vector2.new(0.5, 0.5)
		beam.Position = UDim2.fromScale(0.5, 0.5)
		beam.Size = UDim2.fromScale(0.14, 2.2)
		beam.Rotation = i * 30
		beam.BackgroundColor3 = rayColor
		beam.BackgroundTransparency = transparency or 0.80
		beam.BorderSizePixel = 0
		beam.ZIndex = 1
		beam.Parent = holder
	end
	return holder
end

-- Crisp 2D Uploaded Hero Portrait (Full color when unlocked, pitch-black silhouette when locked!)
local function createHeroPortrait(parent: Instance, unitId: string, size: UDim2, pos: UDim2, silhouette: boolean?, zIndex: number?): ImageLabel
	local def = Units.ById[unitId] or Units.List[1]
	local img = Instance.new("ImageLabel")
	img.Name = "HeroPortrait"
	img.Size = size
	img.Position = pos
	img.BackgroundTransparency = 1
	img.Image = def.Icon
	img.ScaleType = Enum.ScaleType.Fit
	img.ImageColor3 = if silhouette then Color3.fromRGB(0, 0, 0) else Color3.fromRGB(255, 255, 255)
	img.ZIndex = zIndex or 3
	img.Parent = parent
	return img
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
	lbl.FontFace = Constants.GAME_FONT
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
	IconWrap: Frame,
	IconImage: string,
	Label: TextLabel,
	Prefix: string,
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

local function makeCleanStatRow(parent: Instance, name: string, iconImage: string, textColor: Color3, initialText: string, order: number, iconSize: number?, prefix: string?): CurrencyTracker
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
	lbl.Size = UDim2.new(1, -(sz + 12), 0, 50)
	lbl.Position = UDim2.new(0, sz + 12, 0.5, -25)
	lbl.BackgroundTransparency = 1
	lbl.FontFace = Constants.GAME_FONT
	lbl.Text = initialText
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextScaled = true
	lbl.ZIndex = 2
	lbl.Parent = row
	textOutline(lbl, 4.4)

	local h, s, v = textColor:ToHSV()
	local topTint = Color3.fromHSV(h, math.clamp(s * 0.58, 0, 1), 1)
	local botTint = Color3.fromHSV(h, math.clamp(s * 1.05, 0, 1), math.clamp(v * 0.94, 0, 1))
	local tGrad = Instance.new("UIGradient")
	tGrad.Color = ColorSequence.new(topTint, botTint)
	tGrad.Rotation = 90
	tGrad.Parent = lbl

	return {
		Row = row,
		IconWrap = iconWrap,
		IconImage = iconImage,
		Label = lbl,
		Prefix = prefix or "",
		BaseLabelPos = lbl.Position,
		RowScale = rowScale,
		IconScale = iconScale,
		BaseColor = Color3.fromRGB(255, 255, 255),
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
		tr.Label.Text = tr.Prefix .. Constants.FormatNumber(newValue)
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
		tr.Label.Text = tr.Prefix .. Constants.FormatNumber(newValue)
		TweenService:Create(tr.RowScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.94 }):Play()
		task.delay(0.08, function()
			if tr.AnimToken == myToken then
				TweenService:Create(tr.RowScale, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			end
		end)
		return
	end

	-- Gained currency! Crisp fast count-up + counting up SFX + elastic BOING pop-out on hit!
	task.spawn(function()
		local dur = durationSec or 0.24
		SoundController.PlayCountUp(dur + 0.08)
		tr.Label.TextColor3 = Color3.fromRGB(255, 255, 255)
		TweenService:Create(tr.RowScale, TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.22 }):Play()
		TweenService:Create(tr.IconScale, TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.30 }):Play()

		local t0 = os.clock()
		while tr.AnimToken == myToken do
			local a = math.clamp((os.clock() - t0) / dur, 0, 1)
			local eased = 1 - (1 - a) * (1 - a) * (1 - a)
			local cur = math.floor(startVal + (newValue - startVal) * eased + 0.5)
			tr.Displayed = cur
			tr.Label.Text = tr.Prefix .. Constants.FormatNumber(cur)
			if a >= 1 then break end
			RunService.RenderStepped:Wait()
		end

		if tr.AnimToken == myToken then
			tr.Displayed = newValue
			tr.Label.Text = tr.Prefix .. Constants.FormatNumber(newValue)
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
	btn.FontFace = Constants.GAME_FONT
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
	btnLabel.FontFace = Constants.GAME_FONT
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
	Common = { Units.RarityCardPalettes.Common.Top, Units.RarityCardPalettes.Common.Bottom },
	Uncommon = { Units.RarityCardPalettes.Uncommon.Top, Units.RarityCardPalettes.Uncommon.Bottom },
	Rare = { Units.RarityCardPalettes.Rare.Top, Units.RarityCardPalettes.Rare.Bottom },
	Epic = { Units.RarityCardPalettes.Epic.Top, Units.RarityCardPalettes.Epic.Bottom },
	Legendary = { Units.RarityCardPalettes.Legendary.Top, Units.RarityCardPalettes.Legendary.Bottom },
	Mythic = { Units.RarityCardPalettes.Mythic.Top, Units.RarityCardPalettes.Mythic.Bottom },
	Secret = { Units.RarityCardPalettes.Secret.Top, Units.RarityCardPalettes.Secret.Bottom },
	Divine = { Units.RarityCardPalettes.Divine.Top, Units.RarityCardPalettes.Divine.Bottom },
	Galactic = { Units.RarityCardPalettes.Galactic.Top, Units.RarityCardPalettes.Galactic.Bottom },
	Brainrot = { Units.RarityCardPalettes.Brainrot.Top, Units.RarityCardPalettes.Brainrot.Bottom },
	Anime = { Units.RarityCardPalettes.Anime.Top, Units.RarityCardPalettes.Anime.Bottom },
}

function UIBuilder.Create(callbacks: {
	OnAction: (action: string, arg: any?, arg2: any?) -> (),
	OnHotbarSlotClick: ((slotIndex: number) -> ())?,
	OnCloseRightInspector: (() -> ())?,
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

	-- Transparent Click-Catcher Backdrop behind open Modals (NO dark dim! World stays bright & softly blurred!)
	local modalBackdrop = Instance.new("TextButton")
	modalBackdrop.Name = "ModalBackdrop"
	modalBackdrop.Size = UDim2.new(1, 0, 1, 100)
	modalBackdrop.Position = UDim2.new(0, 0, 0, -60)
	modalBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	modalBackdrop.BackgroundTransparency = 1
	modalBackdrop.Text = ""
	modalBackdrop.AutoButtonColor = false
	modalBackdrop.Visible = false
	modalBackdrop.ZIndex = 4
	modalBackdrop.Parent = gui

	-- Soft bright Lighting BlurEffect (active ONLY while a menu/modal is open — zero dark overlay!)
	local existingBlur = Lighting:FindFirstChild("MenuBlurEffect")
	local menuBlur: BlurEffect
	if existingBlur and existingBlur:IsA("BlurEffect") then
		menuBlur = existingBlur
	else
		menuBlur = Instance.new("BlurEffect")
		menuBlur.Name = "MenuBlurEffect"
		menuBlur.Parent = Lighting
	end
	menuBlur.Size = 0
	menuBlur.Enabled = false

	-- ============================================================
	-- TOP-CENTER QUICK ACTION BUTTONS: GREEN "EQUIP BEST" & BLUE "BASE" (Raised higher!)
	-- ============================================================
	local userUiScale = 1.0 -- User-adjustable UI Size in Settings (0.65 .. 1.30)
	local currentHotbarScale = 1.0
	local currentSettingsScale = 1.0

	local lobbyTopCenter = Instance.new("Frame")
	lobbyTopCenter.Name = "LobbyTopCenter"
	lobbyTopCenter.AnchorPoint = Vector2.new(0.5, 0)
	lobbyTopCenter.Size = UDim2.fromOffset(330, 48)
	lobbyTopCenter.Position = UDim2.new(0.5, 0, 0, -34)
	lobbyTopCenter.BackgroundTransparency = 1
	lobbyTopCenter.Parent = gui

	local topCenterScale = Instance.new("UIScale")
	topCenterScale.Scale = 1
	topCenterScale.Parent = lobbyTopCenter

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
	-- TOP-RIGHT CORNER: CLASSIC-STUD GEAR SETTINGS BUTTON (Snug top-right!)
	-- ============================================================
	local settingsBtn = Instance.new("TextButton")
	settingsBtn.Name = "SettingsBtn"
	settingsBtn.AnchorPoint = Vector2.new(1, 0)
	settingsBtn.Size = UDim2.fromOffset(48, 48)
	settingsBtn.Position = UDim2.new(1, -12, 0, -44)
	settingsBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
	settingsBtn.Text = ""
	settingsBtn.AutoButtonColor = true
	settingsBtn.Parent = gui
	corner(settingsBtn, 12)
	borderStroke(settingsBtn, Color3.fromRGB(178, 214, 255), 3.4)

	local settingsInner = Instance.new("Frame")
	settingsInner.Size = UDim2.new(1, -6, 1, -6)
	settingsInner.Position = UDim2.new(0, 3, 0, 3)
	settingsInner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	settingsInner.Parent = settingsBtn
	corner(settingsInner, 9)
	borderStroke(settingsInner, Color3.fromRGB(16, 18, 26), 2.2)
	addButtonGradient(settingsInner, Color3.fromRGB(118, 142, 180), Color3.fromRGB(58, 74, 108))
	addStudOverlay(settingsInner, 16, 0.78, 9, Color3.fromRGB(0, 0, 0))

	local gearIcon = Instance.new("ImageLabel")
	gearIcon.Name = "GearIcon"
	gearIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	gearIcon.Position = UDim2.fromScale(0.5, 0.5)
	gearIcon.Size = UDim2.fromOffset(32, 32)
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
		TweenService:Create(settingsScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = currentSettingsScale * 1.09 }):Play()
		TweenService:Create(gearIcon, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 45 }):Play()
	end)
	settingsBtn.MouseLeave:Connect(function()
		TweenService:Create(settingsScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = currentSettingsScale }):Play()
		TweenService:Create(gearIcon, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
	end)
	settingsBtn.MouseButton1Down:Connect(function()
		SoundController.PlayClick()
		TweenService:Create(settingsScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = currentSettingsScale * 0.92 }):Play()
	end)
	settingsBtn.MouseButton1Up:Connect(function()
		TweenService:Create(settingsScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = currentSettingsScale * 1.05 }):Play()
	end)

	-- ============================================================
	-- LEFT PANEL: Unified 2-Column Nav Grid (Top-Left anchored so it NEVER collides with Bottom-Left Currencies!)
	-- ============================================================
	local lobbyLeft = Instance.new("Frame")
	lobbyLeft.Name = "LobbyLeft"
	lobbyLeft.AnchorPoint = Vector2.new(0, 0)
	lobbyLeft.Size = UDim2.fromOffset(176, 270)
	lobbyLeft.Position = UDim2.new(0, 12, 0, 12)
	lobbyLeft.BackgroundTransparency = 1
	lobbyLeft.Parent = gui

	local lobbyLeftScale = Instance.new("UIScale")
	lobbyLeftScale.Scale = 1
	lobbyLeftScale.Parent = lobbyLeft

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

	local unitsNavBtn = makeGridTile({ Name = "TroopsTile", Label = "Troops", IconImage = ICONS.Troops, OutlineColor = Color3.fromRGB(255, 112, 92), TopColor = Color3.fromRGB(242, 94, 76), BottomColor = Color3.fromRGB(178, 38, 34), Order = 1, Parent = navGrid })
	local indexNavBtn = makeGridTile({ Name = "IndexTile", Label = "Index", IconImage = ICONS.Index, OutlineColor = Color3.fromRGB(204, 116, 255), TopColor = Color3.fromRGB(174, 82, 246), BottomColor = Color3.fromRGB(102, 34, 184), Order = 2, Parent = navGrid })
	local rewardsNavBtn = makeGridTile({ Name = "RewardsTile", Label = "Rewards", IconImage = ICONS.Rewards, OutlineColor = Color3.fromRGB(255, 212, 74), TopColor = Color3.fromRGB(255, 198, 48), BottomColor = Color3.fromRGB(232, 114, 22), Order = 3, Parent = navGrid })
	local storeNavBtn = makeGridTile({ Name = "StoreTile", Label = "Store", IconImage = ICONS.Store, OutlineColor = Color3.fromRGB(255, 102, 168), TopColor = Color3.fromRGB(246, 84, 148), BottomColor = Color3.fromRGB(176, 36, 94), Order = 4, Parent = navGrid })
	local areasNavBtn = makeGridTile({ Name = "AreasTile", Label = "Areas", IconImage = ICONS.Areas, OutlineColor = Color3.fromRGB(96, 232, 255), TopColor = Color3.fromRGB(58, 206, 255), BottomColor = Color3.fromRGB(26, 118, 224), Order = 5, Parent = navGrid })

	-- Red "!" Notification Badge on the Rewards HUD button whenever any Login / Playtime / Quest reward is ready!
	local rewardsHudDot = Instance.new("Frame")
	rewardsHudDot.Name = "RewardsNotifDot"
	rewardsHudDot.AnchorPoint = Vector2.new(1, 0)
	rewardsHudDot.Size = UDim2.fromOffset(22, 22)
	rewardsHudDot.Position = UDim2.new(1, 5, 0, -5)
	rewardsHudDot.BackgroundColor3 = Color3.fromRGB(255, 58, 68)
	rewardsHudDot.Visible = false
	rewardsHudDot.ZIndex = 8
	rewardsHudDot.Parent = rewardsNavBtn
	corner(rewardsHudDot, 11)
	borderStroke(rewardsHudDot, Color3.fromRGB(14, 16, 24), 2.4)
	local rDotLbl = Instance.new("TextLabel")
	rDotLbl.Size = UDim2.fromScale(1, 1)
	rDotLbl.BackgroundTransparency = 1
	rDotLbl.FontFace = Constants.GAME_FONT
	rDotLbl.Text = "!"
	rDotLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	rDotLbl.TextScaled = true
	rDotLbl.ZIndex = 9
	rDotLbl.Parent = rewardsHudDot
	textOutline(rDotLbl, 1.8)

	-- ============================================================
	-- BOTTOM-LEFT CORNER: BIG BORDERLESS CURRENCY STACK (BossHearts, Gems, Coins)
	-- ============================================================
	local statsStack = Instance.new("Frame")
	statsStack.Name = "StatsStack"
	statsStack.AnchorPoint = Vector2.new(0, 1)
	statsStack.Size = UDim2.fromOffset(265, 224)
	statsStack.Position = UDim2.new(0, 14, 1, -12)
	statsStack.BackgroundTransparency = 1
	statsStack.Parent = gui

	local statsStackScale = Instance.new("UIScale")
	statsStackScale.Scale = 1
	statsStackScale.Parent = statsStack

	local statsLayout = Instance.new("UIListLayout")
	statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	statsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	statsLayout.Padding = UDim.new(0, 8)
	statsLayout.Parent = statsStack

	local bossHeartsRow = makeCleanStatRow(statsStack, "BossHeartsStat", ICONS.BossHeart, Color3.fromRGB(255, 92, 112), "0", 1, 64)
	local gemsRow = makeCleanStatRow(statsStack, "PurpleGemsStat", ICONS.PurpleGem, Color3.fromRGB(218, 138, 255), "0", 2, 64)
	local lobbyCoinsRow = makeCleanStatRow(statsStack, "LobbyCoinsStat", ICONS.Coins, Color3.fromRGB(255, 224, 72), "$500", 3, 64, "$")

	-- ============================================================
	-- DOCK-FREE TRANSLUCENT 6-SLOT HOTBAR + BACKPACK [G] BUTTON ABOVE IT!
	-- ============================================================
	local backpackBtn = Instance.new("TextButton")
	backpackBtn.Name = "BackpackToggleBtn"
	backpackBtn.AnchorPoint = Vector2.new(0.5, 1)
	backpackBtn.Size = UDim2.fromOffset(44, 44)
	backpackBtn.Position = UDim2.new(0.5, 0, 1, -86)
	backpackBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
	backpackBtn.Text = ""
	backpackBtn.AutoButtonColor = true
	backpackBtn.Parent = gui
	corner(backpackBtn, 11)
	borderStroke(backpackBtn, Color3.fromRGB(255, 206, 92), 3)

	local bpInner = Instance.new("Frame")
	bpInner.Size = UDim2.new(1, -5, 1, -5)
	bpInner.Position = UDim2.new(0, 2.5, 0, 2.5)
	bpInner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bpInner.Parent = backpackBtn
	corner(bpInner, 8)
	addButtonGradient(bpInner, Color3.fromRGB(255, 198, 72), Color3.fromRGB(214, 118, 28))
	addStudOverlay(bpInner, 14, 0.78, 8, Color3.fromRGB(0, 0, 0))

	local bpIco = Instance.new("ImageLabel")
	bpIco.Size = UDim2.fromOffset(30, 30)
	bpIco.Position = UDim2.new(0.5, -15, 0.5, -15)
	bpIco.BackgroundTransparency = 1
	bpIco.Image = ICONS.Backpack
	bpIco.ScaleType = Enum.ScaleType.Fit
	bpIco.ZIndex = 3
	bpIco.Parent = bpInner

	local bpKeyBadge = Instance.new("TextLabel")
	bpKeyBadge.Name = "KeybindBadge"
	bpKeyBadge.Size = UDim2.fromOffset(20, 18)
	bpKeyBadge.Position = UDim2.new(1, -16, 0, -5)
	bpKeyBadge.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
	bpKeyBadge.FontFace = Constants.GAME_FONT
	bpKeyBadge.Text = "G"
	bpKeyBadge.TextColor3 = Color3.fromRGB(255, 232, 92)
	bpKeyBadge.TextScaled = true
	bpKeyBadge.ZIndex = 5
	bpKeyBadge.Parent = backpackBtn
	corner(bpKeyBadge, 6)
	borderStroke(bpKeyBadge, Color3.fromRGB(12, 14, 22), 2.2)
	textOutline(bpKeyBadge, 1.8)

	local bpScale = Instance.new("UIScale")
	bpScale.Scale = 1
	bpScale.Parent = backpackBtn
	backpackBtn.MouseEnter:Connect(function()
		TweenService:Create(bpScale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = currentHotbarScale * 1.10 }):Play()
	end)
	backpackBtn.MouseLeave:Connect(function()
		TweenService:Create(bpScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = currentHotbarScale }):Play()
	end)

	-- Dock-free transparent container holding 6 separate translucent rounded square slots!
	local lobbyPartyBar = Instance.new("Frame")
	lobbyPartyBar.Name = "CompactHotbar"
	lobbyPartyBar.AnchorPoint = Vector2.new(0.5, 1)
	lobbyPartyBar.Size = UDim2.fromOffset(440, 68)
	lobbyPartyBar.Position = UDim2.new(0.5, 0, 1, -10)
	lobbyPartyBar.BackgroundTransparency = 1
	lobbyPartyBar.Parent = gui

	local partyBarScale = Instance.new("UIScale")
	partyBarScale.Scale = 1
	partyBarScale.Parent = lobbyPartyBar

	local lobbyPartySlots = Instance.new("Frame")
	lobbyPartySlots.Name = "Slots"
	lobbyPartySlots.Size = UDim2.fromScale(1, 1)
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
	-- MODAL 1: HERO INDEX MODAL (1:1 Reference — Unified 4-Col Grid, All 56 Heroes, 8 Rarities!)
	-- ============================================================
	-- ============================================================
	-- UNIFIED INDEX-STYLE MODAL HELPER:
	-- Translucent dark body + vibrant classic-stud header matching its button color + Icon + Title + Red X!
	-- ============================================================
	local function buildStudModalHeader(parent: Frame, titleText: string, iconAsset: string, topCol: Color3, botCol: Color3, closeName: string): (Frame, TextButton)
		local hdr = Instance.new("Frame")
		hdr.Name = "StudModalHeader"
		hdr.Size = UDim2.new(1, 0, 0, 62)
		hdr.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		hdr.ClipsDescendants = true
		hdr.ZIndex = 7
		hdr.Parent = parent
		corner(hdr, 12)
		addButtonGradient(hdr, topCol, botCol)
		addStudOverlay(hdr, 20, 0.80, 12, Color3.fromRGB(0, 0, 0))

		local div = Instance.new("Frame")
		div.Size = UDim2.new(1, 0, 0, 4)
		div.Position = UDim2.new(0, 0, 1, -4)
		div.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
		div.BorderSizePixel = 0
		div.ZIndex = 9
		div.Parent = hdr

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(44, 44)
		ico.Position = UDim2.new(0, 16, 0.5, -22)
		ico.BackgroundTransparency = 1
		ico.Image = iconAsset
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 8
		ico.Parent = hdr

		local ttl = Instance.new("TextLabel")
		ttl.Size = UDim2.new(1, -140, 0, 42)
		ttl.Position = UDim2.new(0, 68, 0.5, -21)
		ttl.BackgroundTransparency = 1
		ttl.FontFace = Constants.GAME_FONT
		ttl.Text = titleText
		ttl.TextColor3 = Color3.fromRGB(255, 255, 255)
		ttl.TextXAlignment = Enum.TextXAlignment.Left
		ttl.TextScaled = true
		ttl.ZIndex = 8
		ttl.Parent = hdr
		textOutline(ttl, 3.6)

		local cls = makeButton({
			Name = closeName,
			Text = "X",
			Size = UDim2.fromOffset(44, 44),
			Position = UDim2.new(1, -56, 0.5, -22),
			Color = Color3.fromRGB(252, 86, 86),
			BottomColor = Color3.fromRGB(214, 42, 46),
			OutlineColor = Color3.fromRGB(12, 14, 20),
			Parent = hdr,
		})
		cls.ZIndex = 9
		return hdr, cls
	end

	-- ============================================================
	-- MODAL 1: INDEX MODAL (Purple Stud Header matching Index Button + Translucent Body!)
	-- ============================================================
	local indexModal = Instance.new("Frame")
	indexModal.Name = "IndexModal"
	indexModal.AnchorPoint = Vector2.new(0.5, 0.5)
	indexModal.Size = UDim2.fromOffset(680, 520)
	indexModal.Position = UDim2.fromScale(0.5, 0.5)
	indexModal.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	indexModal.BackgroundTransparency = 0.34
	indexModal.Visible = false
	indexModal.ZIndex = 6
	indexModal.Parent = gui
	corner(indexModal, 14)
	borderStroke(indexModal, Color3.fromRGB(10, 12, 18), 4.5)
	ensureModalScale(indexModal)

	local idxHeader, idxClose = buildStudModalHeader(
		indexModal, "Index", ICONS.Index,
		Color3.fromRGB(174, 82, 246), Color3.fromRGB(102, 34, 184),
		"CloseIndex"
	)

	local idxCountLbl = Instance.new("TextLabel")
	idxCountLbl.Size = UDim2.new(0, 140, 0, 40)
	idxCountLbl.Position = UDim2.new(1, -206, 0.5, -20)
	idxCountLbl.BackgroundTransparency = 1
	idxCountLbl.FontFace = Constants.GAME_FONT
	idxCountLbl.Text = string.format("0/%d", #Units.List)
	idxCountLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	idxCountLbl.TextXAlignment = Enum.TextXAlignment.Right
	idxCountLbl.TextScaled = true
	idxCountLbl.ZIndex = 8
	idxCountLbl.Parent = idxHeader
	textOutline(idxCountLbl, 3.6)

	-- Unified 4-Column Scrolling Grid (NO separate rarity banners — color-coded per card!)
	local indexScroll = Instance.new("ScrollingFrame")
	indexScroll.Name = "IndexScroll"
	indexScroll.Size = UDim2.new(1, -24, 1, -150)
	indexScroll.Position = UDim2.new(0, 12, 0, 70)
	indexScroll.BackgroundTransparency = 1
	indexScroll.BorderSizePixel = 0
	indexScroll.ScrollBarThickness = 8
	indexScroll.ScrollBarImageColor3 = Color3.fromRGB(98, 198, 255)
	indexScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	indexScroll.CanvasSize = UDim2.fromOffset(0, 0)
	indexScroll.ZIndex = 7
	indexScroll.Parent = indexModal

	local idxGridPad = Instance.new("UIPadding")
	idxGridPad.PaddingTop = UDim.new(0, 8)
	idxGridPad.PaddingBottom = UDim.new(0, 12)
	idxGridPad.PaddingLeft = UDim.new(0, 10)
	idxGridPad.PaddingRight = UDim.new(0, 10)
	idxGridPad.Parent = indexScroll

	local idxGridLayout = Instance.new("UIGridLayout")
	idxGridLayout.CellSize = UDim2.fromOffset(146, 162)
	idxGridLayout.CellPadding = UDim2.fromOffset(12, 14)
	idxGridLayout.FillDirection = Enum.FillDirection.Horizontal
	idxGridLayout.FillDirectionMaxCells = 4
	idxGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	idxGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	idxGridLayout.Parent = indexScroll

	local indexCardRefs: { [string]: { NameLbl: TextLabel, Portrait: ImageLabel } } = {}

	for uIdx, unit in ipairs(Units.List) do
		local pal = Units.RarityCardPalettes[unit.Rarity] or Units.RarityCardPalettes.Common
		local rarTextCol = Units.RarityColors[unit.Rarity] or Color3.fromRGB(255, 255, 255)

		local card = Instance.new("Frame")
		card.Name = "IdxCard_" .. unit.Id
		card.LayoutOrder = uIdx
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.ClipsDescendants = true
		card.ZIndex = 7
		card.Parent = indexScroll
		corner(card, 4)
		borderStroke(card, Color3.fromRGB(12, 14, 20), 3.6)

		addButtonGradient(card, pal.Top, pal.Bottom)
		addCardSunburst(card, pal.Ray, if unit.Rarity == "Secret" then 0.86 elseif unit.Rarity == "Divine" then 0.72 else 0.78)
		addStudOverlay(card, 18, if unit.Rarity == "Divine" then 0.88 elseif unit.Rarity == "Secret" then 0.80 else 0.82, 4, Color3.fromRGB(0, 0, 0))

		-- Top: Hero Name if unlocked, OR "???" if locked!
		local nm = Instance.new("TextLabel")
		nm.Name = "HeroName"
		nm.Size = UDim2.new(1, -8, 0, 24)
		nm.Position = UDim2.new(0, 4, 0, 2)
		nm.BackgroundTransparency = 1
		nm.FontFace = Constants.GAME_FONT
		nm.Text = "???"
		nm.TextColor3 = Color3.fromRGB(255, 255, 255)
		nm.TextScaled = true
		nm.ZIndex = 10
		nm.Parent = card
		textOutline(nm, 3.0)

		-- Center: Uploaded 2D Portrait (Pitch-black silhouette until discovered!)
		local portrait = createHeroPortrait(card, unit.Id, UDim2.new(1, -14, 0, 92), UDim2.new(0, 7, 0, 23), true, 9)

		-- Lower: Rarity Title (color-coded with bold black outline)
		local rarLbl = Instance.new("TextLabel")
		rarLbl.Name = "RarityLabel"
		rarLbl.Size = UDim2.new(1, -8, 0, 24)
		rarLbl.Position = UDim2.new(0, 4, 1, -46)
		rarLbl.BackgroundTransparency = 1
		rarLbl.FontFace = Constants.GAME_FONT
		rarLbl.Text = unit.Rarity
		rarLbl.TextColor3 = rarTextCol
		rarLbl.TextScaled = true
		rarLbl.ZIndex = 10
		rarLbl.Parent = card
		textOutline(rarLbl, 3.0)

		-- Bottom: Chance ("1 in 3", "1 in 5M", "1 in 35M") right under Rarity Title!
		local chanceLbl = Instance.new("TextLabel")
		chanceLbl.Name = "ChanceLabel"
		chanceLbl.Size = UDim2.new(1, -8, 0, 21)
		chanceLbl.Position = UDim2.new(0, 4, 1, -23)
		chanceLbl.BackgroundTransparency = 1
		chanceLbl.FontFace = Constants.GAME_FONT
		chanceLbl.Text = unit.OneInLabel
		chanceLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		chanceLbl.TextScaled = true
		chanceLbl.ZIndex = 10
		chanceLbl.Parent = card
		textOutline(chanceLbl, 2.8)

		indexCardRefs[unit.Id] = {
			NameLbl = nm,
			Portrait = portrait,
		}
	end

	-- Bottom Luck Milestone Footer ("Find 5 heroes for +5% Luck (now +X%)" + Green Progress Bar!)
	local idxFooter = Instance.new("Frame")
	idxFooter.Name = "IndexLuckFooter"
	idxFooter.Size = UDim2.new(1, -24, 0, 68)
	idxFooter.Position = UDim2.new(0, 12, 1, -76)
	idxFooter.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	idxFooter.BackgroundTransparency = 0.38
	idxFooter.ZIndex = 8
	idxFooter.Parent = indexModal
	corner(idxFooter, 6)
	borderStroke(idxFooter, Color3.fromRGB(10, 12, 18), 3)

	local idxMilestoneTitle = Instance.new("TextLabel")
	idxMilestoneTitle.Size = UDim2.new(1, -16, 0, 24)
	idxMilestoneTitle.Position = UDim2.new(0, 8, 0, 5)
	idxMilestoneTitle.BackgroundTransparency = 1
	idxMilestoneTitle.FontFace = Constants.GAME_FONT
	idxMilestoneTitle.Text = "Find 5 heroes for +5% Luck  (now +0%)"
	idxMilestoneTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	idxMilestoneTitle.TextScaled = true
	idxMilestoneTitle.ZIndex = 9
	idxMilestoneTitle.Parent = idxFooter
	textOutline(idxMilestoneTitle, 2.6)

	local idxBarTrack = Instance.new("Frame")
	idxBarTrack.Size = UDim2.new(1, -24, 0, 26)
	idxBarTrack.Position = UDim2.new(0, 12, 1, -33)
	idxBarTrack.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	idxBarTrack.ClipsDescendants = true
	idxBarTrack.ZIndex = 9
	idxBarTrack.Parent = idxFooter
	corner(idxBarTrack, 5)
	borderStroke(idxBarTrack, Color3.fromRGB(8, 10, 14), 2.5)

	local idxBarFill = Instance.new("Frame")
	idxBarFill.Size = UDim2.fromScale(0, 1)
	idxBarFill.BackgroundColor3 = Color3.fromRGB(128, 246, 62)
	idxBarFill.BorderSizePixel = 0
	idxBarFill.ZIndex = 9
	idxBarFill.Parent = idxBarTrack
	corner(idxBarFill, 4)
	addButtonGradient(idxBarFill, Color3.fromRGB(172, 255, 62), Color3.fromRGB(72, 212, 48))

	local idxBarLbl = Instance.new("TextLabel")
	idxBarLbl.Size = UDim2.fromScale(1, 1)
	idxBarLbl.BackgroundTransparency = 1
	idxBarLbl.FontFace = Constants.GAME_FONT
	idxBarLbl.Text = "0/5"
	idxBarLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	idxBarLbl.TextScaled = true
	idxBarLbl.ZIndex = 10
	idxBarLbl.Parent = idxBarTrack
	textOutline(idxBarLbl, 2.4)

	-- ============================================================
	-- MODAL 2: TROOPS MODAL (Red-Orange Stud Header matching Troops Button + Translucent Body!)
	-- ============================================================
	local partyModal = Instance.new("Frame")
	partyModal.Name = "TroopsModal"
	partyModal.AnchorPoint = Vector2.new(0.5, 0.5)
	partyModal.Size = UDim2.fromOffset(660, 448)
	partyModal.Position = UDim2.fromScale(0.5, 0.5)
	partyModal.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	partyModal.BackgroundTransparency = 0.34
	partyModal.Visible = false
	partyModal.ZIndex = 6
	partyModal.Parent = gui
	corner(partyModal, 14)
	borderStroke(partyModal, Color3.fromRGB(10, 12, 18), 4.5)
	ensureModalScale(partyModal)

	local _, pClose = buildStudModalHeader(
		partyModal, "Troops", ICONS.Troops,
		Color3.fromRGB(242, 94, 76), Color3.fromRGB(178, 38, 34),
		"CloseTroops"
	)

	-- Left Side: Count + PICK UP ALL + Deployed Troops Grid
	local troopsLeft = Instance.new("Frame")
	troopsLeft.Size = UDim2.new(0.57, -14, 1, -76)
	troopsLeft.Position = UDim2.new(0, 12, 0, 68)
	troopsLeft.BackgroundTransparency = 1
	troopsLeft.ZIndex = 7
	troopsLeft.Parent = partyModal

	local troopsCountLbl = Instance.new("TextLabel")
	troopsCountLbl.Size = UDim2.new(1, -142, 0, 34)
	troopsCountLbl.Position = UDim2.new(0, 4, 0, 2)
	troopsCountLbl.BackgroundTransparency = 1
	troopsCountLbl.FontFace = Constants.GAME_FONT
	troopsCountLbl.Text = "0 Troops on Battle"
	troopsCountLbl.TextColor3 = Color3.fromRGB(238, 244, 255)
	troopsCountLbl.TextXAlignment = Enum.TextXAlignment.Left
	troopsCountLbl.TextScaled = true
	troopsCountLbl.ZIndex = 7
	troopsCountLbl.Parent = troopsLeft
	textOutline(troopsCountLbl, 2.2)

	local pickUpAllBtn = makeButton({
		Name = "PickUpAllBtn",
		Text = "PICK UP ALL",
		Size = UDim2.fromOffset(132, 34),
		Position = UDim2.new(1, -134, 0, 2),
		Color = Color3.fromRGB(76, 178, 255),
		BottomColor = Color3.fromRGB(32, 108, 224),
		OutlineColor = Color3.fromRGB(16, 26, 48),
		Parent = troopsLeft,
	})
	pickUpAllBtn.ZIndex = 8
	pickUpAllBtn.MouseButton1Click:Connect(function()
		callbacks.OnAction("PickUpAllUnits")
	end)

	local troopsScroll = Instance.new("ScrollingFrame")
	troopsScroll.Size = UDim2.new(1, 0, 1, -44)
	troopsScroll.Position = UDim2.new(0, 0, 0, 42)
	troopsScroll.BackgroundTransparency = 1
	troopsScroll.BorderSizePixel = 0
	troopsScroll.ScrollBarThickness = 6
	troopsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	troopsScroll.CanvasSize = UDim2.fromOffset(0, 0)
	troopsScroll.ZIndex = 7
	troopsScroll.Parent = troopsLeft

	local troopsGrid = Instance.new("UIGridLayout")
	troopsGrid.CellSize = UDim2.fromOffset(112, 124)
	troopsGrid.CellPadding = UDim2.fromOffset(8, 8)
	troopsGrid.SortOrder = Enum.SortOrder.LayoutOrder
	troopsGrid.Parent = troopsScroll

	-- Right Side: Selected Troop Inspector Panel (matches reference!)
	local troopInspector = Instance.new("Frame")
	troopInspector.Size = UDim2.new(0.43, -14, 1, -76)
	troopInspector.Position = UDim2.new(0.57, 4, 0, 68)
	troopInspector.BackgroundColor3 = Color3.fromRGB(18, 24, 34)
	troopInspector.BackgroundTransparency = 0.38
	troopInspector.ZIndex = 7
	troopInspector.Parent = partyModal
	corner(troopInspector, 10)
	borderStroke(troopInspector, Color3.fromRGB(48, 56, 76), 2.5)

	local inspName = Instance.new("TextLabel")
	inspName.Size = UDim2.new(1, -16, 0, 26)
	inspName.Position = UDim2.new(0, 8, 0, 6)
	inspName.BackgroundTransparency = 1
	inspName.FontFace = Constants.GAME_FONT
	inspName.Text = "No Troop Selected"
	inspName.TextColor3 = Color3.fromRGB(255, 255, 255)
	inspName.TextScaled = true
	inspName.ZIndex = 8
	inspName.Parent = troopInspector
	textOutline(inspName, 2.5)

	local inspRarity = Instance.new("TextLabel")
	inspRarity.Size = UDim2.new(1, -16, 0, 17)
	inspRarity.Position = UDim2.new(0, 8, 0, 31)
	inspRarity.BackgroundTransparency = 1
	inspRarity.FontFace = Constants.GAME_FONT
	inspRarity.Text = "Deploy units from Hotbar!"
	inspRarity.TextColor3 = Color3.fromRGB(168, 184, 212)
	inspRarity.TextScaled = true
	inspRarity.ZIndex = 8
	inspRarity.Parent = troopInspector
	textOutline(inspRarity, 1.8)

	-- Plain outlined level text right above the character portrait!
	local inspLevelText = Instance.new("TextLabel")
	inspLevelText.Name = "InspectorLevelText"
	inspLevelText.Size = UDim2.new(1, -16, 0, 22)
	inspLevelText.Position = UDim2.new(0, 8, 0, 50)
	inspLevelText.BackgroundTransparency = 1
	inspLevelText.FontFace = Constants.GAME_FONT
	inspLevelText.Text = ""
	inspLevelText.TextColor3 = Color3.fromRGB(255, 226, 78)
	inspLevelText.TextScaled = true
	inspLevelText.ZIndex = 9
	inspLevelText.Parent = troopInspector
	textOutline(inspLevelText, 2.2)

	local inspViewportHolder = Instance.new("Frame")
	inspViewportHolder.Size = UDim2.new(1, -24, 0, 118)
	inspViewportHolder.Position = UDim2.new(0, 12, 0, 74)
	inspViewportHolder.BackgroundTransparency = 1
	inspViewportHolder.ZIndex = 8
	inspViewportHolder.Parent = troopInspector

	local inspStatsBox = Instance.new("Frame")
	inspStatsBox.Size = UDim2.new(1, -20, 0, 68)
	inspStatsBox.Position = UDim2.new(0, 10, 1, -172)
	inspStatsBox.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	inspStatsBox.BackgroundTransparency = 0.38
	inspStatsBox.ZIndex = 8
	inspStatsBox.Parent = troopInspector
	corner(inspStatsBox, 8)
	borderStroke(inspStatsBox, Color3.fromRGB(44, 52, 70), 2)

	local inspStatsLbl = Instance.new("TextLabel")
	inspStatsLbl.Size = UDim2.new(1, -14, 1, -8)
	inspStatsLbl.Position = UDim2.new(0, 7, 0, 4)
	inspStatsLbl.BackgroundTransparency = 1
	inspStatsLbl.FontFace = Constants.GAME_FONT
	inspStatsLbl.RichText = true
	inspStatsLbl.Text = "DMG: -\nSPD: -   •   RNG: -"
	inspStatsLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	inspStatsLbl.TextScaled = true
	inspStatsLbl.ZIndex = 9
	inspStatsLbl.Parent = inspStatsBox
	textOutline(inspStatsLbl, 2)

	-- Golden-yellow old-stud UPGRADE button directly above PICK UP (turns grey old-stud "MAXED" at max level!)
	local inspUpgradeBtn = makeButton({
		Name = "InspectorUpgradeBtn",
		Text = "UPGRADE 0",
		Size = UDim2.new(1, -24, 0, 44),
		Position = UDim2.new(0, 12, 1, -98),
		Color = Color3.fromRGB(255, 224, 58),
		BottomColor = Color3.fromRGB(228, 152, 16),
		OutlineColor = Color3.fromRGB(42, 26, 6),
		Parent = troopInspector,
	})
	inspUpgradeBtn.ZIndex = 9
	inspUpgradeBtn.Visible = false

	local inspPickUpBtn = makeButton({
		Name = "InspectorPickUpBtn",
		Text = "PICK UP",
		Size = UDim2.new(1, -24, 0, 40),
		Position = UDim2.new(0, 12, 1, -48),
		Color = Color3.fromRGB(76, 178, 255),
		BottomColor = Color3.fromRGB(32, 108, 224),
		OutlineColor = Color3.fromRGB(14, 24, 46),
		Parent = troopInspector,
	})
	inspPickUpBtn.ZIndex = 9
	inspPickUpBtn.Visible = false

	local selectedPlacedId: string? = nil
	local selectedPlacedIsMax = false
	inspUpgradeBtn.MouseButton1Click:Connect(function()
		if selectedPlacedId and not selectedPlacedIsMax then
			callbacks.OnAction("UpgradePlacedUnit", selectedPlacedId)
		end
	end)
	inspPickUpBtn.MouseButton1Click:Connect(function()
		if selectedPlacedId then
			callbacks.OnAction("RemovePlotUnit", selectedPlacedId)
		end
	end)

	-- ============================================================
	-- MODAL 2B: TRANSLUCENT BACKPACK MODAL (1:1 Reference + Filter Tabs: All, Unit, Leader, Weapon, Item!)
	-- ============================================================
	-- ============================================================
	-- MODAL 2B: BACKPACK MODAL (Golden-Orange Stud Header matching Backpack [G] + Translucent Body!)
	-- ============================================================
	local backpackModal = Instance.new("Frame")
	backpackModal.Name = "BackpackModal"
	backpackModal.AnchorPoint = Vector2.new(0.5, 0.5)
	backpackModal.Size = UDim2.fromOffset(640, 470)
	backpackModal.Position = UDim2.fromScale(0.5, 0.5)
	backpackModal.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	backpackModal.BackgroundTransparency = 0.34
	backpackModal.Active = true
	backpackModal.Visible = false
	backpackModal.ZIndex = 6
	backpackModal.Parent = gui
	corner(backpackModal, 14)
	borderStroke(backpackModal, Color3.fromRGB(10, 12, 18), 4.5)
	ensureModalScale(backpackModal)

	local _, bpClose = buildStudModalHeader(
		backpackModal, "Backpack", ICONS.Backpack,
		Color3.fromRGB(250, 186, 62), Color3.fromRGB(204, 118, 30),
		"CloseBackpack"
	)

	-- Filter Tabs Bar (All | Unit | Leader | Weapon | Item)
	local bpFilterBar = Instance.new("Frame")
	bpFilterBar.Name = "FilterTabs"
	bpFilterBar.Size = UDim2.new(1, -24, 0, 34)
	bpFilterBar.Position = UDim2.new(0, 12, 0, 72)
	bpFilterBar.BackgroundTransparency = 1
	bpFilterBar.ZIndex = 8
	bpFilterBar.Parent = backpackModal

	local bpFilterLayout = Instance.new("UIListLayout")
	bpFilterLayout.FillDirection = Enum.FillDirection.Horizontal
	bpFilterLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	bpFilterLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bpFilterLayout.Padding = UDim.new(0, 8)
	bpFilterLayout.Parent = bpFilterBar

	local bpFilters = { "All", "Unit", "Leader", "Weapon", "Item" }
	local activeBackpackFilter = "All"
	local bpFilterButtons: { [string]: TextButton } = {}
	local rebuildBackpackGridRef: (() -> ())? = nil

	local function refreshFilterTabStyles()
		for _, fName in ipairs(bpFilters) do
			local b = bpFilterButtons[fName]
			if b then
				local isSel = (fName == activeBackpackFilter)
				if isSel then
					addButtonGradient(b, Color3.fromRGB(255, 212, 64), Color3.fromRGB(224, 148, 26))
				else
					addButtonGradient(b, Color3.fromRGB(142, 148, 162), Color3.fromRGB(82, 88, 102))
				end
			end
		end
	end

	for fIdx, fName in ipairs(bpFilters) do
		local w = if fName == "All" then 66 else 96
		local tabBtn = makeButton({
			Name = "Tab_" .. fName,
			Text = fName,
			Size = UDim2.fromOffset(w, 32),
			Color = if fName == "All" then Color3.fromRGB(255, 212, 64) else Color3.fromRGB(132, 138, 152),
			BottomColor = if fName == "All" then Color3.fromRGB(224, 148, 26) else Color3.fromRGB(78, 84, 98),
			OutlineColor = Color3.fromRGB(14, 16, 22),
			Parent = bpFilterBar,
			Order = fIdx,
		})
		tabBtn.ZIndex = 9
		bpFilterButtons[fName] = tabBtn
		tabBtn.MouseButton1Click:Connect(function()
			if activeBackpackFilter ~= fName then
				activeBackpackFilter = fName
				refreshFilterTabStyles()
				if rebuildBackpackGridRef then
					rebuildBackpackGridRef()
				end
			end
		end)
	end

	local backpackScroll = Instance.new("ScrollingFrame")
	backpackScroll.Size = UDim2.new(1, -24, 1, -124)
	backpackScroll.Position = UDim2.new(0, 12, 0, 112)
	backpackScroll.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	backpackScroll.BackgroundTransparency = 0.44
	backpackScroll.BorderSizePixel = 0
	backpackScroll.Active = true
	backpackScroll.ScrollBarThickness = 6
	backpackScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	backpackScroll.CanvasSize = UDim2.fromOffset(0, 0)
	backpackScroll.ZIndex = 7
	backpackScroll.Parent = backpackModal
	corner(backpackScroll, 12)
	borderStroke(backpackScroll, Color3.fromRGB(10, 10, 16), 2.5)

	local bpPad = Instance.new("UIPadding")
	bpPad.PaddingTop = UDim.new(0, 10); bpPad.PaddingLeft = UDim.new(0, 10); bpPad.PaddingRight = UDim.new(0, 10); bpPad.PaddingBottom = UDim.new(0, 10)
	bpPad.Parent = backpackScroll

	local backpackGrid = Instance.new("UIGridLayout")
	backpackGrid.CellSize = UDim2.fromOffset(88, 92)
	backpackGrid.CellPadding = UDim2.fromOffset(8, 8)
	backpackGrid.SortOrder = Enum.SortOrder.LayoutOrder
	backpackGrid.Parent = backpackScroll

	-- ============================================================
	-- ============================================================
	-- MODAL 3: AREAS FAST-TELEPORT POPUP (Compact Scrollable Bento-Grid — 1-Click Direct Teleport!)
	-- ============================================================
	local areasModal = Instance.new("Frame")
	areasModal.Name = "AreasModal"
	areasModal.AnchorPoint = Vector2.new(0.5, 0.5)
	areasModal.Size = UDim2.fromOffset(580, 418)
	areasModal.Position = UDim2.fromScale(0.5, 0.5)
	areasModal.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	areasModal.BackgroundTransparency = 0.34
	areasModal.Visible = false
	areasModal.ZIndex = 6
	areasModal.Parent = gui
	corner(areasModal, 14)
	borderStroke(areasModal, Color3.fromRGB(10, 12, 18), 4.5)
	ensureModalScale(areasModal)

	local _, aClose = buildStudModalHeader(
		areasModal, "Areas", ICONS.Areas,
		Color3.fromRGB(58, 206, 255), Color3.fromRGB(26, 118, 224),
		"CloseAreas"
	)

	local areasScroll = Instance.new("ScrollingFrame")
	areasScroll.Name = "AreasScroll"
	areasScroll.Size = UDim2.new(1, -24, 1, -78)
	areasScroll.Position = UDim2.new(0, 12, 0, 70)
	areasScroll.BackgroundTransparency = 1
	areasScroll.BorderSizePixel = 0
	areasScroll.Active = true
	areasScroll.ScrollBarThickness = 7
	areasScroll.ScrollBarImageColor3 = Color3.fromRGB(98, 214, 255)
	areasScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	areasScroll.CanvasSize = UDim2.fromOffset(0, 0)
	areasScroll.ZIndex = 7
	areasScroll.Parent = areasModal

	local aPad = Instance.new("UIPadding")
	aPad.PaddingTop = UDim.new(0, 6)
	aPad.PaddingBottom = UDim.new(0, 10)
	aPad.PaddingLeft = UDim.new(0, 4)
	aPad.PaddingRight = UDim.new(0, 10)
	aPad.Parent = areasScroll

	local aLayout = Instance.new("UIListLayout")
	aLayout.SortOrder = Enum.SortOrder.LayoutOrder
	aLayout.Padding = UDim.new(0, 10)
	aLayout.Parent = areasScroll

	-- Exact Bento-Grid Rows matching user's sketch (distinct colors, crisp icons, direct 1-click teleport — NO nested GO button!)
	type AreaTileSpec = {
		Id: string,
		Title: string,
		Icon: string,
		TopCol: Color3,
		BotCol: Color3,
		Weight: number, -- Relative horizontal width in row (1 = normal col, 2 = wide featured tile like Raid!)
	}
	local areaRows: { { Height: number, Tiles: { AreaTileSpec } } } = {
		-- Row 1: Shop (Weapon) | Leader | Traits
		{
			Height = 104,
			Tiles = {
				{ Id = "WeaponShop", Title = "Weapon Shop", Icon = ICONS.WeaponSword,  TopCol = Color3.fromRGB(255, 168, 56), BotCol = Color3.fromRGB(216, 92, 22),  Weight = 1 },
				{ Id = "LeaderShop", Title = "Leader",      Icon = ICONS.LeaderCrown,  TopCol = Color3.fromRGB(194, 106, 255), BotCol = Color3.fromRGB(120, 42, 214), Weight = 1 },
				{ Id = "Traits",     Title = "Traits",      Icon = ICONS.TraitsPotion, TopCol = Color3.fromRGB(64, 232, 184),  BotCol = Color3.fromRGB(24, 148, 122), Weight = 1 },
			},
		},
		-- Row 2: Wide Featured RAID (2 cols) | Raid Shop (1 col)
		{
			Height = 112,
			Tiles = {
				{ Id = "Raid",     Title = "Raid",      Icon = ICONS.RaidSkull,   TopCol = Color3.fromRGB(255, 86, 98),  BotCol = Color3.fromRGB(182, 26, 44),  Weight = 2 },
				{ Id = "RaidShop", Title = "Raid Shop", Icon = ICONS.RaidShopBag, TopCol = Color3.fromRGB(252, 96, 178), BotCol = Color3.fromRGB(182, 34, 114), Weight = 1 },
			},
		},
		-- Row 3: Sell | Base | Main Hub
		{
			Height = 104,
			Tiles = {
				{ Id = "SellUnits", Title = "Sell",     Icon = ICONS.CoinStack, TopCol = Color3.fromRGB(255, 222, 62), BotCol = Color3.fromRGB(224, 134, 22), Weight = 1 },
				{ Id = "MyPlot",    Title = "Base",     Icon = ICONS.Home,      TopCol = Color3.fromRGB(72, 206, 255), BotCol = Color3.fromRGB(28, 116, 236), Weight = 1 },
				{ Id = "MainLobby", Title = "Main Hub", Icon = ICONS.Waterfall, TopCol = Color3.fromRGB(98, 240, 108), BotCol = Color3.fromRGB(36, 168, 52),  Weight = 1 },
			},
		},
		-- Row 4 (scrollable extra spots): Waterfall | Leaderboard
		{
			Height = 96,
			Tiles = {
				{ Id = "Waterfall",   Title = "Waterfall",   Icon = ICONS.Areas,  TopCol = Color3.fromRGB(56, 224, 248), BotCol = Color3.fromRGB(22, 142, 196), Weight = 1 },
				{ Id = "Leaderboard", Title = "Leaderboard", Icon = ICONS.Trophy, TopCol = Color3.fromRGB(118, 146, 255), BotCol = Color3.fromRGB(56, 76, 198), Weight = 1 },
			},
		},
	}

	-- ============================================================
	-- MODAL 4: STORE POPUP (Pink Stud Header matching Store Button + Translucent Body!)
	-- ============================================================
	local storeModal = Instance.new("Frame")
	storeModal.Name = "StoreModal"
	storeModal.AnchorPoint = Vector2.new(0.5, 0.5)
	storeModal.Size = UDim2.fromOffset(620, 456)
	storeModal.Position = UDim2.fromScale(0.5, 0.5)
	storeModal.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	storeModal.BackgroundTransparency = 0.34
	storeModal.Visible = false
	storeModal.ZIndex = 6
	storeModal.Parent = gui
	corner(storeModal, 14)
	borderStroke(storeModal, Color3.fromRGB(10, 12, 18), 4.5)
	ensureModalScale(storeModal)

	local _, sClose = buildStudModalHeader(
		storeModal, "Store", ICONS.Store,
		Color3.fromRGB(246, 84, 148), Color3.fromRGB(176, 36, 94),
		"CloseStore"
	)

	local storeGrid = Instance.new("Frame")
	storeGrid.Size = UDim2.new(1, -32, 1, -88)
	storeGrid.Position = UDim2.new(0, 16, 0, 74)
	storeGrid.BackgroundTransparency = 1
	storeGrid.ZIndex = 7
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
		tag.FontFace = Constants.GAME_FONT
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
		nm.FontFace = Constants.GAME_FONT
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
	-- SCREEN-SPACE CURRENCY BURST LAYER (PNG Icons Explode -> Hover -> Swoop into HUD!)
	-- ============================================================
	local currencyBurstLayer = Instance.new("Frame")
	currencyBurstLayer.Name = "CurrencyBurstLayer"
	currencyBurstLayer.Size = UDim2.fromScale(1, 1)
	currencyBurstLayer.BackgroundTransparency = 1
	currencyBurstLayer.ZIndex = 24
	currencyBurstLayer.Parent = gui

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
	-- MODAL 5: REWARDS CENTER (4 Tabs: Login Streak, Playtime 5m->2h, Daily Quests, Weekly Quests + Enlarging Right Sidebar!)
	-- & MODAL 5B: OFFLINE EARNINGS POPUP (Welcome back after Tutorial with active Troops!)
	-- ============================================================
	local closeAllModalsRef: (() -> ())? = nil
	local rewardsHub = RewardsAndOfflineUI.BuildRewardsModal({
		Parent = gui,
		OnAction = callbacks.OnAction,
		OnClose = function()
			if closeAllModalsRef then closeAllModalsRef() end
		end,
		HudNotifDot = rewardsHudDot,
	})
	local rewardsModal = rewardsHub.Modal

	local offlinePopup = RewardsAndOfflineUI.BuildOfflineEarningsModal({
		Parent = gui,
		OnAction = callbacks.OnAction,
		OnClose = function()
			if closeAllModalsRef then closeAllModalsRef() end
		end,
	})
	local offlineModal = offlinePopup.Modal

	local leaderShopHub = LeaderShopUI.Build({
		Parent = gui,
		OnAction = callbacks.OnAction,
		OnClose = function()
			if closeAllModalsRef then closeAllModalsRef() end
		end,
		OnToast = function(text: string)
			if showToastRef then showToastRef(text) end
		end,
	})
	local leaderShopModal = leaderShopHub.Modal

	local alchemyHub = AlchemyTraitsUI.Build({
		Parent = gui,
		OnAction = callbacks.OnAction,
		OnClose = function()
			if closeAllModalsRef then
				closeAllModalsRef()
			end
		end,
	})
	local alchemyModal = alchemyHub.Modal

	local weaponShopHub = WeaponShopUI.Build({
		Parent = gui,
		OnAction = callbacks.OnAction,
		OnClose = function()
			if closeAllModalsRef then closeAllModalsRef() end
		end,
	})
	local weaponShopModal = weaponShopHub.Modal

	local unitSellHub = UnitSellUI.Build({
		Parent = gui,
		OnAction = callbacks.OnAction,
		OnClose = function()
			if closeAllModalsRef then closeAllModalsRef() end
		end,
	})
	local unitSellModal = unitSellHub.Modal

	-- ============================================================
	-- MODAL 6: SETTINGS MODAL (Steel-Blue Stud Header matching Gear Button + Translucent Body!)
	-- ============================================================
	local settingsModal = Instance.new("Frame")
	settingsModal.Name = "SettingsModal"
	settingsModal.AnchorPoint = Vector2.new(0.5, 0.5)
	settingsModal.Size = UDim2.fromOffset(490, 488)
	settingsModal.Position = UDim2.fromScale(0.5, 0.5)
	settingsModal.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	settingsModal.BackgroundTransparency = 0.34
	settingsModal.Visible = false
	settingsModal.ZIndex = 6
	settingsModal.Parent = gui
	corner(settingsModal, 14)
	borderStroke(settingsModal, Color3.fromRGB(10, 12, 18), 4.5)
	ensureModalScale(settingsModal)

	local _, setClose = buildStudModalHeader(
		settingsModal, "Settings", ICONS.SettingsGear,
		Color3.fromRGB(118, 142, 180), Color3.fromRGB(58, 74, 108),
		"Close"
	)

	local setList = Instance.new("Frame")
	setList.Size = UDim2.new(1, -36, 1, -86)
	setList.Position = UDim2.new(0, 18, 0, 74)
	setList.BackgroundTransparency = 1
	setList.ZIndex = 7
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
	musicLbl.FontFace = Constants.GAME_FONT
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
	volPctLbl.FontFace = Constants.GAME_FONT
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
	trackHeader.FontFace = Constants.GAME_FONT
	trackHeader.Text = "NOW PLAYING"
	trackHeader.TextColor3 = Color3.fromRGB(176, 208, 255)
	trackHeader.TextXAlignment = Enum.TextXAlignment.Left
	trackHeader.TextScaled = true
	trackHeader.ZIndex = 4
	trackHeader.Parent = trackCard
	textOutline(trackHeader, 1.8)

	local trackNameLbl = Instance.new("TextLabel")
	trackNameLbl.Size = UDim2.new(1, -126, 0, 28)
	trackNameLbl.Position = UDim2.new(0, 14, 0, 28)
	trackNameLbl.BackgroundTransparency = 1
	trackNameLbl.FontFace = Constants.GAME_FONT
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
	sfxLbl.FontFace = Constants.GAME_FONT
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
	shadLbl.FontFace = Constants.GAME_FONT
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

	-- Row 5: UI Size Slider (- / % / + & Reset!) so PC & Mobile players can customize HUD size anytime!
	local uiSizeCard = makeSettingCard(5, 84)
	local uiSizeLbl = Instance.new("TextLabel")
	uiSizeLbl.Size = UDim2.new(0.55, 0, 0, 28)
	uiSizeLbl.Position = UDim2.new(0, 14, 0, 8)
	uiSizeLbl.BackgroundTransparency = 1
	uiSizeLbl.FontFace = Constants.GAME_FONT
	uiSizeLbl.Text = "UI Size"
	uiSizeLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	uiSizeLbl.TextXAlignment = Enum.TextXAlignment.Left
	uiSizeLbl.TextScaled = true
	uiSizeLbl.ZIndex = 4
	uiSizeLbl.Parent = uiSizeCard
	textOutline(uiSizeLbl, 2)

	local uiSizeResetBtn = makeButton({
		Name = "UiSizeReset",
		Text = "Reset",
		Size = UDim2.fromOffset(84, 32),
		Position = UDim2.new(1, -96, 0, 6),
		Color = Color3.fromRGB(98, 178, 255),
		BottomColor = Color3.fromRGB(44, 108, 214),
		OutlineColor = Color3.fromRGB(16, 22, 32),
		Parent = uiSizeCard,
	})
	uiSizeResetBtn.ZIndex = 4

	local uiSizeDown = makeButton({ Name = "UiSizeDown", Text = "-", Size = UDim2.fromOffset(38, 32), Position = UDim2.new(0, 14, 1, -38), Color = Color3.fromRGB(110, 134, 174), OutlineColor = Color3.fromRGB(16, 22, 32), Parent = uiSizeCard })
	uiSizeDown.ZIndex = 4
	local uiSizeUp = makeButton({ Name = "UiSizeUp", Text = "+", Size = UDim2.fromOffset(38, 32), Position = UDim2.new(1, -52, 1, -38), Color = Color3.fromRGB(110, 134, 174), OutlineColor = Color3.fromRGB(16, 22, 32), Parent = uiSizeCard })
	uiSizeUp.ZIndex = 4

	local uiBarBg = Instance.new("Frame")
	uiBarBg.Size = UDim2.new(1, -120, 0, 24)
	uiBarBg.Position = UDim2.new(0, 60, 1, -34)
	uiBarBg.BackgroundColor3 = Color3.fromRGB(22, 28, 42)
	uiBarBg.ClipsDescendants = true
	uiBarBg.ZIndex = 4
	uiBarBg.Parent = uiSizeCard
	corner(uiBarBg, 8)
	borderStroke(uiBarBg, Color3.fromRGB(14, 18, 28), 2)

	local uiBarFill = Instance.new("Frame")
	uiBarFill.Size = UDim2.fromScale(0.5, 1)
	uiBarFill.BackgroundColor3 = Color3.fromRGB(118, 238, 128)
	uiBarFill.BorderSizePixel = 0
	uiBarFill.ZIndex = 4
	uiBarFill.Parent = uiBarBg
	corner(uiBarFill, 8)

	local uiPctLbl = Instance.new("TextLabel")
	uiPctLbl.Size = UDim2.fromScale(1, 1)
	uiPctLbl.BackgroundTransparency = 1
	uiPctLbl.FontFace = Constants.GAME_FONT
	uiPctLbl.Text = "100%"
	uiPctLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	uiPctLbl.TextScaled = true
	uiPctLbl.ZIndex = 5
	uiPctLbl.Parent = uiBarBg
	textOutline(uiPctLbl, 1.8)

	local applyResponsiveHudScaleRef: (() -> ())? = nil
	local function setUserUiScale(val: number)
		userUiScale = math.clamp(math.floor(val * 20 + 0.5) / 20, 0.65, 1.30)
		local norm = (userUiScale - 0.65) / (1.30 - 0.65)
		uiBarFill.Size = UDim2.fromScale(math.clamp(norm, 0.05, 1), 1)
		uiPctLbl.Text = string.format("%d%%", math.floor(userUiScale * 100 + 0.5))
		if applyResponsiveHudScaleRef then
			applyResponsiveHudScaleRef()
		end
	end
	uiSizeDown.MouseButton1Click:Connect(function()
		setUserUiScale(userUiScale - 0.05)
	end)
	uiSizeUp.MouseButton1Click:Connect(function()
		setUserUiScale(userUiScale + 0.05)
	end)
	uiSizeResetBtn.MouseButton1Click:Connect(function()
		setUserUiScale(1.0)
	end)

	-- ============================================================
	-- RIGHT-SIDE DEPLOYED TROOP INSPECTOR & UPGRADE POPUP (Click any placed troop!)
	-- ============================================================
	local troopRightPanel = Instance.new("Frame")
	troopRightPanel.Name = "TroopRightInspector"
	troopRightPanel.AnchorPoint = Vector2.new(1, 0.5)
	troopRightPanel.Size = UDim2.fromOffset(274, 412)
	troopRightPanel.Position = UDim2.new(1, -16, 0.5, 0)
	troopRightPanel.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
	troopRightPanel.BackgroundTransparency = 0.34
	troopRightPanel.Visible = false
	troopRightPanel.ZIndex = 8
	troopRightPanel.Parent = gui
	corner(troopRightPanel, 14)
	borderStroke(troopRightPanel, Color3.fromRGB(10, 12, 18), 4.5)
	local trScale = ensureModalScale(troopRightPanel)

	local trHeader = Instance.new("Frame")
	trHeader.Size = UDim2.new(1, 0, 0, 52)
	trHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	trHeader.ClipsDescendants = true
	trHeader.ZIndex = 9
	trHeader.Parent = troopRightPanel
	corner(trHeader, 12)
	local trHeaderGrad = Instance.new("UIGradient")
	trHeaderGrad.Color = ColorSequence.new(Color3.fromRGB(76, 178, 255), Color3.fromRGB(36, 108, 224))
	trHeaderGrad.Rotation = 90
	trHeaderGrad.Parent = trHeader
	addStudOverlay(trHeader, 16, 0.78, 12, Color3.fromRGB(0, 0, 0))

	local trNameLbl = Instance.new("TextLabel")
	trNameLbl.Size = UDim2.new(1, -56, 0, 26)
	trNameLbl.Position = UDim2.new(0, 12, 0, 4)
	trNameLbl.BackgroundTransparency = 1
	trNameLbl.FontFace = Constants.GAME_FONT
	trNameLbl.Text = "Squire"
	trNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	trNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	trNameLbl.TextScaled = true
	trNameLbl.ZIndex = 10
	trNameLbl.Parent = trHeader
	textOutline(trNameLbl, 2.8)

	local trRarityLbl = Instance.new("TextLabel")
	trRarityLbl.Size = UDim2.new(1, -56, 0, 18)
	trRarityLbl.Position = UDim2.new(0, 12, 0, 30)
	trRarityLbl.BackgroundTransparency = 1
	trRarityLbl.FontFace = Constants.GAME_FONT
	trRarityLbl.Text = "Common"
	trRarityLbl.TextColor3 = Color3.fromRGB(220, 226, 236)
	trRarityLbl.TextXAlignment = Enum.TextXAlignment.Left
	trRarityLbl.TextScaled = true
	trRarityLbl.ZIndex = 10
	trRarityLbl.Parent = trHeader
	textOutline(trRarityLbl, 2.2)

	local trCloseBtn = makeButton({
		Name = "CloseRightTroop",
		Text = "X",
		Size = UDim2.fromOffset(34, 34),
		Position = UDim2.new(1, -42, 0.5, -17),
		Color = Color3.fromRGB(246, 78, 86),
		Parent = trHeader,
	})
	trCloseBtn.ZIndex = 11

	local trPortraitBox = Instance.new("Frame")
	trPortraitBox.Size = UDim2.fromOffset(112, 112)
	trPortraitBox.AnchorPoint = Vector2.new(0.5, 0)
	trPortraitBox.Position = UDim2.new(0.5, 0, 0, 62)
	trPortraitBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	trPortraitBox.ClipsDescendants = true
	trPortraitBox.ZIndex = 9
	trPortraitBox.Parent = troopRightPanel
	corner(trPortraitBox, 10)
	borderStroke(trPortraitBox, Color3.fromRGB(12, 14, 20), 3.4)
	local trPortGrad = Instance.new("UIGradient")
	trPortGrad.Rotation = 90
	trPortGrad.Parent = trPortraitBox
	addStudOverlay(trPortraitBox, 16, 0.80, 10, Color3.fromRGB(0, 0, 0))

	local trPortraitImg = Instance.new("ImageLabel")
	trPortraitImg.Size = UDim2.new(1, -10, 1, -10)
	trPortraitImg.Position = UDim2.new(0, 5, 0, 5)
	trPortraitImg.BackgroundTransparency = 1
	trPortraitImg.ScaleType = Enum.ScaleType.Fit
	trPortraitImg.ZIndex = 10
	trPortraitImg.Parent = trPortraitBox

	local trLvlBadge = Instance.new("TextLabel")
	trLvlBadge.Size = UDim2.new(1, -24, 0, 26)
	trLvlBadge.Position = UDim2.new(0, 12, 0, 178)
	trLvlBadge.BackgroundTransparency = 1
	trLvlBadge.FontFace = Constants.GAME_FONT
	trLvlBadge.Text = "Level 1  →  Level 2"
	trLvlBadge.TextColor3 = Color3.fromRGB(255, 234, 102)
	trLvlBadge.TextScaled = true
	trLvlBadge.ZIndex = 10
	trLvlBadge.Parent = troopRightPanel
	textOutline(trLvlBadge, 2.6)

	local trStatsCard = Instance.new("Frame")
	trStatsCard.Size = UDim2.new(1, -24, 0, 102)
	trStatsCard.Position = UDim2.new(0, 12, 0, 206)
	trStatsCard.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	trStatsCard.BackgroundTransparency = 0.38
	trStatsCard.ZIndex = 9
	trStatsCard.Parent = troopRightPanel
	corner(trStatsCard, 10)
	borderStroke(trStatsCard, Color3.fromRGB(48, 58, 82), 2.5)

	local trStatsLayout = Instance.new("UIListLayout")
	trStatsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	trStatsLayout.Padding = UDim.new(0, 3)
	trStatsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	trStatsLayout.Parent = trStatsCard

	local trStatsPad = Instance.new("UIPadding")
	trStatsPad.PaddingLeft = UDim.new(0, 10)
	trStatsPad.PaddingRight = UDim.new(0, 10)
	trStatsPad.PaddingTop = UDim.new(0, 5)
	trStatsPad.PaddingBottom = UDim.new(0, 5)
	trStatsPad.Parent = trStatsCard

	local function makeStatRow(order: number, iconId: string): TextLabel
		local row = Instance.new("Frame")
		row.LayoutOrder = order
		row.Size = UDim2.new(1, 0, 0, 28)
		row.BackgroundTransparency = 1
		row.ZIndex = 10
		row.Parent = trStatsCard

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(26, 26)
		ico.Position = UDim2.new(0, 0, 0.5, -13)
		ico.BackgroundTransparency = 1
		ico.Image = iconId
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 11
		ico.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(1, -34, 1, 0)
		valLbl.Position = UDim2.fromOffset(34, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.FontFace = Constants.GAME_FONT
		valLbl.RichText = true
		valLbl.Text = ": 0"
		valLbl.TextColor3 = Color3.fromRGB(246, 250, 255)
		valLbl.TextXAlignment = Enum.TextXAlignment.Left
		valLbl.TextScaled = true
		valLbl.ZIndex = 11
		valLbl.Parent = row
		textOutline(valLbl, 2.2)

		return valLbl
	end

	local trDmgValLbl = makeStatRow(1, ICONS.StatDmg)
	local trSpdValLbl = makeStatRow(2, ICONS.StatAtkSpd)
	local trRngValLbl = makeStatRow(3, ICONS.StatRange)

	local trUpgradeBtn = makeButton({
		Name = "RightTroopUpgradeBtn",
		Text = "UPGRADE (100)",
		Size = UDim2.new(1, -24, 0, 44),
		Position = UDim2.new(0, 12, 1, -92),
		Color = Color3.fromRGB(88, 236, 98),
		BottomColor = Color3.fromRGB(34, 168, 48),
		OutlineColor = Color3.fromRGB(12, 26, 16),
		Parent = troopRightPanel,
	})
	trUpgradeBtn.ZIndex = 10

	local trPickUpBtn = makeButton({
		Name = "RightTroopPickUpBtn",
		Text = "PICK UP",
		Size = UDim2.new(1, -24, 0, 34),
		Position = UDim2.new(0, 12, 1, -42),
		Color = Color3.fromRGB(72, 178, 255),
		BottomColor = Color3.fromRGB(30, 106, 224),
		OutlineColor = Color3.fromRGB(14, 24, 46),
		Parent = troopRightPanel,
	})
	trPickUpBtn.ZIndex = 10

	local inspectedWorldTroopId: string? = nil
	local lastKnownProfile: any = nil

	local function refreshRightTroopPanel()
		if not inspectedWorldTroopId or not lastKnownProfile then
			troopRightPanel.Visible = false
			return
		end
		local foundEntry: any = nil
		for _, pe in ipairs(lastKnownProfile.PlacedUnits or {}) do
			if pe.Id == inspectedWorldTroopId then
				foundEntry = pe
				break
			end
		end
		if not foundEntry or not Units.ById[foundEntry.UnitId] then
			inspectedWorldTroopId = nil
			troopRightPanel.Visible = false
			return
		end

		local u = Units.ById[foundEntry.UnitId]
		local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
		local curLvl = foundEntry.Level or 1
		local isMax = curLvl >= Constants.MAX_TOWER_LEVEL
		local curSt = Traits.ApplyToStats(Units.GetStatsAtLevel(foundEntry.UnitId, curLvl), foundEntry.TraitId)
		local nextSt = Traits.ApplyToStats(Units.GetStatsAtLevel(foundEntry.UnitId, curLvl + 1), foundEntry.TraitId)
		local tDef = Traits.Get(foundEntry.TraitId)

		trHeaderGrad.Color = ColorSequence.new(pal.Top, pal.Bottom)
		trPortGrad.Color = ColorSequence.new(pal.Top, pal.Bottom)
		trNameLbl.Text = u.Name
		trRarityLbl.Text = if tDef then (u.Rarity .. "  -  " .. tDef.Name) else u.Rarity
		trRarityLbl.TextColor3 = if tDef then tDef.Color else (Units.RarityColors[u.Rarity] or Color3.fromRGB(255, 255, 255))
		trPortraitImg.Image = u.Icon

		if isMax then
			trLvlBadge.Text = string.format("Level %d (MAX)", curLvl)
			trDmgValLbl.Text = ":  " .. Constants.FormatNumber(curSt.Damage)
			trSpdValLbl.Text = string.format(":  %.2fs", curSt.Cooldown)
			trRngValLbl.Text = string.format(":  %d", math.floor(curSt.Range))
			trUpgradeBtn.Text = "MAX LEVEL"
			addButtonGradient(trUpgradeBtn, Color3.fromRGB(168, 176, 192), Color3.fromRGB(108, 116, 132))
		else
			local cost = curSt.UpgradeCost
			local canAfford = (lastKnownProfile.Coins or 0) >= cost
			trLvlBadge.Text = string.format("Lv.%d  →  Lv.%d", curLvl, curLvl + 1)
			trDmgValLbl.Text = string.format(':  %s  →  <font color="#74FF7E">%s</font>',
				Constants.FormatNumber(curSt.Damage), Constants.FormatNumber(nextSt.Damage))
			trSpdValLbl.Text = string.format(':  %.2fs  →  <font color="#74FF7E">%.2fs</font>',
				curSt.Cooldown, nextSt.Cooldown)
			trRngValLbl.Text = string.format(':  %d  →  <font color="#74FF7E">%d</font>',
				math.floor(curSt.Range), math.floor(nextSt.Range))
			trUpgradeBtn.Text = "UPGRADE  " .. Constants.FormatNumber(cost) .. " C"
			if canAfford then
				addButtonGradient(trUpgradeBtn, Color3.fromRGB(88, 236, 98), Color3.fromRGB(34, 168, 48))
			else
				addButtonGradient(trUpgradeBtn, Color3.fromRGB(158, 166, 182), Color3.fromRGB(102, 110, 126))
			end
		end
	end

	trCloseBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		inspectedWorldTroopId = nil
		troopRightPanel.Visible = false
		if callbacks.OnCloseRightInspector then
			callbacks.OnCloseRightInspector()
		end
	end)
	trUpgradeBtn.MouseButton1Click:Connect(function()
		if inspectedWorldTroopId then
			callbacks.OnAction("UpgradePlacedUnit", inspectedWorldTroopId)
		end
	end)
	trPickUpBtn.MouseButton1Click:Connect(function()
		if inspectedWorldTroopId then
			local id = inspectedWorldTroopId
			inspectedWorldTroopId = nil
			troopRightPanel.Visible = false
			if callbacks.OnCloseRightInspector then
				callbacks.OnCloseRightInspector()
			end
			callbacks.OnAction("RemovePlotUnit", id)
		end
	end)

	-- ============================================================
	-- CENTER-POP SPRING MODAL ANIMATOR + CINEMA FOCUS (SOFT BLUR + HIDE SURROUNDING HUD!)
	-- ============================================================
	local allModals = { indexModal, rewardsModal, offlineModal, leaderShopModal, alchemyModal, weaponShopModal, unitSellModal, partyModal, backpackModal, areasModal, storeModal, settingsModal }
	-- CRITICAL: Mark every opaque modal & scroll container Active=true so clicks inside NEVER pass through to modalBackdrop!
	for _, m in ipairs(allModals) do
		m.Active = true
	end
	troopRightPanel.Active = true
	indexScroll.Active = true
	troopsScroll.Active = true
	local currentModal: Frame? = nil

	local tutorialLockActive = false
	local tutorialShowHotbar = true
	local function isHudItemAllowedByTutorial(obj: GuiObject): boolean
		if not tutorialLockActive then return true end
		if obj == lobbyLeft or obj == lobbyTopCenter or obj == backpackBtn then
			return false
		end
		if obj == lobbyPartyBar then
			return tutorialShowHotbar
		end
		return true
	end

	-- Rest & off-screen tucked positions for all surrounding HUD panels (zero HUD clutter while focused on a menu!)
	local hudFocusPanels: { { Obj: GuiObject, RestPos: UDim2, HiddenPos: UDim2 } } = {
		{ Obj = lobbyLeft,      RestPos = lobbyLeft.Position,      HiddenPos = UDim2.new(0, -240, 0.44, 0) },
		{ Obj = lobbyTopCenter, RestPos = lobbyTopCenter.Position, HiddenPos = UDim2.new(0.5, 0, 0, -140) },
		{ Obj = settingsBtn,    RestPos = settingsBtn.Position,    HiddenPos = UDim2.new(1, 96, 0, -44) },
		{ Obj = lobbyPartyBar,  RestPos = lobbyPartyBar.Position,  HiddenPos = UDim2.new(0.5, 0, 1, 130) },
		{ Obj = backpackBtn,    RestPos = backpackBtn.Position,    HiddenPos = UDim2.new(0.5, 0, 1, 130) },
		{ Obj = statsStack,     RestPos = statsStack.Position,     HiddenPos = UDim2.new(0, -310, 1, -14) },
	}
	local statsPeekToken = 0

	local function peekStatsStackDuringModal()
		if currentModal == nil then return end
		statsPeekToken += 1
		local myToken = statsPeekToken
		statsStack.Visible = true
		TweenService:Create(statsStack, TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 18, 1, -14),
		}):Play()
		task.delay(2.2, function()
			if statsPeekToken == myToken and currentModal ~= nil then
				local tw = TweenService:Create(statsStack, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = UDim2.new(0, -310, 1, -14),
				})
				tw:Play()
				tw.Completed:Connect(function()
					if statsPeekToken == myToken and currentModal ~= nil then
						statsStack.Visible = false
					end
				end)
			end
		end)
	end

	local function setHudFocusMode(modalOpen: boolean)
		SprintController.SetModalOpen(modalOpen)
		statsPeekToken += 1
		local myToken = statsPeekToken
		for _, item in ipairs(hudFocusPanels) do
			if modalOpen then
				local tw = TweenService:Create(item.Obj, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = item.HiddenPos,
				})
				tw:Play()
				tw.Completed:Connect(function()
					if currentModal ~= nil and (item.Obj ~= statsStack or statsPeekToken == myToken) then
						item.Obj.Visible = false
					end
				end)
			else
				if isHudItemAllowedByTutorial(item.Obj) then
					item.Obj.Visible = true
					TweenService:Create(item.Obj, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
						Position = item.RestPos,
					}):Play()
				else
					item.Obj.Visible = false
				end
			end
		end

		-- Also hide Troop Right Inspector & pause Tutorial floating box while focused on any center modal
		if modalOpen and troopRightPanel.Visible then
			inspectedWorldTroopId = nil
			troopRightPanel.Visible = false
			if callbacks.OnCloseRightInspector then
				callbacks.OnCloseRightInspector()
			end
		end
		local tutGui = playerGui:FindFirstChild("TutorialStudGuide")
		if tutGui and tutGui:IsA("ScreenGui") then
			tutGui.Enabled = not modalOpen
		end
	end

	local function getModalCenterPosition(): UDim2
		local topInset = GuiService:GetGuiInset().Y
		return UDim2.new(0.5, 0, 0.5, -math.floor(topInset * 0.5))
	end

	local function getResponsiveModalScale(m: Frame): number
		local vp = gui.AbsoluteSize
		if vp.X <= 1 or vp.Y <= 1 then return 1.18 end
		local topInset = GuiService:GetGuiInset().Y
		local fullH = vp.Y + topInset
		-- Bold, commanding center-screen presence (~76% screen height, max 88% width) on desktop, smooth shrink on mobile!
		local sx = (vp.X * 0.88) / math.max(1, m.Size.X.Offset)
		local sy = (fullH * 0.76) / math.max(1, m.Size.Y.Offset)
		return math.clamp(math.min(sx, sy), 0.58, 1.38)
	end

	local function getRightInspectorScale(): number
		local vp = gui.AbsoluteSize
		if vp.X <= 1 or vp.Y <= 1 then return 1.0 end
		local topInset = GuiService:GetGuiInset().Y
		local fullH = vp.Y + topInset
		local sx = (vp.X * 0.42) / 274
		local sy = (fullH * 0.80) / 412
		return math.clamp(math.min(sx, sy), 0.56, 1.04)
	end

	local function applyResponsiveHudScale()
		local vp = gui.AbsoluteSize
		if vp.X <= 1 or vp.Y <= 1 then return end

		-- Auto-shrink smoothly on phones & small aspect ratios so Nav Grid & Currency Stack NEVER collide!
		-- Left side total native height = 270 (lobbyLeft) + 224 (statsStack) + 36 spacing = 530px!
		local fitH = (vp.Y * 0.86) / 530
		local fitW = (vp.X * 0.92) / 1180
		local autoScale = math.clamp(math.min(fitH, fitW), 0.44, 1.0)
		local desired = math.clamp(autoScale * userUiScale, 0.38, 1.30)

		-- Hard anti-overlap ceiling for the left column (NavGrid + StatsStack always keep >= 14px gap!)
		local maxSafeLeft = math.clamp((vp.Y - 26) / 508, 0.40, 1.25)
		local leftScale = math.min(desired, maxSafeLeft)

		lobbyLeftScale.Scale = leftScale
		statsStackScale.Scale = leftScale
		topCenterScale.Scale = math.clamp(desired, 0.50, 1.15)

		currentHotbarScale = math.clamp(desired, 0.50, 1.20)
		partyBarScale.Scale = currentHotbarScale
		bpScale.Scale = currentHotbarScale

		currentSettingsScale = math.clamp(desired, 0.56, 1.15)
		settingsScale.Scale = currentSettingsScale

		-- Keep Backpack [G] sitting neatly above the scaled 6-slot Hotbar!
		local hotbarH = math.floor(68 * currentHotbarScale)
		backpackBtn.Position = UDim2.new(0.5, 0, 1, -(hotbarH + 14))
	end
	applyResponsiveHudScaleRef = applyResponsiveHudScale
	task.defer(applyResponsiveHudScale)

	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		applyResponsiveHudScale()
		if currentModal and currentModal.Visible then
			currentModal.Position = getModalCenterPosition()
			ensureModalScale(currentModal).Scale = getResponsiveModalScale(currentModal)
		end
		if troopRightPanel.Visible then
			trScale.Scale = getRightInspectorScale()
		end
	end)

	local function updateBackdrop(show: boolean)
		setHudFocusMode(show)
		if show then
			modalBackdrop.BackgroundTransparency = 1 -- NEVER dim the background world!
			modalBackdrop.Visible = true
			menuBlur.Enabled = true
			TweenService:Create(menuBlur, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = 15,
			}):Play()
		else
			local tw = TweenService:Create(menuBlur, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = 0,
			})
			tw:Play()
			tw.Completed:Connect(function()
				if currentModal == nil then
					menuBlur.Enabled = false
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
		local tw = TweenService:Create(sc, TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = sc.Scale * 0.80 })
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
	closeAllModalsRef = closeAllModals

	local function openModalAnimated(m: Frame)
		if tutorialLockActive and m ~= settingsModal then
			return -- Strict Tutorial Lock: keep player focused on tutorial steps!
		end
		if currentModal == m and m.Visible then return end
		for _, other in ipairs(allModals) do
			if other ~= m then closeModalInstant(other) end
		end
		currentModal = m
		-- True physical screen center (compensating for Roblox Topbar GuiInset!) + generous responsive scale!
		m.AnchorPoint = Vector2.new(0.5, 0.5)
		m.Position = getModalCenterPosition()
		local targetScale = getResponsiveModalScale(m)
		local sc = ensureModalScale(m)
		sc.Scale = targetScale * 0.72
		m.Visible = true
		SoundController.PlayModalOpen()
		updateBackdrop(true)
		TweenService:Create(sc, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale }):Play()
	end

	-- Wire Scrollable Bento-Grid Area Tiles (Single direct click = instant teleport!)
	for rIdx, rowSpec in ipairs(areaRows) do
		local rowFrame = Instance.new("Frame")
		rowFrame.Name = "AreaRow_" .. tostring(rIdx)
		rowFrame.LayoutOrder = rIdx
		rowFrame.Size = UDim2.new(1, 0, 0, rowSpec.Height)
		rowFrame.BackgroundTransparency = 1
		rowFrame.ZIndex = 8
		rowFrame.Parent = areasScroll

		local totalWeight = 0
		for _, t in ipairs(rowSpec.Tiles) do
			totalWeight += t.Weight
		end
		local gapPx = 10
		local totalGap = gapPx * math.max(0, #rowSpec.Tiles - 1)
		local accWeight = 0

		for tIdx, tile in ipairs(rowSpec.Tiles) do
			local fracW = tile.Weight / math.max(1, totalWeight)
			local startFrac = accWeight / math.max(1, totalWeight)
			accWeight += tile.Weight

			local btn = Instance.new("TextButton")
			btn.Name = "Area_" .. tile.Id
			btn.Size = UDim2.new(fracW, -totalGap * fracW, 1, 0)
			btn.Position = UDim2.new(startFrac, (tIdx - 1) * gapPx - startFrac * totalGap, 0, 0)
			btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			btn.Text = ""
			btn.AutoButtonColor = true
			btn.ClipsDescendants = true
			btn.ZIndex = 9
			btn.Parent = rowFrame
			corner(btn, 10)
			borderStroke(btn, Color3.fromRGB(10, 12, 18), 3.6)
			addButtonGradient(btn, tile.TopCol, tile.BotCol)
			addStudOverlay(btn, 18, 0.78, 10, Color3.fromRGB(0, 0, 0))

			local isWide = (tile.Weight >= 2)
			if isWide then
				-- Horizontal showcase layout for wide featured tiles (e.g. RAID!)
				local ico = Instance.new("ImageLabel")
				ico.Size = UDim2.fromOffset(72, 72)
				ico.Position = UDim2.new(0, 22, 0.5, -36)
				ico.BackgroundTransparency = 1
				ico.Image = tile.Icon
				ico.ScaleType = Enum.ScaleType.Fit
				ico.ZIndex = 11
				ico.Parent = btn

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -118, 0, 48)
				lbl.Position = UDim2.new(0, 106, 0.5, -24)
				lbl.BackgroundTransparency = 1
				lbl.FontFace = Constants.GAME_FONT
				lbl.Text = tile.Title
				lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.TextScaled = true
				lbl.ZIndex = 11
				lbl.Parent = btn
				textOutline(lbl, 3.4)
			else
				-- Crisp Icon-Top + Bold Label-Bottom square card layout!
				local ico = Instance.new("ImageLabel")
				ico.Size = UDim2.fromOffset(54, 54)
				ico.Position = UDim2.new(0.5, -27, 0, 8)
				ico.BackgroundTransparency = 1
				ico.Image = tile.Icon
				ico.ScaleType = Enum.ScaleType.Fit
				ico.ZIndex = 11
				ico.Parent = btn

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -14, 0, 28)
				lbl.Position = UDim2.new(0, 7, 1, -34)
				lbl.BackgroundTransparency = 1
				lbl.FontFace = Constants.GAME_FONT
				lbl.Text = tile.Title
				lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
				lbl.TextScaled = true
				lbl.ZIndex = 11
				lbl.Parent = btn
				textOutline(lbl, 2.8)
			end

			local sc = Instance.new("UIScale")
			sc.Scale = 1
			sc.Parent = btn
			btn.MouseEnter:Connect(function()
				TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.04 }):Play()
			end)
			btn.MouseLeave:Connect(function()
				TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
			end)
			btn.MouseButton1Down:Connect(function()
				TweenService:Create(sc, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.94 }):Play()
			end)
			btn.MouseButton1Up:Connect(function()
				TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.02 }):Play()
			end)
			btn.MouseButton1Click:Connect(function()
				SoundController.PlayClick()
				closeAllModals()
				callbacks.OnAction("TeleportArea", tile.Id)
			end)
		end
	end

	-- Nav & Modal Wiring
	equipBestBtn.MouseButton1Click:Connect(function()
		callbacks.OnAction("EquipBest")
	end)
	backToBaseBtn.MouseButton1Click:Connect(function()
		closeAllModals()
		callbacks.OnAction("TeleportArea", "MyPlot")
	end)
	modalBackdrop.MouseButton1Click:Connect(function()
		if currentModal == offlineModal then
			return -- Force explicit KEEP EARNINGS / DOUBLE IT! / X click on Offline Earnings!
		end
		if currentModal and currentModal.Visible then
			local mLoc = game:GetService("UserInputService"):GetMouseLocation()
			local inset = game:GetService("GuiService"):GetGuiInset()
			local mx, my = mLoc.X, mLoc.Y - inset.Y
			local pos = currentModal.AbsolutePosition
			local sz = currentModal.AbsoluteSize
			if mx >= pos.X and mx <= pos.X + sz.X and my >= pos.Y and my <= pos.Y + sz.Y then
				return -- Click was INSIDE the open modal (or its right sidebar!) — never close!
			end
		end
		closeAllModals()
	end)

	indexNavBtn.MouseButton1Click:Connect(function()
		if currentModal == indexModal then closeAllModals() else openModalAnimated(indexModal) end
	end)
	rewardsNavBtn.MouseButton1Click:Connect(function()
		if currentModal == rewardsModal then closeAllModals() else openModalAnimated(rewardsModal) end
	end)
	unitsNavBtn.MouseButton1Click:Connect(function()
		if currentModal == partyModal then closeAllModals() else openModalAnimated(partyModal) end
	end)
	backpackBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClick()
		if currentModal == backpackModal then closeAllModals() else openModalAnimated(backpackModal) end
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
	pClose.MouseButton1Click:Connect(closeAllModals)
	bpClose.MouseButton1Click:Connect(closeAllModals)
	aClose.MouseButton1Click:Connect(closeAllModals)
	sClose.MouseButton1Click:Connect(closeAllModals)
	setClose.MouseButton1Click:Connect(closeAllModals)

	local offlineAutoShown = false
	local offlineWaitingLaunch = false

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
		lbl.FontFace = Constants.GAME_FONT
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
		partyBarScale.Scale = currentHotbarScale * 1.07
		TweenService:Create(partyBarScale, TweenInfo.new(0.28, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = currentHotbarScale }):Play()
	end

	function api.OpenParty()
		openModalAnimated(partyModal)
	end

	function api.OpenRewards()
		openModalAnimated(rewardsModal)
	end

	function api.OpenBackpack()
		openModalAnimated(backpackModal)
	end

	function api.OpenLeaderShop(mode: ("Shop" | "Podium")?)
		leaderShopHub.SetMode(if mode == "Podium" then "Podium" else "Shop")
		openModalAnimated(leaderShopModal)
	end

	function api.ShowLeaderRollReveal(cartId: string, results: any)
		if currentModal ~= leaderShopModal then
			leaderShopHub.SetMode("Shop")
			openModalAnimated(leaderShopModal)
		end
		leaderShopHub.ShowRollReveal(cartId, results)
	end

	function api.OpenAlchemy()
		if lastKnownProfile then
			alchemyHub.Render(lastKnownProfile)
		end
		openModalAnimated(alchemyModal)
	end

	function api.ShowTraitRerollResult(targetId: string, traitId: string)
		alchemyHub.PlayRerollReveal(targetId, traitId)
	end

	function api.OpenWeaponShop()
		if lastKnownProfile then
			weaponShopHub.Render(lastKnownProfile)
		end
		openModalAnimated(weaponShopModal)
	end

	function api.OpenUnitSell()
		if lastKnownProfile then
			unitSellHub.Render(lastKnownProfile)
		end
		openModalAnimated(unitSellModal)
	end

	function api.ToggleBackpack()
		if currentModal == backpackModal and backpackModal.Visible then
			closeAllModals()
		else
			openModalAnimated(backpackModal)
		end
	end

	local lastHotbarKey = "__INIT__"
	local lastTroopsKey = "__INIT__"
	local lastBackpackKey = "__INIT__"
	local hotbarSlotRefs: { [number]: { Btn: TextButton, Scale: UIScale, Stroke: UIStroke, BaseStrokeCol: Color3 } } = {}
	local activeHotbarSlot: number? = nil

	local function selectTroopInspector(entry: any?, _spotIdx: number?)
		for _, ch in ipairs(inspViewportHolder:GetChildren()) do ch:Destroy() end
		if not entry or not Units.ById[entry.UnitId] then
			selectedPlacedId = nil
			selectedPlacedIsMax = false
			inspName.Text = "No Troop Selected"
			inspRarity.Text = "Hold a unit from Hotbar & place in battle!"
			inspRarity.TextColor3 = Color3.fromRGB(168, 184, 212)
			inspLevelText.Text = ""
			inspStatsLbl.Text = "DMG: -\nSPD: -   •   RNG: -"
			inspUpgradeBtn.Visible = false
			inspPickUpBtn.Visible = false
			return
		end
		selectedPlacedId = entry.Id
		local u = Units.ById[entry.UnitId]
		local curLvl = entry.Level or 1
		local isMax = curLvl >= Constants.MAX_TOWER_LEVEL
		selectedPlacedIsMax = isMax

		local st = Traits.ApplyToStats(Units.GetStatsAtLevel(entry.UnitId, curLvl), entry.TraitId)
		local nextSt = Traits.ApplyToStats(Units.GetStatsAtLevel(entry.UnitId, curLvl + 1), entry.TraitId)
		local tDef = Traits.Get(entry.TraitId)

		inspName.Text = u.Name
		inspRarity.Text = if tDef then (string.upper(u.Rarity) .. "  -  " .. string.upper(tDef.Name)) else string.upper(u.Rarity)
		inspRarity.TextColor3 = if tDef then tDef.Color else (Units.RarityColors[u.Rarity] or Color3.fromRGB(255, 255, 255))

		if isMax then
			inspLevelText.Text = string.format("Level %d  (MAX)", curLvl)
			inspLevelText.TextColor3 = Color3.fromRGB(210, 222, 240)
			inspStatsLbl.Text = string.format(
				"DMG: %s\nSPD: %.2fs   •   RNG: %d",
				Constants.FormatNumber(st.Damage),
				st.Cooldown,
				math.floor(st.Range)
			)
			inspUpgradeBtn.Text = "MAXED"
			inspUpgradeBtn.AutoButtonColor = false
			addButtonGradient(inspUpgradeBtn, Color3.fromRGB(172, 180, 194), Color3.fromRGB(108, 116, 132))
			local stStroke = inspUpgradeBtn:FindFirstChildOfClass("UIStroke")
			if stStroke then stStroke.Color = Color3.fromRGB(48, 54, 66) end
		else
			inspLevelText.Text = string.format("Level %d  →  %d", curLvl, curLvl + 1)
			inspLevelText.TextColor3 = Color3.fromRGB(255, 226, 78)
			inspStatsLbl.Text = string.format(
				'DMG: %s → <font color="#74FF7E">%s</font>\nSPD: %.2fs → <font color="#74FF7E">%.2fs</font>  •  RNG: %d → <font color="#74FF7E">%d</font>',
				Constants.FormatNumber(st.Damage),
				Constants.FormatNumber(nextSt.Damage),
				st.Cooldown,
				nextSt.Cooldown,
				math.floor(st.Range),
				math.floor(nextSt.Range)
			)
			inspUpgradeBtn.Text = "UPGRADE " .. Constants.FormatNumber(st.UpgradeCost)
			inspUpgradeBtn.AutoButtonColor = true
			addButtonGradient(inspUpgradeBtn, Color3.fromRGB(255, 224, 58), Color3.fromRGB(228, 152, 16))
			local stStroke = inspUpgradeBtn:FindFirstChildOfClass("UIStroke")
			if stStroke then stStroke.Color = Color3.fromRGB(42, 26, 6) end
		end

		inspUpgradeBtn.Visible = true
		inspPickUpBtn.Visible = true
		createHeroPortrait(inspViewportHolder, entry.UnitId, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), false, 9)
	end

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

	-- Reusable Screen-Space PNG Burst -> Hover -> Swoop directly into HUD Currency GUI (Coins / Gems / BossHearts!)
	-- No "+nominal" text: pure lively burst of PNG icons, pause, then curved swoop into the HUD icon + count-up SFX + Buy Money SFX at finish!
	function api.PlayCurrencyBurstToHUD(currencyKey: string, totalAmount: number, worldOrigin: Vector3?, iconCount: number?)
		local tr = trackersByKey[currencyKey]
		if not tr or totalAmount <= 0 then return end

		-- If player claimed currency while focused inside a modal (e.g. Rewards), briefly peek the currency stack so coins swoop cleanly into it!
		if currentModal ~= nil then
			peekStatsStackDuringModal()
		end

		local count = math.clamp(iconCount or 14, 1, 22)
		api.ReserveCurrencyPickup(currencyKey, totalAmount)
		SoundController.PlayBuyMoney()

		-- Project 3D world origin to 2D screen coordinates (fallback to center of viewport!)
		local vpSize = gui.AbsoluteSize
		local startX = vpSize.X * 0.5
		local startY = vpSize.Y * 0.52
		local cam = workspace.CurrentCamera
		if cam and worldOrigin then
			local sp, onScreen = cam:WorldToViewportPoint(worldOrigin)
			if onScreen and sp.Z > 0 then
				startX = math.clamp(sp.X, 90, math.max(120, vpSize.X - 90))
				startY = math.clamp(sp.Y, 90, math.max(120, vpSize.Y - 120))
			end
		end

		local baseChunk = math.floor(totalAmount / count)
		local remainder = totalAmount - baseChunk * count
		local arrivedCount = 0

		for i = 1, count do
			local chunkVal = baseChunk + (if i <= remainder then 1 else 0)
			task.spawn(function()
				local sz = math.random(38, 52)
				local ico = Instance.new("ImageLabel")
				ico.Name = "BurstIcon_" .. currencyKey
				ico.AnchorPoint = Vector2.new(0.5, 0.5)
				ico.Size = UDim2.fromOffset(sz, sz)
				ico.Position = UDim2.fromOffset(startX, startY)
				ico.BackgroundTransparency = 1
				ico.Image = tr.IconImage
				ico.ScaleType = Enum.ScaleType.Fit
				ico.Rotation = math.random(-22, 22)
				ico.ZIndex = 25
				ico.Parent = currencyBurstLayer

				local sc = Instance.new("UIScale")
				sc.Scale = 0.15
				sc.Parent = ico

				-- Stage 1: Explosive radial burst outward with elastic pop!
				local angle = ((i - 1) / count) * math.pi * 2 + (math.random() - 0.5) * 0.42
				local dist = 65 + math.random() * 95
				local burstX = math.clamp(startX + math.cos(angle) * dist, 40, math.max(60, vpSize.X - 40))
				local burstY = math.clamp(startY + math.sin(angle) * dist * 0.85 - 18, 40, math.max(60, vpSize.Y - 40))

				TweenService:Create(sc, TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.05 }):Play()
				TweenService:Create(ico, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					Position = UDim2.fromOffset(burstX, burstY),
					Rotation = ico.Rotation + math.random(-35, 35),
				}):Play()

				-- Stage 2: Brief juicy float/hover pause before swooping into the GUI!
				local pauseDur = 0.24 + (i - 1) * 0.022 + math.random() * 0.04
				local tPause0 = os.clock()
				while ico.Parent and os.clock() - tPause0 < pauseDur do
					local elapsed = os.clock() - tPause0
					if elapsed > 0.22 then
						local bob = math.sin((elapsed - 0.22) * 14 + i) * 3.5
						ico.Position = UDim2.fromOffset(burstX, burstY + bob)
					end
					RunService.RenderStepped:Wait()
				end
				if not ico.Parent then return end

				-- Stage 3: Curved quadratic Bezier swoop straight into the target Currency Icon on the HUD!
				local fromPos = Vector2.new(ico.Position.X.Offset, ico.Position.Y.Offset)
				local sideSign = if i % 2 == 0 then 1 else -1
				local flyDur = 0.34 + math.random() * 0.08
				local tFly0 = os.clock()
				local lastTrailAt = 0

				while ico.Parent do
					local a = math.clamp((os.clock() - tFly0) / flyDur, 0, 1)
					-- Snappy accelerating pull into HUD icon
					local ease = a * a * (1.3 - 0.3 * a)

					local targetAbs = tr.IconWrap.AbsolutePosition + tr.IconWrap.AbsoluteSize * 0.5
					local targetVec = Vector2.new(targetAbs.X, targetAbs.Y)
					local dir = targetVec - fromPos
					local perp = Vector2.new(-dir.Y, dir.X)
					if perp.Magnitude > 1 then
						perp = perp.Unit * (math.min(130, dir.Magnitude * 0.28) * sideSign)
					end
					local ctrl = fromPos:Lerp(targetVec, 0.45) + perp

					local p1 = fromPos:Lerp(ctrl, ease)
					local p2 = ctrl:Lerp(targetVec, ease)
					local cur = p1:Lerp(p2, ease)

					ico.Position = UDim2.fromOffset(cur.X, cur.Y)
					ico.Rotation += 6 * sideSign
					if a > 0.72 then
						local sh = (a - 0.72) / 0.28
						sc.Scale = math.max(0.35, 1.05 - sh * 0.70)
					end

					-- Subtle crisp white trail dots along the swoop curve!
					local nowT = os.clock()
					if nowT - lastTrailAt >= 0.032 and a < 0.90 then
						lastTrailAt = nowT
						local dot = Instance.new("Frame")
						dot.AnchorPoint = Vector2.new(0.5, 0.5)
						dot.Size = UDim2.fromOffset(10, 10)
						dot.Position = UDim2.fromOffset(cur.X, cur.Y)
						dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						dot.BackgroundTransparency = 0.22
						dot.BorderSizePixel = 0
						dot.ZIndex = 24
						dot.Parent = currencyBurstLayer
						corner(dot, 6)
						local tw = TweenService:Create(dot, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Size = UDim2.fromOffset(2, 2),
							BackgroundTransparency = 1,
						})
						tw:Play()
						tw.Completed:Connect(function()
							if dot.Parent then dot:Destroy() end
						end)
					end

					if a >= 1 then break end
					RunService.RenderStepped:Wait()
				end

				if ico.Parent then ico:Destroy() end

				-- Stage 4: Absorbed into Currency GUI! Count up + BOING!
				arrivedCount += 1
				if chunkVal > 0 then
					api.DeliverCurrencyChunk(currencyKey, chunkVal)
				end

				-- Final icon arrived -> extra juicy celebratory HUD pop!
				if arrivedCount >= count then
					TweenService:Create(tr.RowScale, TweenInfo.new(0.10, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.28 }):Play()
					TweenService:Create(tr.IconScale, TweenInfo.new(0.10, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.38 }):Play()
					task.delay(0.12, function()
						TweenService:Create(tr.RowScale, TweenInfo.new(0.32, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
						TweenService:Create(tr.IconScale, TweenInfo.new(0.32, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
					end)
				end
			end)
		end
	end

	function api.RenderBattleState(_b: any)
		-- Castle HP is rendered cleanly in-world above BaseCastle (no top HUD hologram!)
	end

	function api.SelectWorldTroop(placedId: string?)
		inspectedWorldTroopId = placedId
		if placedId then
			refreshRightTroopPanel()
			if not troopRightPanel.Visible then
				local targetScale = getRightInspectorScale()
				trScale.Scale = targetScale * 0.80
				troopRightPanel.Visible = true
				TweenService:Create(trScale, TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale }):Play()
			end
		else
			troopRightPanel.Visible = false
		end
	end

	function api.RenderState(state: any)
		local profile = state.Profile
		if not profile then return end
		lastKnownProfile = profile
		if inspectedWorldTroopId then
			refreshRightTroopPanel()
		end

		local char = player.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local originPos: Vector3? = if hrp and hrp:IsA("BasePart") then hrp.Position + Vector3.new(0, 1.2, 0) else nil

		local function syncCurrency(key: string, tr: CurrencyTracker, newVal: number)
			if tr.Initialized and tr.Deferred == 0 and newVal > tr.ServerValue then
				local delta = newVal - tr.ServerValue
				local burstCount = math.clamp(math.floor(10 + math.log10(math.max(10, delta)) * 2.2), 10, 16)
				api.PlayCurrencyBurstToHUD(key, delta, originPos, burstCount)
			end
			updateCurrencyTracker(tr, newVal)
		end

		syncCurrency("BossHearts", bossHeartsRow, profile.BossHearts or 0)
		syncCurrency("Gems", gemsRow, profile.Gems or 0)
		syncCurrency("Coins", lobbyCoinsRow, profile.Coins or 0)

		local ownedMap = profile.OwnedUnits or {}
		local levelsMap = profile.UnitLevels or {}
		local discoveredMap = profile.DiscoveredUnits or {}
		local invUnits = profile.InventoryUnits or {}
		local hbIds = profile.HotbarIds or {}
		local placedUnits = profile.PlacedUnits or {}

		local invById: { [string]: any } = {}
		for _, inst in ipairs(invUnits) do
			invById[inst.InstanceId] = inst
		end

		-- Update Index Modal cards, Discovered count & +5% Luck Milestone Bar!
		local discoveredCount = 0
		for _, unit in ipairs(Units.List) do
			local isDiscovered = discoveredMap[unit.Id] == true or (ownedMap[unit.Id] or 0) > 0
			if isDiscovered then
				discoveredCount += 1
			end
			local iref = indexCardRefs[unit.Id]
			if iref then
				if isDiscovered then
					iref.Portrait.ImageColor3 = Color3.fromRGB(255, 255, 255)
					iref.NameLbl.Text = unit.Name
				else
					iref.Portrait.ImageColor3 = Color3.fromRGB(0, 0, 0)
					iref.NameLbl.Text = "???"
				end
			end
		end
		idxCountLbl.Text = string.format("%d/%d", discoveredCount, #Units.List)
		local milestones = math.floor(discoveredCount / 5)
		local curLuckPct = milestones * 5
		local nextTarget = math.min(#Units.List, (milestones + 1) * 5)
		idxMilestoneTitle.Text = string.format("Find 5 heroes for +5%% Luck  (now +%d%%)", curLuckPct)
		idxBarLbl.Text = string.format("%d/%d", discoveredCount, nextTarget)
		local fillRatio = if discoveredCount >= #Units.List then 1 else math.clamp((discoveredCount - milestones * 5) / math.max(1, nextTarget - milestones * 5), 0, 1)
		idxBarFill.Size = UDim2.fromScale(fillRatio, 1)

		-- Update 4-Tab Rewards Center (Login Streak, Playtime 5m->2h, Daily & Weekly Quests!)
		rewardsHub.UpdateState(profile, state.ServerUnixTime)
		-- Update Leader Shop, Weapon Shop & Unit Sell Shop!
		leaderShopHub.UpdateState(profile)
		weaponShopHub.Render(profile)
		unitSellHub.Render(profile)

		-- Trigger Offline Earnings Welcome-Back Popup ONCE after LoadingScreen clears (ONLY if Tutorial is done!)
		local off = state.OfflineEarnings
		if off and type(off.Coins) == "number" and off.Coins > 0 and profile.TutorialCompleted == true then
			offlinePopup.SetOffer(off.Coins, off.ElapsedSeconds or 0)
			if not offlineAutoShown and not offlineWaitingLaunch then
				offlineWaitingLaunch = true
				task.spawn(function()
					local deadline = os.clock() + 8.0
					while os.clock() < deadline do
						local doneAttr = player:GetAttribute("LoadingScreenDone") == true
						local lsGui = playerGui:FindFirstChild("RollHeroesLoadingScreen")
						if doneAttr or lsGui == nil then
							break
						end
						task.wait(0.15)
					end
					task.wait(0.20)
					if not offlineAutoShown and lastKnownProfile and lastKnownProfile.TutorialCompleted == true then
						offlineAutoShown = true
						openModalAnimated(offlineModal)
					end
				end)
			end
		elseif currentModal == offlineModal then
			-- Server cleared pending offline offer (e.g., 2x Robux purchase succeeded) -> close popup!
			closeAllModals()
		end

		-- ============================================================
		-- 1. REBUILD MY TROOPS MODAL (Deployed Battle Units ONLY!)
		-- ============================================================
		local tKeyParts = {}
		for _, pe in ipairs(placedUnits) do
			table.insert(tKeyParts, pe.Id .. ":" .. pe.UnitId .. ":" .. tostring(pe.Level) .. ":" .. tostring(pe.TraitId or ""))
		end
		local troopsKey = table.concat(tKeyParts, ",")
		if troopsKey ~= lastTroopsKey then
			lastTroopsKey = troopsKey
			troopsCountLbl.Text = string.format("%d / %d Troops on Battle", #placedUnits, Constants.MAX_PLACED_UNITS)
			for _, ch in ipairs(troopsScroll:GetChildren()) do
				if ch:IsA("GuiObject") then ch:Destroy() end
			end
			local stillFound: any = nil
			local stillIdx = 1
			for idx, pe in ipairs(placedUnits) do
				local u = Units.ById[pe.UnitId]
				if u then
					if pe.Id == selectedPlacedId then
						stillFound = pe
						stillIdx = idx
					end
					local card = Instance.new("TextButton")
					card.LayoutOrder = idx
					card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					card.Text = ""
					card.ClipsDescendants = true
					card.ZIndex = 8
					card.Parent = troopsScroll
					corner(card, 10)
					local pal = Units.RarityCardPalettes[u.Rarity] or Units.RarityCardPalettes.Common
					addButtonGradient(card, pal.Top, pal.Bottom)
					addCardSunburst(card, pal.Ray, 0.80)
					addStudOverlay(card, 16, 0.82, 10, Color3.fromRGB(0, 0, 0))
					borderStroke(card, Units.RarityColors[u.Rarity], 3)

					local nm = Instance.new("TextLabel")
					nm.Size = UDim2.new(1, -6, 0, 20); nm.Position = UDim2.new(0, 3, 0, 2)
					nm.BackgroundTransparency = 1; nm.FontFace = Constants.GAME_FONT; nm.Text = u.Name
					nm.TextColor3 = Color3.fromRGB(255, 255, 255); nm.TextScaled = true; nm.ZIndex = 9; nm.Parent = card
					textOutline(nm, 2.2)

					createHeroPortrait(card, pe.UnitId, UDim2.new(1, -8, 0, 74), UDim2.new(0, 4, 0, 22), false, 9)

					local lv = Instance.new("TextLabel")
					lv.Size = UDim2.new(1, -6, 0, 22); lv.Position = UDim2.new(0, 3, 1, -24)
					lv.BackgroundTransparency = 1; lv.FontFace = Constants.GAME_FONT; lv.Text = "Lv." .. tostring(pe.Level or 1)
					lv.TextColor3 = Color3.fromRGB(255, 234, 112); lv.TextScaled = true; lv.ZIndex = 9; lv.Parent = card
					textOutline(lv, 2)

					card.MouseButton1Click:Connect(function()
						SoundController.PlayClick()
						selectTroopInspector(pe, idx)
					end)
				end
			end
			if stillFound then
				selectTroopInspector(stillFound, stillIdx)
			elseif #placedUnits > 0 then
				selectTroopInspector(placedUnits[1], 1)
			else
				selectTroopInspector(nil, nil)
			end
		end

		-- ============================================================
		-- 2. REBUILD TRANSLUCENT BACKPACK MODAL (Filter Tabs: All | Unit | Leader | Weapon | Item)
		-- ============================================================
		local function rebuildBackpackGrid()
			for _, ch in ipairs(backpackScroll:GetChildren()) do
				if ch:IsA("GuiObject") then ch:Destroy() end
			end
			local orderCounter = 0

			-- Show Weapons in "All" or "Weapon" tab
			if activeBackpackFilter == "All" or activeBackpackFilter == "Weapon" then
				local ownedW = profile.OwnedWeapons or { [Constants.STARTER_WEAPON] = true }
				for wId, isOwned in pairs(ownedW) do
					local wDef = Constants.WEAPONS[wId]
					if isOwned and wDef then
						orderCounter += 1
						local isEquippedW = (profile.WeaponId or Constants.STARTER_WEAPON) == wId
						local tile = Instance.new("TextButton")
						tile.LayoutOrder = orderCounter
						tile.BackgroundColor3 = Color3.fromRGB(24, 22, 28)
						tile.BackgroundTransparency = 0.30
						tile.Text = ""
						tile.ClipsDescendants = true
						tile.ZIndex = 8
						tile.Parent = backpackScroll
						corner(tile, 12)
						borderStroke(tile, if isEquippedW then Color3.fromRGB(255, 212, 72) else Color3.fromRGB(162, 134, 96), if isEquippedW then 3.2 else 2.5)

						local wWrap = Instance.new("Frame")
						wWrap.Size = UDim2.new(1, -14, 0, 56); wWrap.Position = UDim2.new(0, 7, 0, 6)
						wWrap.BackgroundTransparency = 1; wWrap.ZIndex = 9; wWrap.Parent = tile
						if wDef.Shape == "Fist" then
							local wImg = Instance.new("ImageLabel")
							wImg.Size = UDim2.fromScale(1, 1); wImg.BackgroundTransparency = 1
							wImg.Image = wDef.Icon; wImg.ScaleType = Enum.ScaleType.Fit
							wImg.ZIndex = 9; wImg.Parent = wWrap
						else
							WeaponModels.MountViewport(wWrap, wId, 9)
						end

						local nm = Instance.new("TextLabel")
						nm.Size = UDim2.new(1, -8, 0, 20); nm.Position = UDim2.new(0, 4, 1, -24)
						nm.BackgroundTransparency = 1; nm.FontFace = Constants.GAME_FONT; nm.Text = wDef.Name
						nm.TextColor3 = Color3.fromRGB(255, 255, 255); nm.TextScaled = true; nm.ZIndex = 9; nm.Parent = tile
						textOutline(nm, 2.0)

						tile.MouseButton1Click:Connect(function()
							SoundController.PlayClick()
							if not isEquippedW then
								callbacks.OnAction("EquipWeapon", wId)
							end
						end)
					end
				end
			end

			-- Show Owned Leaders in "All" or "Leader" tab!
			if activeBackpackFilter == "All" or activeBackpackFilter == "Leader" then
				local ownedL = profile.OwnedLeaders or {}
				local eqLId = profile.EquippedLeaderId or ""
				for _, lDef in ipairs(Leaders.List) do
					local entry = ownedL[lDef.Id]
					if entry then
						orderCounter += 1
						local isEqL = (lDef.Id == eqLId)
						local tile = Instance.new("TextButton")
						tile.LayoutOrder = orderCounter
						tile.BackgroundColor3 = Color3.fromRGB(24, 22, 32)
						tile.BackgroundTransparency = 0.28
						tile.Text = ""
						tile.ClipsDescendants = true
						tile.ZIndex = 8
						tile.Parent = backpackScroll
						corner(tile, 12)
						borderStroke(tile, if isEqL then Color3.fromRGB(92, 255, 118) else Color3.fromRGB(255, 212, 72), if isEqL then 3.4 else 2.8)

						local lImg = Instance.new("ImageLabel")
						lImg.Size = UDim2.new(1, -10, 0, 52); lImg.Position = UDim2.new(0, 5, 0, 4)
						lImg.BackgroundTransparency = 1; lImg.Image = lDef.Icon; lImg.ScaleType = Enum.ScaleType.Fit
						lImg.ZIndex = 9; lImg.Parent = tile

						local lv = Instance.new("TextLabel")
						lv.Size = UDim2.new(1, -6, 0, 15); lv.Position = UDim2.new(0, 3, 1, -33)
						lv.BackgroundTransparency = 1; lv.FontFace = Constants.GAME_FONT; lv.Text = "Lv." .. tostring(entry.Level or 1)
						lv.TextColor3 = Color3.fromRGB(255, 212, 82); lv.TextScaled = true; lv.ZIndex = 9; lv.Parent = tile
						textOutline(lv, 2.0)

						local nm = Instance.new("TextLabel")
						nm.Size = UDim2.new(1, -6, 0, 17); nm.Position = UDim2.new(0, 3, 1, -18)
						nm.BackgroundTransparency = 1; nm.FontFace = Constants.GAME_FONT; nm.Text = lDef.Name
						nm.TextColor3 = Color3.fromRGB(255, 255, 255); nm.TextScaled = true; nm.ZIndex = 9; nm.Parent = tile
						textOutline(nm, 2.0)

						local tag = Instance.new("TextLabel")
						tag.Size = UDim2.fromOffset(48, 15); tag.Position = UDim2.new(1, -51, 0, 3)
						tag.BackgroundColor3 = if isEqL then Color3.fromRGB(42, 186, 72) else Color3.fromRGB(162, 74, 236)
						tag.FontFace = Constants.GAME_FONT; tag.Text = if isEqL then "PODIUM" else "LEADER"; tag.TextColor3 = Color3.fromRGB(255, 255, 255)
						tag.TextScaled = true; tag.ZIndex = 10; tag.Parent = tile
						corner(tag, 5)
						textOutline(tag, 1.6)

						tile.MouseButton1Click:Connect(function()
							SoundController.PlayClick()
							api.OpenLeaderShop("Podium")
						end)
					end
				end
			end

			-- Show Trait Crystals in "All" or "Item" tab!
			if activeBackpackFilter == "All" or activeBackpackFilter == "Item" then
				local crystals = profile.TraitCrystals or 0
				if crystals > 0 then
					orderCounter += 1
					local tile = Instance.new("TextButton")
					tile.LayoutOrder = orderCounter
					tile.BackgroundColor3 = Color3.fromRGB(28, 20, 44)
					tile.BackgroundTransparency = 0.24
					tile.Text = ""
					tile.ClipsDescendants = true
					tile.ZIndex = 8
					tile.Parent = backpackScroll
					corner(tile, 12)
					borderStroke(tile, Color3.fromRGB(214, 128, 255), 3.0)

					local cImg = Instance.new("ImageLabel")
					cImg.Size = UDim2.new(1, -16, 0, 52); cImg.Position = UDim2.new(0, 8, 0, 6)
					cImg.BackgroundTransparency = 1; cImg.Image = Traits.CRYSTAL_ICON; cImg.ScaleType = Enum.ScaleType.Fit
					cImg.ZIndex = 9; cImg.Parent = tile

					local cnt = Instance.new("TextLabel")
					cnt.Size = UDim2.new(1, -8, 0, 16); cnt.Position = UDim2.new(0, 4, 1, -34)
					cnt.BackgroundTransparency = 1; cnt.FontFace = Constants.GAME_FONT; cnt.Text = "x" .. Constants.FormatNumber(crystals)
					cnt.TextColor3 = Color3.fromRGB(238, 178, 255); cnt.TextScaled = true; cnt.ZIndex = 9; cnt.Parent = tile
					textOutline(cnt, 2.0)

					local nm = Instance.new("TextLabel")
					nm.Size = UDim2.new(1, -8, 0, 16); nm.Position = UDim2.new(0, 4, 1, -18)
					nm.BackgroundTransparency = 1; nm.FontFace = Constants.GAME_FONT; nm.Text = "Trait Crystal"
					nm.TextColor3 = Color3.fromRGB(255, 255, 255); nm.TextScaled = true; nm.ZIndex = 9; nm.Parent = tile
					textOutline(nm, 1.8)

					tile.MouseButton1Click:Connect(function()
						SoundController.PlayClick()
						api.OpenAlchemy()
					end)
				end
			end

			-- Show Units (non-deployed InventoryUnits) in "All" or "Unit" tab
			if activeBackpackFilter == "All" or activeBackpackFilter == "Unit" then
				for _, inst in ipairs(invUnits) do
					local u = Units.ById[inst.UnitId]
					if u then
						orderCounter += 1
						local inHb = table.find(hbIds, inst.InstanceId) ~= nil
						local tile = Instance.new("TextButton")
						tile.LayoutOrder = orderCounter
						tile.BackgroundColor3 = Color3.fromRGB(24, 22, 28)
						tile.BackgroundTransparency = 0.30
						tile.Text = ""
						tile.ClipsDescendants = true
						tile.ZIndex = 8
						tile.Parent = backpackScroll
						corner(tile, 12)
						borderStroke(tile, if inHb then Color3.fromRGB(92, 255, 118) else (Units.RarityColors[u.Rarity] or Color3.fromRGB(140, 160, 190)), if inHb then 3.4 else 2.6)

						createHeroPortrait(tile, inst.UnitId, UDim2.new(1, -10, 0, 54), UDim2.new(0, 5, 0, 4), false, 9)

						local lv = Instance.new("TextLabel")
						lv.Size = UDim2.new(1, -6, 0, 15); lv.Position = UDim2.new(0, 3, 1, -33)
						lv.BackgroundTransparency = 1; lv.FontFace = Constants.GAME_FONT; lv.Text = "Lv." .. tostring(inst.Level)
						lv.TextColor3 = Color3.fromRGB(255, 212, 82); lv.TextScaled = true; lv.ZIndex = 9; lv.Parent = tile
						textOutline(lv, 2.0)

						local nm = Instance.new("TextLabel")
						nm.Size = UDim2.new(1, -6, 0, 17); nm.Position = UDim2.new(0, 3, 1, -18)
						nm.BackgroundTransparency = 1; nm.FontFace = Constants.GAME_FONT; nm.Text = u.Name
						nm.TextColor3 = Color3.fromRGB(255, 255, 255); nm.TextScaled = true; nm.ZIndex = 9; nm.Parent = tile
						textOutline(nm, 2.0)

						if inHb then
							local tag = Instance.new("TextLabel")
							tag.Size = UDim2.fromOffset(34, 15); tag.Position = UDim2.new(1, -37, 0, 3)
							tag.BackgroundColor3 = Color3.fromRGB(42, 186, 72)
							tag.FontFace = Constants.GAME_FONT; tag.Text = "BAR"; tag.TextColor3 = Color3.fromRGB(255, 255, 255)
							tag.TextScaled = true; tag.ZIndex = 10; tag.Parent = tile
							corner(tag, 5)
							textOutline(tag, 1.6)
						end

						tile.MouseButton1Click:Connect(function()
							SoundController.PlayClick()
							callbacks.OnAction("ToggleHotbarUnit", inst.InstanceId)
						end)
					end
				end
			end
		end
		rebuildBackpackGridRef = rebuildBackpackGrid

		local bpKeyParts = { "F:" .. activeBackpackFilter, "EQ:" .. tostring(profile.EquippedLeaderId or ""), "TC:" .. tostring(profile.TraitCrystals or 0) }
		for lId, le in pairs(profile.OwnedLeaders or {}) do
			table.insert(bpKeyParts, "L:" .. lId .. ":" .. tostring(le.Level or 1))
		end
		for _, inst in ipairs(invUnits) do
			local inHb = table.find(hbIds, inst.InstanceId) ~= nil
			table.insert(bpKeyParts, inst.InstanceId .. ":" .. inst.UnitId .. ":" .. tostring(inst.Level) .. ":" .. tostring(inst.TraitId or "") .. ":" .. (if inHb then "1" else "0"))
		end
		local backpackKey = table.concat(bpKeyParts, ",")
		if backpackKey ~= lastBackpackKey then
			lastBackpackKey = backpackKey
			rebuildBackpackGrid()
		end

		alchemyHub.Render(profile)

		-- ============================================================
		-- 3. REBUILD DOCK-FREE TRANSLUCENT SPACED 6-SLOT HOTBAR (1:1 Reference!)
		-- ============================================================
		local weaponId = profile.WeaponId or Constants.STARTER_WEAPON
		local weaponDef = Constants.WEAPONS[weaponId] or Constants.WEAPONS.Fist
		local hbKeyParts = { "W:" .. weaponId }
		for _, iid in ipairs(hbIds) do
			local inst = invById[iid]
			if inst then
				table.insert(hbKeyParts, iid .. ":" .. inst.UnitId .. ":" .. tostring(inst.Level))
			end
		end
		local hotbarKey = table.concat(hbKeyParts, ",")
		if hotbarKey ~= lastHotbarKey then
			lastHotbarKey = hotbarKey
			table.clear(hotbarSlotRefs)
			for _, child in ipairs(lobbyPartySlots:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end

			for slotIdx = 1, 6 do
				local slot = Instance.new("TextButton")
				slot.LayoutOrder = slotIdx
				slot.Size = UDim2.fromOffset(64, 64)
				slot.BackgroundColor3 = Color3.fromRGB(28, 24, 28)
				slot.BackgroundTransparency = 0.28
				slot.Text = ""
				slot.AutoButtonColor = true
				slot.ClipsDescendants = true
				slot.Parent = lobbyPartySlots
				corner(slot, 12)

				local slotScale = Instance.new("UIScale")
				slotScale.Scale = 1
				slotScale.Parent = slot

				local num = Instance.new("TextLabel")
				num.Size = UDim2.fromOffset(16, 16)
				num.Position = UDim2.new(0, 4, 0, 3)
				num.BackgroundTransparency = 1
				num.FontFace = Constants.GAME_FONT
				num.Text = tostring(slotIdx)
				num.TextColor3 = Color3.fromRGB(255, 255, 255)
				num.TextScaled = true
				num.ZIndex = 4
				num.Parent = slot
				textOutline(num, 2.2)

				local baseStrokeCol = Color3.fromRGB(78, 72, 78)
				local slotStroke: UIStroke

				if slotIdx == 1 then
					baseStrokeCol = Color3.fromRGB(192, 138, 74)
					slotStroke = Instance.new("UIStroke")
					slotStroke.Color = baseStrokeCol
					slotStroke.Thickness = 3.0
					slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					slotStroke.Parent = slot

					local wSlotWrap = Instance.new("Frame")
					wSlotWrap.Size = UDim2.fromOffset(44, 42)
					wSlotWrap.Position = UDim2.new(0.5, -22, 0, 3)
					wSlotWrap.BackgroundTransparency = 1
					wSlotWrap.ZIndex = 3
					wSlotWrap.Parent = slot

					if weaponDef.Shape == "Fist" then
						local wIco = Instance.new("ImageLabel")
						wIco.Size = UDim2.fromOffset(36, 36)
						wIco.Position = UDim2.new(0.5, -18, 0.5, -18)
						wIco.BackgroundTransparency = 1
						wIco.Image = weaponDef.Icon
						wIco.ScaleType = Enum.ScaleType.Fit
						wIco.ZIndex = 3
						wIco.Parent = wSlotWrap
					else
						WeaponModels.MountViewport(wSlotWrap, weaponId, 3)
					end

					local nm = Instance.new("TextLabel")
					nm.Size = UDim2.new(1, -6, 0, 18)
					nm.Position = UDim2.new(0, 3, 1, -20)
					nm.BackgroundTransparency = 1
					nm.FontFace = Constants.GAME_FONT
					nm.Text = weaponDef.Name
					nm.TextColor3 = Color3.fromRGB(255, 255, 255)
					nm.TextScaled = true
					nm.ZIndex = 3
					nm.Parent = slot
					textOutline(nm, 2.2)
				else
					local iid = hbIds[slotIdx - 1]
					local inst = if type(iid) == "string" then invById[iid] else nil
					if inst and Units.ById[inst.UnitId] then
						local u = Units.ById[inst.UnitId]
						baseStrokeCol = Units.RarityColors[u.Rarity] or Color3.fromRGB(168, 178, 198)
						slotStroke = Instance.new("UIStroke")
						slotStroke.Color = baseStrokeCol
						slotStroke.Thickness = 3.0
						slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						slotStroke.Parent = slot

						createHeroPortrait(slot, inst.UnitId, UDim2.new(1, -10, 0, 40), UDim2.new(0, 5, 0, 4), false, 3)

						local nm = Instance.new("TextLabel")
						nm.Size = UDim2.new(1, -6, 0, 17)
						nm.Position = UDim2.new(0, 3, 1, -19)
						nm.BackgroundTransparency = 1
						nm.FontFace = Constants.GAME_FONT
						nm.Text = "Lv." .. tostring(inst.Level)
						nm.TextColor3 = Color3.fromRGB(255, 224, 92)
						nm.TextScaled = true
						nm.ZIndex = 3
						nm.Parent = slot
						textOutline(nm, 2.2)
					else
						slot.BackgroundTransparency = 0.44
						slotStroke = Instance.new("UIStroke")
						slotStroke.Color = baseStrokeCol
						slotStroke.Thickness = 2.4
						slotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						slotStroke.Parent = slot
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
					if slotIdx > 1 and (type(hbIds[slotIdx - 1]) ~= "string" or not invById[hbIds[slotIdx - 1]]) then
						api.OpenBackpack()
					elseif callbacks.OnHotbarSlotClick then
						callbacks.OnHotbarSlotClick(slotIdx)
					end
				end)
			end
			api.SetActiveHotbarSlot(activeHotbarSlot)
		end
	end

	function api.SetTutorialLockState(isActive: boolean, showHotbar: boolean)
		local wasLocked = tutorialLockActive
		local prevHotbar = tutorialShowHotbar
		tutorialLockActive = isActive
		tutorialShowHotbar = showHotbar

		if isActive then
			if currentModal and currentModal ~= settingsModal then
				closeAllModals()
			end
			lobbyLeft.Visible = false
			lobbyTopCenter.Visible = false
			backpackBtn.Visible = false
			lobbyPartyBar.Visible = showHotbar
			if showHotbar and not prevHotbar then
				partyBarScale.Scale = currentHotbarScale * 0.15
				TweenService:Create(partyBarScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Scale = currentHotbarScale,
				}):Play()
			end
		else
			-- Tutorial finished -> unlock and reveal all HUD menus cleanly!
			if currentModal == nil then
				lobbyLeft.Visible = true
				lobbyTopCenter.Visible = true
				lobbyPartyBar.Visible = true
				backpackBtn.Visible = true
				if wasLocked then
					local targetLeft = lobbyLeftScale.Scale
					lobbyLeftScale.Scale = targetLeft * 0.25
					TweenService:Create(lobbyLeftScale, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
						Scale = targetLeft,
					}):Play()
					local targetTop = topCenterScale.Scale
					topCenterScale.Scale = targetTop * 0.25
					TweenService:Create(topCenterScale, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
						Scale = targetTop,
					}):Play()
					bpScale.Scale = currentHotbarScale * 0.25
					TweenService:Create(bpScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
						Scale = currentHotbarScale,
					}):Play()
				end
			end
		end
	end

	function api.GetHotbarSlotButton(slotIdx: number): TextButton?
		local sref = hotbarSlotRefs[slotIdx]
		return if sref then sref.Btn else nil
	end

	return api
end

return UIBuilder
