--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Biomes = require(Shared:WaitForChild("Biomes"))
local Constants = require(Shared:WaitForChild("Constants"))
local HeroModels = require(Shared:WaitForChild("HeroModels"))
local Leaders = require(Shared:WaitForChild("Leaders"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Traits = require(Shared:WaitForChild("Traits"))
local Units = require(Shared:WaitForChild("Units"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))

local ProjectileFx = Remotes.Get("ProjectileFx")
local DamagePopup = Remotes.Get("DamagePopup")
local BattleStateUpdate = Remotes.Get("BattleStateUpdate")
local BossHeartDropFx = Remotes.Get("BossHeartDropFx")
local GemDropFx = Remotes.Get("GemDropFx")
local ToastMessage = Remotes.Get("ToastMessage")

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

local PlotBattleManager = {}

local ICON_COINS = "rbxassetid://17368060122"
local ICON_GEMS = "rbxassetid://17368064384"
local ICON_BOSS_HEART = "rbxassetid://109869490475403"

type EnemyArchetype = "Normal" | "Swift" | "Tank" | "Elite" | "MiniBoss" | "Boss"

type EnemyObj = {
	Id: number,
	Archetype: EnemyArchetype,
	IsBoss: boolean,
	IsMiniBoss: boolean,
	CastleDmgMult: number,
	Name: string,
	Model: Model,
	Root: BasePart,
	HpFill: Frame,
	HpText: TextLabel,
	Hp: number,
	MaxHp: number,
	Speed: number,
	Gold: number,
	GemsDrop: number,
	HeartsDrop: number,
	HeartsMin: number,
	HeartsMax: number,
	PathIndex: number,
	WaypointsWorld: { Vector3 },
	WpIndex: number,
	Progress: number,
	SlowFactor: number,
	SlowUntil: number,
	HitShakeUntil: number,
	BobPhase: number,
	HalfHeight: number,
}

type PlotBattleState = {
	PlotId: number,
	Owner: Player?,
	BiomeLevel: number,
	Active: boolean,
	Wave: number,
	BaseHp: number,
	BaseMaxHp: number,
	Enemies: { EnemyObj },
	SpawnQueue: { { Archetype: EnemyArchetype, PathIdx: number, DelayAfter: number } },
	NextSpawnAt: number,
	WaveClearDelayUntil: number,
	TroopCooldowns: { [string]: number },
	LastHudSyncAt: number,
	PortalWaypointsWorld: { { Vector3 } },
	PlatePositionsWorld: { Vector3 },
}

local plotStates: { [number]: PlotBattleState } = {}
local nextEnemyId = 0
local portalTemplate: Model? = nil

local onAddPendingCoins: ((plotId: number, amount: number, dropPos: Vector3?, isBoss: boolean?) -> ())? = nil
local onSyncPlayer: ((player: Player) -> ())? = nil
local onSavePlayer: ((player: Player) -> ())? = nil
local onQuestStat: ((player: Player, statKey: string, delta: number) -> ())? = nil

-- ============================================================
-- HELPER: CLASSIC 6-SIDED OLD-ROBLOX STUD PART
-- ============================================================
local function makeStud(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, canCollide: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = if canCollide == nil then true else canCollide
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Inlet
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	p.Parent = parent
	return p
end

local function getPlotFolder(plotId: number): Folder?
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	return if plots then plots:FindFirstChild("Plot_" .. tostring(plotId)) :: Folder? else nil
end

local function getGroundRoadCF(plotId: number): CFrame?
	local pf = getPlotFolder(plotId)
	local road = if pf then pf:FindFirstChild("PlazaRoadNS", true) else nil
	if not road or not road:IsA("BasePart") then return nil end
	local rp = road.Position
	return CFrame.new(rp.X, 40.0, rp.Z) * (road.CFrame - rp)
end

local function ensurePortalTemplate(): Model?
	if portalTemplate and portalTemplate.Parent then
		return portalTemplate
	end
	local cached = ServerStorage:FindFirstChild("EnemyPortalTemplate")
	if cached and cached:IsA("Model") then
		portalTemplate = cached
		return cached
	end
	local plots = LobbyIsland:FindFirstChild("PlayerPlots")
	if plots then
		for i = 1, 6 do
			local pf = plots:FindFirstChild("Plot_" .. tostring(i))
			local arena = if pf then pf:FindFirstChild("TDArena") else nil
			local ep = if arena then arena:FindFirstChild("EnemyPortal") else nil
			if ep and ep:IsA("Model") and ep.PrimaryPart then
				local clone = ep:Clone()
				clone.Name = "EnemyPortalTemplate"
				clone.Parent = ServerStorage
				portalTemplate = clone
				return clone
			end
		end
	end
	return nil
end

-- ============================================================
-- DYNAMIC 10-BIOME ARENA BUILDER (1 Level = 1 Unique Biome + Path + Portals + Green Plates!)
-- ============================================================
local function buildBiomeProps(parent: Instance, groundCF: CFrame, biome: Biomes.BiomeDef)
	-- Light decorative classic-stud props placed safely around the far left/right borders (X = ±72)
	local propSpots = {
		Vector3.new(71, 0, -48),
		Vector3.new(71, 0, -76),
		Vector3.new(71, 0, -104),
		Vector3.new(-71, 0, -48),
		Vector3.new(-71, 0, -76),
		Vector3.new(28, 0, -116),
		Vector3.new(-30, 0, -116),
	}

	for idx, pos in ipairs(propSpots) do
		local cf = groundCF * CFrame.new(pos)
		if biome.PropType == "Desert" then
			-- Classic-stud Cactus!
			makeStud(parent, "CactusStem_" .. idx, Vector3.new(2.0, 6.2, 2.0), cf * CFrame.new(0, 3.1, 0), Color3.fromRGB(72, 162, 68))
			makeStud(parent, "CactusArmL_" .. idx, Vector3.new(1.4, 2.8, 1.4), cf * CFrame.new(-1.6, 4.0, 0), Color3.fromRGB(72, 162, 68))
			makeStud(parent, "CactusArmR_" .. idx, Vector3.new(1.4, 2.4, 1.4), cf * CFrame.new(1.6, 3.4, 0), Color3.fromRGB(72, 162, 68))
		elseif biome.PropType == "Autumn" then
			makeStud(parent, "AutumnTrunk_" .. idx, Vector3.new(2.0, 5.5, 2.0), cf * CFrame.new(0, 2.75, 0), Color3.fromRGB(108, 66, 38))
			local leafCol = if idx % 2 == 0 then Color3.fromRGB(224, 118, 36) else Color3.fromRGB(198, 68, 36)
			makeStud(parent, "AutumnLeaf_" .. idx, Vector3.new(5.5, 4.2, 5.5), cf * CFrame.new(0, 7.2, 0), leafCol)
		elseif biome.PropType == "Tundra" then
			makeStud(parent, "IceSpire1_" .. idx, Vector3.new(2.6, 6.8, 2.6), cf * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, math.rad(idx * 35), math.rad(8)), Color3.fromRGB(134, 224, 255))
			makeStud(parent, "IceSpire2_" .. idx, Vector3.new(1.8, 4.0, 1.8), cf * CFrame.new(1.8, 2.0, 0.8) * CFrame.Angles(0, 0, math.rad(-14)), Color3.fromRGB(184, 244, 255))
		elseif biome.PropType == "Swamp" then
			makeStud(parent, "ShroomStem_" .. idx, Vector3.new(1.6, 3.4, 1.6), cf * CFrame.new(0, 1.7, 0), Color3.fromRGB(192, 186, 162))
			makeStud(parent, "ShroomCap_" .. idx, Vector3.new(4.8, 1.8, 4.8), cf * CFrame.new(0, 4.1, 0), Color3.fromRGB(118, 212, 64))
		elseif biome.PropType == "Crystal" then
			makeStud(parent, "CrystalA_" .. idx, Vector3.new(2.2, 7.2, 2.2), cf * CFrame.new(0, 3.6, 0) * CFrame.Angles(0, math.rad(idx * 25), math.rad(10)), Color3.fromRGB(162, 86, 255), Enum.Material.Neon)
			makeStud(parent, "CrystalB_" .. idx, Vector3.new(1.5, 4.4, 1.5), cf * CFrame.new(-1.6, 2.2, 0.6) * CFrame.Angles(0, 0, math.rad(-16)), Color3.fromRGB(98, 232, 255), Enum.Material.Neon)
		elseif biome.PropType == "Volcano" then
			makeStud(parent, "BasaltRock_" .. idx, Vector3.new(3.8, 4.2, 3.8), cf * CFrame.new(0, 2.1, 0), Color3.fromRGB(48, 42, 46))
			makeStud(parent, "LavaCore_" .. idx, Vector3.new(2.2, 1.2, 2.2), cf * CFrame.new(0, 4.5, 0), Color3.fromRGB(255, 114, 28), Enum.Material.Neon)
		elseif biome.PropType == "Storm" then
			makeStud(parent, "PylonBase_" .. idx, Vector3.new(3.0, 2.0, 3.0), cf * CFrame.new(0, 1.0, 0), Color3.fromRGB(68, 82, 112))
			makeStud(parent, "PylonPole_" .. idx, Vector3.new(1.4, 6.5, 1.4), cf * CFrame.new(0, 5.2, 0), Color3.fromRGB(98, 118, 152))
			makeStud(parent, "PylonOrb_" .. idx, Vector3.new(2.2, 2.2, 2.2), cf * CFrame.new(0, 9.2, 0), Color3.fromRGB(118, 238, 255), Enum.Material.Neon)
		elseif biome.PropType == "Abyss" then
			makeStud(parent, "Obelisk_" .. idx, Vector3.new(2.6, 8.6, 2.6), cf * CFrame.new(0, 4.3, 0), Color3.fromRGB(28, 24, 42))
			makeStud(parent, "AbyssRune_" .. idx, Vector3.new(2.8, 1.2, 2.8), cf * CFrame.new(0, 6.2, 0), Color3.fromRGB(192, 68, 255), Enum.Material.Neon)
		elseif biome.PropType == "Celestial" then
			makeStud(parent, "MarblePillar_" .. idx, Vector3.new(2.6, 8.2, 2.6), cf * CFrame.new(0, 4.1, 0), Color3.fromRGB(246, 248, 255))
			makeStud(parent, "GoldCap_" .. idx, Vector3.new(3.2, 1.0, 3.2), cf * CFrame.new(0, 8.6, 0), Color3.fromRGB(255, 212, 68))
		else
			-- Meadow flowers & stud boulders
			if idx % 2 == 0 then
				makeStud(parent, "MeadowRock_" .. idx, Vector3.new(3.2, 1.8, 2.6), cf * CFrame.new(0, 0.9, 0), Color3.fromRGB(142, 150, 162))
			else
				makeStud(parent, "MeadowBush_" .. idx, Vector3.new(3.6, 2.4, 3.6), cf * CFrame.new(0, 1.2, 0), Color3.fromRGB(68, 156, 62))
			end
		end
	end
end

function PlotBattleManager.BuildPlotBiome(plotId: number, bossLevel: number)
	local pf = getPlotFolder(plotId)
	local groundCF = getGroundRoadCF(plotId)
	if not pf or not groundCF then return end
	local arena = pf:FindFirstChild("TDArena")
	if not arena then return end

	local tpl = ensurePortalTemplate()
	local biome = Biomes.Get(bossLevel)

	-- 1. Re-color the battle-half Ground tiles (local Z <= -30) to match this Biome's palette!
	local groundFolder = pf:FindFirstChild("Ground")
	if groundFolder then
		for _, d in ipairs(groundFolder:GetDescendants()) do
			if d:IsA("BasePart") then
				local lp = groundCF:PointToObjectSpace(d.Position)
				if lp.Z <= -30 then
					local gx = math.floor(lp.X / 12 + 0.5)
					local gz = math.floor(lp.Z / 12 + 0.5)
					d.Color = if (gx + gz) % 2 == 0 then biome.GroundColor1 else biome.GroundColor2
				end
			end
		end
	end

	-- 2. Clear previous lanes, portals, pads, and biome props (KEEP BaseCastle, ActiveEnemies & ArenaWaveSign untouched!)
	for _, ch in ipairs(arena:GetChildren()) do
		if ch.Name ~= "BaseCastle" and ch.Name ~= "ActiveEnemies" and ch.Name ~= "ArenaWaveSign" then
			ch:Destroy()
		end
	end

	-- 3. Rebuild Stud Lane Segments for ALL Portals (1, 2, or 3 portals!) + cache world waypoints!
	local lanesFolder = Instance.new("Folder")
	lanesFolder.Name = "BiomeLanes"
	lanesFolder.Parent = arena

	local allPortalWpsWorld: { { Vector3 } } = {}
	local segId = 0
	local SAND_W = 9.4
	local BORDER_W = 11.4
	local drawnSandCorners: { [string]: boolean } = {}
	local drawnBorderCorners: { [string]: boolean } = {}
	local drawnSegments: { [string]: boolean } = {}

	local function placeCorner(folder: Instance, cache: { [string]: boolean }, prefix: string, wp: Vector3, w: number, h: number, yCenter: number, col: Color3)
		local key = string.format("%d_%d", math.floor(wp.X + 0.5), math.floor(wp.Z + 0.5))
		if cache[key] then return end
		cache[key] = true
		segId += 1
		makeStud(folder, prefix .. segId, Vector3.new(w, h, w), groundCF * CFrame.new(wp.X, yCenter, wp.Z), col)
	end

	for pIdx, pDef in ipairs(biome.Portals) do
		-- Spawn Ornate Full-Nether EnemyPortal at pDef.PortalPos
		if tpl then
			local ep = tpl:Clone()
			ep.Name = if pIdx == 1 then "EnemyPortal" else ("EnemyPortal_" .. tostring(pIdx))
			local portalWorldCF = groundCF * CFrame.new(pDef.PortalPos) * CFrame.Angles(0, math.rad(pDef.PortalYawDeg), 0)
			if ep.PrimaryPart then
				ep:PivotTo(portalWorldCF * CFrame.new(0, 0.4, 0))
			end
			ep.Parent = arena
		end

		local wpsWorld: { Vector3 } = {}
		for _, wpLocal in ipairs(pDef.Waypoints) do
			table.insert(wpsWorld, (groundCF * CFrame.new(wpLocal)).Position + Vector3.new(0, 0.35, 0))
		end
		table.insert(allPortalWpsWorld, wpsWorld)

		-- Draw classic-stud sand lane + border with ZERO corner or multi-portal Z-fighting!
		for _, wp in ipairs(pDef.Waypoints) do
			placeCorner(lanesFolder, drawnBorderCorners, "LaneBorderJoint_", wp, BORDER_W, 0.22, 0.11, biome.LaneBorderColor)
			placeCorner(lanesFolder, drawnSandCorners, "LaneSandJoint_", wp, SAND_W, 0.34, 0.17, biome.LaneColor)
		end

		for i = 1, #pDef.Waypoints - 1 do
			local a = pDef.Waypoints[i]
			local b = pDef.Waypoints[i + 1]
			local diff = b - a
			local len = Vector2.new(diff.X, diff.Z).Magnitude
			if len > 0.5 then
				local k1 = string.format("%d_%d", math.floor(a.X + 0.5), math.floor(a.Z + 0.5))
				local k2 = string.format("%d_%d", math.floor(b.X + 0.5), math.floor(b.Z + 0.5))
				local segKey = if k1 < k2 then (k1 .. "|" .. k2) else (k2 .. "|" .. k1)
				if drawnSegments[segKey] then continue end
				drawnSegments[segKey] = true

				local mid = (a + b) * 0.5
				local yaw = math.atan2(diff.X, diff.Z)
				local segCF = groundCF * CFrame.new(mid.X, 0, mid.Z) * CFrame.Angles(0, yaw, 0)

				local borderTrimLen = len - BORDER_W
				if borderTrimLen > 0.05 then
					segId += 1
					makeStud(lanesFolder, "LaneBorder_" .. segId, Vector3.new(BORDER_W, 0.22, borderTrimLen), segCF * CFrame.new(0, 0.11, 0), biome.LaneBorderColor)
				end

				local sandTrimLen = len - SAND_W
				if sandTrimLen > 0.05 then
					segId += 1
					makeStud(lanesFolder, "LaneSand_" .. segId, Vector3.new(SAND_W, 0.34, sandTrimLen), segCF * CFrame.new(0, 0.17, 0), biome.LaneColor)
				end
			end
		end
	end

	-- 4. Build BRIGHT-GREEN Classic-Stud Placement Plates (4 on Lv.1/2, 5 on Lv.3 ... up to 10 MAX!)
	local padsFolder = Instance.new("Folder")
	padsFolder.Name = "TowerPads"
	padsFolder.Parent = arena

	local plateWorldPositions: { Vector3 } = {}
	for k = 1, biome.PlateCount do
		local lp = biome.Plates[k]
		if not lp then break end
		local padCF = groundCF * CFrame.new(lp.X, 0, lp.Z)
		local padModel = Instance.new("Model")
		padModel.Name = "TowerPad_" .. tostring(k)
		padModel:SetAttribute("PlateIndex", k)
		padModel:SetAttribute("PlotId", plotId)
		padModel.Parent = padsFolder

		local outer = makeStud(padModel, "PadOuter", Vector3.new(7.4, 0.52, 7.4), padCF * CFrame.new(0, 0.26, 0), Color3.fromRGB(62, 72, 86))
		padModel.PrimaryPart = outer
		-- Bright Lime-Green Classic-Stud Plate (NO blue/yellow!)
		local core = makeStud(padModel, "PadCore", Vector3.new(5.8, 0.72, 5.8), padCF * CFrame.new(0, 0.36, 0), Color3.fromRGB(92, 242, 96))

		-- Press [E] ProximityPrompt to place currently held hero onto this Green Plate!
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PlacePlatePrompt"
		prompt.ActionText = "Place Hero"
		prompt.ObjectText = "Troop Plate #" .. tostring(k)
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Enabled = false -- Client HotbarController enables when player holds a hero & plate is empty!
		prompt:SetAttribute("PlateIndex", k)
		prompt:SetAttribute("PlotId", plotId)
		prompt.Parent = core

		table.insert(plateWorldPositions, Vector3.new(core.Position.X, core.Position.Y + core.Size.Y * 0.5, core.Position.Z))
	end

	-- 5. Light Biome-Themed Stud Props around edges
	local propsFolder = Instance.new("Folder")
	propsFolder.Name = "BiomeProps"
	propsFolder.Parent = arena
	buildBiomeProps(propsFolder, groundCF, biome)

	-- Update battle state caches
	local st = plotStates[plotId]
	if st then
		st.BiomeLevel = biome.Level
		st.PortalWaypointsWorld = allPortalWpsWorld
		st.PlatePositionsWorld = plateWorldPositions
	end
end

function PlotBattleManager.GetPlateWorldPos(plotId: number, plateIndex: number): Vector3?
	local st = plotStates[plotId]
	if st and st.PlatePositionsWorld[plateIndex] then
		return st.PlatePositionsWorld[plateIndex]
	end
	local pf = getPlotFolder(plotId)
	local arena = if pf then pf:FindFirstChild("TDArena") else nil
	local pads = if arena then arena:FindFirstChild("TowerPads") else nil
	local pad = if pads then pads:FindFirstChild("TowerPad_" .. tostring(plateIndex)) else nil
	local core = if pad then pad:FindFirstChild("PadCore") else nil
	if core and core:IsA("BasePart") then
		return Vector3.new(core.Position.X, core.Position.Y + core.Size.Y * 0.5, core.Position.Z)
	end
	return nil
end

function PlotBattleManager.GetPlateCount(plotId: number): number
	local st = plotStates[plotId]
	if st then
		return #st.PlatePositionsWorld
	end
	return 4
end

-- ============================================================
-- CLASSIC OLD-ROBLOX STUD ENEMY & BOSS BUILDER (Normal, Swift, Tank, Elite, MiniBoss, Boss!)
-- ============================================================
local function buildStudEnemy(
	parent: Instance,
	biome: Biomes.BiomeDef,
	archetype: EnemyArchetype,
	spawnPos: Vector3,
	maxHp: number,
	rewardGold: number,
	rewardGems: number,
	rewardHearts: number
): (Model, BasePart, Frame, TextLabel, number)
	local isBoss = archetype == "Boss"
	local isMiniBoss = archetype == "MiniBoss"
	local isElite = archetype == "Elite"
	local isTank = archetype == "Tank"
	local isSwift = archetype == "Swift"

	local scale = if isBoss then 2.35 elseif isMiniBoss then 1.58 elseif isElite then 1.42 elseif isTank then 1.32 elseif isSwift then 0.86 else 1.0
	local mainCol = if isBoss then biome.BossColor elseif isSwift then Color3.fromRGB(64, 214, 255) else biome.MinionColor
	local accCol = if isBoss then biome.BossAccent
		elseif isMiniBoss then Color3.fromRGB(206, 98, 255)
		elseif isElite then Color3.fromRGB(255, 112, 48)
		elseif isSwift then Color3.fromRGB(255, 242, 92)
		elseif isTank then Color3.fromRGB(142, 152, 168)
		else biome.MinionAccent

	local mdl = Instance.new("Model")
	mdl.Name = archetype .. "_" .. (if isBoss then biome.BossName else biome.MinionName)

	local function part(name: string, sz: Vector3, off: Vector3, col: Color3, mat: Enum.Material?)
		local p = makeStud(mdl, name, sz * scale, CFrame.new(spawnPos + off * scale), col, mat, false)
		return p
	end

	local root: Part
	local headHeight = 3.8 * scale
	local halfH = 0

	if biome.MinionShape == "Slime" then
		root = part("Body", Vector3.new(2.8, 2.2, 2.8), Vector3.new(0, 1.1, 0), mainCol)
		part("InnerCore", Vector3.new(1.8, 1.4, 1.8), Vector3.new(0, 1.2, 0), accCol)
		part("EyeL", Vector3.new(0.4, 0.45, 0.2), Vector3.new(-0.6, 1.4, -1.42), Color3.fromRGB(16, 16, 22))
		part("EyeR", Vector3.new(0.4, 0.45, 0.2), Vector3.new(0.6, 1.4, -1.42), Color3.fromRGB(16, 16, 22))
		headHeight = 3.0 * scale
		halfH = 1.1 * scale
	elseif biome.MinionShape == "Golem" then
		root = part("Torso", Vector3.new(2.6, 2.6, 1.8), Vector3.new(0, 2.8, 0), mainCol)
		part("LegL", Vector3.new(1.1, 1.6, 1.3), Vector3.new(-0.7, 0.8, 0), mainCol)
		part("LegR", Vector3.new(1.1, 1.6, 1.3), Vector3.new(0.7, 0.8, 0), mainCol)
		part("ArmL", Vector3.new(1.0, 2.5, 1.1), Vector3.new(-1.85, 2.6, 0), accCol)
		part("ArmR", Vector3.new(1.0, 2.5, 1.1), Vector3.new(1.85, 2.6, 0), accCol)
		part("Head", Vector3.new(1.5, 1.3, 1.4), Vector3.new(0, 4.7, 0), mainCol)
		part("Visor", Vector3.new(1.1, 0.3, 0.2), Vector3.new(0, 4.75, -0.72), accCol, Enum.Material.Neon)
		headHeight = 5.8 * scale
		halfH = 2.8 * scale
	elseif biome.MinionShape == "Wraith" then
		root = part("Cloak", Vector3.new(2.2, 3.2, 1.6), Vector3.new(0, 2.4, 0), mainCol)
		part("Hood", Vector3.new(1.6, 1.6, 1.6), Vector3.new(0, 4.6, 0), mainCol)
		part("EyeL", Vector3.new(0.32, 0.32, 0.2), Vector3.new(-0.34, 4.65, -0.82), accCol, Enum.Material.Neon)
		part("EyeR", Vector3.new(0.32, 0.32, 0.2), Vector3.new(0.34, 4.65, -0.82), accCol, Enum.Material.Neon)
		part("AuraRing", Vector3.new(2.8, 0.32, 2.8), Vector3.new(0, 1.2, 0), accCol, Enum.Material.Neon)
		headHeight = 5.8 * scale
		halfH = 2.4 * scale
	else
		-- Goblin / Skeleton / Knight blocky classic-stud warrior!
		root = part("Torso", Vector3.new(2.0, 2.0, 1.1), Vector3.new(0, 2.6, 0), mainCol)
		part("LegL", Vector3.new(0.9, 1.6, 1.0), Vector3.new(-0.5, 0.8, 0), Color3.fromRGB(58, 48, 44))
		part("LegR", Vector3.new(0.9, 1.6, 1.0), Vector3.new(0.5, 0.8, 0), Color3.fromRGB(58, 48, 44))
		part("ArmL", Vector3.new(0.8, 1.8, 0.85), Vector3.new(-1.45, 2.6, -0.2), accCol)
		part("ArmR", Vector3.new(0.8, 1.8, 0.85), Vector3.new(1.45, 2.6, -0.2), accCol)
		part("Head", Vector3.new(1.35, 1.35, 1.35), Vector3.new(0, 4.3, 0), if biome.MinionShape == "Skeleton" then Color3.fromRGB(234, 240, 248) else accCol)
		part("EyeL", Vector3.new(0.24, 0.24, 0.16), Vector3.new(-0.28, 4.38, -0.68), if isBoss then Color3.fromRGB(255, 58, 68) else Color3.fromRGB(16, 16, 22), if isBoss then Enum.Material.Neon else Enum.Material.Plastic)
		part("EyeR", Vector3.new(0.24, 0.24, 0.16), Vector3.new(0.28, 4.38, -0.68), if isBoss then Color3.fromRGB(255, 58, 68) else Color3.fromRGB(16, 16, 22), if isBoss then Enum.Material.Neon else Enum.Material.Plastic)
		if biome.MinionShape == "Knight" then
			part("Helm", Vector3.new(1.58, 0.65, 1.58), Vector3.new(0, 5.05, 0), Color3.fromRGB(82, 86, 98))
			part("Blade", Vector3.new(0.28, 2.6, 0.55), Vector3.new(1.45, 3.6, -0.95), accCol)
		end
		headHeight = 5.4 * scale
		halfH = 2.6 * scale
	end

	-- Distinct Archetype Silhoutte Markers (Golden Crown = Boss, Purple Gem = MiniBoss, Flame Crest = Elite, Bolt Fin = Swift!)
	if isBoss then
		local crownY = (headHeight / scale) - 0.1
		part("BossCrown", Vector3.new(1.9, 0.65, 1.9), Vector3.new(0, crownY, 0), Color3.fromRGB(255, 212, 48), Enum.Material.Neon)
		part("BossCrownGem", Vector3.new(0.55, 0.55, 0.3), Vector3.new(0, crownY, -0.95), Color3.fromRGB(255, 62, 112), Enum.Material.Neon)
		headHeight += 1.4 * scale
	elseif isMiniBoss then
		local crownY = (headHeight / scale) - 0.05
		part("MiniBossCrown", Vector3.new(1.55, 0.52, 1.55), Vector3.new(0, crownY, 0), Color3.fromRGB(188, 86, 255), Enum.Material.Neon)
		part("MiniBossGem", Vector3.new(0.58, 0.72, 0.58), Vector3.new(0, crownY + 0.55, 0), Color3.fromRGB(238, 168, 255), Enum.Material.Neon)
		headHeight += 1.25 * scale
	elseif isElite then
		local crownY = (headHeight / scale) - 0.05
		part("EliteBand", Vector3.new(1.65, 0.42, 1.65), Vector3.new(0, crownY, 0), Color3.fromRGB(255, 108, 44), Enum.Material.Neon)
		part("EliteHornL", Vector3.new(0.32, 0.85, 0.32), Vector3.new(-0.68, crownY + 0.52, 0), Color3.fromRGB(255, 214, 72), Enum.Material.Neon)
		part("EliteHornR", Vector3.new(0.32, 0.85, 0.32), Vector3.new(0.68, crownY + 0.52, 0), Color3.fromRGB(255, 214, 72), Enum.Material.Neon)
		headHeight += 1.0 * scale
	elseif isSwift then
		local finY = (headHeight / scale) - 0.1
		part("SwiftFin", Vector3.new(0.28, 0.75, 1.45), Vector3.new(0, finY + 0.35, 0.3), Color3.fromRGB(255, 242, 86), Enum.Material.Neon)
	elseif isTank then
		part("TankPauldronL", Vector3.new(0.9, 0.85, 1.35), Vector3.new(-1.35, 2.5, 0), Color3.fromRGB(132, 142, 162))
		part("TankPauldronR", Vector3.new(0.9, 0.85, 1.35), Vector3.new(1.35, 2.5, 0), Color3.fromRGB(132, 142, 162))
	end

	mdl.PrimaryPart = root
	mdl.Parent = parent

	-- Crisp Rounded Pill HP Bar + Reward Icons (+Nominal) resting right on top of the bar!
	local bbWidth = if isBoss then 246 elseif isMiniBoss then 186 elseif isElite then 134 else 118
	local bbHeight = if isBoss then 56 elseif isMiniBoss then 48 else 42

	local bb = Instance.new("BillboardGui")
	bb.Name = "EnemyHpGui"
	bb.Adornee = root
	bb.Size = UDim2.fromOffset(bbWidth, bbHeight)
	bb.StudsOffset = Vector3.new(0, (headHeight - halfH) + 1.55, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 135
	bb.Parent = root

	-- Top Row resting right on top of the HP bar: [Icon] +Nominal (BossHeart -> Gems -> Gold)!
	local rewardRow = Instance.new("Frame")
	rewardRow.Name = "RewardRow"
	rewardRow.Size = UDim2.new(1, -6, 0, if isBoss then 24 else 20)
	rewardRow.Position = UDim2.new(0, 3, 0, 0)
	rewardRow.BackgroundTransparency = 1
	rewardRow.ZIndex = 4
	rewardRow.Parent = bb

	local rewardLayout = Instance.new("UIListLayout")
	rewardLayout.FillDirection = Enum.FillDirection.Horizontal
	rewardLayout.HorizontalAlignment = if (rewardHearts > 0 or rewardGems > 0) then Enum.HorizontalAlignment.Center else Enum.HorizontalAlignment.Right
	rewardLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	rewardLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rewardLayout.Padding = UDim.new(0, 6)
	rewardLayout.Parent = rewardRow

	local function addRewardBadge(order: number, iconId: string, amount: number, textCol: Color3)
		if amount <= 0 then return end
		local wrap = Instance.new("Frame")
		wrap.LayoutOrder = order
		wrap.Size = UDim2.new(0, 0, 1, 0)
		wrap.AutomaticSize = Enum.AutomaticSize.X
		wrap.BackgroundTransparency = 1
		wrap.ZIndex = 4
		wrap.Parent = rewardRow

		local wLayout = Instance.new("UIListLayout")
		wLayout.FillDirection = Enum.FillDirection.Horizontal
		wLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		wLayout.Padding = UDim.new(0, 2)
		wLayout.Parent = wrap

		local icoSz = if isBoss then 20 else 16
		local ico = Instance.new("ImageLabel")
		ico.Size = UDim2.fromOffset(icoSz, icoSz)
		ico.BackgroundTransparency = 1
		ico.Image = iconId
		ico.ScaleType = Enum.ScaleType.Fit
		ico.LayoutOrder = 1
		ico.ZIndex = 5
		ico.Parent = wrap

		local val = Instance.new("TextLabel")
		val.Size = UDim2.new(0, 0, 1, 0)
		val.AutomaticSize = Enum.AutomaticSize.X
		val.BackgroundTransparency = 1
		val.FontFace = Constants.GAME_FONT
		val.Text = "+" .. Constants.FormatNumber(amount)
		val.TextColor3 = textCol
		val.TextSize = if isBoss then 18 else 15
		val.LayoutOrder = 2
		val.ZIndex = 5
		val.Parent = wrap
		local vst = Instance.new("UIStroke")
		vst.Color = Color3.fromRGB(10, 12, 18)
		vst.Thickness = 2.2
		vst.Parent = val
	end

	-- Exact order requested: BossHeart -> Gems -> Gold (each with "+" prefix!)
	addRewardBadge(1, ICON_BOSS_HEART, rewardHearts, Color3.fromRGB(255, 102, 120))
	addRewardBadge(2, ICON_GEMS, rewardGems, Color3.fromRGB(228, 152, 255))
	addRewardBadge(3, ICON_COINS, rewardGold, Color3.fromRGB(255, 228, 86))

	-- Rounded Pill HP Bar Container (with White Trailing Damage Bar + Shaky Hit FX hook!)
	local barH = if isBoss then 28 elseif isMiniBoss then 24 else 20
	local bg = Instance.new("Frame")
	bg.Name = "HpBarBg"
	bg.Size = UDim2.new(1, -4, 0, barH)
	bg.Position = UDim2.new(0, 2, 1, -barH - 1)
	bg.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
	bg.BorderSizePixel = 0
	bg.ClipsDescendants = true
	bg.ZIndex = 1
	bg.Parent = bb
	local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0.5, 0); c1.Parent = bg
	local s1 = Instance.new("UIStroke"); s1.Color = Color3.fromRGB(10, 12, 16); s1.Thickness = 2.6; s1.Parent = bg

	-- Trailing White Damage Ghost Bar (stays briefly on hit, then glides smoothly to actual HP!)
	local whiteTrail = Instance.new("Frame")
	whiteTrail.Name = "WhiteTrailFill"
	whiteTrail.Size = UDim2.fromScale(1, 1)
	whiteTrail.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	whiteTrail.BorderSizePixel = 0
	whiteTrail.ZIndex = 2
	whiteTrail.Parent = bg
	local cTrail = Instance.new("UICorner"); cTrail.CornerRadius = UDim.new(0.5, 0); cTrail.Parent = whiteTrail

	local fill = Instance.new("Frame")
	fill.Name = "HpFill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = if isBoss then Color3.fromRGB(255, 62, 92)
		elseif isMiniBoss then Color3.fromRGB(204, 92, 255)
		elseif isElite then Color3.fromRGB(255, 138, 48)
		elseif isSwift then Color3.fromRGB(72, 224, 255)
		else Color3.fromRGB(92, 238, 102)
	fill.BorderSizePixel = 0
	fill.ZIndex = 3
	fill.Parent = bg
	local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0.5, 0); c2.Parent = fill

	-- HP Number centered cleanly INSIDE the rounded pill bar!
	local hpLbl = Instance.new("TextLabel")
	hpLbl.Name = "HpText"
	hpLbl.Size = UDim2.new(1, -12, 1, -2)
	hpLbl.Position = UDim2.new(0, 6, 0, 1)
	hpLbl.BackgroundTransparency = 1
	hpLbl.FontFace = Constants.GAME_FONT
	hpLbl.Text = if isBoss then ("BOSS " .. Constants.FormatNumber(maxHp))
		elseif isMiniBoss then ("MINI-BOSS " .. Constants.FormatNumber(maxHp))
		elseif isElite then ("ELITE " .. Constants.FormatNumber(maxHp))
		elseif isSwift then ("SWIFT " .. Constants.FormatNumber(maxHp))
		else Constants.FormatNumber(maxHp)
	hpLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	hpLbl.TextScaled = true
	hpLbl.ZIndex = 5
	hpLbl.Parent = bg
	local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(10, 12, 18); st.Thickness = 2.4; st.Parent = hpLbl

	return mdl, root, fill, hpLbl, halfH
end

-- ============================================================
-- BATTLE STATE HELPERS
-- ============================================================
local function clearPlotEnemies(st: PlotBattleState)
	for _, e in ipairs(st.Enemies) do
		if e.Model.Parent then
			e.Model:Destroy()
		end
	end
	table.clear(st.Enemies)
	table.clear(st.SpawnQueue)
end

-- ============================================================
-- FIXED-ORIENTATION WORLD-SPACE CASTLE HP BAR ABOVE BaseCastle
-- (Same fixed non-perspective SurfaceGui behavior as Roll overhead sign — visible from afar, ONLY "100/100"!)
-- ============================================================
local function ensureCastleHpSign(plotId: number): BasePart?
	local pf = getPlotFolder(plotId)
	local arena = if pf then pf:FindFirstChild("TDArena") else nil
	local castle = if arena then arena:FindFirstChild("BaseCastle") else nil
	if not castle or not castle:IsA("Model") or not castle.PrimaryPart then return nil end

	local sign = castle:FindFirstChild("CastleHpSign")
	if sign and sign:IsA("BasePart") then
		return sign
	end

	local cCF = castle.PrimaryPart.CFrame -- sits at Y=40.4, +Z faces front toward arena
	local part = Instance.new("Part")
	part.Name = "CastleHpSign"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(17.5, 3.0, 0.2)
	-- Fixed orientation facing straight toward the plot arena/plaza (+Z), floating cleanly above Keep flagstaff!
	part.CFrame = cCF * CFrame.new(0, 22.8, 0) * CFrame.Angles(0, math.rad(180), 0)
	part.Parent = castle

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui")
		sg.Name = "CastleHpGui_" .. face.Name
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(640, 110)
		sg.LightInfluence = 0
		sg.Brightness = 1.15
		sg.MaxDistance = 450
		sg.Parent = part

		local track = Instance.new("Frame")
		track.Name = "HpTrack"
		track.Size = UDim2.fromScale(0.96, 0.80)
		track.Position = UDim2.fromScale(0.02, 0.10)
		track.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
		track.ClipsDescendants = true
		track.Parent = sg
		local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0.28, 0); tc.Parent = track
		local ts = Instance.new("UIStroke"); ts.Color = Color3.fromRGB(10, 12, 16); ts.Thickness = 6; ts.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; ts.Parent = track

		local fill = Instance.new("Frame")
		fill.Name = "HpFill"
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundColor3 = Color3.fromRGB(82, 238, 98)
		fill.BorderSizePixel = 0
		fill.Parent = track
		local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0.26, 0); fc.Parent = fill

		local lbl = Instance.new("TextLabel")
		lbl.Name = "HpText"
		lbl.Size = UDim2.fromScale(0.96, 0.86)
		lbl.Position = UDim2.fromScale(0.02, 0.07)
		lbl.BackgroundTransparency = 1
		lbl.FontFace = Constants.GAME_FONT
		lbl.Text = "100/100"
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextScaled = true
		lbl.ZIndex = 4
		lbl.Parent = track
		local ls = Instance.new("UIStroke"); ls.Color = Color3.fromRGB(12, 14, 20); ls.Thickness = 5; ls.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual; ls.Parent = lbl
	end

	return part
end

local function updateCastleHpSign(plotId: number, hp: number, maxHp: number)
	local sign = ensureCastleHpSign(plotId)
	if not sign then return end
	local safeMax = math.max(1, math.floor(maxHp))
	local safeHp = math.clamp(math.floor(hp), 0, safeMax)
	local ratio = safeHp / safeMax
	local barCol = if ratio > 0.5 then Color3.fromRGB(82, 238, 98) elseif ratio > 0.25 then Color3.fromRGB(255, 198, 52) else Color3.fromRGB(246, 68, 82)
	local txt = string.format("%d/%d", safeHp, safeMax)

	for _, sg in ipairs(sign:GetChildren()) do
		if sg:IsA("SurfaceGui") then
			local fill = sg:FindFirstChild("HpFill", true)
			if fill and fill:IsA("Frame") then
				fill.Size = UDim2.fromScale(ratio, 1)
				fill.BackgroundColor3 = barCol
			end
			local lbl = sg:FindFirstChild("HpText", true)
			if lbl and lbl:IsA("TextLabel") then
				lbl.Text = txt
			end
		end
	end
end

-- ============================================================
-- BIG BORDERLESS WHITE WORLD-SPACE WAVE TEXT ("1/10".."10/10") ABOVE BATTLE ARENA
-- (Pure white Comic Neue Angular Bold + thick black outline ONLY, fixed non-perspective!)
-- ============================================================
local function ensureArenaWaveSign(plotId: number): BasePart?
	local pf = getPlotFolder(plotId)
	local arena = if pf then pf:FindFirstChild("TDArena") else nil
	local groundCF = getGroundRoadCF(plotId)
	if not arena or not groundCF then return nil end

	local existing = arena:FindFirstChild("ArenaWaveSign")
	if existing and existing:IsA("BasePart") then
		return existing
	end

	local part = Instance.new("Part")
	part.Name = "ArenaWaveSign"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(36, 9.8, 0.2)
	-- Centered high above the Battle Arena (local X=0, Y=26.5, Z=-80), fixed facing the plaza/player!
	part.CFrame = groundCF * CFrame.new(0, 26.5, -80) * CFrame.Angles(0, math.rad(180), 0)
	part.Parent = arena

	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local sg = Instance.new("SurfaceGui")
		sg.Name = "WaveTextGui_" .. face.Name
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(860, 240)
		sg.LightInfluence = 0
		sg.Brightness = 1.15
		sg.MaxDistance = 500
		sg.Parent = part

		local row = Instance.new("Frame")
		row.Name = "Row"
		row.Size = UDim2.new(1, 0, 0, 166)
		row.Position = UDim2.fromOffset(0, 0)
		row.BackgroundTransparency = 1
		row.Parent = sg

		local ll = Instance.new("UIListLayout")
		ll.FillDirection = Enum.FillDirection.Horizontal
		ll.HorizontalAlignment = Enum.HorizontalAlignment.Center
		ll.VerticalAlignment = Enum.VerticalAlignment.Center
		ll.Padding = UDim.new(0, 18)
		ll.Parent = row

		local icon = Instance.new("ImageLabel")
		icon.Name = "WaveIcon"
		icon.Size = UDim2.fromOffset(128, 128)
		icon.BackgroundTransparency = 1
		icon.Image = "rbxassetid://17368093079" -- DevJoob Skull / Battle Wave icon
		icon.ScaleType = Enum.ScaleType.Fit
		icon.LayoutOrder = 1
		icon.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Name = "WaveText"
		lbl.Size = UDim2.fromOffset(0, 148)
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.BackgroundTransparency = 1
		lbl.FontFace = Constants.GAME_FONT
		lbl.Text = "WAVE 1/10"
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextSize = 132
		lbl.LayoutOrder = 2
		lbl.Parent = row

		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(12, 14, 20)
		st.Thickness = 9
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		st.Parent = lbl

		-- Small crisp subtitle directly under WAVE X/10 showing live Enemies Remaining!
		local remLbl = Instance.new("TextLabel")
		remLbl.Name = "EnemiesLeftText"
		remLbl.Size = UDim2.new(1, 0, 0, 62)
		remLbl.Position = UDim2.fromOffset(0, 166)
		remLbl.BackgroundTransparency = 1
		remLbl.FontFace = Constants.GAME_FONT
		remLbl.Text = ""
		remLbl.TextColor3 = Color3.fromRGB(238, 244, 255)
		remLbl.TextSize = 48
		remLbl.Visible = false
		remLbl.Parent = sg

		local remSt = Instance.new("UIStroke")
		remSt.Color = Color3.fromRGB(12, 14, 20)
		remSt.Thickness = 5.5
		remSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		remSt.Parent = remLbl
	end

	return part
end

local function updateArenaWaveSign(plotId: number, wave: number, remainingCount: number?, isActive: boolean?)
	local sign = ensureArenaWaveSign(plotId)
	if not sign then return end
	local txt = string.format("WAVE %d/10", math.clamp(math.floor(wave), 1, 10))
	local rem = remainingCount or 0
	local showRem = (isActive == true and rem > 0)
	local remTxt = if rem == 1 then "1 Enemy Left" else string.format("%d Enemies Left", rem)
	for _, sg in ipairs(sign:GetChildren()) do
		if sg:IsA("SurfaceGui") then
			local lbl = sg:FindFirstChild("WaveText", true)
			if lbl and lbl:IsA("TextLabel") then
				lbl.Text = txt
			end
			local remLbl = sg:FindFirstChild("EnemiesLeftText", true)
			if remLbl and remLbl:IsA("TextLabel") then
				remLbl.Visible = showRem
				if showRem then
					remLbl.Text = remTxt
				end
			end
		end
	end
end

local function updateWaveInfoBoardAmount(plotId: number, bossLevel: number, wave: number, coinMult: number)
	local pf = getPlotFolder(plotId)
	local board = if pf then pf:FindFirstChild("WaveInfoBoard") else nil
	local face = if board then board:FindFirstChild("WaveInfoFace") else nil
	local sg = if face then face:FindFirstChild("WaveInfoGui") else nil
	if not sg then return end
	local amtLbl = sg:FindFirstChild("WaveCoinsAmount", true)
	if amtLbl and amtLbl:IsA("TextLabel") then
		local totalCoins = Biomes.GetWaveCoinTotal(bossLevel, wave, coinMult)
		amtLbl.Text = Constants.FormatNumber(totalCoins) .. " COINS"
	end
end

function PlotBattleManager.GetCurrentWave(plotId: number): number
	local st = plotStates[plotId]
	return if st then st.Wave else 1
end

local function pushBattleHud(st: PlotBattleState, force: boolean?)
	-- Always keep the fixed world-space Castle HP Bar, Wave X/10 sign & Plot Stats board up to date!
	updateCastleHpSign(st.PlotId, st.BaseHp, st.BaseMaxHp)
	updateArenaWaveSign(st.PlotId, st.Wave, #st.Enemies + #st.SpawnQueue, st.Active)
	local coinMult = 1.0
	if st.Owner and st.Owner.Parent then
		local prof = DataManager.Get(st.Owner)
		local lBuffs = Leaders.GetActiveProfileBuffs(prof)
		coinMult = Constants.GetCoinMultiplier(prof.CoinLevel or 1) * lBuffs.CoinMult
	end
	updateWaveInfoBoardAmount(st.PlotId, st.BiomeLevel, st.Wave, coinMult)

	local owner = st.Owner
	if not owner or not owner.Parent then return end
	local now = os.clock()
	if not force and now - st.LastHudSyncAt < 0.15 then return end
	st.LastHudSyncAt = now

	local biome = Biomes.Get(st.BiomeLevel)
	local bossHp, bossMaxHp, bossName: string? = nil, nil, nil
	for _, e in ipairs(st.Enemies) do
		if e.IsBoss then
			bossHp = math.max(0, math.floor(e.Hp))
			bossMaxHp = math.floor(e.MaxHp)
			bossName = e.Name
			break
		end
	end

	BattleStateUpdate:FireClient(owner, {
		Active = st.Active,
		Wave = st.Wave,
		MaxWaves = 10,
		BiomeLevel = biome.Level,
		BiomeName = biome.Name,
		BaseHp = math.max(0, math.floor(st.BaseHp)),
		BaseMaxHp = math.floor(st.BaseMaxHp),
		PlateCount = biome.PlateCount,
		BossName = bossName,
		BossHp = bossHp,
		BossMaxHp = bossMaxHp,
	})
end

local function enqueueWave(st: PlotBattleState, waveNum: number)
	table.clear(st.SpawnQueue)
	local biome = Biomes.Get(st.BiomeLevel)
	local numPortals = math.max(1, #st.PortalWaypointsWorld)
	st.Wave = waveNum

	if waveNum >= 10 then
		-- WAVE 10: Escort Squad 1 (2 Swift + 1 Tank) -> Gap -> Squad 2 (2 Swift + 2 Tank) -> Dramatic Gap -> GIANT BIOME BOSS!
		local wave10Seq: { { Arch: EnemyArchetype, Delay: number } } = {
			{ Arch = "Swift", Delay = 0.48 },
			{ Arch = "Swift", Delay = 0.48 },
			{ Arch = "Tank",  Delay = 2.20 }, -- Breather gap!
			{ Arch = "Swift", Delay = 0.48 },
			{ Arch = "Swift", Delay = 0.48 },
			{ Arch = "Tank",  Delay = 0.55 },
			{ Arch = "Tank",  Delay = 2.55 }, -- Dramatic Boss entrance gap!
			{ Arch = "Boss",  Delay = 1.00 },
		}
		for idx, item in ipairs(wave10Seq) do
			table.insert(st.SpawnQueue, {
				Archetype = item.Arch,
				PathIdx = if item.Arch == "Boss" then 1 else (((idx - 1) % numPortals) + 1),
				DelayAfter = item.Delay,
			})
		end
		if st.Owner and st.Owner.Parent then
			ToastMessage:FireClient(st.Owner, "BOSS WAVE: " .. biome.BossName .. "!")
		end
	else
		-- Grouped Burst Spawns (2-3 enemies -> gap -> 2-3 enemies -> gap -> final squad + Mini-Boss!)
		local count = 6 + waveNum * 2
		local burstTarget = 2
		local inBurst = 0
		for k = 1, count do
			local arch: EnemyArchetype = "Normal"
			if st.BiomeLevel >= 3 and waveNum >= 5 and k % 6 == 0 then
				arch = "Elite"
			elseif waveNum >= 3 and k % 4 == 0 then
				arch = "Tank"
			elseif waveNum >= 4 and k % 3 == 0 then
				arch = "Swift"
			end

			inBurst += 1
			local delayAfter = 0.50
			if k == count then
				-- Brief dramatic breather right before the Mini-Boss!
				delayAfter = 1.85
			elseif inBurst >= burstTarget then
				-- Squad breather gap! Alternate group sizes (2, 3, 2, 3...)
				delayAfter = 2.05
				inBurst = 0
				burstTarget = if burstTarget == 2 then 3 else 2
			end

			table.insert(st.SpawnQueue, {
				Archetype = arch,
				PathIdx = ((k - 1) % numPortals) + 1,
				DelayAfter = delayAfter,
			})
		end
		-- EVERY WAVE 1..9 finishes with a Gem-Dropping MINI-BOSS!
		table.insert(st.SpawnQueue, {
			Archetype = "MiniBoss",
			PathIdx = ((waveNum - 1) % numPortals) + 1,
			DelayAfter = 0.80,
		})
	end

	st.NextSpawnAt = os.clock() + 0.65
	pushBattleHud(st, true)
end

local function spawnOneQueuedEnemy(st: PlotBattleState): number
	local item = table.remove(st.SpawnQueue, 1)
	if not item then return 0.65 end

	local pf = getPlotFolder(st.PlotId)
	local arena = if pf then pf:FindFirstChild("TDArena") else nil
	if not arena then return item.DelayAfter or 0.65 end

	local enemiesFolder = arena:FindFirstChild("ActiveEnemies")
	if not enemiesFolder then
		local f = Instance.new("Folder")
		f.Name = "ActiveEnemies"
		f.Parent = arena
		enemiesFolder = f
	end

	local biome = Biomes.Get(st.BiomeLevel)
	local wps = st.PortalWaypointsWorld[item.PathIdx] or st.PortalWaypointsWorld[1]
	if not wps or #wps < 2 then return item.DelayAfter or 0.65 end

	local arch = item.Archetype
	local isBoss = arch == "Boss"
	local isMiniBoss = arch == "MiniBoss"
	local waveMult = 1 + (st.Wave - 1) * 0.30

	local maxHp = if isBoss then biome.BossHp
		elseif isMiniBoss then math.floor(biome.MinionHp * waveMult * 4.2)
		elseif arch == "Elite" then math.floor(biome.MinionHp * waveMult * 3.2)
		elseif arch == "Tank" then math.floor(biome.MinionHp * waveMult * 2.6)
		elseif arch == "Swift" then math.max(15, math.floor(biome.MinionHp * waveMult * 0.55))
		else math.floor(biome.MinionHp * waveMult)

	-- Global pacing tune: -20% speed for regular enemies (Normal/Swift/Tank/Elite), -40% speed for Mini-Boss & Boss!
	local spd = if isBoss then biome.BossSpeed * 0.60
		elseif isMiniBoss then biome.MinionSpeed * 0.78 * 0.60
		elseif arch == "Elite" then biome.MinionSpeed * 1.05 * 0.80
		elseif arch == "Tank" then biome.MinionSpeed * 0.72 * 0.80
		elseif arch == "Swift" then biome.MinionSpeed * 1.65 * 0.80
		else biome.MinionSpeed * 0.80

	local gold = if isBoss then biome.BossGold
		elseif isMiniBoss then math.floor(biome.MinionGold * 3.5)
		elseif arch == "Elite" then math.floor(biome.MinionGold * 2.2)
		elseif arch == "Tank" then math.floor(biome.MinionGold * 1.8)
		elseif arch == "Swift" then math.floor(biome.MinionGold * 1.1)
		else biome.MinionGold

	-- Compute exact real reward display values (with owner's Coin/Drop multipliers!) so overhead icons match 1:1!
	local coinMult = 1.0
	local dropMult = 1.0
	if st.Owner and st.Owner.Parent then
		local prof = DataManager.Get(st.Owner)
		local lBuffs = Leaders.GetActiveProfileBuffs(prof)
		coinMult = Constants.GetCoinMultiplier(prof.CoinLevel or 1) * lBuffs.CoinMult
		dropMult = lBuffs.DropMult
	end

	local displayGold = math.max(1, math.floor(gold * coinMult))
	local preGems = 0
	local preHearts = 0
	if isBoss then
		local gMin, gMax = Leaders.GetBossGemRange(st.BiomeLevel)
		preGems = math.max(1, math.floor(math.random(gMin, gMax) * dropMult + 0.5))
		preHearts = math.max(1, math.floor(math.random(biome.BossHeartsMin, biome.BossHeartsMax) * dropMult + 0.5))
	elseif isMiniBoss then
		local gMin, gMax = Leaders.GetMiniBossGemRange(st.BiomeLevel)
		preGems = math.max(1, math.floor(math.random(gMin, gMax) * dropMult + 0.5))
	end

	local castleDmgMult = if isMiniBoss then 2.5 elseif arch == "Elite" then 2.0 elseif arch == "Tank" then 1.5 else 1.0

	local mdl, root, hpFill, hpLbl, halfH = buildStudEnemy(enemiesFolder, biome, arch, wps[1], maxHp, displayGold, preGems, preHearts)
	nextEnemyId += 1

	local enemy: EnemyObj = {
		Id = nextEnemyId,
		Archetype = arch,
		IsBoss = isBoss,
		IsMiniBoss = isMiniBoss,
		CastleDmgMult = castleDmgMult,
		Name = if isBoss then biome.BossName elseif isMiniBoss then ("Mini-Boss " .. biome.MinionName) else biome.MinionName,
		Model = mdl,
		Root = root,
		HpFill = hpFill,
		HpText = hpLbl,
		Hp = maxHp,
		MaxHp = maxHp,
		Speed = spd,
		Gold = gold,
		GemsDrop = preGems,
		HeartsDrop = preHearts,
		HeartsMin = biome.BossHeartsMin,
		HeartsMax = biome.BossHeartsMax,
		PathIndex = item.PathIdx,
		WaypointsWorld = wps,
		WpIndex = 2,
		Progress = 0,
		SlowFactor = 0,
		SlowUntil = 0,
		HitShakeUntil = 0,
		BobPhase = math.random() * math.pi * 2,
		HalfHeight = halfH,
	}
	table.insert(st.Enemies, enemy)
	if isBoss then
		pushBattleHud(st, true)
	end
	return item.DelayAfter or 0.65
end

local function damageEnemy(st: PlotBattleState, enemyIdx: number, dmg: number, slowFactor: number?, slowDur: number?, now: number)
	local e = st.Enemies[enemyIdx]
	if not e then return end
	e.Hp -= dmg
	e.HitShakeUntil = now + 0.16
	if slowFactor and slowFactor > 0 and slowDur and slowDur > 0 then
		e.SlowFactor = math.max(e.SlowFactor, slowFactor)
		e.SlowUntil = math.max(e.SlowUntil, now + slowDur)
	end

	local ratio = math.clamp(e.Hp / math.max(1, e.MaxHp), 0, 1)
	if st.Owner and st.Owner.Parent then
		DamagePopup:FireClient(st.Owner, e.Root.Position + Vector3.new(0, 1.8, 0), math.floor(dmg), e.Model, ratio)
	end

	if e.Hp <= 0 then
		-- KILLED!
		local deathPos = e.Root.Position
		local owner = st.Owner
		if owner and owner.Parent then
			local profile = DataManager.Get(owner)
			local lBuffs = Leaders.GetActiveProfileBuffs(profile)
			local coinMult = Constants.GetCoinMultiplier(profile.CoinLevel or 1) * lBuffs.CoinMult
			local totalGold = math.max(1, math.floor(e.Gold * coinMult))
			if onAddPendingCoins then
				onAddPendingCoins(st.PlotId, totalGold, deathPos, e.IsBoss)
			end
			if onQuestStat then
				onQuestStat(owner, "Kills", 1)
			end
			if e.IsBoss then
				local heartsDrop = math.max(1, e.HeartsDrop)
				local gemsDrop = math.max(1, e.GemsDrop)

				profile.BossHearts = (profile.BossHearts or 0) + heartsDrop
				profile.Gems = (profile.Gems or 0) + gemsDrop
				local crystalsDrop = math.max(1, math.floor(math.random(1, 2) * lBuffs.DropMult + 0.5))
				profile.TraitCrystals = (profile.TraitCrystals or 0) + crystalsDrop
				profile.Wins = (profile.Wins or 0) + 1
				if onQuestStat then
					onQuestStat(owner, "Bosses", 1)
				end
				-- Fire drop VFX BEFORE SyncPlayer so client reserves HUD deltas & flies Hearts + Gems straight from dead Boss!
				BossHeartDropFx:FireClient(owner, heartsDrop, deathPos)
				GemDropFx:FireClient(owner, gemsDrop, deathPos)
				DataManager.UpdateLeaderstats(owner)
				if onSavePlayer then onSavePlayer(owner) end
				if onSyncPlayer then onSyncPlayer(owner) end
				ToastMessage:FireClient(owner, string.format("BOSS SLAIN! +%d Hearts • +%s Gems • +%d Trait Crystal%s", heartsDrop, Constants.FormatNumber(gemsDrop), crystalsDrop, if crystalsDrop > 1 then "s" else ""))
			elseif e.IsMiniBoss then
				local gemsDrop = math.max(1, e.GemsDrop)
				profile.Gems = (profile.Gems or 0) + gemsDrop
				if math.random() < 0.25 then
					profile.TraitCrystals = (profile.TraitCrystals or 0) + 1
				end
				GemDropFx:FireClient(owner, gemsDrop, deathPos)
				DataManager.UpdateLeaderstats(owner)
				if onSavePlayer then onSavePlayer(owner) end
				if onSyncPlayer then onSyncPlayer(owner) end
			end
		end
		if e.Model.Parent then e.Model:Destroy() end
		table.remove(st.Enemies, enemyIdx)
		updateArenaWaveSign(st.PlotId, st.Wave, #st.Enemies + #st.SpawnQueue, st.Active)
		if e.IsBoss then
			pushBattleHud(st, true)
		end
	else
		e.HpFill.Size = UDim2.fromScale(ratio, 1)
		if e.IsBoss then
			e.HpText.Text = "BOSS " .. Constants.FormatNumber(math.ceil(e.Hp))
		elseif e.IsMiniBoss then
			e.HpText.Text = "MINI-BOSS " .. Constants.FormatNumber(math.ceil(e.Hp))
		elseif e.Archetype == "Elite" then
			e.HpText.Text = "ELITE " .. Constants.FormatNumber(math.ceil(e.Hp))
		elseif e.Archetype == "Swift" then
			e.HpText.Text = "SWIFT " .. Constants.FormatNumber(math.ceil(e.Hp))
		else
			e.HpText.Text = Constants.FormatNumber(math.ceil(e.Hp))
		end
	end
end

-- ============================================================
-- PUBLIC LIFECYCLE & COMBAT HOOKS
-- ============================================================
function PlotBattleManager.BindPlot(plotId: number, owner: Player)
	local profile = DataManager.Get(owner)
	local biomeLvl = profile.BossLevel or 1
	local maxHp = Constants.GetBaseMaxHp(profile.BaseHpLevel or 1)

	local st = plotStates[plotId]
	if st then
		clearPlotEnemies(st)
	else
		st = {
			PlotId = plotId,
			Owner = owner,
			BiomeLevel = biomeLvl,
			Active = false,
			Wave = 1,
			BaseHp = maxHp,
			BaseMaxHp = maxHp,
			Enemies = {},
			SpawnQueue = {},
			NextSpawnAt = 0,
			WaveClearDelayUntil = 0,
			TroopCooldowns = {},
			LastHudSyncAt = 0,
			PortalWaypointsWorld = {},
			PlatePositionsWorld = {},
		}
		plotStates[plotId] = st
	end
	st.Owner = owner
	st.BiomeLevel = biomeLvl
	st.BaseMaxHp = maxHp
	st.BaseHp = maxHp
	st.Wave = 1
	st.Active = false

	PlotBattleManager.BuildPlotBiome(plotId, biomeLvl)
	PlotBattleManager.RefreshTroopState(plotId)
end

function PlotBattleManager.UnbindPlot(plotId: number)
	local st = plotStates[plotId]
	if not st then return end
	clearPlotEnemies(st)
	st.Owner = nil
	st.Active = false
	st.Wave = 1
	PlotBattleManager.BuildPlotBiome(plotId, 1)
end

function PlotBattleManager.OnBossLevelUpgraded(plotId: number, newBossLevel: number)
	local st = plotStates[plotId]
	if not st then return end
	clearPlotEnemies(st)
	st.BiomeLevel = newBossLevel
	st.Wave = 1
	st.BaseHp = st.BaseMaxHp
	PlotBattleManager.BuildPlotBiome(plotId, newBossLevel)
	if st.Active then
		enqueueWave(st, 1)
	else
		pushBattleHud(st, true)
	end
end

function PlotBattleManager.OnBaseHpUpgraded(plotId: number, newBaseHpLevel: number)
	local st = plotStates[plotId]
	if not st then return end
	local newMax = Constants.GetBaseMaxHp(newBaseHpLevel)
	local diff = math.max(0, newMax - st.BaseMaxHp)
	st.BaseMaxHp = newMax
	st.BaseHp = math.min(newMax, st.BaseHp + diff)
	pushBattleHud(st, true)
end

function PlotBattleManager.RefreshTroopState(plotId: number)
	local st = plotStates[plotId]
	if not st or not st.Owner or not st.Owner.Parent then return end
	local profile = DataManager.Get(st.Owner)
	local troopCount = #(profile.PlacedUnits or {})

	if troopCount == 0 then
		if st.Active or #st.Enemies > 0 then
			clearPlotEnemies(st)
			st.Active = false
			st.Wave = 1
			st.BaseHp = st.BaseMaxHp
		end
		pushBattleHud(st, true)
	elseif not st.Active then
		st.Active = true
		st.BaseHp = st.BaseMaxHp
		enqueueWave(st, 1)
	end
end

-- Slot 1 Weapon (Fist / Sword): Modest manual melee damage to nearest enemy in front of player!
function PlotBattleManager.HandlePlayerMelee(player: Player, plotId: number)
	local st = plotStates[plotId]
	if not st or not st.Active or #st.Enemies == 0 then return end
	local char = player.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then return end

	local profile = DataManager.Get(player)
	local lBuffs = Leaders.GetActiveProfileBuffs(profile)
	local wDef = Constants.WEAPONS[profile.WeaponId or Constants.STARTER_WEAPON] or Constants.WEAPONS.Fist
	-- Modest weapon damage (scales with exponential Damage Board + Leader Damage Buff!)
	local dmg = math.max(5, math.floor(wDef.Damage * Constants.GetDamageMultiplier(profile.DamageLevel or 1) * 0.55 * lBuffs.DamageMult))

	local bestIdx: number? = nil
	local bestDist = 16.0
	for i, e in ipairs(st.Enemies) do
		local d = (e.Root.Position - hrp.Position).Magnitude
		if d < bestDist then
			bestDist = d
			bestIdx = i
		end
	end
	if bestIdx then
		damageEnemy(st, bestIdx, dmg, nil, nil, os.clock())
	end
end

function PlotBattleManager.Start(callbacks: {
	AddPendingCoins: (plotId: number, amount: number, dropPos: Vector3?, isBoss: boolean?) -> (),
	SyncPlayer: (player: Player) -> (),
	SavePlayer: (player: Player) -> (),
	OnQuestStat: ((player: Player, statKey: string, delta: number) -> ())?,
})
	onAddPendingCoins = callbacks.AddPendingCoins
	onSyncPlayer = callbacks.SyncPlayer
	onSavePlayer = callbacks.SavePlayer
	onQuestStat = callbacks.OnQuestStat

	ensurePortalTemplate()

	-- Initialize default Biome 1 (4 bright-green plates) on all 6 plots cleanly at server boot!
	for pid = 1, 6 do
		if not plotStates[pid] then
			plotStates[pid] = {
				PlotId = pid,
				Owner = nil,
				BiomeLevel = 1,
				Active = false,
				Wave = 1,
				BaseHp = Constants.BASE_STARTING_HP,
				BaseMaxHp = Constants.BASE_STARTING_HP,
				Enemies = {},
				SpawnQueue = {},
				NextSpawnAt = 0,
				WaveClearDelayUntil = 0,
				TroopCooldowns = {},
				LastHudSyncAt = 0,
				PortalWaypointsWorld = {},
				PlatePositionsWorld = {},
			}
		end
		PlotBattleManager.BuildPlotBiome(pid, 1)
		updateCastleHpSign(pid, Constants.BASE_STARTING_HP, Constants.BASE_STARTING_HP)
		updateArenaWaveSign(pid, 1, 0, false)
	end

	-- Main 20Hz Battle Tick Loop across all 6 plots!
	task.spawn(function()
		local lastTick = os.clock()
		while true do
			task.wait(0.05)
			local now = os.clock()
			local dt = math.clamp(now - lastTick, 0.01, 0.12)
			lastTick = now

			for pid, st in pairs(plotStates) do
				local owner = st.Owner
				if not st.Active or not owner or not owner.Parent then
					continue
				end

				local profile = DataManager.Get(owner)
				if #(profile.PlacedUnits or {}) == 0 then
					PlotBattleManager.RefreshTroopState(pid)
					continue
				end

				local lBuffs = Leaders.GetActiveProfileBuffs(profile)
				local speedMult = Constants.GetGameSpeedMultiplier(profile.GameSpeedLevel or 1, profile.Has2xSpeedPass)
				local atkSpeedMult = speedMult * lBuffs.AttackSpeedMult
				local dmgMult = Constants.GetDamageMultiplier(profile.DamageLevel or 1) * lBuffs.DamageMult
				local baseCastleHit = Constants.GetBiomeMinionCastleDamage(st.BiomeLevel)

				-- 1. Spawn queued enemies in grouped bursts with breather gaps!
				if #st.SpawnQueue > 0 and now >= st.NextSpawnAt then
					local delayAfter = spawnOneQueuedEnemy(st)
					st.NextSpawnAt = now + (delayAfter / speedMult)
				end

				-- 2. Move active enemies along their portal polyline toward BaseCastle
				local defeated = false
				for i = #st.Enemies, 1, -1 do
					local e = st.Enemies[i]
					local curSlow = if now < e.SlowUntil then e.SlowFactor else 0
					local moveDist = e.Speed * (1 - curSlow) * speedMult * dt
					local targetWp = e.WaypointsWorld[e.WpIndex]
					if targetWp then
						local curPos = Vector3.new(e.Root.Position.X, targetWp.Y, e.Root.Position.Z)
						local toWp = targetWp - curPos
						local dist = toWp.Magnitude
						if dist <= moveDist then
							curPos = targetWp
							e.WpIndex += 1
						else
							curPos += (toWp / dist) * moveDist
						end
						e.Progress += moveDist

						local nextWp = e.WaypointsWorld[e.WpIndex]
						if not nextWp then
							-- Enemy reached BaseCastle! (Damage scales cleanly with Biome & Archetype so BaseHP matters!)
							if e.IsBoss then
								st.BaseHp = 0
							else
								local hit = math.max(1, math.floor(baseCastleHit * (e.CastleDmgMult or 1.0) + 0.5))
								st.BaseHp = math.max(0, st.BaseHp - hit)
							end
							if e.Model.Parent then e.Model:Destroy() end
							table.remove(st.Enemies, i)
							pushBattleHud(st, true)
							if st.BaseHp <= 0 then
								defeated = true
								break
							end
						else
							local lookTarget = Vector3.new(nextWp.X, curPos.Y, nextWp.Z)
							local bob = math.abs(math.sin(now * 8 * speedMult + e.BobPhase)) * 0.35
							local cf = if (lookTarget - curPos).Magnitude > 0.05
								then CFrame.lookAt(curPos + Vector3.new(0, e.HalfHeight + bob, 0), lookTarget + Vector3.new(0, e.HalfHeight + bob, 0))
								else CFrame.new(curPos + Vector3.new(0, e.HalfHeight + bob, 0))
							-- Juicy enemy hit-shudder when struck!
							if now < e.HitShakeUntil then
								local rem = math.clamp((e.HitShakeUntil - now) / 0.16, 0, 1)
								local jolt = math.sin(now * 95) * 0.42 * rem
								cf = cf * CFrame.new(jolt, 0, -0.18 * rem) * CFrame.Angles(0, 0, math.rad(jolt * 18))
							end
							e.Model:PivotTo(cf)
						end
					end
				end

				if defeated then
					clearPlotEnemies(st)
					st.BaseHp = st.BaseMaxHp
					ToastMessage:FireClient(owner, "BASE DEFEATED! Restarting Wave 1")
					enqueueWave(st, 1)
					continue
				end

				-- 3. Troop Attack AI (face target + shoot within Range + splash + slow!)
				local pf = getPlotFolder(pid)
				local placedFolder = if pf then pf:FindFirstChild("PlacedUnits") else nil
				if placedFolder and #st.Enemies > 0 then
					for _, entry in ipairs(profile.PlacedUnits) do
						local mdl = placedFolder:FindFirstChild(entry.Id)
						if not mdl or not mdl:IsA("Model") then continue end

						local baseStats = Units.GetStatsAtLevel(entry.UnitId, entry.Level or 1)
						local stats = Traits.ApplyToStats(baseStats, entry.TraitId)
						local def = Units.ById[entry.UnitId] or Units.List[1]
						local unitPos = mdl:GetPivot().Position

						-- Find furthest-along enemy within Range
						local bestIdx: number? = nil
						local bestProg = -1
						for eIdx, e in ipairs(st.Enemies) do
							local dXZ = Vector2.new(e.Root.Position.X - unitPos.X, e.Root.Position.Z - unitPos.Z).Magnitude
							if dXZ <= stats.Range and e.Progress > bestProg then
								bestProg = e.Progress
								bestIdx = eIdx
							end
						end

						if bestIdx then
							local target = st.Enemies[bestIdx]
							-- Smoothly face target on XZ plane
							local flatTarget = Vector3.new(target.Root.Position.X, unitPos.Y, target.Root.Position.Z)
							if (flatTarget - unitPos).Magnitude > 0.2 then
								mdl:PivotTo(CFrame.lookAt(unitPos, flatTarget))
							end

							local nextShot = st.TroopCooldowns[entry.Id] or 0
							if now >= nextShot then
								st.TroopCooldowns[entry.Id] = now + (stats.Cooldown / atkSpeedMult)
								local animType = HeroModels.GetAttackAnimType(entry.UnitId)
								local coneDeg = HeroModels.GetAttackConeDeg(entry.UnitId)
								local baseDealt = math.max(1, math.floor(stats.Damage * dmgMult))
								local targetPos = target.Root.Position

								-- Hero Class Attack Variety & Passives:
								--  * Swing (Knight / Tank):     52° Cone AoE + +35% Boss/Mini-Boss/Elite Damage!
								--  * Cast  (Wizard / Witch):    84° Wide Cone AoE + longer range!
								--  * Shoot (Archer / Crossbow): Pure Single-Target + 22% Crit (2.0x Damage)!
								local critMult = if (animType == "Shoot" and math.random() < 0.22) then 2.0 else 1.0
								local function computeFinalHit(victim: EnemyObj): number
									local bossBonus = if (animType == "Swing" and (victim.IsBoss or victim.IsMiniBoss or victim.Archetype == "Elite")) then 1.35 else 1.0
									return math.max(1, math.floor(baseDealt * critMult * bossBonus + 0.5))
								end

								local fxSplash = if coneDeg > 0 then math.max(stats.SplashRadius, if animType == "Cast" then 10 else 6) else 0
								ProjectileFx:FireAllClients(
									unitPos + Vector3.new(0, 2.3, 0),
									targetPos,
									def.AccentColor,
									fxSplash,
									mdl,
									animType
								)

								if coneDeg > 0 then
									-- Real Cone AoE: hits EVERY enemy inside stats.Range & within ±(coneDeg/2) of facing direction!
									local aimVec = Vector2.new(targetPos.X - unitPos.X, targetPos.Z - unitPos.Z)
									local aimDir = if aimVec.Magnitude > 0.01 then aimVec.Unit else Vector2.new(0, 1)
									local cosHalf = math.cos(math.rad(coneDeg * 0.5))

									for eIdx = #st.Enemies, 1, -1 do
										local cand = st.Enemies[eIdx]
										if eIdx == bestIdx then
											damageEnemy(st, eIdx, computeFinalHit(cand), stats.SlowFactor, stats.SlowDuration, now)
										else
											local delta = Vector2.new(cand.Root.Position.X - unitPos.X, cand.Root.Position.Z - unitPos.Z)
											local dist = delta.Magnitude
											if dist <= stats.Range then
												if dist < 4.0 or aimDir:Dot(delta / dist) >= cosHalf then
													damageEnemy(st, eIdx, computeFinalHit(cand), stats.SlowFactor, stats.SlowDuration, now)
												end
											end
										end
									end
								else
									-- Archer & Crossbow: crisp Single-Target hit!
									damageEnemy(st, bestIdx, computeFinalHit(target), stats.SlowFactor, stats.SlowDuration, now)
								end
							end
						end
					end
				end

				-- 4. Wave progression (Wave 1 -> 9 -> 10 Boss -> Loop back to Wave 1!)
				if #st.SpawnQueue == 0 and #st.Enemies == 0 then
					if st.WaveClearDelayUntil == 0 then
						st.WaveClearDelayUntil = now + (1.4 / speedMult)
					elseif now >= st.WaveClearDelayUntil then
						st.WaveClearDelayUntil = 0
						if onQuestStat and owner and owner.Parent then
							onQuestStat(owner, "Waves", 1)
						end
						local nextWave = if st.Wave >= 10 then 1 else (st.Wave + 1)
						enqueueWave(st, nextWave)
					end
				else
					st.WaveClearDelayUntil = 0
				end

				pushBattleHud(st, false)
			end
		end
	end)
end

return PlotBattleManager
