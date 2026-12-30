--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local DataManager = require(script.Parent:WaitForChild("DataManager"))

local StageManager = {}

local StateSync = Remotes.Get("StateSync")

function StageManager.BuildClientState(player: Player)
	local profile = DataManager.Get(player)
	DataManager.RefreshRewardWindows(profile)
	local offline = DataManager.GetPendingOfflineEarnings(player)
	return {
		InStage = false,
		ServerUnixTime = os.time(),
		OfflineEarnings = if offline then {
			Coins = offline.Coins,
			ElapsedSeconds = offline.ElapsedSeconds,
		} else nil,
		Profile = {
			Gems = profile.Gems,
			Coins = profile.Coins,
			BossHearts = profile.BossHearts or 0,
			TraitCrystals = profile.TraitCrystals or 0,
			Wins = profile.Wins,
			WeaponId = profile.WeaponId or Constants.STARTER_WEAPON,
			OwnedWeapons = profile.OwnedWeapons or { [Constants.STARTER_WEAPON] = true },
			BossLevel = profile.BossLevel or 1,
			GameSpeedLevel = profile.GameSpeedLevel or 1,
			LuckLevel = profile.LuckLevel or 1,
			RollSlotsLevel = profile.RollSlotsLevel or 1,
			DamageLevel = profile.DamageLevel or 1,
			CoinLevel = profile.CoinLevel or 1,
			BaseHpLevel = profile.BaseHpLevel or 1,
			OwnedUnits = profile.OwnedUnits,
			UnitLevels = profile.UnitLevels or {},
			DiscoveredUnits = profile.DiscoveredUnits or {},
			InventoryUnits = profile.InventoryUnits or {},
			HotbarIds = profile.HotbarIds or {},
			Party = profile.Party,
			PlacedUnits = profile.PlacedUnits or {},
			TutorialCompleted = profile.TutorialCompleted == true,
			-- Rewards Center live state
			LoginStreakDay = profile.LoginStreakDay or 0,
			LastLoginClaimUtcDay = profile.LastLoginClaimUtcDay or 0,
			PlaytimeUtcDay = profile.PlaytimeUtcDay or 0,
			PlaytimeSeconds = profile.PlaytimeSeconds or 0,
			ClaimedPlaytime = profile.ClaimedPlaytime or {},
			DailyQuestUtcDay = profile.DailyQuestUtcDay or 0,
			DailyProgress = profile.DailyProgress or {},
			ClaimedDailyQuests = profile.ClaimedDailyQuests or {},
			WeeklyQuestUtcWeek = profile.WeeklyQuestUtcWeek or 0,
			WeeklyProgress = profile.WeeklyProgress or {},
			ClaimedWeeklyQuests = profile.ClaimedWeeklyQuests or {},
			-- Leaders (Podium Showcase & Global Buffs)
			OwnedLeaders = profile.OwnedLeaders or {},
			EquippedLeaderId = profile.EquippedLeaderId,
		},
		Match = {
			Active = false,
			Coins = 0,
			BaseHP = Constants.BASE_MAX_HP,
			MaxBaseHP = Constants.BASE_MAX_HP,
			Wave = 0,
			TotalWaves = 10,
			WaveInProgress = false,
			SummonCost = Constants.BASE_SUMMON_COST,
			GameSpeed = 1,
			AutoWave = false,
			MatchResult = "None",
			EnemiesAlive = 0,
			Towers = {},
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

function StageManager.EnterStage(_player: Player) end
function StageManager.LeaveStage(_player: Player) end
function StageManager.ResetMatch() end
function StageManager.StartNextWave(_player: Player?) end
function StageManager.SummonOnPad(_player: Player, _padId: number) end
function StageManager.UpgradeTower(_player: Player, _padId: number) end
function StageManager.SellTower(_player: Player, _padId: number) end
function StageManager.ToggleSpeed(_player: Player) end
function StageManager.ToggleAutoWave(_player: Player) end

return StageManager
