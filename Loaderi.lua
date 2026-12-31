--[[
    SkidHub-Style UI Library
    Clean, smooth, adaptive, with Dynamic Island + weather particles
]]

local Library = {}
Library.__index = Library

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Themes
local Themes = {
    Default = {
        Accent = Color3.fromRGB(103, 243, 74),
        Background = Color3.fromRGB(21, 21, 21),
        Surface = Color3.fromRGB(31, 31, 31),
        Text = Color3.fromRGB(243, 243, 238),
        Muted = Color3.fromRGB(136, 136, 136),
        Border = Color3.fromRGB(45, 45, 45),
    },
    Rose = {
        Accent = Color3.fromRGB(255, 105, 180),
        Background = Color3.fromRGB(18, 14, 18),
        Surface = Color3.fromRGB(28, 22, 28),
        Text = Color3.fromRGB(245, 240, 245),
        Muted = Color3.fromRGB(140, 120, 140),
        Border = Color3.fromRGB(50, 40, 50),
    },
    Midnight = {
        Accent = Color3.fromRGB(100, 160, 255),
        Background = Color3.fromRGB(12, 14, 20),
        Surface = Color3.fromRGB(22, 26, 36),
        Text = Color3.fromRGB(230, 235, 245),
        Muted = Color3.fromRGB(120, 130, 150),
        Border = Color3.fromRGB(40, 45, 60),
    },
    Sakura = {
        Accent = Color3.fromRGB(255, 160, 200),
        Background = Color3.fromRGB(22, 16, 20),
        Surface = Color3.fromRGB(32, 24, 30),
        Text = Color3.fromRGB(250, 240, 245),
        Muted = Color3.fromRGB(160, 140, 150),
        Border = Color3.fromRGB(55, 40, 50),
    },
}

local function IsMobile()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if props and props.Parent then
        obj.Parent = props.Parent
    end
    return obj
end

local function Tween(obj, props, time, style, dir)
    local t = TweenService:Create(obj, TweenInfo.new(time or 0.25, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- Particle system (Snow / Sakura)
local function CreateWeather(parent, mode)
    local folder = Create("Folder", {Name = "Weather", Parent = parent})
    local particles = {}
    
    local function Spawn()
        local p = Create("Frame", {
            Size = UDim2.fromOffset(math.random(3, 6), math.random(3, 6)),
            BackgroundColor3 = mode == "Sakura" and Color3.fromRGB(255, 180, 210) or Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = math.random(20, 50) / 100,
            BorderSizePixel = 0,
            Parent = folder,
            Position = UDim2.new(math.random(), 0, -0.05, 0),
            ZIndex = 0,
        })
        Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = p})
        
        local speed = math.random(40, 90) / 10
        local drift = math.random(-30, 30) / 100
        
        table.insert(particles, {obj = p, y = -0.05, x = p.Position.X.Scale, speed = speed, drift = drift})
    end
    
    for i = 1, 35 do
        task.delay(i * 0.08, Spawn)
    end
    
    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        for i = #particles, 1, -1 do
            local part = particles[i]
            part.y += part.speed * dt * 0.015
            part.x += part.drift * dt * 0.3
            
            if part.y > 1.1 then
                part.obj:Destroy()
                table.remove(particles, i)
                Spawn()
            else
                part.obj.Position = UDim2.new(part.x, 0, part.y, 0)
            end
        end
    end)
    
    return function()
        conn:Disconnect()
        folder:Destroy()
    end
end

-- Main CreateWindow
function Library:CreateWindow(options)
    options = options or {}
    
    local Title = options.Title or "UI Library"
    local LoadTitle = options.LoadTitle or Title
    local SubTitle = options.SubTitle or ""
    local LoadSubTitle = options.LoadSubTitle or "Loading..."
    local Icon = options.Icon
    local ToggleKey = options.ToggleKey or Enum.KeyCode.RightControl
    local PcSize = options.PcSize or UDim2.fromOffset(580, 420)
    local MobileSize = options.MobileSize or UDim2.fromScale(0.9, 0.75)
    local ThemeName = options.Theme or "Default"
    local Theme = Themes[ThemeName] or Themes.Default
    local BackgroundTransparency = options.BackgroundTransparency or 0.08
    local Compact = options.Compact or false
    local ToggleButton = options.ToggleButton ~= false
    
    local ScreenGui = Create("ScreenGui", {
        Name = "SkidUI_" .. HttpService:GenerateGUID(false),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = CoreGui,
    })
    
    -- Loading Screen
    local Loading = Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Parent = ScreenGui,
        ZIndex = 100,
    })
    
    local LoadTitleLabel = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0.42, 0),
        BackgroundTransparency = 1,
        Text = LoadTitle,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 28,
        Parent = Loading,
    })
    
    local LoadSub = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 0.42, 42),
        BackgroundTransparency = 1,
        Text = LoadSubTitle,
        TextColor3 = Theme.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 16,
        Parent = Loading,
    })
    
    local LoadBarBg = Create("Frame", {
        Size = UDim2.fromOffset(220, 4),
        Position = UDim2.new(0.5, -110, 0.55, 0),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Parent = Loading,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = LoadBarBg})
    
    local LoadBar = Create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = LoadBarBg,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = LoadBar})
    
    Tween(LoadBar, {Size = UDim2.fromScale(1, 1)}, 1.4, Enum.EasingStyle.Quad)
    
    task.wait(1.55)
    Tween(Loading, {BackgroundTransparency = 1}, 0.35)
    Tween(LoadTitleLabel, {TextTransparency = 1}, 0.3)
    Tween(LoadSub, {TextTransparency = 1}, 0.3)
    task.wait(0.4)
    Loading:Destroy()
    
    -- Main Window
    local isMobile = IsMobile()
    local WindowSize = isMobile and MobileSize or PcSize
    
    local Main = Create("Frame", {
        Name = "Main",
        Size = WindowSize,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = BackgroundTransparency,
        BorderSizePixel = 0,
        Parent = ScreenGui,
        ClipsDescendants = true,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 12), Parent = Main})
    Create("UIStroke", {
        Color = Theme.Border,
        Thickness = 1,
        Transparency = 0.4,
        Parent = Main,
    })
    
    -- Sidebar
    local SidebarWidth = Compact and 56 or 160
    local Sidebar = Create("Frame", {
        Size = UDim2.new(0, SidebarWidth, 1, 0),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        Parent = Main,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 12), Parent = Sidebar})
    
    local SidebarTitle = Create("TextLabel", {
        Size = UDim2.new(1, -16, 0, 36),
        Position = UDim2.fromOffset(8, 10),
        BackgroundTransparency = 1,
        Text = Compact and "" or Title,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Sidebar,
    })
    
    if Icon then
        Create("ImageLabel", {
            Size = UDim2.fromOffset(22, 22),
            Position = UDim2.fromOffset(Compact and 17 or 10, 14),
            BackgroundTransparency = 1,
            Image = Icon,
            ImageColor3 = Theme.Accent,
            Parent = Sidebar,
        })
        if not Compact then
            SidebarTitle.Position = UDim2.fromOffset(38, 10)
        end
    end
    
    local TabContainer = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -60),
        Position = UDim2.fromOffset(0, 50),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar,
    })
    
    local TabLayout = Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TabContainer,
    })
    
    -- Content Area
    local Content = Create("Frame", {
        Size = UDim2.new(1, -SidebarWidth - 12, 1, -16),
        Position = UDim2.fromOffset(SidebarWidth + 6, 8),
        BackgroundTransparency = 1,
        Parent = Main,
        ClipsDescendants = true,
    })
    
    local ContentTitle = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        Text = "main",
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Content,
    })
    
    local Pages = Create("Folder", {Name = "Pages", Parent = Content})
    
    -- Dynamic Island
    local Island = nil
    local IslandTimer = 0
    local IslandConn
    
    if ToggleButton then
        Island = Create("Frame", {
            Size = UDim2.fromOffset(160, 32),
            Position = UDim2.new(0.5, 0, 0, 18),
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            Parent = ScreenGui,
            ZIndex = 50,
        })
        Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = Island})
        Create("UIStroke", {
            Color = Theme.Border,
            Thickness = 1,
            Transparency = 0.5,
            Parent = Island,
        })
        
        local IslandName = Create("TextLabel", {
            Size = UDim2.new(1, -50, 1, 0),
            Position = UDim2.fromOffset(12, 0),
            BackgroundTransparency = 1,
            Text = Title,
            TextColor3 = Theme.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Island,
        })
        
        local IslandTime = Create("TextLabel", {
            Size = UDim2.fromOffset(40, 1),
            Position = UDim2.new(1, -44, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundTransparency = 1,
            Text = "0s",
            TextColor3 = Theme.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            Parent = Island,
        })
        
        IslandConn = RunService.Heartbeat:Connect(function()
            IslandTimer += 1
            IslandTime.Text = math.floor(IslandTimer) .. "s"
        end)
        
        -- Click Island to toggle
        Island.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                ToggleUI()
            end
        end)
    end
    
    -- Weather
    local currentWeather = "Snow"
    local stopWeather = CreateWeather(ScreenGui, currentWeather)
    
    -- Dragging
    local dragging, dragStart, startPos
    local function MakeDraggable(frame)
        frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        
        frame.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                if dragging then
                    local delta = input.Position - dragStart
                    Main.Position = UDim2.new(
                        startPos.X.Scale,
                        startPos.X.Offset + delta.X,
                        startPos.Y.Scale,
                        startPos.Y.Offset + delta.Y
                    )
                end
            end
        end)
    end
    MakeDraggable(Sidebar)
    MakeDraggable(ContentTitle)
    
    -- Toggle
    local Visible = true
    function ToggleUI()
        Visible = not Visible
        if Visible then
            Main.Visible = true
            Tween(Main, {Size = WindowSize, BackgroundTransparency = BackgroundTransparency}, 0.35, Enum.EasingStyle.Back)
            if Island then
                Tween(Island, {BackgroundTransparency = 0.1}, 0.25)
            end
        else
            Tween(Main, {Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1}, 0.3, Enum.EasingStyle.Quad)
            task.delay(0.32, function()
                if not Visible then Main.Visible = false end
            end)
            if Island then
                Tween(Island, {BackgroundTransparency = 0.4}, 0.25)
            end
        end
    end
    
    UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == ToggleKey then
            ToggleUI()
        end
    end)
    
    -- Tabs + Elements system
    local Tabs = {}
    local CurrentTab = nil
    
    local WindowAPI = {}
    
    function WindowAPI:CreateTab(opts)
        opts = opts or {}
        local Name = opts.Name or "Tab"
        local TabIcon = opts.Icon
        
        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, -12, 0, 36),
            Position = UDim2.fromOffset(6, 0),
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = TabContainer,
        })
        Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = TabBtn})
        
        local IconImg
        if TabIcon then
            IconImg = Create("ImageLabel", {
                Size = UDim2.fromOffset(18, 18),
                Position = UDim2.fromOffset(Compact and 19 or 10, 9),
                BackgroundTransparency = 1,
                Image = TabIcon,
                ImageColor3 = Theme.Muted,
                Parent = TabBtn,
            })
        end
        
        local TabLabel
        if not Compact then
            TabLabel = Create("TextLabel", {
                Size = UDim2.new(1, -40, 1, 0),
                Position = UDim2.fromOffset(36, 0),
                BackgroundTransparency = 1,
                Text = Name,
                TextColor3 = Theme.Muted,
                Font = Enum.Font.GothamMedium,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = TabBtn,
            })
        end
        
        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, -36),
            Position = UDim2.fromOffset(0, 36),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Parent = Pages,
        })
        
        local PageLayout = Create("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Page,
        })
        
        local function Select()
            for _, t in pairs(Tabs) do
                t.Page.Visible = false
                Tween(t.Btn, {BackgroundTransparency = 1}, 0.2)
                if t.Icon then t.Icon.ImageColor3 = Theme.Muted end
                if t.Label then t.Label.TextColor3 = Theme.Muted end
            end
            Page.Visible = true
            Tween(TabBtn, {BackgroundTransparency = 0.6}, 0.2)
            if IconImg then IconImg.ImageColor3 = Theme.Accent end
            if TabLabel then TabLabel.TextColor3 = Theme.Text end
            ContentTitle.Text = Name:lower()
            CurrentTab = Name
        end
        
        TabBtn.MouseButton1Click:Connect(Select)
        
        local tabData = {
            Btn = TabBtn,
            Page = Page,
            Icon = IconImg,
            Label = TabLabel,
            Select = Select,
        }
        table.insert(Tabs, tabData)
        
        if #Tabs == 1 then
            Select()
        end
        
        -- Section creator
        local TabAPI = {}
        
        function TabAPI:CreateSection(name)
            local SectionFrame = Create("Frame", {
                Size = UDim2.new(1, -4, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Surface,
                BackgroundTransparency = 0.3,
                BorderSizePixel = 0,
                Parent = Page,
            })
            Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = SectionFrame})
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 10),
                PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                Parent = SectionFrame,
            })
            
            local SectionTitle = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                Text = name or "Section",
                TextColor3 = Theme.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = SectionFrame,
            })
            
            local SectionList = Create("UIListLayout", {
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = SectionFrame,
            })
            
            local SectionAPI = {}
            
            -- Toggle
            function SectionAPI:CreateToggle(opts)
                opts = opts or {}
                local Holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    Parent = SectionFrame,
                })
                
                Create("TextLabel", {
                    Size = UDim2.new(1, -50, 1, 0),
                    BackgroundTransparency = 1,
                    Text = opts.Name or "Toggle",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Holder,
                })
                
                local ToggleBg = Create("Frame", {
                    Size = UDim2.fromOffset(40, 22),
                    Position = UDim2.new(1, -40, 0.5, -11),
                    BackgroundColor3 = Theme.Border,
                    BorderSizePixel = 0,
                    Parent = Holder,
                })
                Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = ToggleBg})
                
                local Knob = Create("Frame", {
                    Size = UDim2.fromOffset(16, 16),
                    Position = UDim2.fromOffset(3, 3),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    Parent = ToggleBg,
                })
                Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = Knob})
                
                local state = opts.Default or false
                local function Set(v)
                    state = v
                    Tween(ToggleBg, {BackgroundColor3 = state and Theme.Accent or Theme.Border}, 0.2)
                    Tween(Knob, {Position = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)}, 0.2)
                    if opts.Callback then opts.Callback(state) end
                end
                Set(state)
                
                ToggleBg.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        Set(not state)
                    end
                end)
                
                return {Set = Set, Get = function() return state end}
            end
            
            -- Slider
            function SectionAPI:CreateSlider(opts)
                opts = opts or {}
                local min, max = opts.Min or 0, opts.Max or 100
                local value = opts.Default or min
                
                local Holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 42),
                    BackgroundTransparency = 1,
                    Parent = SectionFrame,
                })
                
                local Title = Create("TextLabel", {
                    Size = UDim2.new(1, -60, 0, 18),
                    BackgroundTransparency = 1,
                    Text = opts.Name or "Slider",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Holder,
                })
                
                local ValueLabel = Create("TextLabel", {
                    Size = UDim2.fromOffset(55, 18),
                    Position = UDim2.new(1, -55, 0, 0),
                    BackgroundTransparency = 1,
                    Text = tostring(value) .. (opts.Suffix or ""),
                    TextColor3 = Theme.Muted,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = Holder,
                })
                
                local BarBg = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 6),
                    Position = UDim2.fromOffset(0, 26),
                    BackgroundColor3 = Theme.Border,
                    BorderSizePixel = 0,
                    Parent = Holder,
                })
                Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = BarBg})
                
                local Fill = Create("Frame", {
                    Size = UDim2.fromScale((value - min) / (max - min), 1),
                    BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0,
                    Parent = BarBg,
                })
                Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = Fill})
                
                local sliding = false
                local function Update(pos)
                    local rel = math.clamp((pos - BarBg.AbsolutePosition.X) / BarBg.AbsoluteSize.X, 0, 1)
                    value = math.floor(min + (max - min) * rel + 0.5)
                    Fill.Size = UDim2.fromScale(rel, 1)
                    ValueLabel.Text = tostring(value) .. (opts.Suffix or "")
                    if opts.Callback then opts.Callback(value) end
                end
                
                BarBg.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        Update(input.Position.X)
                    end
                end)
                
                UserInputService.InputChanged:Connect(function(input)
                    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        Update(input.Position.X)
                    end
                end)
                
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = false
                    end
                end)
                
                return {Set = function(v)
                    value = math.clamp(v, min, max)
                    local rel = (value - min) / (max - min)
                    Fill.Size = UDim2.fromScale(rel, 1)
                    ValueLabel.Text = tostring(value) .. (opts.Suffix or "")
                end}
            end
            
            -- Button
            function SectionAPI:CreateButton(opts)
                opts = opts or {}
                local Btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = Theme.Accent,
                    Text = opts.Name or "Button",
                    TextColor3 = Color3.fromRGB(20, 20, 20),
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    AutoButtonColor = false,
                    Parent = SectionFrame,
                })
                Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = Btn})
                
                Btn.MouseButton1Click:Connect(function()
                    if opts.Callback then opts.Callback() end
                end)
                
                Btn.MouseEnter:Connect(function()
                    Tween(Btn, {BackgroundTransparency = 0.15}, 0.15)
                end)
                Btn.MouseLeave:Connect(function()
                    Tween(Btn, {BackgroundTransparency = 0}, 0.15)
                end)
            end
            
            -- Dropdown
            function SectionAPI:CreateDropdown(opts)
                opts = opts or {}
                local options = opts.Options or {"Option 1"}
                local selected = opts.Default or options[1]
                
                local Holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundTransparency = 1,
                    Parent = SectionFrame,
                })
                
                Create("TextLabel", {
                    Size = UDim2.new(0.45, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Text = opts.Name or "Dropdown",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Holder,
                })
                
                local DropBtn = Create("TextButton", {
                    Size = UDim2.new(0.52, 0, 1, 0),
                    Position = UDim2.new(0.48, 0, 0, 0),
                    BackgroundColor3 = Theme.Border,
                    Text = selected,
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    AutoButtonColor = false,
                    Parent = Holder,
                })
                Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = DropBtn})
                
                DropBtn.MouseButton1Click:Connect(function()
                    -- simple cycle for compactness (full list can be expanded later)
                    local idx = table.find(options, selected) or 1
                    idx = idx % #options + 1
                    selected = options[idx]
                    DropBtn.Text = selected
                    if opts.Callback then opts.Callback(selected) end
                end)
            end
            
            -- Color Picker (simple)
            function SectionAPI:CreateColorPicker(opts)
                opts = opts or {}
                local color = opts.Default or Theme.Accent
                
                local Holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 28),
                    BackgroundTransparency = 1,
                    Parent = SectionFrame,
                })
                
                Create("TextLabel", {
                    Size = UDim2.new(1, -40, 1, 0),
                    BackgroundTransparency = 1,
                    Text = opts.Name or "Color",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Holder,
                })
                
                local Preview = Create("TextButton", {
                    Size = UDim2.fromOffset(28, 22),
                    Position = UDim2.new(1, -28, 0.5, -11),
                    BackgroundColor3 = color,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = Holder,
                })
                Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = Preview})
                
                -- simple hue cycle on click (full HSV picker can be added)
                Preview.MouseButton1Click:Connect(function()
                    local h, s, v = color:ToHSV()
                    h = (h + 0.12) % 1
                    color = Color3.fromHSV(h, s, v)
                    Preview.BackgroundColor3 = color
                    if opts.Callback then opts.Callback(color) end
                end)
            end
            
            -- Input
            function SectionAPI:CreateInput(opts)
                opts = opts or {}
                local Holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundTransparency = 1,
                    Parent = SectionFrame,
                })
                
                Create("TextLabel", {
                    Size = UDim2.new(0.4, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Text = opts.Name or "Input",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Holder,
                })
                
                local Box = Create("TextBox", {
                    Size = UDim2.new(0.58, 0, 1, 0),
                    Position = UDim2.new(0.42, 0, 0, 0),
                    BackgroundColor3 = Theme.Border,
                    Text = "",
                    PlaceholderText = opts.Placeholder or "",
                    PlaceholderColor3 = Theme.Muted,
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    ClearTextOnFocus = false,
                    Parent = Holder,
                })
                Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = Box})
                
                Box.FocusLost:Connect(function(enter)
                    if opts.Callback then opts.Callback(Box.Text) end
                end)
            end
            
            return SectionAPI
        end
        
        return TabAPI
    end
    
    function WindowAPI:SetTheme(name)
        local t = Themes[name]
        if not t then return end
        Theme = t
        -- live update would require caching all elements; for now user can recreate
        print("Theme set to", name, "- restart UI for full effect or extend with live recolor")
    end
    
    function WindowAPI:SetWeather(mode)
        if stopWeather then stopWeather() end
        currentWeather = mode
        stopWeather = CreateWeather(ScreenGui, mode)
    end
    
    function WindowAPI:SaveConfig(name)
        -- simple example - expand with real HttpService or writefile if executor supports
        print("Config saved:", name)
    end
    
    function WindowAPI:LoadConfig(name)
        print("Config loaded:", name)
    end
    
    function WindowAPI:Toggle()
        ToggleUI()
    end
    
    -- Center on first load
    Main.Position = UDim2.fromScale(0.5, 0.5)
    
    return WindowAPI
end

return Library
