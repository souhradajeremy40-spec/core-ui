--[[
    CORE UI + STARTER HUB
    One-file reusable Roblox UI library and example hub, styled after the
    author's Core Basketball Legends menu.

    Upload this single file to a public GitHub repository. To run it:
        loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/USER/REPOSITORY/main/CoreUI.lua"
        ))()

    Running this file creates the starter hub at the bottom of the script.
    Add your tabs and controls in that STARTER HUB block. The returned
    Library table can also be used to create more windows.

    Window and tab:
        local Hub = CoreUI:CreateWindow({
            Title = "My Hub",
            Subtitle = "Reusable script menu",
            ToggleKey = Enum.KeyCode.F4,
            Size = UDim2.fromOffset(820, 540),
            Theme = "Royal Purple",
            BackgroundStyle = "Velvet Nebula",
            BackgroundEffects = true,
            LogoWatermark = true,
        })
        local Tab = Hub:CreateTab("Main", "⚡")
        local Card = Tab:AddCard("Player")

    Legacy-style controls (card, label, default, callback):
        Tab:AddButton(Card, "Click me", function() print("Clicked") end)
        Tab:AddToggle(Card, "Enabled", false, function(on) print(on) end)
        Tab:AddSlider(Card, "Amount", 0, 100, 25, 0, "%", function(value) end)
        Tab:AddDropdown(Card, "Mode", {"One", "Two"}, "One", function(value) end)
        Tab:AddKeyPicker(Card, "Action key", Enum.KeyCode.G, "Toggle",
            function(key, active) end)
        Tab:AddInput(Card, "Name", "Type here...", function(text) end)
        Tab:AddTip(Card, "Helpful note", false)

    Section-style controls:
        local Section = Tab:CreateSection("Player")
        Section:CreateButton({Name = "Click", Callback = function() end})
        Section:CreateToggle({Name = "Enabled", Default = false,
            Callback = function(on) end})
        Section:CreateSlider({Name = "Speed", Min = 0, Max = 100,
            Default = 16, Callback = function(value) end})

    Handles:
        Toggle:Get() / Toggle:Set(value, silent?)
        Slider:Get() / Slider:Set(value, silent?)
        Dropdown:Get() / Dropdown:Set(value, silent?) / Dropdown:Refresh(list)
        Keybind:Get() / Keybind:Set(Enum.KeyCode)
        Input:Get() / Input:Set(text)
        Label:SetText(text) / Label:SetColor(color)

    Window methods:
        Hub:Toggle(visible?) / Hub:Destroy() / Hub:SetTitle(title)
        Hub:SetAccent(Color3) / Hub:SetTheme(themeName)
        Hub:SetBackgroundStyle(styleName) / Hub:SetBackgroundEffectsEnabled(enabled)
        Hub:SetLogoWatermarkEnabled(enabled)
        Hub:SetScale(scale) / Hub:SetToggleKey(Enum.KeyCode)
        Hub:SetToggleKey(Enum.KeyCode) / Hub:Notify(options)
        Hub:ShowLoadingScreen({Duration = 2.5, Stages = {...}})
        -- CreateWindow option: LoadingScreen = false, or a table of loading-screen options.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local LocalPlayer = Players.LocalPlayer
local CORE_LOGO_IMAGE = "rbxthumb://type=Asset&id=139446870607335&w=480&h=270"
local Library = {}
local Windows = {}

local ThemePresets = {
	["Neon Indigo"] = {
		Accent = Color3.fromRGB(99, 102, 241),
		AccentLight = Color3.fromRGB(167, 139, 250),
		AccentCyan = Color3.fromRGB(125, 211, 252),
		Background = Color3.fromRGB(8, 9, 17),
		Sidebar = Color3.fromRGB(13, 15, 27),
		Card = Color3.fromRGB(19, 21, 37),
		CardBorder = Color3.fromRGB(38, 42, 68),
		Border = Color3.fromRGB(48, 52, 82),
		Text = Color3.fromRGB(245, 245, 255),
		SubText = Color3.fromRGB(151, 156, 184),
	},
	["Cyber Cyan"] = {
		Accent = Color3.fromRGB(6, 182, 212),
		AccentLight = Color3.fromRGB(165, 243, 252),
		AccentCyan = Color3.fromRGB(103, 232, 249),
		Background = Color3.fromRGB(10, 14, 19),
		Sidebar = Color3.fromRGB(14, 22, 30),
		Card = Color3.fromRGB(14, 22, 30),
		CardBorder = Color3.fromRGB(24, 48, 62),
		Border = Color3.fromRGB(35, 78, 100),
		Text = Color3.fromRGB(240, 250, 255),
		SubText = Color3.fromRGB(135, 165, 180),
	},
	["Crimson Red"] = {
		Accent = Color3.fromRGB(239, 68, 68),
		AccentLight = Color3.fromRGB(254, 202, 202),
		AccentCyan = Color3.fromRGB(252, 165, 165),
		Background = Color3.fromRGB(18, 11, 14),
		Sidebar = Color3.fromRGB(28, 16, 20),
		Card = Color3.fromRGB(28, 16, 20),
		CardBorder = Color3.fromRGB(58, 26, 32),
		Border = Color3.fromRGB(90, 35, 45),
		Text = Color3.fromRGB(255, 242, 242),
		SubText = Color3.fromRGB(180, 140, 145),
	},
	["Toxic Emerald"] = {
		Accent = Color3.fromRGB(16, 185, 129),
		AccentLight = Color3.fromRGB(167, 243, 208),
		AccentCyan = Color3.fromRGB(110, 231, 183),
		Background = Color3.fromRGB(10, 18, 15),
		Sidebar = Color3.fromRGB(14, 26, 22),
		Card = Color3.fromRGB(14, 26, 22),
		CardBorder = Color3.fromRGB(24, 52, 40),
		Border = Color3.fromRGB(32, 85, 62),
		Text = Color3.fromRGB(240, 255, 248),
		SubText = Color3.fromRGB(135, 175, 155),
	},
	["Royal Purple"] = {
		Accent = Color3.fromRGB(151, 71, 245),
		AccentLight = Color3.fromRGB(219, 194, 255),
		AccentCyan = Color3.fromRGB(188, 143, 255),
		Background = Color3.fromRGB(9, 6, 16),
		Sidebar = Color3.fromRGB(15, 10, 25),
		Card = Color3.fromRGB(23, 16, 36),
		CardBorder = Color3.fromRGB(48, 31, 74),
		Border = Color3.fromRGB(61, 43, 88),
		Text = Color3.fromRGB(248, 243, 255),
		SubText = Color3.fromRGB(171, 153, 196),
	},
	["Sunset Amber"] = {
		Accent = Color3.fromRGB(245, 158, 11),
		AccentLight = Color3.fromRGB(254, 243, 199),
		AccentCyan = Color3.fromRGB(252, 211, 77),
		Background = Color3.fromRGB(19, 15, 10),
		Sidebar = Color3.fromRGB(28, 22, 14),
		Card = Color3.fromRGB(28, 22, 14),
		CardBorder = Color3.fromRGB(56, 42, 22),
		Border = Color3.fromRGB(90, 68, 25),
		Text = Color3.fromRGB(255, 250, 235),
		SubText = Color3.fromRGB(185, 160, 115),
	},
	["Monochrome Stealth"] = {
		Accent = Color3.fromRGB(220, 220, 230),
		AccentLight = Color3.fromRGB(255, 255, 255),
		AccentCyan = Color3.fromRGB(180, 180, 195),
		Background = Color3.fromRGB(12, 12, 15),
		Sidebar = Color3.fromRGB(20, 20, 24),
		Card = Color3.fromRGB(20, 20, 24),
		CardBorder = Color3.fromRGB(42, 42, 48),
		Border = Color3.fromRGB(68, 68, 76),
		Text = Color3.fromRGB(245, 245, 248),
		SubText = Color3.fromRGB(155, 155, 165),
	},
	["Obsidian Gold"] = {
		Accent = Color3.fromRGB(204, 169, 82),
		AccentLight = Color3.fromRGB(244, 221, 157),
		AccentCyan = Color3.fromRGB(221, 202, 149),
		Background = Color3.fromRGB(9, 10, 13),
		Sidebar = Color3.fromRGB(16, 16, 19),
		Card = Color3.fromRGB(23, 23, 27),
		CardBorder = Color3.fromRGB(57, 49, 32),
		Border = Color3.fromRGB(57, 54, 46),
		Text = Color3.fromRGB(248, 245, 237),
		SubText = Color3.fromRGB(166, 162, 151),
	},
	["Sapphire Royale"] = {
		Accent = Color3.fromRGB(86, 145, 226),
		AccentLight = Color3.fromRGB(177, 210, 255),
		AccentCyan = Color3.fromRGB(116, 199, 236),
		Background = Color3.fromRGB(7, 11, 19),
		Sidebar = Color3.fromRGB(12, 18, 30),
		Card = Color3.fromRGB(17, 25, 39),
		CardBorder = Color3.fromRGB(34, 54, 82),
		Border = Color3.fromRGB(43, 62, 89),
		Text = Color3.fromRGB(240, 246, 255),
		SubText = Color3.fromRGB(145, 164, 191),
	},
	["Rosewood Luxe"] = {
		Accent = Color3.fromRGB(196, 116, 133),
		AccentLight = Color3.fromRGB(242, 190, 197),
		AccentCyan = Color3.fromRGB(216, 159, 173),
		Background = Color3.fromRGB(17, 10, 15),
		Sidebar = Color3.fromRGB(25, 15, 21),
		Card = Color3.fromRGB(34, 20, 28),
		CardBorder = Color3.fromRGB(68, 38, 51),
		Border = Color3.fromRGB(77, 47, 59),
		Text = Color3.fromRGB(251, 241, 245),
		SubText = Color3.fromRGB(183, 151, 164),
	},
	["Emerald Velvet"] = {
		Accent = Color3.fromRGB(105, 178, 135),
		AccentLight = Color3.fromRGB(190, 230, 202),
		AccentCyan = Color3.fromRGB(137, 211, 191),
		Background = Color3.fromRGB(7, 14, 12),
		Sidebar = Color3.fromRGB(12, 21, 18),
		Card = Color3.fromRGB(17, 29, 24),
		CardBorder = Color3.fromRGB(35, 62, 48),
		Border = Color3.fromRGB(43, 69, 55),
		Text = Color3.fromRGB(240, 249, 242),
		SubText = Color3.fromRGB(145, 174, 155),
	},
}

local BackdropPresets = {
	["Aurora Veil"] = {
		Wash = Color3.fromRGB(23, 27, 49),
		OrbColors = {
			Color3.fromRGB(113, 91, 214),
			Color3.fromRGB(63, 180, 214),
			Color3.fromRGB(112, 113, 233),
		},
		DotColor = Color3.fromRGB(174, 196, 255),
	},
	["Champagne Haze"] = {
		Wash = Color3.fromRGB(43, 31, 25),
		OrbColors = {
			Color3.fromRGB(207, 159, 73),
			Color3.fromRGB(191, 111, 92),
			Color3.fromRGB(220, 198, 142),
		},
		DotColor = Color3.fromRGB(250, 220, 159),
	},
	["Velvet Nebula"] = {
		Wash = Color3.fromRGB(35, 22, 46),
		OrbColors = {
			Color3.fromRGB(154, 83, 211),
			Color3.fromRGB(95, 106, 226),
			Color3.fromRGB(210, 91, 169),
		},
		DotColor = Color3.fromRGB(224, 185, 255),
	},
	["Arctic Glass"] = {
		Wash = Color3.fromRGB(20, 38, 49),
		OrbColors = {
			Color3.fromRGB(69, 169, 214),
			Color3.fromRGB(110, 211, 222),
			Color3.fromRGB(104, 132, 224),
		},
		DotColor = Color3.fromRGB(181, 232, 255),
	},
}

local function CopyTheme(theme)
	local result = {}
	for key, value in pairs(theme) do
		result[key] = value
	end
	return result
end

local function Make(className, properties, parent)
	local object = Instance.new(className)
	for property, value in pairs(properties or {}) do
		object[property] = value
	end
	object.Parent = parent
	return object
end

local function Corner(parent, radius)
	return Make("UICorner", {
		CornerRadius = UDim.new(0, radius or 8),
	}, parent)
end

local function Stroke(parent, color, thickness)
	return Make("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
	}, parent)
end

local function NewLabel(parent, text, size, color, font)
	return Make("TextLabel", {
		BackgroundTransparency = 1,
		Text = text or "",
		TextColor3 = color or Color3.new(1, 1, 1),
		Font = font or Enum.Font.GothamMedium,
		TextSize = size or 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, parent)
end

local function NewButton(parent, text, theme)
	local button = Make("TextButton", {
		BackgroundColor3 = theme.Card,
		BorderSizePixel = 0,
		Text = text or "",
		TextColor3 = theme.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		AutoButtonColor = false,
	}, parent)
	Corner(button, 9)
	return button
end

local function Invoke(callback, ...)
	if type(callback) ~= "function" then
		return
	end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(function()
			callback(table.unpack(args, 1, args.n))
		end)
		if not ok then
			warn("[CoreUI] Callback failed: " .. tostring(err))
		end
	end)
end

local function GetGuiParent()
	if not LocalPlayer then
		error("CoreUI must be loaded on the client.")
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function AddConnection(window, signal, callback)
	local connection = signal:Connect(callback)
	table.insert(window.Connections, connection)
	return connection
end

local function RegisterThemeObject(window, object, property, themeKey)
	table.insert(window.ThemeObjects, {
		Object = object,
		Property = property,
		ThemeKey = themeKey,
	})
	object[property] = window.Theme[themeKey]
end

local function ApplyTheme(window, theme)
	window.Theme = CopyTheme(theme)
	for index = #window.ThemeObjects, 1, -1 do
		local entry = window.ThemeObjects[index]
		if entry.Object.Parent then
			entry.Object[entry.Property] = window.Theme[entry.ThemeKey]
		else
			table.remove(window.ThemeObjects, index)
		end
	end
	for _, update in ipairs(window.ThemeUpdaters) do
		update()
	end
end

local function AddPadding(parent, top, bottom, left, right)
	return Make("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
		PaddingRight = UDim.new(0, right or 0),
	}, parent)
end

local function CreateNotification(window, options)
	options = options or {}
	local parent = window.Gui.Parent
	if not parent then
		return
	end

	local notificationGui = parent:FindFirstChild("CoreUINotifications")
	if not notificationGui then
		notificationGui = Make("ScreenGui", {
			Name = "CoreUINotifications",
			ResetOnSpawn = false,
			DisplayOrder = 1000,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, parent)
		local container = Make("Frame", {
			Name = "Container",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -18, 1, -18),
			Size = UDim2.fromOffset(330, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, notificationGui)
		Make("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, container)
	end

	local container = notificationGui:FindFirstChild("Container")
	if not container then
		return
	end

	local card = Make("Frame", {
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundColor3 = window.Theme.Card,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = math.floor(os.clock() * 1000),
	}, container)
	Corner(card, 11)
	Stroke(card, window.Theme.CardBorder)

	local accentBar = Make("Frame", {
		Size = UDim2.new(0, 4, 1, -16),
		Position = UDim2.fromOffset(8, 8),
		BackgroundColor3 = options.Accent or window.Theme.Accent,
		BorderSizePixel = 0,
	}, card)
	Corner(accentBar, 2)

	local title = NewLabel(card, options.Title or "Notification", 13, window.Theme.Text, Enum.Font.GothamBold)
	title.Position = UDim2.fromOffset(22, 8)
	title.Size = UDim2.new(1, -32, 0, 20)

	local message = NewLabel(card, options.Text or options.Content or "", 11, window.Theme.SubText)
	message.Position = UDim2.fromOffset(22, 31)
	message.Size = UDim2.new(1, -32, 0, 28)
	message.TextWrapped = true
	message.TextYAlignment = Enum.TextYAlignment.Top

	card.Position = UDim2.new(1, 20, 0, 0)
	TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 0, 0, 0),
	}):Play()

	task.delay(options.Duration or 3, function()
		if not card.Parent then
			return
		end
		local tween = TweenService:Create(card, TweenInfo.new(0.2), {
			Position = UDim2.new(1, 20, 0, 0),
		})
		tween.Completed:Connect(function()
			if card.Parent then
				card:Destroy()
			end
		end)
		tween:Play()
	end)
end

function Library:GetThemes()
	local names = {}
	for name in pairs(ThemePresets) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function Library:GetBackgroundStyles()
	local names = {}
	for name in pairs(BackdropPresets) do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function Library:CreateWindow(options)
	options = options or {}
	local windowTitle = options.Title or options.Name or "CORE HUB"
	local subtitle = options.Subtitle or "Universal Script Hub"
	local themeName = options.Theme or "Royal Purple"
	local baseTheme = ThemePresets[themeName] or ThemePresets["Royal Purple"]
	local window = {
		Tabs = {},
		Connections = {},
		ThemeObjects = {},
		ThemeUpdaters = {},
		Keybinds = {},
		Tweens = {},
		Visible = true,
		ThemeName = themeName,
		Theme = CopyTheme(baseTheme),
		ToggleKey = options.ToggleKey or Enum.KeyCode.F4,
		BackgroundStyle = BackdropPresets[options.BackgroundStyle] and options.BackgroundStyle or "Velvet Nebula",
		BackgroundEffectsEnabled = options.BackgroundEffects ~= false,
		LogoWatermark = options.LogoWatermark ~= false,
		ScaleValue = 1,
		BackgroundOrbs = {},
		BackgroundDots = {},
		ListeningBinding = nil,
		Destroyed = false,
	}

	if options.Accent then
		window.Theme.Accent = options.Accent
	end

	local guiName = "CoreUI_" .. tostring(windowTitle):gsub("[^%w_]", "")
	local guiParent = GetGuiParent()
	for _, existingGui in ipairs(guiParent:GetChildren()) do
		if existingGui:IsA("ScreenGui") and existingGui.Name == guiName then
			existingGui:Destroy()
		end
	end

	local gui = Make("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		DisplayOrder = 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, guiParent)
	window.Gui = gui

	local frame = Make("Frame", {
		Name = "MainFrame",
		Size = options.Size or UDim2.fromOffset(820, 540),
		Position = options.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = window.Theme.Background,
		BorderSizePixel = 0,
		Active = true,
		ClipsDescendants = true,
		Visible = options.LoadingScreen == false,
	}, gui)
	window.Frame = frame
	RegisterThemeObject(window, frame, "BackgroundColor3", "Background")
	Corner(frame, 20)

	local logoBackdrop = Make("ImageLabel", {
		Name = "CoreLogoWatermark",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = CORE_LOGO_IMAGE,
		ImageTransparency = 0.96,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 1,
		Visible = window.LogoWatermark,
	}, frame)
	Corner(logoBackdrop, 20)
	window.LogoBackdrop = logoBackdrop

	local outline = Stroke(frame, window.Theme.Accent, 1.5)
	RegisterThemeObject(window, outline, "Color", "Accent")
	outline.Transparency = 0.12
	local softOutline = Stroke(frame, window.Theme.Accent, 4)
	softOutline.Transparency = 0.78
	RegisterThemeObject(window, softOutline, "Color", "Accent")

	local backgroundGradient = Make("UIGradient", {
		Color = ColorSequence.new(
			window.Theme.Background,
			(BackdropPresets[window.BackgroundStyle] or BackdropPresets["Velvet Nebula"]).Wash
		),
		Rotation = 35,
	}, frame)
	table.insert(window.ThemeUpdaters, function()
		if backgroundGradient.Parent then
			local backdrop = BackdropPresets[window.BackgroundStyle] or BackdropPresets["Velvet Nebula"]
			backgroundGradient.Color = ColorSequence.new(window.Theme.Background, backdrop.Wash)
		end
	end)
	local backgroundGradientTween = TweenService:Create(
		backgroundGradient,
		TweenInfo.new(24, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
		{Rotation = 395}
	)
	backgroundGradientTween:Play()
	table.insert(window.Tweens, backgroundGradientTween)
	local outlineGradient = Make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, window.Theme.Accent),
			ColorSequenceKeypoint.new(0.5, window.Theme.AccentCyan),
			ColorSequenceKeypoint.new(1, window.Theme.AccentLight),
		}),
	}, outline)
	table.insert(window.ThemeUpdaters, function()
		if outlineGradient.Parent then
			outlineGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, window.Theme.Accent),
				ColorSequenceKeypoint.new(0.5, window.Theme.AccentCyan),
				ColorSequenceKeypoint.new(1, window.Theme.AccentLight),
			})
		end
	end)
	local gradientTween = TweenService:Create(
		outlineGradient,
		TweenInfo.new(8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
		{Rotation = 360}
	)
	gradientTween:Play()
	table.insert(window.Tweens, gradientTween)

	local scale = Make("UIScale", {Scale = 0.94}, frame)
	window.Scale = scale
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()

	local sheen = Make("Frame", {
		Name = "GlassSheen",
		Size = UDim2.new(2, 0, 2, 0),
		Position = UDim2.new(-0.5, 0, -0.5, 0),
		BackgroundTransparency = 0.96,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 0,
	}, frame)
	local sheenGradient = Make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(147, 197, 253)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 0.98),
			NumberSequenceKeypoint.new(0.5, 0.84),
			NumberSequenceKeypoint.new(0.55, 0.98),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 45,
	}, sheen)
	local sheenGradientTween = TweenService:Create(
		sheenGradient,
		TweenInfo.new(8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{Offset = Vector2.new(0.65, 0.65)}
	)
	sheenGradientTween:Play()
	table.insert(window.Tweens, sheenGradientTween)

	for index = 1, 12 do
		local backdrop = BackdropPresets[window.BackgroundStyle] or BackdropPresets["Velvet Nebula"]
		local dot = Make("Frame", {
			Name = "AmbientDot",
			Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)),
			Position = UDim2.fromScale(math.random(), math.random()),
			BackgroundColor3 = backdrop.DotColor,
			BackgroundTransparency = math.random(70, 88) / 100,
			BorderSizePixel = 0,
			ZIndex = 0,
			Visible = window.BackgroundEffectsEnabled,
		}, frame)
		Corner(dot, 5)
		table.insert(window.BackgroundDots, dot)
		table.insert(window.ThemeUpdaters, function()
			if dot.Parent then
				local currentBackdrop = BackdropPresets[window.BackgroundStyle] or BackdropPresets["Velvet Nebula"]
				dot.BackgroundColor3 = currentBackdrop.DotColor
			end
		end)
	end

	for index = 1, 3 do
		local backdrop = BackdropPresets[window.BackgroundStyle] or BackdropPresets["Velvet Nebula"]
		local orb = Make("Frame", {
			Name = "AmbientGlow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(index == 1 and 260 or 210, index == 1 and 260 or 210),
			Position = UDim2.fromScale(index == 1 and 0.14 or (index == 2 and 0.84 or 0.58), index == 1 and 0.18 or (index == 2 and 0.78 or 0.28)),
			BackgroundColor3 = backdrop.OrbColors[index],
			BackgroundTransparency = 0.94,
			BorderSizePixel = 0,
			ZIndex = 0,
			Visible = window.BackgroundEffectsEnabled,
		}, frame)
		Corner(orb, 140)
		local orbGradient = Make("UIGradient", {
			Rotation = 35 + (index * 27),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(0.5, 0.78),
				NumberSequenceKeypoint.new(1, 0.15),
			}),
		}, orb)
		local orbTween = TweenService:Create(
			orb,
			TweenInfo.new(8 + index * 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{
				Position = UDim2.fromScale(
					(index == 1 and 0.22 or (index == 2 and 0.76 or 0.48)),
					(index == 1 and 0.32 or (index == 2 and 0.68 or 0.42))
				),
				BackgroundTransparency = 0.97,
			}
		)
		orbTween:Play()
		table.insert(window.Tweens, orbTween)
		table.insert(window.BackgroundOrbs, orb)
		table.insert(window.ThemeUpdaters, function()
			if orb.Parent then
				local currentBackdrop = BackdropPresets[window.BackgroundStyle] or BackdropPresets["Velvet Nebula"]
				orb.BackgroundColor3 = currentBackdrop.OrbColors[index]
			end
		end)
	end

	local sidebar = Make("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 200, 1, 0),
		BackgroundColor3 = window.Theme.Sidebar,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, frame)
	Corner(sidebar, 20)
	RegisterThemeObject(window, sidebar, "BackgroundColor3", "Sidebar")
	local divider = Make("Frame", {
		Name = "SidebarDivider",
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = window.Theme.Border,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, sidebar)
	RegisterThemeObject(window, divider, "BackgroundColor3", "Border")

	local profileCard = Make("Frame", {
		Name = "ProfileCard",
		Size = UDim2.new(1, -24, 0, 68),
		Position = UDim2.fromOffset(12, 14),
		BackgroundColor3 = window.Theme.Card,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, sidebar)
	Corner(profileCard, 12)
	RegisterThemeObject(window, profileCard, "BackgroundColor3", "Card")
	local profileStroke = Stroke(profileCard, window.Theme.CardBorder)
	RegisterThemeObject(window, profileStroke, "Color", "CardBorder")

	local avatarBadge = Make("Frame", {
		Size = UDim2.fromOffset(46, 46),
		Position = UDim2.new(0, 8, 0.5, -23),
		BackgroundColor3 = window.Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, profileCard)
	RegisterThemeObject(window, avatarBadge, "BackgroundColor3", "Accent")
	Corner(avatarBadge, 21)
	Make("ImageLabel", {
		Name = "Avatar",
		Size = UDim2.new(1, -4, 1, -4),
		Position = UDim2.fromOffset(2, 2),
		BackgroundTransparency = 1,
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId),
		ZIndex = 5,
	}, avatarBadge)
	Corner(avatarBadge.Avatar, 20)

	local playerName = NewLabel(profileCard, LocalPlayer.DisplayName, 13, window.Theme.Text, Enum.Font.GothamBold)
	playerName.Position = UDim2.fromOffset(62, 14)
	playerName.Size = UDim2.new(1, -66, 0, 18)
	playerName.ZIndex = 4
	RegisterThemeObject(window, playerName, "TextColor3", "Text")
	local userName = NewLabel(profileCard, "@" .. LocalPlayer.Name, 11, window.Theme.AccentLight)
	userName.Position = UDim2.fromOffset(62, 34)
	userName.Size = UDim2.new(1, -66, 0, 16)
	userName.ZIndex = 4
	RegisterThemeObject(window, userName, "TextColor3", "AccentLight")

	local tabContainer = Make("ScrollingFrame", {
		Name = "TabButtonContainer",
		Size = UDim2.new(1, -14, 1, -142),
		Position = UDim2.fromOffset(7, 98),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = window.Theme.Accent,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		ZIndex = 3,
	}, sidebar)
	RegisterThemeObject(window, tabContainer, "ScrollBarImageColor3", "Accent")

	local glider = Make("Frame", {
		Name = "GliderPill",
		Size = UDim2.new(1, -8, 0, 36),
		Position = UDim2.fromOffset(4, 0),
		BackgroundColor3 = window.Theme.Accent,
		BackgroundTransparency = 0.91,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
	}, tabContainer)
	Corner(glider, 10)
	RegisterThemeObject(window, glider, "BackgroundColor3", "Accent")
	local gliderAccent = Make("Frame", {
		Size = UDim2.new(0, 3, 0, 18),
		Position = UDim2.new(0, 4, 0.5, -9),
		BackgroundColor3 = window.Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, glider)
	RegisterThemeObject(window, gliderAccent, "BackgroundColor3", "Accent")
	Corner(gliderAccent, 2)

	local tabHolder = Make("Frame", {
		Name = "TabButtonsHolder",
		Size = UDim2.new(1, -6, 0, 0),
		Position = UDim2.fromOffset(3, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, tabContainer)
	Make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	}, tabHolder)

	local telemetry = NewLabel(sidebar, "CORE UI  •  READY", 10, window.Theme.SubText)
	telemetry.Position = UDim2.new(0, 12, 1, -30)
	telemetry.Size = UDim2.new(1, -24, 0, 18)
	telemetry.ZIndex = 3
	RegisterThemeObject(window, telemetry, "TextColor3", "SubText")

	local header = Make("Frame", {
		Name = "HeaderBar",
		Size = UDim2.new(1, -200, 0, 66),
		Position = UDim2.fromOffset(200, 0),
		BackgroundColor3 = window.Theme.Sidebar,
		BackgroundTransparency = 0.22,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, frame)
	Corner(header, 20)
	RegisterThemeObject(window, header, "BackgroundColor3", "Sidebar")

	local headerTitle = NewLabel(header, string.upper(windowTitle), 16, window.Theme.Text, Enum.Font.GothamBold)
	headerTitle.Position = UDim2.fromOffset(22, 10)
	headerTitle.Size = UDim2.new(1, -250, 0, 22)
	RegisterThemeObject(window, headerTitle, "TextColor3", "Text")
	local headerSubtitle = NewLabel(header, subtitle, 11, window.Theme.AccentLight)
	headerSubtitle.Position = UDim2.fromOffset(22, 33)
	headerSubtitle.Size = UDim2.new(1, -250, 0, 16)
	RegisterThemeObject(window, headerSubtitle, "TextColor3", "AccentLight")

	local activeTabChip = Make("Frame", {
		Name = "ActiveTabChip",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -54, 0, 18),
		Size = UDim2.fromOffset(142, 30),
		BackgroundColor3 = window.Theme.Card,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, header)
	Corner(activeTabChip, 9)
	local chipStroke = Stroke(activeTabChip, window.Theme.CardBorder)
	RegisterThemeObject(window, activeTabChip, "BackgroundColor3", "Card")
	RegisterThemeObject(window, chipStroke, "Color", "CardBorder")
	local chipDot = Make("Frame", {
		Size = UDim2.fromOffset(7, 7),
		Position = UDim2.new(0, 11, 0.5, -3.5),
		BackgroundColor3 = window.Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, activeTabChip)
	Corner(chipDot, 4)
	RegisterThemeObject(window, chipDot, "BackgroundColor3", "Accent")
	local activeTabLabel = NewLabel(activeTabChip, "HOME", 10, window.Theme.AccentLight, Enum.Font.GothamBold)
	activeTabLabel.Position = UDim2.fromOffset(25, 0)
	activeTabLabel.Size = UDim2.new(1, -32, 1, 0)
	activeTabLabel.ZIndex = 5
	RegisterThemeObject(window, activeTabLabel, "TextColor3", "AccentLight")

	local headerAccentLine = Make("Frame", {
		Name = "AccentLine",
		Size = UDim2.new(1, 0, 0, 2),
		Position = UDim2.new(0, 0, 1, -2),
		BackgroundColor3 = window.Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, header)
	RegisterThemeObject(window, headerAccentLine, "BackgroundColor3", "Accent")
	local headerLineGradient = Make("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0.45),
		}),
	}, headerAccentLine)

	local closeButton = NewButton(header, "×", window.Theme)
	closeButton.Name = "Close"
	closeButton.Position = UDim2.new(1, -42, 0, 11)
	closeButton.Size = UDim2.fromOffset(30, 30)
	closeButton.TextSize = 19
	closeButton.BackgroundTransparency = 1
	closeButton.TextColor3 = window.Theme.SubText
	AddConnection(window, closeButton.MouseEnter, function()
		TweenService:Create(closeButton, TweenInfo.new(0.12), {
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromRGB(180, 55, 75),
			TextColor3 = Color3.new(1, 1, 1),
		}):Play()
	end)
	AddConnection(window, closeButton.MouseLeave, function()
		TweenService:Create(closeButton, TweenInfo.new(0.12), {
			BackgroundTransparency = 1,
			TextColor3 = window.Theme.SubText,
		}):Play()
	end)
	AddConnection(window, closeButton.MouseButton1Click, function()
		window:Toggle(false)
	end)

	local pageContainer = Make("Frame", {
		Name = "PageContainer",
		Size = UDim2.new(1, -200, 1, -66),
		Position = UDim2.fromOffset(200, 66),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
	}, frame)
	window.Pages = pageContainer

	local dragging = false
	local dragStart
	local initialPosition
	AddConnection(window, header.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			initialPosition = frame.Position
		end
	end)
	AddConnection(window, UserInputService.InputChanged, function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				initialPosition.X.Scale,
				initialPosition.X.Offset + delta.X,
				initialPosition.Y.Scale,
				initialPosition.Y.Offset + delta.Y
			)
		end
	end)
	AddConnection(window, UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	function window:Toggle(visible)
		if self.Destroyed then
			return
		end
		if visible == nil then
			visible = not self.Visible
		end
		self.Visible = visible
		if visible then
			frame.Visible = not (self.LoadingOverlay and self.LoadingOverlay.Parent)
			TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = self.ScaleValue,
			}):Play()
		else
			local tween = TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quint), {
				Scale = self.ScaleValue * 0.92,
			})
			tween.Completed:Connect(function()
				if not self.Visible and frame.Parent then
					frame.Visible = false
				end
			end)
			tween:Play()
		end
	end

	function window:SetTitle(newTitle, newSubtitle)
		headerTitle.Text = string.upper(tostring(newTitle))
		if newSubtitle then
			headerSubtitle.Text = tostring(newSubtitle)
		end
	end

	function window:SetAccent(color)
		self.Theme.Accent = color
		self.Theme.AccentLight = color:Lerp(Color3.new(1, 1, 1), 0.35)
		self.Theme.AccentCyan = color:Lerp(Color3.fromRGB(125, 211, 252), 0.45)
		ApplyTheme(self, self.Theme)
	end

	function window:SetTheme(name)
		local preset = ThemePresets[name]
		if not preset then
			return false
		end
		self.ThemeName = name
		ApplyTheme(self, preset)
		return true
	end

	function window:SetBackgroundStyle(name)
		local preset = BackdropPresets[name]
		if not preset then
			return false
		end
		self.BackgroundStyle = name
		for _, dot in ipairs(self.BackgroundDots) do
			if dot.Parent then
				dot.BackgroundColor3 = preset.DotColor
			end
		end
		for index, orb in ipairs(self.BackgroundOrbs) do
			if orb.Parent then
				orb.BackgroundColor3 = preset.OrbColors[index]
			end
		end
		for _, update in ipairs(self.ThemeUpdaters) do
			update()
		end
		return true
	end

	function window:SetBackgroundEffectsEnabled(enabled)
		self.BackgroundEffectsEnabled = enabled == true
		for _, dot in ipairs(self.BackgroundDots) do
			dot.Visible = self.BackgroundEffectsEnabled
		end
		for _, orb in ipairs(self.BackgroundOrbs) do
			orb.Visible = self.BackgroundEffectsEnabled
		end
	end

	function window:SetLogoWatermarkEnabled(enabled)
		self.LogoWatermark = enabled == true
		if self.LogoBackdrop and self.LogoBackdrop.Parent then
			self.LogoBackdrop.Visible = self.LogoWatermark
		end
	end

	function window:SetScale(value)
		if type(value) ~= "number" then
			return false
		end
		local targetScale = math.clamp(value, 0.8, 1.15)
		self.ScaleValue = targetScale
		self.Scale.Scale = targetScale
		return true
	end

	function window:SetToggleKey(keyCode)
		self.ToggleKey = keyCode
		ContextActionService:UnbindAction(self.ToggleActionName)
		if keyCode == Enum.KeyCode.Unknown then
			return
		end
		ContextActionService:BindActionAtPriority(
			self.ToggleActionName,
			function(_, inputState)
				if inputState ~= Enum.UserInputState.Begin then
					return Enum.ContextActionResult.Pass
				end
				if self.Destroyed or self.ListeningBinding or UserInputService:GetFocusedTextBox() then
					return Enum.ContextActionResult.Pass
				end
				self:Toggle()
				return Enum.ContextActionResult.Sink
			end,
			false,
			Enum.ContextActionPriority.High.Value + 100,
			keyCode
		)
	end

	function window:Notify(notificationOptions)
		CreateNotification(self, notificationOptions)
	end

	function window:Destroy()
		if self.Destroyed then
			return
		end
		self.Destroyed = true
		for _, connection in ipairs(self.Connections) do
			connection:Disconnect()
		end
		for _, tween in ipairs(self.Tweens) do
			tween:Cancel()
		end
		ContextActionService:UnbindAction(self.ToggleActionName)
		gui:Destroy()
		for index, activeWindow in ipairs(Windows) do
			if activeWindow == self then
				table.remove(Windows, index)
				break
			end
		end
	end

	AddConnection(window, gui.AncestryChanged, function(_, parent)
		if parent == nil and not window.Destroyed then
			window:Destroy()
		end
	end)

	AddConnection(window, UserInputService.InputBegan, function(input, gameProcessed)
		if window.ListeningBinding then
			local isKeyboard = input.UserInputType == Enum.UserInputType.Keyboard
			local isGamepad = string.find(input.UserInputType.Name, "Gamepad", 1, true) ~= nil
			local isThumbstick = input.KeyCode == Enum.KeyCode.Thumbstick1
				or input.KeyCode == Enum.KeyCode.Thumbstick2
			if (isKeyboard or isGamepad) and not isThumbstick then
				local binding = window.ListeningBinding
				window.ListeningBinding = nil
				if input.KeyCode == Enum.KeyCode.Escape then
					binding.Key = Enum.KeyCode.Unknown
				else
					binding.Key = input.KeyCode
				end
				binding.Button.Text = binding.Key == Enum.KeyCode.Unknown
					and "[ None ]"
					or "[" .. binding.Key.Name .. "]"
				Invoke(binding.Callback, binding.Key, binding.Active)
			end
			return
		end
		if gameProcessed then
			return
		end

		for _, binding in ipairs(window.Keybinds) do
			if binding.Key == input.KeyCode and binding.Key ~= Enum.KeyCode.Unknown then
				local mode = type(binding.Mode) == "function" and binding.Mode() or binding.Mode
				if mode == "Hold" then
					binding.Active = true
					Invoke(binding.Callback, binding.Key, true)
				elseif mode == "Toggle" then
					binding.Active = not binding.Active
					Invoke(binding.Callback, binding.Key, binding.Active)
				else
					Invoke(binding.Callback, binding.Key, true)
				end
			end
		end
	end)

	AddConnection(window, UserInputService.InputEnded, function(input)
		for _, binding in ipairs(window.Keybinds) do
			local mode = type(binding.Mode) == "function" and binding.Mode() or binding.Mode
			if mode == "Hold" and binding.Key == input.KeyCode and binding.Active then
				binding.Active = false
				Invoke(binding.Callback, binding.Key, false)
			end
		end
	end)

	window.ToggleActionName = "CoreUI_Toggle_" .. tostring(LocalPlayer.UserId) .. "_"
		.. tostring(windowTitle):gsub("[^%w_]", "")
	window:SetToggleKey(window.ToggleKey)

	table.insert(Windows, window)

	function window:CreateTab(tabName, icon)
		tabName = tabName or "Tab"
		local index = #self.Tabs + 1

		local tabButton = Make("TextButton", {
			Name = "TabButton_" .. tostring(index),
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = self.Theme.Card,
			BackgroundTransparency = 0.48,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
			ZIndex = 6,
		}, tabHolder)
		Corner(tabButton, 9)
		RegisterThemeObject(self, tabButton, "BackgroundColor3", "Card")
		local tabButtonStroke = Stroke(tabButton, self.Theme.CardBorder)
		tabButtonStroke.Transparency = 0.38
		RegisterThemeObject(self, tabButtonStroke, "Color", "CardBorder")

		local iconLabel = NewLabel(tabButton, icon or "✦", 13, self.Theme.SubText, Enum.Font.GothamBold)
		iconLabel.Position = UDim2.fromOffset(10, 0)
		iconLabel.Size = UDim2.fromOffset(20, 36)
		iconLabel.TextXAlignment = Enum.TextXAlignment.Center
		iconLabel.ZIndex = 7

		local nameLabel = NewLabel(tabButton, tabName, 12, self.Theme.SubText, Enum.Font.GothamBold)
		nameLabel.Position = UDim2.fromOffset(38, 0)
		nameLabel.Size = UDim2.new(1, -44, 1, 0)
		nameLabel.ZIndex = 7

		local page = Make("ScrollingFrame", {
			Name = "Page_" .. tostring(index),
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = self.Theme.Accent,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
			ZIndex = 3,
		}, pageContainer)
		RegisterThemeObject(self, page, "ScrollBarImageColor3", "Accent")

		local pageLayout = Make("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 12),
		}, page)
		AddPadding(page, 16, 16, 16, 16)

		local tab = {
			Name = tabName,
			Index = index,
			Page = page,
			Button = tabButton,
			IconLabel = iconLabel,
			NameLabel = nameLabel,
			ButtonStroke = tabButtonStroke,
			Window = self,
			CurrentCard = nil,
		}

		function tab:Select()
			if window.Destroyed then
				return
			end
			for _, otherTab in ipairs(window.Tabs) do
				otherTab.Page.Visible = false
				otherTab.IconLabel.TextColor3 = window.Theme.SubText
				otherTab.NameLabel.TextColor3 = window.Theme.SubText
				otherTab.Button.BackgroundTransparency = 0.48
				otherTab.ButtonStroke.Transparency = 0.38
			end
			window.CurrentTab = self
			tabButton.BackgroundTransparency = 0.22
			tabButtonStroke.Transparency = 0.12
			page.Visible = true
			activeTabLabel.Text = string.upper(tabName)
			glider.Visible = true
			TweenService:Create(glider, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Position = UDim2.new(0, 4, 0, (index - 1) * 40),
			}):Play()
			iconLabel.TextColor3 = window.Theme.Accent
			nameLabel.TextColor3 = window.Theme.Text
			page.Position = UDim2.fromOffset(16, 0)
			TweenService:Create(page, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(0, 0),
			}):Play()
		end

		function tab:AddCard(cardTitle)
			local card = Make("Frame", {
				Name = tostring(cardTitle or "Card"),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = window.Theme.Card,
				BackgroundTransparency = 0.04,
				BorderSizePixel = 0,
				LayoutOrder = #page:GetChildren(),
				ZIndex = 3,
			}, page)
			RegisterThemeObject(window, card, "BackgroundColor3", "Card")
			Corner(card, 15)
			local cardStroke = Stroke(card, window.Theme.CardBorder)
			RegisterThemeObject(window, cardStroke, "Color", "CardBorder")
			cardStroke.Transparency = 0.18
			local cardAccent = Make("Frame", {
				Name = "AccentEdge",
				Size = UDim2.new(1, -28, 0, 2),
				Position = UDim2.new(0, 14, 0, 0),
				BackgroundColor3 = window.Theme.Accent,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, card)
			Corner(cardAccent, 2)
			RegisterThemeObject(window, cardAccent, "BackgroundColor3", "Accent")
			Make("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.65),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 0.65),
				}),
			}, cardAccent)
			Make("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 9),
			}, card)
			AddPadding(card, 12, 14, 14, 14)

			local cardHeading = NewLabel(card, string.upper(cardTitle or "SECTION"), 11, window.Theme.AccentLight, Enum.Font.GothamBold)
			cardHeading.Size = UDim2.new(1, 0, 0, 16)
			cardHeading.LayoutOrder = 0
			RegisterThemeObject(window, cardHeading, "TextColor3", "AccentLight")
			tab.CurrentCard = card
			return card
		end

		local function AddRow(parentCard, height, name)
			local row = Make("Frame", {
				Name = name or "Control",
				Size = UDim2.new(1, 0, 0, height),
				BackgroundTransparency = 1,
				LayoutOrder = #parentCard:GetChildren(),
			}, parentCard)
			return row
		end

		function tab:AddButton(parentCard, label, callback, destructive)
			local button = NewButton(parentCard, label, window.Theme)
			button.Size = UDim2.new(1, 0, 0, 40)
			button.LayoutOrder = #parentCard:GetChildren()
			button.TextXAlignment = Enum.TextXAlignment.Left
			button.TextSize = 12
			button.BackgroundColor3 = destructive and Color3.fromRGB(57, 25, 38) or window.Theme.Card
			AddPadding(button, 0, 0, 14, 38)
			if not destructive then
				RegisterThemeObject(window, button, "BackgroundColor3", "Card")
			end
			local buttonStroke = Stroke(button, destructive and Color3.fromRGB(117, 47, 67) or window.Theme.CardBorder)
			if not destructive then
				RegisterThemeObject(window, buttonStroke, "Color", "CardBorder")
			end
			local arrow = NewLabel(button, "›", 20, destructive and Color3.fromRGB(255, 160, 180) or window.Theme.AccentLight)
			arrow.AnchorPoint = Vector2.new(1, 0.5)
			arrow.Position = UDim2.new(1, -12, 0.5, 0)
			arrow.Size = UDim2.fromOffset(18, 24)
			arrow.TextXAlignment = Enum.TextXAlignment.Center
			if not destructive then
				RegisterThemeObject(window, arrow, "TextColor3", "AccentLight")
			end
			AddConnection(window, button.MouseEnter, function()
				if not destructive then
					TweenService:Create(button, TweenInfo.new(0.12), {
						BackgroundColor3 = window.Theme.Accent:Lerp(window.Theme.Background, 0.58),
					}):Play()
					TweenService:Create(buttonStroke, TweenInfo.new(0.12), {
						Color = window.Theme.Accent,
					}):Play()
					TweenService:Create(arrow, TweenInfo.new(0.12), {
						Position = UDim2.new(1, -9, 0.5, 0),
					}):Play()
				end
			end)
			AddConnection(window, button.MouseLeave, function()
				if not destructive then
					TweenService:Create(button, TweenInfo.new(0.12), {
						BackgroundColor3 = window.Theme.Card,
					}):Play()
					TweenService:Create(buttonStroke, TweenInfo.new(0.12), {
						Color = window.Theme.CardBorder,
					}):Play()
					TweenService:Create(arrow, TweenInfo.new(0.12), {
						Position = UDim2.new(1, -12, 0.5, 0),
					}):Play()
				end
			end)
			AddConnection(window, button.MouseButton1Click, function()
				Invoke(callback)
			end)
			return button
		end

		function tab:AddToggle(parentCard, label, default, callback)
			local row = AddRow(parentCard, 34, "Toggle")
			local textLabel = NewLabel(row, label, 13, window.Theme.Text)
			textLabel.Size = UDim2.new(1, -60, 1, 0)

			local pill = NewButton(row, "", window.Theme)
			pill.Size = UDim2.fromOffset(44, 22)
			pill.Position = UDim2.new(1, -44, 0.5, -11)
			pill.BackgroundColor3 = default and window.Theme.Accent or window.Theme.Border
			local knob = Make("Frame", {
				Size = UDim2.fromOffset(16, 16),
				Position = default and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
			}, pill)
			Corner(knob, 8)
			local state = default == true
			local handle = {Row = row, Button = pill}
			table.insert(window.ThemeUpdaters, function()
				pill.BackgroundColor3 = state and window.Theme.Accent or window.Theme.Border
			end)

			local function SetValue(value, silent)
				state = value == true
				TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
				}):Play()
				TweenService:Create(pill, TweenInfo.new(0.18), {
					BackgroundColor3 = state and window.Theme.Accent or window.Theme.Border,
				}):Play()
				if not silent then
					Invoke(callback, state)
				end
			end

			AddConnection(window, pill.MouseButton1Click, function()
				SetValue(not state)
			end)
			function handle:Get()
				return state
			end
			function handle:Set(value, silent)
				SetValue(value, silent)
			end
			return handle
		end

		function tab:AddSlider(parentCard, label, minimum, maximum, default, decimals, suffix, callback)
			decimals = decimals or 0
			suffix = suffix or ""
			minimum = minimum or 0
			maximum = maximum or 100
			local row = AddRow(parentCard, 48, "Slider")
			local textLabel = NewLabel(row, label, 13, window.Theme.Text)
			textLabel.Position = UDim2.fromOffset(0, 0)
			textLabel.Size = UDim2.new(0.7, 0, 0, 18)
			local valueLabel = NewLabel(row, "", 12, window.Theme.AccentLight, Enum.Font.GothamBold)
			valueLabel.Position = UDim2.new(0.7, 0, 0, 0)
			valueLabel.Size = UDim2.new(0.3, 0, 0, 18)
			valueLabel.TextXAlignment = Enum.TextXAlignment.Right
			RegisterThemeObject(window, valueLabel, "TextColor3", "AccentLight")

			local track = Make("TextButton", {
				Name = "SliderTrack",
				Size = UDim2.new(1, 0, 0, 8),
				Position = UDim2.fromOffset(0, 29),
				BackgroundColor3 = Color3.fromRGB(26, 26, 38),
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
			}, row)
			Corner(track, 5)
			local fill = Make("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundColor3 = window.Theme.Accent,
				BorderSizePixel = 0,
			}, track)
			Corner(fill, 5)
			RegisterThemeObject(window, fill, "BackgroundColor3", "Accent")
			local knob = Make("Frame", {
				Size = UDim2.fromOffset(14, 14),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 3,
			}, track)
			Corner(knob, 7)
			local currentValue = default or minimum
			local draggingSlider = false
			local handle = {Row = row, Track = track}

			local function SetValue(value, silent)
				currentValue = math.clamp(value, minimum, maximum)
				local ratio = (currentValue - minimum) / math.max(maximum - minimum, 0.0001)
				fill.Size = UDim2.new(ratio, 0, 1, 0)
				knob.Position = UDim2.new(ratio, 0, 0.5, 0)
				valueLabel.Text = string.format("%." .. tostring(decimals) .. "f", currentValue) .. suffix
				if not silent then
					Invoke(callback, currentValue)
				end
			end

			local function UpdateFromInput(input)
				if track.AbsoluteSize.X <= 0 then
					return
				end
				local ratio = math.clamp(
					(input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X,
					0,
					1
				)
				SetValue(minimum + ((maximum - minimum) * ratio))
			end

			AddConnection(window, track.InputBegan, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					draggingSlider = true
					UpdateFromInput(input)
				end
			end)
			AddConnection(window, UserInputService.InputChanged, function(input)
				if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch) then
					UpdateFromInput(input)
				end
			end)
			AddConnection(window, UserInputService.InputEnded, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					draggingSlider = false
				end
			end)
			SetValue(currentValue, true)

			function handle:Get()
				return currentValue
			end
			function handle:Set(value, silent)
				SetValue(value, silent)
			end
			return handle
		end

		function tab:AddDropdown(parentCard, label, optionsList, default, callback)
			optionsList = optionsList or {}
			local selected = default or optionsList[1]
			local row = AddRow(parentCard, 58, "Dropdown")
			row.ClipsDescendants = true
			local textLabel = NewLabel(row, label, 13, window.Theme.Text)
			textLabel.Size = UDim2.new(1, 0, 0, 18)
			local button = NewButton(row, tostring(selected or "Select..."), window.Theme)
			button.Position = UDim2.fromOffset(0, 24)
			button.Size = UDim2.new(1, 0, 0, 32)
			button.TextXAlignment = Enum.TextXAlignment.Left
			AddPadding(button, 0, 0, 10, 10)
			local optionHolder = Make("Frame", {
				Name = "Options",
				Size = UDim2.new(1, 0, 0, 0),
				Position = UDim2.fromOffset(0, 60),
				BackgroundTransparency = 1,
			}, row)
			local optionLayout = Make("UIListLayout", {
				Padding = UDim.new(0, 3),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}, optionHolder)
			local opened = false
			local handle = {Row = row, Button = button}

			local function Rebuild(newOptions)
				optionsList = newOptions or optionsList
				for _, child in ipairs(optionHolder:GetChildren()) do
					if child:IsA("TextButton") then
						child:Destroy()
					end
				end
				for index, option in ipairs(optionsList) do
					local optionButton = NewButton(optionHolder, tostring(option), window.Theme)
					optionButton.Size = UDim2.new(1, 0, 0, 28)
					optionButton.LayoutOrder = index
					optionButton.TextXAlignment = Enum.TextXAlignment.Left
					AddPadding(optionButton, 0, 0, 10, 10)
					RegisterThemeObject(window, optionButton, "BackgroundColor3", "Card")
					AddConnection(window, optionButton.MouseButton1Click, function()
						selected = option
						button.Text = tostring(option)
						opened = false
						TweenService:Create(row, TweenInfo.new(0.2), {
							Size = UDim2.new(1, 0, 0, 58),
						}):Play()
						Invoke(callback, option)
					end)
				end
				optionHolder.Size = UDim2.new(1, 0, 0, #optionsList * 31)
			end

			AddConnection(window, button.MouseButton1Click, function()
				opened = not opened
				TweenService:Create(row, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {
					Size = UDim2.new(1, 0, 0, opened and (64 + #optionsList * 31) or 58),
				}):Play()
			end)
			Rebuild(optionsList)

			function handle:Get()
				return selected
			end
			function handle:Set(value, silent)
				selected = value
				button.Text = tostring(value)
				if not silent then
					Invoke(callback, value)
				end
			end
			function handle:Refresh(newOptions)
				Rebuild(newOptions)
			end
			return handle
		end

		function tab:AddKeyPicker(parentCard, label, defaultKey, modeParam, callback)
			defaultKey = defaultKey or Enum.KeyCode.Unknown
			local row = AddRow(parentCard, 34, "Keybind")
			local textLabel = NewLabel(row, label, 13, window.Theme.Text)
			textLabel.Size = UDim2.new(1, -90, 1, 0)
			local button = NewButton(row, "[" .. defaultKey.Name .. "]", window.Theme)
			button.Position = UDim2.new(1, -82, 0.5, -13)
			button.Size = UDim2.fromOffset(82, 26)
			button.TextSize = 11
			button.TextColor3 = window.Theme.AccentLight
			RegisterThemeObject(window, button, "TextColor3", "AccentLight")

			local binding = {
				Name = label,
				Key = defaultKey,
				Mode = modeParam or "Toggle",
				Active = false,
				Callback = callback,
				Button = button,
			}
			local handle = {Row = row, Button = button, Binding = binding}
			table.insert(window.Keybinds, binding)

			local function SetKey(key, fireCallback)
				binding.Key = key
				button.Text = key == Enum.KeyCode.Unknown and "[None]" or "[" .. key.Name .. "]"
				if fireCallback then
					Invoke(callback, key, binding.Active)
				end
			end

			AddConnection(window, button.MouseButton1Click, function()
				if window.ListeningBinding then
					return
				end
				window.ListeningBinding = binding
				button.Text = "[ ... ]"
			end)

			function handle:Get()
				return binding.Key
			end
			function handle:Set(key, silent)
				SetKey(key, not silent)
			end
			function handle:SetMode(mode)
				binding.Mode = mode
			end
			return handle
		end

		function tab:AddInput(parentCard, label, placeholder, callback)
			local row = AddRow(parentCard, 58, "Input")
			local textLabel = NewLabel(row, label, 13, window.Theme.Text)
			textLabel.Size = UDim2.new(1, 0, 0, 18)
			local box = Make("TextBox", {
				Size = UDim2.new(1, 0, 0, 32),
				Position = UDim2.fromOffset(0, 24),
				BackgroundColor3 = window.Theme.Card,
				BorderSizePixel = 0,
				Text = "",
				PlaceholderText = placeholder or "Enter...",
				PlaceholderColor3 = window.Theme.SubText,
				TextColor3 = window.Theme.Text,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				ClearTextOnFocus = false,
			}, row)
			Corner(box, 9)
			local inputStroke = Stroke(box, window.Theme.CardBorder)
			RegisterThemeObject(window, box, "BackgroundColor3", "Card")
			RegisterThemeObject(window, inputStroke, "Color", "CardBorder")
			AddPadding(box, 0, 0, 10, 10)
			AddConnection(window, box.FocusLost, function()
				Invoke(callback, box.Text)
			end)
			local handle = {Row = row, Box = box}
			function handle:Get()
				return box.Text
			end
			function handle:Set(value)
				box.Text = tostring(value)
			end
			return handle
		end

		function tab:AddTip(parentCard, text, isWarning)
			local warning = isWarning == true
			local tip = Make("Frame", {
				Name = "Tip",
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundColor3 = warning and Color3.fromRGB(36, 16, 22) or Color3.fromRGB(16, 26, 36),
				BorderSizePixel = 0,
				LayoutOrder = #parentCard:GetChildren(),
			}, parentCard)
			Corner(tip, 8)
			local color = warning and Color3.fromRGB(251, 113, 133) or window.Theme.AccentCyan
			local bar = Make("Frame", {
				Size = UDim2.new(0, 4, 1, 0),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
			}, tip)
			Corner(bar, 3)
			if not warning then
				RegisterThemeObject(window, bar, "BackgroundColor3", "AccentCyan")
			end
			local tipLabel = NewLabel(tip, (warning and "⚠  " or "ℹ  ") .. tostring(text), 11,
				warning and Color3.fromRGB(251, 160, 175) or window.Theme.AccentLight)
			tipLabel.Position = UDim2.fromOffset(12, 0)
			tipLabel.Size = UDim2.new(1, -18, 1, 0)
			if not warning then
				RegisterThemeObject(window, tipLabel, "TextColor3", "AccentLight")
			end
			return tip
		end

		function tab:CreateSection(sectionTitle)
			local card = self:AddCard(sectionTitle)
			local section = {
				Card = card,
				Tab = self,
			}

			function section:CreateButton(controlOptions)
				controlOptions = controlOptions or {}
				return tab:AddButton(card, controlOptions.Name or controlOptions.Text,
					controlOptions.Callback, controlOptions.Destructive)
			end

			function section:CreateToggle(controlOptions)
				controlOptions = controlOptions or {}
				return tab:AddToggle(card, controlOptions.Name or controlOptions.Text,
					controlOptions.Default, controlOptions.Callback)
			end

			function section:CreateSlider(controlOptions)
				controlOptions = controlOptions or {}
				return tab:AddSlider(card, controlOptions.Name or controlOptions.Text,
					controlOptions.Min, controlOptions.Max, controlOptions.Default,
					controlOptions.Decimals, controlOptions.Suffix, controlOptions.Callback)
			end

			function section:CreateDropdown(controlOptions)
				controlOptions = controlOptions or {}
				return tab:AddDropdown(card, controlOptions.Name or controlOptions.Text,
					controlOptions.Options, controlOptions.Default, controlOptions.Callback)
			end

			function section:CreateKeybind(controlOptions)
				controlOptions = controlOptions or {}
				local handle = tab:AddKeyPicker(card, controlOptions.Name or controlOptions.Text,
					controlOptions.Default, controlOptions.Mode, controlOptions.Callback)
				return handle
			end

			function section:CreateInput(controlOptions)
				controlOptions = controlOptions or {}
				return tab:AddInput(card, controlOptions.Name or controlOptions.Text,
					controlOptions.Placeholder, controlOptions.Callback)
			end

			function section:CreateLabel(controlOptions)
				controlOptions = controlOptions or {}
				local label = NewLabel(card, controlOptions.Text or controlOptions.Name or "",
					controlOptions.TextSize or 13, controlOptions.Color or window.Theme.Text)
				label.Size = UDim2.new(1, 0, 0, controlOptions.Height or 28)
				label.LayoutOrder = #card:GetChildren()
				local handle = {Label = label}
				function handle:SetText(value)
					label.Text = tostring(value)
				end
				function handle:SetColor(color)
					label.TextColor3 = color
				end
				return handle
			end

			function section:CreateTip(text, isWarning)
				return tab:AddTip(card, text, isWarning)
			end

			function section:CreateDivider()
				local dividerFrame = Make("Frame", {
					Name = "Divider",
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = window.Theme.Border,
					BorderSizePixel = 0,
					LayoutOrder = #card:GetChildren(),
				}, card)
				RegisterThemeObject(window, dividerFrame, "BackgroundColor3", "Border")
				return dividerFrame
			end

			return section
		end

		AddConnection(self, tabButton.MouseButton1Click, function()
			tab:Select()
		end)
		table.insert(self.Tabs, tab)
		if #self.Tabs == 1 then
			tab:Select()
		end
		return tab
	end

	function window:ShowLoadingScreen(loadingOptions)
		loadingOptions = loadingOptions or {}
		if self.Destroyed or not gui.Parent then
			return
		end
		if self.LoadingOverlay and self.LoadingOverlay.Parent then
			self.LoadingOverlay:Destroy()
		end

		local previousDisplayOrder = self.LoadingDisplayOrder or gui.DisplayOrder
		self.LoadingDisplayOrder = previousDisplayOrder
		gui.DisplayOrder = 5000
		frame.Visible = false
		self.Visible = true

		local overlay = Make("Frame", {
			Name = "LoadingOverlay",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(5, 6, 12),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 100,
		}, gui)
		self.LoadingOverlay = overlay

		local overlayGradient = Make("UIGradient", {
			Color = ColorSequence.new(window.Theme.Background, window.Theme.Sidebar),
			Rotation = 35,
		}, overlay)
		local overlayTween = TweenService:Create(
			overlayGradient,
			TweenInfo.new(14, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true),
			{Rotation = 125}
		)
		overlayTween:Play()
		table.insert(window.Tweens, overlayTween)

		for index = 1, 5 do
			local spark = Make("Frame", {
				Name = "LoadingSpark",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(math.random(8, 92) / 100, math.random(12, 88) / 100),
				Size = UDim2.fromOffset(math.random(2, 4), math.random(2, 4)),
				BackgroundColor3 = index % 2 == 0 and window.Theme.AccentCyan or window.Theme.AccentLight,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				ZIndex = 101,
			}, overlay)
			Corner(spark, 4)
			local sparkTween = TweenService:Create(
				spark,
				TweenInfo.new(0.7 + index * 0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{
					Size = UDim2.fromOffset(6, 6),
					BackgroundTransparency = 0.82,
				}
			)
			sparkTween:Play()
			table.insert(window.Tweens, sparkTween)
		end

		local card = Make("Frame", {
			Name = "LoadingCard",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(540, 350),
			BackgroundColor3 = window.Theme.Card,
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 102,
		}, overlay)
		Corner(card, 22)
		local cardStroke = Stroke(card, window.Theme.Accent)
		cardStroke.Transparency = 0.18
		table.insert(window.ThemeObjects, {
			Object = card,
			Property = "BackgroundColor3",
			ThemeKey = "Card",
		})
		table.insert(window.ThemeObjects, {
			Object = cardStroke,
			Property = "Color",
			ThemeKey = "Accent",
		})

		local cardGradient = Make("UIGradient", {
			Color = ColorSequence.new(window.Theme.Card, window.Theme.Sidebar),
			Rotation = 22,
		}, card)
		table.insert(window.ThemeUpdaters, function()
			if cardGradient.Parent then
				cardGradient.Color = ColorSequence.new(window.Theme.Card, window.Theme.Sidebar)
			end
		end)

		local scale = Make("UIScale", {Scale = 0.82}, card)
		TweenService:Create(scale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()

		local logoFrame = Make("Frame", {
			Name = "CoreLoadingLogoFrame",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 12),
			Size = UDim2.fromOffset(320, 180),
			BackgroundColor3 = window.Theme.Background,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ZIndex = 104,
		}, card)
		Corner(logoFrame, 14)
		RegisterThemeObject(window, logoFrame, "BackgroundColor3", "Background")
		local logoStroke = Stroke(logoFrame, window.Theme.Accent, 1.5)
		RegisterThemeObject(window, logoStroke, "Color", "Accent")
		logoStroke.Transparency = 0.18
		local logoGradient = Make("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, window.Theme.Accent),
				ColorSequenceKeypoint.new(0.5, window.Theme.AccentCyan),
				ColorSequenceKeypoint.new(1, window.Theme.AccentLight),
			}),
		}, logoStroke)
		local logoTween = TweenService:Create(
			logoGradient,
			TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
			{Rotation = 360}
		)
		logoTween:Play()
		table.insert(window.Tweens, logoTween)

		Make("ImageLabel", {
			Name = "CoreLogo",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundTransparency = 1,
			Image = CORE_LOGO_IMAGE,
			ImageTransparency = 0.04,
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = 105,
		}, logoFrame)

		local loadingTitle = NewLabel(card, loadingOptions.Title or "CORE SCRIPT HUB", 17,
			window.Theme.Text, Enum.Font.GothamBold)
		loadingTitle.AnchorPoint = Vector2.new(0.5, 0)
		loadingTitle.Position = UDim2.new(0.5, 0, 0, 198)
		loadingTitle.Size = UDim2.new(1, -40, 0, 23)
		loadingTitle.TextXAlignment = Enum.TextXAlignment.Center
		loadingTitle.ZIndex = 104
		local loadingSubtitle = NewLabel(card, loadingOptions.Subtitle or "BUILDING YOUR HUB EXPERIENCE", 10,
			window.Theme.AccentLight, Enum.Font.GothamBold)
		loadingSubtitle.AnchorPoint = Vector2.new(0.5, 0)
		loadingSubtitle.Position = UDim2.new(0.5, 0, 0, 224)
		loadingSubtitle.Size = UDim2.new(1, -40, 0, 18)
		loadingSubtitle.TextXAlignment = Enum.TextXAlignment.Center
		loadingSubtitle.ZIndex = 104

		local track = Make("Frame", {
			Name = "ProgressTrack",
			Position = UDim2.new(0, 34, 0, 260),
			Size = UDim2.new(1, -68, 0, 7),
			BackgroundColor3 = window.Theme.Border,
			BorderSizePixel = 0,
			ZIndex = 104,
		}, card)
		Corner(track, 5)
		local fill = Make("Frame", {
			Name = "ProgressFill",
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = window.Theme.Accent,
			BorderSizePixel = 0,
			ZIndex = 105,
		}, track)
		Corner(fill, 5)
		RegisterThemeObject(window, track, "BackgroundColor3", "Border")
		RegisterThemeObject(window, fill, "BackgroundColor3", "Accent")
		local fillGradient = Make("UIGradient", {
			Color = ColorSequence.new(window.Theme.Accent, window.Theme.AccentCyan),
		}, fill)
		table.insert(window.ThemeUpdaters, function()
			if fillGradient.Parent then
				fillGradient.Color = ColorSequence.new(window.Theme.Accent, window.Theme.AccentCyan)
			end
		end)

		local status = NewLabel(card, "Starting CORE...", 11, window.Theme.SubText)
		status.Position = UDim2.new(0, 34, 0, 278)
		status.Size = UDim2.new(1, -100, 0, 20)
		status.ZIndex = 104
		local percent = NewLabel(card, "0%", 11, window.Theme.AccentLight, Enum.Font.GothamBold)
		percent.Position = UDim2.new(1, -66, 0, 278)
		percent.Size = UDim2.fromOffset(32, 20)
		percent.TextXAlignment = Enum.TextXAlignment.Right
		percent.ZIndex = 104
		RegisterThemeObject(window, percent, "TextColor3", "AccentLight")

		local duration = math.max(tonumber(loadingOptions.Duration) or 2.4, 0.5)
		local stages = type(loadingOptions.Stages) == "table" and loadingOptions.Stages or {
			"Initializing visual system...",
			"Preparing navigation...",
			"Building interface components...",
			"CORE is ready.",
		}
		if #stages == 0 then
			stages = {"CORE is ready."}
		end

		TweenService:Create(overlay, TweenInfo.new(0.3), {
			BackgroundTransparency = 0.2,
		}):Play()

		task.spawn(function()
			local stepDuration = duration / #stages
			for index, stage in ipairs(stages) do
				if self.Destroyed or not overlay.Parent then
					return
				end
				status.Text = tostring(stage)
				local progress = index / #stages
				percent.Text = tostring(math.floor(progress * 100)) .. "%"
				TweenService:Create(fill, TweenInfo.new(stepDuration * 0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Size = UDim2.new(progress, 0, 1, 0),
				}):Play()
				task.wait(stepDuration)
			end
			if self.Destroyed or not overlay.Parent then
				return
			end
			TweenService:Create(scale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				Scale = 0.9,
			}):Play()
			TweenService:Create(overlay, TweenInfo.new(0.24), {
				BackgroundTransparency = 1,
			}):Play()
			task.wait(0.26)
			if overlay.Parent then
				overlay:Destroy()
			end
			gui.DisplayOrder = previousDisplayOrder
			self.LoadingDisplayOrder = nil
			if not self.Destroyed and self.Visible then
				frame.Visible = true
				TweenService:Create(self.Scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Scale = self.ScaleValue,
				}):Play()
			end
		end)
	end

	if options.LoadingScreen ~= false then
		window:ShowLoadingScreen(type(options.LoadingScreen) == "table" and options.LoadingScreen or {})
	else
		frame.Visible = true
	end

	return window
end

function Library:DestroyAll()
	for index = #Windows, 1, -1 do
		Windows[index]:Destroy()
	end
end

-- STARTER HUB
-- Add your future script tabs and controls in this block.
Library:DestroyAll()

local Hub = Library:CreateWindow({
	Title = "CORE HUB",
	Subtitle = "Universal Script Collection",
	Size = UDim2.fromOffset(820, 540),
	ToggleKey = Enum.KeyCode.F4,
	Theme = "Royal Purple",
	BackgroundStyle = "Velvet Nebula",
	BackgroundEffects = true,
})

local Home = Hub:CreateTab("Home", "⌂")
local Welcome = Home:CreateSection("Welcome")
local status = Welcome:CreateLabel({
	Text = "Your reusable hub is ready.",
})

Welcome:CreateButton({
	Name = "Test Notification",
	Callback = function()
		Hub:Notify({
			Title = "CORE HUB",
			Text = "Your UI library is connected and working.",
			Duration = 3,
		})
	end,
})

Welcome:CreateToggle({
	Name = "Example Toggle",
	Default = false,
	Callback = function(enabled)
		status:SetText(enabled and "Example Toggle: ON" or "Example Toggle: OFF")
	end,
})

local Scripts = Hub:CreateTab("Scripts", "⚡")
local Features = Scripts:CreateSection("Your Features")
Features:CreateTip("Add your script controls here. Each control runs its Callback.", false)
Features:CreateButton({
	Name = "Example Feature Button",
	Callback = function()
		status:SetText("Your feature callback ran.")
		Hub:Notify({
			Title = "Feature",
			Text = "Replace this callback with your own feature code.",
			Duration = 3,
		})
	end,
})

local Settings = Hub:CreateTab("Settings", "⚙")
local Appearance = Settings:CreateSection("Color & Finish")
Appearance:CreateTip("Give CORE your own signature look.", false)
Appearance:CreateDropdown({
	Name = "Color Theme",
	Options = Library:GetThemes(),
	Default = "Royal Purple",
	Callback = function(themeName)
		Hub:SetTheme(themeName)
	end,
})
Appearance:CreateDropdown({
	Name = "Accent Finish",
	Options = {"Champagne Gold", "Platinum Ice", "Rose Gold", "Emerald", "Amethyst"},
	Default = "Amethyst",
	Callback = function(finish)
		local accents = {
			["Champagne Gold"] = Color3.fromRGB(204, 169, 82),
			["Platinum Ice"] = Color3.fromRGB(139, 188, 225),
			["Rose Gold"] = Color3.fromRGB(197, 126, 133),
			Emerald = Color3.fromRGB(88, 169, 126),
			Amethyst = Color3.fromRGB(151, 71, 245),
		}
		Hub:SetAccent(accents[finish])
	end,
})

local Backdrop = Settings:CreateSection("Atmosphere")
Backdrop:CreateDropdown({
	Name = "Animated Backdrop",
	Options = Library:GetBackgroundStyles(),
	Default = "Velvet Nebula",
	Callback = function(styleName)
		Hub:SetBackgroundStyle(styleName)
	end,
})
Backdrop:CreateToggle({
	Name = "Ambient Lights & Stars",
	Default = true,
	Callback = function(enabled)
		Hub:SetBackgroundEffectsEnabled(enabled)
	end,
})
Backdrop:CreateToggle({
	Name = "CORE Logo Watermark",
	Default = true,
	Callback = function(enabled)
		Hub:SetLogoWatermarkEnabled(enabled)
	end,
})

local Display = Settings:CreateSection("Display")
Display:CreateSlider({
	Name = "Interface Scale",
	Min = 85,
	Max = 115,
	Default = 100,
	Decimals = 0,
	Suffix = "%",
	Callback = function(value)
		Hub:SetScale(value / 100)
	end,
})

Display:CreateKeybind({
	Name = "Menu Toggle Key",
	Default = Enum.KeyCode.F4,
	Callback = function(key)
		Hub:SetToggleKey(key)
	end,
})

return Library
