--!strict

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

local ui = UIBuilder.Create({
	OnAction = function(action: string, arg: any?)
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
CoinCollectorController.Start({
	ReserveCurrency = ui.ReserveCurrencyPickup,
	DeliverCurrency = ui.DeliverCurrencyChunk,
})

print(string.format("[%s Client] Ready (v%s)", Constants.GAME_NAME, Constants.VERSION))
