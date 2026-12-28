--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

local EVENT_NAMES = {
	"StateSync",        -- Server -> Client: player profile + stage match state
	"GachaResult",      -- Server -> Client: rolled units animation payload
	"ToastMessage",     -- Server -> Client: crisp notification toast
	"ProjectileFx",     -- Server -> Client: tower attack projectile/splash VFX
	"DamagePopup",      -- Server -> Client: floating damage number
	"PlotRollFx",       -- Server -> Client: 3D lever pull + silhouette roulette + 6-slot hero reveal on plot
	"RequestAction",    -- Client -> Server: all gameplay actions (RollGacha, ToggleParty, EnterStage, LeaveStage, StartWave, SummonOnPad, UpgradeTower, SellTower, ToggleSpeed, ToggleAutoWave)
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
