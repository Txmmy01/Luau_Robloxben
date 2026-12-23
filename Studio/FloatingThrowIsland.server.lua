--[[
    FLOATING THROW ISLAND - procedural Roblox map
    Place this Script in ServerScriptService and press Play.
    Re-running safely replaces only the generated map folder.
]]

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")

local MAP_NAME = "FloatingThrowIsland"
local old = Workspace:FindFirstChild(MAP_NAME)
if old then old:Destroy() end

local map = Instance.new("Folder")
map.Name = MAP_NAME
map.Parent = Workspace

local folders = {}
for _, name in ipairs({"Island", "Plots", "ThrowCourse", "Shops", "Leaderboards", "Decor", "Gameplay"}) do
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = map
    folders[name] = f
end

local C = {
    grassA = Color3.fromRGB(111, 202, 72),
    grassB = Color3.fromRGB(83, 169, 57),
    grassEdge = Color3.fromRGB(68, 148, 48),
    dirt = Color3.fromRGB(126, 78, 45),
    dirtLight = Color3.fromRGB(151, 94, 52),
    wood = Color3.fromRGB(115, 67, 37),
    woodLight = Color3.fromRGB(164, 105, 57),
    path = Color3.fromRGB(75, 166, 65),
    pathLight = Color3.fromRGB(92, 188, 74),
    orange = Color3.fromRGB(255, 139, 34),
    gold = Color3.fromRGB(255, 197, 55),
    cream = Color3.fromRGB(255, 245, 220),
    purple = Color3.fromRGB(132, 72, 196),
    red = Color3.fromRGB(220, 57, 57),
    dark = Color3.fromRGB(35, 29, 27),
    metal = Color3.fromRGB(190, 202, 211),
}

local function part(parent, name, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local function block(parent, name, x, y, z, sx, sy, sz, color, material)
    return part(parent, name, Vector3.new(sx, sy, sz), CFrame.new(x, y, z), color, material)
end

local function labelOnPart(target, text, textColor, face, size)
    local gui = Instance.new("SurfaceGui")
    gui.Name = "SignSurface"
    gui.Face = face or Enum.NormalId.Front
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 45
    gui.Parent = target
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBlack
    label.Text = text
    label.TextColor3 = textColor or C.cream
    label.TextScaled = true
    label.TextWrapped = true
    label.Parent = gui
    local stroke = Instance.new("UIStroke")
    stroke.Color = C.dark
    stroke.Thickness = 2
    stroke.Parent = label
    return gui
end

local function addPrompt(target, action, object, hold)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = action
    prompt.ObjectText = object
    prompt.HoldDuration = hold or 0.25
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = target
    return prompt
end

-- Lighting and sky
Lighting.ClockTime = 14
Lighting.Brightness = 2.4
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.32
Lighting.Ambient = Color3.fromRGB(145, 170, 190)
Lighting.OutdoorAmbient = Color3.fromRGB(175, 198, 215)
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.5

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Density = 0.22
atmosphere.Offset = 0.15
atmosphere.Color = Color3.fromRGB(199, 230, 255)
atmosphere.Decay = Color3.fromRGB(116, 174, 218)
atmosphere.Glare = 0.12
atmosphere.Haze = 1.1
atmosphere.Parent = Lighting

local bloom = Lighting:FindFirstChild("MapBloom") or Instance.new("BloomEffect")
bloom.Name = "MapBloom"
bloom.Intensity = 0.22
bloom.Size = 24
bloom.Threshold = 1.8
bloom.Parent = Lighting

local colorFx = Lighting:FindFirstChild("MapColorCorrection") or Instance.new("ColorCorrectionEffect")
colorFx.Name = "MapColorCorrection"
colorFx.Saturation = 0.12
colorFx.Contrast = 0.08
colorFx.Brightness = 0.025
colorFx.Parent = Lighting

-- Floating square island: top surface and layered earth sides
local TOP_Y = 24
local HALF_X, HALF_Z = 110, 88
block(folders.Island, "IslandGrassFoundation", 0, TOP_Y - 2, 0, 220, 4, 176, C.grassEdge, Enum.Material.Grass)

-- Checkerboard grass surface, 10-stud tiles
for ix = 0, 21 do
    for iz = 0, 16 do
        local x = -105 + ix * 10
        local z = -83 + iz * 10
        local color = ((ix + iz) % 2 == 0) and C.grassA or C.grassB
        block(folders.Island, string.format("GrassTile_%02d_%02d", ix, iz), x, TOP_Y + 0.15, z, 10, 0.35, 10, color, Enum.Material.Grass)
    end
end

-- Brown blocky cliff walls around all four sides
for layer = 0, 4 do
    local y = TOP_Y - 5 - layer * 4
    local height = 4.1
    for x = -105, 105, 10 do
        local tint = ((math.floor((x + 105) / 10) + layer) % 3 == 0) and C.dirtLight or C.dirt
        block(folders.Island, "NorthEarthBlock", x, y, -88, 10, height, 5, tint, Enum.Material.Ground)
        block(folders.Island, "SouthEarthBlock", x, y, 88, 10, height, 5, tint, Enum.Material.Ground)
    end
    for z = -78, 78, 10 do
        local tint = ((math.floor((z + 78) / 10) + layer) % 3 == 0) and C.dirtLight or C.dirt
        block(folders.Island, "WestEarthBlock", -110, y, z, 5, height, 10, tint, Enum.Material.Ground)
        block(folders.Island, "EastEarthBlock", 110, y, z, 5, height, 10, tint, Enum.Material.Ground)
    end
end

-- Hanging grass tufts around the rim
for x = -100, 100, 20 do
    for _, z in ipairs({-88, 88}) do
        block(folders.Island, "HangingGrassTuft", x, TOP_Y - 1.7, z, 4, 2.8, 3, C.grassA, Enum.Material.Grass)
    end
end
for z = -78, 78, 20 do
    for _, x in ipairs({-110, 110}) do
        block(folders.Island, "HangingGrassTuft", x, TOP_Y - 1.7, z, 3, 2.8, 4, C.grassA, Enum.Material.Grass)
    end
end

-- Path to the throw point, centered behind the plots
for i = 0, 10 do
    local z = 2 - i * 7
    local width = 24 - i * 0.45
    local tileColor = (i % 2 == 0) and C.path or C.pathLight
    block(folders.ThrowCourse, "RunwaySegment_" .. i, 0, TOP_Y + 0.42, z - 3.5, width, 0.45, 7, tileColor, Enum.Material.Grass)
end
-- Course borders
for side = -1, 1, 2 do
    block(folders.ThrowCourse, "PathBorder_" .. side, side * 13, TOP_Y + 0.55, -32, 1.2, 0.7, 76, C.grassEdge, Enum.Material.SmoothPlastic)
end

-- Orange throw line and prominent readable floor text
local throwLine = block(folders.ThrowCourse, "OrangeThrowLine", 0, TOP_Y + 0.72, 8, 82, 0.28, 1.5, C.orange, Enum.Material.Neon)
local throwText = block(folders.ThrowCourse, "ThrowTextPlate", 0, TOP_Y + 0.75, 12, 24, 0.12, 5, C.dark, Enum.Material.SmoothPlastic)
local floorGui = Instance.new("SurfaceGui")
floorGui.Face = Enum.NormalId.Top
floorGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
floorGui.PixelsPerStud = 55
floorGui.Parent = throwText
local floorLabel = Instance.new("TextLabel")
floorLabel.BackgroundTransparency = 1
floorLabel.Size = UDim2.fromScale(1, 1)
floorLabel.Font = Enum.Font.GothamBlack
floorLabel.Text = "WERFEN"
floorLabel.TextScaled = true
floorLabel.TextColor3 = C.orange
floorLabel.Parent = floorGui

-- Four player plots, side by side, fenced independently
local plotCenters = {-78, -26, 26, 78}
local plotWidth, plotDepth = 46, 36
for index, centerX in ipairs(plotCenters) do
    local plot = Instance.new("Model")
    plot.Name = "PlayerPlot_" .. index
    plot.Parent = folders.Plots
    local x0, z0 = centerX, 51

    -- Checkerboard floor within plot
    for tx = 0, 4 do
        for tz = 0, 3 do
            local tileColor = ((tx + tz) % 2 == 0) and C.grassA or Color3.fromRGB(133, 216, 91)
            block(plot, "PlotGrass_" .. tx .. "_" .. tz, x0 - 20 + tx * 10, TOP_Y + 0.48, z0 - 15 + tz * 10, 10, 0.38, 9, tileColor, Enum.Material.Grass)
        end
    end

    local fenceY = TOP_Y + 2.2
    local frontZ, backZ = z0 + plotDepth / 2, z0 - plotDepth / 2
    local leftX, rightX = x0 - plotWidth / 2, x0 + plotWidth / 2
    -- Fence rails on all four sides
    for _, z in ipairs({frontZ, backZ}) do
        block(plot, "FenceTopRail", x0, fenceY + 1.1, z, plotWidth, 0.8, 0.8, C.wood, Enum.Material.WoodPlanks)
        block(plot, "FenceBottomRail", x0, fenceY - 0.6, z, plotWidth, 0.65, 0.65, C.woodLight, Enum.Material.Wood)
        for px = leftX, rightX, 7.5 do
            block(plot, "FencePost", px, fenceY, z, 1.15, 4.2, 1.15, C.wood, Enum.Material.Wood)
        end
    end
    for _, x in ipairs({leftX, rightX}) do
        block(plot, "FenceSideTopRail", x, fenceY + 1.1, z0, 0.8, 0.8, plotDepth, C.wood, Enum.Material.WoodPlanks)
        block(plot, "FenceSideBottomRail", x, fenceY - 0.6, z0, 0.65, 0.65, plotDepth, C.woodLight, Enum.Material.Wood)
        for pz = backZ, frontZ, 7 do
            block(plot, "FencePost", x, fenceY, pz, 1.15, 4.2, 1.15, C.wood, Enum.Material.Wood)
        end
    end
    -- Decorative diagonal braces at corners
    for _, sx in ipairs({-1, 1}) do
        for _, sz in ipairs({-1, 1}) do
            local brace = block(plot, "DiagonalFenceBrace", x0 + sx * 17, fenceY, z0 + sz * 12, 0.65, 3.2, 0.65, C.woodLight, Enum.Material.Wood)
            brace.CFrame = brace.CFrame * CFrame.Angles(0, 0, math.rad(32 * sx))
        end
    end

    local plotSign = block(plot, "PlotNumberSign", x0, TOP_Y + 4.2, frontZ + 0.8, 8, 3, 0.6, C.wood, Enum.Material.WoodPlanks)
    labelOnPart(plotSign, "PLOT " .. index, C.gold, Enum.NormalId.Front)

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "PlotSpawn_" .. index
    spawn.Size = Vector3.new(6, 0.7, 6)
    spawn.CFrame = CFrame.new(x0, TOP_Y + 0.9, z0 + 5)
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Material = Enum.Material.SmoothPlastic
    spawn.Color = Color3.fromRGB(235, 245, 224)
    spawn.Transparency = 0.18
    spawn.Parent = plot
end

-- Leaderboard boards along the back-left edge
local boardData = {
    {name = "TopSpieler", title = "TOP SPIELER", x = -91},
    {name = "TopGeld", title = "TOP GELD", x = -72},
    {name = "TopWuerfe", title = "TOP WÜRFE", x = -53},
}
for _, data in ipairs(boardData) do
    local model = Instance.new("Model")
    model.Name = data.name
    model.Parent = folders.Leaderboards
    local board = block(model, "WoodenLeaderboardFrame", data.x, TOP_Y + 9, -64, 15, 17, 2, C.wood, Enum.Material.WoodPlanks)
    local screen = block(model, "LeaderboardDisplay", data.x, TOP_Y + 9.2, -62.85, 13.2, 14.8, 0.35, C.dark, Enum.Material.Slate)
    labelOnPart(screen, data.title .. "\n\n1. ---\n2. ---\n3. ---", C.gold, Enum.NormalId.Front)
    for _, px in ipairs({data.x - 6, data.x + 6}) do
        block(model, "BoardLeg", px, TOP_Y + 2.5, -64, 1.4, 8, 1.4, C.wood, Enum.Material.Wood)
    end
end

-- Striped canopy shop helper
local function makeShop(name, center, roofColor, signText)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = folders.Shops
    local x, z = center.X, center.Z
    block(model, "ShopCounter", x, TOP_Y + 2, z, 15, 3, 7, C.wood, Enum.Material.WoodPlanks)
    block(model, "CounterTop", x, TOP_Y + 3.7, z, 16, 0.5, 8, C.woodLight, Enum.Material.Wood)
    for _, dx in ipairs({-6.5, 6.5}) do
        block(model, "CanopyPost", x + dx, TOP_Y + 7, z - 1, 0.8, 7, 0.8, C.wood, Enum.Material.Wood)
    end
    block(model, "CanopyRoofBase", x, TOP_Y + 10.6, z - 1, 18, 1, 10, C.cream, Enum.Material.SmoothPlastic)
    for stripe = -4, 4 do
        local stripePart = block(model, "CanopyStripe", x + stripe * 2, TOP_Y + 11.15, z - 1, 1.9, 0.25, 10, (stripe % 2 == 0) and roofColor or C.cream, Enum.Material.SmoothPlastic)
        stripePart.CanCollide = false
    end
    local sign = block(model, "ShopSign", x, TOP_Y + 5, z - 4.8, 10, 3, 0.6, C.dark, Enum.Material.SmoothPlastic)
    labelOnPart(sign, signText, C.gold, Enum.NormalId.Front)
    local promptPart = block(model, "ShopInteraction", x, TOP_Y + 4.1, z, 2, 1, 2, C.gold, Enum.Material.Neon)
    promptPart.Transparency = 1
    promptPart.CanCollide = false
    addPrompt(promptPart, "Öffnen", signText, 0.2)
    return model
end

makeShop("VioletStripedShop", Vector3.new(-37, 0, -61), C.purple, "PET-SHOP")
makeShop("RedStripedShop", Vector3.new(39, 0, -61), C.red, "UPGRADES")

-- Mysterious black relic on a purple plinth
local relic = Instance.new("Model")
relic.Name = "MysteryRelic"
relic.Parent = folders.Shops
block(relic, "PurplePedestalBase", 70, TOP_Y + 1.2, -61, 10, 2.2, 10, C.purple, Enum.Material.Neon)
block(relic, "PurplePedestalTop", 70, TOP_Y + 2.5, -61, 8, 0.6, 8, Color3.fromRGB(177, 115, 235), Enum.Material.SmoothPlastic)
local orb = part(relic, "DarkMysteryObject", Vector3.new(4.5, 5, 4.5), CFrame.new(70, TOP_Y + 6, -61), Color3.fromRGB(18, 17, 25), Enum.Material.Slate, Enum.PartType.Ball)
local orbLight = Instance.new("PointLight")
orbLight.Color = C.purple
orbLight.Brightness = 1.2
orbLight.Range = 14
orbLight.Parent = orb
addPrompt(orb, "Untersuchen", "Mysteriöses Artefakt", 0.6)

-- Treasure chest with gold trim
local chest = Instance.new("Model")
chest.Name = "GoldenTreasureChest"
chest.Parent = folders.Shops
block(chest, "ChestBody", 91, TOP_Y + 2, -61, 12, 4, 8, Color3.fromRGB(132, 75, 31), Enum.Material.WoodPlanks)
block(chest, "ChestGoldBandFront", 91, TOP_Y + 2, -56.85, 1.3, 4.1, 0.35, C.gold, Enum.Material.Metal)
block(chest, "ChestGoldBandLeft", 85, TOP_Y + 2, -61, 0.35, 4.1, 8, C.gold, Enum.Material.Metal)
block(chest, "ChestGoldBandRight", 97, TOP_Y + 2, -61, 0.35, 4.1, 8, C.gold, Enum.Material.Metal)
local lid = part(chest, "ChestLid", Vector3.new(12, 2, 8), CFrame.new(91, TOP_Y + 5, -61), Color3.fromRGB(151, 88, 37), Enum.Material.WoodPlanks)
local clasp = block(chest, "ChestClasp", 91, TOP_Y + 3, -56.6, 1.7, 2.1, 0.45, C.gold, Enum.Material.Metal)
addPrompt(clasp, "Öffnen", "Schatztruhe", 0.5)

-- Blocky trees and shrubs; kept to outer sides of the course
local function makeTree(x, z, scale)
    local model = Instance.new("Model")
    model.Name = "BlockyTree"
    model.Parent = folders.Decor
    block(model, "TreeTrunk", x, TOP_Y + 2.4 * scale, z, 1.8 * scale, 4.8 * scale, 1.8 * scale, C.wood, Enum.Material.Wood)
    block(model, "LeafLower", x, TOP_Y + 5.3 * scale, z, 6 * scale, 4 * scale, 6 * scale, Color3.fromRGB(67, 166, 69), Enum.Material.Grass)
    block(model, "LeafUpper", x, TOP_Y + 8 * scale, z, 4.5 * scale, 4 * scale, 4.5 * scale, Color3.fromRGB(92, 194, 75), Enum.Material.Grass)
    block(model, "LeafSide", x + 2.2 * scale, TOP_Y + 6.3 * scale, z + 0.3 * scale, 3.5 * scale, 3.5 * scale, 3.5 * scale, Color3.fromRGB(78, 181, 70), Enum.Material.Grass)
end

for _, z in ipairs({-8, -23, -39, -53, -72}) do
    makeTree(-23, z, 0.75)
    makeTree(23, z, 0.75)
end
for _, data in ipairs({
    {-98, -22}, {-96, 7}, {98, -20}, {98, 9}, {-97, 69}, {97, 68},
    {-47, -77}, {-12, -77}, {18, -77}, {51, -77}
}) do
    makeTree(data[1], data[2], 0.65)
end

-- Small plants and colorful flowers around edges
for i = 1, 28 do
    local x = -96 + ((i * 37) % 192)
    local z = -78 + ((i * 23) % 150)
    if math.abs(x) > 31 or z > 18 then
        local plant = block(folders.Decor, "LeafyPlant", x, TOP_Y + 1.1, z, 1.2, 2.2, 1.2, Color3.fromRGB(42, 142, 54), Enum.Material.Grass)
        plant.CFrame = plant.CFrame * CFrame.Angles(0, math.rad(i * 29), math.rad((i % 3 - 1) * 12))
        local flowerColor = ({Color3.fromRGB(255, 220, 76), Color3.fromRGB(255, 120, 166), Color3.fromRGB(255, 255, 245)})[(i % 3) + 1]
        part(folders.Decor, "Flower", Vector3.new(0.9, 0.9, 0.9), CFrame.new(x, TOP_Y + 2.3, z), flowerColor, Enum.Material.Neon, Enum.PartType.Ball)
    end
end

-- Decorative stones
for i = 1, 18 do
    local x = -100 + ((i * 43) % 200)
    local z = -75 + ((i * 31) % 145)
    if math.abs(x) > 35 then
        local rock = part(folders.Decor, "RoundedDecorativeStone", Vector3.new(2.4, 1.5, 2), CFrame.new(x, TOP_Y + 1, z) * CFrame.Angles(0, math.rad(i * 17), math.rad(12)), Color3.fromRGB(139, 151, 145), Enum.Material.Slate, Enum.PartType.Ball)
        rock.Size = Vector3.new(2.4, 1.5, 2)
    end
end

-- Small training stations with metallic weights
for _, x in ipairs({-96, 96}) do
    local station = Instance.new("Model")
    station.Name = "TrainingWeights"
    station.Parent = folders.Decor
    block(station, "WeightBar", x, TOP_Y + 3, 37, 9, 0.45, 0.45, C.metal, Enum.Material.Metal)
    for side = -1, 1, 2 do
        local weight = part(station, "SilverWeight", Vector3.new(1.7, 3.4, 3.4), CFrame.new(x + side * 3.2, TOP_Y + 3, 37), C.metal, Enum.Material.Metal, Enum.PartType.Cylinder)
        weight.CFrame = weight.CFrame * CFrame.Angles(0, 0, math.rad(90))
    end
    block(station, "WeightStand", x, TOP_Y + 1, 37, 10, 1, 2, C.wood, Enum.Material.WoodPlanks)
end

-- Player-facing instruction banner
local function setupPlayerGui(player)
    local playerGui = player:WaitForChild("PlayerGui")
    local existing = playerGui:FindFirstChild("ThrowIslandHUD")
    if existing then existing:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "ThrowIslandHUD"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = playerGui

    local banner = Instance.new("TextLabel")
    banner.Name = "InstructionBanner"
    banner.AnchorPoint = Vector2.new(0.5, 0)
    banner.Position = UDim2.new(0.5, 0, 0, 18)
    banner.Size = UDim2.new(0.62, 0, 0, 62)
    banner.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
    banner.BackgroundTransparency = 0.22
    banner.Text = "Gehe zur Wurf-Linie!"
    banner.TextColor3 = Color3.fromRGB(255, 255, 255)
    banner.TextScaled = true
    banner.Font = Enum.Font.GothamBlack
    banner.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = banner
    local stroke = Instance.new("UIStroke")
    stroke.Color = C.orange
    stroke.Thickness = 2
    stroke.Transparency = 0.12
    stroke.Parent = banner
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 12)
    padding.Parent = banner
end

Players.PlayerAdded:Connect(setupPlayerGui)
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayerGui, player)
end

-- Keep all decorative prompts functional with a simple confirmation message
local function notify(player, message)
    local playerGui = player:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end
    local gui = playerGui:FindFirstChild("ThrowIslandHUD")
    local banner = gui and gui:FindFirstChild("InstructionBanner")
    if banner then
        local original = banner.Text
        banner.Text = message
        task.delay(2.5, function()
            if banner and banner.Parent then banner.Text = original end
        end)
    end
end

for _, prompt in ipairs(map:GetDescendants()) do
    if prompt:IsA("ProximityPrompt") then
        prompt.Triggered:Connect(function(player)
            notify(player, prompt.ObjectText .. " – bald verfügbar!")
        end)
    end
end

print("Floating Throw Island generated successfully in Workspace/" .. MAP_NAME)
