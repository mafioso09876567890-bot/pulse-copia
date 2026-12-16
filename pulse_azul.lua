-- Copia visual experimental: Pulse Hub, creditos ao criador original.
-- O painel real ainda e baixado do servidor original.
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
local containers, seen, active = {}, {}, {}
local blue = Color3.fromRGB(28, 112, 255)
local white = Color3.fromRGB(231, 241, 255)

local function addContainer(container)
    if container and not table.find(containers, container) then
        table.insert(containers, container)
    end
end
addContainer(player and player:FindFirstChildOfClass("PlayerGui"))
pcall(function() addContainer(CoreGui) end)
pcall(function() if type(gethui) == "function" then addContainer(gethui()) end end)

-- Only consider ScreenGuis created after this script starts.
for _, container in ipairs(containers) do
    pcall(function()
        for _, obj in ipairs(container:GetDescendants()) do
            if obj:IsA("ScreenGui") then seen[obj] = true end
        end
    end)
end

local function isPulse(gui)
    if string.find(string.lower(gui.Name), "pulse", 1, true) then return true end
    local ok, descendants = pcall(function() return gui:GetDescendants() end)
    if not ok then return false end
    for _, obj in ipairs(descendants) do
        if string.find(string.lower(obj.Name), "pulse", 1, true) then return true end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local text = string.lower(obj.Text or "")
            if string.find(text, "pulse", 1, true) then return true end
        end
    end
    return false
end

local function shade(color)
    if color == Color3.fromRGB(8, 25, 54) or color == Color3.fromRGB(14, 43, 88) or color == Color3.fromRGB(23, 77, 157) or color == blue then return color end
    local brightness = color.R * 0.299 + color.G * 0.587 + color.B * 0.114
    if brightness < 0.13 then return Color3.fromRGB(8, 25, 54) end
    if brightness < 0.34 then return Color3.fromRGB(14, 43, 88) end
    if brightness < 0.62 then return Color3.fromRGB(23, 77, 157) end
    return blue
end

local function setColor(obj, prop, color)
    if obj[prop] ~= color then obj[prop] = color end
end

local function recolor(obj)
    pcall(function()
        if obj:IsA("GuiObject") and obj.BackgroundTransparency < 1 then
            setColor(obj, "BackgroundColor3", shade(obj.BackgroundColor3))
        end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            setColor(obj, "TextColor3", white)
        end
        if obj:IsA("UIStroke") then setColor(obj, "Color", blue) end
        if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            local c = obj.ImageColor3
            local hi, lo = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
            if hi - lo > 0.20 then setColor(obj, "ImageColor3", blue) end
        end
        if obj:IsA("UIGradient") then
            local points = {}
            for _, point in ipairs(obj.Color.Keypoints) do
                table.insert(points, ColorSequenceKeypoint.new(point.Time, shade(point.Value)))
            end
            obj.Color = ColorSequence.new(points)
        end
    end)
end

local function activate(gui)
    if active[gui] then return end
    active[gui] = true
    recolor(gui)
    for _, obj in ipairs(gui:GetDescendants()) do recolor(obj) end
    gui.DescendantAdded:Connect(function(obj) task.defer(recolor, obj) end)
    task.spawn(function()
        while gui.Parent do
            task.wait(2)
            pcall(function()
                for _, obj in ipairs(gui:GetDescendants()) do recolor(obj) end
            end)
        end
        active[gui] = nil
    end)
end

local function watch(gui)
    if not gui:IsA("ScreenGui") or seen[gui] then return end
    seen[gui] = true
    task.spawn(function()
        for _ = 1, 120 do
            if not gui.Parent then break end
            if isPulse(gui) then activate(gui); break end
            task.wait(0.5)
        end
    end)
end
for _, container in ipairs(containers) do
    pcall(function() container.DescendantAdded:Connect(watch) end)
end

loadstring(game:HttpGet("https://raw.githubusercontent.com/mafioso09876567890-bot/pulse-copia/main/pulse.lua"))()
