--!strict

local Constants = {
	GAME_NAME = "Pixel Heroes Defense",
	VERSION = "2.0.0",

	-- Lobby Economy
	STARTING_GEMS = 300,
	STARTING_LOBBY_COINS = 500,
	GACHA_SINGLE_COST = 100,
	GACHA_MULTI_COST = 450,
	GACHA_MULTI_COUNT = 5,
	MAX_PARTY_SIZE = 6,
	STARTER_UNITS = {} :: { string }, -- Start with empty 6-slot navbar; players roll for free & buy heroes!

	-- Plot TD Economy
	STARTING_COINS = 150,
	BASE_SUMMON_COST = 50,
	SUMMON_COST_INCREMENT = 15,
	BASE_MAX_HP = 20,
	SELL_REFUND_RATIO = 0.65,
	MAX_TOWER_LEVEL = 4,

	-- Rewards
	GEMS_PER_WAVE_CLEARED = 15,
	VICTORY_BONUS_GEMS = 120,

	-- Plot Upgrade Board (Luck & Coins Multipliers)
	UPGRADE_MAX_LEVEL = 15,

	-- On-Plot 6-Pedestal Lever Hero Roll Machine (FREE to pull; pay Coins to claim/buy individual rolled heroes!)
	PLOT_ROLL_COST = 0,
	PLOT_ROLL_SLOTS = 6,
}

local UPGRADE_COSTS = {
	100, 250, 600, 1500, 4000,
	10000, 25000, 60000, 150000, 200000,
	450000, 1000000, 2500000, 6000000,
}

function Constants.GetUpgradeCost(_kind: string, currentLevel: number): number
	local lvl = math.clamp(math.floor(currentLevel), 1, Constants.UPGRADE_MAX_LEVEL)
	if lvl >= Constants.UPGRADE_MAX_LEVEL then
		return 0
	end
	return UPGRADE_COSTS[lvl] or math.floor(100 * (2.5 ^ (lvl - 1)))
end

function Constants.FormatNumber(n: number): string
	if n >= 1000000 then
		local val = n / 1000000
		if val == math.floor(val) then
			return string.format("%dM", val)
		end
		return string.format("%.1fM", val)
	elseif n >= 1000 then
		local val = n / 1000
		if val == math.floor(val) then
			return string.format("%dK", val)
		end
		return string.format("%.1fK", val)
	end
	return tostring(math.floor(n))
end

return Constants
