local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local Library = {}

Library.Presets = {
    Violet = {
        Background = Color3.fromRGB(12, 12, 15),
        Sidebar = Color3.fromRGB(15, 15, 19),
        Surface = Color3.fromRGB(22, 21, 28),
        Groupbox = Color3.fromRGB(18, 17, 23),
        Stroke = Color3.fromRGB(36, 34, 46),
        Text = Color3.fromRGB(242, 240, 248),
        SubText = Color3.fromRGB(134, 129, 152),
        Accent = Color3.fromRGB(167, 107, 255)
    },
    Blade = {
        Background = Color3.fromRGB(11, 11, 14),
        Sidebar = Color3.fromRGB(14, 14, 18),
        Surface = Color3.fromRGB(20, 20, 26),
        Groupbox = Color3.fromRGB(16, 16, 21),
        Stroke = Color3.fromRGB(32, 32, 42),
        Text = Color3.fromRGB(240, 242, 248),
        SubText = Color3.fromRGB(130, 134, 152),
        Accent = Color3.fromRGB(124, 92, 255)
    },
    Sketch = {
        Background = Color3.fromRGB(13, 12, 12),
        Sidebar = Color3.fromRGB(16, 14, 14),
        Surface = Color3.fromRGB(24, 19, 19),
        Groupbox = Color3.fromRGB(19, 16, 16),
        Stroke = Color3.fromRGB(44, 30, 30),
        Text = Color3.fromRGB(244, 239, 239),
        SubText = Color3.fromRGB(148, 132, 132),
        Accent = Color3.fromRGB(239, 51, 51)
    },
    Cloudy = {
        Background = Color3.fromRGB(12, 14, 18),
        Sidebar = Color3.fromRGB(15, 17, 22),
        Surface = Color3.fromRGB(21, 25, 33),
        Groupbox = Color3.fromRGB(17, 20, 27),
        Stroke = Color3.fromRGB(33, 40, 54),
        Text = Color3.fromRGB(238, 242, 248),
        SubText = Color3.fromRGB(128, 138, 156),
        Accent = Color3.fromRGB(59, 130, 246)
    },
    Lime = {
        Background = Color3.fromRGB(13, 14, 13),
        Sidebar = Color3.fromRGB(15, 16, 15),
        Surface = Color3.fromRGB(22, 24, 21),
        Groupbox = Color3.fromRGB(18, 20, 18),
        Stroke = Color3.fromRGB(35, 39, 34),
        Text = Color3.fromRGB(240, 244, 238),
        SubText = Color3.fromRGB(134, 142, 132),
        Accent = Color3.fromRGB(183, 243, 74)
    }
}

Library.Theme = {}
for k, v in pairs(Library.Presets.Violet) do
    Library.Theme[k] = v
end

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
    check = "rbxassetid://10709790644",
    lock = "rbxassetid://10723434711",
    unlock = "rbxassetid://10734979597",
    palette = "rbxassetid://10734910187",
    keyboard = "rbxassetid://10723416765",
    key = "rbxassetid://10723416652",
    save = "rbxassetid://10734941499",
    zap = "rbxassetid://10734983868",
    box = "rbxassetid://10709782957",
    cpu = "rbxassetid://10709819149"
}

local function NormalizeConfig(cfg)
    if type(cfg) ~= "table" then return {} end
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
        if cfg[key] ~= nil then return cfg[key] end
        local lower = string.lower(key)
        if cfg[lower] ~= nil then return cfg[lower] end
    end
    return fallback
end

local function ParseSize(raw, fallback)
    if typeof(raw) == "UDim2" then return raw end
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

local function ColorToHex(c)
    local r = math.clamp(math.floor(c.R * 255 + 0.5), 0, 255)
    local g = math.clamp(math.floor(c.G * 255 + 0.5), 0, 255)
    local b = math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
    return string.format("#%02X%02X%02X", r, g, b)
end

local function HexToColor(hex)
    hex = tostring(hex or ""):gsub("#", "")
    if #hex == 6 then
        local r = tonumber(hex:sub(1, 2), 16)
        local g = tonumber(hex:sub(3, 4), 16)
        local b = tonumber(hex:sub(5, 6), 16)
        if r and g and b then
            return Color3.fromRGB(r, g, b)
        end
    end
    return nil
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

local function GetParentGui()
    local ok, res = pcall(function()
        return gethui and gethui() or CoreGui
    end)
    if ok and res then return res end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local MemoryFiles = {}
local function HasFS()
    return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function SafeWrite(path, content)
    MemoryFiles[path] = content
    if HasFS() then pcall(writefile, path, content) end
end

local function SafeRead(path)
    if HasFS() then
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            local rOk, data = pcall(readfile, path)
            if rOk and type(data) == "string" then return data end
        end
    end
    return MemoryFiles[path]
end

local function SafeEnsureFolder(folder)
    if type(makefolder) == "function" and type(isfolder) == "function" then
        pcall(function()
            if not isfolder(folder) then makefolder(folder) end
        end)
    end
end

local function SafeListJson(folder)
    local names = {}
    if type(listfiles) == "function" then
        local ok, files = pcall(listfiles, folder)
        if ok and type(files) == "table" then
            for _, f in ipairs(files) do
                local base = tostring(f):match("([^/\\]+)%.json$")
                if base then table.insert(names, base) end
            end
        end
    end
    if #names == 0 then
        for k in pairs(MemoryFiles) do
            local base = tostring(k):match("^" .. folder .. "/([^/]+)%.json$")
            if base then table.insert(names, base) end
        end
    end
    return names
end

function Library:CreateWindow(rawConfig)
    local cfg = NormalizeConfig(rawConfig)

    local titleText = tostring(Pick(cfg, { "Title", "Name", "HubTitle" }, "EVALATE"))
    local subtitleText = tostring(Pick(cfg, { "Description", "Subtitle", "SubTitle" }, "Luau Suite"))
    local loadingTitleText = tostring(Pick(cfg, { "LoadingTitle", "LoaderTitle" }, titleText))
    local showLoader = Pick(cfg, { "Loader", "ShowLoader", "Loading" }, true) ~= false

    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local defaultMobileSize = UDim2.new(0, 520, 0, 285)
    local defaultDesktopSize = UDim2.new(0, 720, 0, 430)

    local explicitSize = ParseSize(Pick(cfg, { "Size" }, nil), nil)
    local mobileSize = ParseSize(Pick(cfg, { "MobileSize", "PhoneSize" }, nil), defaultMobileSize)
    local desktopSize = ParseSize(Pick(cfg, { "DesktopSize", "PCSize", "PcSize" }, nil), defaultDesktopSize)
    local size = explicitSize or (isMobile and mobileSize or desktopSize)

    local openDuration = tonumber(Pick(cfg, { "OpenTime", "OpenSpeed", "ToggleOpenTime" }, 0.34)) or 0.34
    local closeDuration = tonumber(Pick(cfg, { "CloseTime", "CloseSpeed", "ToggleCloseTime" }, 0.28)) or 0.28

    local parentGui = GetParentGui()
    local existing = parentGui:FindFirstChild("ReferenceSuiteUI")
    if existing then existing:Destroy() end

    local ScreenGui = Create("ScreenGui", {
        Name = "ReferenceSuiteUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = parentGui
    })

    local centerYScale = isMobile and 0.45 or 0.5
    local function GetCenteredPos(sz)
        return UDim2.new(0.5, -sz.X.Offset / 2, centerYScale, -sz.Y.Offset / 2)
    end

    local defaultOpenPos = GetCenteredPos(size)
    local pillSize = UDim2.new(0, 156, 0, 30)
    local pillDefaultPos = UDim2.new(0.5, -pillSize.X.Offset / 2, 0, 8)
    local savedOpenPos = defaultOpenPos

    local isAnimatingToggle = false
    local dragPaused = false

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
    local mainStroke = Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = Main })

    -- Smooth dragging
    local desiredMainPos = Main.Position
    do
        local dragging = false
        local dragStart, targetStart

        Main.InputBegan:Connect(function(input)
            if dragPaused or isAnimatingToggle then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                targetStart = desiredMainPos
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and not dragPaused and not isAnimatingToggle and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                desiredMainPos = UDim2.new(
                    targetStart.X.Scale,
                    targetStart.X.Offset + delta.X,
                    targetStart.Y.Scale,
                    targetStart.Y.Offset + delta.Y
                )
                savedOpenPos = desiredMainPos
            end
        end)

        RunService.RenderStepped:Connect(function(dt)
            if dragPaused or isAnimatingToggle then return end
            if not Main or not Main.Parent or not Main.Visible then return end
            local alpha = math.clamp(1 - math.exp(-22 * dt), 0, 1)
            local cur = Main.Position
            Main.Position = UDim2.new(
                cur.X.Scale + (desiredMainPos.X.Scale - cur.X.Scale) * alpha,
                cur.X.Offset + (desiredMainPos.X.Offset - cur.X.Offset) * alpha,
                cur.Y.Scale + (desiredMainPos.Y.Scale - cur.Y.Scale) * alpha,
                cur.Y.Offset + (desiredMainPos.Y.Offset - cur.Y.Offset) * alpha
            )
        end)
    end

    local function SyncMainPosition(pos)
        desiredMainPos = pos
        savedOpenPos = pos
        Main.Position = pos
    end

    -- Minimized Pill Toggle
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
    local pillStroke = Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = MiniPill })

    local desiredPillPos = MiniPill.Position
    do
        local dragging = false
        local dragStart, targetStart

        MiniPill.InputBegan:Connect(function(input)
            if dragPaused or isAnimatingToggle then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                targetStart = desiredPillPos
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and not dragPaused and not isAnimatingToggle and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                desiredPillPos = UDim2.new(
                    targetStart.X.Scale,
                    targetStart.X.Offset + delta.X,
                    targetStart.Y.Scale,
                    targetStart.Y.Offset + delta.Y
                )
            end
        end)

        RunService.RenderStepped:Connect(function(dt)
            if dragPaused or isAnimatingToggle then return end
            if not MiniPill or not MiniPill.Parent or not MiniPill.Visible then return end
            local alpha = math.clamp(1 - math.exp(-22 * dt), 0, 1)
            local cur = MiniPill.Position
            MiniPill.Position = UDim2.new(
                cur.X.Scale + (desiredPillPos.X.Scale - cur.X.Scale) * alpha,
                cur.X.Offset + (desiredPillPos.X.Offset - cur.X.Offset) * alpha,
                cur.Y.Scale + (desiredPillPos.Y.Scale - cur.Y.Scale) * alpha,
                cur.Y.Offset + (desiredPillPos.Y.Offset - cur.Y.Offset) * alpha
            )
        end)
    end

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

    -- Sidebar
    local sidebarWidth = isMobile and 140 or 164
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BackgroundColor3 = self.Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = Main
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Sidebar })

    local sideDivider = Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = self.Theme.Stroke,
        BorderSizePixel = 0,
        Parent = Sidebar
    })

    local brandAccentBar = Create("Frame", {
        Size = UDim2.new(0, 3, 0, 16),
        Position = UDim2.new(0, 10, 0, 12),
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
        Parent = Sidebar
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = brandAccentBar })

    local sideTitle = Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 16),
        Position = UDim2.new(0, 18, 0, 11),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = self.Theme.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Sidebar
    })

    local sideSub = Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 13),
        Position = UDim2.new(0, 18, 0, 26),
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
    local footerStroke = Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = Footer })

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
        if ok and content then AvatarImg.Image = content end
    end)

    local footerName = Create("TextLabel", {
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

    local footerUser = Create("TextLabel", {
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
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = ContentArea })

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
        Size = UDim2.new(0, 240, 1, 0),
        Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        RichText = true,
        Text = "Home",
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Header
    })

    local SearchFrame = Create("Frame", {
        Size = UDim2.new(0, 142, 0, 24),
        Position = UDim2.new(1, -178, 0.5, -12),
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Parent = Header
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = SearchFrame })
    local searchStroke = Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = SearchFrame })

    local SearchInput = Create("TextBox", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "Search modules...",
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
        Position = UDim2.new(1, -30, 0.5, -12),
        BackgroundColor3 = self.Theme.Surface,
        Text = "",
        AutoButtonColor = false,
        Parent = Header
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = CollapseBtn })
    local collapseStroke = Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = CollapseBtn })
    MakeIcon(CollapseBtn, "minimize", 12, Library.Theme.SubText, UDim2.new(0.5, -6, 0.5, -6))

    local PageHost = Create("Frame", {
        Size = UDim2.new(1, -28, 1, -48),
        Position = UDim2.new(0, 14, 0, 44),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = ContentArea
    })

    -- Toggle morph: hide interior immediately on close so nothing shows inside the shrinking pill
    local function SetWindowOpen(open)
        if isAnimatingToggle then return end
        isAnimatingToggle = true
        dragPaused = true

        if open then
            local origin = MiniPill.Visible and MiniPill.Position or pillDefaultPos
            MiniPill.Visible = false

            Sidebar.Visible = false
            ContentArea.Visible = false
            Main.Position = origin
            Main.Size = pillSize
            mainCorner.CornerRadius = UDim.new(0, 15)
            Main.Visible = true

            local tweenInfo = TweenInfo.new(openDuration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local t1 = TweenService:Create(Main, tweenInfo, { Size = size })
            local t2 = TweenService:Create(Main, tweenInfo, { Position = savedOpenPos })
            local t3 = TweenService:Create(mainCorner, tweenInfo, { CornerRadius = UDim.new(0, 8) })

            t1:Play()
            t2:Play()
            t3:Play()

            t1.Completed:Connect(function()
                Sidebar.Visible = true
                ContentArea.Visible = true
                SyncMainPosition(savedOpenPos)
                isAnimatingToggle = false
                dragPaused = false
            end)
        else
            savedOpenPos = Main.Position
            local targetPos = MiniPill.Visible and desiredPillPos or pillDefaultPos

            Sidebar.Visible = false
            ContentArea.Visible = false

            local tweenInfo = TweenInfo.new(closeDuration, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            local t1 = TweenService:Create(Main, tweenInfo, { Size = pillSize })
            local t2 = TweenService:Create(Main, tweenInfo, { Position = targetPos })
            local t3 = TweenService:Create(mainCorner, tweenInfo, { CornerRadius = UDim.new(0, 15) })

            t1:Play()
            t2:Play()
            t3:Play()

            t1.Completed:Connect(function()
                Main.Visible = false
                Main.Size = size
                mainCorner.CornerRadius = UDim.new(0, 8)
                Main.Position = savedOpenPos
                desiredMainPos = savedOpenPos
                Sidebar.Visible = true
                ContentArea.Visible = true

                MiniPill.Position = targetPos
                desiredPillPos = targetPos
                MiniPill.Visible = true
                isAnimatingToggle = false
                dragPaused = false
            end)
        end
    end

    MiniPill.MouseButton1Click:Connect(function() SetWindowOpen(true) end)
    CollapseBtn.MouseButton1Click:Connect(function() SetWindowOpen(false) end)

    local ThemeUpdaters = {}
    local ConfigRegistry = {}

    local function FormatBreadcrumb(tabName, sectionName)
        local subHex = ColorToHex(Library.Theme.SubText)
        if sectionName and sectionName ~= "" then
            return string.format('%s <font color="%s">→ %s</font>', tabName, subHex, sectionName)
        end
        return tabName
    end

    local currentTabObj = nil

    local function ApplyTheme(newTheme)
        for k, v in pairs(newTheme) do
            Library.Theme[k] = v
        end
        Main.BackgroundColor3 = Library.Theme.Background
        mainStroke.Color = Library.Theme.Stroke
        MiniPill.BackgroundColor3 = Library.Theme.Background
        pillStroke.Color = Library.Theme.Stroke
        dot.BackgroundColor3 = Library.Theme.Accent
        pillLabel.TextColor3 = Library.Theme.Text

        Sidebar.BackgroundColor3 = Library.Theme.Sidebar
        sideDivider.BackgroundColor3 = Library.Theme.Stroke
        brandAccentBar.BackgroundColor3 = Library.Theme.Accent
        sideTitle.TextColor3 = Library.Theme.Text
        sideSub.TextColor3 = Library.Theme.SubText

        Footer.BackgroundColor3 = Library.Theme.Surface
        footerStroke.Color = Library.Theme.Stroke
        footerName.TextColor3 = Library.Theme.Text
        footerUser.TextColor3 = Library.Theme.SubText

        ContentArea.BackgroundColor3 = Library.Theme.Background
        ActiveTitle.TextColor3 = Library.Theme.Text
        if currentTabObj then
            ActiveTitle.Text = FormatBreadcrumb(currentTabObj.Name, currentTabObj.FirstSection)
        end
        if ActiveIconImg:IsA("ImageLabel") then
            ActiveIconImg.ImageColor3 = Library.Theme.Accent
        end
        SearchFrame.BackgroundColor3 = Library.Theme.Surface
        searchStroke.Color = Library.Theme.Stroke
        SearchInput.TextColor3 = Library.Theme.Text
        SearchInput.PlaceholderColor3 = Library.Theme.SubText
        CollapseBtn.BackgroundColor3 = Library.Theme.Surface
        collapseStroke.Color = Library.Theme.Stroke

        for _, fn in ipairs(ThemeUpdaters) do
            pcall(fn)
        end
    end

    local Window = {
        Tabs = {},
        FirstTab = true,
        Toggle = function(_, state)
            if state == nil then SetWindowOpen(not Main.Visible) else SetWindowOpen(state) end
        end,
        SetAnimationSpeed = function(_, newOpenTime, newCloseTime)
            if tonumber(newOpenTime) then openDuration = tonumber(newOpenTime) end
            if tonumber(newCloseTime) then closeDuration = tonumber(newCloseTime) end
        end,
        SetSize = function(_, newSize)
            local parsed = ParseSize(newSize, size)
            size = parsed
            defaultOpenPos = GetCenteredPos(size)
            savedOpenPos = defaultOpenPos
            if Main.Visible and not isAnimatingToggle then
                Main.Size = size
                SyncMainPosition(defaultOpenPos)
            end
        end
    }

    -- Startup Loader
    if showLoader then
        dragPaused = true
        Sidebar.Visible = false
        ContentArea.Visible = false

        local loaderW, loaderH = 380, 190
        local LoaderCard = Create("Frame", {
            Name = "LoaderCard",
            Size = UDim2.new(0, loaderW, 0, loaderH),
            Position = UDim2.new(0.5, -loaderW / 2, centerYScale, -loaderH / 2),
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

        local steps = { "Preparing interface", "Loading icons", "Almost there" }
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
                { pct = 35, step = 1, waitTime = 0.18 },
                { pct = 70, step = 2, waitTime = 0.18 },
                { pct = 85, step = 3, waitTime = 0.18 },
                { pct = 100, step = 3, waitTime = 0.14 }
            }
            for _, m in ipairs(milestones) do
                pctLabel.Text = tostring(m.pct) .. "%"
                TweenService:Create(barFill, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.new(m.pct / 100, 0, 1, 0)
                }):Play()
                if stepRows[m.step] then
                    TweenService:Create(stepRows[m.step].Icon, TweenInfo.new(0.12), { ImageTransparency = 0 }):Play()
                    stepRows[m.step].Label.TextColor3 = Library.Theme.Text
                end
                task.wait(m.waitTime)
            end

            local fadeOut = TweenService:Create(LoaderCard, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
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
            local tA = TweenService:Create(Main, info, { Size = size })
            local tB = TweenService:Create(Main, info, { Position = defaultOpenPos })
            local tC = TweenService:Create(mainCorner, info, { CornerRadius = UDim.new(0, 8) })
            tA:Play()
            tB:Play()
            tC:Play()
            tA.Completed:Connect(function()
                Sidebar.Visible = true
                ContentArea.Visible = true
                SyncMainPosition(defaultOpenPos)
                dragPaused = false
            end)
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

    function Window:AddTab(rawArg, rawIcon)
        local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
            Name = rawArg,
            Icon = rawIcon
        }
        local name = tostring(Pick(c, { "Name", "Title" }, "Tab"))
        local iconName = tostring(Pick(c, { "Icon", "Image" }, "layers"))
        local locked = Pick(c, { "Locked", "Lock", "KeyLock" }, false) == true
        local requiredKey = tostring(Pick(c, { "Key", "UnlockKey", "Password" }, ""))
        local hasBuiltinKey = requiredKey ~= ""
        local keyHint = tostring(Pick(c, { "KeyHint", "Placeholder" }, "Enter key..."))

        local isFirst = self.FirstTab and not locked
        if isFirst then
            self.FirstTab = false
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

        -- Animated left accent pill on active tab
        local sidePill = Create("Frame", {
            Size = UDim2.new(0, 3, 0, isFirst and 14 or 0),
            Position = UDim2.new(0, 3, 0.5, isFirst and -7 or 0),
            BackgroundColor3 = Library.Theme.Accent,
            BorderSizePixel = 0,
            Parent = TabBtn
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = sidePill })

        local _, TabIconImg = MakeIcon(
            TabBtn,
            locked and "lock" or iconName,
            13,
            isFirst and Library.Theme.Accent or Library.Theme.SubText,
            UDim2.new(0, 11, 0.5, -6.5)
        )

        local TabLbl = Create("TextLabel", {
            Size = UDim2.new(1, -32, 1, 0),
            Position = UDim2.new(0, 29, 0, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = isFirst and Library.Theme.Text or Library.Theme.SubText,
            TextSize = 11,
            Font = isFirst and Enum.Font.GothamBold or Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TabBtn
        })

        TabBtn.MouseEnter:Connect(function()
            if currentTabObj and currentTabObj.Button ~= TabBtn then
                TweenService:Create(TabBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.55 }):Play()
            end
        end)
        TabBtn.MouseLeave:Connect(function()
            if currentTabObj and currentTabObj.Button ~= TabBtn then
                TweenService:Create(TabBtn, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
            end
        end)

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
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

        local LockPanel = Create("Frame", {
            Size = UDim2.new(1, -6, 0, hasBuiltinKey and 148 or 96),
            Position = UDim2.new(0, 2, 0, 6),
            BackgroundColor3 = Library.Theme.Groupbox,
            BorderSizePixel = 0,
            Visible = locked,
            Parent = Page
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = LockPanel })
        local lockStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = LockPanel })

        local lockTitle = Create("TextLabel", {
            Size = UDim2.new(1, -24, 0, 20),
            Position = UDim2.new(0, 12, 0, 14),
            BackgroundTransparency = 1,
            Text = name .. " is Locked",
            TextColor3 = Library.Theme.Text,
            TextSize = 13,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = LockPanel
        })

        local lockStatus = Create("TextLabel", {
            Size = UDim2.new(1, -24, 0, 16),
            Position = UDim2.new(0, 12, 0, 34),
            BackgroundTransparency = 1,
            Text = hasBuiltinKey and "Enter the key to unlock this tab." or "Locked tab. Enter your key in the Key tab to unlock.",
            TextColor3 = Library.Theme.SubText,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = LockPanel
        })

        local keyBoxBg, keyBoxStroke, keyInput, unlockBtn
        if hasBuiltinKey then
            keyBoxBg = Create("Frame", {
                Size = UDim2.new(1, -110, 0, 28),
                Position = UDim2.new(0, 12, 0, 64),
                BackgroundColor3 = Library.Theme.Background,
                BorderSizePixel = 0,
                Parent = LockPanel
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = keyBoxBg })
            keyBoxStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = keyBoxBg })

            keyInput = Create("TextBox", {
                Size = UDim2.new(1, -14, 1, 0),
                Position = UDim2.new(0, 7, 0, 0),
                BackgroundTransparency = 1,
                PlaceholderText = keyHint,
                PlaceholderColor3 = Library.Theme.SubText,
                Text = "",
                TextColor3 = Library.Theme.Text,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                Parent = keyBoxBg
            })

            unlockBtn = Create("TextButton", {
                Size = UDim2.new(0, 82, 0, 28),
                Position = UDim2.new(1, -94, 0, 64),
                BackgroundColor3 = Library.Theme.Accent,
                Text = "Unlock",
                TextColor3 = Color3.fromRGB(12, 12, 15),
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                AutoButtonColor = false,
                Parent = LockPanel
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = unlockBtn })
        end

        local function ApplyLockState(isLocked)
            locked = isLocked == true
            LockPanel.Visible = locked
            for _, child in ipairs(Page:GetChildren()) do
                if child:IsA("Frame") and child ~= LockPanel then
                    child.Visible = not locked
                end
            end
            local newIcon = ResolveIconId(locked and "lock" or iconName)
            if TabIconImg:IsA("ImageLabel") and newIcon then
                TabIconImg.Image = newIcon
                TabIconImg.ImageColor3 = Page.Visible and Library.Theme.Accent or Library.Theme.SubText
            end
            if Page.Visible and ActiveIconImg:IsA("ImageLabel") and newIcon then
                ActiveIconImg.Image = newIcon
            end
        end

        if hasBuiltinKey then
            unlockBtn.MouseButton1Click:Connect(function()
                if tostring(keyInput.Text or "") == requiredKey then
                    lockStatus.Text = "Key accepted."
                    lockStatus.TextColor3 = Library.Theme.Accent
                    ApplyLockState(false)
                else
                    lockStatus.Text = "Invalid key. Try again."
                    lockStatus.TextColor3 = Color3.fromRGB(248, 113, 113)
                end
            end)
        end

        local tabObj = {
            Name = name,
            FirstSection = nil,
            Icon = iconName,
            Button = TabBtn,
            Pill = sidePill,
            IconObj = TabIconImg,
            Label = TabLbl,
            Page = Page,
            Searchables = {}
        }
        if isFirst then
            currentTabObj = tabObj
        end
        table.insert(self.Tabs, tabObj)

        local function SelectThisTab()
            currentTabObj = tabObj
            ActiveTitle.Text = FormatBreadcrumb(name, tabObj.FirstSection)
            local newId = ResolveIconId(locked and "lock" or iconName)
            if ActiveIconImg:IsA("ImageLabel") and newId then
                ActiveIconImg.Image = newId
            end

            for _, other in ipairs(self.Tabs) do
                local active = (other == tabObj)
                other.Button.BackgroundColor3 = Library.Theme.Surface
                TweenService:Create(other.Button, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundTransparency = active and 0 or 1
                }):Play()
                TweenService:Create(other.Pill, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Size = active and UDim2.new(0, 3, 0, 14) or UDim2.new(0, 3, 0, 0),
                    Position = active and UDim2.new(0, 3, 0.5, -7) or UDim2.new(0, 3, 0.5, 0)
                }):Play()
                other.Label.TextColor3 = active and Library.Theme.Text or Library.Theme.SubText
                other.Label.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
                if other.IconObj:IsA("ImageLabel") then
                    other.IconObj.ImageColor3 = active and Library.Theme.Accent or Library.Theme.SubText
                end

                if active then
                    other.Page.Position = UDim2.new(0, 12, 0, 0)
                    other.Page.Visible = true
                    TweenService:Create(other.Page, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Position = UDim2.new(0, 0, 0, 0)
                    }):Play()
                else
                    other.Page.Visible = false
                end
            end
        end

        TabBtn.MouseButton1Click:Connect(SelectThisTab)

        table.insert(ThemeUpdaters, function()
            local isSel = Page.Visible
            TabBtn.BackgroundColor3 = Library.Theme.Surface
            TabBtn.BackgroundTransparency = isSel and 0 or 1
            sidePill.BackgroundColor3 = Library.Theme.Accent
            TabLbl.TextColor3 = isSel and Library.Theme.Text or Library.Theme.SubText
            if TabIconImg:IsA("ImageLabel") then
                TabIconImg.ImageColor3 = isSel and Library.Theme.Accent or Library.Theme.SubText
            end
            LockPanel.BackgroundColor3 = Library.Theme.Groupbox
            lockStroke.Color = Library.Theme.Stroke
            lockTitle.TextColor3 = Library.Theme.Text
            if keyBoxBg then
                keyBoxBg.BackgroundColor3 = Library.Theme.Background
                keyBoxStroke.Color = Library.Theme.Stroke
                keyInput.TextColor3 = Library.Theme.Text
                unlockBtn.BackgroundColor3 = Library.Theme.Accent
            end
        end)

        local Tab = {
            UnLock = function() ApplyLockState(false) end,
            Unlock = function() ApplyLockState(false) end,
            Lock = function() ApplyLockState(true) end,
            IsLocked = function() return locked end
        }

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
                table.insert(ThemeUpdaters, function() lbl.TextColor3 = Library.Theme.SubText end)
                table.insert(tabObj.Searchables, { Inst = lbl, Key = searchTag .. " " .. text })
                return { Set = function(_, v) lbl.Text = tostring(v) end }
            end

            function Controls:AddTextBox(rawArg)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or { Name = rawArg }
                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Input"))
                local placeholder = tostring(Pick(c, { "Placeholder", "Hint" }, "Type here..."))
                local defaultVal = tostring(Pick(c, { "Default", "Value" }, ""))
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)

                local holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 44),
                    BackgroundTransparency = 1,
                    Parent = parentHolder
                })
                local lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -4, 0, 14),
                    Position = UDim2.new(0, 2, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = holder
                })
                local boxBg = Create("Frame", {
                    Size = UDim2.new(1, -4, 0, 24),
                    Position = UDim2.new(0, 2, 0, 17),
                    BackgroundColor3 = Library.Theme.Background,
                    BorderSizePixel = 0,
                    Parent = holder
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = boxBg })
                local boxStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = boxBg })

                local input = Create("TextBox", {
                    Size = UDim2.new(1, -12, 1, 0),
                    Position = UDim2.new(0, 6, 0, 0),
                    BackgroundTransparency = 1,
                    PlaceholderText = placeholder,
                    PlaceholderColor3 = Library.Theme.SubText,
                    Text = defaultVal,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    Parent = boxBg
                })

                input.Focused:Connect(function()
                    TweenService:Create(boxStroke, TweenInfo.new(0.14), { Color = Library.Theme.Accent }):Play()
                end)
                input.FocusLost:Connect(function(enterPressed)
                    TweenService:Create(boxStroke, TweenInfo.new(0.14), { Color = Library.Theme.Stroke }):Play()
                    if type(callback) == "function" then
                        callback(input.Text, enterPressed)
                    end
                end)

                table.insert(ThemeUpdaters, function()
                    lbl.TextColor3 = Library.Theme.Text
                    boxBg.BackgroundColor3 = Library.Theme.Background
                    boxStroke.Color = Library.Theme.Stroke
                    input.TextColor3 = Library.Theme.Text
                    input.PlaceholderColor3 = Library.Theme.SubText
                end)

                table.insert(tabObj.Searchables, { Inst = holder, Key = searchTag .. " " .. text })
                return {
                    Get = function() return input.Text end,
                    Set = function(_, v) input.Text = tostring(v) end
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
                local stroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = btn })

                btn.MouseEnter:Connect(function()
                    TweenService:Create(stroke, TweenInfo.new(0.14), { Color = Library.Theme.Accent }):Play()
                end)
                btn.MouseLeave:Connect(function()
                    TweenService:Create(stroke, TweenInfo.new(0.14), { Color = Library.Theme.Stroke }):Play()
                end)
                btn.MouseButton1Click:Connect(function()
                    TweenService:Create(btn, TweenInfo.new(0.08), { BackgroundColor3 = Library.Theme.Surface }):Play()
                    task.wait(0.08)
                    TweenService:Create(btn, TweenInfo.new(0.08), { BackgroundColor3 = Library.Theme.Background }):Play()
                    if type(callback) == "function" then callback() end
                end)

                table.insert(ThemeUpdaters, function()
                    btn.BackgroundColor3 = Library.Theme.Background
                    btn.TextColor3 = Library.Theme.Text
                    stroke.Color = Library.Theme.Stroke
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
                local desc = tostring(Pick(c, { "Description", "Desc", "Subtext" }, ""))
                local state = Pick(c, { "Default", "Value", "State" }, false) == true
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)
                local flag = Pick(c, { "Flag", "Id" }, nil)

                local hasDesc = desc ~= ""
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, hasDesc and 34 or 26),
                    BackgroundTransparency = 1,
                    Parent = parentHolder
                })

                local lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -44, 0, 15),
                    Position = UDim2.new(0, 2, 0, hasDesc and 2 or 5.5),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row
                })

                local descLbl
                if hasDesc then
                    descLbl = Create("TextLabel", {
                        Size = UDim2.new(1, -44, 0, 13),
                        Position = UDim2.new(0, 2, 0, 17),
                        BackgroundTransparency = 1,
                        Text = desc,
                        TextColor3 = Library.Theme.SubText,
                        TextSize = 9,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = row
                    })
                end

                local track = Create("TextButton", {
                    Size = UDim2.new(0, 30, 0, 16),
                    Position = UDim2.new(1, -32, 0.5, -8),
                    BackgroundColor3 = state and Library.Theme.Accent or Color3.fromRGB(48, 52, 64),
                    Text = "",
                    AutoButtonColor = false,
                    Parent = row
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })

                local knob = Create("Frame", {
                    Size = UDim2.new(0, 12, 0, 12),
                    Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
                    BackgroundColor3 = state and Color3.fromRGB(12, 12, 15) or Library.Theme.Text,
                    BorderSizePixel = 0,
                    Parent = track
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

                local function ApplyState(newState, fireCb)
                    state = newState == true
                    local tInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                    TweenService:Create(track, tInfo, {
                        BackgroundColor3 = state and Library.Theme.Accent or Color3.fromRGB(48, 52, 64)
                    }):Play()
                    TweenService:Create(knob, tInfo, {
                        Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6),
                        BackgroundColor3 = state and Color3.fromRGB(12, 12, 15) or Library.Theme.Text
                    }):Play()
                    if fireCb and type(callback) == "function" then callback(state) end
                end

                track.MouseButton1Click:Connect(function() ApplyState(not state, true) end)

                table.insert(ThemeUpdaters, function()
                    lbl.TextColor3 = Library.Theme.Text
                    if descLbl then descLbl.TextColor3 = Library.Theme.SubText end
                    if state then track.BackgroundColor3 = Library.Theme.Accent end
                end)

                local api = {
                    Set = function(_, v) ApplyState(v, true) end,
                    Get = function() return state end
                }
                if flag then
                    ConfigRegistry[tostring(flag)] = {
                        Get = function() return state end,
                        Set = function(v) ApplyState(v == true, true) end
                    }
                end
                table.insert(tabObj.Searchables, { Inst = row, Key = searchTag .. " " .. text .. " " .. desc })
                return api
            end

            function Controls:AddSlider(rawArg, rawMin, rawMax, rawDefault, rawCallback)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg, Min = rawMin, Max = rawMax, Default = rawDefault, Callback = rawCallback
                }

                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Slider"))
                local min = tonumber(Pick(c, { "Min", "Minimum" }, 0)) or 0
                local max = tonumber(Pick(c, { "Max", "Maximum" }, 100)) or 100
                if max <= min then max = min + 1 end
                local step = tonumber(Pick(c, { "Step", "Increment" }, 1)) or 1
                if step <= 0 then step = 1 end
                local default = math.clamp(tonumber(Pick(c, { "Default", "Value" }, min)) or min, min, max)
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)
                local flag = Pick(c, { "Flag", "Id" }, nil)

                local function RoundToStep(val)
                    local snapped = min + math.floor(((val - min) / step) + 0.5) * step
                    snapped = math.clamp(snapped, min, max)
                    if step >= 1 then return math.floor(snapped + 0.5) end
                    return math.floor(snapped * 100 + 0.5) / 100
                end

                default = RoundToStep(default)

                local holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundTransparency = 1,
                    Parent = parentHolder
                })

                local nameLbl = Create("TextLabel", {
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
                    TweenService:Create(fill, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(alpha, 0, 1, 0)
                    }):Play()
                    valLbl.Text = tostring(snapped)
                    currentVal = snapped
                    if fireCb and type(callback) == "function" then callback(currentVal) end
                end

                local function UpdateFromScreenX(px)
                    if sliderBtn.AbsoluteSize.X <= 0 then return end
                    local alpha = math.clamp((px - sliderBtn.AbsolutePosition.X) / sliderBtn.AbsoluteSize.X, 0, 1)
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

                table.insert(ThemeUpdaters, function()
                    nameLbl.TextColor3 = Library.Theme.Text
                    valLbl.TextColor3 = Library.Theme.Accent
                    bar.BackgroundColor3 = Library.Theme.Background
                    fill.BackgroundColor3 = Library.Theme.Accent
                end)

                local api = {
                    Set = function(_, v) SetValue(v, true) end,
                    Get = function() return currentVal end
                }
                if flag then
                    ConfigRegistry[tostring(flag)] = {
                        Get = function() return currentVal end,
                        Set = function(v) SetValue(tonumber(v) or default, true) end
                    }
                end
                table.insert(tabObj.Searchables, { Inst = holder, Key = searchTag .. " " .. text })
                return api
            end

            function Controls:AddDropdown(rawArg, rawOptions, rawDefault, rawCallback)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg, Options = rawOptions, Default = rawDefault, Callback = rawCallback
                }

                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Dropdown"))
                local options = Pick(c, { "Options", "Items", "Choices", "List" }, {})
                if type(options) ~= "table" then options = {} end
                local multi = Pick(c, { "Multi", "Multiple", "MultiSelect" }, false) == true
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)
                local flag = Pick(c, { "Flag", "Id" }, nil)

                local selectedSingle = Pick(c, { "Default", "Value" }, options[1])
                local selectedMulti = {}
                if multi then
                    local defList = Pick(c, { "Default", "Value" }, {})
                    if type(defList) == "table" then
                        for _, item in ipairs(defList) do selectedMulti[tostring(item)] = true end
                    elseif defList ~= nil then
                        selectedMulti[tostring(defList)] = true
                    end
                end

                local expanded = false
                local container = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 44),
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Parent = parentHolder
                })

                local titleLbl = Create("TextLabel", {
                    Size = UDim2.new(1, -4, 0, 14),
                    Position = UDim2.new(0, 2, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = container
                })

                local function FormatSelectionText()
                    if multi then
                        local chosen = {}
                        for _, opt in ipairs(options) do
                            if selectedMulti[tostring(opt)] then table.insert(chosen, tostring(opt)) end
                        end
                        return #chosen > 0 and table.concat(chosen, ", ") or "None"
                    end
                    return selectedSingle ~= nil and tostring(selectedSingle) or "None"
                end

                local dropBtn = Create("TextButton", {
                    Size = UDim2.new(1, -4, 0, 24),
                    Position = UDim2.new(0, 2, 0, 17),
                    BackgroundColor3 = Library.Theme.Background,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = container
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = dropBtn })
                local dropStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = dropBtn })

                local chosenLbl = Create("TextLabel", {
                    Size = UDim2.new(1, -26, 1, 0),
                    Position = UDim2.new(0, 8, 0, 0),
                    BackgroundTransparency = 1,
                    Text = FormatSelectionText(),
                    TextColor3 = Library.Theme.SubText,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = dropBtn
                })

                local arrowLbl = Create("TextLabel", {
                    Size = UDim2.new(0, 18, 1, 0),
                    Position = UDim2.new(1, -20, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "⌄",
                    TextColor3 = Library.Theme.SubText,
                    TextSize = 12,
                    Font = Enum.Font.GothamBold,
                    Parent = dropBtn
                })

                local listHolder = Create("Frame", {
                    Size = UDim2.new(1, -4, 0, 0),
                    Position = UDim2.new(0, 2, 0, 44),
                    BackgroundColor3 = Library.Theme.Surface,
                    BorderSizePixel = 0,
                    Parent = container
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = listHolder })
                local listStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = listHolder })
                local optLayout = Create("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = listHolder
                })
                Create("UIPadding", {
                    PaddingTop = UDim.new(0, 4),
                    PaddingBottom = UDim.new(0, 4),
                    PaddingLeft = UDim.new(0, 4),
                    PaddingRight = UDim.new(0, 4),
                    Parent = listHolder
                })

                local function AnimateDropdown(open)
                    expanded = open
                    arrowLbl.Text = expanded and "⌃" or "⌄"
                    local h = math.max(26, optLayout.AbsoluteContentSize.Y + 8)
                    local tInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                    TweenService:Create(listHolder, tInfo, { Size = UDim2.new(1, -4, 0, expanded and h or 0) }):Play()
                    TweenService:Create(container, tInfo, { Size = UDim2.new(1, 0, 0, expanded and (46 + h) or 44) }):Play()
                end

                local function RebuildOptions()
                    for _, ch in ipairs(listHolder:GetChildren()) do
                        if ch:IsA("TextButton") then ch:Destroy() end
                    end
                    for _, opt in ipairs(options) do
                        local optStr = tostring(opt)
                        local isActive = multi and (selectedMulti[optStr] == true) or (tostring(selectedSingle) == optStr)
                        local itemBtn = Create("TextButton", {
                            Size = UDim2.new(1, 0, 0, 22),
                            BackgroundColor3 = isActive and Library.Theme.Accent or Library.Theme.Background,
                            Text = optStr,
                            TextColor3 = isActive and Color3.fromRGB(12, 12, 15) or Library.Theme.Text,
                            TextSize = 11,
                            Font = isActive and Enum.Font.GothamBold or Enum.Font.Gotham,
                            AutoButtonColor = false,
                            Parent = listHolder
                        })
                        Create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = itemBtn })

                        itemBtn.MouseButton1Click:Connect(function()
                            if multi then
                                selectedMulti[optStr] = not selectedMulti[optStr]
                                chosenLbl.Text = FormatSelectionText()
                                RebuildOptions()
                                if type(callback) == "function" then
                                    local out = {}
                                    for _, o in ipairs(options) do
                                        if selectedMulti[tostring(o)] then table.insert(out, o) end
                                    end
                                    callback(out)
                                end
                            else
                                selectedSingle = opt
                                chosenLbl.Text = optStr
                                AnimateDropdown(false)
                                RebuildOptions()
                                if type(callback) == "function" then callback(selectedSingle) end
                            end
                        end)
                    end
                    local h = math.max(26, optLayout.AbsoluteContentSize.Y + 8)
                    listHolder.Size = UDim2.new(1, -4, 0, expanded and h or 0)
                    if expanded then container.Size = UDim2.new(1, 0, 0, 46 + h) end
                end

                RebuildOptions()

                dropBtn.MouseButton1Click:Connect(function()
                    AnimateDropdown(not expanded)
                end)

                table.insert(ThemeUpdaters, function()
                    titleLbl.TextColor3 = Library.Theme.Text
                    dropBtn.BackgroundColor3 = Library.Theme.Background
                    dropStroke.Color = Library.Theme.Stroke
                    listHolder.BackgroundColor3 = Library.Theme.Surface
                    listStroke.Color = Library.Theme.Stroke
                    RebuildOptions()
                end)

                local function GetVal()
                    if multi then
                        local out = {}
                        for _, o in ipairs(options) do
                            if selectedMulti[tostring(o)] then table.insert(out, o) end
                        end
                        return out
                    end
                    return selectedSingle
                end

                local function SetVal(v)
                    if multi then
                        selectedMulti = {}
                        if type(v) == "table" then
                            for _, item in ipairs(v) do selectedMulti[tostring(item)] = true end
                        elseif v ~= nil then
                            selectedMulti[tostring(v)] = true
                        end
                    else
                        selectedSingle = v
                    end
                    chosenLbl.Text = FormatSelectionText()
                    RebuildOptions()
                    if type(callback) == "function" then callback(GetVal()) end
                end

                local api = {
                    Set = function(_, v) SetVal(v) end,
                    Get = GetVal,
                    Refresh = function(_, newOpts) options = newOpts or {}; RebuildOptions() end
                }
                if flag then
                    ConfigRegistry[tostring(flag)] = { Get = GetVal, Set = SetVal }
                end
                table.insert(tabObj.Searchables, { Inst = container, Key = searchTag .. " " .. text })
                return api
            end

            function Controls:AddSelection(rawArg, rawOptions, rawDefault, rawCallback)
                return self:AddDropdown(rawArg, rawOptions, rawDefault, rawCallback)
            end

            function Controls:AddKeybind(rawArg, rawDefault, rawCallback)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg, Default = rawDefault, Callback = rawCallback
                }

                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Keybind"))
                local currentKey = Pick(c, { "Default", "Key", "Value" }, Enum.KeyCode.RightShift)
                if type(currentKey) == "string" then
                    currentKey = Enum.KeyCode[currentKey] or currentKey
                end
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)
                local flag = Pick(c, { "Flag", "Id" }, nil)

                local function FormatKey(k)
                    if typeof(k) == "EnumItem" then return k.Name end
                    return tostring(k or "None")
                end

                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    Parent = parentHolder
                })

                local lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -86, 1, 0),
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

                local bindBtn = Create("TextButton", {
                    Size = UDim2.new(0, 78, 0, 22),
                    Position = UDim2.new(1, -80, 0.5, -11),
                    BackgroundColor3 = Library.Theme.Background,
                    Text = FormatKey(currentKey),
                    TextColor3 = Library.Theme.Accent,
                    TextSize = 10,
                    Font = Enum.Font.GothamBold,
                    AutoButtonColor = false,
                    Parent = row
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = bindBtn })
                local bindStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = bindBtn })

                local listening = false
                bindBtn.MouseButton1Click:Connect(function()
                    listening = true
                    bindBtn.Text = "..."
                    TweenService:Create(bindStroke, TweenInfo.new(0.12), { Color = Library.Theme.Accent }):Play()
                end)

                UserInputService.InputBegan:Connect(function(input, gameProcessed)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            currentKey = input.KeyCode
                            listening = false
                            bindBtn.Text = FormatKey(currentKey)
                            TweenService:Create(bindStroke, TweenInfo.new(0.12), { Color = Library.Theme.Stroke }):Play()
                        elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
                            currentKey = input.UserInputType
                            listening = false
                            bindBtn.Text = FormatKey(currentKey)
                            TweenService:Create(bindStroke, TweenInfo.new(0.12), { Color = Library.Theme.Stroke }):Play()
                        end
                        return
                    end
                    if not gameProcessed and currentKey ~= nil then
                        local matched = (typeof(currentKey) == "EnumItem" and (input.KeyCode == currentKey or input.UserInputType == currentKey))
                        if matched and type(callback) == "function" then callback(currentKey) end
                    end
                end)

                table.insert(ThemeUpdaters, function()
                    lbl.TextColor3 = Library.Theme.Text
                    bindBtn.BackgroundColor3 = Library.Theme.Background
                    bindBtn.TextColor3 = Library.Theme.Accent
                    if not listening then bindStroke.Color = Library.Theme.Stroke end
                end)

                local api = {
                    Set = function(_, k) currentKey = k; bindBtn.Text = FormatKey(currentKey) end,
                    Get = function() return currentKey end
                }
                if flag then
                    ConfigRegistry[tostring(flag)] = {
                        Get = function() return FormatKey(currentKey) end,
                        Set = function(v)
                            currentKey = Enum.KeyCode[tostring(v)] or Enum.UserInputType[tostring(v)] or v
                            bindBtn.Text = FormatKey(currentKey)
                        end
                    }
                end
                table.insert(tabObj.Searchables, { Inst = row, Key = searchTag .. " " .. text })
                return api
            end

            function Controls:AddInputChooser(rawArg, rawDefault, rawCallback)
                return self:AddKeybind(rawArg, rawDefault, rawCallback)
            end

            function Controls:AddColorPicker(rawArg, rawDefault, rawCallback)
                local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg, Default = rawDefault, Callback = rawCallback
                }

                local text = tostring(Pick(c, { "Name", "Title", "Text" }, "Color"))
                local defColor = Pick(c, { "Default", "Color", "Value" }, Library.Theme.Accent)
                if typeof(defColor) ~= "Color3" then
                    defColor = HexToColor(defColor) or Library.Theme.Accent
                end
                local callback = Pick(c, { "Callback", "Func", "Function" }, function() end)
                local flag = Pick(c, { "Flag", "Id" }, nil)

                local curColor = defColor
                local openPicker = false

                local wrapper = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Parent = parentHolder
                })

                local lbl = Create("TextLabel", {
                    Size = UDim2.new(1, -64, 0, 26),
                    Position = UDim2.new(0, 2, 0, 0),
                    BackgroundTransparency = 1,
                    Text = text,
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = wrapper
                })

                local swatchBtn = Create("TextButton", {
                    Size = UDim2.new(0, 38, 0, 18),
                    Position = UDim2.new(1, -40, 0, 4),
                    BackgroundColor3 = curColor,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = wrapper
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = swatchBtn })
                local swatchStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = swatchBtn })

                local panel = Create("Frame", {
                    Size = UDim2.new(1, -4, 0, 104),
                    Position = UDim2.new(0, 2, 0, 30),
                    BackgroundColor3 = Library.Theme.Background,
                    BorderSizePixel = 0,
                    Parent = wrapper
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = panel })
                local panelStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = panel })

                local hexBox = Create("TextBox", {
                    Size = UDim2.new(1, -16, 0, 20),
                    Position = UDim2.new(0, 8, 0, 6),
                    BackgroundColor3 = Library.Theme.Surface,
                    Text = ColorToHex(curColor),
                    TextColor3 = Library.Theme.Text,
                    TextSize = 10,
                    Font = Enum.Font.GothamBold,
                    ClearTextOnFocus = false,
                    Parent = panel
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = hexBox })

                local function MakeRgbBar(yOff, channelName, initByte)
                    Create("TextLabel", {
                        Size = UDim2.new(0, 16, 0, 16),
                        Position = UDim2.new(0, 8, 0, yOff),
                        BackgroundTransparency = 1,
                        Text = channelName,
                        TextColor3 = Library.Theme.SubText,
                        TextSize = 10,
                        Font = Enum.Font.GothamBold,
                        Parent = panel
                    })
                    local hit = Create("TextButton", {
                        Size = UDim2.new(1, -68, 0, 16),
                        Position = UDim2.new(0, 26, 0, yOff),
                        BackgroundTransparency = 1,
                        Text = "",
                        AutoButtonColor = false,
                        Parent = panel
                    })
                    local track = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 5),
                        Position = UDim2.new(0, 0, 0.5, -2.5),
                        BackgroundColor3 = Library.Theme.Surface,
                        BorderSizePixel = 0,
                        Parent = hit
                    })
                    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })
                    local fill = Create("Frame", {
                        Size = UDim2.new(initByte / 255, 0, 1, 0),
                        BackgroundColor3 = Library.Theme.Accent,
                        BorderSizePixel = 0,
                        Parent = track
                    })
                    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill })
                    local numLbl = Create("TextLabel", {
                        Size = UDim2.new(0, 32, 0, 16),
                        Position = UDim2.new(1, -38, 0, yOff),
                        BackgroundTransparency = 1,
                        Text = tostring(initByte),
                        TextColor3 = Library.Theme.Text,
                        TextSize = 10,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        Parent = panel
                    })
                    return hit, fill, numLbl
                end

                local rByte = math.floor(curColor.R * 255 + 0.5)
                local gByte = math.floor(curColor.G * 255 + 0.5)
                local bByte = math.floor(curColor.B * 255 + 0.5)

                local hitR, fillR, lblR = MakeRgbBar(32, "R", rByte)
                local hitG, fillG, lblG = MakeRgbBar(54, "G", gByte)
                local hitB, fillB, lblB = MakeRgbBar(76, "B", bByte)

                local function SyncColorUI(col, fireCb)
                    curColor = col
                    rByte = math.floor(col.R * 255 + 0.5)
                    gByte = math.floor(col.G * 255 + 0.5)
                    bByte = math.floor(col.B * 255 + 0.5)
                    swatchBtn.BackgroundColor3 = curColor
                    hexBox.Text = ColorToHex(curColor)
                    fillR.Size = UDim2.new(rByte / 255, 0, 1, 0)
                    fillG.Size = UDim2.new(gByte / 255, 0, 1, 0)
                    fillB.Size = UDim2.new(bByte / 255, 0, 1, 0)
                    lblR.Text = tostring(rByte)
                    lblG.Text = tostring(gByte)
                    lblB.Text = tostring(bByte)
                    if fireCb and type(callback) == "function" then callback(curColor) end
                end

                local function BindChannel(hitBtn, setter)
                    local dragging = false
                    local function upd(x)
                        if hitBtn.AbsoluteSize.X <= 0 then return end
                        local alpha = math.clamp((x - hitBtn.AbsolutePosition.X) / hitBtn.AbsoluteSize.X, 0, 1)
                        setter(math.floor(alpha * 255 + 0.5))
                        SyncColorUI(Color3.fromRGB(rByte, gByte, bByte), true)
                    end
                    hitBtn.InputBegan:Connect(function(inp)
                        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                            dragging = true; upd(inp.Position.X)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(inp)
                        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                            dragging = false
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(inp)
                        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                            upd(inp.Position.X)
                        end
                    end)
                end

                BindChannel(hitR, function(v) rByte = v end)
                BindChannel(hitG, function(v) gByte = v end)
                BindChannel(hitB, function(v) bByte = v end)

                hexBox.FocusLost:Connect(function()
                    local parsed = HexToColor(hexBox.Text)
                    if parsed then SyncColorUI(parsed, true) else hexBox.Text = ColorToHex(curColor) end
                end)

                swatchBtn.MouseButton1Click:Connect(function()
                    openPicker = not openPicker
                    TweenService:Create(wrapper, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, openPicker and 138 or 26)
                    }):Play()
                end)

                table.insert(ThemeUpdaters, function()
                    lbl.TextColor3 = Library.Theme.Text
                    swatchStroke.Color = Library.Theme.Stroke
                    panel.BackgroundColor3 = Library.Theme.Background
                    panelStroke.Color = Library.Theme.Stroke
                    hexBox.BackgroundColor3 = Library.Theme.Surface
                    hexBox.TextColor3 = Library.Theme.Text
                    fillR.BackgroundColor3 = Library.Theme.Accent
                    fillG.BackgroundColor3 = Library.Theme.Accent
                    fillB.BackgroundColor3 = Library.Theme.Accent
                end)

                local api = {
                    Set = function(_, col) if typeof(col) == "Color3" then SyncColorUI(col, true) end end,
                    Get = function() return curColor end
                }
                if flag then
                    ConfigRegistry[tostring(flag)] = {
                        Get = function() return ColorToHex(curColor) end,
                        Set = function(v)
                            local parsed = typeof(v) == "Color3" and v or HexToColor(v)
                            if parsed then SyncColorUI(parsed, true) end
                        end
                    }
                end
                table.insert(tabObj.Searchables, { Inst = wrapper, Key = searchTag .. " " .. text })
                return api
            end

            function Controls:AddConfigManager(rawFolder)
                local folder = tostring(rawFolder or (titleText:gsub("%W", "_") .. "_Configs"))
                SafeEnsureFolder(folder)

                local autoLoadName = SafeRead(folder .. "/autoload.txt")

                local nameInput = Create("TextBox", {
                    Size = UDim2.new(1, 0, 0, 24),
                    BackgroundColor3 = Library.Theme.Background,
                    PlaceholderText = "Config name...",
                    PlaceholderColor3 = Library.Theme.SubText,
                    Text = "default",
                    TextColor3 = Library.Theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    ClearTextOnFocus = false,
                    Parent = parentHolder
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = nameInput })
                local niStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = nameInput })

                local statusLbl = self:AddLabel("Configs: ready")

                local function SerializeState()
                    local dump = {}
                    for k, entry in pairs(ConfigRegistry) do
                        local ok, val = pcall(entry.Get)
                        if ok then dump[k] = val end
                    end
                    return HttpService:JSONEncode(dump)
                end

                local function ApplySerializedState(rawJson)
                    local ok, decoded = pcall(function() return HttpService:JSONDecode(rawJson) end)
                    if ok and type(decoded) == "table" then
                        for k, val in pairs(decoded) do
                            local entry = ConfigRegistry[k]
                            if entry and type(entry.Set) == "function" then pcall(entry.Set, val) end
                        end
                    end
                end

                self:AddButton({
                    Name = "Save Config",
                    Callback = function()
                        local n = tostring(nameInput.Text or "default")
                        if n == "" then n = "default" end
                        SafeWrite(folder .. "/" .. n .. ".json", SerializeState())
                        statusLbl:Set("Saved: " .. n)
                    end
                })

                self:AddButton({
                    Name = "Load Config",
                    Callback = function()
                        local n = tostring(nameInput.Text or "default")
                        if n == "" then n = "default" end
                        local raw = SafeRead(folder .. "/" .. n .. ".json")
                        if raw then
                            ApplySerializedState(raw)
                            statusLbl:Set("Loaded: " .. n)
                        else
                            statusLbl:Set("Not found: " .. n)
                        end
                    end
                })

                self:AddButton({
                    Name = "Set AutoLoad",
                    Callback = function()
                        local n = tostring(nameInput.Text or "default")
                        if n == "" then n = "default" end
                        SafeWrite(folder .. "/autoload.txt", n)
                        autoLoadName = n
                        statusLbl:Set("AutoLoad: " .. n)
                    end
                })

                self:AddButton({
                    Name = "Refresh Configs",
                    Callback = function()
                        local list = SafeListJson(folder)
                        statusLbl:Set("Found: " .. (#list > 0 and table.concat(list, ", ") or "none"))
                    end
                })

                if autoLoadName and autoLoadName ~= "" then
                    task.defer(function()
                        local raw = SafeRead(folder .. "/" .. autoLoadName .. ".json")
                        if raw then
                            ApplySerializedState(raw)
                            statusLbl:Set("AutoLoaded: " .. autoLoadName)
                        end
                    end)
                end

                table.insert(ThemeUpdaters, function()
                    nameInput.BackgroundColor3 = Library.Theme.Background
                    nameInput.TextColor3 = Library.Theme.Text
                    niStroke.Color = Library.Theme.Stroke
                end)
            end

            function Controls:AddThemeManager(defaultPreset)
                local presetNames = { "Violet", "Blade", "Sketch", "Cloudy", "Lime" }
                local chosenPreset = tostring(defaultPreset or "Violet")

                self:AddDropdown({
                    Name = "Theme Preset",
                    Options = presetNames,
                    Default = chosenPreset,
                    Callback = function(selected)
                        local p = Library.Presets[tostring(selected)]
                        if p then ApplyTheme(p) end
                    end
                })

                self:AddColorPicker({
                    Name = "Accent Color",
                    Default = Library.Theme.Accent,
                    Callback = function(col) ApplyTheme({ Accent = col }) end
                })

                self:AddColorPicker({
                    Name = "Background Color",
                    Default = Library.Theme.Background,
                    Callback = function(col) ApplyTheme({ Background = col }) end
                })

                self:AddColorPicker({
                    Name = "Surface Color",
                    Default = Library.Theme.Surface,
                    Callback = function(col) ApplyTheme({ Surface = col }) end
                })
            end

            return Controls
        end

        function Tab:AddSection(rawArg)
            local c = type(rawArg) == "table" and NormalizeConfig(rawArg) or { Name = rawArg }
            local sectionTitle = tostring(Pick(c, { "Name", "Title", "Text" }, "Section"))

            if not tabObj.FirstSection then
                tabObj.FirstSection = sectionTitle
                if Page.Visible then
                    ActiveTitle.Text = FormatBreadcrumb(name, tabObj.FirstSection)
                end
            end

            local sectionFrame = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Visible = not locked,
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

            table.insert(ThemeUpdaters, function() secHeader.TextColor3 = Library.Theme.SubText end)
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
                    if b.Frame.Size.Y.Offset > maxBoxH then maxBoxH = b.Frame.Size.Y.Offset end
                end
                currentRow.Size = UDim2.new(1, 0, 0, maxBoxH)
            end

            PageHost:GetPropertyChangedSignal("AbsoluteSize"):Connect(ReflowRow)

            local Section = BuildControls(sectionFrame, sectionTitle)

            function Section:AddGroupbox(rawArg, rawCols)
                local gc = type(rawArg) == "table" and NormalizeConfig(rawArg) or {
                    Name = rawArg, Columns = rawCols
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
                local boxStroke = Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = box })

                local boxTitleLbl = Create("TextLabel", {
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

                table.insert(ThemeUpdaters, function()
                    box.BackgroundColor3 = Library.Theme.Groupbox
                    boxStroke.Color = Library.Theme.Stroke
                    boxTitleLbl.TextColor3 = Library.Theme.Text
                end)
                table.insert(tabObj.Searchables, { Inst = box, Key = sectionTitle .. " " .. boxTitle })

                return BuildControls(holder, sectionTitle .. " " .. boxTitle)
            end

            return Section
        end

        return Tab
    end

    Window.CreateWindow = function(_, innerCfg)
        return Library:CreateWindow(innerCfg)
    end

    return Window
end

return Library
