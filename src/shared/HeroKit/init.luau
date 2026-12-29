--!strict
-- HeroKit/init.luau
-- Unified entry point for the Gold-Standard Modular Hero Generator Kit:
-- Badan (Body), Helm, Shoulder, Emblem, Efek (Effects), Rig, and Palettes.

local Palettes = require(script.Palettes)
local Rig = require(script.Rig)
local Helm = require(script.Helm)

export type RarityPalette = Palettes.RarityPalette
export type RigContext = Rig.RigContext
export type FaceStyle = Helm.FaceStyle

local HeroKit = {
	Palettes = Palettes,
	Rig = Rig,
	Body = require(script.Body),
	Helm = Helm,
	Shoulder = require(script.Shoulder),
	Emblem = require(script.Emblem),
	Effects = require(script.Effects),
	Weapons = require(script.Weapons),
}

return HeroKit
