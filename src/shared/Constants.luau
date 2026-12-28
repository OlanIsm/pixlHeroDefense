--!strict

local Constants = {
	GAME_NAME = "Pixel Heroes Defense",
	VERSION = "1.0.0",

	-- Lobby & Gacha Economy
	STARTING_GEMS = 300,
	STARTING_LOBBY_COINS = 500,
	GACHA_SINGLE_COST = 100,
	GACHA_MULTI_COST = 450,
	GACHA_MULTI_COUNT = 5,
	MAX_PARTY_SIZE = 6,
	STARTER_UNITS = { "archer", "knight", "frost_mage" },

	-- Stage TD Economy
	STARTING_COINS = 150,
	BASE_SUMMON_COST = 50,
	SUMMON_COST_INCREMENT = 15,
	BASE_MAX_HP = 20,
	SELL_REFUND_RATIO = 0.65,
	MAX_TOWER_LEVEL = 4,

	-- Stage Rewards (Gems)
	GEMS_PER_WAVE_CLEARED = 15,
	VICTORY_BONUS_GEMS = 120,
}

return Constants
