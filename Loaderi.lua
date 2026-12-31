local Library = {}
Library.__index = Library

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local THEMES = {
    Midnight = {
        Background = Color3.fromRGB(21,21,21),
        Surface = Color3.fromRGB(31,31,31),
        Surface2 = Color3.fromRGB(43,43,43),
        Stroke = Color3.fromRGB(57,57,57),
        Text = Color3.fromRGB(238,238,238),
        Muted = Color3.fromRGB(145,145,145),
        Accent = Color3.fromRGB(183,243,74),
        Danger = Color3.fromRGB(238,105,105),
    },
    Rose = {
        Background = Color3.fromRGB(24,20,23),
        Surface = Color3.fromRGB(37,30,35),
        Surface2 = Color3.fromRGB(52,40,47),
        Stroke = Color3.fromRGB(72,53,64),
        Text = Color3.fromRGB(245,235,240),
        Muted = Color3.fromRGB(164,143,154),
        Accent = Color3.fromRGB(244,132,174),
        Danger = Color3.fromRGB(238,105,105),
    },
    Ocean = {
        Background = Color3.fromRGB(17,23,29),
        Surface = Color3.fromRGB(25,35,44),
        Surface2 = Color3.fromRGB(35,49,60),
        Stroke = Color3.fromRGB(49,67,80),
        Text = Color3.fromRGB(235,243,248),
        Muted = Color3.fromRGB(139,158,171),
        Accent = Color3.fromRGB(88,190,235),
        Danger = Color3.fromRGB(238,105,105),
    },
    Violet = {
        Background = Color3.fromRGB(22,20,29),
        Surface = Color3.fromRGB(32,29,42),
        Surface2 = Color3.fromRGB(46,41,59),
        Stroke = Color3.fromRGB(66,58,83),
        Text = Color3.fromRGB(241,237,250),
        Muted = Color3.fromRGB(157,148,177),
        Accent = Color3.fromRGB(174,135,255),
        Danger = Color3.fromRGB(238,105,105),
    },
}

local function New(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    return New("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function Stroke(parent, color, thickness, transparency)
    return New("UIStroke", {
        Color = color or Color3.fromRGB(60,60,60),
        Thickness = thickness or 1,
        Transparency = transparency or 0,
    }, parent)
end

local function Padding(parent, left, right, top, bottom)
    return New("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

local function MakeText(parent, text, size, color, font, xAlign)
    return New("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or Color3.new(1,1,1),
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = xAlign or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1,0,0,22),
        AutomaticSize = Enum.AutomaticSize.None,
    }, parent)
end

local function MakeButton(parent, text, theme, height)
    local button = New("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = theme.Surface2,
        BorderSizePixel = 0,
        Text = text or "",
        TextColor3 = theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        Size = UDim2.new(1,0,0,height or 38),
    }, parent)
    Corner(button, 9)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.13), {BackgroundColor3 = theme.Stroke}):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.13), {BackgroundColor3 = theme.Surface2}):Play()
    end)
    return button
end

local function MakeRow(parent, height)
    local row = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1,0,0,height or 48),
    }, parent)
    return row
end

local function MakeList(parent, gap)
    return New("UIListLayout", {
        Padding = UDim.new(0, gap or 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

local function ColorFromHex(hex)
    hex = tostring(hex):gsub("#","")
    if #hex ~= 6 then return nil end
    local r = tonumber(hex:sub(1,2),16)
    local g = tonumber(hex:sub(3,4),16)
    local b = tonumber(hex:sub(5,6),16)
    if not r or not g or not b then return nil end
    return Color3.fromRGB(r,g,b)
end

local function HexFromColor(color)
    return string.format("#%02X%02X%02X",
        math.floor(color.R*255+0.5),
        math.floor(color.G*255+0.5),
        math.floor(color.B*255+0.5))
end

function Library:CreateWindow(options)
    options = options or {}
    local self = setmetatable({}, Library)
    self.Options = options
    self.ThemeName = THEMES[options.Theme] and options.Theme or "Midnight"
    self.Theme = table.clone(THEMES[self.ThemeName])
    self.Theme.Background = options.BackgroundColor or self.Theme.Background
    self.Theme.Accent = options.Accent or self.Theme.Accent
    self.Theme.BackgroundTransparency = tonumber(options.BackgroundTransparency) or 0.04
    self.Compact = options.Compact == true
    self.Tabs = {}
    self.Configs = {}
    self.LoadedAt = os.clock()
    self.Visible = true
    self._connections = {}

    local old = PlayerGui:FindFirstChild("SkidUI")
    if old then old:Destroy() end

    local gui = New("ScreenGui", {
        Name = "SkidUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 50,
    }, PlayerGui)
    self.Gui = gui

    local scale = New("UIScale", {Scale = 1}, gui)
    self.UIScale = scale

    local window = New("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.fromScale(0.5,0.5),
        Size = UserInputService.TouchEnabled
            and (options.MobileSize or UDim2.fromScale(0.94,0.78))
            or (options.PcSize or UDim2.fromOffset(1140,720)),
        BackgroundColor3 = self.Theme.Background,
        BackgroundTransparency = self.Theme.BackgroundTransparency,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Window = window
    self._WindowSize = window.Size
    Corner(window, 16)
    Stroke(window, self.Theme.Stroke, 1.2, 0.1)

    local root = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1,1),
    }, window)

    local sidebarWidth = self.Compact and 68 or 198
    local sidebar = New("Frame", {
        Name = "Sidebar",
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Size = UDim2.new(0,sidebarWidth,1,0),
    }, root)
    self.Sidebar = sidebar
    New("Frame", {
        BackgroundColor3 = self.Theme.Stroke,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Position = UDim2.new(1,-1,0,0),
        Size = UDim2.new(0,1,1,0),
    }, sidebar)

    local brand = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14,12),
        Size = UDim2.new(1,-28,0,58),
    }, sidebar)
    local brandIcon = options.Icon
    if brandIcon and tostring(brandIcon) ~= "" then
        New("ImageLabel", {
            BackgroundTransparency = 1,
            Image = tostring(brandIcon):find("rbxassetid://") and tostring(brandIcon) or ("rbxassetid://"..tostring(brandIcon)),
            Size = UDim2.fromOffset(25,25),
            Position = UDim2.fromOffset(1,7),
        }, brand)
    end
    local brandTitle = MakeText(brand, options.Title or "SkidHub", 14, self.Theme.Text, Enum.Font.GothamBold)
    brandTitle.Position = UDim2.fromOffset((brandIcon and tostring(brandIcon) ~= "") and 34 or 0,2)
    brandTitle.Size = UDim2.new(1,-34,0,24)
    local brandSub = MakeText(brand, options.SubTitle or "Made by e_corp", 11, self.Theme.Muted)
    brandSub.Position = UDim2.fromOffset((brandIcon and tostring(brandIcon) ~= "") and 34 or 0,27)
    brandSub.Size = UDim2.new(1,-34,0,20)
    if self.Compact then brandTitle.Visible = false; brandSub.Visible = false end

    local tabHolder = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10,76),
        Size = UDim2.new(1,-20,1,-164),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, sidebar)
    MakeList(tabHolder, 7)

    local profile = New("Frame", {
        BackgroundColor3 = self.Theme.Surface2,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0,1),
        Position = UDim2.new(0,10,1,-10),
        Size = UDim2.new(1,-20,0,58),
    }, sidebar)
    Corner(profile, 10)
    local avatar = New("ImageLabel", {
        BackgroundColor3 = self.Theme.Stroke,
        Image = "",
        Position = UDim2.fromOffset(8,8),
        Size = UDim2.fromOffset(40,40),
    }, profile)
    Corner(avatar, 20)
    task.spawn(function()
        local ok, image = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and avatar.Parent then avatar.Image = image end
    end)
    local profileName = MakeText(profile, LocalPlayer.DisplayName, 12, self.Theme.Text, Enum.Font.GothamSemibold)
    profileName.Position = UDim2.fromOffset(56,7)
    local profileSub = MakeText(profile, "@"..LocalPlayer.Name, 10, self.Theme.Muted)
    profileSub.Position = UDim2.fromOffset(56,29)
    if self.Compact then profileName.Visible = false; profileSub.Visible = false end

    local content = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.new(0,sidebarWidth,0,0),
        Size = UDim2.new(1,-sidebarWidth,1,0),
    }, root)
    self.Content = content

    local top = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(24,14),
        Size = UDim2.new(1,-48,0,48),
    }, content)
    self.TopTitle = MakeText(top, options.Title or "main", 23, self.Theme.Text, Enum.Font.GothamSemibold)
    self.TopTitle.Size = UDim2.new(1,-230,1,0)
    self.TopIcon = MakeText(top, "â", 25, self.Theme.Accent, Enum.Font.GothamBold)
    self.TopIcon.Size = UDim2.fromOffset(32,42)
    self.TopTitle.Position = UDim2.fromOffset(34,0)
    local search = New("TextBox", {
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        PlaceholderText = "â  Search",
        PlaceholderColor3 = self.Theme.Muted,
        Text = "",
        TextColor3 = self.Theme.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false,
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,0,0.5,0),
        Size = UDim2.fromOffset(210,38),
    }, top)
    Corner(search, 9)
    Stroke(search, self.Theme.Stroke, 1, 0.2)
    self.Search = search

    local pageHolder = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(22,72),
        Size = UDim2.new(1,-44,1,-88),
        ClipsDescendants = true,
    }, content)
    self.PageHolder = pageHolder

    -- Dynamic Island-style status pill
    local island = New("TextButton", {
        Name = "DynamicIsland",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(0.5,0),
        Position = UDim2.new(0.5,0,0,-54),
        Size = UDim2.fromOffset(220,38),
        BackgroundColor3 = Color3.fromRGB(10,10,10),
        BorderSizePixel = 0,
        Text = "",
        ZIndex = 100,
    }, gui)
    Corner(island, 20)
    Stroke(island, self.Theme.Stroke, 1, 0.2)
    self.Island = island
    if options.ToggleButton == false then island.Visible = false end
    local islandName = MakeText(island, options.Title or "SkidHub", 12, Color3.fromRGB(245,245,245), Enum.Font.GothamSemibold, Enum.TextXAlignment.Center)
    islandName.Position = UDim2.fromOffset(48,2)
    islandName.Size = UDim2.new(1,-96,1,-4)
    islandName.TextXAlignment = Enum.TextXAlignment.Center
    local islandTime = MakeText(island, "0s", 11, self.Theme.Accent, Enum.Font.GothamMedium, Enum.TextXAlignment.Right)
    islandTime.Position = UDim2.new(1,-45,0,2)
    islandTime.Size = UDim2.fromOffset(36,34)
    local islandDot = New("Frame", {
        BackgroundColor3 = self.Theme.Accent,
        Position = UDim2.fromOffset(13,15),
        Size = UDim2.fromOffset(7,7),
        BorderSizePixel = 0,
    }, island)
    Corner(islandDot, 5)
    island.MouseButton1Click:Connect(function() self:SetVisible(not self.Visible) end)
    TweenService:Create(island, TweenInfo.new(0.55,Enum.EasingStyle.Quint,Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5,0,0,10)
    }):Play()

    -- Loading screen styled to match the window
    local loading = New("Frame", {
        Name = "Loading",
        BackgroundColor3 = self.Theme.Background,
        BackgroundTransparency = 0.02,
        Size = UDim2.fromScale(1,1),
        ZIndex = 200,
    }, gui)
    Corner(loading, 16)
    local loadTitle = MakeText(loading, options.LoadTitle or options.Title or "SkidHub", 24, self.Theme.Text, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
    loadTitle.AnchorPoint = Vector2.new(0.5,0.5)
    loadTitle.Position = UDim2.fromScale(0.5,0.44)
    loadTitle.Size = UDim2.new(0.8,0,0,36)
    loadTitle.TextXAlignment = Enum.TextXAlignment.Center
    local loadSub = MakeText(loading, options.LoadSubTitle or "Preparing interface...", 12, self.Theme.Muted, Enum.Font.Gotham, Enum.TextXAlignment.Center)
    loadSub.AnchorPoint = Vector2.new(0.5,0.5)
    loadSub.Position = UDim2.fromScale(0.5,0.51)
    loadSub.Size = UDim2.new(0.8,0,0,24)
    loadSub.TextXAlignment = Enum.TextXAlignment.Center
    local loadTrack = New("Frame", {
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.fromScale(0.5,0.57),
        Size = UDim2.fromOffset(180,4),
        BackgroundColor3 = self.Theme.Surface2,
        BorderSizePixel = 0,
    }, loading)
    Corner(loadTrack, 4)
    local loadFill = New("Frame", {
        Size = UDim2.new(0,0,1,0),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
    }, loadTrack)
    Corner(loadFill, 4)
    TweenService:Create(loadFill, TweenInfo.new(0.75,Enum.EasingStyle.Quad), {Size=UDim2.fromScale(1,1)}):Play()
    task.delay(0.85, function()
        if loading.Parent then
            TweenService:Create(loading, TweenInfo.new(0.28), {BackgroundTransparency=1}):Play()
            task.wait(0.3)
            if loading.Parent then loading:Destroy() end
        end
    end)

    -- Snow / sakura overlay particles
    self.ParticleLayer = New("Frame", {
        Name = "Particles",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1,1),
        ClipsDescendants = true,
        ZIndex = 2,
    }, gui)
    self:SetParticles(options.Particles or "Snow")

    -- Smooth dragging, including touch
    local dragging, dragStart, startPos, dragInput = false, nil, nil, nil
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = window.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            local target = UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
            TweenService:Create(window, TweenInfo.new(0.08,Enum.EasingStyle.Quad,Enum.EasingDirection.Out), {Position=target}):Play()
        end
    end)

    -- Keyboard toggle
    self._connections.Toggle = UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        local key = options.ToggleKey or Enum.KeyCode.RightControl
        if typeof(key) == "string" then
            local ok, found = pcall(function() return Enum.KeyCode[key] end)
            if ok then key = found end
        end
        if input.KeyCode == key then self:SetVisible(not self.Visible) end
    end)

    -- Runtime counter
    self._connections.Clock = RunService.Heartbeat:Connect(function()
        if islandTime.Parent then islandTime.Text = tostring(math.floor(os.clock()-self.LoadedAt)).."s" end
    end)

    -- Responsive scaling
    local function resize()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        if UserInputService.TouchEnabled then
            scale.Scale = math.clamp(math.min(viewport.X/430, viewport.Y/760),0.72,1.08)
        else
            scale.Scale = math.clamp(math.min(viewport.X/1280, viewport.Y/800),0.72,1.12)
        end
    end
    resize()
    if workspace.CurrentCamera then
        self._connections.Viewport = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
    end

    self._TabHolder = tabHolder
    self._SidebarWidth = sidebarWidth
    self:_ApplySearch("")
    return self
end

function Library:SetVisible(state)
    self.Visible = state
    if state then
        self.Window.Visible = true
        local original = self._WindowSize
        self.Window.Size = UDim2.new(original.X.Scale * 0.965, original.X.Offset * 0.965,
            original.Y.Scale * 0.965, original.Y.Offset * 0.965)
        TweenService:Create(self.Window, TweenInfo.new(0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out), {
            Size = original
        }):Play()
    else
        local original = self._WindowSize
        local smaller = UDim2.new(original.X.Scale * 0.965, original.X.Offset * 0.965,
            original.Y.Scale * 0.965, original.Y.Offset * 0.965)
        TweenService:Create(self.Window, TweenInfo.new(0.24,Enum.EasingStyle.Quint,Enum.EasingDirection.In), {
            Size = smaller
        }):Play()
        task.delay(0.25,function()
            if self.Window and self.Window.Parent and not self.Visible then self.Window.Visible = false end
        end)
    end
    if self.Island and self.Island.Visible then
        TweenService:Create(self.Island,TweenInfo.new(0.28,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
            Size = state and UDim2.fromOffset(220,38) or UDim2.fromOffset(150,34)
        }):Play()
    end
end

function Library:SetTheme(name)
    if not THEMES[name] then return false end
    self.ThemeName = name
    self.Theme = table.clone(THEMES[name])
    -- Rebuild colors on all registered UI objects without replacing their layout.
    for _, object in ipairs(self.Gui:GetDescendants()) do
        if object:IsA("Frame") and object.Name ~= "Particles" then
            if object.Name == "Window" then object.BackgroundColor3 = self.Theme.Background end
        elseif object:IsA("TextLabel") or object:IsA("TextButton") then
            if object.TextColor3 ~= Color3.fromRGB(10,10,10) then
                -- Preserve status colors; update common neutral text.
                if object.TextColor3 == Color3.fromRGB(238,238,238) or object.TextColor3 == Color3.fromRGB(245,245,245) then
                    object.TextColor3 = self.Theme.Text
                end
            end
        end
    end
    return true
end

function Library:SetAccent(color)
    if typeof(color) ~= "Color3" then return end
    self.Theme.Accent = color
    for _, object in ipairs(self.Gui:GetDescendants()) do
        if object:IsA("TextLabel") and object.TextColor3 == self.Theme.Accent then object.TextColor3 = color end
        if object:IsA("Frame") and object.Name == "AccentFill" then object.BackgroundColor3 = color end
    end
end

function Library:SetParticles(style)
    if not self.ParticleLayer then return end
    self.ParticleLayer:ClearAllChildren()
    if style == "None" then return end
    local glyph = style == "Sakura" and "â¿" or "â"
    local color = style == "Sakura" and Color3.fromRGB(255,174,202) or Color3.fromRGB(235,242,255)
    local count = UserInputService.TouchEnabled and 12 or 22
    for i=1,count do
        task.spawn(function()
            while self.ParticleLayer and self.ParticleLayer.Parent do
                local particle = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Text = glyph,
                    TextColor3 = color,
                    TextTransparency = 0.12,
                    TextSize = math.random(9,17),
                    Font = Enum.Font.Gotham,
                    Position = UDim2.fromScale(math.random(),-0.05),
                    Size = UDim2.fromOffset(22,22),
                    ZIndex = 2,
                }, self.ParticleLayer)
                local x = math.clamp(particle.Position.X.Scale + (math.random(-12,12)/100),0,1)
                local duration = math.random(7,13)
                local tween = TweenService:Create(particle,TweenInfo.new(duration,Enum.EasingStyle.Linear),{
                    Position=UDim2.fromScale(x,1.08),
                    Rotation=math.random(-160,160),
                    TextTransparency=0.35,
                })
                tween:Play()
                tween.Completed:Wait()
                particle:Destroy()
                task.wait(math.random(2,8)/10)
            end
        end)
    end
end

function Library:_ApplySearch(query)
    query = string.lower(query or "")
    for _, tab in ipairs(self.Tabs) do
        local match = query == "" or string.find(string.lower(tab.Name),query,1,true) ~= nil
        tab.Button.Visible = match
    end
end

function Library:CreateTab(name, icon)
    local tab = {Name=name, Icon=icon or "circle", Window=self}
    local button = New("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = self.Theme.Surface2,
        BackgroundTransparency = 1,
        Text = "",
        Size = UDim2.new(1,0,0,42),
    }, self._TabHolder)
    Corner(button, 9)
    local iconText = tostring(icon or "â¢")
    local iconLabel = MakeText(button, iconText, 18, self.Theme.Muted, Enum.Font.GothamMedium, Enum.TextXAlignment.Center)
    iconLabel.Size = UDim2.fromOffset(42,42)
    if iconText:match("^rbxassetid://") or iconText:match("^%d+$") then
        iconLabel.Visible = false
        local iconImage = New("ImageLabel", {
            BackgroundTransparency = 1,
            Image = iconText:match("^rbxassetid://") and iconText or ("rbxassetid://"..iconText),
            ImageColor3 = self.Theme.Muted,
            Position = UDim2.fromOffset(11,11),
            Size = UDim2.fromOffset(20,20),
        }, button)
        tab.IconImage = iconImage
    end
    local label = MakeText(button,name,13,self.Theme.Muted,Enum.Font.GothamMedium)
    label.Position = UDim2.fromOffset(42,0)
    label.Size = UDim2.new(1,-48,1,0)
    if self.Compact then label.Visible = false end
    tab.Button = button
    tab.Page = New("ScrollingFrame", {
        Name = name.."Page",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1,1),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.PageHolder)
    tab.Layout = MakeList(tab.Page,12)
    Padding(tab.Page,0,5,0,12)
    function tab:CreateSection(title)
        local section = {Tab=self, Name=title}
        local holder = New("Frame", {
            BackgroundTransparency=1,
            Size=UDim2.new(1,0,0,28),
            AutomaticSize=Enum.AutomaticSize.Y,
        }, self.Page)
        local heading = MakeText(holder,title,15,self.Window.Theme.Text,Enum.Font.GothamSemibold)
        heading.Size = UDim2.new(1,0,0,28)
        local line = New("Frame",{
            BackgroundColor3=self.Window.Theme.Stroke,
            BorderSizePixel=0,
            Position=UDim2.new(0,0,0,28),
            Size=UDim2.new(1,0,0,1),
        },holder)
        local groupList = New("Frame",{
            BackgroundTransparency=1,
            Position=UDim2.fromOffset(0,36),
            Size=UDim2.new(1,0,0,0),
            AutomaticSize=Enum.AutomaticSize.Y,
        },holder)
        MakeList(groupList,10)
        function section:CreateGroupbox(groupTitle)
            local box = {Section=self, Name=groupTitle}
            local frame = New("Frame",{
                BackgroundColor3=self.Tab.Window.Theme.Surface,
                BorderSizePixel=0,
                Size=UDim2.new(1,0,0,50),
                AutomaticSize=Enum.AutomaticSize.Y,
            },groupList)
            Corner(frame,11)
            Stroke(frame,self.Tab.Window.Theme.Stroke,1,0.25)
            Padding(frame,13,13,10,12)
            local boxTitle = MakeText(frame,groupTitle,13,self.Tab.Window.Theme.Text,Enum.Font.GothamSemibold)
            boxTitle.Size = UDim2.new(1,0,0,25)
            local controls = New("Frame",{
                BackgroundTransparency=1,
                Position=UDim2.fromOffset(0,31),
                Size=UDim2.new(1,0,0,0),
                AutomaticSize=Enum.AutomaticSize.Y,
            },frame)
            MakeList(controls,7)
            box.Frame = frame
            box.Controls = controls

            function box:AddLabel(text)
                local label = MakeText(controls,text,12,self.Section.Tab.Window.Theme.Muted)
                label.Size = UDim2.new(1,0,0,26)
                return label
            end

            function box:AddButton(config)
                config=config or {}
                local b=MakeButton(controls,config.Title or "Button",self.Section.Tab.Window.Theme,38)
                b.MouseButton1Click:Connect(function()
                    if config.Callback then task.spawn(config.Callback) end
                end)
                return b
            end

            function box:AddToggle(config)
                config=config or {}
                local value=config.Default==true
                local row=MakeRow(controls,42)
                local text=MakeText(row,config.Title or "Toggle",13,self.Section.Tab.Window.Theme.Text,Enum.Font.Gotham)
                text.Size=UDim2.new(1,-60,1,0)
                local track=New("TextButton",{
                    AutoButtonColor=false,
                    Text="",
                    BackgroundColor3=value and self.Section.Tab.Window.Theme.Accent or self.Section.Tab.Window.Theme.Surface2,
                    AnchorPoint=Vector2.new(1,0.5),
                    Position=UDim2.new(1,0,0.5,0),
                    Size=UDim2.fromOffset(42,23),
                },row)
                Corner(track,15)
                local knob=New("Frame",{
                    BackgroundColor3=Color3.fromRGB(245,245,245),
                    Position=value and UDim2.new(1,-20,0,3) or UDim2.fromOffset(3,3),
                    Size=UDim2.fromOffset(17,17),
                },track)
                Corner(knob,12)
                local function set(v,fire)
                    value=v==true
                    TweenService:Create(track,TweenInfo.new(0.16),{BackgroundColor3=value and self.Section.Tab.Window.Theme.Accent or self.Section.Tab.Window.Theme.Surface2}):Play()
                    TweenService:Create(knob,TweenInfo.new(0.16,Enum.EasingStyle.Quint),{Position=value and UDim2.new(1,-20,0,3) or UDim2.fromOffset(3,3)}):Play()
                    if fire and config.Callback then task.spawn(config.Callback,value) end
                end
                track.MouseButton1Click:Connect(function() set(not value,true) end)
                return {SetValue=function(_,v) set(v,true) end, GetValue=function() return value end}
            end

            function box:AddSlider(config)
                config=config or {}
                local min,max=config.Min or 0,config.Max or 100
                local value=math.clamp(config.Default or min,min,max)
                local row=MakeRow(controls,54)
                local title=MakeText(row,config.Title or "Slider",13,self.Section.Tab.Window.Theme.Text)
                title.Size=UDim2.new(0.7,0,0,22)
                local number=MakeText(row,tostring(value),12,self.Section.Tab.Window.Theme.Muted,Enum.Font.GothamMedium,Enum.TextXAlignment.Right)
                number.Size=UDim2.new(0.3,0,0,22)
                number.Position=UDim2.new(0.7,0,0,0)
                local bar=New("TextButton",{
                    AutoButtonColor=false,Text="",BackgroundColor3=self.Section.Tab.Window.Theme.Surface2,
                    Position=UDim2.fromOffset(0,34),Size=UDim2.new(1,0,0,6),
                },row)
                Corner(bar,5)
                local fill=New("Frame",{
                    Name="AccentFill",BackgroundColor3=self.Section.Tab.Window.Theme.Accent,
                    Size=UDim2.new((value-min)/(max-min),0,1,0),
                },bar)
                Corner(fill,5)
                local knob=New("Frame",{
                    BackgroundColor3=self.Section.Tab.Window.Theme.Text,
                    AnchorPoint=Vector2.new(0.5,0.5),
                    Position=UDim2.new((value-min)/(max-min),0,0.5,0),
                    Size=UDim2.fromOffset(13,13),
                },bar)
                Corner(knob,8)
                local dragging=false
                local function set(v,fire)
                    value=math.clamp(math.floor(v+0.5),min,max)
                    local ratio=(value-min)/math.max(max-min,1)
                    number.Text=tostring(value)
                    fill.Size=UDim2.new(ratio,0,1,0)
                    knob.Position=UDim2.new(ratio,0,0.5,0)
                    if fire and config.Callback then task.spawn(config.Callback,value) end
                end
                local function update(input)
                    local ratio=math.clamp((input.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
                    set(min+(max-min)*ratio,true)
                end
                bar.InputBegan:Connect(function(input)
                    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; update(input) end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then update(input) end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
                end)
                return {SetValue=function(_,v) set(v,true) end,GetValue=function() return value end}
            end

            function box:AddInput(config)
                config=config or {}
                local row=MakeRow(controls,64)
                MakeText(row,config.Title or "Input",13,self.Section.Tab.Window.Theme.Text).Size=UDim2.new(1,0,0,22)
                local input=New("TextBox",{
                    BackgroundColor3=self.Section.Tab.Window.Theme.Surface2,
                    BorderSizePixel=0,
                    Position=UDim2.fromOffset(0,26),
                    Size=UDim2.new(1,0,0,36),
                    Text=config.Default or "",
                    PlaceholderText=config.Placeholder or "Type here...",
                    PlaceholderColor3=self.Section.Tab.Window.Theme.Muted,
                    TextColor3=self.Section.Tab.Window.Theme.Text,
                    TextSize=12,
                    Font=Enum.Font.Gotham,
                    ClearTextOnFocus=false,
                },row)
                Corner(input,8)
                Padding(input,10,10,0,0)
                input.FocusLost:Connect(function()
                    if config.Callback then task.spawn(config.Callback,input.Text) end
                end)
                return input
            end

            function box:AddDropdown(config)
                config=config or {}
                local values=config.Values or {}
                local selected=config.Default or values[1] or ""
                local expanded=false
                local holder=New("Frame",{
                    BackgroundTransparency=1,Size=UDim2.new(1,0,0,66),
                    ClipsDescendants=true,
                },controls)
                MakeText(holder,config.Title or "Dropdown",13,self.Section.Tab.Window.Theme.Text).Size=UDim2.new(1,0,0,22)
                local pick=MakeButton(holder,tostring(selected).."   â¾",self.Section.Tab.Window.Theme,36)
                pick.Position=UDim2.fromOffset(0,26)
                local list=New("ScrollingFrame",{
                    BackgroundColor3=self.Section.Tab.Window.Theme.Surface2,
                    BorderSizePixel=0,
                    Position=UDim2.fromOffset(0,66),
                    Size=UDim2.new(1,0,0,0),
                    ScrollBarThickness=2,
                    CanvasSize=UDim2.new(),
                    AutomaticCanvasSize=Enum.AutomaticSize.Y,
                },holder)
                Corner(list,8)
                MakeList(list,2)
                local function rebuild()
                    list:ClearAllChildren()
                    MakeList(list,2)
                    for _,item in ipairs(values) do
                        local choice=MakeButton(list,tostring(item),self.Section.Tab.Window.Theme,32)
                        choice.BackgroundTransparency=1
                        choice.MouseButton1Click:Connect(function()
                            selected=item
                            pick.Text=tostring(item).."   â¾"
                            expanded=false
                            holder.Size=UDim2.new(1,0,0,66)
                            list.Size=UDim2.new(1,0,0,0)
                            if config.Callback then task.spawn(config.Callback,item) end
                        end)
                    end
                end
                rebuild()
                pick.MouseButton1Click:Connect(function()
                    expanded=not expanded
                    local h=expanded and math.min(#values*34,136) or 0
                    holder.Size=UDim2.new(1,0,0,66+h)
                    list.Size=UDim2.new(1,0,0,h)
                end)
                return {
                    SetValue=function(_,v)
                        if table.find(values,v) then selected=v;pick.Text=tostring(v).."   â¾";if config.Callback then task.spawn(config.Callback,v) end end
                    end,
                    SetValues=function(_,newValues) values=newValues or {};selected=values[1] or "";pick.Text=tostring(selected).."   â¾";rebuild() end,
                    GetValue=function() return selected end,
                }
            end

            function box:AddColorPicker(config)
                config=config or {}
                local value=config.Default or self.Section.Tab.Window.Theme.Accent
                local row=MakeRow(controls,48)
                local title=MakeText(row,config.Title or "Color",13,self.Section.Tab.Window.Theme.Text)
                title.Size=UDim2.new(1,-100,1,0)
                local swatch=New("TextButton",{
                    AutoButtonColor=false,Text="",BackgroundColor3=value,
                    AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),
                    Size=UDim2.fromOffset(42,26),
                },row)
                Corner(swatch,7)
                Stroke(swatch,self.Section.Tab.Window.Theme.Stroke,1)
                local editor=New("Frame",{
                    BackgroundColor3=self.Section.Tab.Window.Theme.Surface2,
                    Position=UDim2.new(0,0,1,-2),
                    Size=UDim2.new(1,0,0,0),
                    ClipsDescendants=true,
                    ZIndex=5,
                },row)
                Corner(editor,8)
                local hex=New("TextBox",{
                    BackgroundColor3=self.Section.Tab.Window.Theme.Background,
                    BorderSizePixel=0,
                    Position=UDim2.fromOffset(8,7),
                    Size=UDim2.new(1,-16,0,32),
                    Text=HexFromColor(value),
                    TextColor3=self.Section.Tab.Window.Theme.Text,
                    PlaceholderText="#B7F34A",
                    TextSize=12,
                    Font=Enum.Font.Gotham,
                    ClearTextOnFocus=false,
                },editor)
                Corner(hex,6)
                local open=false
                swatch.MouseButton1Click:Connect(function()
                    open=not open
                    editor.Size=UDim2.new(1,0,0,open and 46 or 0)
                end)
                hex.FocusLost:Connect(function()
                    local color=ColorFromHex(hex.Text)
                    if color then
                        value=color;swatch.BackgroundColor3=value;hex.Text=HexFromColor(value)
                        if config.Callback then task.spawn(config.Callback,value) end
                    else hex.Text=HexFromColor(value) end
                end)
                return {
                    SetValue=function(_,v)
                        if typeof(v)=="Color3" then value=v;swatch.BackgroundColor3=v;hex.Text=HexFromColor(v);if config.Callback then task.spawn(config.Callback,v) end end
                    end,
                    GetValue=function() return value end,
                }
            end

            return box
        end
        return section
    end

    button.MouseButton1Click:Connect(function()
        for _,other in ipairs(self.Tabs) do
            other.Page.Visible=false
            other.Button.BackgroundTransparency=1
            other.Label.TextColor3=self.Theme.Muted
            other.IconLabel.TextColor3=self.Theme.Muted
        end
        tab.Page.Visible=true
        button.BackgroundTransparency=0
        button.BackgroundColor3=self.Theme.Surface2
        label.TextColor3=self.Theme.Text
        iconLabel.TextColor3=self.Theme.Accent
        self.TopTitle.Text=name
        self.TopIcon.Text=tostring(icon or "â¢")
    end)
    tab.Label=label
    tab.IconLabel=iconLabel
    table.insert(self.Tabs,tab)
    if #self.Tabs==1 then button:Activate() end
    self.Search:GetPropertyChangedSignal("Text"):Connect(function() self:_ApplySearch(self.Search.Text) end)
    return tab
end

-- Lightweight in-session config manager. Client-side UI cannot write DataStores.
function Library:SaveConfig(name, values)
    if not name or name=="" then return false end
    self.Configs[name]=table.clone(values or {})
    return true
end
function Library:LoadConfig(name)
    return self.Configs[name]
end
function Library:DeleteConfig(name)
    if self.Configs[name] then self.Configs[name]=nil;return true end
    return false
end
function Library:CreateThemeManager(groupbox)
    assert(groupbox and groupbox.AddDropdown, "CreateThemeManager needs a Groupbox")
    groupbox:AddDropdown({
        Title = "Theme preset",
        Values = self:GetThemeNames(),
        Default = self.ThemeName,
        Callback = function(name) self:SetTheme(name) end,
    })
    groupbox:AddColorPicker({
        Title = "Accent color",
        Default = self.Theme.Accent,
        Callback = function(color) self:SetAccent(color) end,
    })
    groupbox:AddDropdown({
        Title = "Screen particles",
        Values = {"Snow", "Sakura", "None"},
        Default = "Snow",
        Callback = function(style) self:SetParticles(style) end,
    })
end

-- Supply GetValues and ApplyValues to connect your own option values.
-- Configs are session-only; Roblox DataStores must be handled by the server.
function Library:CreateConfigManager(groupbox, configOptions)
    assert(groupbox and groupbox.AddInput, "CreateConfigManager needs a Groupbox")
    configOptions = configOptions or {}
    local configName = "default"
    groupbox:AddInput({
        Title = "Config name",
        Default = configName,
        Placeholder = "Enter config name...",
        Callback = function(value) configName = value end,
    })
    groupbox:AddButton({
        Title = "Save config",
        Callback = function()
            if configName == "" then return end
            local values = configOptions.GetValues and configOptions.GetValues() or {}
            self:SaveConfig(configName, values)
        end,
    })
    groupbox:AddButton({
        Title = "Load config",
        Callback = function()
            local values = self:LoadConfig(configName)
            if values and configOptions.ApplyValues then configOptions.ApplyValues(values) end
        end,
    })
    groupbox:AddButton({
        Title = "Delete config",
        Callback = function() self:DeleteConfig(configName) end,
    })
end

function Library:GetThemeNames()
    local names={}
    for name in pairs(THEMES) do table.insert(names,name) end
    table.sort(names)
    return names
end
function Library:Destroy()
    for _,connection in pairs(self._connections) do
        if connection then connection:Disconnect() end
    end
    if self.Gui then self.Gui:Destroy() end
end

return Library
