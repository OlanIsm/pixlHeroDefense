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
local HotbarController = require(script:WaitForChild("HotbarController"))
local CustomPromptController = require(script:WaitForChild("CustomPromptController"))
local LeaderPodiumAnimator = require(script:WaitForChild("LeaderPodiumAnimator"))
local TutorialController = require(script:WaitForChild("TutorialController"))

local RequestAction = Remotes.Get("RequestAction")
local StateSync = Remotes.Get("StateSync")
local ToastMessage = Remotes.Get("ToastMessage")
local ProjectileFx = Remotes.Get("ProjectileFx")
local DamagePopup = Remotes.Get("DamagePopup")
local PlotUpgradeFx = Remotes.Get("PlotUpgradeFx")
local BattleStateUpdate = Remotes.Get("BattleStateUpdate")
local OpenLeaderShop = Remotes.Get("OpenLeaderShop")
local LeaderRollResult = Remotes.Get("LeaderRollResult")
local OpenAlchemy = Remotes.Get("OpenAlchemy")
local TraitRerollResult = Remotes.Get("TraitRerollResult")
local OpenWeaponShop = Remotes.Get("OpenWeaponShop")
local OpenUnitSell = Remotes.Get("OpenUnitSell")
local UnitSellFx = Remotes.Get("UnitSellFx")

local ui: any = nil
ui = UIBuilder.Create({
	OnAction = function(action: string, arg: any?, arg2: any?)
		if action == "EquipBest" and ui then
			ui.PulsePartyBar()
		end
		RequestAction:FireServer(action, arg, arg2)
	end,
	OnHotbarSlotClick = function(slotIndex: number)
		HotbarController.SelectSlot(slotIndex)
	end,
	OnCloseRightInspector = function()
		HotbarController.ClearSelectedPlacedTroop()
	end,
})

StateSync.OnClientEvent:Connect(function(state)
	TutorialController.OnStateSync(state.Profile)
	ui.RenderState(state)
	PlotBoardController.Render(state.Profile)
	HotbarController.Render(state.Profile)
end)

ToastMessage.OnClientEvent:Connect(function(text, color)
	ui.ShowToast(text, color)
end)

PlotUpgradeFx.OnClientEvent:Connect(function(plotId: number, kind: string, success: boolean, missingCurrency: string?, shortMsg: string?, actorUserId: number?)
	if type(kind) == "string" and kind:sub(1, 2) ~= "__" then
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

ProjectileFx.OnClientEvent:Connect(function(fromPos, toPos, color, splashRadius, attackerModel, animType)
	SoundController.PlayShoot(fromPos)
	if attackerModel then
		FxController.PlayHeroAttackAnim(attackerModel, animType, color)
	end
	FxController.PlayProjectile(fromPos, toPos, color, splashRadius, animType)
end)

DamagePopup.OnClientEvent:Connect(function(worldPos, dmg, enemyModel, hpRatio)
	FxController.SpawnDamagePopup(worldPos, dmg)
	if enemyModel then
		FxController.PlayEnemyHitJuice(enemyModel, hpRatio)
	end
end)

BattleStateUpdate.OnClientEvent:Connect(function(battleState)
	ui.RenderBattleState(battleState)
end)

OpenLeaderShop.OnClientEvent:Connect(function(mode)
	if TutorialController.IsActive() then return end
	ui.OpenLeaderShop(mode)
end)

LeaderRollResult.OnClientEvent:Connect(function(cartId, results)
	if TutorialController.IsActive() then return end
	ui.ShowLeaderRollReveal(cartId, results)
end)

OpenAlchemy.OnClientEvent:Connect(function()
	if TutorialController.IsActive() then return end
	ui.OpenAlchemy()
end)

TraitRerollResult.OnClientEvent:Connect(function(targetId, traitId, remainingCrystals)
	ui.ShowTraitRerollResult(targetId, traitId, remainingCrystals)
end)

OpenWeaponShop.OnClientEvent:Connect(function()
	if TutorialController.IsActive() then return end
	ui.OpenWeaponShop()
end)

OpenUnitSell.OnClientEvent:Connect(function()
	if TutorialController.IsActive() then return end
	ui.OpenUnitSell()
end)

UnitSellFx.OnClientEvent:Connect(function(goldEarned: number)
	if type(goldEarned) == "number" and goldEarned > 0 then
		ui.PlayCurrencyBurstToHUD("Coins", goldEarned, nil, 16)
	end
end)

SprintController.Start(nil)
LeaderPodiumAnimator.Start()
WorldAmbience.Start()
SoundController.StartBGM()
SoundController.BindGlobalUiHover()
CustomPromptController.Start(function(prompt: ProximityPrompt)
	return TutorialController.IsPromptAllowed(prompt)
end)
TutorialController.Start({
	GetHotbarSlotButton = ui.GetHotbarSlotButton,
	SetHudLockState = ui.SetTutorialLockState,
	SetBoardsVisible = PlotBoardController.SetTutorialBoardVisibility,
	OpenRewards = ui.OpenRewards,
	OnComplete = function()
		RequestAction:FireServer("CompleteTutorial")
	end,
})
PlotBoardController.Start(function(kind: string)
	if not TutorialController.IsUpgradeAllowed(kind) then
		SoundController.PlayError()
		if TutorialController.IsActive() then
			ui.ShowToast("Upgrade Coin Generation first!")
		end
		return
	end
	RequestAction:FireServer("BuyPlotUpgrade", kind)
end)
PlotRollController.Start()
HotbarController.Start({
	OnActiveSlotChanged = function(slotIndex: number?)
		ui.SetActiveHotbarSlot(slotIndex)
		TutorialController.OnActiveHotbarSlotChanged(slotIndex)
	end,
	OnPlaceOnPlate = function(instanceId: string, plateIndex: number)
		RequestAction:FireServer("PlaceOnPlate", instanceId, plateIndex)
	end,
	OnMeleeAttack = function()
		RequestAction:FireServer("MeleeAttack")
	end,
	OnSelectPlacedTroop = function(placedId: string?)
		ui.SelectWorldTroop(placedId)
	end,
	OnToggleBackpack = function()
		ui.ToggleBackpack()
	end,
	IsHotbarAllowed = TutorialController.IsHotbarAllowed,
	IsBackpackAllowed = TutorialController.IsBackpackAllowed,
	GetAllowedPlateIndex = TutorialController.GetAllowedPlateIndex,
})
CoinCollectorController.Start({
	ReserveCurrency = ui.ReserveCurrencyPickup,
	DeliverCurrency = ui.DeliverCurrencyChunk,
	PlayCurrencyBurst = ui.PlayCurrencyBurstToHUD,
})

print(string.format("[%s Client] Ready (v%s)", Constants.GAME_NAME, Constants.VERSION))
