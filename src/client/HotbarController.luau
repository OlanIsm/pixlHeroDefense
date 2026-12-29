--!strict

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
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
local mouse = localPlayer:GetMouse()

local currentProfile: any = nil
local activeSlot: number? = nil -- nil = none, 1 = Weapon (Fist), 2..6 = Hotbar Unit Instance
local placementYawDeg = 0
local lastPunchTime = 0

local heldModel: Model? = nil
local savedShoulderMotor: Motor6D? = nil
local savedShoulderC0: CFrame? = nil

local targetPad: Part? = nil
local rangeDisc: Part? = nil
local lastValidPos: Vector3? = nil
local lastCanPlace = false

local onActiveSlotChanged: ((number?) -> ())? = nil
local onPlaceUnitCallback: ((instanceId: string, pos: Vector3, yawDeg: number) -> ())? = nil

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

local function clearGroundIndicator()
	if targetPad then
		targetPad:Destroy()
		targetPad = nil
	end
	if rangeDisc then
		rangeDisc:Destroy()
		rangeDisc = nil
	end
	lastValidPos = nil
	lastCanPlace = false
end

-- Avatar physically holds the 3D miniature classic-stud hero in its outstretched Right Hand!
local function attachHeldUnitToAvatar(unitId: string)
	clearHeldVisual()
	local char = localPlayer.Character
	if not char then return end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm") or char:FindFirstChild("HumanoidRootPart")
	if not hand or not hand:IsA("BasePart") then return end

	-- Gently raise the avatar's right arm forward so holding the hero looks super clear & natural!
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
	pcall(function()
		hero:ScaleTo(0.50)
	end)

	local root = hero.PrimaryPart
	if not root then
		hero:Destroy()
		return
	end

	-- Compute exact foot bottom so the mini hero stands cleanly ON TOP of the avatar's hand!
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

-- Subtle clean ground placement pad + range ring ONLY (unit itself stays held in the avatar's hand!)
local function createGroundIndicator(unitId: string)
	clearGroundIndicator()
	local def = Units.ById[unitId]
	if not def then return end

	local pad = Instance.new("Part")
	pad.Name = "PlacementTargetPad"
	pad.Anchored = true
	pad.CanCollide = false
	pad.CanQuery = false
	pad.CanTouch = false
	pad.CastShadow = false
	pad.Material = Enum.Material.Plastic
	pad.TopSurface = Enum.SurfaceType.Studs
	pad.Color = Color3.fromRGB(72, 255, 118)
	pad.Transparency = 0.35
	pad.Size = Vector3.new(4.2, 0.22, 4.2)
	pad.CFrame = CFrame.new(0, -500, 0)
	pad.Parent = Workspace
	targetPad = pad

	local rd = Instance.new("Part")
	rd.Name = "PlacementRangeRing"
	rd.Shape = Enum.PartType.Cylinder
	rd.Anchored = true
	rd.CanCollide = false
	rd.CanQuery = false
	rd.CanTouch = false
	rd.CastShadow = false
	rd.Material = Enum.Material.SmoothPlastic
	rd.Color = Color3.fromRGB(72, 255, 118)
	rd.Transparency = 0.78
	local diam = math.clamp(def.Range * 1.15, 12, 34)
	rd.Size = Vector3.new(0.14, diam, diam)
	rd.CFrame = CFrame.new(0, -500, 0) * CFrame.Angles(0, 0, math.rad(90))
	rd.Parent = Workspace
	rangeDisc = rd
end

local function evaluateBattleSpot(plot: Folder, rawPos: Vector3): (Vector3, boolean)
	local tdArena = plot:FindFirstChild("TDArena")
	local snapPos = Vector3.new(rawPos.X, 40.0, rawPos.Z)

	-- 1. Snap cleanly onto any TowerPad_* center within 5.0 studs!
	if tdArena then
		for _, ch in ipairs(tdArena:GetChildren()) do
			if ch.Name:sub(1, 9) == "TowerPad_" then
				local core = ch:FindFirstChild("PadCore") or ch:FindFirstChild("PadInner")
				if core and core:IsA("BasePart") then
					local dXZ = (Vector3.new(rawPos.X, 0, rawPos.Z) - Vector3.new(core.Position.X, 0, core.Position.Z)).Magnitude
					if dXZ < 5.0 then
						snapPos = Vector3.new(core.Position.X, core.Position.Y + core.Size.Y * 0.5, core.Position.Z)
						break
					end
				end
			end
		end
	end

	-- 2. Must be inside Battle Arena half of the plot (past ArenaDivider!)
	local plazaRoad = plot:FindFirstChild("PlazaRoadNS", true)
	local tdRef = tdArena and (tdArena:FindFirstChild("EnemyPortal") or tdArena:FindFirstChild("BaseCrystal"))
	if plazaRoad and plazaRoad:IsA("BasePart") and tdRef then
		local arenaCenter = tdRef:GetPivot().Position
		local roadCF = plazaRoad.CFrame
		local localArena = roadCF:PointToObjectSpace(arenaCenter)
		local localPt = roadCF:PointToObjectSpace(snapPos)
		local dirSign = if localArena.Z >= 0 then 1 else -1
		if localPt.Z * dirSign < 26 then
			return snapPos, false
		end
	end

	-- 3. Reject if touching enemy road path, portals, or crystal
	if tdArena then
		for _, d in ipairs(tdArena:GetDescendants()) do
			if d:IsA("BasePart") then
				local n = d.Name:lower()
				if n:find("path") or n:find("road") or n:find("portal") or n:find("crystal") then
					local lp = d.CFrame:PointToObjectSpace(snapPos)
					if math.abs(lp.X) <= d.Size.X * 0.5 + 1.4 and math.abs(lp.Z) <= d.Size.Z * 0.5 + 1.4 then
						return snapPos, false
					end
				end
			end
		end
	end

	-- 4. Reject if overlapping an already placed unit within 3.6 studs
	local placedFolder = plot:FindFirstChild("PlacedUnits")
	if placedFolder then
		for _, ch in ipairs(placedFolder:GetChildren()) do
			if ch:IsA("Model") then
				local p = ch:GetPivot().Position
				if (Vector3.new(p.X, 0, p.Z) - Vector3.new(snapPos.X, 0, snapPos.Z)).Magnitude < 3.6 then
					return snapPos, false
				end
			end
		end
	end

	return snapPos, true
end

local function playFistPunch()
	local now = os.clock()
	if now - lastPunchTime < 0.38 then return end
	lastPunchTime = now

	SoundController.PlayPunch()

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
	clearGroundIndicator()

	if activeSlot and activeSlot > 1 then
		local inst = HotbarController.GetSelectedInstance()
		if inst then
			attachHeldUnitToAvatar(inst.UnitId)
			createGroundIndicator(inst.UnitId)
		end
	end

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
			attachHeldUnitToAvatar(inst.UnitId)
			if heldModel then heldModel:SetAttribute("InstanceId", inst.InstanceId) end
			createGroundIndicator(inst.UnitId)
		end
	end
end

function HotbarController.Start(callbacks: {
	OnActiveSlotChanged: ((number?) -> ())?,
	OnPlaceUnit: ((instanceId: string, pos: Vector3, yawDeg: number) -> ())?,
})
	onActiveSlotChanged = callbacks.OnActiveSlotChanged
	onPlaceUnitCallback = callbacks.OnPlaceUnit

	localPlayer.CharacterAdded:Connect(function()
		task.wait(0.25)
		local inst = HotbarController.GetSelectedInstance()
		if inst then
			attachHeldUnitToAvatar(inst.UnitId)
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
			elseif input.KeyCode == Enum.KeyCode.R and activeSlot and activeSlot > 1 then
				placementYawDeg = (placementYawDeg + 45) % 360
				SoundController.PlayClick()
			elseif input.KeyCode == Enum.KeyCode.Q and activeSlot ~= nil then
				SoundController.PlayClose()
				HotbarController.SelectSlot(nil)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			if activeSlot == 1 then
				playFistPunch()
			elseif activeSlot and activeSlot > 1 then
				local inst = HotbarController.GetSelectedInstance()
				if inst and lastValidPos and lastCanPlace and onPlaceUnitCallback then
					onPlaceUnitCallback(inst.InstanceId, lastValidPos, placementYawDeg)
					-- Immediately clear hand after deploying this 1-to-1 unit!
					HotbarController.SelectSlot(nil)
				elseif inst and lastValidPos and not lastCanPlace then
					SoundController.PlayError()
				end
			end
		end
	end)

	RunService.RenderStepped:Connect(function()
		if not targetPad or not rangeDisc then return end
		local plot = getMyPlot()
		if not plot then return end

		local cam = Workspace.CurrentCamera
		if not cam then return end
		local unitRay = cam:ScreenPointToRay(mouse.X, mouse.Y)
		local rcParams = RaycastParams.new()
		rcParams.FilterType = Enum.RaycastFilterType.Include
		local filterList: { Instance } = {}
		local ground = plot:FindFirstChild("Ground")
		local tdArena = plot:FindFirstChild("TDArena")
		if ground then table.insert(filterList, ground) end
		if tdArena then table.insert(filterList, tdArena) end
		rcParams.FilterDescendantsInstances = filterList

		local hit = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 320, rcParams)
		if hit then
			local snapPos, canPlace = evaluateBattleSpot(plot, hit.Position)
			lastValidPos = snapPos
			lastCanPlace = canPlace

			local col = if canPlace then Color3.fromRGB(72, 255, 118) else Color3.fromRGB(255, 72, 72)
			targetPad.Color = col
			rangeDisc.Color = col
			targetPad.CFrame = CFrame.new(snapPos + Vector3.new(0, 0.14, 0)) * CFrame.Angles(0, math.rad(placementYawDeg), 0)
			rangeDisc.CFrame = CFrame.new(snapPos + Vector3.new(0, 0.10, 0)) * CFrame.Angles(0, 0, math.rad(90))
		else
			lastValidPos = nil
			lastCanPlace = false
			targetPad.CFrame = CFrame.new(0, -500, 0)
			rangeDisc.CFrame = CFrame.new(0, -500, 0)
		end
	end)
end

return HotbarController
