--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Remotes = require(Shared:WaitForChild("Remotes"))

local FxController = require(script:WaitForChild("FxController"))
local UIBuilder = require(script:WaitForChild("UIBuilder"))
local SprintController = require(script:WaitForChild("SprintController"))
local WorldAmbience = require(script:WaitForChild("WorldAmbience"))
local SoundController = require(script:WaitForChild("SoundController"))
local PlotBoardController = require(script:WaitForChild("PlotBoardController"))
local PlotRollController = require(script:WaitForChild("PlotRollController"))
local CoinCollectorController = require(script:WaitForChild("CoinCollectorController"))

local RequestAction = Remotes.Get("RequestAction")
local StateSync = Remotes.Get("StateSync")
local ToastMessage = Remotes.Get("ToastMessage")
local ProjectileFx = Remotes.Get("ProjectileFx")
local DamagePopup = Remotes.Get("DamagePopup")
local PlotUpgradeFx = Remotes.Get("PlotUpgradeFx")

local ui: any = nil
ui = UIBuilder.Create({
	OnAction = function(action: string, arg: any?)
		if action == "EquipBest" and ui then
			ui.PulsePartyBar()
		end
		RequestAction:FireServer(action, arg)
	end,
})

StateSync.OnClientEvent:Connect(function(state)
	ui.RenderState(state)
	PlotBoardController.Render(state.Profile)
end)

ToastMessage.OnClientEvent:Connect(function(text, color)
	ui.ShowToast(text, color)
end)

PlotUpgradeFx.OnClientEvent:Connect(function(plotId: number, kind: string, success: boolean, missingCurrency: string?, shortMsg: string?, actorUserId: number?)
	if type(kind) == "string" and kind ~= "__CoinsFail" then
		PlotBoardController.PlayUpgradeFx(plotId, kind, success)
	end
	if actorUserId == Players.LocalPlayer.UserId then
		if success then
			SoundController.PlayUpgrade()
		else
			SoundController.PlayError()
			if type(missingCurrency) == "string" then
				ui.PulseCurrencyInsufficient(missingCurrency)
			end
		end
		if type(shortMsg) == "string" and shortMsg ~= "" then
			ui.ShowToast(shortMsg)
		end
	end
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
SoundController.StartBGM()
PlotBoardController.Start(function(kind: string)
	RequestAction:FireServer("BuyPlotUpgrade", kind)
end)
PlotRollController.Start()
CoinCollectorController.Start({
	ReserveCurrency = ui.ReserveCurrencyPickup,
	DeliverCurrency = ui.DeliverCurrencyChunk,
})

print(string.format("[%s Client] Ready (v%s)", Constants.GAME_NAME, Constants.VERSION))
