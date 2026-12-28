--!strict

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Replace Roblox's default loading screen immediately
ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")

local TITLE_LOGO_ID = "rbxassetid://114485932300031" -- Custom ROLL HEROES DEFENSE stud logo!
local STUD_UI_TEX = "rbxthumb://type=Asset&id=7447638611&w=150&h=150"
local STAR_SPARKLE_TEX = "rbxthumb://type=Asset&id=17368097932&w=150&h=150"

-- Core UI & Audio asset IDs to guarantee preloaded
local CORE_ASSET_IDS = {
	TITLE_LOGO_ID,
	STUD_UI_TEX,
	STAR_SPARKLE_TEX,
	"rbxassetid://95338657327605",   -- Units
	"rbxassetid://132000942692847",  -- Store
	"rbxassetid://128940707580259",  -- Areas
	"rbxassetid://127110909372919",  -- Index
	"rbxassetid://17368118782",      -- Quests
	"rbxassetid://109869490475403",  -- Boss Heart
	"rbxassetid://98045667920759",   -- Boss Level
	"rbxassetid://15402880202",      -- Purple Gem
	"rbxassetid://132123388448433",  -- Gold Coins
	"rbxassetid://15403015683",      -- Speed Arrow
	"rbxassetid://92109681457452",   -- Roll Slots
	"rbxthumb://type=Asset&id=7059346386&w=150&h=150", -- Settings Gear
	"rbxthumb://type=Asset&id=8975696466&w=150&h=150", -- Clover
	"rbxthumb://type=Asset&id=47433&w=150&h=150",      -- LinkedSword
	"rbxassetid://140451602298798",  -- Jazz 1
	"rbxassetid://115115619185822",  -- Jazz 2
	"rbxassetid://101443293051695",  -- Jazz 3
	"rbxassetid://138532500892337",  -- Jazz 4
	"rbxassetid://79463407625396",   -- Jazz 5
}

-- Preload the title logo first so it appears crisp right away
pcall(function()
	ContentProvider:PreloadAsync({ TITLE_LOGO_ID, STUD_UI_TEX })
end)

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function borderStroke(parent: Instance, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function textOutline(label: GuiObject, thickness: number?)
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(14, 18, 28)
	s.Thickness = thickness or 3.2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = label
	return s
end

local function addStudOverlay(parent: GuiObject, tilePx: number, transparency: number, radius: number?, tint: Color3?)
	local overlay = Instance.new("ImageLabel")
	overlay.Name = "StudOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 1
	overlay.Image = STUD_UI_TEX
	overlay.ScaleType = Enum.ScaleType.Tile
	overlay.TileSize = UDim2.fromOffset(tilePx, tilePx)
	overlay.ImageColor3 = tint or Color3.fromRGB(0, 0, 0)
	overlay.ImageTransparency = transparency
	overlay.ZIndex = 1
	overlay.Parent = parent
	if radius and radius > 0 then
		corner(overlay, radius)
	end
	return overlay
end

-- ============================================================
-- BUILD LOADING SCREEN UI
-- ============================================================
local old = playerGui:FindFirstChild("RollHeroesLoadingScreen")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RollHeroesLoadingScreen"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- Fullscreen Sky-Island Classic-Stud Backdrop
local bg = Instance.new("Frame")
bg.Name = "Backdrop"
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
bg.BorderSizePixel = 0
bg.Parent = gui

local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(68, 174, 248)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(36, 114, 206)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(18, 52, 112)),
})
bgGrad.Rotation = 90
bgGrad.Parent = bg

local bgStuds = addStudOverlay(bg, 36, 0.84, 0, Color3.fromRGB(255, 255, 255))

-- Ambient drifting golden stars in the background
type StarDot = { Img: ImageLabel, BaseX: number, BaseY: number, SpeedY: number, Phase: number }
local bgStars: { StarDot } = {}
for i = 1, 16 do
	local st = Instance.new("ImageLabel")
	st.Name = "BgStar_" .. i
	local sz = math.random(14, 30)
	st.Size = UDim2.fromOffset(sz, sz)
	st.AnchorPoint = Vector2.new(0.5, 0.5)
	local bx = math.random()
	local by = math.random()
	st.Position = UDim2.fromScale(bx, by)
	st.BackgroundTransparency = 1
	st.Image = STAR_SPARKLE_TEX
	st.ImageColor3 = Color3.fromRGB(255, 242, 164)
	st.ImageTransparency = 0.45
	st.ZIndex = 2
	st.Parent = bg
	table.insert(bgStars, {
		Img = st,
		BaseX = bx,
		BaseY = by,
		SpeedY = 0.018 + math.random() * 0.028,
		Phase = math.random() * math.pi * 2,
	})
end

-- Centered Floating Game Title Logo!
local logoWrap = Instance.new("Frame")
logoWrap.Name = "TitleWrap"
logoWrap.AnchorPoint = Vector2.new(0.5, 0.5)
logoWrap.Position = UDim2.new(0.5, 0, 0.39, 0)
logoWrap.Size = UDim2.fromScale(0.64, 0.46)
logoWrap.BackgroundTransparency = 1
logoWrap.ZIndex = 4
logoWrap.Parent = bg

local logoAR = Instance.new("UIAspectRatioConstraint")
logoAR.AspectRatio = 1024 / 542
logoAR.Parent = logoWrap

local logoClamp = Instance.new("UISizeConstraint")
logoClamp.MinSize = Vector2.new(280, 148)
logoClamp.MaxSize = Vector2.new(760, 402)
logoClamp.Parent = logoWrap

local logoScale = Instance.new("UIScale")
logoScale.Scale = 0.72
logoScale.Parent = logoWrap

local logoImg = Instance.new("ImageLabel")
logoImg.Name = "GameTitleLogo"
logoImg.AnchorPoint = Vector2.new(0.5, 0.5)
logoImg.Position = UDim2.fromScale(0.5, 0.5)
logoImg.Size = UDim2.fromScale(1, 1)
logoImg.BackgroundTransparency = 1
logoImg.Image = TITLE_LOGO_ID
logoImg.ScaleType = Enum.ScaleType.Fit
logoImg.ZIndex = 5
logoImg.Parent = logoWrap

-- Juicy entrance pop for the logo
TweenService:Create(logoScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Scale = 1.0,
}):Play()

-- ============================================================
-- GREEN CLASSIC-STUD "SKIP" BUTTON (Hidden until >= 75% loaded!)
-- ============================================================
local skipBtn = Instance.new("TextButton")
skipBtn.Name = "SkipBtn"
skipBtn.AnchorPoint = Vector2.new(0.5, 1)
skipBtn.Size = UDim2.fromOffset(176, 52)
skipBtn.Position = UDim2.new(0.5, 0, 1, -130)
skipBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
skipBtn.Text = ""
skipBtn.AutoButtonColor = true
skipBtn.Visible = false
skipBtn.ZIndex = 6
skipBtn.Parent = bg
corner(skipBtn, 14)
borderStroke(skipBtn, Color3.fromRGB(16, 44, 18), 4.2)

local skipGrad = Instance.new("UIGradient")
skipGrad.Color = ColorSequence.new(Color3.fromRGB(92, 246, 98), Color3.fromRGB(32, 174, 46))
skipGrad.Rotation = 90
skipGrad.Parent = skipBtn
addStudOverlay(skipBtn, 18, 0.76, 14, Color3.fromRGB(0, 0, 0))

local skipLbl = Instance.new("TextLabel")
skipLbl.Name = "Label"
skipLbl.Size = UDim2.fromScale(1, 1)
skipLbl.BackgroundTransparency = 1
skipLbl.Font = Enum.Font.FredokaOne
skipLbl.Text = "SKIP"
skipLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
skipLbl.TextScaled = true
skipLbl.ZIndex = 8
skipLbl.Parent = skipBtn
textOutline(skipLbl, 3.2)

local skipPad = Instance.new("UIPadding")
skipPad.PaddingTop = UDim.new(0, 6)
skipPad.PaddingBottom = UDim.new(0, 6)
skipPad.Parent = skipLbl

local skipScale = Instance.new("UIScale")
skipScale.Scale = 0.2
skipScale.Parent = skipBtn

skipBtn.MouseEnter:Connect(function()
	TweenService:Create(skipScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.08 }):Play()
end)
skipBtn.MouseLeave:Connect(function()
	TweenService:Create(skipScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
end)
skipBtn.MouseButton1Down:Connect(function()
	TweenService:Create(skipScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.92 }):Play()
end)
skipBtn.MouseButton1Up:Connect(function()
	TweenService:Create(skipScale, TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.04 }):Play()
end)

-- ============================================================
-- BOTTOM BLUE ROUNDED PROGRESS BAR
-- ============================================================
local barOuter = Instance.new("Frame")
barOuter.Name = "ProgressBarOuter"
barOuter.AnchorPoint = Vector2.new(0.5, 1)
barOuter.Size = UDim2.new(0.56, 0, 0, 38)
barOuter.Position = UDim2.new(0.5, 0, 1, -68)
barOuter.BackgroundColor3 = Color3.fromRGB(18, 28, 48)
barOuter.ClipsDescendants = true
barOuter.ZIndex = 5
barOuter.Parent = bg
corner(barOuter, 18)
borderStroke(barOuter, Color3.fromRGB(168, 224, 255), 3.6)

local barClamp = Instance.new("UISizeConstraint")
barClamp.MinSize = Vector2.new(300, 38)
barClamp.MaxSize = Vector2.new(600, 38)
barClamp.Parent = barOuter

-- Rounded vibrant BLUE progress fill!
local barFill = Instance.new("Frame")
barFill.Name = "Fill"
barFill.Size = UDim2.fromScale(0.02, 1)
barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
barFill.BorderSizePixel = 0
barFill.ClipsDescendants = true
barFill.ZIndex = 6
barFill.Parent = barOuter
corner(barFill, 16)

local fillGrad = Instance.new("UIGradient")
fillGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(92, 214, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(42, 152, 255)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(22, 98, 228)),
})
fillGrad.Rotation = 90
fillGrad.Parent = barFill

addStudOverlay(barFill, 16, 0.80, 16, Color3.fromRGB(0, 0, 0))

-- Soft glossy highlight strip along top half of blue bar
local barShine = Instance.new("Frame")
barShine.Size = UDim2.new(1, -8, 0.36, 0)
barShine.Position = UDim2.new(0, 4, 0, 3)
barShine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
barShine.BackgroundTransparency = 0.72
barShine.BorderSizePixel = 0
barShine.ZIndex = 7
barShine.Parent = barFill
corner(barShine, 10)

local pctLbl = Instance.new("TextLabel")
pctLbl.Name = "Percent"
pctLbl.Size = UDim2.fromScale(1, 1)
pctLbl.BackgroundTransparency = 1
pctLbl.Font = Enum.Font.FredokaOne
pctLbl.Text = "0%"
pctLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
pctLbl.TextSize = 22
pctLbl.ZIndex = 9
pctLbl.Parent = barOuter
textOutline(pctLbl, 2.8)

local statusLbl = Instance.new("TextLabel")
statusLbl.Name = "StatusText"
statusLbl.AnchorPoint = Vector2.new(0.5, 1)
statusLbl.Size = UDim2.fromOffset(420, 26)
statusLbl.Position = UDim2.new(0.5, 0, 1, -32)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.FredokaOne
statusLbl.Text = "Loading Assets..."
statusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
statusLbl.TextScaled = true
statusLbl.ZIndex = 6
statusLbl.Parent = bg
textOutline(statusLbl, 2.6)

-- ============================================================
-- FLOATING ANIMATION + SMOOTH PROGRESS + 75% SKIP UNLOCK + FADE OUT
-- ============================================================
local realProgress = 0
local displayProgress = 0
local loadedCount = 0
local totalCount = #CORE_ASSET_IDS
local skipRevealed = false
local dismissed = false
local startTime = os.clock()
local MIN_DISPLAY_SECONDS = 2.6 -- Ensures smooth visual loading pacing even when Studio cache is instant!

local floatConn: RBXScriptConnection? = nil

local function dismissLoadingScreen()
	if dismissed then return end
	dismissed = true
	skipBtn.Active = false

	if floatConn then
		floatConn:Disconnect()
		floatConn = nil
	end

	-- Smooth exit fade-out!
	local fadeTime = 0.42
	TweenService:Create(bg, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(bgStuds, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		ImageTransparency = 1,
	}):Play()
	TweenService:Create(logoImg, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		ImageTransparency = 1,
	}):Play()
	TweenService:Create(logoWrap, TweenInfo.new(fadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.new(0.5, 0, 0.30, 0),
	}):Play()
	TweenService:Create(barOuter, TweenInfo.new(fadeTime * 0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(barFill, TweenInfo.new(fadeTime * 0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(pctLbl, TweenInfo.new(fadeTime * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		TextTransparency = 1,
	}):Play()
	TweenService:Create(statusLbl, TweenInfo.new(fadeTime * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		TextTransparency = 1,
	}):Play()
	if skipBtn.Visible then
		TweenService:Create(skipScale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = 0.01,
		}):Play()
	end
	for _, st in ipairs(bgStars) do
		TweenService:Create(st.Img, TweenInfo.new(fadeTime * 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			ImageTransparency = 1,
		}):Play()
	end
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("UIStroke") then
			TweenService:Create(d, TweenInfo.new(fadeTime * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Transparency = 1,
			}):Play()
		end
	end

	task.delay(fadeTime + 0.06, function()
		if gui.Parent then
			gui:Destroy()
		end
	end)
end

skipBtn.MouseButton1Click:Connect(function()
	if skipRevealed and not dismissed then
		pcall(function()
			local s = Instance.new("Sound")
			s.SoundId = "rbxasset://sounds/clickfast.wav"
			s.Volume = 0.28
			s.PlaybackSpeed = 1.2
			s.Parent = SoundService
			s:Play()
			game:GetService("Debris"):AddItem(s, 1.0)
		end)
		dismissLoadingScreen()
	end
end)

-- Smooth 60fps floating logo, drifting stars, progress interpolation, & 75% SKIP unlock!
floatConn = RunService.RenderStepped:Connect(function(dt)
	if dismissed then return end
	local elapsed = os.clock() - startTime

	-- Floating bob + gentle sway on the ROLL HEROES DEFENSE game title!
	local bobY = math.sin(elapsed * 2.35) * 14
	local swayRot = math.sin(elapsed * 1.45) * 2.1
	logoWrap.Position = UDim2.new(0.5, 0, 0.39, bobY)
	logoImg.Rotation = swayRot

	-- Gentle upward drifting background stars
	for _, st in ipairs(bgStars) do
		local ny = (st.BaseY - elapsed * st.SpeedY) % 1.0
		local nx = st.BaseX + math.sin(elapsed * 1.2 + st.Phase) * 0.015
		st.Img.Position = UDim2.fromScale(nx, ny)
		st.Img.ImageTransparency = 0.42 + math.sin(elapsed * 3.0 + st.Phase) * 0.25
	end

	-- Cap visual fill by both real PreloadAsync progress AND smooth minimum display pacing
	local timeCap = math.clamp(elapsed / MIN_DISPLAY_SECONDS, 0, 1)
	local targetProg = math.min(realProgress, timeCap)
	displayProgress = math.min(targetProg, displayProgress + math.max(0.08, (targetProg - displayProgress) * 7.5) * dt)

	local shownPct = math.clamp(math.floor(displayProgress * 100 + 0.5), 0, 100)
	barFill.Size = UDim2.fromScale(math.max(0.02, displayProgress), 1)
	pctLbl.Text = tostring(shownPct) .. "%"
	statusLbl.Text = if shownPct >= 100
		then "Ready!"
		else string.format("Loading Assets... (%d / %d)", math.min(loadedCount, totalCount), math.max(1, totalCount))

	-- Unlock & pop in the green stud SKIP button at >= 75%!
	if not skipRevealed and displayProgress >= 0.75 then
		skipRevealed = true
		skipBtn.Visible = true
		skipScale.Scale = 0.2
		TweenService:Create(skipScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0,
		}):Play()
	end

	-- Auto-dismiss smoothly shortly after reaching 100%
	if displayProgress >= 0.999 and realProgress >= 1 then
		task.delay(0.32, dismissLoadingScreen)
		if floatConn then
			floatConn:Disconnect()
			floatConn = nil
		end
	end
end)

-- ============================================================
-- ASYNC REAL ASSET PRELOADING QUEUE
-- ============================================================
task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local preloadList: { any } = {}
	for _, id in ipairs(CORE_ASSET_IDS) do
		table.insert(preloadList, id)
	end

	-- Gather World textures, meshes, decals, sky, & audio for genuine preloading
	local world = Workspace:FindFirstChild("World")
	if world then
		local cap = 160
		for _, desc in ipairs(world:GetDescendants()) do
			if #preloadList >= #CORE_ASSET_IDS + cap then break end
			if desc:IsA("MeshPart") or desc:IsA("Decal") or desc:IsA("Texture") or desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Sound") then
				table.insert(preloadList, desc)
			end
		end
	end

	local bgm = SoundService:FindFirstChild("BGMPlaylist")
	if bgm then
		for _, s in ipairs(bgm:GetChildren()) do
			if s:IsA("Sound") then
				table.insert(preloadList, s)
			end
		end
	end

	totalCount = math.max(1, #preloadList)
	local batchSize = 8
	for i = 1, #preloadList, batchSize do
		if dismissed then return end
		local batch = {}
		for j = i, math.min(#preloadList, i + batchSize - 1) do
			table.insert(batch, preloadList[j])
		end
		pcall(function()
			ContentProvider:PreloadAsync(batch)
		end)
		loadedCount = math.min(totalCount, i + batchSize - 1)
		realProgress = loadedCount / totalCount
		task.wait()
	end

	loadedCount = totalCount
	realProgress = 1
end)
