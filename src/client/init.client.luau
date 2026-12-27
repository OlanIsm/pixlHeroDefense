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
local Stage1 = World:WaitForChild("Stage1")
local PadsFolder = Stage1:WaitForChild("TowerPads")
local TowersFolder = Stage1:WaitForChild("Towers")
local StageCameraPart = Stage1:WaitForChild("StageCameraPart") :: BasePart

local latestState: any = nil
local useTDCamera = true
local selectedPadId: number? = nil

local function getPadModelById(padId: number): Model?
	for _, m in ipairs(PadsFolder:GetChildren()) do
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
		-- Find first empty pad (1..12)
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
})

-- Connect Lobby ProximityPrompts to open Gacha / Party UI
local gachaPrompt = LobbyIsland:FindFirstChild("GachaPrompt", true)
if gachaPrompt and gachaPrompt:IsA("ProximityPrompt") then
	gachaPrompt.Triggered:Connect(function()
		ui.OpenGacha()
	end)
end
local partyPrompt = LobbyIsland:FindFirstChild("PartyPrompt", true)
if partyPrompt and partyPrompt:IsA("ProximityPrompt") then
	partyPrompt.Triggered:Connect(function()
		ui.OpenParty()
	end)
end

-- Raycast helper for clicking pads & towers in Stage 1
local function raycastPadOrTower(screenPos: Vector2): number?
	if not camera then return nil end
	local ray = camera:ViewportPointToRay(screenPos.X, screenPos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { PadsFolder, TowersFolder }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 400, params)
	if not hit or not hit.Instance then
		return nil
	end

	local cur: Instance? = hit.Instance
	while cur and cur ~= Workspace do
		local padId = cur:GetAttribute("PadId")
		if type(padId) == "number" then
			return padId
		end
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
				-- Empty pad: summon a random hero from Party!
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

-- Camera & hover pad highlight loop
RunService.RenderStepped:Connect(function()
	if not camera then return end
	if latestState and latestState.InStage then
		if useTDCamera then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = StageCameraPart.CFrame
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
	end
end)

-- Remote listeners
StateSync.OnClientEvent:Connect(function(state)
	local wasInStage = latestState and latestState.InStage
	latestState = state
	if state.InStage and not wasInStage then
		useTDCamera = true
		ui.SetCameraModeLabel(true)
	end
	ui.RenderState(state)
	updateSelectionVisuals()
end)

GachaResult.OnClientEvent:Connect(function(results)
	ui.ShowGachaResults(results)
end)

ToastMessage.OnClientEvent:Connect(function(text, color)
	ui.ShowToast(text, color)
end)

ProjectileFx.OnClientEvent:Connect(function(fromPos, toPos, color, splashRadius)
	FxController.PlayProjectile(fromPos, toPos, color, splashRadius)
end)

DamagePopup.OnClientEvent:Connect(function(worldPos, dmg)
	FxController.SpawnDamagePopup(worldPos, dmg)
end)

print(string.format("[%s Client] Ready (v%s)", Constants.GAME_NAME, Constants.VERSION))
