--!strict
-- HeroKit/Palettes.luau
-- Standardized 3-Color + Neon Rarity Palettes (1 Base + 1 Dark + 1 Accent + Neon Seam).
-- Divine palette is locked 1:1 to the approved Gold-Standard Divine Knight.

export type RarityPalette = {
	Rarity: string,
	Tier: number,       -- 1..8 (Tier >= 6 enables Mythic+ PointLight / Beam / ParticleEmitter weapon VFX)
	Base: Color3,       -- 1. Warna Dasar
	Dark: Color3,       -- 2. Warna Gelap
	Accent: Color3,     -- 3. Warna Aksen
	Neon: Color3,       -- Garis Aksen Menyala (Neon)
	Shadow: Color3,     -- Rongga dalam visor
	Skin: Color3,       -- Warna kepala Robloxian untuk karakter open-face
}

local Palettes = {}

Palettes.ByRarity = {
	Common = {
		Rarity = "Common",
		Tier = 1,
		Base = Color3.fromRGB(168, 174, 184),
		Dark = Color3.fromRGB(82, 62, 46),
		Accent = Color3.fromRGB(186, 138, 78),
		Neon = Color3.fromRGB(118, 212, 255),
		Shadow = Color3.fromRGB(18, 18, 22),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Uncommon = {
		Rarity = "Uncommon",
		Tier = 2,
		Base = Color3.fromRGB(112, 152, 102),
		Dark = Color3.fromRGB(54, 72, 48),
		Accent = Color3.fromRGB(192, 156, 76),
		Neon = Color3.fromRGB(108, 245, 118),
		Shadow = Color3.fromRGB(16, 22, 16),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Rare = {
		Rarity = "Rare",
		Tier = 3,
		Base = Color3.fromRGB(118, 154, 204),
		Dark = Color3.fromRGB(34, 52, 92),
		Accent = Color3.fromRGB(216, 178, 72),
		Neon = Color3.fromRGB(88, 212, 255),
		Shadow = Color3.fromRGB(14, 18, 28),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Epic = {
		Rarity = "Epic",
		Tier = 4,
		Base = Color3.fromRGB(86, 66, 116),
		Dark = Color3.fromRGB(36, 24, 54),
		Accent = Color3.fromRGB(218, 174, 62),
		Neon = Color3.fromRGB(196, 98, 255),
		Shadow = Color3.fromRGB(18, 12, 26),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Legendary = {
		Rarity = "Legendary",
		Tier = 5,
		Base = Color3.fromRGB(238, 188, 56),
		Dark = Color3.fromRGB(132, 26, 32),
		Accent = Color3.fromRGB(255, 220, 88),
		Neon = Color3.fromRGB(255, 232, 108),
		Shadow = Color3.fromRGB(24, 12, 10),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Mythic = {
		Rarity = "Mythic",
		Tier = 6,
		Base = Color3.fromRGB(54, 38, 42),
		Dark = Color3.fromRGB(22, 16, 18),
		Accent = Color3.fromRGB(224, 36, 48),
		Neon = Color3.fromRGB(255, 68, 56),
		Shadow = Color3.fromRGB(12, 8, 10),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Secret = {
		Rarity = "Secret",
		Tier = 7,
		Base = Color3.fromRGB(238, 242, 248),
		Dark = Color3.fromRGB(22, 24, 30),
		Accent = Color3.fromRGB(196, 204, 218),
		Neon = Color3.fromRGB(246, 250, 255),
		Shadow = Color3.fromRGB(10, 10, 14),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Divine = {
		Rarity = "Divine",
		Tier = 8,
		Base = Color3.fromRGB(244, 239, 225),   -- Locked to approved Divine Knight
		Dark = Color3.fromRGB(62, 54, 48),      -- Locked to approved Divine Knight
		Accent = Color3.fromRGB(246, 190, 44),  -- Locked to approved Divine Knight
		Neon = Color3.fromRGB(255, 222, 92),    -- Locked to approved Divine Knight
		Shadow = Color3.fromRGB(16, 14, 14),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Galactic = {
		Rarity = "Galactic",
		Tier = 9,
		Base = Color3.fromRGB(92, 66, 158),
		Dark = Color3.fromRGB(32, 22, 66),
		Accent = Color3.fromRGB(186, 132, 255),
		Neon = Color3.fromRGB(132, 224, 255),
		Shadow = Color3.fromRGB(12, 8, 28),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Brainrot = {
		Rarity = "Brainrot",
		Tier = 10,
		Base = Color3.fromRGB(242, 188, 48),
		Dark = Color3.fromRGB(124, 46, 158),
		Accent = Color3.fromRGB(255, 92, 186),
		Neon = Color3.fromRGB(142, 255, 98),
		Shadow = Color3.fromRGB(18, 12, 22),
		Skin = Color3.fromRGB(245, 205, 48),
	},
	Anime = {
		Rarity = "Anime",
		Tier = 11,
		Base = Color3.fromRGB(56, 124, 238),
		Dark = Color3.fromRGB(26, 32, 58),
		Accent = Color3.fromRGB(255, 212, 68),
		Neon = Color3.fromRGB(255, 86, 128),
		Shadow = Color3.fromRGB(12, 14, 24),
		Skin = Color3.fromRGB(245, 205, 48),
	},
} :: { [string]: RarityPalette }

function Palettes.Get(rarity: string): RarityPalette
	return Palettes.ByRarity[rarity] or Palettes.ByRarity.Common
end

-- Clone a rarity palette with optional per-hero color overrides (for exact portrait accuracy!)
function Palettes.Override(rarity: string, overrides: { Base: Color3?, Dark: Color3?, Accent: Color3?, Neon: Color3?, Skin: Color3? }?): RarityPalette
	local src = Palettes.Get(rarity)
	if not overrides then
		return src
	end
	return {
		Rarity = src.Rarity,
		Tier = src.Tier,
		Base = overrides.Base or src.Base,
		Dark = overrides.Dark or src.Dark,
		Accent = overrides.Accent or src.Accent,
		Neon = overrides.Neon or src.Neon,
		Shadow = src.Shadow,
		Skin = overrides.Skin or src.Skin,
	}
end

return Palettes
