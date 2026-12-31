local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local Library = {}

Library.Theme = {
    Background = Color3.fromRGB(14, 14, 14),
    Sidebar = Color3.fromRGB(16, 16, 16),
    Surface = Color3.fromRGB(23, 23, 23),
    Groupbox = Color3.fromRGB(20, 20, 20),
    Stroke = Color3.fromRGB(38, 38, 38),
    Text = Color3.fromRGB(240, 240, 240),
    SubText = Color3.fromRGB(140, 140, 140),
    Accent = Color3.fromRGB(183, 243, 74)
}

local LucideIcons = {
    home = "rbxassetid://10723407389",
    eye = "rbxassetid://10723346959",
    swords = "rbxassetid://10734975486",
    settings = "rbxassetid://10734950309",
    search = "rbxassetid://10734943674",
    minimize = "rbxassetid://10734895698",
    chevron_down = "rbxassetid://10709790948",
    chevron_right = "rbxassetid://10709791437",
    copy = "rbxassetid://10709818534",
    refresh = "rbxassetid://10734933222",
    shuffle = "rbxassetid://10734951847",
    users = "rbxassetid://10734980286",
    trash = "rbxassetid://10747362241",
    layers = "rbxassetid://10723424505",
    sliders = "rbxassetid://10734963400",
    check = "rbxassetid://10709790644"
}

-- Normalize config tables so Name/name, Title/title, Size/size, etc. all work seamlessly
local function NormalizeConfig(cfg)
    if type(cfg) ~= "table" then
        return {}
    end
    local out = {}
    for k, v in pairs(cfg) do
        out[k] = v
        if type(k) == "string" then
            out[string.lower(k)] = v
        end
    end
    return out
end

local function Pick(cfg, keys, fallback)
    for _, key in ipairs(keys) do
        if cfg[key] ~= nil then
            return cfg[key]
        end
        local lower = string.lower(key)
        if cfg[lower] ~= nil then
            return cfg[lower]
        end
    end
    return fallback
end

local function ParseSize(raw, fallback)
    if typeof(raw) == "UDim2" then
        return raw
    end
    if type(raw) == "table" then
        local w = raw.X or raw.x or raw.Width or raw.width or raw[1]
        local h = raw.Y or raw.y or raw.Height or raw.height or raw[2]
        if tonumber(w) and tonumber(h) then
            return UDim2.new(0, tonumber(w), 0, tonumber(h))
        end
    elseif type(raw) == "string" then
        local wStr, hStr = string.match(raw, "^%s*(%d+)%s*[,xX]%s*(%d+)%s*$")
        if tonumber(wStr) and tonumber(hStr) then
            return UDim2.new(0, tonumber(wStr), 0, tonumber(hStr))
        end
    end
    return fallback
end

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

local function ResolveIconId(iconName)
    if not iconName then return nil end
    local id = LucideIcons[string.lower(tostring(iconName))] or tostring(iconName)
    if string.find(id, "rbxassetid://", 1, true) then
        return id
    end
    return nil
end

local function MakeIcon(parent, iconName, sizePx, color, pos)
    local id = ResolveIconId(iconName)
    local holder = Create("Frame", {
        Size = UDim2.new(0, sizePx, 0, sizePx),
        Position = pos or UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Parent = parent
    })

    if id then
        local img = Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = id,
            ImageColor3 = color or Library.Theme.SubText,
            ScaleType = Enum.ScaleType.Fit,
            Parent = holder
        })
        return holder, img
    end

    local dot = Create("Frame", {
        Size = UDim2.new(0, math.max(4, math.floor(sizePx * 0.45)), 0, math.max(4, math.floor(sizePx * 0.45))),
        Position = UDim2.new(0.5, -math.max(2, math.floor(sizePx * 0.225)), 0.5, -math.max(2, math.floor(sizePx * 0.225))),
        BackgroundColor3 = color or Library.Theme.Accent,
        BorderSizePixel = 0,
        Parent = holder
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
    return holder, dot
end

local function MakeSmoothDraggable(handle, target, smoothness, onSync)
    smoothness = smoothness or 22
    local dragging = false
    local dragStart, targetStart
    local desiredPos = target.Position

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            targetStart = desiredPos
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            desiredPos = UDim2.new(
                targetStart.X.Scale,
                targetStart.X.Offset + delta.X,
                targetStart.Y.Scale,
                targetStart.Y.Offset + delta.Y
            )
            if onSync then
                onSync(desiredPos)
            end
        end
    end)

    RunService.RenderStepped:Connect(function(dt)
        if not target or not target.Parent or not target.Visible then return end
        local alpha = math.clamp(1 - math.exp(-smoothness * dt), 0, 1)
        local cur = target.Position
        target.Position = UDim2.new(
            cur.X.Scale + (desiredPos.X.Scale - cur.X.Scale) * alpha,
            cur.X.Offset + (desiredPos.X.Offset - cur.X.Offset) * alpha,
            cur.Y.Scale + (desiredPos.Y.Scale - cur.Y.Scale) * alpha,
            cur.Y.Offset + (desiredPos.Y.Offset - cur.Y.Offset) * alpha
        )
    end)

    return function(newPos)
        desiredPos = newPos
        target.Position = newPos
    end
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

function Library:CreateWindow(rawConfig)
    local cfg = NormalizeConfig(rawConfig)

    local titleText = Pick(cfg, { "Title", "Name", "HubTitle" }, "SkidHub")
    local subtitleText = Pick(cfg, { "Description", "Subtitle", "SubTitle" }, "Made By e_corp")
    local loadingTitleText = Pick(cfg, { "LoadingTitle", "LoaderTitle" }, titleText)
    local size = ParseSize(Pick(cfg, { "Size" }, nil), UDim2.new(0, 560, 0, 330))
    local showLoader = Pick(cfg, { "Loader", "ShowLoader", "Loading" }, true) ~= false

    -- Slower, smoother default open/close durations (adjustable via config or Window:SetAnimationSpeed)
    local openDuration = tonumber(Pick(cfg, { "OpenTime", "OpenSpeed", "ToggleOpenTime" }, 0.38)) or 0.38
    local closeDuration = tonumber(Pick(cfg, { "CloseTime", "CloseSpeed", "ToggleCloseTime" }, 0.34)) or 0.34

    local parentGui = GetParentGui()
    local existing = parentGui:FindFirstChild("CompactSidebarUI")
    if existing then
        existing:Destroy()
    end

    local ScreenGui = Create("ScreenGui", {
        Name = "CompactSidebarUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = parentGui
    })

    local defaultOpenPos = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2)
    local pillSize = UDim2.new(0, 152, 0, 30)
    local pillDefaultPos = UDim2.new(0.5, -pillSize.X.Offset / 2, 0, 10)
    local savedOpenPos = defaultOpenPos

    -- Main Window
    local Main = Create("Frame", {
        Name = "Main",
        Size = size,
        Position = defaultOpenPos,
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = not showLoader,
        Parent = ScreenGui
    })
    local mainCorner = Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Main })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = Main })

    local setMainPos
    setMainPos = MakeSmoothDraggable(Main, Main, 22, function(pos)
        savedOpenPos = pos
    end)

    -- Minimized Pill (acts as the toggle that morphs into the full UI)
    local MiniPill = Create("TextButton", {
        Name = "MiniPill",
        Size = pillSize,
        Position = pillDefaultPos,
        BackgroundColor3 = self.Theme.Background,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        Parent = ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = MiniPill })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = MiniPill })
    MakeSmoothDraggable(MiniPill, MiniPill, 22)

    local dot = Create("Frame", {
        Size = UDim2.new(0, 7, 0, 7),
        Position = UDim2.new(0, 12, 0.5, -3.5),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        Parent = MiniPill
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })

    local pillLabel = Create("TextLabel", {
        Size = UDim2.new(1, -26, 1, 0),
        Position = UDim2.new(0, 24, 0, 0),
        BackgroundTransparency = 1,
        Text = titleText .. "  •  Open",
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = MiniPill
    })

    -- Morph toggle: Pill expands smoothly into full UI; full UI morphs back into Pill
    local isAnimatingToggle = false
    local function SetWindowOpen(open)
        if isAnimatingToggle then return end
        isAnimatingToggle = true

        if open then
            local startPos = MiniPill.Visible and MiniPill.Position or pillDefaultPos
            MiniPill.Visible = false

            Main.Position = startPos
            Main.Size = pillSize
            mainCorner.CornerRadius = UDim.new(0, 15)
            Main.Visible = true

            local tweenInfo = TweenInfo.new(openDuration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local morphSize = TweenService:Create(Main, tweenInfo, { Size = size })
            local morphPos = TweenService:Create(Main, tweenInfo, { Position = savedOpenPos })
            local morphCorner = TweenService:Create(mainCorner, tweenInfo, { CornerRadius = UDim.new(0, 8) })

            morphSize:Play()
            morphPos:Play()
            morphCorner:Play()

            morphSize.Completed:Connect(function()
                setMainPos(savedOpenPos)
                isAnimatingToggle = false
            end)
        else
            savedOpenPos = Main.Position
            local targetPos = MiniPill.Visible and MiniPill.Position or pillDefaultPos

            local tweenInfo = TweenInfo.new(closeDuration, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            local shrinkSize = TweenService:Create(Main, tweenInfo, { Size = pillSize })
            local shrinkPos = TweenService:Create(Main, tweenInfo, { Position = targetPos })
            local shrinkCorner = TweenService:Create(mainCorner, tweenInfo, { CornerRadius = UDim.new(0, 15) })

            shrinkSize:Play()
            shrinkPos:Play()
            shrinkCorner:Play()

            shrinkSize.Completed:Connect(function()
                Main.Visible = false
                Main.Size = size
                mainCorner.CornerRadius = UDim.new(0, 8)
                setMainPos(savedOpenPos)

                MiniPill.Position = targetPos
                MiniPill.Visible = true
                isAnimatingToggle = false
            end)
        end
    end

    MiniPill.MouseButton1Click:Connect(function()
        SetWindowOpen(true)
    end)

    -- Sidebar
    local sidebarWidth = 142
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

    Create("TextLabel", {
        Size = UDim2.new(1, -18, 0, 16),
        Position = UDim2.new(0, 12, 0, 11),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = self.Theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Sidebar
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -18, 0, 13),
        Position = UDim2.new(0, 12, 0, 26),
        BackgroundTransparency = 1,
        Text = subtitleText,
        TextColor3 = self.Theme.SubText,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Sidebar
    })

    local TabList = Create("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -98),
        Position = UDim2.new(0, 6, 0, 46),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TabList
    })

    -- Sidebar Footer
    local Footer = Create("Frame", {
        Size = UDim2.new(1, -12, 0, 42),
        Position = UDim2.new(0, 6, 1, -48),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Parent = Sidebar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Footer })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = Footer })

    local AvatarImg = Create("ImageLabel", {
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(0, 8, 0.5, -13),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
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
        Size = UDim2.new(1, -42, 0, 14),
        Position = UDim2.new(0, 39, 0, 7),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Footer
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -42, 0, 12),
        Position = UDim2.new(0, 39, 0, 21),
        BackgroundTransparency = 1,
        Text = "@" .. LocalPlayer.Name,
        TextColor3 = self.Theme.SubText,
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Footer
    })

    -- Content Area
    local ContentArea = Create("Frame", {
        Name = "ContentArea",
        Size = UDim2.new(1, -sidebarWidth, 1, 0),
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Main
    })

    local Header = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        Parent = ContentArea
    })

    local _, ActiveIconImg = MakeIcon(
        Header,
        "home",
        14,
        Library.Theme.Accent,
        UDim2.new(0, 14, 0.5, -7)
    )

    local ActiveTitle = Create("TextLabel", {
        Size = UDim2.new(0, 160, 1, 0),
        Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        Text = "Home",
        TextColor3 = self.Theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Header
    })

    local SearchFrame = Create("Frame", {
        Size = UDim2.new(0, 125, 0, 24),
        Position = UDim2.new(1, -162, 0.5, -12),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Parent = Header
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = SearchFrame })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = SearchFrame })

    local SearchInput = Create("TextBox", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "Search",
        PlaceholderColor3 = self.Theme.SubText,
        Text = "",
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = SearchFrame
    })

    local CollapseBtn = Create("TextButton", {
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(1, -32, 0.5, -12),
        BackgroundColor3 = self.Theme.Surface,
        Text = "",
        AutoButtonColor = false,
        Parent = Header
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = CollapseBtn })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = CollapseBtn })
    MakeIcon(CollapseBtn, "minimize", 12, Library.Theme.SubText, UDim2.new(0.5, -6, 0.5, -6))

    CollapseBtn.MouseButton1Click:Connect(function()
        SetWindowOpen(false)
    end)

    local PageHost = Create("Frame", {
        Size = UDim2.new(1, -28, 1, -48),
        Position = UDim2.new(0, 14, 0, 44),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = ContentArea
    })

    local Window = {
        Tabs = {},
        FirstTab = true,
        Toggle = function(_, state)
            if state == nil then
                SetWindowOpen(not Main.Visible)
            else
                SetWindowOpen(state)
            end
        end,
        SetAnimationSpeed = function(_, newOpenTime, newCloseTime)
            if tonumber(newOpenTime) then
                openDuration = tonumber(newOpenTime)
            end
            if tonumber(newCloseTime) then
                closeDuration = tonumber(newCloseTime)
            end
        end
    }

    -- Startup Loader
    if showLoader then
        local loaderW, loaderH = 380, 190
        local LoaderCard = Create("Frame", {
            Name = "LoaderCard",
            Size = UDim2.new(0, loaderW, 0, loaderH),
            Position = UDim2.new(0.5, -loaderW / 2, 0.5, -loaderH / 2),
            BackgroundColor3 = self.Theme.Background,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = ScreenGui
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = LoaderCard })
        Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = LoaderCard })

        Create("TextLabel", {
            Size = UDim2.new(0, 220, 0, 20),
            Position = UDim2.new(0, 82, 0, 18),
            BackgroundTransparency = 1,
            Text = loadingTitleText,
            TextColor3 = self.Theme.Text,
            TextSize = 15,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = LoaderCard
        })

        Create("TextLabel", {
            Size = UDim2.new(0, 220, 0, 16),
            Position = UDim2.new(0, 82, 0, 38),
            BackgroundTransparency = 1,
            Text = subtitleText,
            TextColor3 = self.Theme.SubText,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = LoaderCard
        })

        local pctLabel = Create("TextLabel", {
            Size = UDim2.new(0, 60, 0, 20),
            Position = UDim2.new(1, -78, 0, 24),
            BackgroundTransparency = 1,
            Text = "0%",
            TextColor3 = self.Theme.SubText,
            TextSize = 12,
            Font = Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = LoaderCard
        })

        Create("Frame", {
            Size = UDim2.new(1, -36, 0, 1),
            Position = UDim2.new(0, 18, 0, 66),
            BackgroundColor3 = self.Theme.Stroke,
            BorderSizePixel = 0,
            Parent = LoaderCard
        })

        local steps = {
            "Preparing interface",
            "Loading icons",
            "Almost there"
        }
        local stepRows = {}
        for i, stepText in ipairs(steps) do
            local yPos = 76 + (i - 1) * 28
            local row = Create("Frame", {
                Size = UDim2.new(1, -36, 0, 24),
                Position = UDim2.new(0, 18, 0, yPos),
                BackgroundTransparency = 1,
                Parent = LoaderCard
            })
            local _, sIcon = MakeIcon(row, "check", 13, Library.Theme.Accent, UDim2.new(0, 4, 0.5, -6.5))
            sIcon.ImageTransparency = 1

            local sLbl = Create("TextLabel", {
                Size = UDim2.new(1, -30, 1, 0),
                Position = UDim2.new(0, 26, 0, 0),
                BackgroundTransparency = 1,
                Text = stepText,
                TextColor3 = Library.Theme.SubText,
                TextSize = 12,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = row
            })
            stepRows[i] = { Icon = sIcon, Label = sLbl }
        end

        local barTrack = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 3),
            Position = UDim2.new(0, 0, 1, -3),
            BackgroundColor3 = self.Theme.Surface,
            BorderSizePixel = 0,
            Parent = LoaderCard
        })
        local barFill = Create("Frame", {
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = self.Theme.Accent,
            BorderSizePixel = 0,
            Parent = barTrack
        })

        task.spawn(function()
            local milestones = {
                { pct = 35, step = 1, waitTime = 0.22 },
                { pct = 70, step = 2, waitTime = 0.22 },
                { pct = 85, step = 3, waitTime = 0.22 },
                { pct = 100, step = 3, waitTime = 0.18 }
            }
            for _, m in ipairs(milestones) do
                pctLabel.Text = tostring(m.pct) .. "%"
                TweenService:Create(barFill, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.new(m.pct / 100, 0, 1, 0)
                }):Play()
                if stepRows[m.step] then
                    TweenService:Create(stepRows[m.step].Icon, TweenInfo.new(0.14), { ImageTransparency = 0 }):Play()
                    stepRows[m.step].Label.TextColor3 = Library.Theme.Text
                end
                task.wait(m.waitTime)
            end

            local fadeOut = TweenService:Create(LoaderCard, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Size = UDim2.new(0, loaderW, 0, 0)
            })
            fadeOut:Play()
            fadeOut.Completed:Wait()
            LoaderCard:Destroy()

            Main.Position = pillDefaultPos
            Main.Size = pillSize
            mainCorner.CornerRadius = UDim.new(0, 15)
            Main.Visible = true

            local info = TweenInfo.new(openDuration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TweenService:Create(Main, info, { Size = size }):Play()
            TweenService:Create(Main, info, { Position = defaultOpenPos }):Play()
            TweenService:Create(mainCorner, info, { CornerRadius = UDim.new(0, 8) }):Play()
        end)
    end

    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(SearchInput.Text)
        for _, t in ipairs(Window.Tabs) do
            for _, entry in ipairs(t.Searchables) do
                if q == "" then
                    entry.Inst.Visible = true
                else
                    entry.Inst.Visible = string.find(string.lower(entry.Key), q, 1, true) ~= nil
                end
            end
        end
    end)

    function Window:AddTab(rawName, rawIcon)
        local cfg = type(rawName) == "table" and NormalizeConfig(rawName) or {
            Name = rawName,
            Icon = rawIcon
        }
        local name = Pick(cfg, { "Name", "Title" }, "Tab")
        local iconName = Pick(cfg, { "Icon", "Image" }, "layers")

        local isFirst = self.FirstTab
        self.FirstTab = false

        if isFirst then
            ActiveTitle.Text = name
            local initId = ResolveIconId(iconName)
            if ActiveIconImg:IsA("ImageLabel") and initId then
                ActiveIconImg.Image = initId
            end
        end

        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundColor3 = Library.Theme.Surface,
            BackgroundTransparency = isFirst and 0 or 1,
            Text = "",
            AutoButtonColor = false,
            Parent = TabList
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = TabBtn })

        local _, TabIconImg = MakeIcon(
            TabBtn,
            iconName,
            13,
            isFirst and Library.Theme.Accent or Library.Theme.SubText,
            UDim2.new(0, 9, 0.5, -6.5)
        )

        local TabLbl = Create("TextLabel", {
            Size = UDim2.new(1, -30, 1, 0),
            Position = UDim2.new(0, 27, 0, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = isFirst and Library.Theme.Text or Library.Theme.SubText,
            TextSize = 11,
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
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Page
        })
        Create("UIPadding", {
            PaddingRight = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 10),
            Parent = Page
        })

        local tabObj = {
            Name = name,
            Icon = iconName,
            Button = TabBtn,
            IconObj = TabIconImg,
            Label = TabLbl,
            Page = Page,
            Searchables = {}
        }
        table.insert(self.Tabs, tabObj)

        TabBtn.MouseButton1Click:Connect(function()
            ActiveTitle.Text = name
            local newId = ResolveIconId(iconName)
            if ActiveIconImg:IsA("ImageLabel") and newId then
                ActiveIconImg.Image = newId
            end

            for _, other in ipairs(self.Tabs) do
                local active = (other == tabObj)
                other.Page.Visible = active
                other.Button.BackgroundTransparency = active and 0 or 1
                other.Label.TextColor3 = active and Library.Theme.Text or Library.Theme.SubText
                other.Label.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
                if other.IconObj:IsA("ImageLabel") then
                    other.IconObj.ImageColor3 = active and Library.Theme.Accent or Library.Theme.SubText
                end
            end
        end)

        local Tab = {}

        local function BuildControls(parentHolder, searchTag)
            local Controls = {}

            function Controls:AddLabel(rawArg)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or { Text = rawArg }
                local text = tostring(Pick(c, { "Text", "Name", "Title", "Description" }, ""))

                local lbl = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 18),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.SubText,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = parentHolder
                })
                table.insert(tabObj.Searchables, { Inst = lbl, Key = searchTag .. " " .. text })
                return {
                    Set = function(_, newVal) lbl.Text = tostring(newVal) end
                }
            end

            function Controls:AddButton(rawArg, rawCallback)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg,
                    Callback = rawCallback
                }
                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Button"))
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)

                local btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundColor3 = Library.Theme.Background,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    AutoButtonColor = false,
                    Parent = parentHolder
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = btn })
                Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = btn })

                btn.MouseButton1Click:Connect(function()
                    TweenService:Create(btn, TweenInfo.new(0.07), { BackgroundColor3 = Library.Theme.Surface }):Play()
                    task.wait(0.07)
                    TweenService:Create(btn, TweenInfo.new(0.07), { BackgroundColor3 = Library.Theme.Background }):Play()
                    if type(callback) == "function" then
                        callback()
                    end
                end)

                table.insert(tabObj.Searchables, { Inst = btn, Key = searchTag .. " " .. text })
                return btn
            end

            function Controls:AddToggle(rawArg, rawDefault, rawCallback)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg,
                    Default = rawDefault,
                    Callback = rawCallback
                }
                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Toggle"))
                local state = Pick(c, { "Default", "Value", "State" }, false) == true
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)

                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    Parent = parentHolder
                })

                Create("TextLabel", {
                    Size = UDim2.new(1, -44, 1, 0),
                    Position = UDim2.new(0, 2, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row
                })

                local track = Create("TextButton", {
                    Size = UDim2.new(0, 30, 0, 16),
                    Position = UDim2.new(1, -32, 0.5, -8),
                    BackgroundColor3 = state and Library.Theme.Accent or Color3.fromRGB(54, 54, 54),
                    Text = "",
                    AutoButtonColor = false,
                    Parent = row
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })

                local knob = Create("Frame", {
                    Size = UDim2.new(0, 12, 0, 12),
                    Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
                    BackgroundColor3 = state and Color3.fromRGB(14, 14, 14) or Library.Theme.Text,
                    BorderSizePixel = 0,
                    Parent = track
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

                local function ApplyState(newState, fireCb)
                    state = newState == true
                    TweenService:Create(track, TweenInfo.new(0.12), {
                        BackgroundColor3 = state and Library.Theme.Accent or Color3.fromRGB(54, 54, 54)
                    }):Play()
                    TweenService:Create(knob, TweenInfo.new(0.12), {
                        Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
                        BackgroundColor3 = state and Color3.fromRGB(14, 14, 14) or Library.Theme.Text
                    }):Play()
                    if fireCb and type(callback) == "function" then
                        callback(state)
                    end
                end

                track.MouseButton1Click:Connect(function()
                    ApplyState(not state, true)
                end)

                table.insert(tabObj.Searchables, { Inst = row, Key = searchTag .. " " .. text })
                return {
                    Set = function(_, v) ApplyState(v, true) end,
                    Get = function() return state end
                }
            end

            function Controls:AddSlider(rawArg, rawMin, rawMax, rawDefault, rawCallback)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg,
                    Min = rawMin,
                    Max = rawMax,
                    Default = rawDefault,
                    Callback = rawCallback
                }

                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Slider"))
                local min = tonumber(Pick(c, { "Min", "Minimum" }, 0)) or 0
                local max = tonumber(Pick(c, { "Max", "Maximum" }, 100)) or 100
                if max <= min then max = min + 1 end
                local step = tonumber(Pick(c, { "Step", "Increment" }, 1)) or 1
                if step <= 0 then step = 1 end
                local default = math.clamp(tonumber(Pick(c, { "Default", "Value" }, min)) or min, min, max)
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)

                local function RoundToStep(val)
                    local snapped = min + math.floor(((val - min) / step) + 0.5) * step
                    snapped = math.clamp(snapped, min, max)
                    if step >= 1 then
                        return math.floor(snapped + 0.5)
                    end
                    return math.floor(snapped * 100 + 0.5) / 100
                end

                default = RoundToStep(default)

                local holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundTransparency = 1,
                    Parent = parentHolder
                })

                Create("TextLabel", {
                    Size = UDim2.new(0.72, 0, 0, 14),
                    Position = UDim2.new(0, 2, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = holder
                })

                local valLbl = Create("TextLabel", {
                    Size = UDim2.new(0.28, -2, 0, 14),
                    Position = UDim2.new(0.72, 0, 0, 0),
                    BackgroundTransparency = 1,
                    Text = tostring(default),
                    TextColor3 = Library.Theme.Accent,
                    TextSize = 11,
                    Font = Enum.Font.GothamBold,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = holder
                })

                -- TextButton hitbox guarantees reliable touch & mouse input inside nested frames
                local sliderBtn = Create("TextButton", {
                    Size = UDim2.new(1, -4, 0, 16),
                    Position = UDim2.new(0, 2, 0, 15),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = holder
                })

                local bar = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 5),
                    Position = UDim2.new(0, 0, 0.5, -2.5),
                    BackgroundColor3 = Library.Theme.Background,
                    BorderSizePixel = 0,
                    Parent = sliderBtn
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = bar })

                local initAlpha = math.clamp((default - min) / (max - min), 0, 1)
                local fill = Create("Frame", {
                    Size = UDim2.new(initAlpha, 0, 1, 0),
                    BackgroundColor3 = Library.Theme.Accent,
                    BorderSizePixel = 0,
                    Parent = bar
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill })

                local currentVal = default
                local function SetValue(newVal, fireCb)
                    local snapped = RoundToStep(newVal)
                    local alpha = math.clamp((snapped - min) / (max - min), 0, 1)
                    fill.Size = UDim2.new(alpha, 0, 1, 0)
                    valLbl.Text = tostring(snapped)
                    if snapped ~= currentVal then
                        currentVal = snapped
                        if fireCb and type(callback) == "function" then
                            callback(currentVal)
                        end
                    elseif fireCb and type(callback) == "function" then
                        callback(currentVal)
                    end
                end

                local function UpdateFromScreenX(px)
                    local absPos = sliderBtn.AbsolutePosition.X
                    local absSize = sliderBtn.AbsoluteSize.X
                    if absSize <= 0 then return end
                    local alpha = math.clamp((px - absPos) / absSize, 0, 1)
                    SetValue(min + (max - min) * alpha, true)
                end

                local dragging = false
                sliderBtn.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        UpdateFromScreenX(input.Position.X)
                    end
                end)

                sliderBtn.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)

                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)

                UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        UpdateFromScreenX(input.Position.X)
                    end
                end)

                table.insert(tabObj.Searchables, { Inst = holder, Key = searchTag .. " " .. text })
                return {
                    Set = function(_, v) SetValue(v, true) end,
                    Get = function() return currentVal end
                }
            end

            return Controls
        end

        function Tab:AddSection(rawArg)
            local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or { Name = rawArg }
            local sectionTitle = tostring(Pick(c, { "Name", "Title", "Text" }, "Section"))

            local sectionFrame = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = Page
            })

            Create("UIListLayout", {
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = sectionFrame
            })

            local secHeader = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
                Text = string.upper(sectionTitle),
                TextColor3 = Library.Theme.SubText,
                TextSize = 10,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = sectionFrame
            })

            table.insert(tabObj.Searchables, { Inst = secHeader, Key = sectionTitle })

            local currentRow = nil
            local rowBoxes = {}
            local rowColumns = 2

            local function ReflowRow()
                if not currentRow or #rowBoxes == 0 then return end
                local availW = PageHost.AbsoluteSize.X - 6
                if availW <= 0 then
                    availW = size.X.Offset - sidebarWidth - 34
                end
                local cols = math.max(1, rowColumns)
                local gap = 8
                local boxW = math.floor((availW - gap * (cols - 1)) / cols)

                local maxBoxH = 0
                for _, b in ipairs(rowBoxes) do
                    b.Frame.Size = UDim2.new(0, boxW, 0, b.HolderLayout.AbsoluteContentSize.Y + 34)
                    if b.Frame.Size.Y.Offset > maxBoxH then
                        maxBoxH = b.Frame.Size.Y.Offset
                    end
                end
                currentRow.Size = UDim2.new(1, 0, 0, maxBoxH)
            end

            PageHost:GetPropertyChangedSignal("AbsoluteSize"):Connect(ReflowRow)

            local Section = BuildControls(sectionFrame, sectionTitle)

            function Section:AddGroupbox(rawArg, rawCols)
                local gc = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg,
                    Columns = rawCols
                }
                local boxTitle = tostring(Pick(gc, { "Name", "Title", "Text" }, "Groupbox"))
                local columns = math.max(1, tonumber(Pick(gc, { "Columns", "Cols", "Column" }, 2)) or 2)

                if not currentRow or #rowBoxes >= columns or rowColumns ~= columns then
                    rowColumns = columns
                    rowBoxes = {}
                    currentRow = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 100),
                        BackgroundTransparency = 1,
                        Parent = sectionFrame
                    })
                    Create("UIListLayout", {
                        FillDirection = Enum.FillDirection.Horizontal,
                        Padding = UDim.new(0, 8),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Parent = currentRow
                    })
                end

                local box = Create("Frame", {
                    Size = UDim2.new(0, 180, 0, 100),
                    BackgroundColor3 = Library.Theme.Groupbox,
                    BorderSizePixel = 0,
                    Parent = currentRow
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = box })
                Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = box })

                Create("TextLabel", {
                    Size = UDim2.new(1, -16, 0, 22),
                    Position = UDim2.new(0, 8, 0, 2),
                    BackgroundTransparency = 1,
                    Text = boxTitle,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamBold,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = box
                })

                local holder = Create("Frame", {
                    Size = UDim2.new(1, -16, 0, 0),
                    Position = UDim2.new(0, 8, 0, 26),
                    BackgroundTransparency = 1,
                    Parent = box
                })
                local holderLayout = Create("UIListLayout", {
                    Padding = UDim.new(0, 5),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = holder
                })

                table.insert(rowBoxes, { Frame = box, HolderLayout = holderLayout })
                holderLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(ReflowRow)
                ReflowRow()

                table.insert(tabObj.Searchables, { Inst = box, Key = sectionTitle .. " " .. boxTitle })

                return BuildControls(holder, sectionTitle .. " " .. boxTitle)
            end

            return Section
        end

        return Tab
    end

    -- Allow window:CreateWindow(...) as well as library:CreateWindow(...)
    Window.CreateWindow = function(_, innerCfg)
        return Library:CreateWindow(innerCfg)
    end

    return Window
end

return Library
