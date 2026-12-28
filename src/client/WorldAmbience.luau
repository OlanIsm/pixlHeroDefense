--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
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

type SpinPartEntry = {
	Part: BasePart,
	BaseCF: CFrame,
	Phase: number,
}

type PulseEntry = {
	Part: BasePart,
	BaseTransp: number,
	Phase: number,
}

type ScrollTexEntry = {
	Tex: Texture,
	ScrollU: number,
	ScrollV: number,
}

type DriftCloudEntry = {
	Model: Model,
	BasePivot: CFrame,
	Speed: number,
	Phase: number,
}

local lobbyRef: Instance? = nil
local chestAnimRunning = false

-- Animates the 3D Giant Treasure Chest Lid on Summon Island springing open with a burst of sparkles!
function WorldAmbience.PlayChestOpenAnimation()
	if chestAnimRunning or not lobbyRef then return end
	local gachaShrine = lobbyRef:FindFirstChild("GachaShrine", true)
	if not gachaShrine then return end

	local lid = gachaShrine:FindFirstChild("AnimatedChestLid")
	local glowCore = gachaShrine:FindFirstChild("ChestTreasureGlow")
	local burst = if glowCore then glowCore:FindFirstChild("GachaBurst") else nil

	if burst and burst:IsA("ParticleEmitter") then
		burst:Emit(50)
	end

	if lid and lid:IsA("Model") and lid.PrimaryPart then
		chestAnimRunning = true
		local basePivot = lid:GetPivot()
		local hingePos = lid.PrimaryPart.Position
		-- Animate open by rotating around the hinge over 0.35s, hold, then smoothly close!
		task.spawn(function()
			local steps = 14
			for i = 1, steps do
				local a = math.sin((i / steps) * (math.pi / 2))
				local angle = math.rad(-34 * a)
				local rel = CFrame.new(hingePos) * CFrame.Angles(0, 0, angle) * CFrame.new(-hingePos)
				if lid.Parent then
					lid:PivotTo(rel * basePivot)
				end
				task.wait(0.022)
			end
			if burst and burst:IsA("ParticleEmitter") then
				burst:Emit(35)
			end
			task.wait(1.2)
			for i = steps, 0, -1 do
				local a = i / steps
				local angle = math.rad(-34 * a)
				local rel = CFrame.new(hingePos) * CFrame.Angles(0, 0, angle) * CFrame.new(-hingePos)
				if lid.Parent then
					lid:PivotTo(rel * basePivot)
				end
				task.wait(0.025)
			end
			if lid.Parent then
				lid:PivotTo(basePivot)
			end
			chestAnimRunning = false
		end)
	end
end

function WorldAmbience.Start()
	local World = Workspace:WaitForChild("World")
	local Lobby = World:WaitForChild("LobbyIsland")
	lobbyRef = Lobby

	local bobItems: { BobEntry } = {}
	local spinParts: { SpinPartEntry } = {}
	local pulseParts: { PulseEntry } = {}
	local scrollTexes: { ScrollTexEntry } = {}
	local driftClouds: { DriftCloudEntry } = {}
	local seen: { [Instance]: boolean } = {}

	-- Register SeaOfClouds scrolling parallax textures & drifting 3D voxel clouds
	local function registerWorldEnv(inst: Instance)
		if seen[inst] then return end
		if inst:IsA("Texture") then
			local su = inst:GetAttribute("ScrollU")
			local sv = inst:GetAttribute("ScrollV")
			if type(su) == "number" or type(sv) == "number" then
				seen[inst] = true
				table.insert(scrollTexes, {
					Tex = inst,
					ScrollU = if type(su) == "number" then su else 0,
					ScrollV = if type(sv) == "number" then sv else 0,
				})
			end
		elseif inst:IsA("Model") and inst:GetAttribute("DriftCloud") then
			seen[inst] = true
			table.insert(driftClouds, {
				Model = inst,
				BasePivot = inst:GetPivot(),
				Speed = 4.5 + math.random() * 3.5,
				Phase = math.random() * math.pi * 2,
			})
		end
	end

	for _, desc in ipairs(World:GetDescendants()) do
		registerWorldEnv(desc)
	end
	World.DescendantAdded:Connect(function(desc)
		task.defer(registerWorldEnv, desc)
	end)

	local function registerDesc(inst: Instance)
		if seen[inst] then return end
		if inst:IsA("Model") and inst:GetAttribute("AmbientBob") then
			seen[inst] = true
			local isStatue = string.find(inst.Name, "ShowcaseStatue") ~= nil
			table.insert(bobItems, {
				Model = inst,
				BasePivot = inst:GetPivot(),
				Phase = math.random() * math.pi * 2,
				Speed = if isStatue then 1.8 else 0.9 + math.random() * 0.4,
				Amp = if isStatue then 0.45 else 1.8 + math.random() * 0.8,
				Spin = isStatue,
			})
		elseif inst:IsA("BasePart") then
			if inst:GetAttribute("AmbientSpin") then
				seen[inst] = true
				table.insert(spinParts, {
					Part = inst,
					BaseCF = inst.CFrame,
					Phase = math.random() * math.pi * 2,
				})
			elseif inst:GetAttribute("PulseGlow") then
				seen[inst] = true
				table.insert(pulseParts, {
					Part = inst,
					BaseTransp = inst.Transparency,
					Phase = math.random() * math.pi * 2,
				})
			end
		end
	end

	for _, desc in ipairs(Lobby:GetDescendants()) do
		registerDesc(desc)
	end
	Lobby.DescendantAdded:Connect(function(desc)
		task.defer(registerDesc, desc)
	end)

	-- Gentle warm sky fireflies / golden light motes drifting across the Main Lobby valley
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

	-- Camera-Occlusion Semi-Transparency for Giant Sacred Tree Canopy Leaves!
	local fadedLeaves: { [BasePart]: boolean } = {}
	local camFadeAccum = 0
	local localPlayer = Players.LocalPlayer

	local startTime = os.clock()
	RunService.RenderStepped:Connect(function(dt: number)
		local t = os.clock() - startTime

		-- Smoothly fade any SacredLeaf blocking the player's camera view!
		camFadeAccum += dt
		if camFadeAccum >= 0.08 then
			camFadeAccum = 0
			local cam = Workspace.CurrentCamera
			local char = localPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			local currentlyBlocking: { [BasePart]: boolean } = {}

			if cam and hrp and hrp:IsA("BasePart") then
				local plaza = Lobby:FindFirstChild("CentralPlaza")
				local sacred = if plaza then plaza:FindFirstChild("SacredWorldTree") else nil
				local leavesFolder = if sacred then sacred:FindFirstChild("CanopyLeaves") else nil
				if leavesFolder then
					local castList = { hrp.Position, hrp.Position + Vector3.new(0, 3, 0) }
					local hitParts = cam:GetPartsObscuringTarget(castList, { char })
					for _, hp in ipairs(hitParts) do
						if hp:IsA("BasePart") and hp:IsDescendantOf(leavesFolder) then
							currentlyBlocking[hp] = true
						end
					end
				end
			end

			-- Fade IN occlusion (semi-transparent 0.72)
			for leaf in pairs(currentlyBlocking) do
				if not fadedLeaves[leaf] then
					fadedLeaves[leaf] = true
					TweenService:Create(leaf, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Transparency = 0.72,
					}):Play()
				end
			end
			-- Restore leaves no longer blocking the camera
			for leaf in pairs(fadedLeaves) do
				if not currentlyBlocking[leaf] then
					fadedLeaves[leaf] = nil
					if leaf.Parent then
						TweenService:Create(leaf, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Transparency = 0,
						}):Play()
					end
				end
			end
		end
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
		for _, sp in ipairs(spinParts) do
			if sp.Part.Parent then
				local dy = math.sin(t * 2.0 + sp.Phase) * 0.75
				sp.Part.CFrame = sp.BaseCF * CFrame.new(0, dy, 0) * CFrame.Angles(0, t * 1.1, 0)
			end
		end
		for _, pl in ipairs(pulseParts) do
			if pl.Part.Parent then
				pl.Part.Transparency = math.clamp(pl.BaseTransp + math.sin(t * 2.8 + pl.Phase) * 0.14, 0.02, 0.7)
			end
		end
		for _, st in ipairs(scrollTexes) do
			if st.Tex.Parent then
				st.Tex.OffsetStudsU = (st.Tex.OffsetStudsU + st.ScrollU * dt) % st.Tex.StudsPerTileU
				st.Tex.OffsetStudsV = (st.Tex.OffsetStudsV + st.ScrollV * dt) % st.Tex.StudsPerTileV
			end
		end
		for _, dc in ipairs(driftClouds) do
			if dc.Model.Parent then
				local offsetX = math.sin(t * 0.08 + dc.Phase) * 45
				local offsetY = math.sin(t * 0.4 + dc.Phase) * 3.0
				dc.Model:PivotTo(dc.BasePivot + Vector3.new(offsetX, offsetY, 0))
			end
		end
	end)
end

return WorldAmbience
