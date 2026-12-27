--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))

local UIBuilder = {}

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
end

local function makeButton(props: {
	Name: string,
	Text: string,
	Size: UDim2,
	Position: UDim2?,
	Color: Color3,
	Parent: Instance,
	TextSize: number?,
}): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = props.Name
	btn.Size = props.Size
	if props.Position then
		btn.Position = props.Position
	end
	btn.BackgroundColor3 = props.Color
	btn.Font = Enum.Font.FredokaOne
	btn.Text = props.Text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextScaled = props.TextSize == nil
	if props.TextSize then
		btn.TextSize = props.TextSize
	end
	btn.AutoButtonColor = true
	btn.Parent = props.Parent
	corner(btn, 10)
	stroke(btn, Color3.fromRGB(28, 32, 46), 3)

	local textStroke = Instance.new("UIStroke")
	textStroke.Color = Color3.fromRGB(20, 24, 34)
	textStroke.Thickness = 2
	textStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	textStroke.Parent = btn

	return btn
end

local function makePill(parent: Instance, name: string, color: Color3, initialText: string): TextLabel
	local pill = Instance.new("Frame")
	pill.Name = name
	pill.Size = UDim2.fromOffset(156, 44)
	pill.BackgroundColor3 = Color3.fromRGB(30, 36, 52)
	pill.Parent = parent
	corner(pill, 12)
	stroke(pill, color, 3)

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Value"
	lbl.Size = UDim2.new(1, -14, 1, -6)
	lbl.Position = UDim2.new(0, 7, 0, 3)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = initialText
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.TextScaled = true
	lbl.Parent = pill
	return lbl
end

function UIBuilder.Create(callbacks: {
	OnAction: (action: string, arg: any?) -> (),
	OnToggleCamera: () -> (),
	OnSummonQuick: () -> (),
	OnCloseInspector: () -> (),
})
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local existing = playerGui:FindFirstChild("PixelHeroesUI")
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "PixelHeroesUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.Parent = playerGui

	-- ============================================================
	-- TOP BAR (Lobby & Stage Stats)
	-- ============================================================
	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, -24, 0, 52)
	topBar.Position = UDim2.new(0, 12, 0, 10)
	topBar.BackgroundTransparency = 1
	topBar.Parent = gui

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Horizontal
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topLayout.Padding = UDim.new(0, 10)
	topLayout.Parent = topBar

	local gemsLbl = makePill(topBar, "GemsPill", Color3.fromRGB(80, 212, 255), "💎 300")
	local winsLbl = makePill(topBar, "WinsPill", Color3.fromRGB(255, 206, 62), "🏆 0 Wins")
	local coinsLbl = makePill(topBar, "CoinsPill", Color3.fromRGB(255, 208, 66), "💰 150")
	local hpLbl = makePill(topBar, "HPPill", Color3.fromRGB(255, 92, 108), "❤️ 20/20")
	local waveLbl = makePill(topBar, "WavePill", Color3.fromRGB(168, 118, 255), "🌊 Wave 0/10")

	local coinsPill = topBar:FindFirstChild("CoinsPill") :: Frame
	local hpPill = topBar:FindFirstChild("HPPill") :: Frame
	local wavePill = topBar:FindFirstChild("WavePill") :: Frame
	local winsPill = topBar:FindFirstChild("WinsPill") :: Frame

	-- ============================================================
	-- LOBBY SIDEBAR BUTTONS (Left side, classic Roblox style)
	-- ============================================================
	local lobbyNav = Instance.new("Frame")
	lobbyNav.Name = "LobbyNav"
	lobbyNav.Size = UDim2.fromOffset(164, 210)
	lobbyNav.Position = UDim2.new(0, 16, 0.5, -105)
	lobbyNav.BackgroundTransparency = 1
	lobbyNav.Parent = gui

	local navLayout = Instance.new("UIListLayout")
	navLayout.Padding = UDim.new(0, 10)
	navLayout.Parent = lobbyNav

	local gachaNavBtn = makeButton({ Name = "GachaBtn", Text = "🎲 GACHA", Size = UDim2.fromOffset(160, 56), Color = Color3.fromRGB(62, 178, 255), Parent = lobbyNav })
	local partyNavBtn = makeButton({ Name = "PartyBtn", Text = "🛡️ PARTY", Size = UDim2.fromOffset(160, 56), Color = Color3.fromRGB(248, 164, 48), Parent = lobbyNav })
	local playNavBtn = makeButton({ Name = "PlayBtn", Text = "⚔️ PLAY TD", Size = UDim2.fromOffset(160, 56), Color = Color3.fromRGB(76, 204, 88), Parent = lobbyNav })

	-- ============================================================
	-- STAGE CONTROLS (Top-Right & Bottom Party/Summon Dock)
	-- ============================================================
	local stageRight = Instance.new("Frame")
	stageRight.Name = "StageRight"
	stageRight.Size = UDim2.fromOffset(156, 250)
	stageRight.Position = UDim2.new(1, -172, 0, 74)
	stageRight.BackgroundTransparency = 1
	stageRight.Visible = false
	stageRight.Parent = gui

	local srLayout = Instance.new("UIListLayout")
	srLayout.SortOrder = Enum.SortOrder.LayoutOrder
	srLayout.Padding = UDim.new(0, 8)
	srLayout.Parent = stageRight

	local startWaveBtn = makeButton({ Name = "StartWaveBtn", Text = "▶ START WAVE", Size = UDim2.fromOffset(152, 46), Color = Color3.fromRGB(72, 204, 86), Parent = stageRight })
	startWaveBtn.LayoutOrder = 1
	local speedBtn = makeButton({ Name = "SpeedBtn", Text = "⚡ SPEED: 1x", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(245, 166, 46), Parent = stageRight })
	speedBtn.LayoutOrder = 2
	local autoBtn = makeButton({ Name = "AutoBtn", Text = "🔁 AUTO: OFF", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(118, 128, 148), Parent = stageRight })
	autoBtn.LayoutOrder = 3
	local camBtn = makeButton({ Name = "CamBtn", Text = "📷 CAM: TD", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(76, 146, 238), Parent = stageRight })
	camBtn.LayoutOrder = 4
	local lobbyBtn = makeButton({ Name = "LobbyBtn", Text = "🏠 LOBBY", Size = UDim2.fromOffset(152, 42), Color = Color3.fromRGB(224, 78, 86), Parent = stageRight })
	lobbyBtn.LayoutOrder = 5

	-- Bottom Party & Random Summon Dock (Stage only)
	local stageBottom = Instance.new("Frame")
	stageBottom.Name = "StageBottom"
	stageBottom.Size = UDim2.fromOffset(640, 106)
	stageBottom.Position = UDim2.new(0.5, -320, 1, -118)
	stageBottom.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
	stageBottom.BackgroundTransparency = 0.1
	stageBottom.Visible = false
	stageBottom.Parent = gui
	corner(stageBottom, 16)
	stroke(stageBottom, Color3.fromRGB(72, 86, 114), 3)

	local partySlotsFrame = Instance.new("Frame")
	partySlotsFrame.Name = "PartySlots"
	partySlotsFrame.Size = UDim2.new(0, 412, 1, -16)
	partySlotsFrame.Position = UDim2.new(0, 12, 0, 8)
	partySlotsFrame.BackgroundTransparency = 1
	partySlotsFrame.Parent = stageBottom

	local psLayout = Instance.new("UIListLayout")
	psLayout.FillDirection = Enum.FillDirection.Horizontal
	psLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	psLayout.Padding = UDim.new(0, 8)
	psLayout.Parent = partySlotsFrame

	local quickSummonBtn = makeButton({
		Name = "QuickSummonBtn",
		Text = "🎲 SUMMON\n50 💰",
		Size = UDim2.new(0, 194, 1, -16),
		Position = UDim2.new(1, -206, 0, 8),
		Color = Color3.fromRGB(76, 206, 92),
		Parent = stageBottom,
	})

	-- ============================================================
	-- TOWER INSPECTOR POPUP (Bottom-Left in Stage)
	-- ============================================================
	local inspector = Instance.new("Frame")
	inspector.Name = "TowerInspector"
	inspector.Size = UDim2.fromOffset(250, 210)
	inspector.Position = UDim2.new(0, 16, 1, -226)
	inspector.BackgroundColor3 = Color3.fromRGB(28, 34, 50)
	inspector.Visible = false
	inspector.Parent = gui
	corner(inspector, 14)
	stroke(inspector, Color3.fromRGB(255, 206, 68), 3)

	local inspTitle = Instance.new("TextLabel")
	inspTitle.Size = UDim2.new(1, -46, 0, 32)
	inspTitle.Position = UDim2.new(0, 12, 0, 8)
	inspTitle.BackgroundTransparency = 1
	inspTitle.Font = Enum.Font.FredokaOne
	inspTitle.Text = "Hero Lv.1"
	inspTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	inspTitle.TextXAlignment = Enum.TextXAlignment.Left
	inspTitle.TextScaled = true
	inspTitle.Parent = inspector

	local inspClose = makeButton({ Name = "Close", Text = "X", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -38, 0, 8), Color = Color3.fromRGB(215, 70, 76), Parent = inspector })

	local inspStats = Instance.new("TextLabel")
	inspStats.Size = UDim2.new(1, -24, 0, 68)
	inspStats.Position = UDim2.new(0, 12, 0, 44)
	inspStats.BackgroundTransparency = 1
	inspStats.Font = Enum.Font.GothamBold
	inspStats.Text = "DMG: 18 | RNG: 22 | CD: 0.65s"
	inspStats.TextColor3 = Color3.fromRGB(210, 224, 245)
	inspStats.TextXAlignment = Enum.TextXAlignment.Left
	inspStats.TextYAlignment = Enum.TextYAlignment.Top
	inspStats.TextWrapped = true
	inspStats.TextSize = 15
	inspStats.Parent = inspector

	local upgradeBtn = makeButton({ Name = "UpgradeBtn", Text = "⬆ UPGRADE (60 💰)", Size = UDim2.new(1, -24, 0, 40), Position = UDim2.new(0, 12, 0, 114), Color = Color3.fromRGB(68, 198, 92), Parent = inspector })
	local sellBtn = makeButton({ Name = "SellBtn", Text = "💰 SELL (+32 💰)", Size = UDim2.new(1, -24, 0, 38), Position = UDim2.new(0, 12, 0, 162), Color = Color3.fromRGB(224, 82, 82), Parent = inspector })

	-- ============================================================
	-- GACHA MODAL (With Exact % Odds)
	-- ============================================================
	local gachaModal = Instance.new("Frame")
	gachaModal.Name = "GachaModal"
	gachaModal.Size = UDim2.fromOffset(560, 410)
	gachaModal.Position = UDim2.new(0.5, -280, 0.5, -205)
	gachaModal.BackgroundColor3 = Color3.fromRGB(26, 32, 48)
	gachaModal.Visible = false
	gachaModal.Parent = gui
	corner(gachaModal, 18)
	stroke(gachaModal, Color3.fromRGB(80, 212, 255), 4)

	local gTitle = Instance.new("TextLabel")
	gTitle.Size = UDim2.new(1, -60, 0, 42)
	gTitle.Position = UDim2.new(0, 16, 0, 10)
	gTitle.BackgroundTransparency = 1
	gTitle.Font = Enum.Font.FredokaOne
	gTitle.Text = "✨ PIXEL HERO GACHA"
	gTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	gTitle.TextXAlignment = Enum.TextXAlignment.Left
	gTitle.TextScaled = true
	gTitle.Parent = gachaModal

	local gClose = makeButton({ Name = "CloseGacha", Text = "X", Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, -46, 0, 12), Color = Color3.fromRGB(220, 74, 78), Parent = gachaModal })

	local oddsGrid = Instance.new("Frame")
	oddsGrid.Size = UDim2.new(1, -32, 0, 210)
	oddsGrid.Position = UDim2.new(0, 16, 0, 60)
	oddsGrid.BackgroundTransparency = 1
	oddsGrid.Parent = gachaModal

	local oddsLayout = Instance.new("UIGridLayout")
	oddsLayout.CellSize = UDim2.fromOffset(168, 96)
	oddsLayout.CellPadding = UDim2.fromOffset(10, 10)
	oddsLayout.Parent = oddsGrid

	for _, unit in ipairs(Units.List) do
		local card = Instance.new("Frame")
		card.BackgroundColor3 = Color3.fromRGB(36, 44, 66)
		card.Parent = oddsGrid
		corner(card, 12)
		stroke(card, Units.RarityColors[unit.Rarity], 3)

		local icon = Instance.new("TextLabel")
		icon.Size = UDim2.new(1, 0, 0, 38)
		icon.Position = UDim2.new(0, 0, 0, 4)
		icon.BackgroundTransparency = 1
		icon.Text = unit.Icon
		icon.TextScaled = true
		icon.Parent = card

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -8, 0, 24)
		nameLbl.Position = UDim2.new(0, 4, 0, 42)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.FredokaOne
		nameLbl.Text = unit.Name
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.TextScaled = true
		nameLbl.Parent = card

		local oddLbl = Instance.new("TextLabel")
		oddLbl.Size = UDim2.new(1, -8, 0, 22)
		oddLbl.Position = UDim2.new(0, 4, 0, 68)
		oddLbl.BackgroundTransparency = 1
		oddLbl.Font = Enum.Font.GothamBold
		oddLbl.Text = string.format("%s • %.1f%%", unit.Rarity, unit.Odds)
		oddLbl.TextColor3 = Units.RarityColors[unit.Rarity]
		oddLbl.TextScaled = true
		oddLbl.Parent = card
	end

	local gachaResultBox = Instance.new("TextLabel")
	gachaResultBox.Size = UDim2.new(1, -32, 0, 46)
	gachaResultBox.Position = UDim2.new(0, 16, 0, 282)
	gachaResultBox.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
	gachaResultBox.Font = Enum.Font.FredokaOne
	gachaResultBox.Text = "Roll to unlock stronger Pixel Heroes!"
	gachaResultBox.TextColor3 = Color3.fromRGB(255, 230, 120)
	gachaResultBox.TextWrapped = true
	gachaResultBox.TextScaled = true
	gachaResultBox.Parent = gachaModal
	corner(gachaResultBox, 10)

	local roll1Btn = makeButton({
		Name = "Roll1Btn",
		Text = string.format("🎲 ROLL 1x (%d 💎)", Constants.GACHA_SINGLE_COST),
		Size = UDim2.fromOffset(250, 54),
		Position = UDim2.new(0, 16, 1, -68),
		Color = Color3.fromRGB(64, 176, 255),
		Parent = gachaModal,
	})
	local roll5Btn = makeButton({
		Name = "Roll5Btn",
		Text = string.format("✨ ROLL 5x (%d 💎)", Constants.GACHA_MULTI_COST),
		Size = UDim2.fromOffset(250, 54),
		Position = UDim2.new(1, -266, 1, -68),
		Color = Color3.fromRGB(192, 92, 255),
		Parent = gachaModal,
	})

	-- ============================================================
	-- PARTY LOADOUT MODAL
	-- ============================================================
	local partyModal = Instance.new("Frame")
	partyModal.Name = "PartyModal"
	partyModal.Size = UDim2.fromOffset(560, 390)
	partyModal.Position = UDim2.new(0.5, -280, 0.5, -195)
	partyModal.BackgroundColor3 = Color3.fromRGB(26, 32, 48)
	partyModal.Visible = false
	partyModal.Parent = gui
	corner(partyModal, 18)
	stroke(partyModal, Color3.fromRGB(255, 186, 62), 4)

	local pTitle = Instance.new("TextLabel")
	pTitle.Size = UDim2.new(1, -60, 0, 40)
	pTitle.Position = UDim2.new(0, 16, 0, 10)
	pTitle.BackgroundTransparency = 1
	pTitle.Font = Enum.Font.FredokaOne
	pTitle.Text = "🛡️ PARTY LOADOUT (Equip up to 5)"
	pTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	pTitle.TextXAlignment = Enum.TextXAlignment.Left
	pTitle.TextScaled = true
	pTitle.Parent = partyModal

	local pClose = makeButton({ Name = "CloseParty", Text = "X", Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, -46, 0, 12), Color = Color3.fromRGB(220, 74, 78), Parent = partyModal })

	local partyHint = Instance.new("TextLabel")
	partyHint.Size = UDim2.new(1, -32, 0, 26)
	partyHint.Position = UDim2.new(0, 16, 0, 52)
	partyHint.BackgroundTransparency = 1
	partyHint.Font = Enum.Font.GothamBold
	partyHint.Text = "In Stage, Summon picks a RANDOM hero from your equipped Party!"
	partyHint.TextColor3 = Color3.fromRGB(185, 210, 245)
	partyHint.TextXAlignment = Enum.TextXAlignment.Left
	partyHint.TextScaled = true
	partyHint.Parent = partyModal

	local partyGrid = Instance.new("Frame")
	partyGrid.Size = UDim2.new(1, -32, 0, 286)
	partyGrid.Position = UDim2.new(0, 16, 0, 86)
	partyGrid.BackgroundTransparency = 1
	partyGrid.Parent = partyModal

	local pGridLayout = Instance.new("UIGridLayout")
	pGridLayout.CellSize = UDim2.fromOffset(168, 132)
	pGridLayout.CellPadding = UDim2.fromOffset(10, 10)
	pGridLayout.Parent = partyGrid

	-- ============================================================
	-- VICTORY / DEFEAT OVERLAY
	-- ============================================================
	local resultModal = Instance.new("Frame")
	resultModal.Name = "ResultModal"
	resultModal.Size = UDim2.fromOffset(420, 230)
	resultModal.Position = UDim2.new(0.5, -210, 0.5, -115)
	resultModal.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
	resultModal.Visible = false
	resultModal.Parent = gui
	corner(resultModal, 18)
	stroke(resultModal, Color3.fromRGB(255, 212, 64), 4)

	local resultTitle = Instance.new("TextLabel")
	resultTitle.Size = UDim2.new(1, -24, 0, 58)
	resultTitle.Position = UDim2.new(0, 12, 0, 18)
	resultTitle.BackgroundTransparency = 1
	resultTitle.Font = Enum.Font.FredokaOne
	resultTitle.Text = "VICTORY!"
	resultTitle.TextColor3 = Color3.fromRGB(255, 220, 72)
	resultTitle.TextScaled = true
	resultTitle.Parent = resultModal

	local resultSub = Instance.new("TextLabel")
	resultSub.Size = UDim2.new(1, -24, 0, 42)
	resultSub.Position = UDim2.new(0, 12, 0, 84)
	resultSub.BackgroundTransparency = 1
	resultSub.Font = Enum.Font.GothamBold
	resultSub.Text = "You defended Emerald Sky Keep!"
	resultSub.TextColor3 = Color3.fromRGB(220, 232, 250)
	resultSub.TextScaled = true
	resultSub.Parent = resultModal

	local replayBtn = makeButton({ Name = "ReplayBtn", Text = "🔄 PLAY AGAIN", Size = UDim2.fromOffset(180, 54), Position = UDim2.new(0, 20, 1, -72), Color = Color3.fromRGB(72, 204, 88), Parent = resultModal })
	local backLobbyBtn = makeButton({ Name = "BackLobbyBtn", Text = "🏠 LOBBY", Size = UDim2.fromOffset(180, 54), Position = UDim2.new(1, -200, 1, -72), Color = Color3.fromRGB(68, 152, 240), Parent = resultModal })

	-- ============================================================
	-- TOAST BANNER (Top Center below TopBar)
	-- ============================================================
	local toastLbl = Instance.new("TextLabel")
	toastLbl.Name = "Toast"
	toastLbl.Size = UDim2.fromOffset(480, 40)
	toastLbl.Position = UDim2.new(0.5, -240, 0, 70)
	toastLbl.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
	toastLbl.BackgroundTransparency = 0.1
	toastLbl.Font = Enum.Font.FredokaOne
	toastLbl.Text = ""
	toastLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	toastLbl.TextScaled = true
	toastLbl.Visible = false
	toastLbl.Parent = gui
	corner(toastLbl, 10)
	stroke(toastLbl, Color3.fromRGB(255, 255, 255), 2)

	-- Button Wiring
	gachaNavBtn.MouseButton1Click:Connect(function()
		partyModal.Visible = false
		gachaModal.Visible = not gachaModal.Visible
	end)
	partyNavBtn.MouseButton1Click:Connect(function()
		gachaModal.Visible = false
		partyModal.Visible = not partyModal.Visible
	end)
	playNavBtn.MouseButton1Click:Connect(function()
		gachaModal.Visible = false
		partyModal.Visible = false
		callbacks.OnAction("EnterStage")
	end)
	gClose.MouseButton1Click:Connect(function() gachaModal.Visible = false end)
	pClose.MouseButton1Click:Connect(function() partyModal.Visible = false end)
	roll1Btn.MouseButton1Click:Connect(function() callbacks.OnAction("RollGacha", 1) end)
	roll5Btn.MouseButton1Click:Connect(function() callbacks.OnAction("RollGacha", Constants.GACHA_MULTI_COUNT) end)
	startWaveBtn.MouseButton1Click:Connect(function() callbacks.OnAction("StartWave") end)
	speedBtn.MouseButton1Click:Connect(function() callbacks.OnAction("ToggleSpeed") end)
	autoBtn.MouseButton1Click:Connect(function() callbacks.OnAction("ToggleAutoWave") end)
	camBtn.MouseButton1Click:Connect(function() callbacks.OnToggleCamera() end)
	lobbyBtn.MouseButton1Click:Connect(function() callbacks.OnAction("LeaveStage") end)
	quickSummonBtn.MouseButton1Click:Connect(function() callbacks.OnSummonQuick() end)
	replayBtn.MouseButton1Click:Connect(function() callbacks.OnAction("ReplayStage") end)
	backLobbyBtn.MouseButton1Click:Connect(function() callbacks.OnAction("LeaveStage") end)
	inspClose.MouseButton1Click:Connect(function() callbacks.OnCloseInspector() end)

	local selectedPadForInspector: number? = nil
	upgradeBtn.MouseButton1Click:Connect(function()
		if selectedPadForInspector then
			callbacks.OnAction("UpgradeTower", selectedPadForInspector)
		end
	end)
	sellBtn.MouseButton1Click:Connect(function()
		if selectedPadForInspector then
			callbacks.OnAction("SellTower", selectedPadForInspector)
			callbacks.OnCloseInspector()
		end
	end)

	local toastToken = 0
	local api = {}

	function api.ShowToast(text: string, color: Color3?)
		toastToken += 1
		local myToken = toastToken
		toastLbl.Text = text
		toastLbl.TextColor3 = color or Color3.fromRGB(255, 255, 255)
		toastLbl.Visible = true
		toastLbl.Position = UDim2.new(0.5, -240, 0, 62)
		TweenService:Create(toastLbl, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -240, 0, 72),
		}):Play()
		task.delay(2.6, function()
			if toastToken == myToken then
				toastLbl.Visible = false
			end
		end)
	end

	function api.OpenGacha()
		partyModal.Visible = false
		gachaModal.Visible = true
	end

	function api.OpenParty()
		gachaModal.Visible = false
		partyModal.Visible = true
	end

	function api.ShowGachaResults(results: { { UnitId: string, IsNew: boolean } })
		local names = {}
		for _, r in ipairs(results) do
			local u = Units.ById[r.UnitId]
			if u then
				table.insert(names, string.format("%s %s%s", u.Icon, u.Name, if r.IsNew then " [NEW!]" else ""))
			end
		end
		gachaResultBox.Text = "Pulled: " .. table.concat(names, "  •  ")
	end

	function api.SetCameraModeLabel(isTD: boolean)
		camBtn.Text = if isTD then "📷 CAM: TD" else "📷 CAM: FREE"
	end

	function api.ShowInspector(towerData: { PadId: number, UnitId: string, Level: number, TotalSpent: number }?)
		if not towerData then
			selectedPadForInspector = nil
			inspector.Visible = false
			return
		end
		selectedPadForInspector = towerData.PadId
		local def = Units.ById[towerData.UnitId]
		local stats = Units.GetStatsAtLevel(towerData.UnitId, towerData.Level)
		inspTitle.Text = string.format("%s %s Lv.%d", def.Icon, def.Name, towerData.Level)
		inspStats.Text = string.format(
			"DMG: %d   RNG: %d   CD: %.2fs\n%s",
			stats.Damage,
			math.floor(stats.Range),
			stats.Cooldown,
			def.Description
		)
		if towerData.Level >= Constants.MAX_TOWER_LEVEL then
			upgradeBtn.Text = "★ MAX LEVEL ★"
			upgradeBtn.BackgroundColor3 = Color3.fromRGB(130, 140, 160)
		else
			upgradeBtn.Text = string.format("⬆ UPGRADE (%d 💰)", stats.UpgradeCost)
			upgradeBtn.BackgroundColor3 = Color3.fromRGB(68, 198, 92)
		end
		local refund = math.floor(towerData.TotalSpent * Constants.SELL_REFUND_RATIO)
		sellBtn.Text = string.format("💰 SELL (+%d 💰)", refund)
		inspector.Visible = true
	end

	function api.RenderState(state: any)
		local profile = state.Profile
		local m = state.Match
		local inStage = state.InStage == true

		gemsLbl.Text = "💎 " .. tostring(profile.Gems)
		winsLbl.Text = "🏆 " .. tostring(profile.Wins) .. " Wins"
		coinsLbl.Text = "💰 " .. tostring(m.Coins)
		hpLbl.Text = string.format("❤️ %d/%d", m.BaseHP, m.MaxBaseHP)
		waveLbl.Text = string.format("🌊 Wave %d/%d", m.Wave, m.TotalWaves)

		winsPill.Visible = not inStage
		coinsPill.Visible = inStage
		hpPill.Visible = inStage
		wavePill.Visible = inStage

		lobbyNav.Visible = not inStage
		stageRight.Visible = inStage
		stageBottom.Visible = inStage
		if not inStage then
			gachaModal.Visible = gachaModal.Visible
			inspector.Visible = false
			resultModal.Visible = false
		else
			gachaModal.Visible = false
			partyModal.Visible = false
		end

		startWaveBtn.Text = if m.WaveInProgress then "⚔️ FIGHTING..." else "▶ START WAVE"
		startWaveBtn.BackgroundColor3 = if m.WaveInProgress then Color3.fromRGB(110, 120, 140) else Color3.fromRGB(72, 204, 86)
		speedBtn.Text = string.format("⚡ SPEED: %dx", m.GameSpeed)
		autoBtn.Text = if m.AutoWave then "🔁 AUTO: ON" else "🔁 AUTO: OFF"
		autoBtn.BackgroundColor3 = if m.AutoWave then Color3.fromRGB(68, 186, 255) else Color3.fromRGB(118, 128, 148)
		quickSummonBtn.Text = string.format("🎲 SUMMON\n%d 💰", m.SummonCost)
		quickSummonBtn.BackgroundColor3 = if m.Coins >= m.SummonCost then Color3.fromRGB(76, 206, 92) else Color3.fromRGB(130, 96, 96)

		-- Victory / Defeat modal
		if inStage and m.MatchResult ~= "None" then
			resultModal.Visible = true
			if m.MatchResult == "Victory" then
				resultTitle.Text = "🏆 VICTORY!"
				resultTitle.TextColor3 = Color3.fromRGB(255, 220, 72)
				resultSub.Text = "Emerald Sky Keep Saved! Gems awarded!"
			else
				resultTitle.Text = "💀 DEFEAT"
				resultTitle.TextColor3 = Color3.fromRGB(255, 96, 102)
				resultSub.Text = string.format("Reached Wave %d — Roll stronger heroes in Lobby!", m.Wave)
			end
		else
			resultModal.Visible = false
		end

		-- Rebuild Party Grid in Party Modal
		for _, child in ipairs(partyGrid:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for _, unit in ipairs(Units.List) do
			local count = profile.OwnedUnits[unit.Id] or 0
			local equipped = table.find(profile.Party, unit.Id) ~= nil
			local card = Instance.new("TextButton")
			card.BackgroundColor3 = if equipped then Color3.fromRGB(46, 78, 56) elseif count > 0 then Color3.fromRGB(36, 44, 66) else Color3.fromRGB(26, 28, 38)
			card.Text = ""
			card.AutoButtonColor = count > 0
			card.Parent = partyGrid
			corner(card, 12)
			stroke(card, if equipped then Color3.fromRGB(102, 245, 128) else Units.RarityColors[unit.Rarity], 3)

			local ico = Instance.new("TextLabel")
			ico.Size = UDim2.new(1, 0, 0, 42)
			ico.Position = UDim2.new(0, 0, 0, 6)
			ico.BackgroundTransparency = 1
			ico.Text = if count > 0 then unit.Icon else "🔒"
			ico.TextScaled = true
			ico.Parent = card

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.new(1, -10, 0, 26)
			nm.Position = UDim2.new(0, 5, 0, 50)
			nm.BackgroundTransparency = 1
			nm.Font = Enum.Font.FredokaOne
			nm.Text = unit.Name
			nm.TextColor3 = if count > 0 then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(130, 138, 155)
			nm.TextScaled = true
			nm.Parent = card

			local st = Instance.new("TextLabel")
			st.Size = UDim2.new(1, -10, 0, 22)
			st.Position = UDim2.new(0, 5, 0, 78)
			st.BackgroundTransparency = 1
			st.Font = Enum.Font.GothamBold
			st.Text = if equipped then "✓ IN PARTY" elseif count > 0 then string.format("Owned x%d (Click)", count) else "Locked (Gacha)"
			st.TextColor3 = if equipped then Color3.fromRGB(120, 255, 145) else Color3.fromRGB(180, 194, 218)
			st.TextScaled = true
			st.Parent = card

			local rLbl = Instance.new("TextLabel")
			rLbl.Size = UDim2.new(1, -10, 0, 18)
			rLbl.Position = UDim2.new(0, 5, 0, 104)
			rLbl.BackgroundTransparency = 1
			rLbl.Font = Enum.Font.GothamBold
			rLbl.Text = unit.Rarity
			rLbl.TextColor3 = Units.RarityColors[unit.Rarity]
			rLbl.TextScaled = true
			rLbl.Parent = card

			if count > 0 then
				card.MouseButton1Click:Connect(function()
					callbacks.OnAction("ToggleParty", unit.Id)
				end)
			end
		end

		-- Rebuild Bottom Party Slots (Stage dock)
		for _, child in ipairs(partySlotsFrame:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for i = 1, Constants.MAX_PARTY_SIZE do
			local uid = profile.Party[i]
			local slot = Instance.new("Frame")
			slot.Size = UDim2.fromOffset(74, 86)
			slot.BackgroundColor3 = Color3.fromRGB(38, 46, 66)
			slot.Parent = partySlotsFrame
			corner(slot, 10)

			if uid and Units.ById[uid] then
				local u = Units.ById[uid]
				stroke(slot, Units.RarityColors[u.Rarity], 3)

				local ico = Instance.new("TextLabel")
				ico.Size = UDim2.new(1, 0, 0, 44)
				ico.Position = UDim2.new(0, 0, 0, 6)
				ico.BackgroundTransparency = 1
				ico.Text = u.Icon
				ico.TextScaled = true
				ico.Parent = slot

				local nm = Instance.new("TextLabel")
				nm.Size = UDim2.new(1, -6, 0, 26)
				nm.Position = UDim2.new(0, 3, 0, 54)
				nm.BackgroundTransparency = 1
				nm.Font = Enum.Font.FredokaOne
				nm.Text = u.Name
				nm.TextColor3 = Color3.fromRGB(255, 255, 255)
				nm.TextScaled = true
				nm.Parent = slot
			else
				stroke(slot, Color3.fromRGB(64, 72, 92), 2)
				local emptyLbl = Instance.new("TextLabel")
				emptyLbl.Size = UDim2.fromScale(1, 1)
				emptyLbl.BackgroundTransparency = 1
				emptyLbl.Font = Enum.Font.FredokaOne
				emptyLbl.Text = "+"
				emptyLbl.TextColor3 = Color3.fromRGB(96, 108, 130)
				emptyLbl.TextScaled = true
				emptyLbl.Parent = slot
			end
		end

		-- Refresh Inspector if open
		if selectedPadForInspector then
			local updated = m.Towers[tostring(selectedPadForInspector)]
			api.ShowInspector(updated)
		end
	end

	return api
end

return UIBuilder
