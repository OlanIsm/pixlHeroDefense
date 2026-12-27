--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Constants = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Constants"))

print(string.format("[%s Server] Booted (v%s)", Constants.GAME_NAME, Constants.VERSION))
