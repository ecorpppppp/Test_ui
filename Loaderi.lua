local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

local Library = {}

Library.Theme = {
    Background = Color3.fromRGB(16, 16, 16),
    Sidebar = Color3.fromRGB(18, 18, 18),
    Surface = Color3.fromRGB(26, 26, 26),
    SurfaceHover = Color3.fromRGB(34, 34, 34),
    Stroke = Color3.fromRGB(42, 42, 42),
    Text = Color3.fromRGB(242, 242, 242),
    SubText = Color3.fromRGB(145, 145, 145),
    Accent = Color3.fromRGB(183, 243, 74)
}

local function Create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then
            inst[k] = v
        end
    end
    if props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

local function MakeDraggable(handle, target)
    local dragging, dragInput, dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local function GetParentGui()
    local ok, res = pcall(function()
        return gethui and gethui() or CoreGui
    end)
    if ok and res then
        return res
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

function Library:CreateWindow(config)
    config = config or {}
    local titleText = config.Title or "SkidHub"
    local subtitleText = config.Subtitle or "Made By e_corp"
    local size = config.Size or UDim2.new(0, 660, 0, 410)

    local parentGui = GetParentGui()
    local existing = parentGui:FindFirstChild("SidebarHubUI")
    if existing then
        existing:Destroy()
    end

    local ScreenGui = Create("ScreenGui", {
        Name = "SidebarHubUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = parentGui
    })

    -- Main Window
    local Main = Create("Frame", {
        Name = "Main",
        Size = size,
        Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Main })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = Main })

    -- Minimized Pill (top-center style from screenshot 1)
    local MiniPill = Create("TextButton", {
        Name = "MiniPill",
        Size = UDim2.new(0, 175, 0, 34),
        Position = UDim2.new(0.5, -87, 0, 12),
        BackgroundColor3 = self.Theme.Background,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        Parent = ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = MiniPill })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = MiniPill })
    MakeDraggable(MiniPill, MiniPill)

    Create("Frame", {
        Size = UDim2.new(0, 8, 0, 8),
        Position = UDim2.new(0, 14, 0.5, -4),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        Parent = MiniPill
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = MiniPill:FindFirstChildOfClass("Frame") })

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 1, 0),
        Position = UDim2.new(0, 28, 0, 0),
        BackgroundTransparency = 1,
        Text = titleText .. "   •   Open",
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = MiniPill
    })

    MiniPill.MouseButton1Click:Connect(function()
        MiniPill.Visible = false
        Main.Visible = true
    end)

    -- Left Sidebar
    local sidebarWidth = 175
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BackgroundColor3 = self.Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = Main
    })
    Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = self.Theme.Stroke,
        BorderSizePixel = 0,
        Parent = Sidebar
    })
    MakeDraggable(Sidebar, Main)

    -- Brand Header
    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20),
        Position = UDim2.new(0, 14, 0, 14),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = self.Theme.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Sidebar
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 16),
        Position = UDim2.new(0, 14, 0, 32),
        BackgroundTransparency = 1,
        Text = subtitleText,
        TextColor3 = self.Theme.SubText,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Sidebar
    })

    -- Tab List
    local TabList = Create("ScrollingFrame", {
        Size = UDim2.new(1, -16, 1, -124),
        Position = UDim2.new(0, 8, 0, 58),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TabList
    })

    -- Sidebar Footer (User + Game status)
    local Footer = Create("Frame", {
        Size = UDim2.new(1, -16, 0, 52),
        Position = UDim2.new(0, 8, 1, -60),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Parent = Sidebar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Footer })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = Footer })

    local AvatarImg = Create("ImageLabel", {
        Size = UDim2.new(0, 32, 0, 32),
        Position = UDim2.new(0, 10, 0.5, -16),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        Image = "",
        Parent = Footer
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = AvatarImg })

    task.spawn(function()
        local ok, content = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and content then
            AvatarImg.Image = content
        end
    end)

    Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 16),
        Position = UDim2.new(0, 48, 0, 9),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Footer
    })

    local gameLabelText = "Unknown game"
    pcall(function()
        local info = game:GetService("MarketplaceService"):GetProductInfoAsync(game.PlaceId)
        if info and info.Name then
            gameLabelText = info.Name
        end
    end)

    Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 14),
        Position = UDim2.new(0, 48, 0, 26),
        BackgroundTransparency = 1,
        Text = gameLabelText,
        TextColor3 = self.Theme.SubText,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Footer
    })

    -- Right Content Area
    local ContentArea = Create("Frame", {
        Name = "ContentArea",
        Size = UDim2.new(1, -sidebarWidth, 1, 0),
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        Parent = Main
    })

    -- Top Header Bar inside ContentArea
    local Header = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        Parent = ContentArea
    })
    MakeDraggable(Header, Main)

    local ActiveIcon = Create("TextLabel", {
        Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(0, 18, 0.5, -11),
        BackgroundTransparency = 1,
        Text = "⌂",
        TextColor3 = self.Theme.Accent,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        Parent = Header
    })

    local ActiveTitle = Create("TextLabel", {
        Size = UDim2.new(0, 180, 1, 0),
        Position = UDim2.new(0, 44, 0, 0),
        BackgroundTransparency = 1,
        Text = "Home",
        TextColor3 = self.Theme.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Header
    })

    -- Search Box
    local SearchBoxFrame = Create("Frame", {
        Size = UDim2.new(0, 155, 0, 28),
        Position = UDim2.new(1, -200, 0.5, -14),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Parent = Header
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = SearchBoxFrame })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = SearchBoxFrame })

    local SearchInput = Create("TextBox", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "Search",
        PlaceholderColor3 = self.Theme.SubText,
        Text = "",
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = SearchBoxFrame
    })

    -- Collapse / Minimize Button (top right)
    local CollapseBtn = Create("TextButton", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -38, 0.5, -14),
        BackgroundColor3 = self.Theme.Surface,
        Text = "↙↗",
        TextColor3 = self.Theme.SubText,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        Parent = Header
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = CollapseBtn })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = CollapseBtn })

    CollapseBtn.MouseButton1Click:Connect(function()
        Main.Visible = false
        MiniPill.Visible = true
    end)

    local PageHost = Create("Frame", {
        Size = UDim2.new(1, -32, 1, -56),
        Position = UDim2.new(0, 16, 0, 50),
        BackgroundTransparency = 1,
        Parent = ContentArea
    })

    local Window = {
        Tabs = {},
        FirstTab = true
    }

    local function ApplySearch(query)
        query = string.lower(query or "")
        for _, t in ipairs(Window.Tabs) do
            for _, item in ipairs(t.Searchables) do
                if query == "" then
                    item.Instance.Visible = item.DefaultVisible
                else
                    item.Instance.Visible = string.find(string.lower(item.Label), query, 1, true) ~= nil
                end
            end
        end
    end

    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        ApplySearch(SearchInput.Text)
    end)

    function Window:AddTab(name, icon)
        icon = icon or "•"
        local isFirst = self.FirstTab
        self.FirstTab = false

        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = isFirst and Library.Theme.Surface or Library.Theme.Sidebar,
            BackgroundTransparency = isFirst and 0 or 1,
            Text = "",
            AutoButtonColor = false,
            Parent = TabList
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = TabBtn })

        local IconLbl = Create("TextLabel", {
            Size = UDim2.new(0, 20, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = icon,
            TextColor3 = isFirst and Library.Theme.Accent or Library.Theme.SubText,
            TextSize = 13,
            Font = Enum.Font.GothamBold,
            Parent = TabBtn
        })

        local TitleLbl = Create("TextLabel", {
            Size = UDim2.new(1, -36, 1, 0),
            Position = UDim2.new(0, 34, 0, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = isFirst and Library.Theme.Text or Library.Theme.SubText,
            TextSize = 12,
            Font = isFirst and Enum.Font.GothamBold or Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TabBtn
        })

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Library.Theme.Stroke,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = isFirst,
            Parent = PageHost
        })

        Create("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Page
        })

        Create("UIPadding", {
            PaddingBottom = UDim.new(0, 12),
            Parent = Page
        })

        local tabData = {
            Name = name,
            Icon = icon,
            Button = TabBtn,
            IconLabel = IconLbl,
            TitleLabel = TitleLbl,
            Page = Page,
            Searchables = {}
        }
        table.insert(self.Tabs, tabData)

        TabBtn.MouseButton1Click:Connect(function()
            ActiveTitle.Text = name
            ActiveIcon.Text = icon
            for _, other in ipairs(self.Tabs) do
                local active = (other == tabData)
                other.Page.Visible = active
                other.Button.BackgroundColor3 = Library.Theme.Surface
                other.Button.BackgroundTransparency = active and 0 or 1
                other.IconLabel.TextColor3 = active and Library.Theme.Accent or Library.Theme.SubText
                other.TitleLabel.TextColor3 = active and Library.Theme.Text or Library.Theme.SubText
                other.TitleLabel.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
            end
        end)

        local Tab = {}

        -- Profile + Stats + Server Card (Home layout from screenshot 4)
        function Tab:AddHomeDashboard()
            local container = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = Page
            })
            Create("UIListLayout", {
                Padding = UDim.new(0, 10),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = container
            })

            -- 1. Welcome Card
            local welcomeCard = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 128),
                BackgroundColor3 = Library.Theme.Surface,
                BorderSizePixel = 0,
                Parent = container
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = welcomeCard })
            Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = welcomeCard })

            Create("TextLabel", {
                Size = UDim2.new(1, -130, 0, 14),
                Position = UDim2.new(0, 14, 0, 12),
                BackgroundTransparency = 1,
                Text = "WELCOME BACK",
                TextColor3 = Library.Theme.SubText,
                TextSize = 10,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = welcomeCard
            })

            Create("TextLabel", {
                Size = UDim2.new(1, -130, 0, 22),
                Position = UDim2.new(0, 14, 0, 26),
                BackgroundTransparency = 1,
                Text = LocalPlayer.DisplayName,
                TextColor3 = Library.Theme.Text,
                TextSize = 17,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = welcomeCard
            })

            Create("TextLabel", {
                Size = UDim2.new(1, -130, 0, 16),
                Position = UDim2.new(0, 14, 0, 48),
                BackgroundTransparency = 1,
                Text = "@" .. LocalPlayer.Name,
                TextColor3 = Library.Theme.SubText,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = welcomeCard
            })

            local function MakePillBtn(text, xOffset)
                local b = Create("TextButton", {
                    Size = UDim2.new(0, 74, 0, 24),
                    Position = UDim2.new(0, xOffset, 0, 88),
                    BackgroundColor3 = Library.Theme.Background,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    Parent = welcomeCard
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = b })
                Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = b })
                return b
            end

            local copyIdBtn = MakePillBtn("ID: " .. tostring(LocalPlayer.UserId), 14)
            copyIdBtn.MouseButton1Click:Connect(function()
                if setclipboard then setclipboard(tostring(LocalPlayer.UserId)) end
            end)

            local copyNameBtn = MakePillBtn("Name", 94)
            copyNameBtn.MouseButton1Click:Connect(function()
                if setclipboard then setclipboard(LocalPlayer.Name) end
            end)

            local bigAvatar = Create("ImageLabel", {
                Size = UDim2.new(0, 104, 0, 104),
                Position = UDim2.new(1, -118, 0.5, -52),
                BackgroundColor3 = Library.Theme.Background,
                BorderSizePixel = 0,
                Image = AvatarImg.Image,
                Parent = welcomeCard
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = bigAvatar })

            task.spawn(function()
                local ok, content = pcall(function()
                    return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size150x150)
                end)
                if ok and content then
                    bigAvatar.Image = content
                end
            end)

            -- 2. FPS & Ping Card
            local statsCard = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 96),
                BackgroundColor3 = Library.Theme.Surface,
                BorderSizePixel = 0,
                Parent = container
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = statsCard })
            Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = statsCard })

            local fpsVal = Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 0, 22),
                Position = UDim2.new(0, 14, 0, 22),
                BackgroundTransparency = 1,
                Text = "60 fps",
                TextColor3 = Library.Theme.Text,
                TextSize = 15,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            local fpsMeta = Create("TextLabel", {
                Size = UDim2.new(0.45, -14, 0, 14),
                Position = UDim2.new(0, 14, 0, 8),
                BackgroundTransparency = 1,
                Text = "FPS",
                TextColor3 = Library.Theme.SubText,
                TextSize = 10,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            local pingVal = Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 0, 22),
                Position = UDim2.new(0.52, 0, 0, 22),
                BackgroundTransparency = 1,
                Text = "0 ms",
                TextColor3 = Library.Theme.Text,
                TextSize = 15,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 0, 14),
                Position = UDim2.new(0.52, 0, 0, 8),
                BackgroundTransparency = 1,
                Text = "Ping",
                TextColor3 = Library.Theme.SubText,
                TextSize = 10,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            local playersCount = Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 0, 16),
                Position = UDim2.new(0, 14, 0, 56),
                BackgroundTransparency = 1,
                Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers,
                TextColor3 = Library.Theme.Text,
                TextSize = 12,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 0, 14),
                Position = UDim2.new(0, 14, 0, 72),
                BackgroundTransparency = 1,
                Text = "Players",
                TextColor3 = Library.Theme.SubText,
                TextSize = 10,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            local sessionLbl = Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 0, 16),
                Position = UDim2.new(0.52, 0, 0, 56),
                BackgroundTransparency = 1,
                Text = "0s",
                TextColor3 = Library.Theme.Text,
                TextSize = 12,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            Create("TextLabel", {
                Size = UDim2.new(0.45, 0, 0, 14),
                Position = UDim2.new(0.52, 0, 0, 72),
                BackgroundTransparency = 1,
                Text = "Session",
                TextColor3 = Library.Theme.SubText,
                TextSize = 10,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = statsCard
            })

            local startTime = os.clock()
            local frames, elapsed = 0, 0
            RunService.RenderStepped:Connect(function(dt)
                frames += 1
                elapsed += dt
                if elapsed >= 0.5 then
                    local fps = math.floor(frames / elapsed)
                    fpsVal.Text = tostring(fps) .. " fps"
                    fpsMeta.Text = "FPS   •   avg " .. tostring(fps)
                    frames, elapsed = 0, 0
                end
                local ping = 0
                pcall(function()
                    ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
                end)
                pingVal.Text = tostring(ping) .. " ms"
                playersCount.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers
                sessionLbl.Text = tostring(math.floor(os.clock() - startTime)) .. "s"
            end)

            -- 3. Server / Game Card
            local serverCard = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 112),
                BackgroundColor3 = Library.Theme.Surface,
                BorderSizePixel = 0,
                Parent = container
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = serverCard })
            Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = serverCard })

            Create("TextLabel", {
                Size = UDim2.new(1, -28, 0, 18),
                Position = UDim2.new(0, 14, 0, 10),
                BackgroundTransparency = 1,
                Text = gameLabelText,
                TextColor3 = Library.Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = serverCard
            })

            Create("TextLabel", {
                Size = UDim2.new(1, -28, 0, 14),
                Position = UDim2.new(0, 14, 0, 26),
                BackgroundTransparency = 1,
                Text = "Job " .. string.sub(game.JobId ~= "" and game.JobId or "local", 1, 12) .. " • Place " .. tostring(game.PlaceId),
                TextColor3 = Library.Theme.SubText,
                TextSize = 10,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = serverCard
            })

            local actions = {
                { "Rejoin", function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end },
                { "Hop", function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end },
                { "Copy Job", function() if setclipboard then setclipboard(game.JobId) end end }
            }

            for idx, act in ipairs(actions) do
                local btn = Create("TextButton", {
                    Size = UDim2.new(0.31, 0, 0, 44),
                    Position = UDim2.new(0.02 + (idx - 1) * 0.325, 0, 0, 54),
                    BackgroundColor3 = Library.Theme.Background,
                    Text = act[1],
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    Parent = serverCard
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btn })
                Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = btn })
                btn.MouseButton1Click:Connect(act[2])
            end

            table.insert(tabData.Searchables, { Instance = container, Label = "Home Welcome FPS Ping Rejoin Hop", DefaultVisible = true })
        end

        -- Collapsible Section Card (like "Aim" in screenshot 3)
        function Tab:AddSection(title)
            local card = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundColor3 = Library.Theme.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = card })
            Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = card })

            local headerBtn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundTransparency = 1,
                Text = "",
                Parent = card
            })

            Create("TextLabel", {
                Size = UDim2.new(1, -60, 1, 0),
                Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1,
                Text = title,
                TextColor3 = Library.Theme.Text,
                TextSize = 12,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = headerBtn
            })

            local arrow = Create("TextLabel", {
                Size = UDim2.new(0, 24, 1, 0),
                Position = UDim2.new(1, -30, 0, 0),
                BackgroundTransparency = 1,
                Text = "⌄",
                TextColor3 = Library.Theme.SubText,
                TextSize = 14,
                Font = Enum.Font.GothamBold,
                Parent = headerBtn
            })

            local itemsHolder = Create("Frame", {
                Size = UDim2.new(1, -24, 0, 0),
                Position = UDim2.new(0, 12, 0, 38),
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = card
            })
            local listLayout = Create("UIListLayout", {
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = itemsHolder
            })
            Create("UIPadding", {
                PaddingBottom = UDim.new(0, 10),
                Parent = itemsHolder
            })

            local open = true
            local function Resize()
                if open then
                    card.Size = UDim2.new(1, 0, 0, 48 + listLayout.AbsoluteContentSize.Y)
                    arrow.Text = "⌄"
                else
                    card.Size = UDim2.new(1, 0, 0, 36)
                    arrow.Text = "›"
                end
            end

            listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(Resize)
            headerBtn.MouseButton1Click:Connect(function()
                open = not open
                Resize()
            end)

            table.insert(tabData.Searchables, { Instance = card, Label = title, DefaultVisible = true })

            local Section = {}

            function Section:AddToggle(text, default, callback)
                local state = default or false
                callback = callback or function() end

                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundTransparency = 1,
                    Parent = itemsHolder
                })

                Create("TextLabel", {
                    Size = UDim2.new(1, -56, 1, 0),
                    Position = UDim2.new(0, 2, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = row
                })

                local track = Create("TextButton", {
                    Size = UDim2.new(0, 34, 0, 18),
                    Position = UDim2.new(1, -36, 0.5, -9),
                    BackgroundColor3 = state and Library.Theme.Accent or Color3.fromRGB(58, 58, 58),
                    Text = "",
                    AutoButtonColor = false,
                    Parent = row
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })

                local knob = Create("Frame", {
                    Size = UDim2.new(0, 14, 0, 14),
                    Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
                    BackgroundColor3 = state and Color3.fromRGB(16, 16, 16) or Library.Theme.Text,
                    BorderSizePixel = 0,
                    Parent = track
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

                local function Toggle()
                    state = not state
                    TweenService:Create(track, TweenInfo.new(0.14), {
                        BackgroundColor3 = state and Library.Theme.Accent or Color3.fromRGB(58, 58, 58)
                    }):Play()
                    TweenService:Create(knob, TweenInfo.new(0.14), {
                        Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
                        BackgroundColor3 = state and Color3.fromRGB(16, 16, 16) or Library.Theme.Text
                    }):Play()
                    callback(state)
                end

                track.MouseButton1Click:Connect(Toggle)
                Resize()

                table.insert(tabData.Searchables, { Instance = row, Label = title .. " " .. text, DefaultVisible = true })
            end

            function Section:AddButton(text, callback)
                callback = callback or function() end
                local btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = Library.Theme.Background,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    Parent = itemsHolder
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btn })
                Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = btn })
                btn.MouseButton1Click:Connect(callback)
                Resize()

                table.insert(tabData.Searchables, { Instance = btn, Label = title .. " " .. text, DefaultVisible = true })
            end

            function Section:AddSlider(text, min, max, default, callback)
                min = min or 0
                max = max or 100
                default = math.clamp(default or min, min, max)
                callback = callback or function() end

                local holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 40),
                    BackgroundTransparency = 1,
                    Parent = itemsHolder
                })

                Create("TextLabel", {
                    Size = UDim2.new(0.7, 0, 0, 16),
                    Position = UDim2.new(0, 2, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = holder
                })

                local valLbl = Create("TextLabel", {
                    Size = UDim2.new(0.3, -2, 0, 16),
                    Position = UDim2.new(0.7, 0, 0, 0),
                    BackgroundTransparency = 1,
                    Text = tostring(default),
                    TextColor3 = Library.Theme.Accent,
                    TextSize = 12,
                    Font = Enum.Font.GothamBold,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = holder
                })

                local bar = Create("Frame", {
                    Size = UDim2.new(1, -4, 0, 6),
                    Position = UDim2.new(0, 2, 0, 24),
                    BackgroundColor3 = Library.Theme.Background,
                    BorderSizePixel = 0,
                    Parent = holder
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = bar })

                local fill = Create("Frame", {
                    Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
                    BackgroundColor3 = Library.Theme.Accent,
                    BorderSizePixel = 0,
                    Parent = bar
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill })

                local dragging = false
                local function SetX(x)
                    local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                    local v = math.floor(min + (max - min) * alpha)
                    fill.Size = UDim2.new(alpha, 0, 1, 0)
                    valLbl.Text = tostring(v)
                    callback(v)
                end

                bar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        SetX(input.Position.X)
                    end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        SetX(input.Position.X)
                    end
                end)

                Resize()
                table.insert(tabData.Searchables, { Instance = holder, Label = title .. " " .. text, DefaultVisible = true })
            end

            return Section
        end

        return Tab
    end

    return Window
end

return Library
