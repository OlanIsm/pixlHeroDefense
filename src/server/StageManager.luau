--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))
local Waves = require(Shared:WaitForChild("Waves"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))
local TowerVisuals = require(script.Parent:WaitForChild("TowerVisuals"))

type ActiveTower = {
	PadId: number,
	UnitId: string,
	Level: number,
	TotalSpent: number,
	Position: Vector3,
	CooldownRemaining: number,
	Model: Model,
}

type ActiveEnemy = {
	Id: number,
	EnemyId: string,
	HP: number,
	MaxHP: number,
	BaseSpeed: number,
	SlowFactor: number,
	SlowUntil: number,
	Reward: number,
	BaseDamage: number,
	WaypointIndex: number,
	Progress: number,
	Position: Vector3,
	Model: Model,
}

local StageManager = {}

local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")
local Stage1 = World:WaitForChild("Stage1")
local WaypointsFolder = Stage1:WaitForChild("Waypoints")
local PadsFolder = Stage1:WaitForChild("TowerPads")
local EnemiesFolder = Stage1:WaitForChild("Enemies")
local TowersFolder = Stage1:WaitForChild("Towers")

local StateSync = Remotes.Get("StateSync")
local ToastMessage = Remotes.Get("ToastMessage")
local ProjectileFx = Remotes.Get("ProjectileFx")
local DamagePopup = Remotes.Get("DamagePopup")

-- Preload sorted waypoints
local waypoints: { Vector3 } = {}
do
	local parts = WaypointsFolder:GetChildren()
	table.sort(parts, function(a, b)
		return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
	end)
	for _, p in ipairs(parts) do
		if p:IsA("BasePart") then
			table.insert(waypoints, p.Position)
		end
	end
end

-- Map padId -> top placement position
local padPositions: { [number]: Vector3 } = {}
for _, pad in ipairs(PadsFolder:GetChildren()) do
	local padId = pad:GetAttribute("PadId")
	if type(padId) == "number" and pad:IsA("Model") and pad.PrimaryPart then
		padPositions[padId] = pad.PrimaryPart.Position + Vector3.new(0, 0.8, 0)
	end
end

-- Active match state (shared single-stage server match for simplicity & co-op!)
local match = {
	Active = false,
	PlayersInStage = {} :: { [Player]: boolean },
	Coins = Constants.STARTING_COINS,
	BaseHP = Constants.BASE_MAX_HP,
	MaxBaseHP = Constants.BASE_MAX_HP,
	Wave = 0,
	TotalWaves = #Waves.List,
	WaveInProgress = false,
	SpawningDone = true,
	SummonCount = 0,
	GameSpeed = 1,
	AutoWave = false,
	MatchResult = "None" :: "None" | "Victory" | "Defeat",
	Towers = {} :: { [number]: ActiveTower },
	Enemies = {} :: { ActiveEnemy },
	NextEnemyId = 1,
	WaveToken = 0,
}

local function getSummonCost(): number
	return Constants.BASE_SUMMON_COST + match.SummonCount * Constants.SUMMON_COST_INCREMENT
end

function StageManager.BuildClientState(player: Player)
	local profile = DataManager.Get(player)
	local towersPayload = {}
	for padId, t in pairs(match.Towers) do
		towersPayload[tostring(padId)] = {
			PadId = t.PadId,
			UnitId = t.UnitId,
			Level = t.Level,
			TotalSpent = t.TotalSpent,
		}
	end
	return {
		InStage = match.PlayersInStage[player] == true,
		Profile = {
			Gems = profile.Gems,
			Coins = profile.Coins,
			Wins = profile.Wins,
			OwnedUnits = profile.OwnedUnits,
			Party = profile.Party,
		},
		Match = {
			Active = match.Active,
			Coins = match.Coins,
			BaseHP = match.BaseHP,
			MaxBaseHP = match.MaxBaseHP,
			Wave = match.Wave,
			TotalWaves = match.TotalWaves,
			WaveInProgress = match.WaveInProgress,
			SummonCost = getSummonCost(),
			GameSpeed = match.GameSpeed,
			AutoWave = match.AutoWave,
			MatchResult = match.MatchResult,
			EnemiesAlive = #match.Enemies,
			Towers = towersPayload,
		},
	}
end

function StageManager.SyncPlayer(player: Player)
	StateSync:FireClient(player, StageManager.BuildClientState(player))
end

function StageManager.SyncAll()
	for _, player in ipairs(Players:GetPlayers()) do
		StageManager.SyncPlayer(player)
	end
end

local function toastStage(text: string, color: Color3?)
	for p in pairs(match.PlayersInStage) do
		ToastMessage:FireClient(p, text, color or Color3.fromRGB(255, 255, 255))
	end
end

local function clearStageEntities()
	match.WaveToken += 1
	for _, t in pairs(match.Towers) do
		if t.Model then
			t.Model:Destroy()
		end
	end
	table.clear(match.Towers)

	for _, e in ipairs(match.Enemies) do
		if e.Model then
			e.Model:Destroy()
		end
	end
	table.clear(match.Enemies)
	EnemiesFolder:ClearAllChildren()
	TowersFolder:ClearAllChildren()
end

function StageManager.ResetMatch()
	clearStageEntities()
	match.Active = true
	match.Coins = Constants.STARTING_COINS
	match.BaseHP = Constants.BASE_MAX_HP
	match.MaxBaseHP = Constants.BASE_MAX_HP
	match.Wave = 0
	match.WaveInProgress = false
	match.SpawningDone = true
	match.SummonCount = 0
	match.GameSpeed = 1
	match.MatchResult = "None"
	StageManager.SyncAll()
end

local function teleportCharacter(player: Player, targetCFrame: CFrame)
	local char = player.Character
	if char then
		char:PivotTo(targetCFrame)
	end
end

function StageManager.EnterStage(player: Player)
	local anyInStage = next(match.PlayersInStage) ~= nil
	match.PlayersInStage[player] = true

	if not anyInStage or match.MatchResult ~= "None" then
		StageManager.ResetMatch()
	end

	local spawnPart = Stage1:FindFirstChild("PlayerSpawn")
	if spawnPart and spawnPart:IsA("BasePart") then
		teleportCharacter(player, spawnPart.CFrame + Vector3.new(0, 3.5, 0))
	end

	ToastMessage:FireClient(player, "Welcome to Emerald Sky Keep! Click a + pad to Summon!", Color3.fromRGB(112, 238, 132))
	StageManager.SyncAll()
end

function StageManager.LeaveStage(player: Player)
	match.PlayersInStage[player] = nil
	local returnPart = player.RespawnLocation or LobbyIsland:FindFirstChild("LobbyHubAnchor", true)
	if returnPart and returnPart:IsA("BasePart") then
		teleportCharacter(player, returnPart.CFrame + Vector3.new(0, 4, 0))
	end

	if next(match.PlayersInStage) == nil then
		clearStageEntities()
		match.Active = false
	end

	StageManager.SyncAll()
end

function StageManager.SummonOnPad(player: Player, padId: number)
	if not match.PlayersInStage[player] or match.MatchResult ~= "None" then
		return
	end
	if type(padId) ~= "number" or not padPositions[padId] then
		return
	end
	if match.Towers[padId] then
		ToastMessage:FireClient(player, "Pad already has a hero!", Color3.fromRGB(255, 180, 72))
		return
	end

	local cost = getSummonCost()
	if match.Coins < cost then
		ToastMessage:FireClient(player, string.format("Need %d Coins to summon!", cost), Color3.fromRGB(255, 96, 96))
		return
	end

	local profile = DataManager.Get(player)
	if #profile.Party == 0 then
		ToastMessage:FireClient(player, "Equip at least 1 hero in your Party!", Color3.fromRGB(255, 96, 96))
		return
	end

	-- Random hero from player's equipped party!
	local randomUnitId = profile.Party[math.random(1, #profile.Party)]
	local unitDef = Units.ById[randomUnitId]

	match.Coins -= cost
	match.SummonCount += 1

	local pos = padPositions[padId]
	local model = TowerVisuals.CreateTowerModel(randomUnitId, pos, 1, padId)
	model.Parent = TowersFolder

	match.Towers[padId] = {
		PadId = padId,
		UnitId = randomUnitId,
		Level = 1,
		TotalSpent = cost,
		Position = pos,
		CooldownRemaining = 0,
		Model = model,
	}

	ToastMessage:FireClient(
		player,
		string.format("Summoned %s (%s)!", unitDef.Name, unitDef.Rarity),
		Units.RarityColors[unitDef.Rarity]
	)
	StageManager.SyncAll()
end

function StageManager.UpgradeTower(player: Player, padId: number)
	if not match.PlayersInStage[player] or match.MatchResult ~= "None" then
		return
	end
	local tower = match.Towers[padId]
	if not tower then
		return
	end
	if tower.Level >= Constants.MAX_TOWER_LEVEL then
		ToastMessage:FireClient(player, "Tower is already MAX level!", Color3.fromRGB(255, 210, 72))
		return
	end

	local stats = Units.GetStatsAtLevel(tower.UnitId, tower.Level)
	if match.Coins < stats.UpgradeCost then
		ToastMessage:FireClient(player, string.format("Need %d Coins to upgrade!", stats.UpgradeCost), Color3.fromRGB(255, 96, 96))
		return
	end

	match.Coins -= stats.UpgradeCost
	tower.TotalSpent += stats.UpgradeCost
	tower.Level += 1
	TowerVisuals.UpdateTowerBadge(tower.Model, tower.UnitId, tower.Level)

	local def = Units.ById[tower.UnitId]
	ToastMessage:FireClient(player, string.format("Upgraded %s to Lv.%d!", def.Name, tower.Level), Color3.fromRGB(108, 240, 140))
	StageManager.SyncAll()
end

function StageManager.SellTower(player: Player, padId: number)
	if not match.PlayersInStage[player] or match.MatchResult ~= "None" then
		return
	end
	local tower = match.Towers[padId]
	if not tower then
		return
	end

	local refund = math.floor(tower.TotalSpent * Constants.SELL_REFUND_RATIO)
	match.Coins += refund
	tower.Model:Destroy()
	match.Towers[padId] = nil

	ToastMessage:FireClient(player, string.format("Sold hero for +%d Coins!", refund), Color3.fromRGB(255, 224, 96))
	StageManager.SyncAll()
end

function StageManager.ToggleSpeed(player: Player)
	if not match.PlayersInStage[player] then return end
	match.GameSpeed = if match.GameSpeed == 1 then 2 else 1
	StageManager.SyncAll()
end

function StageManager.ToggleAutoWave(player: Player)
	if not match.PlayersInStage[player] then return end
	match.AutoWave = not match.AutoWave
	StageManager.SyncAll()
end

local function spawnEnemy(enemyId: string)
	if #waypoints < 2 then return end
	local def = Waves.Enemies[enemyId]
	if not def then return end

	local startPos = waypoints[1]
	local model = TowerVisuals.CreateEnemyModel(enemyId, startPos)
	model.Parent = EnemiesFolder

	local hpScale = 1 + math.max(0, match.Wave - 1) * 0.14
	local maxHp = math.floor(def.HP * hpScale)

	local enemy: ActiveEnemy = {
		Id = match.NextEnemyId,
		EnemyId = enemyId,
		HP = maxHp,
		MaxHP = maxHp,
		BaseSpeed = def.Speed,
		SlowFactor = 0,
		SlowUntil = 0,
		Reward = def.Reward,
		BaseDamage = def.BaseDamage,
		WaypointIndex = 2,
		Progress = 0,
		Position = startPos,
		Model = model,
	}
	match.NextEnemyId += 1
	table.insert(match.Enemies, enemy)
end

local function awardStageGems(wavesCleared: number, isVictory: boolean)
	local gems = wavesCleared * Constants.GEMS_PER_WAVE_CLEARED + (if isVictory then Constants.VICTORY_BONUS_GEMS else 0)
	local lobbyCoins = wavesCleared * 50 + (if isVictory then 250 else 0)
	for p in pairs(match.PlayersInStage) do
		local profile = DataManager.Get(p)
		profile.Gems += gems
		profile.Coins += lobbyCoins
		if isVictory then
			profile.Wins += 1
		end
		DataManager.UpdateLeaderstats(p)
		DataManager.SavePlayer(p)
		ToastMessage:FireClient(
			p,
			string.format("%s +%d Gems earned!", if isVictory then "VICTORY!" else "Stage Ended!", gems),
			if isVictory then Color3.fromRGB(255, 215, 64) else Color3.fromRGB(255, 130, 130)
		)
	end
end

function StageManager.StartNextWave(player: Player?)
	if player and not match.PlayersInStage[player] then
		return
	end
	if match.WaveInProgress or match.MatchResult ~= "None" then
		return
	end
	if match.Wave >= match.TotalWaves then
		return
	end

	match.Wave += 1
	match.WaveInProgress = true
	match.SpawningDone = false
	local token = match.WaveToken
	local waveGroups = Waves.List[match.Wave]

	toastStage(string.format("Wave %d / %d incoming!", match.Wave, match.TotalWaves), Color3.fromRGB(255, 226, 98))
	StageManager.SyncAll()

	task.spawn(function()
		for _, group in ipairs(waveGroups) do
			for _ = 1, group.Count do
				if match.WaveToken ~= token or match.MatchResult ~= "None" then
					return
				end
				spawnEnemy(group.EnemyId)
				local elapsed = 0
				while elapsed < group.Interval do
					if match.WaveToken ~= token or match.MatchResult ~= "None" then
						return
					end
					elapsed += task.wait(0.05) * match.GameSpeed
				end
			end
		end
		if match.WaveToken == token then
			match.SpawningDone = true
		end
	end)
end

local function damageEnemy(enemy: ActiveEnemy, dmg: number, slowFactor: number, slowDuration: number, now: number)
	if enemy.HP <= 0 then return end
	enemy.HP -= dmg
	if slowFactor > 0 and slowDuration > 0 then
		enemy.SlowFactor = math.max(enemy.SlowFactor, slowFactor)
		enemy.SlowUntil = math.max(enemy.SlowUntil, now + slowDuration)
	end
	TowerVisuals.UpdateEnemyHP(enemy.Model, enemy.HP, enemy.MaxHP)

	for p in pairs(match.PlayersInStage) do
		DamagePopup:FireClient(p, enemy.Position + Vector3.new(0, 3.5, 0), dmg)
	end
end

-- Main Simulation Heartbeat
local syncAccum = 0
RunService.Heartbeat:Connect(function(rawDt: number)
	if not match.Active or match.MatchResult ~= "None" then
		return
	end

	local dt = math.min(rawDt, 0.1) * match.GameSpeed
	local now = os.clock()
	local stateChanged = false

	-- 1. Move Enemies
	for i = #match.Enemies, 1, -1 do
		local enemy = match.Enemies[i]
		if enemy.HP <= 0 then
			match.Coins += enemy.Reward
			enemy.Model:Destroy()
			table.remove(match.Enemies, i)
			stateChanged = true
			continue
		end

		local speed = enemy.BaseSpeed
		if now < enemy.SlowUntil then
			speed *= (1 - enemy.SlowFactor)
		else
			enemy.SlowFactor = 0
		end

		local targetWP = waypoints[enemy.WaypointIndex]
		if targetWP then
			local delta = targetWP - enemy.Position
			local dist = delta.Magnitude
			local step = speed * dt

			if step >= dist then
				enemy.Position = targetWP
				enemy.Progress += dist
				enemy.WaypointIndex += 1
			else
				local dir = delta / dist
				enemy.Position += dir * step
				enemy.Progress += step
			end

			local def = Waves.Enemies[enemy.EnemyId]
			local lookTarget = waypoints[math.min(enemy.WaypointIndex, #waypoints)]
			local basePos = enemy.Position + Vector3.new(0, def.Size.Y / 2, 0)
			if (lookTarget - enemy.Position).Magnitude > 0.05 then
				local lookFlat = Vector3.new(lookTarget.X, basePos.Y, lookTarget.Z)
				enemy.Model:PivotTo(CFrame.lookAt(basePos, lookFlat))
			else
				enemy.Model:PivotTo(CFrame.new(basePos))
			end
		end

		-- Reached Base Crystal!
		if enemy.WaypointIndex > #waypoints then
			match.BaseHP = math.max(0, match.BaseHP - enemy.BaseDamage)
			enemy.Model:Destroy()
			table.remove(match.Enemies, i)
			stateChanged = true

			if match.BaseHP <= 0 then
				match.MatchResult = "Defeat"
				match.WaveInProgress = false
				awardStageGems(math.max(0, match.Wave - 1), false)
				StageManager.SyncAll()
				return
			end
		end
	end

	-- 2. Tower Targeting & Attacks
	for _, tower in pairs(match.Towers) do
		tower.CooldownRemaining -= dt
		if tower.CooldownRemaining <= 0 and #match.Enemies > 0 then
			local stats = Units.GetStatsAtLevel(tower.UnitId, tower.Level)
			local bestTarget: ActiveEnemy? = nil
			local bestProgress = -1

			for _, enemy in ipairs(match.Enemies) do
				if enemy.HP > 0 then
					local flatDist = (Vector3.new(enemy.Position.X, 0, enemy.Position.Z) - Vector3.new(tower.Position.X, 0, tower.Position.Z)).Magnitude
					if flatDist <= stats.Range and enemy.Progress > bestProgress then
						bestProgress = enemy.Progress
						bestTarget = enemy
					end
				end
			end

			if bestTarget then
				tower.CooldownRemaining = stats.Cooldown
				local def = Units.ById[tower.UnitId]

				-- Rotate tower toward target
				local lookAt = Vector3.new(bestTarget.Position.X, tower.Position.Y + 0.25, bestTarget.Position.Z)
				if (lookAt - (tower.Position + Vector3.new(0, 0.25, 0))).Magnitude > 0.1 then
					tower.Model:PivotTo(CFrame.lookAt(tower.Position + Vector3.new(0, 0.25, 0), lookAt))
				end

				-- Broadcast projectile VFX
				for p in pairs(match.PlayersInStage) do
					ProjectileFx:FireClient(p, tower.Position + Vector3.new(0, 3.2, 0), bestTarget.Position + Vector3.new(0, 1.5, 0), def.AccentColor, stats.SplashRadius)
				end

				-- Apply single or AoE splash damage
				if stats.SplashRadius > 0 then
					for _, enemy in ipairs(match.Enemies) do
						if enemy.HP > 0 and (enemy.Position - bestTarget.Position).Magnitude <= stats.SplashRadius then
							damageEnemy(enemy, stats.Damage, stats.SlowFactor, stats.SlowDuration, now)
						end
					end
				else
					damageEnemy(bestTarget, stats.Damage, stats.SlowFactor, stats.SlowDuration, now)
				end
			end
		end
	end

	-- 3. Check Wave Clear
	if match.WaveInProgress and match.SpawningDone and #match.Enemies == 0 then
		match.WaveInProgress = false
		local waveBonus = 40 + match.Wave * 10
		match.Coins += waveBonus
		stateChanged = true

		if match.Wave >= match.TotalWaves then
			match.MatchResult = "Victory"
			awardStageGems(match.TotalWaves, true)
			StageManager.SyncAll()
			return
		else
			toastStage(string.format("Wave %d Cleared! +%d Coins", match.Wave, waveBonus), Color3.fromRGB(112, 240, 132))
			if match.AutoWave then
				task.delay(1.5, function()
					if match.Active and match.AutoWave and not match.WaveInProgress and match.MatchResult == "None" then
						StageManager.StartNextWave(nil)
					end
				end)
			end
		end
	end

	syncAccum += rawDt
	if stateChanged or syncAccum >= 0.4 then
		syncAccum = 0
		StageManager.SyncAll()
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if match.PlayersInStage[player] then
		match.PlayersInStage[player] = nil
		if next(match.PlayersInStage) == nil then
			clearStageEntities()
			match.Active = false
		end
	end
end)

return StageManager
