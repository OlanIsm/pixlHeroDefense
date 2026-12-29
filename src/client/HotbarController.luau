--!strict

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeroModels = require(Shared:WaitForChild("HeroModels"))
local Units = require(Shared:WaitForChild("Units"))

local SoundController = require(script.Parent:WaitForChild("SoundController"))

local HotbarController = {}

local localPlayer = Players.LocalPlayer

local currentProfile: any = nil
local activeSlot: number? = nil -- nil = none, 1 = Weapon (Fist), 2..6 = Hotbar Unit Instance
local lastPunchTime = 0

local heldModel: Model? = nil
local savedShoulderMotor: Motor6D? = nil
local savedShoulderC0: CFrame? = nil
local rangeDisc: Part? = nil

local onActiveSlotChanged: ((number?) -> ())? = nil
local onPlaceOnPlateCallback: ((instanceId: string, plateIndex: number) -> ())? = nil
local onMeleeAttackCallback: (() -> ())? = nil

local function getMyPlot(): Folder?
	local pid = localPlayer:GetAttribute("AssignedPlotId")
	if type(pid) ~= "number" then return nil end
	local world = Workspace:FindFirstChild("World")
	local lobby = if world then world:FindFirstChild("LobbyIsland") else nil
	local plots = if lobby then lobby:FindFirstChild("PlayerPlots") else nil
	local pf = if plots then plots:FindFirstChild("Plot_" .. tostring(pid)) else nil
	return if pf and pf:IsA("Folder") then pf else nil
end

local function lookupInventoryInstance(instanceId: string): { InstanceId: string, UnitId: string, Level: number }?
	if not currentProfile or type(currentProfile.InventoryUnits) ~= "table" then return nil end
	for _, inst in ipairs(currentProfile.InventoryUnits) do
		if inst.InstanceId == instanceId then
			return inst
		end
	end
	return nil
end

function HotbarController.GetSelectedInstance(): { InstanceId: string, UnitId: string, Level: number }?
	if not activeSlot or activeSlot <= 1 or not currentProfile then return nil end
	local hbIds = currentProfile.HotbarIds or {}
	local iid = hbIds[activeSlot - 1]
	if type(iid) ~= "string" then return nil end
	return lookupInventoryInstance(iid)
end

local function getOccupiedPlateSet(): { [number]: boolean }
	local set: { [number]: boolean } = {}
	if currentProfile and type(currentProfile.PlacedUnits) == "table" then
		for _, pe in ipairs(currentProfile.PlacedUnits) do
			if type(pe.PlateIndex) == "number" then
				set[pe.PlateIndex] = true
			end
		end
	end
	return set
end

local function restoreShoulderPose()
	if savedShoulderMotor and savedShoulderMotor.Parent and savedShoulderC0 then
		TweenService:Create(savedShoulderMotor, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			C0 = savedShoulderC0,
		}):Play()
	end
	savedShoulderMotor = nil
	savedShoulderC0 = nil
end

local function clearHeldVisual()
	if heldModel then
		heldModel:Destroy()
		heldModel = nil
	end
	restoreShoulderPose()
end

local function clearRangeDisc()
	if rangeDisc then
		rangeDisc:Destroy()
		rangeDisc = nil
	end
end

-- Update all bright-green plate [E] prompts on the player's own plot!
local function refreshPlatePrompts()
	local plot = getMyPlot()
	if not plot then return end
	local tdArena = plot:FindFirstChild("TDArena")
	local pads = if tdArena then tdArena:FindFirstChild("TowerPads") else nil
	if not pads then return end

	local heldInst = HotbarController.GetSelectedInstance()
	local heldDef = if heldInst then Units.ById[heldInst.UnitId] else nil
	local occupied = getOccupiedPlateSet()

	for _, pad in ipairs(pads:GetChildren()) do
		local core = pad:FindFirstChild("PadCore")
		local prompt = if core then core:FindFirstChild("PlacePlatePrompt") else nil
		if prompt and prompt:IsA("ProximityPrompt") then
			local pIdx = pad:GetAttribute("PlateIndex")
			local isOccupied = type(pIdx) == "number" and occupied[pIdx] == true
			if heldDef and not isOccupied then
				prompt.Enabled = true
				prompt.ActionText = "Place " .. heldDef.Name
				prompt.ObjectText = string.format("Lv.%d [%s]", heldInst.Level, heldDef.Rarity)
			else
				prompt.Enabled = false
			end
		end
	end
end

-- Avatar physically holds the 3D miniature classic-stud hero in its outstretched Right Hand!
local function attachHeldUnitToAvatar(unitId: string, instanceId: string)
	clearHeldVisual()
	local char = localPlayer.Character
	if not char then return end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("HumanoidRootPart")
	if not hand or not hand:IsA("BasePart") then return end

	local shoulder = char:FindFirstChild("RightShoulder", true) or char:FindFirstChild("Right Shoulder", true)
	if shoulder and shoulder:IsA("Motor6D") then
		savedShoulderMotor = shoulder
		savedShoulderC0 = shoulder.C0
		TweenService:Create(shoulder, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			C0 = shoulder.C0 * CFrame.Angles(math.rad(68), 0, math.rad(10)),
		}):Play()
	end

	local hero = HeroModels.BuildCharacter(unitId, Vector3.zero)
	hero.Name = "AvatarHeldUnit"
	hero:SetAttribute("InstanceId", instanceId)
	pcall(function()
		hero:ScaleTo(0.50)
	end)

	local root = hero.PrimaryPart
	if not root then
		hero:Destroy()
		return
	end

	local bbCF, bbSize = hero:GetBoundingBox()
	local bottomY = bbCF.Position.Y - bbSize.Y * 0.5
	local pivotToFeet = hero:GetPivot().Position.Y - bottomY

	local gripCF = if hand.Name == "RightHand"
		then hand.CFrame * CFrame.new(0, 0.25 + pivotToFeet, -0.35) * CFrame.Angles(0, math.rad(180), 0)
		elseif hand.Name == "Right Arm"
		then hand.CFrame * CFrame.new(0, -0.75 + pivotToFeet, -0.45) * CFrame.Angles(math.rad(-68), math.rad(180), 0)
		else hand.CFrame * CFrame.new(1.3, 0.1 + pivotToFeet, -1.8) * CFrame.Angles(0, math.rad(180), 0)

	hero:PivotTo(gripCF)

	for _, d in ipairs(hero:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			d.CastShadow = false
			if d ~= root then
				local w = Instance.new("WeldConstraint")
				w.Part0 = root
				w.Part1 = d
				w.Parent = d
			end
		end
	end

	local handWeld = Instance.new("WeldConstraint")
	handWeld.Part0 = hand
	handWeld.Part1 = root
	handWeld.Parent = root

	hero.Parent = char
	heldModel = hero
end

local function createRangeDisc(unitId: string, level: number)
	clearRangeDisc()
	local stats = Units.GetStatsAtLevel(unitId, level)
	local rd = Instance.new("Part")
	rd.Name = "PlateRangePreview"
	rd.Shape = Enum.PartType.Cylinder
	rd.Anchored = true
	rd.CanCollide = false
	rd.CanQuery = false
	rd.CanTouch = false
	rd.CastShadow = false
	rd.Material = Enum.Material.SmoothPlastic
	rd.Color = Color3.fromRGB(92, 246, 108)
	rd.Transparency = 0.78
	local diam = stats.Range * 2
	rd.Size = Vector3.new(0.14, diam, diam)
	rd.CFrame = CFrame.new(0, -500, 0) * CFrame.Angles(0, 0, math.rad(90))
	rd.Parent = Workspace
	rangeDisc = rd
end

local function playFistPunch()
	local now = os.clock()
	if now - lastPunchTime < 0.38 then return end
	lastPunchTime = now

	SoundController.PlayPunch()
	if onMeleeAttackCallback then
		onMeleeAttackCallback()
	end

	local char = localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not char or not hrp or not hrp:IsA("BasePart") then return end

	local shoulder = char:FindFirstChild("RightShoulder", true) or char:FindFirstChild("Right Shoulder", true)
	if shoulder and shoulder:IsA("Motor6D") then
		local origC0 = shoulder.C0
		TweenService:Create(shoulder, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			C0 = origC0 * CFrame.Angles(math.rad(95), 0, math.rad(-12)),
		}):Play()
		task.delay(0.12, function()
			if shoulder.Parent then
				TweenService:Create(shoulder, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					C0 = origC0,
				}):Play()
			end
		end)
	end

	local hitPos = hrp.Position + hrp.CFrame.LookVector * 3.8 + Vector3.new(0, 0.5, 0)
	local burst = Instance.new("Part")
	burst.Name = "PunchImpactFX"
	burst.Anchored = true; burst.CanCollide = false; burst.CanQuery = false; burst.CastShadow = false
	burst.Shape = Enum.PartType.Ball
	burst.Material = Enum.Material.SmoothPlastic
	burst.Color = Color3.fromRGB(255, 242, 168)
	burst.Transparency = 0.25
	burst.Size = Vector3.new(0.8, 0.8, 0.8)
	burst.Position = hitPos
	burst.Parent = Workspace

	TweenService:Create(burst, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(3.2, 3.2, 3.2),
		Transparency = 1,
	}):Play()
	Debris:AddItem(burst, 0.22)
end

function HotbarController.SelectSlot(slotIndex: number?)
	if slotIndex ~= nil and slotIndex == activeSlot then
		slotIndex = nil
	end

	if slotIndex and slotIndex > 1 then
		local hbIds = if currentProfile then (currentProfile.HotbarIds or {}) else {}
		local iid = hbIds[slotIndex - 1]
		if type(iid) ~= "string" or not lookupInventoryInstance(iid) then
			slotIndex = nil
		end
	end

	activeSlot = slotIndex
	clearHeldVisual()
	clearRangeDisc()

	if activeSlot and activeSlot > 1 then
		local inst = HotbarController.GetSelectedInstance()
		if inst then
			attachHeldUnitToAvatar(inst.UnitId, inst.InstanceId)
			createRangeDisc(inst.UnitId, inst.Level or 1)
		end
	end

	refreshPlatePrompts()
	if onActiveSlotChanged then
		onActiveSlotChanged(activeSlot)
	end
end

function HotbarController.Render(profile: any)
	currentProfile = profile
	if activeSlot and activeSlot > 1 then
		local inst = HotbarController.GetSelectedInstance()
		if not inst then
			HotbarController.SelectSlot(nil)
		elseif not heldModel or heldModel:GetAttribute("InstanceId") ~= inst.InstanceId then
			attachHeldUnitToAvatar(inst.UnitId, inst.InstanceId)
			createRangeDisc(inst.UnitId, inst.Level or 1)
		end
	end
	refreshPlatePrompts()
end

function HotbarController.Start(callbacks: {
	OnActiveSlotChanged: ((number?) -> ())?,
	OnPlaceOnPlate: ((instanceId: string, plateIndex: number) -> ())?,
	OnMeleeAttack: (() -> ())?,
})
	onActiveSlotChanged = callbacks.OnActiveSlotChanged
	onPlaceOnPlateCallback = callbacks.OnPlaceOnPlate
	onMeleeAttackCallback = callbacks.OnMeleeAttack

	localPlayer.CharacterAdded:Connect(function()
		task.wait(0.25)
		local inst = HotbarController.GetSelectedInstance()
		if inst then
			attachHeldUnitToAvatar(inst.UnitId, inst.InstanceId)
		end
	end)

	-- Press [E] on any empty Bright-Green Plate while holding a Hero -> Instant Deploy!
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, triggerPlayer: Player)
		if triggerPlayer ~= localPlayer then return end
		if prompt.Name ~= "PlacePlatePrompt" then return end
		local myPid = localPlayer:GetAttribute("AssignedPlotId")
		local promptPid = prompt:GetAttribute("PlotId")
		local plateIdx = prompt:GetAttribute("PlateIndex")
		if myPid ~= promptPid or type(plateIdx) ~= "number" then return end

		local inst = HotbarController.GetSelectedInstance()
		if inst and onPlaceOnPlateCallback then
			SoundController.PlayBuy()
			onPlaceOnPlateCallback(inst.InstanceId, plateIdx)
			HotbarController.SelectSlot(nil)
		end
	end)

	local KEY_TO_SLOT: { [Enum.KeyCode]: number } = {
		[Enum.KeyCode.One] = 1,
		[Enum.KeyCode.Two] = 2,
		[Enum.KeyCode.Three] = 3,
		[Enum.KeyCode.Four] = 4,
		[Enum.KeyCode.Five] = 5,
		[Enum.KeyCode.Six] = 6,
	}

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local slotIdx = KEY_TO_SLOT[input.KeyCode]
			if slotIdx then
				SoundController.PlayClick()
				HotbarController.SelectSlot(slotIdx)
			elseif input.KeyCode == Enum.KeyCode.Q and activeSlot ~= nil then
				SoundController.PlayClose()
				HotbarController.SelectSlot(nil)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			if activeSlot == 1 then
				playFistPunch()
			end
		end
	end)

	-- Show crisp Range Ring centered on the nearest empty Bright-Green Plate as you walk near it!
	local lastPromptScan = 0
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		if now - lastPromptScan > 0.35 then
			lastPromptScan = now
			refreshPlatePrompts()
		end

		if not rangeDisc then return end
		local plot = getMyPlot()
		local char = localPlayer.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if not plot or not hrp or not hrp:IsA("BasePart") then
			rangeDisc.CFrame = CFrame.new(0, -500, 0) * CFrame.Angles(0, 0, math.rad(90))
			return
		end

		local tdArena = plot:FindFirstChild("TDArena")
		local pads = if tdArena then tdArena:FindFirstChild("TowerPads") else nil
		if not pads then return end

		local occupied = getOccupiedPlateSet()
		local bestPos: Vector3? = nil
		local bestDist = 22.0
		for _, pad in ipairs(pads:GetChildren()) do
			local pIdx = pad:GetAttribute("PlateIndex")
			if type(pIdx) == "number" and not occupied[pIdx] then
				local core = pad:FindFirstChild("PadCore")
				if core and core:IsA("BasePart") then
					local d = (core.Position - hrp.Position).Magnitude
					if d < bestDist then
						bestDist = d
						bestPos = Vector3.new(core.Position.X, core.Position.Y + core.Size.Y * 0.5 + 0.08, core.Position.Z)
					end
				end
			end
		end

		if bestPos then
			rangeDisc.CFrame = CFrame.new(bestPos) * CFrame.Angles(0, 0, math.rad(90))
		else
			rangeDisc.CFrame = CFrame.new(0, -500, 0) * CFrame.Angles(0, 0, math.rad(90))
		end
	end)
end

return HotbarController
