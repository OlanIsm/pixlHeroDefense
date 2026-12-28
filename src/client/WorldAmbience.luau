--!strict

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local WorldAmbience = {}

type BobEntry = {
	Model: Model,
	BasePivot: CFrame,
	Phase: number,
	Speed: number,
	Amp: number,
	Spin: boolean,
}

function WorldAmbience.Start()
	local World = Workspace:WaitForChild("World")
	local Lobby = World:WaitForChild("LobbyIsland")

	local bobItems: { BobEntry } = {}
	local seen: { [Model]: boolean } = {}

	local function registerModel(m: Model)
		if seen[m] then return end
		if m:GetAttribute("AmbientBob") then
			seen[m] = true
			local isStatue = string.find(m.Name, "ShowcaseStatue") ~= nil
			table.insert(bobItems, {
				Model = m,
				BasePivot = m:GetPivot(),
				Phase = math.random() * math.pi * 2,
				Speed = if isStatue then 1.8 else 0.9 + math.random() * 0.4,
				Amp = if isStatue then 0.45 else 1.8 + math.random() * 0.8,
				Spin = isStatue,
			})
		end
	end

	for _, desc in ipairs(Lobby:GetDescendants()) do
		if desc:IsA("Model") then
			registerModel(desc)
		end
	end

	Lobby.DescendantAdded:Connect(function(desc)
		if desc:IsA("Model") then
			task.defer(registerModel, desc)
		end
	end)

	-- Gentle warm sky fireflies / golden light motes drifting across the Lobby valley!
	local moteHost = Instance.new("Part")
	moteHost.Name = "SkyMotes"
	moteHost.Anchored = true
	moteHost.CanCollide = false
	moteHost.CanQuery = false
	moteHost.Transparency = 1
	moteHost.Size = Vector3.new(220, 26, 220)
	moteHost.Position = Vector3.new(0, 56, 10)
	moteHost.Parent = Lobby

	local motes = Instance.new("ParticleEmitter")
	motes.Color = ColorSequence.new(Color3.fromRGB(255, 245, 168), Color3.fromRGB(160, 238, 255))
	motes.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0.55), NumberSequenceKeypoint.new(1, 0) })
	motes.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.25), NumberSequenceKeypoint.new(1, 1) })
	motes.Lifetime = NumberRange.new(4, 7)
	motes.Rate = 18
	motes.Speed = NumberRange.new(1.0, 2.6)
	motes.SpreadAngle = Vector2.new(180, 180)
	motes.LightEmission = 0.85
	motes.Parent = moteHost

	local startTime = os.clock()
	RunService.RenderStepped:Connect(function()
		local t = os.clock() - startTime
		for _, item in ipairs(bobItems) do
			if item.Model.Parent then
				local dy = math.sin(t * item.Speed + item.Phase) * item.Amp
				if item.Spin then
					item.Model:PivotTo(item.BasePivot * CFrame.new(0, dy, 0) * CFrame.Angles(0, t * 0.65, 0))
				else
					item.Model:PivotTo(item.BasePivot + Vector3.new(0, dy, 0))
				end
			end
		end
	end)
end

return WorldAmbience
