--!strict

-- Modular UI Builder for:
--   1) 4-Tab Rewards Center (Login Streak, Playtime 5m->2h, Daily Quests, Weekly Quests)
--      with enlarging Right Sidebar & Live Countdown Box!
--   2) Offline Earnings Welcome-Back Popup (1x Keep Earnings / 2x Double It!)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local RewardsConfig = require(Shared:WaitForChild("RewardsConfig"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local RewardsAndOfflineUI = {}

local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"

local ICON_REWARDS  = "rbxassetid://17368068524" -- DevJoob Menus/Rewards
local ICON_GIFT     = "rbxassetid://15402967660" -- DevJoob Gifts/Gift (Login)
local ICON_PLAYTIME = "rbxassetid://15937828418" -- DevJoob Stats/Playtime
local ICON_QUESTS   = "rbxassetid://17368118782" -- DevJoob Menus/Quests (Daily)
local ICON_TROPHY   = "rbxassetid://12129301834" -- DevJoob Stats/Trophies/Wins (Weekly)
local ICON_CASH     = "rbxassetid://15402858705" -- DevJoob Cash/CashIcon (Offline Earnings)
local ICON_ROBUX    = "rbxassetid://17368048685" -- DevJoob Misc/Bobux2
local ICON_COIN     = "rbxassetid://17368060122" -- DevJoob Coins/CoinIcon

local MODAL_BG_COLOR = Color3.fromRGB(16, 22, 30)
local MODAL_BG_ALPHA = 0.34

export type TabKey = "Login" | "Playtime" | "Daily" | "Weekly"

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

local function addStudOverlay(parent: GuiObject, tilePx: number?, transparency: number?, radius: number?, tint: Color3?)
	local existing = parent:FindFirstChild("StudOverlay")
	if existing then existing:Destroy() end
	local overlay = Instance.new("ImageLabel")
	overlay.Name = "StudOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 1
	overlay.Image = STUD_UI_TEX
	overlay.ScaleType = Enum.ScaleType.Tile
	overlay.TileSize = UDim2.fromOffset(tilePx or 18, tilePx or 18)
	overlay.ImageColor3 = tint or Color3.fromRGB(0, 0, 0)
	overlay.ImageTransparency = transparency or 0.78
	overlay.ZIndex = parent.ZIndex
	overlay.Parent = parent
	if radius and radius > 0 then
		corner(overlay, radius)
	end
	return overlay
end

local function setGradient(parent: GuiObject, topCol: Color3, botCol: Color3)
	local existing = parent:FindFirstChildOfClass("UIGradient")
	if existing then existing:Destroy() end
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(topCol, botCol)
	g.Rotation = 90
	g.Parent = parent
end

local function getRewardIcon(reward: RewardsConfig.RewardGrant): string
	if reward.Icon and reward.Icon ~= "" then
		return reward.Icon
	end
	if reward.Kind == "Unit" and reward.UnitId then
		local u = Units.ById[reward.UnitId]
		if u then return u.Icon end
	end
	return ICON_COIN
end

local function makeNotifDot(parent: GuiObject): Frame
	local dot = Instance.new("Frame")
	dot.Name = "NotifBadge"
	dot.AnchorPoint = Vector2.new(1, 0)
	dot.Size = UDim2.fromOffset(22, 22)
	dot.Position = UDim2.new(1, 6, 0, -6)
	dot.BackgroundColor3 = Color3.fromRGB(255, 58, 68)
	dot.Visible = false
	dot.ZIndex = 20
	dot.Parent = parent
	corner(dot, 11)
	borderStroke(dot, Color3.fromRGB(16, 18, 26), 2.4)

	local ex = Instance.new("TextLabel")
	ex.Size = UDim2.fromScale(1, 1)
	ex.BackgroundTransparency = 1
	ex.FontFace = Constants.GAME_FONT
	ex.Text = "!"
	ex.TextColor3 = Color3.fromRGB(255, 255, 255)
	ex.TextScaled = true
	ex.ZIndex = 21
	ex.Parent = dot
	textOutline(ex, 1.8)
	return dot
end

local function formatDurationHuman(sec: number): string
	local s = math.max(0, math.floor(sec))
	local h = math.floor(s / 3600)
	local m = math.floor((s % 3600) / 60)
	local r = s % 60
	if h > 0 then
		return string.format("%dh %dm", h, m)
	elseif m > 0 then
		return string.format("%dm %ds", m, r)
	end
	return string.format("%ds", r)
end

-- ============================================================
-- 1. BUILD 4-TAB REWARDS MODAL + ENLARGING RIGHT SIDEBAR
-- ============================================================
function RewardsAndOfflineUI.BuildRewardsModal(params: {
	Parent: ScreenGui,
	OnAction: (action: string, arg: any?) -> (),
	OnClose: () -> (),
	HudNotifDot: Frame?,
})
	-- Outer invisible assembly holding Left Main Panel + Right Sidebar so center-pop & hit-testing treat both as one modal!
	local root = Instance.new("Frame")
	root.Name = "RewardsModal"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(910, 500)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.Active = false
	root.Visible = false
	root.ZIndex = 6
	root.Parent = params.Parent

	local popupScale = Instance.new("UIScale")
	popupScale.Name = "PopupScale"
	popupScale.Scale = 1
	popupScale.Parent = root

	-- ============================================================
	-- LEFT MAIN PANEL (Translucent Dark Slate + Golden-Orange Stud Header!)
	-- ============================================================
	local mainPanel = Instance.new("Frame")
	mainPanel.Name = "MainPanel"
	mainPanel.Size = UDim2.fromOffset(672, 500)
	mainPanel.Position = UDim2.fromOffset(0, 0)
	mainPanel.BackgroundColor3 = MODAL_BG_COLOR
	mainPanel.BackgroundTransparency = MODAL_BG_ALPHA
	mainPanel.Active = true
	mainPanel.ClipsDescendants = true
	mainPanel.ZIndex = 6
	mainPanel.Parent = root
	corner(mainPanel, 10)
	borderStroke(mainPanel, Color3.fromRGB(10, 12, 18), 4.5)

	-- Golden-Orange Stud Header Bar (matches reference images 2 & 3!)
	local header = Instance.new("Frame")
	header.Name = "RewardsHeader"
	header.Size = UDim2.new(1, 0, 0, 64)
	header.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	header.ClipsDescendants = true
	header.ZIndex = 8
	header.Parent = mainPanel
	corner(header, 8)
	setGradient(header, Color3.fromRGB(255, 214, 38), Color3.fromRGB(246, 134, 18))
	addStudOverlay(header, 20, 0.80, 8, Color3.fromRGB(0, 0, 0))

	local hdrDiv = Instance.new("Frame")
	hdrDiv.Size = UDim2.new(1, 0, 0, 4)
	hdrDiv.Position = UDim2.new(0, 0, 1, -4)
	hdrDiv.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
	hdrDiv.BorderSizePixel = 0
	hdrDiv.ZIndex = 10
	hdrDiv.Parent = header

	local hdrIcon = Instance.new("ImageLabel")
	hdrIcon.Size = UDim2.fromOffset(48, 48)
	hdrIcon.Position = UDim2.new(0, 16, 0.5, -24)
	hdrIcon.BackgroundTransparency = 1
	hdrIcon.Image = ICON_REWARDS
	hdrIcon.ScaleType = Enum.ScaleType.Fit
	hdrIcon.ZIndex = 9
	hdrIcon.Parent = header

	local hdrTitle = Instance.new("TextLabel")
	hdrTitle.Size = UDim2.new(1, -140, 0, 44)
	hdrTitle.Position = UDim2.new(0, 74, 0.5, -22)
	hdrTitle.BackgroundTransparency = 1
	hdrTitle.FontFace = Constants.GAME_FONT
	hdrTitle.Text = "Rewards"
	hdrTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	hdrTitle.TextXAlignment = Enum.TextXAlignment.Left
	hdrTitle.TextScaled = true
	hdrTitle.ZIndex = 9
	hdrTitle.Parent = header
	textOutline(hdrTitle, 3.8)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseRewards"
	closeBtn.Size = UDim2.fromOffset(44, 44)
	closeBtn.Position = UDim2.new(1, -56, 0.5, -22)
	closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Text = ""
	closeBtn.AutoButtonColor = true
	closeBtn.ClipsDescendants = true
	closeBtn.ZIndex = 10
	closeBtn.Parent = header
	corner(closeBtn, 8)
	borderStroke(closeBtn, Color3.fromRGB(10, 12, 18), 3.6)
	setGradient(closeBtn, Color3.fromRGB(255, 96, 96), Color3.fromRGB(214, 42, 46))
	addStudOverlay(closeBtn, 16, 0.78, 8, Color3.fromRGB(0, 0, 0))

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

	-- Content Body Viewport
	local contentArea = Instance.new("Frame")
	contentArea.Name = "ContentArea"
	contentArea.Size = UDim2.new(1, -24, 1, -78)
	contentArea.Position = UDim2.fromOffset(12, 72)
	contentArea.BackgroundTransparency = 1
	contentArea.ZIndex = 7
	contentArea.Parent = mainPanel

	-- ============================================================
	-- PAGE 1: LOGIN STREAK (Day 1..6 3x2 Grid + Tall Golden Day 7 Featured Unit!)
	-- ============================================================
	local loginPage = Instance.new("Frame")
	loginPage.Name = "LoginPage"
	loginPage.Size = UDim2.fromScale(1, 1)
	loginPage.BackgroundTransparency = 1
	loginPage.ZIndex = 7
	loginPage.Parent = contentArea

	type LoginCardRef = {
		Card: Frame,
		TitleLbl: TextLabel,
		IconImg: ImageLabel,
		RewardLbl: TextLabel,
		StampLbl: TextLabel,
		Btn: TextButton,
		BtnLbl: TextLabel,
		DayDef: RewardsConfig.LoginDayDef,
	}
	local loginCards: { LoginCardRef } = {}

	local function buildLoginCard(dayDef: RewardsConfig.LoginDayDef, size: UDim2, pos: UDim2): LoginCardRef
		local card = Instance.new("Frame")
		card.Name = "LoginDay_" .. tostring(dayDef.Day)
		card.Size = size
		card.Position = pos
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.ClipsDescendants = true
		card.ZIndex = 8
		card.Parent = loginPage
		corner(card, 4)
		borderStroke(card, Color3.fromRGB(10, 12, 18), 3.4)
		if dayDef.Featured then
			setGradient(card, Color3.fromRGB(255, 224, 58), Color3.fromRGB(246, 152, 18))
		else
			setGradient(card, Color3.fromRGB(58, 228, 255), Color3.fromRGB(24, 142, 238))
		end
		addStudOverlay(card, 18, 0.80, 4, Color3.fromRGB(0, 0, 0))

		local dayLbl = Instance.new("TextLabel")
		dayLbl.Size = UDim2.new(1, -8, 0, if dayDef.Featured then 34 else 24)
		dayLbl.Position = UDim2.fromOffset(4, 4)
		dayLbl.BackgroundTransparency = 1
		dayLbl.FontFace = Constants.GAME_FONT
		dayLbl.Text = "Day " .. tostring(dayDef.Day)
		dayLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		dayLbl.TextScaled = true
		dayLbl.ZIndex = 10
		dayLbl.Parent = card
		textOutline(dayLbl, 2.8)

		local iconSz = if dayDef.Featured then UDim2.new(1, -18, 0, 174) else UDim2.new(1, -24, 0, 68)
		local iconPos = if dayDef.Featured then UDim2.new(0, 9, 0, 44) else UDim2.new(0, 12, 0, 28)
		local ico = Instance.new("ImageLabel")
		ico.Size = iconSz
		ico.Position = iconPos
		ico.BackgroundTransparency = 1
		ico.Image = getRewardIcon(dayDef.Reward)
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 9
		ico.Parent = card

		local rewLbl = Instance.new("TextLabel")
		rewLbl.Size = UDim2.new(1, -10, 0, if dayDef.Featured then 30 else 24)
		rewLbl.Position = UDim2.new(0, 5, 1, if dayDef.Featured then -86 else -64)
		rewLbl.BackgroundTransparency = 1
		rewLbl.FontFace = Constants.GAME_FONT
		rewLbl.Text = dayDef.Reward.Label
		rewLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		rewLbl.TextScaled = true
		rewLbl.ZIndex = 10
		rewLbl.Parent = card
		textOutline(rewLbl, 2.6)

		-- Diagonal Red "CLAIMED" Stamp (matches Image 2!)
		local stamp = Instance.new("TextLabel")
		stamp.Name = "ClaimedStamp"
		stamp.AnchorPoint = Vector2.new(0.5, 0.5)
		stamp.Size = UDim2.new(1.06, 0, 0, if dayDef.Featured then 40 else 30)
		stamp.Position = UDim2.fromScale(0.5, 0.44)
		stamp.Rotation = -11
		stamp.BackgroundTransparency = 1
		stamp.FontFace = Constants.GAME_FONT
		stamp.Text = "CLAIMED"
		stamp.TextColor3 = Color3.fromRGB(255, 58, 66)
		stamp.TextScaled = true
		stamp.Visible = false
		stamp.ZIndex = 12
		stamp.Parent = card
		textOutline(stamp, 3.0)

		local btn = Instance.new("TextButton")
		btn.Name = "ActionBtn"
		btn.Size = UDim2.new(1, -16, 0, if dayDef.Featured then 40 else 32)
		btn.Position = UDim2.new(0, 8, 1, if dayDef.Featured then -48 else -38)
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = ""
		btn.AutoButtonColor = true
		btn.ClipsDescendants = true
		btn.ZIndex = 11
		btn.Parent = card
		corner(btn, 4)
		borderStroke(btn, Color3.fromRGB(10, 12, 18), 2.6)
		setGradient(btn, Color3.fromRGB(196, 204, 214), Color3.fromRGB(134, 142, 156))

		local btnLbl = Instance.new("TextLabel")
		btnLbl.Size = UDim2.new(1, -8, 1, -4)
		btnLbl.Position = UDim2.fromOffset(4, 2)
		btnLbl.BackgroundTransparency = 1
		btnLbl.FontFace = Constants.GAME_FONT
		btnLbl.Text = "Locked"
		btnLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnLbl.TextScaled = true
		btnLbl.ZIndex = 12
		btnLbl.Parent = btn
		textOutline(btnLbl, 2.2)

		btn.MouseButton1Click:Connect(function()
			if btn:GetAttribute("CanClaim") == true then
				SoundController.PlayBuy()
				params.OnAction("ClaimLoginReward")
			end
		end)

		return {
			Card = card,
			TitleLbl = dayLbl,
			IconImg = ico,
			RewardLbl = rewLbl,
			StampLbl = stamp,
			Btn = btn,
			BtnLbl = btnLbl,
			DayDef = dayDef,
		}
	end

	-- Place Day 1..6 in crisp 3x2 grid on the left, Day 7 tall golden card on the right!
	local cellW, cellH, gapX, gapY = 146, 166, 10, 12
	for _, dDef in ipairs(RewardsConfig.LoginDays) do
		if dDef.Day <= 6 then
			local col = (dDef.Day - 1) % 3
			local row = math.floor((dDef.Day - 1) / 3)
			local ref = buildLoginCard(
				dDef,
				UDim2.fromOffset(cellW, cellH),
				UDim2.fromOffset(col * (cellW + gapX), row * (cellH + gapY))
			)
			table.insert(loginCards, ref)
		else
			local ref = buildLoginCard(
				dDef,
				UDim2.fromOffset(178, cellH * 2 + gapY),
				UDim2.fromOffset(3 * (cellW + gapX) + 4, 0)
			)
			table.insert(loginCards, ref)
		end
	end

	local loginFooterLbl = Instance.new("TextLabel")
	loginFooterLbl.Size = UDim2.new(0.68, 0, 0, 34)
	loginFooterLbl.Position = UDim2.new(0, 6, 1, -44)
	loginFooterLbl.BackgroundTransparency = 1
	loginFooterLbl.FontFace = Constants.GAME_FONT
	loginFooterLbl.Text = "Day 1 Ready to Claim!"
	loginFooterLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	loginFooterLbl.TextXAlignment = Enum.TextXAlignment.Left
	loginFooterLbl.TextScaled = true
	loginFooterLbl.ZIndex = 10
	loginFooterLbl.Parent = loginPage
	textOutline(loginFooterLbl, 2.8)

	local streakPill = Instance.new("Frame")
	streakPill.Size = UDim2.fromOffset(180, 36)
	streakPill.Position = UDim2.new(1, -184, 1, -45)
	streakPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	streakPill.ClipsDescendants = true
	streakPill.ZIndex = 9
	streakPill.Parent = loginPage
	corner(streakPill, 6)
	borderStroke(streakPill, Color3.fromRGB(10, 12, 18), 3.0)
	setGradient(streakPill, Color3.fromRGB(98, 246, 86), Color3.fromRGB(42, 182, 46))
	addStudOverlay(streakPill, 16, 0.80, 6, Color3.fromRGB(0, 0, 0))

	local streakLbl = Instance.new("TextLabel")
	streakLbl.Size = UDim2.new(1, -12, 1, -6)
	streakLbl.Position = UDim2.fromOffset(6, 3)
	streakLbl.BackgroundTransparency = 1
	streakLbl.FontFace = Constants.GAME_FONT
	streakLbl.Text = "Streak: 0 / 7"
	streakLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	streakLbl.TextScaled = true
	streakLbl.ZIndex = 10
	streakLbl.Parent = streakPill
	textOutline(streakLbl, 2.4)

	-- ============================================================
	-- PAGE 2: PLAYTIME MILESTONES (5x2 Grid, 5m -> 2h Grand Prize! Matches Image 3!)
	-- ============================================================
	local playtimePage = Instance.new("Frame")
	playtimePage.Name = "PlaytimePage"
	playtimePage.Size = UDim2.fromScale(1, 1)
	playtimePage.BackgroundTransparency = 1
	playtimePage.Visible = false
	playtimePage.ZIndex = 7
	playtimePage.Parent = contentArea

	type PlaytimeCardRef = {
		Card: Frame,
		IconImg: ImageLabel,
		TimerLbl: TextLabel,
		StampLbl: TextLabel,
		Btn: TextButton,
		BtnLbl: TextLabel,
		Def: RewardsConfig.PlaytimeMilestoneDef,
	}
	local playtimeCards: { PlaytimeCardRef } = {}

	local ptW, ptH, ptGapX, ptGapY = 122, 166, 9, 12
	for i, mDef in ipairs(RewardsConfig.PlaytimeMilestones) do
		local col = (i - 1) % 5
		local row = math.floor((i - 1) / 5)

		local card = Instance.new("Frame")
		card.Name = "PT_" .. mDef.Id
		card.Size = UDim2.fromOffset(ptW, ptH)
		card.Position = UDim2.fromOffset(col * (ptW + ptGapX), row * (ptH + ptGapY))
		card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		card.ClipsDescendants = true
		card.ZIndex = 8
		card.Parent = playtimePage
		corner(card, 4)
		borderStroke(card, Color3.fromRGB(10, 12, 18), 3.2)
		if mDef.Featured then
			setGradient(card, Color3.fromRGB(255, 224, 58), Color3.fromRGB(244, 148, 20))
		else
			setGradient(card, Color3.fromRGB(58, 228, 255), Color3.fromRGB(24, 142, 238))
		end
		addStudOverlay(card, 16, 0.80, 4, Color3.fromRGB(0, 0, 0))

		local topTime = Instance.new("TextLabel")
		topTime.Size = UDim2.new(1, -6, 0, 22)
		topTime.Position = UDim2.fromOffset(3, 3)
		topTime.BackgroundTransparency = 1
		topTime.FontFace = Constants.GAME_FONT
		topTime.Text = mDef.ShortTime
		topTime.TextColor3 = Color3.fromRGB(255, 255, 255)
		topTime.TextScaled = true
		topTime.ZIndex = 10
		topTime.Parent = card
		textOutline(topTime, 2.4)

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.new(1, -18, 0, 74)
		ico.Position = UDim2.new(0, 9, 0, 26)
		ico.BackgroundTransparency = 1
		ico.Image = getRewardIcon(mDef.Reward)
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 9
		ico.Parent = card

		-- Center countdown overlaid directly on the icon (exact match to Image 3!)
		local timerLbl = Instance.new("TextLabel")
		timerLbl.Size = UDim2.new(1, -6, 0, 26)
		timerLbl.Position = UDim2.new(0, 3, 0, 52)
		timerLbl.BackgroundTransparency = 1
		timerLbl.FontFace = Constants.GAME_FONT
		timerLbl.Text = RewardsConfig.FormatCountdown(mDef.Seconds)
		timerLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		timerLbl.TextScaled = true
		timerLbl.ZIndex = 11
		timerLbl.Parent = card
		textOutline(timerLbl, 3.0)

		local rewLbl = Instance.new("TextLabel")
		rewLbl.Size = UDim2.new(1, -6, 0, 22)
		rewLbl.Position = UDim2.new(0, 3, 1, -58)
		rewLbl.BackgroundTransparency = 1
		rewLbl.FontFace = Constants.GAME_FONT
		rewLbl.Text = mDef.Reward.Label
		rewLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		rewLbl.TextScaled = true
		rewLbl.ZIndex = 10
		rewLbl.Parent = card
		textOutline(rewLbl, 2.4)

		local stamp = Instance.new("TextLabel")
		stamp.AnchorPoint = Vector2.new(0.5, 0.5)
		stamp.Size = UDim2.new(1.06, 0, 0, 26)
		stamp.Position = UDim2.fromScale(0.5, 0.44)
		stamp.Rotation = -11
		stamp.BackgroundTransparency = 1
		stamp.FontFace = Constants.GAME_FONT
		stamp.Text = "CLAIMED"
		stamp.TextColor3 = Color3.fromRGB(255, 58, 66)
		stamp.TextScaled = true
		stamp.Visible = false
		stamp.ZIndex = 12
		stamp.Parent = card
		textOutline(stamp, 2.8)

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -12, 0, 28)
		btn.Position = UDim2.new(0, 6, 1, -33)
		btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		btn.Text = ""
		btn.AutoButtonColor = true
		btn.ClipsDescendants = true
		btn.ZIndex = 11
		btn.Parent = card
		corner(btn, 4)
		borderStroke(btn, Color3.fromRGB(10, 12, 18), 2.4)
		setGradient(btn, Color3.fromRGB(196, 204, 214), Color3.fromRGB(134, 142, 156))

		local btnLbl = Instance.new("TextLabel")
		btnLbl.Size = UDim2.new(1, -6, 1, -4)
		btnLbl.Position = UDim2.fromOffset(3, 2)
		btnLbl.BackgroundTransparency = 1
		btnLbl.FontFace = Constants.GAME_FONT
		btnLbl.Text = "Locked"
		btnLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnLbl.TextScaled = true
		btnLbl.ZIndex = 12
		btnLbl.Parent = btn
		textOutline(btnLbl, 2.0)

		btn.MouseButton1Click:Connect(function()
			if btn:GetAttribute("CanClaim") == true then
				SoundController.PlayBuy()
				params.OnAction("ClaimPlaytimeReward", mDef.Id)
			end
		end)

		table.insert(playtimeCards, {
			Card = card,
			IconImg = ico,
			TimerLbl = timerLbl,
			StampLbl = stamp,
			Btn = btn,
			BtnLbl = btnLbl,
			Def = mDef,
		})
	end

	local playtimeFooterLbl = Instance.new("TextLabel")
	playtimeFooterLbl.Size = UDim2.new(1, -12, 0, 34)
	playtimeFooterLbl.Position = UDim2.new(0, 6, 1, -44)
	playtimeFooterLbl.BackgroundTransparency = 1
	playtimeFooterLbl.FontFace = Constants.GAME_FONT
	playtimeFooterLbl.Text = "Played 0:00  |  Resets in 24:00:00"
	playtimeFooterLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	playtimeFooterLbl.TextXAlignment = Enum.TextXAlignment.Left
	playtimeFooterLbl.TextScaled = true
	playtimeFooterLbl.ZIndex = 10
	playtimeFooterLbl.Parent = playtimePage
	textOutline(playtimeFooterLbl, 2.8)

	-- ============================================================
	-- PAGES 3 & 4: DAILY QUESTS & WEEKLY QUESTS BUILDER
	-- ============================================================
	type QuestCardRef = {
		Def: RewardsConfig.QuestDef,
		BarFill: Frame,
		ProgLbl: TextLabel,
		ClaimBtn: TextButton,
		ClaimBtnLbl: TextLabel,
	}

	local function buildQuestPage(name: string, scope: "Daily" | "Weekly", defs: { RewardsConfig.QuestDef }, topCol: Color3, botCol: Color3): (Frame, { QuestCardRef }, TextLabel)
		local page = Instance.new("Frame")
		page.Name = name
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.Visible = false
		page.ZIndex = 7
		page.Parent = contentArea

		local scroll = Instance.new("ScrollingFrame")
		scroll.Size = UDim2.new(1, 0, 1, -46)
		scroll.Position = UDim2.fromOffset(0, 0)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.Active = true
		scroll.ScrollBarThickness = 6
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.fromOffset(0, 0)
		scroll.ZIndex = 8
		scroll.Parent = page

		local listLayout = Instance.new("UIListLayout")
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder
		listLayout.Padding = UDim.new(0, 7)
		listLayout.Parent = scroll

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 4)
		pad.PaddingBottom = UDim.new(0, 6)
		pad.PaddingLeft = UDim.new(0, 2)
		pad.PaddingRight = UDim.new(0, 4)
		pad.Parent = scroll

		local refs: { QuestCardRef } = {}
		local actionName = if scope == "Daily" then "ClaimDailyQuest" else "ClaimWeeklyQuest"

		for _, qd in ipairs(defs) do
			local card = Instance.new("Frame")
			card.LayoutOrder = qd.Order
			card.Size = UDim2.new(1, 0, 0, 64)
			card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			card.ClipsDescendants = true
			card.ZIndex = 8
			card.Parent = scroll
			corner(card, 8)
			borderStroke(card, Color3.fromRGB(10, 12, 18), 3.2)
			setGradient(card, topCol, botCol)
			addStudOverlay(card, 18, 0.80, 8, Color3.fromRGB(0, 0, 0))

			-- Left Reward Icon Box
			local icoBox = Instance.new("Frame")
			icoBox.Size = UDim2.fromOffset(50, 50)
			icoBox.Position = UDim2.new(0, 10, 0.5, -25)
			icoBox.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
			icoBox.BackgroundTransparency = 0.28
			icoBox.ZIndex = 9
			icoBox.Parent = card
			corner(icoBox, 8)
			borderStroke(icoBox, Color3.fromRGB(10, 12, 18), 2.4)

			local ico = Instance.new("ImageLabel")
			ico.Size = UDim2.new(1, -8, 1, -8)
			ico.Position = UDim2.fromOffset(4, 4)
			ico.BackgroundTransparency = 1
			ico.Image = getRewardIcon(qd.Reward)
			ico.ScaleType = Enum.ScaleType.Fit
			ico.ZIndex = 10
			ico.Parent = icoBox

			-- Title & Reward label (generous horizontal gutter so long titles never touch reward badge!)
			local titleLbl = Instance.new("TextLabel")
			titleLbl.Size = UDim2.new(1, -308, 0, 24)
			titleLbl.Position = UDim2.fromOffset(70, 6)
			titleLbl.BackgroundTransparency = 1
			titleLbl.FontFace = Constants.GAME_FONT
			titleLbl.Text = qd.Title
			titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.TextScaled = true
			titleLbl.ZIndex = 10
			titleLbl.Parent = card
			textOutline(titleLbl, 2.4)

			local rewLbl = Instance.new("TextLabel")
			rewLbl.Size = UDim2.fromOffset(104, 24)
			rewLbl.Position = UDim2.new(1, -226, 0, 6)
			rewLbl.BackgroundTransparency = 1
			rewLbl.FontFace = Constants.GAME_FONT
			rewLbl.Text = qd.Reward.Label
			rewLbl.TextColor3 = Color3.fromRGB(255, 236, 98)
			rewLbl.TextXAlignment = Enum.TextXAlignment.Right
			rewLbl.TextScaled = true
			rewLbl.ZIndex = 10
			rewLbl.Parent = card
			textOutline(rewLbl, 2.4)

			-- Progress Bar
			local barBg = Instance.new("Frame")
			barBg.Size = UDim2.new(1, -196, 0, 22)
			barBg.Position = UDim2.new(0, 70, 1, -30)
			barBg.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
			barBg.ClipsDescendants = true
			barBg.ZIndex = 9
			barBg.Parent = card
			corner(barBg, 6)
			borderStroke(barBg, Color3.fromRGB(10, 12, 18), 2.2)

			local barFill = Instance.new("Frame")
			barFill.Size = UDim2.fromScale(0, 1)
			barFill.BackgroundColor3 = Color3.fromRGB(118, 255, 114)
			barFill.BorderSizePixel = 0
			barFill.ZIndex = 9
			barFill.Parent = barBg
			corner(barFill, 5)
			setGradient(barFill, Color3.fromRGB(154, 255, 86), Color3.fromRGB(56, 206, 52))

			local progLbl = Instance.new("TextLabel")
			progLbl.Size = UDim2.fromScale(1, 1)
			progLbl.BackgroundTransparency = 1
			progLbl.FontFace = Constants.GAME_FONT
			progLbl.Text = string.format("0 / %d", qd.Goal)
			progLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			progLbl.TextScaled = true
			progLbl.ZIndex = 10
			progLbl.Parent = barBg
			textOutline(progLbl, 2.0)

			-- Claim Button
			local claimBtn = Instance.new("TextButton")
			claimBtn.Size = UDim2.fromOffset(104, 44)
			claimBtn.Position = UDim2.new(1, -114, 0.5, -22)
			claimBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			claimBtn.Text = ""
			claimBtn.AutoButtonColor = true
			claimBtn.ClipsDescendants = true
			claimBtn.ZIndex = 10
			claimBtn.Parent = card
			corner(claimBtn, 8)
			borderStroke(claimBtn, Color3.fromRGB(10, 12, 18), 3.0)
			setGradient(claimBtn, Color3.fromRGB(168, 176, 192), Color3.fromRGB(108, 116, 132))
			addStudOverlay(claimBtn, 16, 0.80, 8, Color3.fromRGB(0, 0, 0))

			local cLbl = Instance.new("TextLabel")
			cLbl.Size = UDim2.new(1, -8, 1, -6)
			cLbl.Position = UDim2.fromOffset(4, 3)
			cLbl.BackgroundTransparency = 1
			cLbl.FontFace = Constants.GAME_FONT
			cLbl.Text = "Locked"
			cLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			cLbl.TextScaled = true
			cLbl.ZIndex = 11
			cLbl.Parent = claimBtn
			textOutline(cLbl, 2.4)

			claimBtn.MouseButton1Click:Connect(function()
				if claimBtn:GetAttribute("CanClaim") == true then
					SoundController.PlayBuy()
					params.OnAction(actionName, qd.Id)
				end
			end)

			table.insert(refs, {
				Def = qd,
				BarFill = barFill,
				ProgLbl = progLbl,
				ClaimBtn = claimBtn,
				ClaimBtnLbl = cLbl,
			})
		end

		local footerLbl = Instance.new("TextLabel")
		footerLbl.Size = UDim2.new(1, -12, 0, 34)
		footerLbl.Position = UDim2.new(0, 6, 1, -40)
		footerLbl.BackgroundTransparency = 1
		footerLbl.FontFace = Constants.GAME_FONT
		footerLbl.Text = if scope == "Daily" then "Daily Quests reset in 24:00:00" else "Weekly Quests reset in 7d 00:00"
		footerLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		footerLbl.TextXAlignment = Enum.TextXAlignment.Left
		footerLbl.TextScaled = true
		footerLbl.ZIndex = 10
		footerLbl.Parent = page
		textOutline(footerLbl, 2.6)

		return page, refs, footerLbl
	end

	local dailyPage, dailyRefs, dailyFooterLbl = buildQuestPage(
		"DailyQuestsPage", "Daily", RewardsConfig.DailyQuests,
		Color3.fromRGB(72, 198, 92), Color3.fromRGB(36, 132, 54)
	)
	local weeklyPage, weeklyRefs, weeklyFooterLbl = buildQuestPage(
		"WeeklyQuestsPage", "Weekly", RewardsConfig.WeeklyQuests,
		Color3.fromRGB(168, 92, 246), Color3.fromRGB(98, 42, 186)
	)

	local pagesByTab: { [TabKey]: Frame } = {
		Login = loginPage,
		Playtime = playtimePage,
		Daily = dailyPage,
		Weekly = weeklyPage,
	}

	-- ============================================================
	-- RIGHT SIDEBAR (4 Enlarging Stud Tabs + "New rewards in" Countdown Box!)
	-- Matches reference Images 2 & 3!
	-- ============================================================
	local sidebar = Instance.new("Frame")
	sidebar.Name = "RightSidebar"
	sidebar.Size = UDim2.fromOffset(224, 434)
	sidebar.Position = UDim2.fromOffset(686, 66)
	sidebar.BackgroundTransparency = 1
	sidebar.Active = false
	sidebar.ZIndex = 7
	sidebar.Parent = root

	local sideTabsWrap = Instance.new("Frame")
	sideTabsWrap.Name = "TabButtons"
	sideTabsWrap.Size = UDim2.new(1, 0, 0, 306)
	sideTabsWrap.Position = UDim2.fromOffset(0, 0)
	sideTabsWrap.BackgroundTransparency = 1
	sideTabsWrap.ZIndex = 8
	sideTabsWrap.Parent = sidebar

	local sideTabsLayout = Instance.new("UIListLayout")
	sideTabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	sideTabsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	sideTabsLayout.Padding = UDim.new(0, 10)
	sideTabsLayout.Parent = sideTabsWrap

	type SideTabSpec = {
		Key: TabKey,
		Label: string,
		Icon: string,
		TopCol: Color3,
		BotCol: Color3,
	}
	local SIDE_TABS: { SideTabSpec } = {
		{ Key = "Login",    Label = "Login",    Icon = ICON_GIFT,     TopCol = Color3.fromRGB(68, 224, 255), BotCol = Color3.fromRGB(24, 134, 242) },
		{ Key = "Playtime", Label = "Playtime", Icon = ICON_PLAYTIME, TopCol = Color3.fromRGB(255, 208, 48), BotCol = Color3.fromRGB(242, 122, 22) },
		{ Key = "Daily",    Label = "Daily",    Icon = ICON_QUESTS,   TopCol = Color3.fromRGB(98, 238, 92),  BotCol = Color3.fromRGB(40, 174, 52) },
		{ Key = "Weekly",   Label = "Weekly",   Icon = ICON_TROPHY,   TopCol = Color3.fromRGB(196, 112, 255), BotCol = Color3.fromRGB(122, 46, 218) },
	}

	type SideTabRef = {
		Btn: TextButton,
		Inner: Frame,
		InnerStroke: UIStroke,
		OuterStroke: UIStroke,
		NotifDot: Frame,
		Spec: SideTabSpec,
	}
	local sideTabRefs: { [TabKey]: SideTabRef } = {}
	local activeTab: TabKey = "Login"

	-- Bottom Countdown Card ("New rewards in HH:MM:SS") matching Images 2 & 3!
	local timerCard = Instance.new("Frame")
	timerCard.Name = "ResetTimerBox"
	timerCard.Size = UDim2.fromOffset(212, 108)
	timerCard.Position = UDim2.new(0, 0, 1, -110)
	timerCard.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	timerCard.Active = true
	timerCard.ClipsDescendants = true
	timerCard.ZIndex = 8
	timerCard.Parent = sidebar
	corner(timerCard, 6)
	borderStroke(timerCard, Color3.fromRGB(10, 12, 18), 4.0)
	setGradient(timerCard, Color3.fromRGB(255, 226, 56), Color3.fromRGB(246, 146, 20))
	addStudOverlay(timerCard, 18, 0.80, 6, Color3.fromRGB(0, 0, 0))

	local timerTitleLbl = Instance.new("TextLabel")
	timerTitleLbl.Size = UDim2.new(1, -12, 0, 30)
	timerTitleLbl.Position = UDim2.fromOffset(6, 6)
	timerTitleLbl.BackgroundTransparency = 1
	timerTitleLbl.FontFace = Constants.GAME_FONT
	timerTitleLbl.Text = "New rewards in"
	timerTitleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	timerTitleLbl.TextScaled = true
	timerTitleLbl.ZIndex = 10
	timerTitleLbl.Parent = timerCard
	textOutline(timerTitleLbl, 2.8)

	local timerIcon = Instance.new("ImageLabel")
	timerIcon.Size = UDim2.fromOffset(48, 48)
	timerIcon.Position = UDim2.new(0, 12, 0, 44)
	timerIcon.BackgroundTransparency = 1
	timerIcon.Image = ICON_GIFT
	timerIcon.ScaleType = Enum.ScaleType.Fit
	timerIcon.ZIndex = 10
	timerIcon.Parent = timerCard

	local timerValLbl = Instance.new("TextLabel")
	timerValLbl.Size = UDim2.new(1, -74, 0, 44)
	timerValLbl.Position = UDim2.new(0, 66, 0, 46)
	timerValLbl.BackgroundTransparency = 1
	timerValLbl.FontFace = Constants.GAME_FONT
	timerValLbl.Text = "23:59:59"
	timerValLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	timerValLbl.TextXAlignment = Enum.TextXAlignment.Left
	timerValLbl.TextScaled = true
	timerValLbl.ZIndex = 10
	timerValLbl.Parent = timerCard
	textOutline(timerValLbl, 3.0)

	local updateLiveTimersRef: (() -> ())? = nil

	local function selectTab(tabKey: TabKey, animate: boolean?)
		activeTab = tabKey
		for k, page in pairs(pagesByTab) do
			page.Visible = (k == tabKey)
		end

		for k, tref in pairs(sideTabRefs) do
			local isSel = (k == tabKey)
			local targetSize = if isSel then UDim2.fromOffset(224, 68) else UDim2.fromOffset(186, 56)
			if animate ~= false then
				TweenService:Create(tref.Btn, TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Size = targetSize,
				}):Play()
			else
				tref.Btn.Size = targetSize
			end
			tref.InnerStroke.Color = if isSel then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(14, 16, 22)
			tref.InnerStroke.Thickness = if isSel then 3.2 else 0
			tref.OuterStroke.Thickness = if isSel then 4.2 else 3.4
		end

		if tabKey == "Playtime" then
			timerIcon.Image = ICON_PLAYTIME
			timerTitleLbl.Text = "New rewards in"
		elseif tabKey == "Daily" then
			timerIcon.Image = ICON_QUESTS
			timerTitleLbl.Text = "Daily resets in"
		elseif tabKey == "Weekly" then
			timerIcon.Image = ICON_TROPHY
			timerTitleLbl.Text = "Weekly resets in"
		else
			timerIcon.Image = ICON_GIFT
			timerTitleLbl.Text = "New rewards in"
		end

		if updateLiveTimersRef then
			updateLiveTimersRef()
		end
	end

	for idx, spec in ipairs(SIDE_TABS) do
		local btn = Instance.new("TextButton")
		btn.Name = "Tab_" .. spec.Key
		btn.LayoutOrder = idx
		btn.Size = UDim2.fromOffset(186, 56)
		btn.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
		btn.Text = ""
		btn.AutoButtonColor = true
		btn.ZIndex = 9
		btn.Parent = sideTabsWrap
		corner(btn, 6)
		local outerStroke = borderStroke(btn, Color3.fromRGB(10, 12, 18), 3.6)

		local inner = Instance.new("Frame")
		inner.Size = UDim2.new(1, -6, 1, -6)
		inner.Position = UDim2.fromOffset(3, 3)
		inner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		inner.ClipsDescendants = true
		inner.ZIndex = 9
		inner.Parent = btn
		corner(inner, 4)
		local innerStroke = borderStroke(inner, Color3.fromRGB(255, 255, 255), 0)
		setGradient(inner, spec.TopCol, spec.BotCol)
		addStudOverlay(inner, 16, 0.78, 4, Color3.fromRGB(0, 0, 0))

		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(42, 42)
		ico.Position = UDim2.new(0, 10, 0.5, -21)
		ico.BackgroundTransparency = 1
		ico.Image = spec.Icon
		ico.ScaleType = Enum.ScaleType.Fit
		ico.ZIndex = 11
		ico.Parent = inner

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -64, 1, -12)
		lbl.Position = UDim2.new(0, 58, 0, 6)
		lbl.BackgroundTransparency = 1
		lbl.FontFace = Constants.GAME_FONT
		lbl.Text = spec.Label
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextScaled = true
		lbl.ZIndex = 11
		lbl.Parent = inner
		textOutline(lbl, 2.8)

		local dot = makeNotifDot(btn)

		sideTabRefs[spec.Key] = {
			Btn = btn,
			Inner = inner,
			InnerStroke = innerStroke,
			OuterStroke = outerStroke,
			NotifDot = dot,
			Spec = spec,
		}

		btn.MouseButton1Click:Connect(function()
			SoundController.PlayClick()
			selectTab(spec.Key, true)
		end)
	end

	selectTab("Login", false)

	-- ============================================================
	-- LIVE STATE SYNC & 1-SECOND TIMER TICKER
	-- ============================================================
	local lastProfile: any = nil
	local serverTimeOffset = 0 -- serverUnix - os.clock()
	local basePlaytimeSec = 0
	local basePlaytimeSyncedAt = os.clock()

	local function getEstimatedServerUnix(): number
		return math.floor(os.clock() + serverTimeOffset)
	end

	local function getLivePlaytimeSeconds(): number
		if not lastProfile then return 0 end
		return basePlaytimeSec + math.max(0, math.floor(os.clock() - basePlaytimeSyncedAt))
	end

	local function refreshRewardsDisplay()
		if not lastProfile then return end
		local nowUnix = getEstimatedServerUnix()
		local today = RewardsConfig.GetUtcDay(nowUnix)
		local secUntilDay = RewardsConfig.GetSecondsUntilNextUtcDay(nowUnix)
		local secUntilWeek = RewardsConfig.GetSecondsUntilNextUtcWeek(nowUnix)
		local livePlaytime = getLivePlaytimeSeconds()

		-- 1) Login Streak Cards
		local streakDay = lastProfile.LoginStreakDay or 0
		local lastClaimDay = lastProfile.LastLoginClaimUtcDay or 0
		local claimedToday = (lastClaimDay == today)
		local canClaimLogin = not claimedToday
		local nextClaimIndex = math.clamp(streakDay + 1, 1, #RewardsConfig.LoginDays)

		for _, cref in ipairs(loginCards) do
			local d = cref.DayDef.Day
			local isClaimed = (d <= streakDay)
			local isReadyNow = (not claimedToday and d == nextClaimIndex)
			local isTomorrow = (claimedToday and d == nextClaimIndex)

			if isClaimed then
				setGradient(cref.Card, Color3.fromRGB(36, 72, 92), Color3.fromRGB(20, 42, 58))
				cref.IconImg.ImageColor3 = Color3.fromRGB(110, 128, 146)
				cref.StampLbl.Visible = true
				cref.Btn:SetAttribute("CanClaim", false)
				setGradient(cref.Btn, Color3.fromRGB(184, 192, 204), Color3.fromRGB(130, 138, 152))
				cref.BtnLbl.Text = "Claimed"
			elseif isReadyNow then
				if cref.DayDef.Featured then
					setGradient(cref.Card, Color3.fromRGB(255, 232, 72), Color3.fromRGB(246, 156, 18))
				else
					setGradient(cref.Card, Color3.fromRGB(98, 250, 142), Color3.fromRGB(34, 192, 82))
				end
				cref.IconImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
				cref.StampLbl.Visible = false
				cref.Btn:SetAttribute("CanClaim", true)
				setGradient(cref.Btn, Color3.fromRGB(114, 255, 92), Color3.fromRGB(38, 194, 48))
				cref.BtnLbl.Text = "CLAIM!"
			else
				if cref.DayDef.Featured then
					setGradient(cref.Card, Color3.fromRGB(255, 222, 56), Color3.fromRGB(242, 148, 18))
				else
					setGradient(cref.Card, Color3.fromRGB(58, 228, 255), Color3.fromRGB(24, 142, 238))
				end
				cref.IconImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
				cref.StampLbl.Visible = false
				cref.Btn:SetAttribute("CanClaim", false)
				setGradient(cref.Btn, Color3.fromRGB(196, 204, 214), Color3.fromRGB(134, 142, 156))
				cref.BtnLbl.Text = if isTomorrow then RewardsConfig.FormatCountdown(secUntilDay) else "Locked"
			end
		end

		streakLbl.Text = string.format("Streak: %d / %d", streakDay, #RewardsConfig.LoginDays)
		if canClaimLogin then
			local nextDef = RewardsConfig.LoginDays[nextClaimIndex]
			loginFooterLbl.Text = string.format("Day %d Ready: %s!", nextClaimIndex, if nextDef then nextDef.Reward.Label else "")
		else
			local nextDef = RewardsConfig.LoginDays[nextClaimIndex]
			loginFooterLbl.Text = string.format(
				"Day %d in %s:  %s!",
				nextClaimIndex,
				RewardsConfig.FormatCountdown(secUntilDay),
				if nextDef then nextDef.Reward.Label else ""
			)
		end

		-- 2) Playtime Milestone Cards (5m -> 2h)
		local claimedPT = lastProfile.ClaimedPlaytime or {}
		local playtimeReady = false
		for _, pref in ipairs(playtimeCards) do
			local isClaimed = claimedPT[pref.Def.Id] == true
			local remain = math.max(0, pref.Def.Seconds - livePlaytime)
			local isReady = (not isClaimed and remain <= 0)
			if isReady then playtimeReady = true end

			if isClaimed then
				setGradient(pref.Card, Color3.fromRGB(36, 72, 92), Color3.fromRGB(20, 42, 58))
				pref.IconImg.ImageColor3 = Color3.fromRGB(110, 128, 146)
				pref.TimerLbl.Visible = false
				pref.StampLbl.Visible = true
				pref.Btn:SetAttribute("CanClaim", false)
				setGradient(pref.Btn, Color3.fromRGB(184, 192, 204), Color3.fromRGB(130, 138, 152))
				pref.BtnLbl.Text = "Claimed"
			elseif isReady then
				if pref.Def.Featured then
					setGradient(pref.Card, Color3.fromRGB(255, 232, 72), Color3.fromRGB(246, 156, 18))
				else
					setGradient(pref.Card, Color3.fromRGB(98, 250, 142), Color3.fromRGB(34, 192, 82))
				end
				pref.IconImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
				pref.TimerLbl.Visible = false
				pref.StampLbl.Visible = false
				pref.Btn:SetAttribute("CanClaim", true)
				setGradient(pref.Btn, Color3.fromRGB(114, 255, 92), Color3.fromRGB(38, 194, 48))
				pref.BtnLbl.Text = "CLAIM!"
			else
				if pref.Def.Featured then
					setGradient(pref.Card, Color3.fromRGB(255, 222, 56), Color3.fromRGB(242, 148, 18))
				else
					setGradient(pref.Card, Color3.fromRGB(58, 228, 255), Color3.fromRGB(24, 142, 238))
				end
				pref.IconImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
				pref.TimerLbl.Visible = true
				pref.TimerLbl.Text = RewardsConfig.FormatCountdown(remain)
				pref.StampLbl.Visible = false
				pref.Btn:SetAttribute("CanClaim", false)
				setGradient(pref.Btn, Color3.fromRGB(196, 204, 214), Color3.fromRGB(134, 142, 156))
				pref.BtnLbl.Text = "Locked"
			end
		end
		playtimeFooterLbl.Text = string.format(
			"Played %s  |  Resets in %s",
			RewardsConfig.FormatCountdown(livePlaytime),
			RewardsConfig.FormatCountdown(secUntilDay)
		)

		-- 3) Daily & Weekly Quests
		local function refreshQuestList(refs: { QuestCardRef }, progMap: { [string]: number }, claimMap: { [string]: boolean }): boolean
			local anyReady = false
			for _, qr in ipairs(refs) do
				local cur = math.min(qr.Def.Goal, progMap[qr.Def.StatKey] or 0)
				local isClaimed = claimMap[qr.Def.Id] == true
				local isReady = (not isClaimed and cur >= qr.Def.Goal)
				if isReady then anyReady = true end

				qr.BarFill.Size = UDim2.fromScale(math.clamp(cur / math.max(1, qr.Def.Goal), 0, 1), 1)
				qr.ProgLbl.Text = if isClaimed
					then "CLAIMED"
					elseif isReady then "COMPLETED!"
					else string.format("%d / %d", cur, qr.Def.Goal)

				if isClaimed then
					qr.ClaimBtn:SetAttribute("CanClaim", false)
					setGradient(qr.ClaimBtn, Color3.fromRGB(134, 144, 160), Color3.fromRGB(84, 92, 108))
					qr.ClaimBtnLbl.Text = "Claimed"
				elseif isReady then
					qr.ClaimBtn:SetAttribute("CanClaim", true)
					setGradient(qr.ClaimBtn, Color3.fromRGB(114, 255, 92), Color3.fromRGB(38, 194, 48))
					qr.ClaimBtnLbl.Text = "CLAIM!"
				else
					qr.ClaimBtn:SetAttribute("CanClaim", false)
					setGradient(qr.ClaimBtn, Color3.fromRGB(168, 176, 192), Color3.fromRGB(108, 116, 132))
					qr.ClaimBtnLbl.Text = "Locked"
				end
			end
			return anyReady
		end

		local dailyReady = refreshQuestList(dailyRefs, lastProfile.DailyProgress or {}, lastProfile.ClaimedDailyQuests or {})
		local weeklyReady = refreshQuestList(weeklyRefs, lastProfile.WeeklyProgress or {}, lastProfile.ClaimedWeeklyQuests or {})

		dailyFooterLbl.Text = "Daily Quests reset in " .. RewardsConfig.FormatCountdown(secUntilDay)
		weeklyFooterLbl.Text = "Weekly Quests reset in " .. RewardsConfig.FormatCountdown(secUntilWeek)

		-- Update Sidebar Bottom Timer Box
		if activeTab == "Weekly" then
			timerValLbl.Text = RewardsConfig.FormatCountdown(secUntilWeek)
		else
			timerValLbl.Text = RewardsConfig.FormatCountdown(secUntilDay)
		end

		-- Update Sidebar & HUD Red Notification Badges!
		sideTabRefs.Login.NotifDot.Visible = canClaimLogin
		sideTabRefs.Playtime.NotifDot.Visible = playtimeReady
		sideTabRefs.Daily.NotifDot.Visible = dailyReady
		sideTabRefs.Weekly.NotifDot.Visible = weeklyReady
		if params.HudNotifDot then
			params.HudNotifDot.Visible = (canClaimLogin or playtimeReady or dailyReady or weeklyReady)
		end
	end
	updateLiveTimersRef = refreshRewardsDisplay

	-- Live 1Hz UI timer tick (keeps Playtime & Reset countdowns smooth without server spam!)
	task.spawn(function()
		while root.Parent do
			task.wait(1)
			if lastProfile then
				refreshRewardsDisplay()
			end
		end
	end)

	return {
		Modal = root,
		SelectTab = selectTab,
		UpdateState = function(profile: any, serverUnix: number?)
			lastProfile = profile
			if type(serverUnix) == "number" and serverUnix > 0 then
				serverTimeOffset = serverUnix - os.clock()
			end
			basePlaytimeSec = profile.PlaytimeSeconds or 0
			basePlaytimeSyncedAt = os.clock()
			refreshRewardsDisplay()
		end,
	}
end

-- ============================================================
-- 2. BUILD OFFLINE EARNINGS POPUP (Exact Match to Reference Image 1!)
-- ============================================================
function RewardsAndOfflineUI.BuildOfflineEarningsModal(params: {
	Parent: ScreenGui,
	OnAction: (action: string, arg: any?) -> (),
	OnClose: () -> (),
})
	local modal = Instance.new("Frame")
	modal.Name = "OfflineEarningsModal"
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Size = UDim2.fromOffset(620, 382)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.BackgroundColor3 = MODAL_BG_COLOR
	modal.BackgroundTransparency = MODAL_BG_ALPHA
	modal.Active = true
	modal.Visible = false
	modal.ZIndex = 12
	modal.Parent = params.Parent
	corner(modal, 8)
	borderStroke(modal, Color3.fromRGB(10, 12, 18), 4.5)

	local popupScale = Instance.new("UIScale")
	popupScale.Name = "PopupScale"
	popupScale.Scale = 1
	popupScale.Parent = modal

	-- Bright Green Stud Header Bar ("OFFLINE EARNINGS" + Cash Stack + Red X!)
	local hdr = Instance.new("Frame")
	hdr.Name = "OfflineHeader"
	hdr.Size = UDim2.new(1, 0, 0, 68)
	hdr.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	hdr.ClipsDescendants = true
	hdr.ZIndex = 13
	hdr.Parent = modal
	corner(hdr, 6)
	setGradient(hdr, Color3.fromRGB(134, 255, 62), Color3.fromRGB(54, 206, 46))
	addStudOverlay(hdr, 20, 0.78, 6, Color3.fromRGB(0, 0, 0))

	local hdrDiv = Instance.new("Frame")
	hdrDiv.Size = UDim2.new(1, 0, 0, 4)
	hdrDiv.Position = UDim2.new(0, 0, 1, -4)
	hdrDiv.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
	hdrDiv.BorderSizePixel = 0
	hdrDiv.ZIndex = 15
	hdrDiv.Parent = hdr

	local cashIco = Instance.new("ImageLabel")
	cashIco.Size = UDim2.fromOffset(58, 58)
	cashIco.Position = UDim2.new(0, 14, 0.5, -29)
	cashIco.Rotation = -6
	cashIco.BackgroundTransparency = 1
	cashIco.Image = ICON_CASH
	cashIco.ScaleType = Enum.ScaleType.Fit
	cashIco.ZIndex = 14
	cashIco.Parent = hdr

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -154, 0, 44)
	titleLbl.Position = UDim2.new(0, 82, 0.5, -22)
	titleLbl.BackgroundTransparency = 1
	titleLbl.FontFace = Constants.GAME_FONT
	titleLbl.Text = "OFFLINE EARNINGS"
	titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextScaled = true
	titleLbl.ZIndex = 14
	titleLbl.Parent = hdr
	textOutline(titleLbl, 4.0)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseOffline"
	closeBtn.Size = UDim2.fromOffset(46, 46)
	closeBtn.Position = UDim2.new(1, -58, 0.5, -23)
	closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Text = ""
	closeBtn.AutoButtonColor = true
	closeBtn.ClipsDescendants = true
	closeBtn.ZIndex = 15
	closeBtn.Parent = hdr
	corner(closeBtn, 8)
	borderStroke(closeBtn, Color3.fromRGB(10, 12, 18), 3.6)
	setGradient(closeBtn, Color3.fromRGB(255, 96, 96), Color3.fromRGB(214, 42, 46))
	addStudOverlay(closeBtn, 16, 0.78, 8, Color3.fromRGB(0, 0, 0))

	local closeX = Instance.new("TextLabel")
	closeX.Size = UDim2.fromScale(1, 1)
	closeX.BackgroundTransparency = 1
	closeX.FontFace = Constants.GAME_FONT
	closeX.Text = "X"
	closeX.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeX.TextScaled = true
	closeX.ZIndex = 16
	closeX.Parent = closeBtn
	textOutline(closeX, 2.8)

	-- Subtitle
	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -40, 0, 38)
	subLbl.Position = UDim2.fromOffset(20, 82)
	subLbl.BackgroundTransparency = 1
	subLbl.FontFace = Constants.GAME_FONT
	subLbl.Text = "While you were offline, you earned..."
	subLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	subLbl.TextScaled = true
	subLbl.ZIndex = 14
	subLbl.Parent = modal
	textOutline(subLbl, 3.2)

	local awayLbl = Instance.new("TextLabel")
	awayLbl.Size = UDim2.new(1, -40, 0, 20)
	awayLbl.Position = UDim2.fromOffset(20, 120)
	awayLbl.BackgroundTransparency = 1
	awayLbl.FontFace = Constants.GAME_FONT
	awayLbl.Text = "Away for 0m"
	awayLbl.TextColor3 = Color3.fromRGB(186, 224, 255)
	awayLbl.TextScaled = true
	awayLbl.ZIndex = 14
	awayLbl.Parent = modal
	textOutline(awayLbl, 2.2)

	-- Split Comparison: CURRENT vs DOUBLE with thin center divider!
	local divider = Instance.new("Frame")
	divider.AnchorPoint = Vector2.new(0.5, 0)
	divider.Size = UDim2.fromOffset(2, 92)
	divider.Position = UDim2.new(0.5, 0, 0, 150)
	divider.BackgroundColor3 = Color3.fromRGB(210, 220, 232)
	divider.BackgroundTransparency = 0.35
	divider.BorderSizePixel = 0
	divider.ZIndex = 14
	divider.Parent = modal

	local curTitle = Instance.new("TextLabel")
	curTitle.Size = UDim2.new(0.46, 0, 0, 26)
	curTitle.Position = UDim2.new(0.02, 0, 0, 150)
	curTitle.BackgroundTransparency = 1
	curTitle.FontFace = Constants.GAME_FONT
	curTitle.Text = "CURRENT"
	curTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	curTitle.TextScaled = true
	curTitle.ZIndex = 14
	curTitle.Parent = modal
	textOutline(curTitle, 2.6)

	local curAmtLbl = Instance.new("TextLabel")
	curAmtLbl.Size = UDim2.new(0.46, 0, 0, 56)
	curAmtLbl.Position = UDim2.new(0.02, 0, 0, 182)
	curAmtLbl.BackgroundTransparency = 1
	curAmtLbl.FontFace = Constants.GAME_FONT
	curAmtLbl.Text = "$0"
	curAmtLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	curAmtLbl.TextScaled = true
	curAmtLbl.ZIndex = 14
	curAmtLbl.Parent = modal
	textOutline(curAmtLbl, 4.0)

	local dblTitle = Instance.new("TextLabel")
	dblTitle.Size = UDim2.new(0.46, 0, 0, 26)
	dblTitle.Position = UDim2.new(0.52, 0, 0, 150)
	dblTitle.BackgroundTransparency = 1
	dblTitle.FontFace = Constants.GAME_FONT
	dblTitle.Text = "DOUBLE"
	dblTitle.TextColor3 = Color3.fromRGB(118, 255, 68)
	dblTitle.TextScaled = true
	dblTitle.ZIndex = 14
	dblTitle.Parent = modal
	textOutline(dblTitle, 2.6)

	local dblAmtLbl = Instance.new("TextLabel")
	dblAmtLbl.Size = UDim2.new(0.46, 0, 0, 56)
	dblAmtLbl.Position = UDim2.new(0.52, 0, 0, 182)
	dblAmtLbl.BackgroundTransparency = 1
	dblAmtLbl.FontFace = Constants.GAME_FONT
	dblAmtLbl.Text = "$0"
	dblAmtLbl.TextColor3 = Color3.fromRGB(118, 255, 68)
	dblAmtLbl.TextScaled = true
	dblAmtLbl.ZIndex = 14
	dblAmtLbl.Parent = modal
	textOutline(dblAmtLbl, 4.0)

	-- Floating "x2" Badge above DOUBLE IT! button
	local x2Badge = Instance.new("TextLabel")
	x2Badge.Size = UDim2.fromOffset(72, 26)
	x2Badge.Position = UDim2.new(0.75, -36, 0, 262)
	x2Badge.BackgroundTransparency = 1
	x2Badge.FontFace = Constants.GAME_FONT
	x2Badge.Text = "x2"
	x2Badge.TextColor3 = Color3.fromRGB(255, 255, 255)
	x2Badge.TextScaled = true
	x2Badge.ZIndex = 16
	x2Badge.Parent = modal
	textOutline(x2Badge, 3.2)

	-- Bottom Left: Bright Green Stud "KEEP EARNINGS" button!
	local keepBtn = Instance.new("TextButton")
	keepBtn.Name = "KeepEarningsBtn"
	keepBtn.Size = UDim2.fromOffset(274, 70)
	keepBtn.Position = UDim2.new(0, 24, 1, -92)
	keepBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	keepBtn.Text = ""
	keepBtn.AutoButtonColor = true
	keepBtn.ClipsDescendants = true
	keepBtn.ZIndex = 14
	keepBtn.Parent = modal
	corner(keepBtn, 6)
	borderStroke(keepBtn, Color3.fromRGB(10, 12, 18), 3.6)
	setGradient(keepBtn, Color3.fromRGB(152, 255, 52), Color3.fromRGB(52, 208, 42))
	addStudOverlay(keepBtn, 18, 0.78, 6, Color3.fromRGB(0, 0, 0))

	local keepInnerBorder = Instance.new("Frame")
	keepInnerBorder.Size = UDim2.new(1, -6, 1, -6)
	keepInnerBorder.Position = UDim2.fromOffset(3, 3)
	keepInnerBorder.BackgroundTransparency = 1
	keepInnerBorder.ZIndex = 15
	keepInnerBorder.Parent = keepBtn
	corner(keepInnerBorder, 4)
	borderStroke(keepInnerBorder, Color3.fromRGB(255, 255, 255), 2.0)

	local keepLbl = Instance.new("TextLabel")
	keepLbl.Size = UDim2.new(1, -18, 0, 34)
	keepLbl.Position = UDim2.new(0, 9, 0.5, -17)
	keepLbl.BackgroundTransparency = 1
	keepLbl.FontFace = Constants.GAME_FONT
	keepLbl.Text = "KEEP EARNINGS"
	keepLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	keepLbl.TextScaled = true
	keepLbl.ZIndex = 16
	keepLbl.Parent = keepBtn
	textOutline(keepLbl, 3.0)

	-- Bottom Right: Bright Gold Stud "DOUBLE IT! [Robux] 19" button!
	local doubleBtn = Instance.new("TextButton")
	doubleBtn.Name = "DoubleItBtn"
	doubleBtn.Size = UDim2.fromOffset(274, 70)
	doubleBtn.Position = UDim2.new(1, -298, 1, -92)
	doubleBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	doubleBtn.Text = ""
	doubleBtn.AutoButtonColor = true
	doubleBtn.ClipsDescendants = true
	doubleBtn.ZIndex = 14
	doubleBtn.Parent = modal
	corner(doubleBtn, 6)
	borderStroke(doubleBtn, Color3.fromRGB(10, 12, 18), 3.6)
	setGradient(doubleBtn, Color3.fromRGB(255, 236, 62), Color3.fromRGB(246, 174, 22))
	addStudOverlay(doubleBtn, 18, 0.78, 6, Color3.fromRGB(0, 0, 0))

	local dblInnerBorder = Instance.new("Frame")
	dblInnerBorder.Size = UDim2.new(1, -6, 1, -6)
	dblInnerBorder.Position = UDim2.fromOffset(3, 3)
	dblInnerBorder.BackgroundTransparency = 1
	dblInnerBorder.ZIndex = 15
	dblInnerBorder.Parent = doubleBtn
	corner(dblInnerBorder, 4)
	borderStroke(dblInnerBorder, Color3.fromRGB(255, 255, 255), 2.0)

	local dblTopLbl = Instance.new("TextLabel")
	dblTopLbl.Size = UDim2.new(1, -16, 0, 30)
	dblTopLbl.Position = UDim2.fromOffset(8, 6)
	dblTopLbl.BackgroundTransparency = 1
	dblTopLbl.FontFace = Constants.GAME_FONT
	dblTopLbl.Text = "DOUBLE IT!"
	dblTopLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	dblTopLbl.TextScaled = true
	dblTopLbl.ZIndex = 16
	dblTopLbl.Parent = doubleBtn
	textOutline(dblTopLbl, 3.0)

	local priceRow = Instance.new("Frame")
	priceRow.AnchorPoint = Vector2.new(0.5, 0)
	priceRow.Size = UDim2.fromOffset(100, 26)
	priceRow.Position = UDim2.new(0.5, 0, 0, 38)
	priceRow.BackgroundTransparency = 1
	priceRow.ZIndex = 16
	priceRow.Parent = doubleBtn

	local prLayout = Instance.new("UIListLayout")
	prLayout.FillDirection = Enum.FillDirection.Horizontal
	prLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	prLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	prLayout.Padding = UDim.new(0, 5)
	prLayout.Parent = priceRow

	local robuxIco = Instance.new("ImageLabel")
	robuxIco.Size = UDim2.fromOffset(22, 22)
	robuxIco.BackgroundTransparency = 1
	robuxIco.Image = ICON_ROBUX
	robuxIco.ScaleType = Enum.ScaleType.Fit
	robuxIco.ZIndex = 16
	robuxIco.Parent = priceRow

	local priceLbl = Instance.new("TextLabel")
	priceLbl.Size = UDim2.fromOffset(44, 24)
	priceLbl.BackgroundTransparency = 1
	priceLbl.FontFace = Constants.GAME_FONT
	priceLbl.Text = tostring(Constants.OFFLINE_DOUBLE_ROBUX_PRICE)
	priceLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	priceLbl.TextXAlignment = Enum.TextXAlignment.Left
	priceLbl.TextScaled = true
	priceLbl.ZIndex = 16
	priceLbl.Parent = priceRow
	textOutline(priceLbl, 2.6)

	local function addBtnHover(btn: TextButton)
		local sc = Instance.new("UIScale")
		sc.Scale = 1
		sc.Parent = btn
		btn.MouseEnter:Connect(function()
			TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.04 }):Play()
		end)
		btn.MouseLeave:Connect(function()
			TweenService:Create(sc, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
		end)
	end
	addBtnHover(keepBtn)
	addBtnHover(doubleBtn)

	local function claimKeep()
		SoundController.PlayBuy()
		params.OnAction("ClaimOfflineEarnings", "Keep")
		params.OnClose()
	end

	keepBtn.MouseButton1Click:Connect(claimKeep)
	closeBtn.MouseButton1Click:Connect(claimKeep)
	doubleBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClick()
		params.OnAction("ClaimOfflineEarnings", "Double")
	end)

	return {
		Modal = modal,
		SetOffer = function(coins: number, elapsedSeconds: number)
			curAmtLbl.Text = "$" .. Constants.FormatNumber(coins)
			dblAmtLbl.Text = "$" .. Constants.FormatNumber(coins * 2)
			awayLbl.Text = "Away for " .. formatDurationHuman(elapsedSeconds)
		end,
	}
end

return RewardsAndOfflineUI
