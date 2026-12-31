local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

local Library = {}
Library.Theme = {
    Background = Color3.fromRGB(16, 16, 20),
    Secondary = Color3.fromRGB(24, 24, 30),
    Element = Color3.fromRGB(32, 32, 40),
    Accent = Color3.fromRGB(138, 92, 246),
    Text = Color3.fromRGB(240, 240, 245),
    SubText = Color3.fromRGB(160, 160, 175),
    Stroke = Color3.fromRGB(48, 48, 60)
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

local function MakeDraggable(topbar, frame)
    local dragging, dragInput, dragStart, startPos
    topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    topbar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

function Library:CreateWindow(config)
    config = config or {}
    local title = config.Title or "UI Library"
    local size = config.Size or UDim2.new(0, 520, 0, 340)

    local parentGui = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")
    local existing = parentGui:FindFirstChild("CustomUILib")
    if existing then existing:Destroy() end

    local ScreenGui = Create("ScreenGui", {
        Name = "CustomUILib",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = parentGui
    })

    local Main = Create("Frame", {
        Size = size,
        Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Main })
    Create("UIStroke", { Color = self.Theme.Stroke, Thickness = 1, Parent = Main })

    -- Topbar
    local Topbar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = self.Theme.Secondary,
        BorderSizePixel = 0,
        Parent = Main
    })
    Create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = self.Theme.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Topbar
    })
    MakeDraggable(Topbar, Main)

    -- Close Button
    local CloseBtn = Create("TextButton", {
        Size = UDim2.new(0, 36, 0, 36),
        Position = UDim2.new(1, -36, 0, 0),
        BackgroundTransparency = 1,
        Text = "×",
        TextColor3 = self.Theme.SubText,
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        Parent = Topbar
    })
    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    -- Sidebar for Tabs
    local Sidebar = Create("ScrollingFrame", {
        Size = UDim2.new(0, 130, 1, -36),
        Position = UDim2.new(0, 0, 0, 36),
        BackgroundColor3 = self.Theme.Secondary,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Main
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Sidebar
    })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        Parent = Sidebar
    })

    -- Content Container
    local Container = Create("Frame", {
        Size = UDim2.new(1, -138, 1, -44),
        Position = UDim2.new(0, 134, 0, 40),
        BackgroundTransparency = 1,
        Parent = Main
    })

    local Window = { Tabs = {}, FirstTab = true }

    function Window:AddTab(name)
        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = self.FirstTab and Library.Theme.Accent or Library.Theme.Element,
            Text = name,
            TextColor3 = self.FirstTab and Library.Theme.Text or Library.Theme.SubText,
            TextSize = 13,
            Font = Enum.Font.GothamMedium,
            AutoButtonColor = false,
            Parent = Sidebar
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = TabBtn })

        local TabPage = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Library.Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = self.FirstTab,
            Parent = Container
        })
        Create("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TabPage
        })
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 6),
            PaddingBottom = UDim.new(0, 6),
            Parent = TabPage
        })

        self.FirstTab = false
        table.insert(self.Tabs, { Button = TabBtn, Page = TabPage })

        TabBtn.MouseButton1Click:Connect(function()
            for _, tab in ipairs(self.Tabs) do
                tab.Page.Visible = false
                TweenService:Create(tab.Button, TweenInfo.new(0.15), {
                    BackgroundColor3 = Library.Theme.Element,
                    TextColor3 = Library.Theme.SubText
                }):Play()
            end
            TabPage.Visible = true
            TweenService:Create(TabBtn, TweenInfo.new(0.15), {
                BackgroundColor3 = Library.Theme.Accent,
                TextColor3 = Library.Theme.Text
            }):Play()
        end)

        local Tab = {}

        function Tab:AddLabel(text)
            local lbl = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Library.Theme.SubText,
                TextSize = 13,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = TabPage
            })
            return {
                Set = function(_, newText) lbl.Text = newText end
            }
        end

        function Tab:AddButton(text, callback)
            callback = callback or function() end
            local btn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Library.Theme.Element,
                Text = text,
                TextColor3 = Library.Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamMedium,
                AutoButtonColor = false,
                Parent = TabPage
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = btn })
            Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = btn })

            btn.MouseButton1Click:Connect(function()
                TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = Library.Theme.Accent }):Play()
                task.wait(0.1)
                TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = Library.Theme.Element }):Play()
                callback()
            end)
        end

        function Tab:AddToggle(text, default, callback)
            local state = default or false
            callback = callback or function() end

            local frame = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Library.Theme.Element,
                Text = "",
                AutoButtonColor = false,
                Parent = TabPage
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = frame })
            Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = frame })

            Create("TextLabel", {
                Size = UDim2.new(1, -56, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Library.Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = frame
            })

            local switchBg = Create("Frame", {
                Size = UDim2.new(0, 36, 0, 18),
                Position = UDim2.new(1, -46, 0.5, -9),
                BackgroundColor3 = state and Library.Theme.Accent or Library.Theme.Background,
                Parent = frame
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = switchBg })

            local knob = Create("Frame", {
                Size = UDim2.new(0, 14, 0, 14),
                Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
                BackgroundColor3 = Library.Theme.Text,
                Parent = switchBg
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

            local function Update()
                TweenService:Create(switchBg, TweenInfo.new(0.15), {
                    BackgroundColor3 = state and Library.Theme.Accent or Library.Theme.Background
                }):Play()
                TweenService:Create(knob, TweenInfo.new(0.15), {
                    Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
                }):Play()
                callback(state)
            end

            frame.MouseButton1Click:Connect(function()
                state = not state
                Update()
            end)
        end

        function Tab:AddSlider(text, min, max, default, callback)
            min = min or 0
            max = max or 100
            default = math.clamp(default or min, min, max)
            callback = callback or function() end

            local frame = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = Library.Theme.Element,
                Parent = TabPage
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = frame })
            Create("UIStroke", { Color = Library.Theme.Stroke, Thickness = 1, Parent = frame })

            Create("TextLabel", {
                Size = UDim2.new(1, -60, 0, 20),
                Position = UDim2.new(0, 12, 0, 6),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Library.Theme.Text,
                TextSize = 13,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = frame
            })

            local valLabel = Create("TextLabel", {
                Size = UDim2.new(0, 46, 0, 20),
                Position = UDim2.new(1, -56, 0, 6),
                BackgroundTransparency = 1,
                Text = tostring(default),
                TextColor3 = Library.Theme.Accent,
                TextSize = 13,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = frame
            })

            local bar = Create("Frame", {
                Size = UDim2.new(1, -24, 0, 6),
                Position = UDim2.new(0, 12, 0, 32),
                BackgroundColor3 = Library.Theme.Background,
                Parent = frame
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = bar })

            local fill = Create("Frame", {
                Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = Library.Theme.Accent,
                Parent = bar
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill })

            local dragging = false
            local function SetValue(inputX)
                local rel = math.clamp((inputX - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local val = math.floor(min + (max - min) * rel)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valLabel.Text = tostring(val)
                callback(val)
            end

            bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    SetValue(input.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    SetValue(input.Position.X)
                end
            end)
        end

        return Tab
    end

    return Window
end

return Library
