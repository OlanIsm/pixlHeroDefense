--!strict

-- Interactive New-Player Guided Tutorial with Classic-Stud Chat Box,
-- 3D Glowing Guiding Beam + Bouncing 3D Target Arrow, and 2D GUI Pointer Arrow!
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local TutorialController = {}

local localPlayer = Players.LocalPlayer

local STUD_TILE = "rbxassetid://6372755229"
local DOWN_ARROW_ICON = "rbxassetid://17368169201" -- DevJoob Down Arrow icon

type TutorialCallbacks = {
	GetHotbarSlotButton: (slotIdx: number) -> TextButton?,
	OnComplete: () -> (),
}

local callbacksRef: TutorialCallbacks? = nil
local tutorialGui: ScreenGui? = nil
local active = false
local completed = false
local currentStep = 0 -- 1=Roll, 2=Buy, 3=Equip&Place, 4=ClaimCoins, 5=Upgrade, 6=Done
local hasPulledLever = false
local hasClaimedCoins = false
local currentActiveSlot: number? = nil
local lastProfile: any = nil
local lastSubMessage = ""
local typeSeqId = 0

-- UI elements
local chatWrap: Frame? = nil
local chatScale: UIScale? = nil
local portraitScale: UIScale? = nil
local stepBadgeLbl: TextLabel? = nil
local bodyLbl: TextLabel? = nil
local guiArrowWrap: Frame? = nil
local guiArrowTag: TextLabel? = nil

-- 3D World Guiding Beam + Floating 3D Target Arrow
local guideBeam: Beam? = nil
local playerAttach: Attachment? = nil
local targetAnchorPart: Part? = nil
local targetAttach: Attachment? = nil
local worldArrowGui: BillboardGui? = nil
local worldArrowImg: ImageLabel? = nil
local renderConn: RBXScriptConnection? = nil

local function getMyPlot(): Folder?
	local pid = localPlayer:GetAttribute("AssignedPlotId")
	if type(pid) ~= "number" then return nil end
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local pf = if plots then plots:FindFirstChild("Plot_" .. tostring(pid)) else nil
	return if pf and pf:IsA("Folder") then pf else nil
end

local function hasAnyUpgrade(profile: any): boolean
	if type(profile) ~= "table" then return false end
	return (profile.DamageLevel or 1) > 1
		or (profile.CoinLevel or 1) > 1
		or (profile.BaseHpLevel or 1) > 1
		or (profile.LuckLevel or 1) > 1
		or (profile.RollSlotsLevel or 1) > 1
		or (profile.GameSpeedLevel or 1) > 1
		or (profile.BossLevel or 1) > 1
end

local function addStudTexture(parent: GuiObject, alpha: number?, tint: Color3?)
	local img = Instance.new("ImageLabel")
	img.Name = "StudOverlay"
	img.Size = UDim2.fromScale(1, 1)
	img.BackgroundTransparency = 1
	img.Image = STUD_TILE
	img.ImageColor3 = tint or Color3.fromRGB(255, 255, 255)
	img.ImageTransparency = alpha or 0.78
	img.ScaleType = Enum.ScaleType.Tile
	img.TileSize = UDim2.fromOffset(26, 26)
	img.ZIndex = parent.ZIndex
	img.Parent = parent
end

local function destroy3DGuide()
	if renderConn then
		renderConn:Disconnect()
		renderConn = nil
	end
	if guideBeam then guideBeam:Destroy(); guideBeam = nil end
	if playerAttach then playerAttach:Destroy(); playerAttach = nil end
	if targetAnchorPart then targetAnchorPart:Destroy(); targetAnchorPart = nil end
	targetAttach = nil
	worldArrowGui = nil
	worldArrowImg = nil
end

local function ensure3DGuide()
	if targetAnchorPart and targetAnchorPart.Parent then return end

	local anchor = Instance.new("Part")
	anchor.Name = "TutorialGuideTarget"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = Vector3.new(0, -500, 0)
	anchor.Parent = Workspace
	targetAnchorPart = anchor

	local tAtt = Instance.new("Attachment")
	tAtt.Name = "TargetAttach"
	tAtt.Parent = anchor
	targetAttach = tAtt

	-- Floating bright golden bouncing 3D arrow above the target object!
	local bb = Instance.new("BillboardGui")
	bb.Name = "TutorialWorldArrow"
	bb.Adornee = anchor
	bb.AlwaysOnTop = true
	bb.Size = UDim2.fromScale(4.6, 4.6)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 6.2, 0)
	bb.MaxDistance = 260
	bb.Parent = anchor
	worldArrowGui = bb

	local img = Instance.new("ImageLabel")
	img.Name = "Arrow"
	img.Size = UDim2.fromScale(1, 1)
	img.BackgroundTransparency = 1
	img.Image = DOWN_ARROW_ICON
	img.ImageColor3 = Color3.fromRGB(255, 224, 54)
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = bb
	worldArrowImg = img

	local beam = Instance.new("Beam")
	beam.Name = "TutorialGuideBeam"
	beam.Attachment1 = tAtt
	beam.FaceCamera = true
	beam.Width0 = 0.85
	beam.Width1 = 1.15
	beam.LightEmission = 0.9
	beam.LightInfluence = 0
	beam.Texture = "rbxassetid://446111271" -- crisp directional glowing trail
	beam.TextureLength = 3.2
	beam.TextureSpeed = 2.6
	beam.TextureMode = Enum.TextureMode.Wrap
	beam.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(108, 240, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 228, 72)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 198, 48)),
	})
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.2, 0.08),
		NumberSequenceKeypoint.new(0.85, 0.08),
		NumberSequenceKeypoint.new(1, 0.25),
	})
	beam.Enabled = false
	beam.Parent = anchor
	guideBeam = beam
end

local function findStep3DTarget(): (Vector3?, number)
	local plot = getMyPlot()
	if not plot then return nil, 5.5 end

	if currentStep == 1 then
		-- Point straight to the Roll Machine Lever!
		local rm = plot:FindFirstChild("PlotRollMachine")
		if rm then
			local leverPrompt = rm:FindFirstChild("LeverPrompt", true)
			local host = if leverPrompt then leverPrompt.Parent else nil
			if host and host:IsA("BasePart") then
				return host.Position, 5.2
			end
			local lever = rm:FindFirstChild("LeverHandle", true) or rm:FindFirstChild("Lever", true)
			if lever and lever:IsA("BasePart") then
				return lever.Position, 5.2
			end
			if rm:IsA("Model") then
				return rm:GetPivot().Position + Vector3.new(0, 2, 0), 6.0
			end
		end
	elseif currentStep == 2 then
		-- Point to any active rolled hero pedestal (or back to Lever if all empty!)
		local rm = plot:FindFirstChild("PlotRollMachine")
		if rm then
			for _, d in ipairs(rm:GetDescendants()) do
				if d:IsA("ProximityPrompt") and d.Enabled and d.Name ~= "LeverPrompt" then
					local host = d.Parent
					if host and host:IsA("BasePart") then
						return host.Position, 5.6
					end
				end
			end
			local leverPrompt = rm:FindFirstChild("LeverPrompt", true)
			if leverPrompt and leverPrompt.Parent and leverPrompt.Parent:IsA("BasePart") then
				return leverPrompt.Parent.Position, 5.2
			end
		end
	elseif currentStep == 3 then
		-- Point to nearest empty Bright-Green Plate in TDArena!
		local arena = plot:FindFirstChild("TDArena")
		local pads = if arena then arena:FindFirstChild("TowerPads") else nil
		if pads then
			local occupied: { [number]: boolean } = {}
			if lastProfile and type(lastProfile.PlacedUnits) == "table" then
				for _, pe in ipairs(lastProfile.PlacedUnits) do
					if type(pe.PlateIndex) == "number" then
						occupied[pe.PlateIndex] = true
					end
				end
			end
			local char = localPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			local refPos = if hrp and hrp:IsA("BasePart") then hrp.Position else Vector3.zero
			local bestPos: Vector3? = nil
			local bestDist = math.huge
			for _, pad in ipairs(pads:GetChildren()) do
				local idx = pad:GetAttribute("PlateIndex")
				if type(idx) == "number" and not occupied[idx] then
					local core = pad:FindFirstChild("PadCore")
					if core and core:IsA("BasePart") then
						local d = (core.Position - refPos).Magnitude
						if d < bestDist then
							bestDist = d
							bestPos = core.Position
						end
					end
				end
			end
			if bestPos then
				return bestPos + Vector3.new(0, 1.2, 0), 5.6
			end
		end
	elseif currentStep == 4 then
		-- Point to CoinCollector ClaimPad!
		local col = plot:FindFirstChild("CoinCollector")
		if col then
			local pad = col:FindFirstChild("CoinPileAnchor") or col:FindFirstChild("ClaimPad")
			if pad and pad:IsA("BasePart") then
				return pad.Position + Vector3.new(0, 1.5, 0), 6.2
			end
		end
	elseif currentStep == 5 then
		-- Point to center Blue Upgrade Board (Damage / Coins / Base HP)!
		local st = plot:FindFirstChild("UpgradeStation_Blue") or plot:FindFirstChild("UpgradeStation_Green")
		if st then
			local face = st:FindFirstChild("UpgradeBoardFace", true)
			if face and face:IsA("BasePart") then
				return face.Position, 7.2
			end
		end
	end

	return nil, 5.5
end

local function setDialogueText(stepLabel: string, message: string, bouncePortrait: boolean?)
	if stepBadgeLbl then
		stepBadgeLbl.Text = stepLabel
	end
	if bouncePortrait and portraitScale then
		portraitScale.Scale = 1.18
		TweenService:Create(portraitScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		}):Play()
	end
	if message == lastSubMessage then return end
	lastSubMessage = message

	if not bodyLbl then return end
	typeSeqId += 1
	local mySeq = typeSeqId
	bodyLbl.Text = ""
	task.spawn(function()
		local len = #message
		for i = 1, len do
			if typeSeqId ~= mySeq or not bodyLbl or not bodyLbl.Parent then return end
			bodyLbl.Text = string.sub(message, 1, i)
			if i % 2 == 0 then
				task.wait(0.014)
			end
		end
	end)
end

local function finishTutorial(skipped: boolean?)
	if completed then return end
	completed = true
	active = false
	destroy3DGuide()
	if guiArrowWrap then
		guiArrowWrap.Visible = false
	end

	if callbacksRef then
		callbacksRef.OnComplete()
	end

	if skipped then
		if tutorialGui then
			tutorialGui:Destroy()
			tutorialGui = nil
		end
		return
	end

	-- Celebratory wrap-up message, then smoothly tuck away!
	SoundController.PlayUpgrade()
	setDialogueText("COMPLETE!", "You're ready to defend the Castle! Roll rarer Heroes, beat Wave 10 Bosses, and unlock all 10 Biomes!", true)
	task.delay(4.2, function()
		if chatScale and chatScale.Parent then
			TweenService:Create(chatScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Scale = 0.01,
			}):Play()
			task.delay(0.24, function()
				if tutorialGui then
					tutorialGui:Destroy()
					tutorialGui = nil
				end
			end)
		elseif tutorialGui then
			tutorialGui:Destroy()
			tutorialGui = nil
		end
	end)
end

local function buildTutorialGui()
	if tutorialGui and tutorialGui.Parent then return end
	local pg = localPlayer:WaitForChild("PlayerGui")

	local sg = Instance.new("ScreenGui")
	sg.Name = "TutorialStudGuide"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 18
	sg.Parent = pg
	tutorialGui = sg

	-- ============================================================
	-- CLASSIC-STUD GUIDE DIALOGUE BOX (Top-Center below EquipBest/Base — Responsive & Zero Overlap!)
	-- ============================================================
	local wrap = Instance.new("Frame")
	wrap.Name = "StudGuideBox"
	wrap.AnchorPoint = Vector2.new(0.5, 0)
	wrap.Position = UDim2.new(0.5, 0, 0, 78)
	wrap.Size = UDim2.new(0.74, 0, 0, 104)
	wrap.BackgroundTransparency = 1
	wrap.Parent = sg
	chatWrap = wrap

	local szCon = Instance.new("UISizeConstraint")
	szCon.MinSize = Vector2.new(320, 88)
	szCon.MaxSize = Vector2.new(540, 108)
	szCon.Parent = wrap

	local sc = Instance.new("UIScale")
	sc.Scale = 0.01
	sc.Parent = wrap
	chatScale = sc

	-- Chunky 3D solid stud shadow plate underneath
	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.fromScale(1, 1)
	shadow.Position = UDim2.fromOffset(0, 6)
	shadow.BackgroundColor3 = Color3.fromRGB(22, 46, 108)
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 1
	shadow.Parent = wrap
	local shC = Instance.new("UICorner"); shC.CornerRadius = UDim.new(0, 18); shC.Parent = shadow

	-- Main Vibrant Classic-Stud Blue Dialogue Card!
	local card = Instance.new("Frame")
	card.Name = "Card"
	card.Size = UDim2.fromScale(1, 1)
	card.BackgroundColor3 = Color3.fromRGB(48, 128, 236)
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.ZIndex = 2
	card.Parent = wrap
	local cC = Instance.new("UICorner"); cC.CornerRadius = UDim.new(0, 18); cC.Parent = card
	local cGrad = Instance.new("UIGradient")
	cGrad.Color = ColorSequence.new(Color3.fromRGB(76, 162, 255), Color3.fromRGB(38, 102, 212))
	cGrad.Rotation = 90
	cGrad.Parent = card
	local cStroke = Instance.new("UIStroke")
	cStroke.Color = Color3.fromRGB(16, 22, 34)
	cStroke.Thickness = 4
	cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	cStroke.Parent = card
	addStudTexture(card, 0.72, Color3.fromRGB(255, 255, 255))

	-- Top Golden Stud Accent Strip
	local topStrip = Instance.new("Frame")
	topStrip.Size = UDim2.new(1, 0, 0, 8)
	topStrip.BackgroundColor3 = Color3.fromRGB(255, 214, 56)
	topStrip.BorderSizePixel = 0
	topStrip.ZIndex = 3
	topStrip.Parent = card

	-- Guide Hero Portrait Frame (Left)
	local pFrame = Instance.new("Frame")
	pFrame.Name = "GuidePortrait"
	pFrame.Size = UDim2.fromOffset(82, 82)
	pFrame.Position = UDim2.fromOffset(14, 18)
	pFrame.BackgroundColor3 = Color3.fromRGB(255, 206, 48)
	pFrame.BorderSizePixel = 0
	pFrame.ZIndex = 4
	pFrame.Parent = card
	local pC = Instance.new("UICorner"); pC.CornerRadius = UDim.new(0, 14); pC.Parent = pFrame
	local pStroke = Instance.new("UIStroke"); pStroke.Color = Color3.fromRGB(16, 22, 34); pStroke.Thickness = 3.5; pStroke.Parent = pFrame
	addStudTexture(pFrame, 0.68, Color3.fromRGB(255, 255, 255))

	local pScale = Instance.new("UIScale")
	pScale.Scale = 1
	pScale.Parent = pFrame
	portraitScale = pScale

	local guideUnit = Units.ById["royal_knight"] or Units.List[1]
	local pImg = Instance.new("ImageLabel")
	pImg.Size = UDim2.fromScale(0.92, 0.92)
	pImg.Position = UDim2.fromScale(0.04, 0.04)
	pImg.BackgroundTransparency = 1
	pImg.Image = if guideUnit then guideUnit.Icon else "rbxassetid://107597280163164"
	pImg.ScaleType = Enum.ScaleType.Fit
	pImg.ZIndex = 5
	pImg.Parent = pFrame

	-- Guide Name Stud Pill ("CAPTAIN ROLL")
	local namePill = Instance.new("Frame")
	namePill.Size = UDim2.fromOffset(148, 28)
	namePill.Position = UDim2.fromOffset(108, -12)
	namePill.BackgroundColor3 = Color3.fromRGB(255, 208, 42)
	namePill.BorderSizePixel = 0
	namePill.ZIndex = 8
	namePill.Parent = wrap
	local npC = Instance.new("UICorner"); npC.CornerRadius = UDim.new(0, 9); npC.Parent = namePill
	local npS = Instance.new("UIStroke"); npS.Color = Color3.fromRGB(16, 22, 34); npS.Thickness = 3; npS.Parent = namePill
	addStudTexture(namePill, 0.72)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.fromScale(1, 1)
	nameLbl.BackgroundTransparency = 1
	nameLbl.FontFace = Constants.GAME_FONT
	nameLbl.Text = "CAPTAIN ROLL"
	nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLbl.TextSize = 16
	nameLbl.ZIndex = 9
	nameLbl.Parent = namePill
	local nlS = Instance.new("UIStroke"); nlS.Color = Color3.fromRGB(16, 22, 34); nlS.Thickness = 2.6; nlS.Parent = nameLbl

	-- Step Progress Stud Pill ("STEP 1/5")
	local stepPill = Instance.new("Frame")
	stepPill.Size = UDim2.fromOffset(96, 26)
	stepPill.Position = UDim2.fromOffset(264, -11)
	stepPill.BackgroundColor3 = Color3.fromRGB(74, 214, 92)
	stepPill.BorderSizePixel = 0
	stepPill.ZIndex = 8
	stepPill.Parent = wrap
	local spC = Instance.new("UICorner"); spC.CornerRadius = UDim.new(0, 9); spC.Parent = stepPill
	local spS = Instance.new("UIStroke"); spS.Color = Color3.fromRGB(16, 22, 34); spS.Thickness = 3; spS.Parent = stepPill
	addStudTexture(stepPill, 0.72)

	local stLbl = Instance.new("TextLabel")
	stLbl.Size = UDim2.fromScale(1, 1)
	stLbl.BackgroundTransparency = 1
	stLbl.FontFace = Constants.GAME_FONT
	stLbl.Text = "STEP 1/5"
	stLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	stLbl.TextSize = 15
	stLbl.ZIndex = 9
	stLbl.Parent = stepPill
	local slS = Instance.new("UIStroke"); slS.Color = Color3.fromRGB(16, 22, 34); slS.Thickness = 2.4; slS.Parent = stLbl
	stepBadgeLbl = stLbl

	-- Clean Small Skip Stud Button (Top-Right of Dialogue Box)
	local skipBtn = Instance.new("TextButton")
	skipBtn.Name = "SkipTutorialBtn"
	skipBtn.Size = UDim2.fromOffset(64, 26)
	skipBtn.AnchorPoint = Vector2.new(1, 0)
	skipBtn.Position = UDim2.new(1, -12, 0, -11)
	skipBtn.BackgroundColor3 = Color3.fromRGB(156, 166, 184)
	skipBtn.BorderSizePixel = 0
	skipBtn.FontFace = Constants.GAME_FONT
	skipBtn.Text = "SKIP"
	skipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	skipBtn.TextSize = 14
	skipBtn.ZIndex = 9
	skipBtn.Parent = wrap
	local skC = Instance.new("UICorner"); skC.CornerRadius = UDim.new(0, 8); skC.Parent = skipBtn
	local skS = Instance.new("UIStroke"); skS.Color = Color3.fromRGB(16, 22, 34); skS.Thickness = 2.6; skS.Parent = skipBtn
	local skT = Instance.new("UIStroke"); skT.Color = Color3.fromRGB(16, 22, 34); skT.Thickness = 2.2; skT.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual; skT.Parent = skipBtn
	addStudTexture(skipBtn, 0.72)

	skipBtn.MouseButton1Click:Connect(function()
		SoundController.PlayClose()
		finishTutorial(true)
	end)

	-- Dialogue Text Body
	local bLbl = Instance.new("TextLabel")
	bLbl.Name = "DialogueText"
	bLbl.Position = UDim2.fromOffset(108, 22)
	bLbl.Size = UDim2.new(1, -122, 1, -30)
	bLbl.BackgroundTransparency = 1
	bLbl.FontFace = Constants.GAME_FONT
	bLbl.Text = ""
	bLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	bLbl.TextSize = 21
	bLbl.TextWrapped = true
	bLbl.TextXAlignment = Enum.TextXAlignment.Left
	bLbl.TextYAlignment = Enum.TextYAlignment.Center
	bLbl.ZIndex = 5
	bLbl.Parent = card
	local bS = Instance.new("UIStroke"); bS.Color = Color3.fromRGB(14, 20, 32); bS.Thickness = 2.6; bS.Parent = bLbl
	bodyLbl = bLbl

	-- ============================================================
	-- 2D BOUNCING GUI POINTER ARROW (Points right at Hotbar Slot 2!)
	-- ============================================================
	local aWrap = Instance.new("Frame")
	aWrap.Name = "GuiPointerArrow"
	aWrap.AnchorPoint = Vector2.new(0.5, 1)
	aWrap.Size = UDim2.fromOffset(110, 88)
	aWrap.BackgroundTransparency = 1
	aWrap.Visible = false
	aWrap.ZIndex = 25
	aWrap.Parent = sg
	guiArrowWrap = aWrap

	local aTag = Instance.new("TextLabel")
	aTag.Name = "PointerTag"
	aTag.Size = UDim2.new(1, 0, 0, 28)
	aTag.Position = UDim2.fromOffset(0, 0)
	aTag.BackgroundTransparency = 1
	aTag.FontFace = Constants.GAME_FONT
	aTag.Text = "PRESS [2]!"
	aTag.TextColor3 = Color3.fromRGB(255, 226, 62)
	aTag.TextSize = 20
	aTag.ZIndex = 26
	aTag.Parent = aWrap
	local atS = Instance.new("UIStroke"); atS.Color = Color3.fromRGB(14, 18, 28); atS.Thickness = 3.2; atS.Parent = aTag
	guiArrowTag = aTag

	local aImg = Instance.new("ImageLabel")
	aImg.Name = "ArrowImg"
	aImg.AnchorPoint = Vector2.new(0.5, 1)
	aImg.Position = UDim2.new(0.5, 0, 1, 0)
	aImg.Size = UDim2.fromOffset(58, 58)
	aImg.BackgroundTransparency = 1
	aImg.Image = DOWN_ARROW_ICON
	aImg.ImageColor3 = Color3.fromRGB(255, 224, 54)
	aImg.ScaleType = Enum.ScaleType.Fit
	aImg.ZIndex = 26
	aImg.Parent = aWrap

	-- Pop in the Stud Guide Box!
	TweenService:Create(sc, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1.0,
	}):Play()
end

local function updateStepPresentation(stepChanged: boolean)
	if not active or completed then return end

	if currentStep == 1 then
		setDialogueText("STEP 1/5", "Welcome! Follow the arrow to the Roll Machine and press [E] on the Lever to roll a Hero for FREE!", stepChanged)
	elseif currentStep == 2 then
		setDialogueText("STEP 2/5", "Nice roll! Walk up to a Hero on the pedestal and press [E] to recruit them with your Coins!", stepChanged)
	elseif currentStep == 3 then
		local holdingHero = (currentActiveSlot ~= nil and currentActiveSlot > 1)
		if not holdingHero then
			setDialogueText("STEP 3/5", "Now tap Slot 2 (or press [2]) below to hold your Hero in your hand!", stepChanged)
		else
			setDialogueText("STEP 3/5", "Great! Walk onto a bright Green Plate in the battle arena and press [E] to deploy your Hero!", false)
		end
	elseif currentStep == 4 then
		setDialogueText("STEP 4/5", "Battle started! Once enemies drop Coins, step onto the glowing Coin Collector pad to collect them!", stepChanged)
	elseif currentStep == 5 then
		setDialogueText("STEP 5/5", "Awesome loot! Walk to the Upgrade Boards and click any upgrade button to power up your Plot!", stepChanged)
	end
end

local function evaluateProgress()
	if not active or completed or not lastProfile then return end
	local invCount = if type(lastProfile.InventoryUnits) == "table" then #lastProfile.InventoryUnits else 0
	local placedCount = if type(lastProfile.PlacedUnits) == "table" then #lastProfile.PlacedUnits else 0
	local upgraded = hasAnyUpgrade(lastProfile)

	local nextStep = currentStep
	if upgraded and placedCount >= 1 and hasClaimedCoins then
		nextStep = 6
	elseif currentStep == 1 then
		if placedCount >= 1 then
			nextStep = 4
		elseif invCount >= 1 then
			nextStep = 3
		elseif hasPulledLever then
			nextStep = 2
		end
	elseif currentStep == 2 then
		if placedCount >= 1 then
			nextStep = 4
		elseif invCount >= 1 then
			nextStep = 3
		end
	elseif currentStep == 3 then
		if placedCount >= 1 then
			nextStep = 4
		end
	elseif currentStep == 4 then
		if hasClaimedCoins then
			nextStep = if upgraded then 6 else 5
		end
	elseif currentStep == 5 then
		if upgraded then
			nextStep = 6
		end
	end

	if nextStep >= 6 then
		finishTutorial(false)
		return
	end

	local changed = (nextStep ~= currentStep)
	if changed then
		currentStep = nextStep
		SoundController.PlayClick()
	end
	updateStepPresentation(changed)
end

local function startTutorialFlow()
	if active or completed then return end
	active = true
	currentStep = 1
	buildTutorialGui()
	ensure3DGuide()
	evaluateProgress()

	-- Lightweight 30Hz RenderStepped driver for bouncing 3D arrow, 3D guiding beam, and 2D Hotbar pointer arrow!
	local accum = 0
	renderConn = RunService.RenderStepped:Connect(function(dt: number)
		if not active or completed then return end
		accum += dt
		if accum < 0.033 then return end
		accum = 0

		local t = os.clock()
		local bounce = math.sin(t * 6.5)

		-- 1. 2D Bouncing Pointer Arrow directly over Hotbar Slot 2 when on Step 3 & not holding hero!
		local show2D = (currentStep == 3 and (currentActiveSlot == nil or currentActiveSlot <= 1))
		if guiArrowWrap then
			if show2D and callbacksRef then
				local slotBtn = callbacksRef.GetHotbarSlotButton(2)
				if slotBtn and slotBtn.Parent and slotBtn.AbsoluteSize.X > 1 then
					local cx = slotBtn.AbsolutePosition.X + slotBtn.AbsoluteSize.X * 0.5
					local topY = slotBtn.AbsolutePosition.Y - 12 + bounce * 9
					guiArrowWrap.Position = UDim2.fromOffset(cx, topY)
					guiArrowWrap.Visible = true
				else
					guiArrowWrap.Visible = false
				end
			else
				guiArrowWrap.Visible = false
			end
		end

		-- 2. 3D Guiding Beam + Floating Bouncing 3D Arrow above current target object!
		local targetPos, arrowHeight = findStep3DTarget()
		local char = localPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil

		if targetPos and targetAnchorPart and guideBeam and worldArrowGui then
			targetAnchorPart.Position = targetPos
			worldArrowGui.Enabled = true
			worldArrowGui.StudsOffsetWorldSpace = Vector3.new(0, arrowHeight + bounce * 0.9, 0)

			if hrp and hrp:IsA("BasePart") then
				if not playerAttach or playerAttach.Parent ~= hrp then
					if playerAttach then playerAttach:Destroy() end
					local att = Instance.new("Attachment")
					att.Name = "TutorialPlayerAttach"
					att.Position = Vector3.new(0, -1.2, 0)
					att.Parent = hrp
					playerAttach = att
				end
				guideBeam.Attachment0 = playerAttach
				guideBeam.Enabled = ((hrp.Position - targetPos).Magnitude > 6.5)
			else
				guideBeam.Enabled = false
			end
		else
			if guideBeam then guideBeam.Enabled = false end
			if worldArrowGui then worldArrowGui.Enabled = false end
		end
	end)
end

function TutorialController.OnStateSync(profile: any)
	lastProfile = profile
	if type(profile) ~= "table" then return end

	if profile.TutorialCompleted == true then
		if active then
			finishTutorial(true)
		else
			completed = true
		end
		return
	end

	-- Auto-skip for veteran players who already have deployed units + upgrades from earlier sessions!
	local placedCount = if type(profile.PlacedUnits) == "table" then #profile.PlacedUnits else 0
	if not active and placedCount >= 1 and hasAnyUpgrade(profile) then
		completed = true
		if callbacksRef then callbacksRef.OnComplete() end
		return
	end

	if not active and not completed then
		startTutorialFlow()
	else
		evaluateProgress()
	end
end

function TutorialController.OnActiveHotbarSlotChanged(slotIndex: number?)
	currentActiveSlot = slotIndex
	if active and currentStep == 3 then
		updateStepPresentation(false)
	end
end

function TutorialController.Start(callbacks: TutorialCallbacks)
	callbacksRef = callbacks

	local PlotRollFx = Remotes.Get("PlotRollFx")
	PlotRollFx.OnClientEvent:Connect(function(plotId: number)
		local myPid = localPlayer:GetAttribute("AssignedPlotId")
		if myPid == plotId and active then
			hasPulledLever = true
			evaluateProgress()
		end
	end)

	local PlotCoinUpdate = Remotes.Get("PlotCoinUpdate")
	PlotCoinUpdate.OnClientEvent:Connect(function(plotId: number, _pending: number, _delta: number, claimedAmount: number?, claimerUserId: number?)
		local myPid = localPlayer:GetAttribute("AssignedPlotId")
		if myPid == plotId and active and claimedAmount and claimedAmount > 0 then
			if claimerUserId == nil or claimerUserId == localPlayer.UserId then
				hasClaimedCoins = true
				evaluateProgress()
			end
		end
	end)
end

return TutorialController
