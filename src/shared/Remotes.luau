--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

local EVENT_NAMES = {
	"StateSync",        -- Server -> Client: player profile + match state
	"GachaResult",      -- Server -> Client: legacy gacha animation payload
	"ToastMessage",     -- Server -> Client: crisp notification toast
	"ProjectileFx",     -- Server -> Client: tower attack projectile/splash VFX
	"DamagePopup",      -- Server -> Client: floating damage number
	"PlotRollFx",       -- Server -> Client: 3D lever pull + black silhouette roulette + 6-slot hero reveal on plot
	"PlotSlotClaimed",  -- Server -> Client: hero bought/claimed from a rolled pedestal
	"PlotCoinUpdate",   -- Server -> Client: pending coins stacked/claimed on plot CoinCollector platform
	"BossHeartDropFx",  -- Server -> Client: Boss Heart drop bursting from defeated Boss straight into HUD!
	"GemDropFx",        -- Server -> Client: Boss Gem drop bursting from defeated Boss straight into HUD!
	"OpenLeaderShop",   -- Server -> Client: open Leader Shop modal (from Lobby Merchant or Podium)
	"LeaderRollResult", -- Server -> Client: Leader Cart gacha opening reveal payload!
	"OpenAlchemy",      -- Server -> Client: open Alchemy Traits modal (from Enchanting Table!)
	"TraitRerollResult", -- Server -> Client: Alchemy Trait reroll result animation payload!
	"OpenWeaponShop",   -- Server -> Client: open Weapon Shop modal (from Lobby Blacksmith!)
	"OpenUnitSell",     -- Server -> Client: open Unit Sell Shop modal (from Lobby Sell Merchant!)
	"UnitSellFx",       -- Server -> Client: Gold burst celebration when selling heroes!
	"PlotUpgradeFx",    -- Server -> Client: 3D jumpy/shake upgrade board VFX + minimal borderless message
	"BattleStateUpdate", -- Server -> Client: live plot wave, biome, base HP, & boss HP HUD state
	"RequestAction",    -- Client -> Server: all gameplay actions
}

local folder: Folder

if RunService:IsServer() then
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing and existing:IsA("Folder") then
		folder = existing
	else
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
	end

	for _, name in ipairs(EVENT_NAMES) do
		if not folder:FindFirstChild(name) then
			local ev = Instance.new("RemoteEvent")
			ev.Name = name
			ev.Parent = folder
		end
	end
else
	folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

function Remotes.Get(name: string): RemoteEvent
	return folder:WaitForChild(name) :: RemoteEvent
end

return Remotes
