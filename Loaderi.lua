-- Lantern v2: animated Roblox UI library
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local Themes = {
	Violet = { Base = rgb(13, 13, 17), Side = rgb(18, 18, 23), Row = rgb(25, 25, 32),
		Edge = rgb(44, 44, 56), Text = rgb(238, 238, 244), Muted = rgb(132, 132, 150),
		Accent = rgb(164, 108, 250) },
	Ember = { Base = rgb(18, 14, 13), Side = rgb(24, 19, 17), Row = rgb(34, 27, 24),
		Edge = rgb(60, 47, 40), Text = rgb(244, 238, 234), Muted = rgb(160, 140, 128),
		Accent = rgb(255, 128, 66) },
	Mint = { Base = rgb(11, 16, 16), Side = rgb(15, 22, 22), Row = rgb(22, 31, 31),
		Edge = rgb(40, 56, 55), Text = rgb(232, 244, 241), Muted = rgb(124, 152, 146),
		Accent = rgb(64, 214, 166) },
}
local THEME_ORDER = { "Violet", "Ember", "Mint" }

---------------------------------------------------------------- helpers
local function make(class, props, parent)
	local obj = Instance.new(class)
	for key, value in pairs(props) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function round(obj, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius or 7) }, obj)
end

local function tween(obj, props, time, style)
	local t = TweenService:Create(obj, TweenInfo.new(time or 0.18,
		style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function fire(callback, ...)
	if callback then
		task.spawn(callback, ...)
	end
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function cleanName(name)
	local out = tostring(name or ""):gsub("[^%w_%-]", "")
	return out ~= "" and out or "default"
end

---------------------------------------------------------------- storage
-- Uses files when the environment has them, otherwise memory for this session.
local memory = {}
local function defaultStorage(folder)
	local hasFiles = type(writefile) == "function" and type(readfile) == "function"
		and type(isfile) == "function"
	return {
		Persistent = hasFiles,
		Write = function(name, data)
			if hasFiles then
				if type(makefolder) == "function" and type(isfolder) == "function"
					and not isfolder(folder) then
					makefolder(folder)
				end
				local sep = (type(makefolder) == "function") and "/" or "_"
				writefile(folder .. sep .. name .. ".json", data)
			else
				memory[folder .. name] = data
			end
		end,
		Read = function(name)
			if hasFiles then
				local sep = (type(makefolder) == "function") and "/" or "_"
				local path = folder .. sep .. name .. ".json"
				return isfile(path) and readfile(path) or nil
			end
			return memory[folder .. name]
		end,
	}
end

local Library = { Themes = Themes }

function Library:AddTheme(name, colors)
	local theme = {}
	for key, value in pairs(Themes.Violet) do
		theme[key] = colors[key] or value
	end
	if not Themes[name] then
		table.insert(THEME_ORDER, name)
	end
	Themes[name] = theme
end

---------------------------------------------------------------- window
function Library:CreateWindow(options)
	options = options or {}
	local Window = { Flags = {} }
	local controls, flagOrder = {}, {}
	local connections, themed, refreshers, tabs = {}, {}, {}, {}
	local storage = options.Storage or defaultStorage(cleanName(options.ConfigFolder or "Lantern"))
	local themeName = Themes[options.Theme] and options.Theme or "Violet"
	local palette = {}
	for key, value in pairs(Themes[themeName]) do
		palette[key] = value
	end
	if options.Accent then
		palette.Accent = options.Accent
	end

	local function connect(signal, fn)
		local c = signal:Connect(fn)
		table.insert(connections, c)
		return c
	end

	local function paint(obj, prop, key)
		obj[prop] = palette[key]
		table.insert(themed, { obj, prop, key })
		return obj
	end

	local function repaint()
		for _, item in ipairs(themed) do
			tween(item[1], { [item[2]] = palette[item[3]] })
		end
		for _, fn in ipairs(refreshers) do
			fn()
		end
	end

	-- icons: asset id, rbxassetid string, or a Lucide name
	local lucide = options.Lucide
	if not lucide then
		local module = ReplicatedStorage:FindFirstChild("Lucide")
		if module then
			local ok, result = pcall(require, module)
			lucide = ok and result or nil
		end
	end

	local function icon(parent, name, size, fallback)
		local holder = make("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
		}, parent)
		local asset
		if type(name) == "number" then
			asset = { Url = "rbxassetid://" .. name }
		elseif type(name) == "string" and name:match("^rbx") then
			asset = { Url = name }
		elseif lucide and name then
			local ok, result = pcall(lucide.GetAsset, name, 48)
			asset = ok and result or nil
		end
		local glyph, prop
		if asset then
			glyph = make("ImageLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Image = asset.Url,
			}, holder)
			if asset.ImageRectSize then
				glyph.ImageRectSize = asset.ImageRectSize
				glyph.ImageRectOffset = asset.ImageRectOffset
			end
			prop = "ImageColor3"
		else
			glyph = make("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Font = Enum.Font.GothamBold,
				TextSize = size - 2,
				Text = fallback or tostring(name or "?"):sub(1, 1):upper(),
			}, holder)
			prop = "TextColor3"
		end
		return holder, glyph, prop
	end

	local function label(parent, str, key, props)
		local l = make("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = tostring(str),
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, parent)
		for k, v in pairs(props or {}) do
			l[k] = v
		end
		return paint(l, "TextColor3", key or "Text")
	end

	local function button(parent, key, props)
		local b = make("TextButton", {
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Font = Enum.Font.GothamMedium,
			Text = "",
			TextSize = 13,
		}, parent)
		for k, v in pairs(props or {}) do
			b[k] = v
		end
		round(b)
		paint(b, "BackgroundColor3", key or "Row")
		paint(b, "TextColor3", "Text")
		return b
	end

	---------------------------------------------------------- one drag at a time
	local drag
	local function draggable(handle, onStart, onMove, onEnd)
		connect(handle.InputBegan, function(input)
			-- recover if the end of an earlier drag was never reported
			if drag and drag.input.UserInputState == Enum.UserInputState.End then
				drag = nil
			end
			if isPress(input) and not drag then
				drag = { input = input, start = input.Position, move = onMove, stop = onEnd, far = 0 }
				if onStart then
					onStart(input)
				end
			end
		end)
	end
	connect(UserInputService.InputChanged, function(input)
		if not drag then
			return
		end
		local mine = input == drag.input or (input.UserInputType == Enum.UserInputType.MouseMovement
			and drag.input.UserInputType == Enum.UserInputType.MouseButton1)
		if mine then
			local dx, dy = input.Position.X - drag.start.X, input.Position.Y - drag.start.Y
			drag.far = math.max(drag.far, math.abs(dx) + math.abs(dy))
			drag.move(input, dx, dy)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if drag and (input == drag.input or (input.UserInputType == Enum.UserInputType.MouseButton1
			and drag.input.UserInputType == Enum.UserInputType.MouseButton1)) then
			local done = drag
			drag = nil
			if done.stop then
				done.stop(done.far)
			end
		end
	end)

	---------------------------------------------------------- shell
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("Lantern")
	if old then
		old:Destroy()
	end
	local gui = make("ScreenGui", {
		Name = "Lantern",
		ResetOnSpawn = false,
		DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)

	local W, H = 520, 330
	local WIDE, NARROW = 146, 52
	local compact = options.Compact == true

	local main = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
	}, gui)
	paint(main, "BackgroundColor3", "Base")
	round(main, 12)
	paint(make("UIStroke", {}, main), "Color", "Edge")
	local scale = make("UIScale", {}, main)

	local function fit()
		local size = gui.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return 1
		end
		return math.min(1, (size.X - 24) / W, (size.Y - 24) / H)
	end
	scale.Scale = fit()

	local side = make("Frame", { BorderSizePixel = 0, ClipsDescendants = true }, main)
	paint(side, "BackgroundColor3", "Side")
	round(side, 12)
	-- square off the sidebar's right edge
	paint(make("Frame", {
		Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 12, 1, 0), BorderSizePixel = 0,
	}, side), "BackgroundColor3", "Side")

	local title = label(side, options.Title or "Lantern", "Text", {
		Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -20, 0, 18),
		Font = Enum.Font.GothamBold, TextSize = 15,
	})
	local subtitle = label(side, options.Subtitle or "", "Muted", {
		Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -20, 0, 14), TextSize = 11,
	})

	local tabList = make("ScrollingFrame", {
		Position = UDim2.fromOffset(6, 52),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, side)
	make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabList)

	local profile = make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 6, 1, -6),
		Size = UDim2.new(1, -12, 0, 44),
		BorderSizePixel = 0,
	}, side)
	paint(profile, "BackgroundColor3", "Row")
	round(profile)
	local player = Players.LocalPlayer
	local avatar = make("ImageLabel", {
		Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(30, 30), BorderSizePixel = 0,
	}, profile)
	paint(avatar, "BackgroundColor3", "Edge")
	round(avatar, 15)
	task.spawn(function()
		local ok, url = pcall(Players.GetUserThumbnailAsync, Players, player.UserId,
			Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		if ok and avatar.Parent then
			avatar.Image = url
		end
	end)
	label(profile, player.DisplayName, "Text", {
		Position = UDim2.fromOffset(43, 7), Size = UDim2.new(1, -47, 0, 16), TextSize = 12,
	})
	label(profile, "@" .. player.Name, "Muted", {
		Position = UDim2.fromOffset(43, 23), Size = UDim2.new(1, -47, 0, 14), TextSize = 10,
	})

	local content = make("Frame", { BackgroundTransparency = 1, ClipsDescendants = true }, main)
	local top = make("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Active = true }, content)
	local heading = label(top, "", "Text", {
		Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -208, 1, 0),
		Font = Enum.Font.GothamBold, TextSize = 14,
	})
	local search = make("TextBox", {
		Position = UDim2.new(1, -190, 0, 9),
		Size = UDim2.fromOffset(144, 28),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderText = "Search...",
		Text = "",
		TextSize = 12,
	}, top)
	round(search)
	make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, search)
	paint(search, "BackgroundColor3", "Row")
	paint(search, "TextColor3", "Text")
	paint(search, "PlaceholderColor3", "Muted")

	local close = button(top, "Row", { Position = UDim2.new(1, -38, 0, 9), Size = UDim2.fromOffset(28, 28) })
	local closeIcon, closeGlyph, closeProp = icon(close, "minimize-2", 15, "-")
	closeIcon.Position = UDim2.fromScale(0.5, 0.5)
	paint(closeGlyph, closeProp, "Muted")

	local pages = make("Frame", {
		Position = UDim2.fromOffset(10, 48),
		Size = UDim2.new(1, -16, 1, -54),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, content)

	---------------------------------------------------------- floating open button
	local position = { x = 0.08, y = 0.5 }
	do
		local ok, saved = pcall(function()
			return HttpService:JSONDecode(storage.Read("_toggle"))
		end)
		if ok and type(saved) == "table" and tonumber(saved.x) and tonumber(saved.y) then
			position.x = math.clamp(saved.x, 0.03, 0.97)
			position.y = math.clamp(saved.y, 0.05, 0.95)
		end
	end
	local opener = button(gui, "Side", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(position.x, position.y),
		Size = UDim2.fromOffset(46, 46),
		Visible = false,
	})
	paint(make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, opener), "Color", "Accent")
	local openIcon, openGlyph, openProp = icon(opener, options.ToggleIcon or "menu", 22, "=")
	openIcon.Position = UDim2.fromScale(0.5, 0.5)
	paint(openGlyph, openProp, "Accent")
	local openScale = make("UIScale", {}, opener)

	local isOpen, token = true, 0
	function Window:SetOpen(open)
		if open == isOpen then
			return
		end
		isOpen = open
		token = token + 1
		local mine = token
		search:ReleaseFocus()
		if open then
			opener.Visible = false
			main.Visible = true
			scale.Scale = fit() * 0.85
			tween(scale, { Scale = fit() }, 0.28, Enum.EasingStyle.Back)
		else
			tween(scale, { Scale = fit() * 0.85 }, 0.15)
			task.delay(0.15, function()
				if mine == token then
					main.Visible = false
					opener.Visible = true
					openScale.Scale = 0.5
					tween(openScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
				end
			end)
		end
	end
	close.Activated:Connect(function()
		Window:SetOpen(false)
	end)

	local from
	draggable(opener, function()
		from = { x = position.x, y = position.y }
	end, function(_, dx, dy)
		local size = gui.AbsoluteSize
		position.x = math.clamp(from.x + dx / math.max(size.X, 1), 0.03, 0.97)
		position.y = math.clamp(from.y + dy / math.max(size.Y, 1), 0.05, 0.95)
		opener.Position = UDim2.fromScale(position.x, position.y)
	end, function(far)
		if far < 8 then
			Window:SetOpen(true)
		else
			pcall(storage.Write, "_toggle", HttpService:JSONEncode(position))
		end
	end)

	local startPos
	-- separate strip so typing or pressing buttons never drags the window
	local strip = make("Frame", { Size = UDim2.new(1, -196, 1, 0), BackgroundTransparency = 1, Active = true }, top)
	draggable(strip, function()
		startPos = main.Position
	end, function(_, dx, dy)
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + dx,
			startPos.Y.Scale, startPos.Y.Offset + dy)
	end)

	connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		scale.Scale = fit()
		main.Position = UDim2.fromScale(0.5, 0.5)
	end)
	connect(UserInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == (options.ToggleKey or Enum.KeyCode.RightShift) then
			Window:SetOpen(not isOpen)
		end
	end)

	---------------------------------------------------------- compact sidebar
	local compactButton = button(side, "Row", { Size = UDim2.fromOffset(28, 28) })
	local compactIcon, compactGlyph, compactProp = icon(compactButton, "panel-left", 15, "|||")
	compactIcon.Position = UDim2.fromScale(0.5, 0.5)
	paint(compactGlyph, compactProp, "Muted")

	local function layout(animate)
		local width = compact and NARROW or WIDE
		local t = animate and 0.25 or 0
		tween(side, { Size = UDim2.new(0, width, 1, 0) }, t)
		tween(content, { Position = UDim2.fromOffset(width, 0), Size = UDim2.new(1, -width, 1, 0) }, t)
		tween(tabList, { Size = UDim2.new(1, -12, 1, compact and -96 or -108) }, t)
		tween(compactButton, { Position = compact and UDim2.new(0, 12, 1, -36)
			or UDim2.new(0, WIDE - 36, 0, 10) }, t)
		title.Visible = not compact
		subtitle.Visible = not compact
		title.Size = UDim2.new(1, -54, 0, 18)
		subtitle.Size = UDim2.new(1, -54, 0, 14)
		profile.Visible = not compact
		for _, tab in ipairs(tabs) do
			tab.text.Visible = not compact
		end
	end
	function Window:SetCompact(value)
		compact = value == true
		layout(true)
	end
	compactButton.Activated:Connect(function()
		Window:SetCompact(not compact)
	end)

	---------------------------------------------------------- search and tabs
	local current
	local function filter()
		if not current then
			return
		end
		local query = search.Text:lower()
		local section, found = nil, false
		for _, entry in ipairs(current.entries) do
			if entry.section then
				if section then
					section.Visible = found
				end
				section, found = entry.frame, false
				if query == "" then
					found = true
				end
			else
				local match = query == "" or entry.name:lower():find(query, 1, true) ~= nil
				entry.frame.Visible = match
				found = found or match
			end
		end
		if section then
			section.Visible = found
		end
	end
	connect(search:GetPropertyChangedSignal("Text"), filter)

	local function selectTab(tab)
		if current == tab then
			return
		end
		search.Text = ""
		current = tab
		heading.Text = tab.name
		for _, other in ipairs(tabs) do
			other.page.Visible = other == tab
		end
		tab.page.Position = UDim2.fromOffset(0, 18)
		tween(tab.page, { Position = UDim2.fromOffset(0, 0) }, 0.25)
		for _, fn in ipairs(refreshers) do
			fn()
		end
		filter()
	end

	---------------------------------------------------------- flags
	local function register(control, flag, kind, apply)
		local base, n = flag, 1
		while controls[flag] do
			n = n + 1
			flag = base .. "_" .. n
		end
		control.Flag, control.Kind, control.Apply = flag, kind, apply
		controls[flag] = control
		table.insert(flagOrder, flag)
		Window.Flags[flag] = control.Value
	end

	local function changed(control, value, callback, silent)
		control.Value = value
		Window.Flags[control.Flag] = value
		if not silent then
			fire(callback, value)
		end
	end

	---------------------------------------------------------- themes and configs
	function Window:SetTheme(name)
		if not Themes[name] then
			return false
		end
		themeName = name
		for key, value in pairs(Themes[name]) do
			palette[key] = value
		end
		repaint()
		return true
	end

	function Window:SetAccent(color)
		palette.Accent = color
		repaint()
	end

	function Window:SaveConfig(name)
		local data = {}
		for flag, control in pairs(controls) do
			local value = control.Value
			if control.Kind == "color" then
				value = { value.R, value.G, value.B }
			end
			data[flag] = value
		end
		return pcall(function()
			storage.Write(cleanName(name), HttpService:JSONEncode(data))
		end)
	end

	function Window:LoadConfig(name)
		local ok, data = pcall(function()
			return HttpService:JSONDecode(storage.Read(cleanName(name)))
		end)
		if not ok or type(data) ~= "table" then
			return false
		end
		-- themes go first so a saved accent color is not overwritten
		for pass = 1, 2 do
			for _, flag in ipairs(flagOrder) do
				local control, value = controls[flag], data[flag]
				if value ~= nil and (control.Kind == "theme") == (pass == 1) then
					pcall(control.Apply, value)
				end
			end
		end
		return true
	end

	function Window:Notify(message, seconds)
		local toast = make("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -40),
			Size = UDim2.fromOffset(240, 32),
			BorderSizePixel = 0,
			Font = Enum.Font.GothamMedium,
			Text = tostring(message),
			TextSize = 13,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundColor3 = palette.Row,
			TextColor3 = palette.Text,
		}, gui)
		round(toast)
		make("UIStroke", { Color = palette.Accent, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, toast)
		tween(toast, { Position = UDim2.new(0.5, 0, 0, 10) }, 0.25)
		task.delay(seconds or 2, function()
			if toast.Parent then
				tween(toast, { Position = UDim2.new(0.5, 0, 0, -40) }, 0.25)
				task.delay(0.3, function()
					toast:Destroy()
				end)
			end
		end)
	end

	local cleaned = false
	local function cleanup()
		if cleaned then
			return
		end
		cleaned = true
		for _, c in ipairs(connections) do
			c:Disconnect()
		end
	end
	gui.Destroying:Connect(cleanup)
	function Window:Destroy()
		cleanup()
		gui:Destroy()
	end

	---------------------------------------------------------- tabs
	function Window:CreateTab(name, iconName)
		local tab = { name = tostring(name), entries = {} }
		local tabButton = button(tabList, "Row", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = #tabs + 1 })
		local tabIcon, glyph, glyphProp = icon(tabButton, iconName or name, 17,
			tostring(name):sub(1, 1):upper())
		tabIcon.Position = UDim2.fromOffset(20, 17)
		tab.text = label(tabButton, name, "Text", {
			Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -42, 1, 0), Visible = not compact,
		})
		tab.page = make("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Visible = false,
		}, pages)
		make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tab.page)
		make("UIPadding", { PaddingRight = UDim.new(0, 8) }, tab.page)

		table.insert(refreshers, function()
			local active = current == tab
			tween(tabButton, { BackgroundTransparency = active and 0 or 1 })
			tween(glyph, { [glyphProp] = active and palette.Accent or palette.Muted })
		end)
		tabButton.BackgroundTransparency = 1
		glyph[glyphProp] = palette.Muted
		table.insert(tabs, tab)
		tabButton.Activated:Connect(function()
			selectTab(tab)
		end)
		if not current then
			selectTab(tab)
		end

		local Tab = {}

		local function row(height, entryName, isSection)
			local f = make("Frame", {
				Size = UDim2.new(1, 0, 0, height),
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = #tab.entries + 1,
			}, tab.page)
			round(f)
			if isSection then
				f.BackgroundTransparency = 1
			else
				paint(f, "BackgroundColor3", "Row")
			end
			table.insert(tab.entries, { frame = f, name = tostring(entryName), section = isSection })
			return f
		end

		local function flagFor(o)
			return o.Flag or (tab.name .. "/" .. tostring(o.Name))
		end

		local function nameLabel(f, str, reserve)
			return label(f, str, "Text", {
				Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -(reserve + 16), 0, 36),
			})
		end

		function Tab:CreateSection(str)
			local f = row(22, str, true)
			label(f, str, "Muted", { Size = UDim2.fromScale(1, 1), TextSize = 12 })
		end

		function Tab:CreateButton(o)
			local f = row(36, o.Name)
			local b = button(f, "Row", { Size = UDim2.fromScale(1, 1), Text = tostring(o.Name) })
			b.Activated:Connect(function()
				b.BackgroundColor3 = palette.Accent
				tween(b, { BackgroundColor3 = palette.Row }, 0.4)
				fire(o.Callback)
			end)
		end

		function Tab:CreateToggle(o)
			local f = row(36, o.Name)
			nameLabel(f, o.Name, 44)
			local track = make("Frame", {
				Position = UDim2.new(1, -46, 0, 9), Size = UDim2.fromOffset(34, 18), BorderSizePixel = 0,
			}, f)
			round(track, 9)
			local knob = make("Frame", {
				Size = UDim2.fromOffset(14, 14), BorderSizePixel = 0, BackgroundColor3 = rgb(255, 255, 255),
			}, track)
			round(knob, 7)
			local hit = button(f, "Row", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })

			local control = { Value = o.Default == true }
			local function draw()
				tween(track, { BackgroundColor3 = control.Value and palette.Accent or palette.Edge })
				tween(knob, { Position = UDim2.fromOffset(control.Value and 18 or 2, 2) })
			end
			function control:Set(value)
				if type(value) ~= "boolean" then
					return
				end
				changed(control, value, o.Callback)
				draw()
			end
			register(control, flagFor(o), "toggle", function(v) control:Set(v) end)
			table.insert(refreshers, draw)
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
			assert(step > 0, "Slider Increment must be above 0")

			local f = row(50, o.Name)
			label(f, o.Name, "Text", { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -100, 0, 18) })
			local readout = label(f, "", "Muted", {
				Position = UDim2.new(1, -86, 0, 7), Size = UDim2.fromOffset(74, 18),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			local track = make("Frame", {
				Position = UDim2.fromOffset(14, 35), Size = UDim2.new(1, -28, 0, 5), BorderSizePixel = 0,
			}, f)
			paint(track, "BackgroundColor3", "Edge")
			round(track, 3)
			local fill = make("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, track)
			paint(fill, "BackgroundColor3", "Accent")
			round(fill, 3)
			local knob = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromOffset(11, 11), BorderSizePixel = 0, BackgroundColor3 = rgb(255, 255, 255),
			}, fill)
			round(knob, 6)
			local hit = make("Frame", {
				Position = UDim2.fromOffset(6, 26), Size = UDim2.new(1, -12, 0, 24),
				BackgroundTransparency = 1, Active = true,
			}, f)

			local control = {}
			local function apply(raw, silent)
				local v = min + math.floor((raw - min) / step + 0.5) * step
				v = math.clamp(tonumber(string.format("%.4f", v)), min, max)
				if v == control.Value then
					return
				end
				changed(control, v, o.Callback, silent or not control.Flag)
				readout.Text = tostring(v) .. (o.Suffix or "")
				tween(fill, { Size = UDim2.fromScale((v - min) / (max - min), 1) }, 0.08)
			end
			function control:Set(value)
				if type(value) == "number" then
					apply(value)
				end
			end
			-- set the starting value without firing the callback
			control.Flag = false
			apply(math.clamp(o.Default or min, min, max), true)
			register(control, flagFor(o), "slider", function(v) control:Set(v) end)

			local function fromX(input)
				local alpha = (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
				apply(min + math.clamp(alpha, 0, 1) * (max - min))
			end
			draggable(hit, function(input)
				tab.page.ScrollingEnabled = false
				fromX(input)
			end, fromX, function()
				tab.page.ScrollingEnabled = true
			end)
			return control
		end

		function Tab:CreateDropdown(o)
			local choices = o.Options or {}
			local f = row(36, o.Name)
			nameLabel(f, o.Name, 150)
			local picked = label(f, "", "Muted", {
				Position = UDim2.new(1, -160, 0, 0), Size = UDim2.fromOffset(130, 36),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			local arrow = label(f, "v", "Muted", {
				Position = UDim2.new(1, -24, 0, 10), Size = UDim2.fromOffset(16, 16),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			local header = button(f, "Row", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 })
			local height = math.min(#choices * 30, 120)
			local list = make("ScrollingFrame", {
				Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -16, 0, height),
				BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
				CanvasSize = UDim2.fromOffset(0, #choices * 30), Visible = false,
			}, f)

			local control = { Value = o.Default or choices[1] }
			local open, mine = false, 0
			local items = {}
			local function draw()
				picked.Text = tostring(control.Value or "-")
				for value, item in pairs(items) do
					tween(item, { BackgroundColor3 = value == control.Value and palette.Edge or palette.Base })
				end
			end
			local function setOpen(value)
				open = value
				mine = mine + 1
				local this = mine
				if open then
					list.Visible = true
				else
					task.delay(0.2, function()
						if this == mine then
							list.Visible = false
						end
					end)
				end
				tween(arrow, { Rotation = open and 180 or 0 })
				tween(f, { Size = UDim2.new(1, 0, 0, open and 44 + height or 36) }, 0.2)
			end
			function control:Set(value)
				if not table.find(choices, value) then
					return
				end
				changed(control, value, o.Callback)
				draw()
			end
			for i, choice in ipairs(choices) do
				local item = button(list, "Base", {
					Text = tostring(choice), Position = UDim2.fromOffset(0, (i - 1) * 30),
					Size = UDim2.new(1, -4, 0, 26),
				})
				items[choice] = item
				item.Activated:Connect(function()
					setOpen(false)
					control:Set(choice)
				end)
			end
			header.Activated:Connect(function()
				setOpen(not open)
			end)
			register(control, flagFor(o), o.Kind or "dropdown", function(v) control:Set(v) end)
			table.insert(refreshers, draw)
			draw()
			return control
		end

		function Tab:CreateSelector(o)
			local choices = o.Options or {}
			assert(#choices > 0, "Selector needs Options")
			local f = row(64, o.Name)
			nameLabel(f, o.Name, 0).Size = UDim2.new(1, -24, 0, 30)
			local bar = make("Frame", {
				Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -16, 0, 26), BorderSizePixel = 0,
			}, f)
			paint(bar, "BackgroundColor3", "Base")
			round(bar)
			local marker = make("Frame", { Size = UDim2.fromScale(1 / #choices, 1), BorderSizePixel = 0 }, bar)
			paint(marker, "BackgroundColor3", "Edge")
			round(marker)

			local control = { Value = table.find(choices, o.Default) and o.Default or choices[1] }
			local function draw()
				local index = table.find(choices, control.Value) or 1
				tween(marker, { Position = UDim2.fromScale((index - 1) / #choices, 0) })
			end
			function control:Set(value)
				if not table.find(choices, value) then
					return
				end
				changed(control, value, o.Callback)
				draw()
			end
			for i, choice in ipairs(choices) do
				local item = button(bar, "Row", {
					Text = tostring(choice), BackgroundTransparency = 1, TextSize = 12,
					Position = UDim2.fromScale((i - 1) / #choices, 0),
					Size = UDim2.fromScale(1 / #choices, 1),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				item.Activated:Connect(function()
					control:Set(choice)
				end)
			end
			register(control, flagFor(o), o.Kind or "selector", function(v) control:Set(v) end)
			draw()
			return control
		end

		function Tab:CreateInput(o)
			local f = row(36, o.Name)
			nameLabel(f, o.Name, 160)
			local box = make("TextBox", {
				Position = UDim2.new(1, -158, 0, 5), Size = UDim2.fromOffset(150, 26),
				BorderSizePixel = 0, ClearTextOnFocus = false, Font = Enum.Font.Gotham,
				PlaceholderText = o.Placeholder or "Type here", Text = tostring(o.Default or ""),
				TextSize = 12, ClipsDescendants = true,
			}, f)
			round(box, 6)
			make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
			paint(box, "BackgroundColor3", "Base")
			paint(box, "TextColor3", "Text")
			paint(box, "PlaceholderColor3", "Muted")

			local control = { Value = box.Text }
			function control:Set(value)
				value = tostring(value)
				if o.Numeric and value ~= "" and not tonumber(value) then
					box.Text = control.Value
					return
				end
				box.Text = value
				changed(control, value, o.Callback)
			end
			register(control, flagFor(o), "input", function(v) control:Set(v) end)
			box.FocusLost:Connect(function()
				if box.Text ~= control.Value then
					control:Set(box.Text)
				end
			end)
			return control
		end

		function Tab:CreateColorPicker(o)
			local f = row(36, o.Name)
			nameLabel(f, o.Name, 44)
			local swatch = make("Frame", {
				Position = UDim2.new(1, -40, 0, 9), Size = UDim2.fromOffset(28, 18), BorderSizePixel = 0,
			}, f)
			round(swatch, 5)
			local header = button(f, "Row", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 })

			local square = make("Frame", {
				Position = UDim2.fromOffset(12, 42), Size = UDim2.new(1, -60, 0, 100),
				BorderSizePixel = 0, Active = true, Visible = false,
			}, f)
			local function shade(color, rotation, a, b)
				local layer = make("Frame", {
					Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = color,
				}, square)
				make("UIGradient", {
					Rotation = rotation,
					Transparency = NumberSequence.new(a, b),
				}, layer)
			end
			shade(rgb(255, 255, 255), 0, 0, 1)
			shade(rgb(0, 0, 0), 90, 1, 0)
			local cursor = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(9, 9),
				BackgroundTransparency = 1, ZIndex = 3,
			}, square)
			round(cursor, 5)
			make("UIStroke", { Color = rgb(255, 255, 255), Thickness = 2 }, cursor)

			local hueBar = make("Frame", {
				Position = UDim2.new(1, -36, 0, 42), Size = UDim2.fromOffset(20, 100),
				BorderSizePixel = 0, Active = true, BackgroundColor3 = rgb(255, 255, 255), Visible = false,
			}, f)
			local keys = {}
			for i = 0, 6 do
				table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1)))
			end
			make("UIGradient", { Rotation = 90, Color = ColorSequence.new(keys) }, hueBar)
			local hueMark = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 3),
				BorderSizePixel = 0, BackgroundColor3 = rgb(255, 255, 255),
			}, hueBar)

			local control = { Value = o.Default or palette.Accent }
			local h, s, v = Color3.toHSV(control.Value)
			local function draw()
				swatch.BackgroundColor3 = control.Value
				square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				cursor.Position = UDim2.fromScale(s, 1 - v)
				hueMark.Position = UDim2.fromScale(0.5, h)
			end
			local function update()
				changed(control, Color3.fromHSV(h, s, v), o.Callback)
				draw()
			end
			function control:Set(color)
				-- configs store colors as {r, g, b}
				if type(color) == "table" and tonumber(color[1]) then
					color = Color3.new(color[1], color[2], color[3])
				end
				if typeof(color) ~= "Color3" then
					return
				end
				h, s, v = Color3.toHSV(color)
				changed(control, color, o.Callback)
				draw()
			end

			local function alpha(input, frame, axis)
				return math.clamp((input.Position[axis] - frame.AbsolutePosition[axis])
					/ math.max(frame.AbsoluteSize[axis], 1), 0, 1)
			end
			local function pickSquare(input)
				s, v = alpha(input, square, "X"), 1 - alpha(input, square, "Y")
				update()
			end
			local function pickHue(input)
				h = alpha(input, hueBar, "Y")
				update()
			end
			local function release()
				tab.page.ScrollingEnabled = true
			end
			draggable(square, function(input)
				tab.page.ScrollingEnabled = false
				pickSquare(input)
			end, pickSquare, release)
			draggable(hueBar, function(input)
				tab.page.ScrollingEnabled = false
				pickHue(input)
			end, pickHue, release)

			local open, mine = false, 0
			header.Activated:Connect(function()
				open = not open
				mine = mine + 1
				local this = mine
				if open then
					square.Visible, hueBar.Visible = true, true
				else
					task.delay(0.2, function()
						if this == mine then
							square.Visible, hueBar.Visible = false, false
						end
					end)
				end
				tween(f, { Size = UDim2.new(1, 0, 0, open and 152 or 36) }, 0.2)
			end)
			register(control, flagFor(o), o.Kind or "color", function(c) control:Set(c) end)
			draw()
			return control
		end

		-- ready-made blocks, only built when you call them
		function Tab:CreateThemeManager()
			Tab:CreateSection("Theme")
			local accent
			local preset = Tab:CreateSelector({
				Name = "Preset", Options = THEME_ORDER, Default = themeName,
				Flag = "_theme", Kind = "theme",
				Callback = function() end,
			})
			accent = Tab:CreateColorPicker({
				Name = "Accent color", Default = palette.Accent, Flag = "_accent",
				Callback = function(color)
					Window:SetAccent(color)
				end,
			})
			-- apply presets immediately, then sync the accent picker
			local setPreset = preset.Set
			function preset:Set(name)
				if Window:SetTheme(name) then
					setPreset(preset, name)
					accent:Set(palette.Accent)
				end
			end
		end

		function Tab:CreateConfigSaver()
			Tab:CreateSection("Configs")
			-- kept out of saved data so loading never renames the slot
			local slot = "default"
			local f = row(36, "Config name")
			nameLabel(f, "Config name", 160)
			local box = make("TextBox", {
				Position = UDim2.new(1, -158, 0, 5), Size = UDim2.fromOffset(150, 26),
				BorderSizePixel = 0, ClearTextOnFocus = false, Font = Enum.Font.Gotham,
				Text = slot, PlaceholderText = "default", TextSize = 12,
			}, f)
			round(box, 6)
			make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
			paint(box, "BackgroundColor3", "Base")
			paint(box, "TextColor3", "Text")
			paint(box, "PlaceholderColor3", "Muted")
			box:GetPropertyChangedSignal("Text"):Connect(function()
				slot = box.Text
			end)
			Tab:CreateButton({ Name = "Save config", Callback = function()
				local ok = Window:SaveConfig(slot)
				local where = storage.Persistent == false and " (this session only)" or ""
				Window:Notify(ok and ("Saved" .. where) or "Could not save")
			end })
			Tab:CreateButton({ Name = "Load config", Callback = function()
				Window:Notify(Window:LoadConfig(slot) and "Loaded" or "No saved config with that name")
			end })
		end

		return Tab
	end

	layout(false)
	scale.Scale = fit() * 0.85
	tween(scale, { Scale = fit() }, 0.3, Enum.EasingStyle.Back)
	return Window
end

return Library
