--!strict

-- Shared configuration for the 4-Tab Rewards Center (Login Streak, Playtime Milestones, Daily Quests, Weekly Quests)
-- Single source of truth used by both Server (validation & granting) and Client (UI rendering & live timers).

export type RewardGrant = {
	Kind: "Coins" | "Gems" | "BossHearts" | "Unit",
	Amount: number?,
	UnitId: string?,
	UnitLevel: number?,
	Label: string,
	Icon: string?, -- Override icon; for "Unit" falls back to Units.ById[UnitId].Icon
}

export type LoginDayDef = {
	Day: number,
	Featured: boolean?,
	Reward: RewardGrant,
}

export type PlaytimeMilestoneDef = {
	Id: string,
	Order: number,
	Seconds: number,
	ShortTime: string,
	Featured: boolean?,
	Reward: RewardGrant,
}

export type QuestDef = {
	Id: string,
	Order: number,
	StatKey: "Rolls" | "Kills" | "Waves" | "Upgrades" | "Bosses" | "Recruits",
	Title: string,
	Goal: number,
	Reward: RewardGrant,
}

local ICON_COIN_STACK = "rbxassetid://15402844695"
local ICON_COIN_BAG   = "rbxassetid://15402852027"
local ICON_COIN_CHEST = "rbxassetid://15402855334"
local ICON_GEM_SMALL  = "rbxassetid://15402880202"
local ICON_GEM_PILE   = "rbxassetid://15402885986"
local ICON_GEM_BAG    = "rbxassetid://15402892798"
local ICON_GEM_CHEST  = "rbxassetid://15402896733"
local ICON_BOSS_HEART = "rbxassetid://109869490475403"

local RewardsConfig = {}

-- ============================================================
-- 1. 7-DAY LOGIN STREAK (Day 7 = Featured Tall Golden Unit Card!)
-- ============================================================
RewardsConfig.LoginDays = {
	{
		Day = 1,
		Reward = { Kind = "Coins", Amount = 500, Label = "+$500", Icon = ICON_COIN_STACK },
	},
	{
		Day = 2,
		Reward = { Kind = "Unit", UnitId = "swordbearer", UnitLevel = 2, Label = "Swordbearer" },
	},
	{
		Day = 3,
		Reward = { Kind = "Gems", Amount = 50, Label = "+50 Gems", Icon = ICON_GEM_PILE },
	},
	{
		Day = 4,
		Reward = { Kind = "Coins", Amount = 2500, Label = "+$2.5K", Icon = ICON_COIN_BAG },
	},
	{
		Day = 5,
		Reward = { Kind = "Gems", Amount = 125, Label = "+125 Gems", Icon = ICON_GEM_BAG },
	},
	{
		Day = 6,
		Reward = { Kind = "BossHearts", Amount = 5, Label = "+5 Hearts", Icon = ICON_BOSS_HEART },
	},
	{
		Day = 7,
		Featured = true,
		Reward = { Kind = "Unit", UnitId = "lionheart_knight", UnitLevel = 3, Label = "Lionheart Knight" },
	},
} :: { LoginDayDef }

-- ============================================================
-- 2. PLAYTIME BUILD-UP MILESTONES (5m -> 2h Grand Prize! 5x2 Grid)
-- ============================================================
RewardsConfig.PlaytimeMilestones = {
	{
		Id = "pt_5m",
		Order = 1,
		Seconds = 5 * 60,
		ShortTime = "5m",
		Reward = { Kind = "Coins", Amount = 400, Label = "+$400", Icon = ICON_COIN_STACK },
	},
	{
		Id = "pt_10m",
		Order = 2,
		Seconds = 10 * 60,
		ShortTime = "10m",
		Reward = { Kind = "Gems", Amount = 20, Label = "+20 Gems", Icon = ICON_GEM_SMALL },
	},
	{
		Id = "pt_15m",
		Order = 3,
		Seconds = 15 * 60,
		ShortTime = "15m",
		Reward = { Kind = "Unit", UnitId = "iron_duelist", UnitLevel = 2, Label = "Iron Duelist" },
	},
	{
		Id = "pt_20m",
		Order = 4,
		Seconds = 20 * 60,
		ShortTime = "20m",
		Reward = { Kind = "Coins", Amount = 1500, Label = "+$1.5K", Icon = ICON_COIN_BAG },
	},
	{
		Id = "pt_25m",
		Order = 5,
		Seconds = 25 * 60,
		ShortTime = "25m",
		Reward = { Kind = "Gems", Amount = 45, Label = "+45 Gems", Icon = ICON_GEM_PILE },
	},
	{
		Id = "pt_30m",
		Order = 6,
		Seconds = 30 * 60,
		ShortTime = "30m",
		Reward = { Kind = "Coins", Amount = 4000, Label = "+$4K", Icon = ICON_COIN_CHEST },
	},
	{
		Id = "pt_45m",
		Order = 7,
		Seconds = 45 * 60,
		ShortTime = "45m",
		Reward = { Kind = "BossHearts", Amount = 3, Label = "+3 Hearts", Icon = ICON_BOSS_HEART },
	},
	{
		Id = "pt_1h",
		Order = 8,
		Seconds = 60 * 60,
		ShortTime = "1h",
		Reward = { Kind = "Gems", Amount = 100, Label = "+100 Gems", Icon = ICON_GEM_BAG },
	},
	{
		Id = "pt_1h30m",
		Order = 9,
		Seconds = 90 * 60,
		ShortTime = "1h 30m",
		Reward = { Kind = "Coins", Amount = 15000, Label = "+$15K", Icon = ICON_COIN_CHEST },
	},
	{
		Id = "pt_2h",
		Order = 10,
		Seconds = 120 * 60,
		ShortTime = "2h",
		Featured = true,
		Reward = { Kind = "Unit", UnitId = "godslayer", UnitLevel = 3, Label = "Godslayer" },
	},
} :: { PlaytimeMilestoneDef }

-- ============================================================
-- 3. DAILY QUESTS (Resets every UTC Midnight)
-- ============================================================
RewardsConfig.DailyQuests = {
	{
		Id = "dq_rolls",
		Order = 1,
		StatKey = "Rolls",
		Title = "Pull the Hero Lever 5 times",
		Goal = 5,
		Reward = { Kind = "Coins", Amount = 750, Label = "+$750", Icon = ICON_COIN_STACK },
	},
	{
		Id = "dq_kills",
		Order = 2,
		StatKey = "Kills",
		Title = "Defeat 30 Enemies in Battle",
		Goal = 30,
		Reward = { Kind = "Gems", Amount = 35, Label = "+35 Gems", Icon = ICON_GEM_PILE },
	},
	{
		Id = "dq_waves",
		Order = 3,
		StatKey = "Waves",
		Title = "Clear 5 Battle Waves",
		Goal = 5,
		Reward = { Kind = "Coins", Amount = 1500, Label = "+$1.5K", Icon = ICON_COIN_BAG },
	},
	{
		Id = "dq_upgrades",
		Order = 4,
		StatKey = "Upgrades",
		Title = "Buy 3 Upgrades (Board or Hero)",
		Goal = 3,
		Reward = { Kind = "Gems", Amount = 60, Label = "+60 Gems", Icon = ICON_GEM_BAG },
	},
	{
		Id = "dq_boss",
		Order = 5,
		StatKey = "Bosses",
		Title = "Defeat 1 Wave 10 Boss",
		Goal = 1,
		Reward = { Kind = "BossHearts", Amount = 3, Label = "+3 Hearts", Icon = ICON_BOSS_HEART },
	},
} :: { QuestDef }

-- ============================================================
-- 4. WEEKLY QUESTS (Resets every UTC Monday 00:00)
-- ============================================================
RewardsConfig.WeeklyQuests = {
	{
		Id = "wq_rolls",
		Order = 1,
		StatKey = "Rolls",
		Title = "Pull the Hero Lever 40 times",
		Goal = 40,
		Reward = { Kind = "Coins", Amount = 10000, Label = "+$10K", Icon = ICON_COIN_BAG },
	},
	{
		Id = "wq_kills",
		Order = 2,
		StatKey = "Kills",
		Title = "Defeat 250 Enemies in Battle",
		Goal = 250,
		Reward = { Kind = "Gems", Amount = 150, Label = "+150 Gems", Icon = ICON_GEM_BAG },
	},
	{
		Id = "wq_waves",
		Order = 3,
		StatKey = "Waves",
		Title = "Clear 35 Battle Waves",
		Goal = 35,
		Reward = { Kind = "Coins", Amount = 25000, Label = "+$25K", Icon = ICON_COIN_CHEST },
	},
	{
		Id = "wq_bosses",
		Order = 4,
		StatKey = "Bosses",
		Title = "Defeat 5 Wave 10 Bosses",
		Goal = 5,
		Reward = { Kind = "BossHearts", Amount = 12, Label = "+12 Hearts", Icon = ICON_BOSS_HEART },
	},
	{
		Id = "wq_recruits",
		Order = 5,
		StatKey = "Recruits",
		Title = "Recruit 15 Heroes from Pedestals",
		Goal = 15,
		Reward = { Kind = "Gems", Amount = 300, Label = "+300 Gems", Icon = ICON_GEM_CHEST },
	},
} :: { QuestDef }

-- ============================================================
-- TIME HELPERS (Consistent UTC Day & UTC Week across Server + Client)
-- ============================================================
function RewardsConfig.GetUtcDay(unixSec: number?): number
	return math.floor((unixSec or os.time()) / 86400)
end

-- Monday 00:00 UTC aligned week index (Unix Epoch 1970-01-01 was Thursday -> +3 days offset)
function RewardsConfig.GetUtcWeek(unixSec: number?): number
	local day = RewardsConfig.GetUtcDay(unixSec)
	return math.floor((day + 3) / 7)
end

function RewardsConfig.GetSecondsUntilNextUtcDay(unixSec: number?): number
	local now = unixSec or os.time()
	return 86400 - (now % 86400)
end

function RewardsConfig.GetSecondsUntilNextUtcWeek(unixSec: number?): number
	local now = unixSec or os.time()
	local weekSec = 7 * 86400
	local offset = 3 * 86400
	return weekSec - ((now + offset) % weekSec)
end

function RewardsConfig.FormatCountdown(totalSec: number): string
	local s = math.max(0, math.floor(totalSec))
	if s >= 86400 then
		local d = math.floor(s / 86400)
		local h = math.floor((s % 86400) / 3600)
		local m = math.floor((s % 3600) / 60)
		return string.format("%dd %02d:%02d", d, h, m)
	end
	local h = math.floor(s / 3600)
	local m = math.floor((s % 3600) / 60)
	local sec = s % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, sec)
	end
	return string.format("%d:%02d", m, sec)
end

return RewardsConfig
