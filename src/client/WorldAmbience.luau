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

type WindEntry = {
	Part: BasePart,
	BaseCF: CFrame,
	BasePos: Vector3,
	HalfH: number,
	Amp: number,
	Phase: number,
	IsVine: boolean,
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
	local windItems: { WindEntry } = {}
	local seen: { [Instance]: boolean } = {}

	-- Register SeaOfClouds scrolling parallax textures, drifting 3D voxel clouds & wind-swaying tree leaves/vines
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
		elseif inst:IsA("BasePart") then
			local isLeaf = inst:GetAttribute("WindLeaf") == true
			local isVine = inst:GetAttribute("WindVine") == true
			if isLeaf or isVine then
				seen[inst] = true
				local ampAttr = inst:GetAttribute("WindAmp")
				local amp = if type(ampAttr) == "number" then ampAttr else 1.0
				local pos = inst.Position
				-- Spatial hash phase so neighboring leaves move cohesively with organic offset
				local phase = (pos.X * 0.13 + pos.Y * 0.09 + pos.Z * 0.17) % (math.pi * 2)
				table.insert(windItems, {
					Part = inst,
					BaseCF = inst.CFrame,
					BasePos = pos,
					HalfH = inst.Size.Y * 0.5,
					Amp = amp,
					Phase = phase,
					IsVine = isVine,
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
	moteHost.CanTouch = false
	moteHost.CastShadow = false
	moteHost.Transparency = 1
	moteHost.Size = Vector3.new(220, 26, 220)
	moteHost.Position = Vector3.new(0, 56, 10)
	moteHost.Parent = Lobby

	local motes = Instance.new("ParticleEmitter")
	motes.Color = ColorSequence.new(Color3.fromRGB(255, 245, 168), Color3.fromRGB(160, 238, 255))
	motes.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.4, 0.62), NumberSequenceKeypoint.new(1, 0) })
	motes.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.25), NumberSequenceKeypoint.new(1, 1) })
	motes.Lifetime = NumberRange.new(4, 7)
	motes.Rate = 12
	motes.Speed = NumberRange.new(1.0, 2.6)
	motes.SpreadAngle = Vector2.new(180, 180)
	motes.LightEmission = 0.85
	motes.Parent = moteHost

	-- Camera-Occlusion Semi-Transparency for Giant Sacred Tree Canopy Leaves!
	local fadedLeaves: { [BasePart]: boolean } = {}
	local camFadeAccum = 0
	local windAccum = 0
	local ambientAccum = 0
	local localPlayer = Players.LocalPlayer

	local WIND_RADIUS_SQ = 150 * 150 -- Smooth nearby breeze without moving 4,700 distant leaves!
	local AMBIENT_RADIUS_SQ = 220 * 220
	local MAX_WIND_MOVES_PER_TICK = 240

	local startTime = os.clock()
	local moveParts: { BasePart } = {}
	local moveCFrames: { CFrame } = {}
	RunService.RenderStepped:Connect(function(dt: number)
		local t = os.clock() - startTime
		local cam = Workspace.CurrentCamera
		local camPos = if cam then cam.CFrame.Position else Vector3.zero

		-- 30Hz distance-culled rolling breeze for nearby WindLeaf & WindVine foliage (zero shadow invalidation!)
		windAccum += dt
		if cam and #windItems > 0 and windAccum >= 0.033 then
			windAccum = 0
			table.clear(moveParts)
			table.clear(moveCFrames)
			local n = 0
			for _, w in ipairs(windItems) do
				local part = w.Part
				if part.Parent then
					local bp = w.BasePos
					local dxCam = bp.X - camPos.X
					local dyCam = bp.Y - camPos.Y
					local dzCam = bp.Z - camPos.Z
					if (dxCam * dxCam + dyCam * dyCam + dzCam * dzCam) <= WIND_RADIUS_SQ then
						local gust = 0.72 + 0.36 * math.sin(t * 0.45 + bp.X * 0.012)
						local wave = math.sin(t * 1.75 + bp.X * 0.042 + bp.Z * 0.036 + w.Phase * 0.35)
						local flutter = math.sin(t * 3.3 + w.Phase) * 0.28
						n += 1
						moveParts[n] = part
						if w.IsVine then
							local topPivot = w.BaseCF * CFrame.new(0, w.HalfH, 0)
							local rz = math.rad((wave * 4.8 + flutter * 1.8) * w.Amp * gust)
							local rx = math.rad((wave * 2.2 - flutter * 1.4) * w.Amp * gust)
							moveCFrames[n] = topPivot * CFrame.Angles(rx, 0, rz) * CFrame.new(0, -w.HalfH, 0)
						else
							local amp = w.Amp * gust
							local ox = (wave + flutter) * 0.34 * amp
							local oz = (wave * 0.58 - flutter * 0.45) * 0.26 * amp
							local oy = math.sin(t * 2.1 + w.Phase) * 0.09 * amp
							local rx = math.rad((wave * 1.4 + flutter) * amp)
							local rz = math.rad((-wave * 1.8 + flutter * 0.75) * amp)
							moveCFrames[n] = w.BaseCF * CFrame.new(ox, oy, oz) * CFrame.Angles(rx, 0, rz)
						end
						if n >= MAX_WIND_MOVES_PER_TICK then
							break
						end
					end
				end
			end
			if n > 0 then
				Workspace:BulkMoveTo(moveParts, moveCFrames, Enum.BulkMoveMode.FireCFrameChanged)
			end
		end

		-- Smoothly fade any SacredLeaf blocking the player's camera view (only when near Sacred Tree!)
		camFadeAccum += dt
		if camFadeAccum >= 0.12 then
			camFadeAccum = 0
			local char = localPlayer.Character
			local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
			local currentlyBlocking: { [BasePart]: boolean } = {}

			if cam and hrp and hrp:IsA("BasePart") then
				-- SacredWorldTree sits near origin (0, 40, 0); skip expensive obscuring raycast when on outer plots!
				local hp = hrp.Position
				if (hp.X * hp.X + hp.Z * hp.Z) <= 13225 then -- 115 studs radius
					local plaza = Lobby:FindFirstChild("CentralPlaza")
					local sacred = if plaza then plaza:FindFirstChild("SacredWorldTree") else nil
					local leavesFolder = if sacred then sacred:FindFirstChild("CanopyLeaves") else nil
					if leavesFolder then
						local castList = { hp, hp + Vector3.new(0, 3, 0) }
						local hitParts = cam:GetPartsObscuringTarget(castList, { char })
						for _, hitPart in ipairs(hitParts) do
							if hitPart:IsA("BasePart") and hitPart:IsDescendantOf(leavesFolder) then
								currentlyBlocking[hitPart] = true
							end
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

		-- Distance-culled ambient bob / spin / glow pulse at 30Hz (batched BulkMoveTo for spinParts!)
		ambientAccum += dt
		if ambientAccum >= 0.033 then
			ambientAccum = 0
			for _, item in ipairs(bobItems) do
				if item.Model.Parent then
					local d = item.BasePivot.Position - camPos
					if d.X * d.X + d.Y * d.Y + d.Z * d.Z <= AMBIENT_RADIUS_SQ then
						local dy = math.sin(t * item.Speed + item.Phase) * item.Amp
						if item.Spin then
							item.Model:PivotTo(item.BasePivot * CFrame.new(0, dy, 0) * CFrame.Angles(0, t * 0.65, 0))
						else
							item.Model:PivotTo(item.BasePivot + Vector3.new(0, dy, 0))
						end
					end
				end
			end
			if #spinParts > 0 then
				table.clear(moveParts)
				table.clear(moveCFrames)
				local sn = 0
				for _, sp in ipairs(spinParts) do
					if sp.Part.Parent then
						local bp = sp.BaseCF.Position
						local dx, dy2, dz = bp.X - camPos.X, bp.Y - camPos.Y, bp.Z - camPos.Z
						if dx * dx + dy2 * dy2 + dz * dz <= AMBIENT_RADIUS_SQ then
							local dy = math.sin(t * 2.0 + sp.Phase) * 0.75
							sn += 1
							moveParts[sn] = sp.Part
							moveCFrames[sn] = sp.BaseCF * CFrame.new(0, dy, 0) * CFrame.Angles(0, t * 1.1, 0)
						end
					end
				end
				if sn > 0 then
					Workspace:BulkMoveTo(moveParts, moveCFrames, Enum.BulkMoveMode.FireCFrameChanged)
				end
			end
			for _, pl in ipairs(pulseParts) do
				if pl.Part.Parent then
					local bp = pl.Part.Position
					local dx, dy2, dz = bp.X - camPos.X, bp.Y - camPos.Y, bp.Z - camPos.Z
					if dx * dx + dy2 * dy2 + dz * dz <= AMBIENT_RADIUS_SQ then
						pl.Part.Transparency = math.clamp(pl.BaseTransp + math.sin(t * 2.8 + pl.Phase) * 0.14, 0.02, 0.7)
					end
				end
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
