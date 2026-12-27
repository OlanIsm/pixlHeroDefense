--!strict

export type EnemyDef = {
	Id: string,
	Name: string,
	HP: number,
	Speed: number, -- studs per second
	Reward: number, -- coins
	BaseDamage: number,
	Size: Vector3,
	Color: Color3,
	AccentColor: Color3,
}

export type WaveGroup = {
	EnemyId: string,
	Count: number,
	Interval: number,
}

local Waves = {}

Waves.Enemies = {
	Slime = {
		Id = "Slime",
		Name = "Green Slime",
		HP = 45,
		Speed = 8.5,
		Reward = 14,
		BaseDamage = 1,
		Size = Vector3.new(2.8, 2.2, 2.8),
		Color = Color3.fromRGB(94, 218, 86),
		AccentColor = Color3.fromRGB(164, 255, 148),
	},
	Goblin = {
		Id = "Goblin",
		Name = "Swift Goblin",
		HP = 70,
		Speed = 12.5,
		Reward = 18,
		BaseDamage = 1,
		Size = Vector3.new(2.5, 3.2, 2.5),
		Color = Color3.fromRGB(72, 168, 66),
		AccentColor = Color3.fromRGB(168, 108, 56),
	},
	Orc = {
		Id = "Orc",
		Name = "Stud Orc",
		HP = 180,
		Speed = 7.2,
		Reward = 28,
		BaseDamage = 2,
		Size = Vector3.new(3.6, 4.2, 3.6),
		Color = Color3.fromRGB(92, 134, 68),
		AccentColor = Color3.fromRGB(186, 62, 54),
	},
	IronKnight = {
		Id = "IronKnight",
		Name = "Dark Knight",
		HP = 360,
		Speed = 6.5,
		Reward = 45,
		BaseDamage = 3,
		Size = Vector3.new(3.8, 4.8, 3.8),
		Color = Color3.fromRGB(76, 84, 102),
		AccentColor = Color3.fromRGB(224, 64, 112),
	},
	SkyGolemBoss = {
		Id = "SkyGolemBoss",
		Name = "Sky Golem Boss",
		HP = 1800,
		Speed = 4.6,
		Reward = 200,
		BaseDamage = 10,
		Size = Vector3.new(6.0, 7.2, 6.0),
		Color = Color3.fromRGB(122, 74, 184),
		AccentColor = Color3.fromRGB(255, 84, 186),
	},
} :: { [string]: EnemyDef }

Waves.List = {
	-- Wave 1
	{
		{ EnemyId = "Slime", Count = 6, Interval = 1.0 },
	},
	-- Wave 2
	{
		{ EnemyId = "Slime", Count = 6, Interval = 0.85 },
		{ EnemyId = "Goblin", Count = 4, Interval = 0.75 },
	},
	-- Wave 3
	{
		{ EnemyId = "Goblin", Count = 10, Interval = 0.65 },
	},
	-- Wave 4
	{
		{ EnemyId = "Slime", Count = 8, Interval = 0.6 },
		{ EnemyId = "Orc", Count = 4, Interval = 1.3 },
	},
	-- Wave 5 (Mini-wave)
	{
		{ EnemyId = "Goblin", Count = 8, Interval = 0.55 },
		{ EnemyId = "Orc", Count = 6, Interval = 1.1 },
		{ EnemyId = "IronKnight", Count = 2, Interval = 1.8 },
	},
	-- Wave 6
	{
		{ EnemyId = "Orc", Count = 10, Interval = 0.9 },
		{ EnemyId = "Goblin", Count = 10, Interval = 0.45 },
	},
	-- Wave 7
	{
		{ EnemyId = "IronKnight", Count = 6, Interval = 1.3 },
		{ EnemyId = "Orc", Count = 8, Interval = 0.8 },
	},
	-- Wave 8
	{
		{ EnemyId = "Goblin", Count = 18, Interval = 0.38 },
		{ EnemyId = "IronKnight", Count = 6, Interval = 1.1 },
	},
	-- Wave 9
	{
		{ EnemyId = "Orc", Count = 12, Interval = 0.65 },
		{ EnemyId = "IronKnight", Count = 10, Interval = 0.95 },
	},
	-- Wave 10 (BOSS WAVE!)
	{
		{ EnemyId = "IronKnight", Count = 6, Interval = 1.0 },
		{ EnemyId = "SkyGolemBoss", Count = 1, Interval = 2.0 },
		{ EnemyId = "Goblin", Count = 12, Interval = 0.4 },
	},
} :: { { WaveGroup } }

return Waves
