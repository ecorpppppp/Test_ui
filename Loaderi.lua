-- Lantern: a small Roblox UI library
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Theme = {
	Base = Color3.fromRGB(22, 34, 46),
	Row = Color3.fromRGB(31, 46, 61),
	Edge = Color3.fromRGB(55, 76, 96),
	Text = Color3.fromRGB(235, 241, 245),
	Muted = Color3.fromRGB(145, 165, 182),
	Accent = Color3.fromRGB(255, 184, 76),
}

local function make(class, props, parent)
	local obj = Instance.new(class)
	for key, value in pairs(props) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function round(obj, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius or 6) }, obj)
end

local function text(parent, str, props)
	local label = make("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = str,
		TextColor3 = Theme.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	for key, value in pairs(props or {}) do
		label[key] = value
	end
	return label
end

local function button(parent, props)
	local b = make("TextButton", {
		AutoButtonColor = false,
		BorderSizePixel = 0,
		BackgroundColor3 = Theme.Row,
		Font = Enum.Font.Gotham,
		Text = "",
		TextColor3 = Theme.Text,
		TextSize = 14,
	}, parent)
	for key, value in pairs(props or {}) do
		b[key] = value
	end
	round(b)
	return b
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

local function fire(callback, value)
	if callback then
		task.spawn(callback, value)
	end
end

local Library = {}

function Library:CreateWindow(options)
	options = options or {}
	local connections = {}
	local function connect(signal, fn)
		table.insert(connections, signal:Connect(fn))
	end

	local gui = make("ScreenGui", {
		Name = "Lantern",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, Players.LocalPlayer:WaitForChild("PlayerGui"))

	local main = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(440, 340),
		BackgroundColor3 = Theme.Base,
		BorderSizePixel = 0,
	}, gui)
	round(main, 12)
	make("UIStroke", { Color = Theme.Edge }, main)

	local bar = make("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Active = true,
	}, main)
	text(bar, options.Title or "Lantern", {
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -60, 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = Theme.Accent,
	})
	local close = button(bar, {
		Text = "X",
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.new(1, -36, 0, 6),
	})

	local tabBar = make("ScrollingFrame", {
		Position = UDim2.fromOffset(12, 42),
		Size = UDim2.new(1, -24, 0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, main)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabBar)

	local pages = make("Frame", {
		Position = UDim2.fromOffset(12, 80),
		Size = UDim2.new(1, -24, 1, -92),
		BackgroundTransparency = 1,
	}, main)

	-- dragging
	local dragging, dragStart, startPos
	connect(bar.InputBegan, function(input)
		if isPress(input) then
			dragging, dragStart, startPos = true, input.Position, main.Position
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if isPress(input) then
			dragging = false
		end
	end)

	local Window = {}
	local tabs = {}

	function Window:Destroy()
		for _, c in ipairs(connections) do
			c:Disconnect()
		end
		gui:Destroy()
	end

	close.Activated:Connect(function()
		Window:Destroy()
	end)

	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	connect(UserInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			gui.Enabled = not gui.Enabled
		end
	end)

	function Window:CreateTab(name)
		local tabButton = button(tabBar, {
			Text = name,
			Size = UDim2.fromOffset(96, 30),
			LayoutOrder = #tabs + 1,
		})
		local page = make("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, pages)
		make("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, page)
		make("UIPadding", { PaddingRight = UDim.new(0, 8) }, page)

		local function select()
			for _, t in ipairs(tabs) do
				t.page.Visible = false
				t.button.BackgroundColor3 = Theme.Row
				t.button.TextColor3 = Theme.Text
			end
			page.Visible = true
			tabButton.BackgroundColor3 = Theme.Accent
			tabButton.TextColor3 = Theme.Base
		end
		table.insert(tabs, { page = page, button = tabButton })
		tabButton.Activated:Connect(select)
		if #tabs == 1 then
			select()
		end

		local Tab = {}
		local order = 0

		local function row(height)
			order += 1
			local f = make("Frame", {
				Size = UDim2.new(1, 0, 0, height),
				BackgroundColor3 = Theme.Row,
				BorderSizePixel = 0,
				LayoutOrder = order,
			}, page)
			round(f)
			return f
		end

		function Tab:CreateSection(title)
			local f = row(22)
			f.BackgroundTransparency = 1
			text(f, title, {
				Size = UDim2.fromScale(1, 1),
				TextColor3 = Theme.Muted,
				Font = Enum.Font.GothamMedium,
			})
		end

		function Tab:CreateButton(o)
			local f = row(36)
			local b = button(f, { Text = o.Name, Size = UDim2.fromScale(1, 1) })
			b.Activated:Connect(function()
				fire(o.Callback)
			end)
		end

		function Tab:CreateToggle(o)
			local f = row(36)
			text(f, o.Name, {
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -70, 1, 0),
			})
			local track = make("Frame", {
				Position = UDim2.new(1, -48, 0.5, -9),
				Size = UDim2.fromOffset(36, 18),
				BorderSizePixel = 0,
			}, f)
			round(track, 9)
			local knob = make("Frame", {
				Size = UDim2.fromOffset(14, 14),
				BackgroundColor3 = Theme.Text,
				BorderSizePixel = 0,
			}, track)
			round(knob, 7)
			local hit = button(f, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })

			local control = { Value = o.Default == true }
			local function draw()
				track.BackgroundColor3 = control.Value and Theme.Accent or Theme.Edge
				knob.Position = UDim2.fromOffset(control.Value and 20 or 2, 2)
			end
			function control:Set(value)
				control.Value = value == true
				draw()
				fire(o.Callback, control.Value)
			end
			hit.Activated:Connect(function()
				control:Set(not control.Value)
			end)
			draw()
			return control
		end

		function Tab:CreateSlider(o)
			local min, max = o.Min or 0, o.Max or 100
			assert(max > min, "Slider Max must be greater than Min")
			local step = o.Increment or 1

			local f = row(50)
			text(f, o.Name, {
				Position = UDim2.fromOffset(12, 6),
				Size = UDim2.new(1, -90, 0, 18),
			})
			local readout = text(f, "", {
				Position = UDim2.new(1, -82, 0, 6),
				Size = UDim2.fromOffset(70, 18),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = Theme.Muted,
			})
			local track = make("Frame", {
				Position = UDim2.fromOffset(12, 34),
				Size = UDim2.new(1, -24, 0, 6),
				BackgroundColor3 = Theme.Edge,
				BorderSizePixel = 0,
			}, f)
			round(track, 3)
			local fill = make("Frame", {
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
			}, track)
			round(fill, 3)
			local hit = button(f, {
				Position = UDim2.fromOffset(12, 26),
				Size = UDim2.new(1, -24, 0, 22),
				BackgroundTransparency = 1,
			})

			local control = {}
			local function apply(raw, silent)
				local v = min + math.floor((raw - min) / step + 0.5) * step
				v = math.clamp(tonumber(string.format("%.4f", v)), min, max)
				if v == control.Value then
					return
				end
				control.Value = v
				readout.Text = tostring(v) .. (o.Suffix or "")
				fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
				if not silent then
					fire(o.Callback, v)
				end
			end
			function control:Set(value)
				apply(value)
			end

			local sliding = false
			local function fromX(x)
				local alpha = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
				apply(min + math.clamp(alpha, 0, 1) * (max - min))
			end
			connect(hit.InputBegan, function(input)
				if isPress(input) then
					sliding = true
					page.ScrollingEnabled = false
					fromX(input.Position.X)
				end
			end)
			connect(UserInputService.InputChanged, function(input)
				if sliding and isMove(input) then
					fromX(input.Position.X)
				end
			end)
			connect(UserInputService.InputEnded, function(input)
				if sliding and isPress(input) then
					sliding = false
					page.ScrollingEnabled = true
				end
			end)

			apply(o.Default or min, true)
			return control
		end

		function Tab:CreateDropdown(o)
			local choices = o.Options or {}
			local f = row(36)
			f.ClipsDescendants = true
			local header = button(f, { Size = UDim2.new(1, 0, 0, 36) })
			local control = { Value = o.Default or choices[1] }
			local open = false

			local function draw()
				header.Text = o.Name .. ": " .. tostring(control.Value) .. (open and "  -" or "  +")
				f.Size = UDim2.new(1, 0, 0, open and 36 + #choices * 30 or 36)
			end
			function control:Set(value)
				control.Value = value
				draw()
				fire(o.Callback, value)
			end
			for i, choice in ipairs(choices) do
				local item = button(f, {
					Text = tostring(choice),
					Position = UDim2.fromOffset(8, 36 + (i - 1) * 30),
					Size = UDim2.new(1, -16, 0, 26),
					BackgroundColor3 = Theme.Base,
				})
				item.Activated:Connect(function()
					open = false
					control:Set(choice)
				end)
			end
			header.Activated:Connect(function()
				open = not open
				draw()
			end)
			draw()
			return control
		end

		return Tab
	end

	return Window
end

return Library
