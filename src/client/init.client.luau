--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Units = require(Shared:WaitForChild("Units"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local FxController = require(script:WaitForChild("FxController"))
local UIBuilder = require(script:WaitForChild("UIBuilder"))
local SprintController = require(script:WaitForChild("SprintController"))
local WorldAmbience = require(script:WaitForChild("WorldAmbience"))
local SoundController = require(script:WaitForChild("SoundController"))
local PlotBoardController = require(script:WaitForChild("PlotBoardController"))
local PlotRollController = require(script:WaitForChild("PlotRollController"))

local RequestAction = Remotes.Get("RequestAction")
local StateSync = Remotes.Get("StateSync")
local GachaResult = Remotes.Get("GachaResult")
local ToastMessage = Remotes.Get("ToastMessage")
local ProjectileFx = Remotes.Get("ProjectileFx")
local DamagePopup = Remotes.Get("DamagePopup")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local World = Workspace:WaitForChild("World")
local LobbyIsland = World:WaitForChild("LobbyIsland")

local FALLBACK_STAGE_CAM = CFrame.lookAt(Vector3.new(2500, 114, 2554), Vector3.new(2500, 40, 2502))

local function getStage1(): Folder?
	return World:FindFirstChild("Stage1") :: Folder?
end

local function getPadsFolder(): Folder?
	local s = getStage1()
	return if s then s:FindFirstChild("TowerPads") :: Folder? else nil
end

local function getTowersFolder(): Folder?
	local s = getStage1()
	return if s then s:FindFirstChild("Towers") :: Folder? else nil
end

local gachaZone = LobbyIsland:FindFirstChild("GachaZone", true) :: BasePart?
local playZone = LobbyIsland:FindFirstChild("PlayZone", true) :: BasePart?

local latestState: any = nil
local useTDCamera = true
local selectedPadId: number? = nil
local wasInGachaZone = false
local lastPlayZoneTrigger = 0

local function getPadModelById(padId: number): Model?
	local pf = getPadsFolder()
	if not pf then return nil end
	for _, m in ipairs(pf:GetChildren()) do
		if m:IsA("Model") and m:GetAttribute("PadId") == padId then
			return m
		end
	end
	return nil
end

local function updateSelectionVisuals()
	if not latestState or not latestState.InStage or not selectedPadId then
		FxController.HideRange()
		return
	end
	local towerData = latestState.Match.Towers[tostring(selectedPadId)]
	local padModel = getPadModelById(selectedPadId)
	if towerData and padModel and padModel.PrimaryPart then
		local stats = Units.GetStatsAtLevel(towerData.UnitId, towerData.Level)
		FxController.ShowRange(padModel.PrimaryPart.Position + Vector3.new(0, 0.8, 0), stats.Range)
	else
		FxController.HideRange()
	end
end

local ui: any
ui = UIBuilder.Create({
	OnAction = function(action: string, arg: any?)
		RequestAction:FireServer(action, arg)
	end,
	OnToggleCamera = function()
		useTDCamera = not useTDCamera
		ui.SetCameraModeLabel(useTDCamera)
		if not useTDCamera and camera then
			camera.CameraType = Enum.CameraType.Custom
		end
	end,
	OnSummonQuick = function()
		if not latestState or not latestState.InStage then return end
		for padId = 1, 12 do
			if not latestState.Match.Towers[tostring(padId)] then
				RequestAction:FireServer("SummonOnPad", padId)
				return
			end
		end
		ui.ShowToast("All 12 tower pads are full! Upgrade or sell a hero.", Color3.fromRGB(255, 196, 72))
	end,
	OnCloseInspector = function()
		selectedPadId = nil
		ui.ShowInspector(nil)
		FxController.HideRange()
	end,
	OnGachaRevealFx = function()
		WorldAmbience.PlayChestOpenAnimation()
	end,
})

local function raycastPadOrTower(screenPos: Vector2): number?
	if not camera then return nil end
	local pf = getPadsFolder()
	local tf = getTowersFolder()
	local filterList = {}
	if pf then table.insert(filterList, pf) end
	if tf then table.insert(filterList, tf) end
	if #filterList == 0 then return nil end

	local ray = camera:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = filterList
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 400, params)
	if not hit or not hit.Instance then return nil end

	local cur: Instance? = hit.Instance
	while cur and cur ~= Workspace do
		local padId = cur:GetAttribute("PadId")
		if type(padId) == "number" then return padId end
		cur = cur.Parent
	end
	return nil
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if not latestState or not latestState.InStage then return end

	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		local pos = UserInputService:GetMouseLocation()
		local padId = raycastPadOrTower(pos)
		if padId then
			local existingTower = latestState.Match.Towers[tostring(padId)]
			if existingTower then
				selectedPadId = padId
				ui.ShowInspector(existingTower)
				updateSelectionVisuals()
			else
				selectedPadId = nil
				ui.ShowInspector(nil)
				FxController.HideRange()
				RequestAction:FireServer("SummonOnPad", padId)
			end
		else
			selectedPadId = nil
			ui.ShowInspector(nil)
			FxController.HideRange()
		end
	end
end)

-- Camera, Hover Pad Highlight, and Lobby Stand-In Circle Auto-Triggers!
RunService.RenderStepped:Connect(function()
	if not camera then return end
	if latestState and latestState.InStage then
		if useTDCamera then
			camera.CameraType = Enum.CameraType.Scriptable
			local s = getStage1()
			local camPart = if s then s:FindFirstChild("StageCameraPart") else nil
			camera.CFrame = if camPart and camPart:IsA("BasePart") then camPart.CFrame else FALLBACK_STAGE_CAM
		elseif camera.CameraType ~= Enum.CameraType.Custom then
			camera.CameraType = Enum.CameraType.Custom
		end

		local mousePos = UserInputService:GetMouseLocation()
		local hoveredPad = raycastPadOrTower(mousePos)
		if hoveredPad and not latestState.Match.Towers[tostring(hoveredPad)] then
			FxController.HighlightPad(getPadModelById(hoveredPad))
		else
			FxController.HighlightPad(nil)
		end
	else
		FxController.HighlightPad(nil)
		FxController.HideRange()
		if camera.CameraType ~= Enum.CameraType.Custom then
			camera.CameraType = Enum.CameraType.Custom
		end

		-- Lobby Stand-In Circle Checks (lazy lookup for StreamingEnabled safety!)
		if not gachaZone or not gachaZone.Parent then
			gachaZone = LobbyIsland:FindFirstChild("GachaZone", true) :: BasePart?
		end
		if not playZone or not playZone.Parent then
			playZone = LobbyIsland:FindFirstChild("PlayZone", true) :: BasePart?
		end

		local char = player.Character
		local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hrp and hrp:IsA("BasePart") then
			if gachaZone then
				local rad = (gachaZone:GetAttribute("ZoneRadius") :: number?) or 8.5
				local flatDist = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(gachaZone.Position.X, 0, gachaZone.Position.Z)).Magnitude
				local inside = flatDist <= rad
				if inside and not wasInGachaZone then
					ui.OpenGacha()
				elseif not inside and wasInGachaZone then
					ui.CloseGacha()
				end
				wasInGachaZone = inside
			end

			if playZone then
				local rad = (playZone:GetAttribute("ZoneRadius") :: number?) or 7.8
				local flatDist = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(playZone.Position.X, 0, playZone.Position.Z)).Magnitude
				if flatDist <= rad and (os.clock() - lastPlayZoneTrigger) > 2.5 then
					lastPlayZoneTrigger = os.clock()
					RequestAction:FireServer("EnterStage")
				end
			end
		end
	end
end)

StateSync.OnClientEvent:Connect(function(state)
	local wasInStage = latestState and latestState.InStage
	latestState = state
	if state.InStage and not wasInStage then
		useTDCamera = true
		ui.SetCameraModeLabel(true)
	end
	ui.RenderState(state)
	PlotBoardController.Render(state.Profile)
	updateSelectionVisuals()
end)

GachaResult.OnClientEvent:Connect(function(results)
	ui.ShowGachaResults(results)
end)

ToastMessage.OnClientEvent:Connect(function(text, color)
	ui.ShowToast(text, color)
end)

ProjectileFx.OnClientEvent:Connect(function(fromPos, toPos, color, splashRadius)
	SoundController.PlayShoot()
	FxController.PlayProjectile(fromPos, toPos, color, splashRadius)
end)

DamagePopup.OnClientEvent:Connect(function(worldPos, dmg)
	FxController.SpawnDamagePopup(worldPos, dmg)
end)

SprintController.Start(nil)
WorldAmbience.Start()
PlotBoardController.Start(function(kind: string)
	RequestAction:FireServer("BuyPlotUpgrade", kind)
end)
PlotRollController.Start()

print(string.format("[%s Client] Ready (v%s)", Constants.GAME_NAME, Constants.VERSION))
