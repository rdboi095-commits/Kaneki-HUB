--[[
    CAUSA HUB v2.0
    Full-featured script hub with autofarm, random tools, and Pain branding
    Asset ID: 108083060527602
    Compatible: Synapse X, Krnl, Fluxus, Delta, Codex, Solara
]]

--// Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

--// Config
local CONFIG = {
    Name = "CAUSA HUB",
    Version = "v2.0",
    Theme = "Akatsuki",
    Accent = Color3.fromRGB(200, 30, 30),
    ToggleKey = Enum.KeyCode.RightShift,
    SaveFolder = "CausaHub",
    AutoSave = true,
    IconSize = 52,
    HubSize = UDim2.new(0, 600, 0, 420),
    AssetID = "rbxassetid://108083060527602"
}

--// Themes
local THEMES = {
    Akatsuki = {
        Background = Color3.fromRGB(12, 12, 12),
        Secondary = Color3.fromRGB(22, 22, 22),
        Accent = Color3.fromRGB(200, 30, 30),
        Text = Color3.fromRGB(240, 240, 240),
        TextDark = Color3.fromRGB(140, 140, 140),
        ImageStroke = Color3.fromRGB(200, 30, 30)
    },
    Dark = {
        Background = Color3.fromRGB(25, 25, 25),
        Secondary = Color3.fromRGB(35, 35, 35),
        Accent = Color3.fromRGB(88, 101, 242),
        Text = Color3.fromRGB(240, 240, 240),
        TextDark = Color3.fromRGB(150, 150, 150),
        ImageStroke = Color3.fromRGB(88, 101, 242)
    },
    Midnight = {
        Background = Color3.fromRGB(15, 15, 25),
        Secondary = Color3.fromRGB(25, 25, 40),
        Accent = Color3.fromRGB(120, 80, 255),
        Text = Color3.fromRGB(230, 230, 255),
        TextDark = Color3.fromRGB(120, 120, 160),
        ImageStroke = Color3.fromRGB(120, 80, 255)
    },
    Blood = {
        Background = Color3.fromRGB(20, 10, 10),
        Secondary = Color3.fromRGB(35, 15, 15),
        Accent = Color3.fromRGB(220, 50, 50),
        Text = Color3.fromRGB(255, 230, 230),
        TextDark = Color3.fromRGB(160, 100, 100),
        ImageStroke = Color3.fromRGB(220, 50, 50)
    },
    Ocean = {
        Background = Color3.fromRGB(10, 20, 30),
        Secondary = Color3.fromRGB(15, 30, 45),
        Accent = Color3.fromRGB(0, 170, 255),
        Text = Color3.fromRGB(220, 240, 255),
        TextDark = Color3.fromRGB(100, 140, 180),
        ImageStroke = Color3.fromRGB(0, 170, 255)
    }
}

local CurrentTheme = THEMES[CONFIG.Theme]

--// Utility
local function Tween(obj, info, props)
    TweenService:Create(obj, TweenInfo.new(info.Time or 0.3, info.EasingStyle or Enum.EasingStyle.Quint, info.EasingDirection or Enum.EasingDirection.Out), props):Play()
end

local function Roundify(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function Stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or CurrentTheme.Accent
    s.Thickness = thickness or 1.5
    s.Transparency = transparency or 0.5
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function MakeDraggable(obj, handle)
    local h = handle or obj
    local dragging, di, ds, sp
    h.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; ds = i.Position; sp = obj.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    h.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then di = i end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if i == di and dragging then
            local d = i.Position - ds
            obj.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)
end

--// Save System
local SaveSystem = {
    Folder = CONFIG.SaveFolder,
    File = CONFIG.SaveFolder .. "/config.json",
    IconFile = CONFIG.SaveFolder .. "/iconpos.json"
}

function SaveSystem:Init()
    if not isfolder(self.Folder) then makefolder(self.Folder) end
end

function SaveSystem:Save(data, file)
    local t = file or self.File
    local ok = pcall(function() writefile(t, HttpService:JSONEncode(data)) end)
    return ok
end

function SaveSystem:Load(file)
    local t = file or self.File
    if not isfile(t) then return nil end
    local ok, d = pcall(function() return HttpService:JSONDecode(readfile(t)) end)
    return ok and d or nil
end

--// Notifications
local function Notify(title, text, dur, ntype)
    dur = dur or 3; ntype = ntype or "Info"
    local colors = {Info = CurrentTheme.Accent, Success = Color3.fromRGB(80, 200, 120), Error = Color3.fromRGB(220, 80, 80), Warning = Color3.fromRGB(240, 180, 60)}
    local g = Instance.new("ScreenGui")
    g.Name = "CausaNotif"; g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; g.ResetOnSpawn = false; g.DisplayOrder = 999
    if gethui then g.Parent = gethui()
    elseif syn and syn.protect_gui then syn.protect_gui(g); g.Parent = CoreGui
    else g.Parent = LocalPlayer.PlayerGui end
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 300, 0, 75); f.Position = UDim2.new(1, 320, 1, -90)
    f.BackgroundColor3 = CurrentTheme.Secondary; f.BorderSizePixel = 0; f.Parent = g
    Roundify(f, 10); Stroke(f, colors[ntype], 2, 0.2)
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, 0); bar.BackgroundColor3 = colors[ntype]; bar.BorderSizePixel = 0; bar.Parent = f
    Roundify(bar, 2)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -20, 0, 24); t.Position = UDim2.new(0, 16, 0, 8)
    t.BackgroundTransparency = 1; t.Text = title; t.TextColor3 = CurrentTheme.Text
    t.TextSize = 14; t.Font = Enum.Font.GothamBold; t.TextXAlignment = Enum.TextXAlignment.Left; t.Parent = f
    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, -20, 0, 35); b.Position = UDim2.new(0, 16, 0, 34)
    b.BackgroundTransparency = 1; b.Text = text; b.TextColor3 = CurrentTheme.TextDark
    b.TextSize = 12; b.Font = Enum.Font.Gotham; b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextWrapped = true; b.Parent = f
    Tween(f, {Time = 0.4}, {Position = UDim2.new(1, -320, 1, -90)})
    task.delay(dur, function()
        Tween(f, {Time = 0.3}, {Position = UDim2.new(1, 320, 1, -90)})
        task.wait(0.35); g:Destroy()
    end)
end

--// GUI Parent
local function GetParent()
    if gethui then return gethui() end
    if syn and syn.protect_gui then
        local g = Instance.new("ScreenGui"); syn.protect_gui(g); g.Parent = CoreGui; return g
    end
    local g = Instance.new("ScreenGui"); g.Parent = LocalPlayer.PlayerGui; return g
end

local ScreenGui = GetParent()
ScreenGui.Name = "CausaHub"; ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false; ScreenGui.DisplayOrder = 998

SaveSystem:Init()

--// ============================================
--// PAIN ICON (Draggable + Toggleable)
--// ============================================
local savedIcon = SaveSystem:Load(SaveSystem.IconFile)
local iconPos = savedIcon and UDim2.new(savedIcon.X.Scale, savedIcon.X.Offset, savedIcon.Y.Scale, savedIcon.Y.Offset) or UDim2.new(0, 20, 0.5, -26)

local IconButton = Instance.new("ImageButton")
IconButton.Name = "CausaIcon"
IconButton.Size = UDim2.new(0, CONFIG.IconSize, 0, CONFIG.IconSize)
IconButton.Position = iconPos
IconButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
IconButton.BorderSizePixel = 0
IconButton.Image = CONFIG.AssetID
IconButton.ScaleType = Enum.ScaleType.Crop
IconButton.AutoButtonColor = false
IconButton.Parent = ScreenGui
Roundify(IconButton, 26)

local IconStroke = Stroke(IconButton, CurrentTheme.ImageStroke, 2.5, 0.2)

-- Glow effect
local Glow = Instance.new("ImageLabel")
Glow.Size = UDim2.new(1.5, 0, 1.5, 0); Glow.Position = UDim2.new(-0.25, 0, -0.25, 0)
Glow.BackgroundTransparency = 1; Glow.Image = CONFIG.AssetID
Glow.ImageTransparency = 0.92; Glow.ScaleType = Enum.ScaleType.Crop
Glow.Parent = IconButton
Roundify(Glow, 39)

task.spawn(function()
    while IconButton.Parent do
        Tween(Glow, {Time = 1.5}, {ImageTransparency = 0.97})
        task.wait(1.5)
        Tween(Glow, {Time = 1.5}, {ImageTransparency = 0.88})
        task.wait(1.5)
    end
end)

MakeDraggable(IconButton)
IconButton.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        local p = IconButton.Position
        SaveSystem:Save({X = {Scale = p.X.Scale, Offset = p.X.Offset}, Y = {Scale = p.Y.Scale, Offset = p.Y.Offset}}, SaveSystem.IconFile)
    end
end)

IconButton.MouseEnter:Connect(function()
    Tween(IconButton, {Time = 0.2}, {Size = UDim2.new(0, CONFIG.IconSize + 5, 0, CONFIG.IconSize + 5)})
    Tween(IconStroke, {Time = 0.2}, {Transparency = 0})
end)
IconButton.MouseLeave:Connect(function()
    Tween(IconButton, {Time = 0.2}, {Size = UDim2.new(0, CONFIG.IconSize, 0, CONFIG.IconSize)})
    Tween(IconStroke, {Time = 0.2}, {Transparency = 0.2})
end)

--// ============================================
--// MAIN WINDOW
--// ============================================
local Main = Instance.new("Frame")
Main.Name = "Main"; Main.Size = CONFIG.HubSize
Main.Position = UDim2.new(0.5, -300, 0.5, -210)
Main.BackgroundColor3 = CurrentTheme.Background; Main.BorderSizePixel = 0
Main.ClipsDescendants = true; Main.Visible = false; Main.Parent = ScreenGui
Roundify(Main, 14); Stroke(Main, CurrentTheme.Accent, 2, 0.4)

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 46); TopBar.BackgroundColor3 = CurrentTheme.Secondary
TopBar.BorderSizePixel = 0; TopBar.Parent = Main

local TopFix = Instance.new("Frame")
TopFix.Size = UDim2.new(1, 0, 0, 14); TopFix.Position = UDim2.new(0, 0, 1, -14)
TopFix.BackgroundColor3 = CurrentTheme.Secondary; TopFix.BorderSizePixel = 0; TopFix.Parent = TopBar

local TopIcon = Instance.new("ImageLabel")
TopIcon.Size = UDim2.new(0, 32, 0, 32); TopIcon.Position = UDim2.new(0, 12, 0.5, -16)
TopIcon.BackgroundTransparency = 1; TopIcon.Image = CONFIG.AssetID
TopIcon.ScaleType = Enum.ScaleType.Crop; TopIcon.Parent = TopBar
Roundify(TopIcon, 16)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0, 300, 1, 0); Title.Position = UDim2.new(0, 52, 0, 0)
Title.BackgroundTransparency = 1; Title.Text = CONFIG.Name .. "  " .. CONFIG.Version
Title.TextColor3 = CurrentTheme.Text; Title.TextSize = 16; Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left; Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 46, 0, 46); CloseBtn.Position = UDim2.new(1, -46, 0, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30); CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "×"; CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 24; CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 46, 0, 46); MinBtn.Position = UDim2.new(1, -92, 0, 0)
MinBtn.BackgroundColor3 = CurrentTheme.Secondary; MinBtn.BorderSizePixel = 0
MinBtn.Text = "—"; MinBtn.TextColor3 = CurrentTheme.TextDark
MinBtn.TextSize = 20; MinBtn.Font = Enum.Font.GothamBold; MinBtn.Parent = TopBar

MakeDraggable(Main, TopBar)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 150, 1, -46); Sidebar.Position = UDim2.new(0, 0, 0, 46)
Sidebar.BackgroundColor3 = CurrentTheme.Secondary; Sidebar.BorderSizePixel = 0; Sidebar.Parent = Main

local SideLine = Instance.new("Frame")
SideLine.Size = UDim2.new(0, 1, 1, 0); SideLine.Position = UDim2.new(1, 0, 0, 0)
SideLine.BackgroundColor3 = CurrentTheme.Accent; SideLine.BackgroundTransparency = 0.7
SideLine.BorderSizePixel = 0; SideLine.Parent = Sidebar

local TabScroll = Instance.new("ScrollingFrame")
TabScroll.Size = UDim2.new(1, -10, 1, -10); TabScroll.Position = UDim2.new(0, 5, 0, 5)
TabScroll.BackgroundTransparency = 1; TabScroll.BorderSizePixel = 0
TabScroll.ScrollBarThickness = 0; TabScroll.CanvasSize = UDim2.new(0, 0, 0, 0); TabScroll.Parent = Sidebar

local TabLayout = Instance.new("UIListLayout")
TabLayout.Padding = UDim.new(0, 5); TabLayout.SortOrder = Enum.SortOrder.LayoutOrder; TabLayout.Parent = TabScroll

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -150, 1, -46); Content.Position = UDim2.new(0, 150, 0, 46)
Content.BackgroundTransparency = 1; Content.Parent = Main

--// Framework
local Causa = {Tabs = {}, Flags = {}, CurrentTab = nil, Minimized = false}

function Causa:CreateTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36); btn.BackgroundColor3 = CurrentTheme.Background
    btn.BackgroundTransparency = 0.5; btn.BorderSizePixel = 0
    btn.Text = "  " .. (icon or "•") .. "  " .. name; btn.TextColor3 = CurrentTheme.TextDark
    btn.TextSize = 13; btn.Font = Enum.Font.GothamSemibold; btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.LayoutOrder = #self.Tabs + 1; btn.Parent = TabScroll; Roundify(btn, 6)
    
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -20, 1, -20); page.Position = UDim2.new(0, 10, 0, 10)
    page.BackgroundTransparency = 1; page.BorderSizePixel = 0; page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = CurrentTheme.Accent; page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false; page.Parent = Content
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = page
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)
    
    TabScroll.CanvasSize = UDim2.new(0, 0, 0, TabLayout.AbsoluteContentSize.Y)
    
    local tab = {Name = name, Button = btn, Page = page, Order = 0}
    btn.MouseButton1Click:Connect(function()
        for _, t in pairs(self.Tabs) do
            t.Page.Visible = false; t.Button.BackgroundColor3 = CurrentTheme.Background
            t.Button.BackgroundTransparency = 0.5; t.Button.TextColor3 = CurrentTheme.TextDark
        end
        page.Visible = true; btn.BackgroundColor3 = CurrentTheme.Accent
        btn.BackgroundTransparency = 0.75; btn.TextColor3 = CurrentTheme.Text
        self.CurrentTab = tab
    end)
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then
        page.Visible = true; btn.BackgroundColor3 = CurrentTheme.Accent
        btn.BackgroundTransparency = 0.75; btn.TextColor3 = CurrentTheme.Text; self.CurrentTab = tab
    end
    return tab
end

function Causa:CreateSection(tab, text)
    tab.Order += 1
    local s = Instance.new("TextLabel")
    s.Size = UDim2.new(1, 0, 0, 26); s.BackgroundTransparency = 1; s.Text = text
    s.TextColor3 = CurrentTheme.Accent; s.TextSize = 12; s.Font = Enum.Font.GothamBold
    s.TextXAlignment = Enum.TextXAlignment.Left; s.LayoutOrder = tab.Order; s.Parent = tab.Page
end

function Causa:CreateToggle(tab, cfg)
    cfg = cfg or {}; tab.Order += 1
    local flag = cfg.Flag or cfg.Text or "toggle"
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 34); f.BackgroundColor3 = CurrentTheme.Secondary
    f.BackgroundTransparency = 0.4; f.BorderSizePixel = 0; f.LayoutOrder = tab.Order
    f.Parent = tab.Page; Roundify(f, 6)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -55, 1, 0); l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1; l.Text = cfg.Text or "Toggle"; l.TextColor3 = CurrentTheme.Text
    l.TextSize = 13; l.Font = Enum.Font.Gotham; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 40, 0, 20); b.Position = UDim2.new(1, -50, 0.5, -10)
    b.BackgroundColor3 = cfg.Default and CurrentTheme.Accent or Color3.fromRGB(55, 55, 55)
    b.BorderSizePixel = 0; b.Text = ""; b.Parent = f; Roundify(b, 10)
    local k = Instance.new("Frame")
    k.Size = UDim2.new(0, 16, 0, 16)
    k.Position = cfg.Default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    k.BackgroundColor3 = Color3.fromRGB(255, 255, 255); k.BorderSizePixel = 0; k.Parent = b; Roundify(k, 8)
    local state = cfg.Default or false; self.Flags[flag] = state
    b.MouseButton1Click:Connect(function()
        state = not state; self.Flags[flag] = state
        Tween(b, {Time = 0.15}, {BackgroundColor3 = state and CurrentTheme.Accent or Color3.fromRGB(55, 55, 55)})
        Tween(k, {Time = 0.15}, {Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)})
        if cfg.Callback then cfg.Callback(state) end
        if CONFIG.AutoSave then self:SaveConfig() end
    end)
    return {Set = function(_, v) state = v; self.Flags[flag] = v
        b.BackgroundColor3 = v and CurrentTheme.Accent or Color3.fromRGB(55, 55, 55)
        k.Position = v and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        if cfg.Callback then cfg.Callback(v) end end, Get = function() return state end}
end

function Causa:CreateSlider(tab, cfg)
    cfg = cfg or {}; tab.Order += 1
    local flag = cfg.Flag or cfg.Text or "slider"; local min, max = cfg.Min or 0, cfg.Max or 100
    local inc = cfg.Increment or 1
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 50); f.BackgroundColor3 = CurrentTheme.Secondary
    f.BackgroundTransparency = 0.4; f.BorderSizePixel = 0; f.LayoutOrder = tab.Order
    f.Parent = tab.Page; Roundify(f, 6)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.7, 0, 0, 22); l.Position = UDim2.new(0, 12, 0, 5)
    l.BackgroundTransparency = 1; l.Text = cfg.Text or "Slider"; l.TextColor3 = CurrentTheme.Text
    l.TextSize = 13; l.Font = Enum.Font.Gotham; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f
    local vl = Instance.new("TextLabel")
    vl.Size = UDim2.new(0.3, -12, 0, 22); vl.Position = UDim2.new(0.7, 0, 0, 5)
    vl.BackgroundTransparency = 1; vl.Text = tostring(cfg.Default or min); vl.TextColor3 = CurrentTheme.Accent
    vl.TextSize = 13; vl.Font = Enum.Font.GothamBold; vl.TextXAlignment = Enum.TextXAlignment.Right; vl.Parent = f
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, -24, 0, 6); bg.Position = UDim2.new(0, 12, 1, -18)
    bg.BackgroundColor3 = Color3.fromRGB(50, 50, 50); bg.BorderSizePixel = 0; bg.Parent = f; Roundify(bg, 3)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(((cfg.Default or min) - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = CurrentTheme.Accent; fill.BorderSizePixel = 0; fill.Parent = bg; Roundify(fill, 3)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""; btn.Parent = bg
    local val = cfg.Default or min; self.Flags[flag] = val; local dragging = false
    local function update(i)
        local rel = math.clamp((i.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
        val = math.floor((min + (max - min) * rel) / inc + 0.5) * inc; val = math.clamp(val, min, max)
        vl.Text = tostring(val); fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
        self.Flags[flag] = val; if cfg.Callback then cfg.Callback(val) end
    end
    btn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; update(i) end end)
    UserInputService.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then update(i) end end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    return {Set = function(_, v) val = math.clamp(v, min, max); vl.Text = tostring(val)
        fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0); self.Flags[flag] = val
        if cfg.Callback then cfg.Callback(val) end end, Get = function() return val end}
end

function Causa:CreateButton(tab, cfg)
    cfg = cfg or {}; tab.Order += 1
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34); b.BackgroundColor3 = CurrentTheme.Accent
    b.BackgroundTransparency = 0.25; b.BorderSizePixel = 0; b.Text = cfg.Text or "Button"
    b.TextColor3 = CurrentTheme.Text; b.TextSize = 13; b.Font = Enum.Font.GothamSemibold
    b.LayoutOrder = tab.Order; b.Parent = tab.Page; Roundify(b, 6)
    b.MouseEnter:Connect(function() Tween(b, {Time = 0.15}, {BackgroundTransparency = 0}) end)
    b.MouseLeave:Connect(function() Tween(b, {Time = 0.15}, {BackgroundTransparency = 0.25}) end)
    b.MouseButton1Click:Connect(function() if cfg.Callback then cfg.Callback() end end)
    return b
end

function Causa:CreateDropdown(tab, cfg)
    cfg = cfg or {}; tab.Order += 1
    local flag = cfg.Flag or cfg.Text or "dropdown"; local opts = cfg.Options or {}
    local sel = cfg.Default or opts[1]
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 34); f.BackgroundColor3 = CurrentTheme.Secondary
    f.BackgroundTransparency = 0.4; f.BorderSizePixel = 0; f.ClipsDescendants = true
    f.LayoutOrder = tab.Order; f.Parent = tab.Page; Roundify(f, 6)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.5, 0, 0, 34); l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1; l.Text = cfg.Text or "Dropdown"; l.TextColor3 = CurrentTheme.Text
    l.TextSize = 13; l.Font = Enum.Font.Gotham; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f
    local sl = Instance.new("TextLabel")
    sl.Size = UDim2.new(0.5, -32, 0, 34); sl.Position = UDim2.new(0.5, 0, 0, 0)
    sl.BackgroundTransparency = 1; sl.Text = tostring(sel or "Select..."); sl.TextColor3 = CurrentTheme.Accent
    sl.TextSize = 13; sl.Font = Enum.Font.GothamBold; sl.TextXAlignment = Enum.TextXAlignment.Right; sl.Parent = f
    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 20, 0, 34); arrow.Position = UDim2.new(1, -24, 0, 0)
    arrow.BackgroundTransparency = 1; arrow.Text = "▼"; arrow.TextColor3 = CurrentTheme.TextDark
    arrow.TextSize = 10; arrow.Parent = f
    local of = Instance.new("Frame")
    of.Size = UDim2.new(1, 0, 0, #opts * 26); of.Position = UDim2.new(0, 0, 0, 34)
    of.BackgroundTransparency = 1; of.Parent = f
    local ol = Instance.new("UIListLayout"); ol.SortOrder = Enum.SortOrder.LayoutOrder; ol.Parent = of
    local expanded = false; self.Flags[flag] = sel
    for i, o in ipairs(opts) do
        local ob = Instance.new("TextButton")
        ob.Size = UDim2.new(1, 0, 0, 26); ob.BackgroundColor3 = CurrentTheme.Background
        ob.BackgroundTransparency = 0.3; ob.BorderSizePixel = 0; ob.Text = "   " .. tostring(o)
        ob.TextColor3 = CurrentTheme.TextDark; ob.TextSize = 12; ob.Font = Enum.Font.Gotham
        ob.TextXAlignment = Enum.TextXAlignment.Left; ob.LayoutOrder = i; ob.Parent = of
        ob.MouseButton1Click:Connect(function()
            sel = o; sl.Text = tostring(o); self.Flags[flag] = sel; expanded = false
            Tween(f, {Time = 0.2}, {Size = UDim2.new(1, 0, 0, 34)})
            if cfg.Callback then cfg.Callback(sel) end
        end)
    end
    local cb = Instance.new("TextButton")
    cb.Size = UDim2.new(1, 0, 0, 34); cb.BackgroundTransparency = 1; cb.Text = ""; cb.Parent = f
    cb.MouseButton1Click:Connect(function()
        expanded = not expanded
        Tween(f, {Time = 0.2}, {Size = expanded and UDim2.new(1, 0, 0, 34 + #opts * 26) or UDim2.new(1, 0, 0, 34)})
    end)
    return {Set = function(_, v) sel = v; sl.Text = tostring(v); self.Flags[flag] = v
        if cfg.Callback then cfg.Callback(v) end end, Get = function() return sel end}
end

function Causa:CreateTextbox(tab, cfg)
    cfg = cfg or {}; tab.Order += 1
    local flag = cfg.Flag or cfg.Text or "textbox"
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 34); f.BackgroundColor3 = CurrentTheme.Secondary
    f.BackgroundTransparency = 0.4; f.BorderSizePixel = 0; f.LayoutOrder = tab.Order
    f.Parent = tab.Page; Roundify(f, 6)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.4, 0, 1, 0); l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1; l.Text = cfg.Text or "Input"; l.TextColor3 = CurrentTheme.Text
    l.TextSize = 13; l.Font = Enum.Font.Gotham; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.6, -20, 0, 22); box.Position = UDim2.new(0.4, 8, 0.5, -11)
    box.BackgroundColor3 = CurrentTheme.Background; box.BorderSizePixel = 0; box.Text = cfg.Default or ""
    box.PlaceholderText = cfg.Placeholder or "Enter..."; box.TextColor3 = CurrentTheme.Text
    box.PlaceholderColor3 = CurrentTheme.TextDark; box.TextSize = 12; box.Font = Enum.Font.Gotham
    box.ClearTextOnFocus = false; box.Parent = f; Roundify(box, 4)
    self.Flags[flag] = box.Text
    box.FocusLost:Connect(function(ep) self.Flags[flag] = box.Text; if cfg.Callback then cfg.Callback(box.Text, ep) end end)
    return {Set = function(_, v) box.Text = v; self.Flags[flag] = v end, Get = function() return box.Text end}
end

function Causa:CreateKeybind(tab, cfg)
    cfg = cfg or {}; tab.Order += 1
    local flag = cfg.Flag or cfg.Text or "keybind"; local cur = cfg.Default or Enum.KeyCode.Unknown
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 34); f.BackgroundColor3 = CurrentTheme.Secondary
    f.BackgroundTransparency = 0.4; f.BorderSizePixel = 0; f.LayoutOrder = tab.Order
    f.Parent = tab.Page; Roundify(f, 6)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0.7, 0, 1, 0); l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1; l.Text = cfg.Text or "Keybind"; l.TextColor3 = CurrentTheme.Text
    l.TextSize = 13; l.Font = Enum.Font.Gotham; l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = f
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 90, 0, 22); b.Position = UDim2.new(1, -100, 0.5, -11)
    b.BackgroundColor3 = CurrentTheme.Background; b.BorderSizePixel = 0; b.Text = cur.Name
    b.TextColor3 = CurrentTheme.Accent; b.TextSize = 12; b.Font = Enum.Font.GothamBold
    b.Parent = f; Roundify(b, 4)
    self.Flags[flag] = cur.Name; local binding = false
    b.MouseButton1Click:Connect(function() binding = true; b.Text = "..." end)
    UserInputService.InputBegan:Connect(function(i, gp)
        if binding and i.UserInputType == Enum.UserInputType.Keyboard then
            cur = i.KeyCode; b.Text = cur.Name; self.Flags[flag] = cur.Name; binding = false
        elseif not binding and i.KeyCode == cur and not gp then
            if cfg.Callback then cfg.Callback(cur) end
        end
    end)
    return {Set = function(_, k) cur = k; b.Text = k.Name; self.Flags[flag] = k.Name end, Get = function() return cur end}
end

function Causa:SaveConfig() SaveSystem:Save(self.Flags) end
function Causa:LoadConfig()
    local d = SaveSystem:Load(); if d then for k, v in pairs(d) do self.Flags[k] = v end; return true end; return false
end

--// Icon Toggle
local hubVisible = false
local function ToggleHub()
    hubVisible = not hubVisible
    if hubVisible then
        Main.Visible = true; Main.Size = UDim2.new(0, 0, 0, 0)
        Tween(Main, {Time = 0.3}, {Size = CONFIG.HubSize})
        Tween(IconButton, {Time = 0.2}, {ImageTransparency = 0.5})
    else
        Tween(Main, {Time = 0.25}, {Size = UDim2.new(0, 0, 0, 0)})
        task.delay(0.25, function() Main.Visible = false; Tween(IconButton, {Time = 0.2}, {ImageTransparency = 0}) end)
    end
end
IconButton.MouseButton1Click:Connect(ToggleHub)
CloseBtn.MouseButton1Click:Connect(function()
    hubVisible = false; Tween(Main, {Time = 0.25}, {Size = UDim2.new(0, 0, 0, 0)})
    task.delay(0.25, function() Main.Visible = false end)
end)
MinBtn.MouseButton1Click:Connect(function()
    Causa.Minimized = not Causa.Minimized
    if Causa.Minimized then
        Tween(Main, {Time = 0.25}, {Size = UDim2.new(0, 600, 0, 46)}); Sidebar.Visible = false; Content.Visible = false
    else
        Tween(Main, {Time = 0.25}, {Size = CONFIG.HubSize}); task.delay(0.15, function() Sidebar.Visible = true; Content.Visible = true end)
    end
end)
UserInputService.InputBegan:Connect(function(i, gp) if gp then return end; if i.KeyCode == CONFIG.ToggleKey then ToggleHub() end end)

--// ============================================
--// AUTOFARM & FEATURE MODULES
--// ============================================
local AutoFarm = {
    Active = false,
    Mode = "Nearest", -- Nearest, Random, Cycle
    Speed = 50,
    LoopDelay = 0.5
}

local function GetNearestTarget(filter)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local nearest, dist = nil, math.huge
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= char then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
            if hum and hrp and hum.Health > 0 then
                if not filter or obj.Name:lower():find(filter:lower()) then
                    local d = (hrp.Position - char.HumanoidRootPart.Position).Magnitude
                    if d < dist then dist = d; nearest = obj end
                end
            end
        end
    end
    return nearest
end

local function GetRandomTarget(filter)
    local targets = {}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                if not filter or obj.Name:lower():find(filter:lower()) then
                    table.insert(targets, obj)
                end
            end
        end
    end
    return #targets > 0 and targets[math.random(1, #targets)] or nil
end

local function TeleportTo(target)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Torso")
    if hrp then
        char.HumanoidRootPart.CFrame = hrp.CFrame + Vector3.new(0, 3, 0)
    end
end

local function AutoAttack(target)
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        tool:Activate()
    else
        -- Simulate click
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end
end

-- Random Tools
local RandomTools = {
    SpamActive = false,
    SpamText = "CAUSA HUB",
    SpamSpeed = 1,
    DanceActive = false
}

--// BUILD TABS
local MainTab = Causa:CreateTab("Main", "⚡")
local FarmTab = Causa:CreateTab("Autofarm", "🤖")
local PlayerTab = Causa:CreateTab("Player", "👤")
local VisualTab = Causa:CreateTab("Visuals", "👁")
local RandomTab = Causa:CreateTab("Random", "🎲")
local MiscTab = Causa:CreateTab("Misc", "⚙")

-- MAIN TAB
Causa:CreateSection(MainTab, "Movement")
Causa:CreateToggle(MainTab, {Text = "Fly", Flag = "Fly", Callback = function(state)
    _G.CausaFly = state
    Notify("Fly", state and "Enabled" or "Disabled", 2, state and "Success" or "Info")
    if state then
        local char = LocalPlayer.Character; if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local bv = Instance.new("BodyVelocity"); bv.Name = "CausaFly"; bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bv.Parent = hrp
        local bg = Instance.new("BodyGyro"); bg.Name = "CausaFlyG"; bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9); bg.P = 9e4; bg.Parent = hrp
        task.spawn(function()
            while _G.CausaFly and char.Parent do
                local spd = Causa.Flags.FlySpeed or 50; local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
                bv.Velocity = dir * spd; bg.CFrame = workspace.CurrentCamera.CFrame; task.wait()
            end
            if hrp then local v = hrp:FindFirstChild("CausaFly"); if v then v:Destroy() end; local g = hrp:FindFirstChild("CausaFlyG"); if g then g:Destroy() end end
        end)
    end
end})
Causa:CreateSlider(MainTab, {Text = "Fly Speed", Flag = "FlySpeed", Min = 16, Max = 500, Default = 50})
Causa:CreateToggle(MainTab, {Text = "Speed", Flag = "Speed", Callback = function(state)
    _G.CausaSpeed = state
    if state then task.spawn(function()
        while _G.CausaSpeed do
            local c = LocalPlayer.Character; if c and c:FindFirstChild("Humanoid") then c.Humanoid.WalkSpeed = Causa.Flags.WalkSpeed or 16 end
            task.wait(0.1)
        end
        local c = LocalPlayer.Character; if c and c:FindFirstChild("Humanoid") then c.Humanoid.WalkSpeed = 16 end
    end) end
end})
Causa:CreateSlider(MainTab, {Text = "WalkSpeed", Flag = "WalkSpeed", Min = 16, Max = 500, Default = 16})
Causa:CreateToggle(MainTab, {Text = "Noclip", Flag = "Noclip", Callback = function(state)
    _G.CausaNoclip = state
    if state then task.spawn(function()
        while _G.CausaNoclip do
            local c = LocalPlayer.Character
            if c then for _, p in pairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
            task.wait()
        end
        local c = LocalPlayer.Character; if c then for _, p in pairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = true end end end
    end) end
end})

-- AUTOFARM TAB
Causa:CreateSection(FarmTab, "Auto Farm")
Causa:CreateToggle(FarmTab, {Text = "Enable Autofarm", Flag = "AutoFarm", Callback = function(state)
    AutoFarm.Active = state
    Notify("Autofarm", state and "Started" or "Stopped", 2, state and "Success" or "Info")
    if state then
        task.spawn(function()
            while AutoFarm.Active do
                local target = nil
                if AutoFarm.Mode == "Nearest" then target = GetNearestTarget(Causa.Flags.FarmFilter)
                elseif AutoFarm.Mode == "Random" then target = GetRandomTarget(Causa.Flags.FarmFilter)
                else target = GetNearestTarget(Causa.Flags.FarmFilter) end
                if target then
                    TeleportTo(target); task.wait(0.2); AutoAttack(target); task.wait(AutoFarm.LoopDelay)
                else task.wait(1) end
            end
        end)
    end
end})
Causa:CreateDropdown(FarmTab, {Text = "Farm Mode", Flag = "FarmMode", Options = {"Nearest", "Random", "Cycle"}, Default = "Nearest", Callback = function(v) AutoFarm.Mode = v end})
Causa:CreateTextbox(FarmTab, {Text = "Name Filter", Flag = "FarmFilter", Placeholder = "e.g. Zombie, NPC...", Callback = function() end})
Causa:CreateSlider(FarmTab, {Text = "Farm Speed", Flag = "FarmSpeed", Min = 0.1, Max = 5, Default = 0.5, Increment = 0.1, Callback = function(v) AutoFarm.LoopDelay = v end})

Causa:CreateSection(FarmTab, "Auto Collect")
Causa:CreateToggle(FarmTab, {Text = "Auto Collect Drops", Flag = "AutoCollect", Callback = function(state)
    _G.CausaCollect = state
    if state then task.spawn(function()
        while _G.CausaCollect do
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find("drop") or obj.Name:lower():find("coin") or obj.Name:lower():find("item") then
                    local c = LocalPlayer.Character
                    if c and c:FindFirstChild("HumanoidRootPart") then
                        firetouchinterest(c.HumanoidRootPart, obj, 0); firetouchinterest(c.HumanoidRootPart, obj, 1)
                    end
                end
            end
            task.wait(0.5)
        end
    end) end
end})

-- PLAYER TAB
Causa:CreateSection(PlayerTab, "Character")
Causa:CreateToggle(PlayerTab, {Text = "God Mode", Flag = "GodMode", Callback = function(state)
    local c = LocalPlayer.Character; if c and c:FindFirstChild("Humanoid") then
        if state then c.Humanoid.MaxHealth = math.huge; c.Humanoid.Health = math.huge
        else c.Humanoid.MaxHealth = 100; c.Humanoid.Health = 100 end
    end
end})
Causa:CreateToggle(PlayerTab, {Text = "Infinite Jump", Flag = "InfJump", Callback = function(state)
    _G.CausaInfJump = state
    if state then UserInputService.JumpRequest:Connect(function()
        if _G.CausaInfJump and LocalPlayer.Character then LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end) end
end})
Causa:CreateButton(PlayerTab, {Text = "Reset Character", Callback = function() local c = LocalPlayer.Character; if c then c:BreakJoints() end end})
Causa:CreateButton(PlayerTab, {Text = "Rejoin Server", Callback = function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end})

-- VISUALS TAB
Causa:CreateSection(VisualTab, "ESP")
Causa:CreateToggle(VisualTab, {Text = "Player ESP", Flag = "ESP", Callback = function(state)
    _G.CausaESP = state
    if state then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hl = Instance.new("Highlight"); hl.Name = "CausaESP"; hl.FillColor = CurrentTheme.Accent
                hl.FillTransparency = 0.5; hl.Parent = p.Character
            end
        end
    else
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("CausaESP") then p.Character.CausaESP:Destroy() end
        end
    end
end})
Causa:CreateToggle(VisualTab, {Text = "Chams", Flag = "Chams", Callback = function(state)
    _G.CausaChams = state
    if state then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                for _, part in pairs(p.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        local cham = Instance.new("BoxHandleAdornment"); cham.Name = "CausaCham"; cham.Size = part.Size
                        cham.AlwaysOnTop = true; cham.ZIndex = 5; cham.Adornee = part
                        cham.Color3 = CurrentTheme.Accent; cham.Transparency = 0.5; cham.Parent = part
                    end
                end
            end
        end
    else
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character then for _, part in pairs(p.Character:GetDescendants()) do if part:FindFirstChild("CausaCham") then part.CausaCham:Destroy() end end end
        end
    end
end})

-- RANDOM TAB
Causa:CreateSection(RandomTab, "Fun Tools")
Causa:CreateToggle(RandomTab, {Text = "Chat Spam", Flag = "ChatSpam", Callback = function(state)
    RandomTools.SpamActive = state
    if state then task.spawn(function()
        while RandomTools.SpamActive do
            local txt = RandomTools.SpamText or "CAUSA HUB"
            game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(txt, "All")
            task.wait(RandomTools.SpamSpeed)
        end
    end) end
end})
Causa:CreateTextbox(RandomTab, {Text = "Spam Text", Flag = "SpamText", Default = "CAUSA HUB", Callback = function(v) RandomTools.SpamText = v end})
Causa:CreateSlider(RandomTab, {Text = "Spam Delay", Flag = "SpamDelay", Min = 0.5, Max = 10, Default = 1, Increment = 0.5, Callback = function(v) RandomTools.SpamSpeed = v end})

Causa:CreateToggle(RandomTab, {Text = "Auto Dance", Flag = "AutoDance", Callback = function(state)
    RandomTools.DanceActive = state
    if state then task.spawn(function()
        local dances = {"dance1", "dance2", "dance3"}
        while RandomTools.DanceActive do
            local c = LocalPlayer.Character
            if c then
                local hum = c:FindFirstChild("Humanoid")
                if hum then
                    local anim = Instance.new("Animation")
                    anim.AnimationId = "rbxassetid://" .. ({3333499594, 3333499480, 3333499237})[math.random(1, 3)]
                    local track = hum:LoadAnimation(anim); track:Play()
                    task.wait(3)
                end
            end
            task.wait(0.5)
        end
    end) end
end})

Causa:CreateButton(RandomTab, {Text = "Random Emote", Callback = function()
    local emotes = {3333499594, 3333499480, 3333499237, 3333498304, 3333497817}
    local c = LocalPlayer.Character
    if c and c:FindFirstChild("Humanoid") then
        local anim = Instance.new("Animation"); anim.AnimationId = "rbxassetid://" .. emotes[math.random(1, #emotes)]
        local track = c.Humanoid:LoadAnimation(anim); track:Play()
    end
end})

Causa:CreateButton(RandomTab, {Text = "Random TP", Callback = function()
    local spots = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(spots, p.Character.HumanoidRootPart.CFrame)
        end
    end
    if #spots > 0 and LocalPlayer.Character then
        LocalPlayer.Character.HumanoidRootPart.CFrame = spots[math.random(1, #spots)] + Vector3.new(0, 3, 0)
    end
end})

Causa:CreateSection(RandomTab, "Server")
Causa:CreateButton(RandomTab, {Text = "Server Hop", Callback = function()
    local ts = game:GetService("TeleportService")
    local servers = game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    for _, s in pairs(servers.data) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
            ts:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer); break
        end
    end
end})

-- MISC TAB
Causa:CreateSection(MiscTab, "Settings")
Causa:CreateKeybind(MiscTab, {Text = "UI Toggle", Flag = "UIToggle", Default = Enum.KeyCode.RightShift, Callback = function() ToggleHub() end})
Causa:CreateDropdown(MiscTab, {Text = "Theme", Flag = "Theme", Options = {"Akatsuki", "Dark", "Midnight", "Blood", "Ocean"}, Default = "Akatsuki", Callback = function(v)
    CurrentTheme = THEMES[v]; Notify("Theme", "Changed to " .. v .. " (restart to fully apply)", 3, "Info")
end})
Causa:CreateButton(MiscTab, {Text = "Save Config", Callback = function() Causa:SaveConfig(); Notify("Config", "Saved", 2, "Success") end})
Causa:CreateButton(MiscTab, {Text = "Load Config", Callback = function()
    if Causa:LoadConfig() then Notify("Config", "Loaded", 2, "Success") else Notify("Config", "No config found", 2, "Error") end
end})
Causa:CreateButton(MiscTab, {Text = "Destroy Hub", Callback = function() ScreenGui:Destroy() end})

Causa:CreateSection(MiscTab, "Info")
local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, 0, 0, 80); info.BackgroundTransparency = 1
info.Text = "CAUSA HUB v2.0\nPain is eternal\n\nIcon: " .. CONFIG.AssetID .. "\nPress " .. CONFIG.ToggleKey.Name .. " or click icon"
info.TextColor3 = CurrentTheme.TextDark; info.TextSize = 12; info.Font = Enum.Font.Gotham
info.TextWrapped = true; info.LayoutOrder = 999; info.Parent = MiscTab.Page

-- Init
Causa:LoadConfig()
task.delay(0.5, function() Notify("CAUSA HUB", "Click Pain icon or press " .. CONFIG.ToggleKey.Name, 4, "Success") end)

return Causa
