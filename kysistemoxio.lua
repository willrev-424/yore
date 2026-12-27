-- discord.gg/syncrypt  (UI reskinned to match dark reference; logo asset 118755181202304)

repeat
	task.wait()
until game:IsLoaded()

local cloneref_ = cloneref or function(p1) return p1 end
local gethui_ = gethui or function() return cloneref_(game:GetService("CoreGui")) end
local v3 = cloneref_(game:GetService("TweenService"))
local v4 = cloneref_(game:GetService("UserInputService"))
local v5 = cloneref_(game:GetService("Players"))
local v6 = cloneref_(game:GetService("Workspace"))

cloneref_(game:GetService("HttpService"))
cloneref_(game:GetService("GuiService"))

local v7 = gethui_()

if getgenv().OnyxUI and v7:FindFirstChild("OnyxKeyWindow") then
	return getgenv().OnyxUI
end
if getgenv().OnyxUI and v7:FindFirstChild("OnyxKeylessWindow") then
	return getgenv().OnyxUI
end

getgenv().OnyxUILoaded = true
getgenv().OnyxClosed = false

local onyxUI = {
	Appearance = {
		Title = "Onyx",
		Subtitle = "Enter your key to continue",
		KeylessTitle = "Onyx",
		KeylessSubtitle = "No key needed — you're good to go.",
		Logo = "rbxassetid://118755181202304"   -- ★ your logo
	},
	Links = {
		GetKey = "",
		Discord = ""
	},
	Storage = {
		FileName = "OnyxKey",
		Remember = true,
		AutoLoad = true
	},
	Options = {
		Keyless = nil,
		KeylessUI = true,
		Draggable = true
	},
	Callbacks = {
		OnVerify = nil,
		OnSuccess = nil,
		OnFail = nil,
		OnClose = nil
	},
	Shop = {
		Enabled = false,
		Title = "Get premium access",
		Subtitle = "Instant delivery · 24/7 support",
		ButtonText = "Buy",
		Link = "",
		Icon = ""
	}
}

-- ★ Palette matched to your reference screenshot
local t1 = {
	Scrim       = Color3.fromRGB(0, 0, 0),
	Card        = Color3.fromRGB(24, 24, 27),      -- #18181B
	Field       = Color3.fromRGB(32, 32, 37),      -- #202025
	FieldHover  = Color3.fromRGB(38, 38, 44),
	Hairline    = Color3.fromRGB(52, 52, 59),      -- #34343B
	Text        = Color3.fromRGB(240, 240, 243),   -- #F0F0F3
	TextDim     = Color3.fromRGB(150, 150, 158),   -- #96969E
	TextFaint   = Color3.fromRGB(104, 104, 112),
	Primary     = Color3.fromRGB(240, 240, 243),   -- white pill button
	PrimaryText = Color3.fromRGB(20, 20, 23),
	Accent      = Color3.fromRGB(110, 158, 214),
	AccentDeep  = Color3.fromRGB(86, 132, 188),
	Success     = Color3.fromRGB(86, 196, 130),
	Error       = Color3.fromRGB(224, 110, 110),
	Warning     = Color3.fromRGB(220, 180, 96)
}

local GothamMedium = Enum.Font.GothamMedium
local GothamBold   = Enum.Font.GothamBold
local RobotoMono   = Enum.Font.RobotoMono

local t2 = {
	Validate = nil,
	Junkie = nil,
	IsJunkieMode = false,
	Notifications = {},
	Cleanups = {},
	CurrentWindow = nil,
	WindowGeneration = 0,
	SessionGeneration = 0
}

local function v14(p2, ...)
	if type(p2) ~= "function" then return true end
	local ok, result = pcall(p2, ...)
	if not ok then warn("[OnyxUI] Callback failed:", result) end
	return ok
end

local function v17()
	for i = #t2.Cleanups, 1, -1 do
		local v19 = t2.Cleanups[i]
		pcall(function()
			if typeof(v19) == "RBXScriptConnection" then
				v19:Disconnect()
			elseif type(v19) == "function" then
				v19()
			elseif type(v19) == "thread" then
				task.cancel(v19)
			end
		end)
		t2.Cleanups[i] = nil
	end
end

local function v20() v17(); t2.WindowGeneration += 1; return t2.WindowGeneration end
local function v21() t2.SessionGeneration += 1; return t2.SessionGeneration end
local function v22(p3) table.insert(t2.Cleanups, p3); return p3 end
local function v23(p4, p5) return v22(p4:Connect(p5)) end
local function v24(p6, p7) return p6 == t2.WindowGeneration and (not p7 or p7.Parent ~= nil) end

local function v25()
	local ok, result = pcall(function()
		return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
			and type(delfile) == "function" and type(makefolder) == "function" and type(isfolder) == "function"
	end)
	return ok and result == true
end

local v28 = v25()
local function v29() return "OnyxUI" .. "/" .. onyxUI.Storage.FileName .. ".txt" end
local function v30()
	if not v28 then return end
	pcall(function()
		if not isfolder("OnyxUI") then makefolder("OnyxUI") end
	end)
end
local function v31(p8)
	if v28 and onyxUI.Storage.Remember then
		pcall(function() v30(); writefile(v29(), p8) end)
		return
	end
end
local function v32()
	if not v28 then return nil end
	local ok, result = pcall(function() return isfile(v29()) and readfile(v29()) or nil end)
	return ok and result and result ~= "" and result or nil
end
local function v35()
	if not v28 then return end
	pcall(function() if isfile(v29()) then delfile(v29()) end end)
end
local function v36() return v4.TouchEnabled and not v4.KeyboardEnabled end
local function v37()
	local CurrentCamera = v6.CurrentCamera
	local ViewportSize = CurrentCamera and CurrentCamera.ViewportSize
	return ViewportSize or Vector2.new(1280, 720)
end

local function createUICorner(p9, p10)
	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(0, p10 or 10)
	UICorner.Parent = p9
	return UICorner
end

local function createUIStroke(p11, p12, p13, p14)
	local UIStroke = Instance.new("UIStroke")
	UIStroke.Color = p12
	UIStroke.Thickness = p13 or 1
	UIStroke.Transparency = p14 or 0
	UIStroke.Parent = p11
	return UIStroke
end

local function createUIPadding(p15, p16, p17, p18, p19)
	local UIPadding = Instance.new("UIPadding")
	UIPadding.PaddingLeft   = UDim.new(0, p16 or 0)
	UIPadding.PaddingRight  = UDim.new(0, p17 or 0)
	UIPadding.PaddingTop    = UDim.new(0, p18 or 0)
	UIPadding.PaddingBottom = UDim.new(0, p19 or 0)
	UIPadding.Parent = p15
	return UIPadding
end

local function v49(p20, p21, p22)
	for _, v in {45, -45} do
		local Frame = Instance.new("Frame")
		Frame.AnchorPoint = Vector2.new(0.5, 0.5)
		Frame.Position = UDim2.fromScale(0.5, 0.5)
		Frame.Size = UDim2.fromOffset(p21, 1.6)
		Frame.Rotation = v
		Frame.BackgroundColor3 = p22
		Frame.BorderSizePixel = 0
		Frame.Name = "XBar"
		Frame.Parent = p20
		createUICorner(Frame, 100)
	end
end

local function v53(p23, p24)
	for _, v in p23:GetChildren() do
		if v.Name == "XBar" then
			v3:Create(v, TweenInfo.new(0.12), { BackgroundColor3 = p24 }):Play()
		end
	end
end

local lib
local function v57()
	if lib then return end
	pcall(function()
		lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/sarahsophiesee-bot/SakuraUI/refs/heads/main/lucide-roblox.luau"))()
	end)
end
task.spawn(v57)

local function v58(p25, p26, p27)
	if p27 then p25.ImageColor3 = p27 end
	if lib then
		local ok, result = pcall(lib.GetAsset, p26, 24)
		if ok and result then
			p25.Image = result.Url
			p25.ImageRectSize = result.ImageRectSize
			p25.ImageRectOffset = result.ImageRectOffset
			p25.ImageTransparency = 0
			return true
		end
	end
	return false
end

local function createImageLabel(p28, p29, p30, p31)
	local ImageLabel = Instance.new("ImageLabel")
	ImageLabel.Size = UDim2.fromOffset(p30, p30)
	ImageLabel.BackgroundTransparency = 1
	ImageLabel.ScaleType = Enum.ScaleType.Fit
	ImageLabel.ImageColor3 = p31 or t1.Text
	ImageLabel.Parent = p28
	v58(ImageLabel, p29, p31)
	return ImageLabel
end

local function v63(p32, p33)
	v3:Create(p32, TweenInfo.new(0.12), { ImageColor3 = p33 }):Play()
end

local function v64(p34, p35)
	if onyxUI.Options.Draggable then
		local u65, u66, Position, u68
		v23(p34.InputBegan, function(p36)
			if p36.UserInputType ~= Enum.UserInputType.MouseButton1 and p36.UserInputType ~= Enum.UserInputType.Touch then return end
			u65 = true; u66 = p36
			local Position2 = p35.Position
			Position = p36.Position; u68 = Position2
			v23(p36.Changed, function()
				if p36.UserInputState == Enum.UserInputState.End then u65 = false; u66 = nil end
			end)
		end)
		v23(p34.InputChanged, function(p37)
			if p37.UserInputType == Enum.UserInputType.MouseMovement or p37.UserInputType == Enum.UserInputType.Touch then
				u66 = p37
			end
		end)
		v23(v4.InputChanged, function(p38)
			if not u65 or p38 ~= u66 then return end
			if p38.UserInputType == Enum.UserInputType.MouseMovement or p38.UserInputType == Enum.UserInputType.Touch then
				local v70 = p38.Position - Position
				p35.Position = UDim2.new(u68.X.Scale, u68.X.Offset + v70.X, u68.Y.Scale, u68.Y.Offset + v70.Y)
			end
		end)
		return
	end
end

local function v71(p39) pcall(function() setclipboard(p39) end) end

-- Notifications (unchanged logic, palette applied)
onyxUI.Notify = function(p40, p41, p42, p43, p44)
	local v72 = p43 or 4
	local v73 = p44 or "info"
	local v74 = table.concat({ tostring(v73), tostring(p41), tostring(p42) }, "\0")

	for i = #t2.Notifications, 1, -1 do
		local v76 = t2.Notifications[i]
		if not v76 or not v76.gui or not v76.gui.Parent then
			table.remove(t2.Notifications, i); continue
		end
		if v76.key == v74 then return false end
	end

	local Accent = ({
		success = t1.Success, error = t1.Error, warning = t1.Warning,
		info = t1.Accent, discord = t1.Accent, copy = t1.Success, close = t1.TextDim
	})[v73] or t1.Accent

	local v78 = math.clamp(v37().X - 28, 220, 320)
	local v79 = p42 and p42 ~= "" and 56 or 40
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "OnyxNotif"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.DisplayOrder = 1000001
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = v7

	local Frame = Instance.new("Frame")
	Frame.AnchorPoint = Vector2.new(0.5, 1)
	Frame.Size = UDim2.fromOffset(v78, v79)
	Frame.Position = UDim2.new(0.5, 0, 1, v79 + 24)
	Frame.BackgroundColor3 = t1.Card
	Frame.BorderSizePixel = 0
	Frame.Parent = ScreenGui
	createUICorner(Frame, 12)
	createUIStroke(Frame, t1.Hairline, 1, 0)
	createUIPadding(Frame, 14, 14, 0, 0)

	local Frame2 = Instance.new("Frame")
	Frame2.AnchorPoint = Vector2.new(0, 0.5)
	Frame2.Position = UDim2.new(0, 0, 0.5, 0)
	Frame2.Size = UDim2.fromOffset(6, 6)
	Frame2.BackgroundColor3 = Accent
	Frame2.BorderSizePixel = 0
	Frame2.Parent = Frame
	createUICorner(Frame2, 100)

	local TextLabel = Instance.new("TextLabel")
	TextLabel.BackgroundTransparency = 1
	TextLabel.Position = UDim2.fromOffset(16, p42 ~= "" and 9 or 0)
	TextLabel.Size = UDim2.new(1, -16, 0, p42 ~= "" and 18 or v79)
	TextLabel.Font = GothamBold
	TextLabel.TextSize = 13
	TextLabel.TextColor3 = t1.Text
	TextLabel.Text = p41 or ""
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.TextYAlignment = Enum.TextYAlignment.Center
	TextLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TextLabel.Parent = Frame

	if p42 and p42 ~= "" then
		local TextLabel2 = Instance.new("TextLabel")
		TextLabel2.BackgroundTransparency = 1
		TextLabel2.Position = UDim2.fromOffset(16, 28)
		TextLabel2.Size = UDim2.new(1, -16, 0, 18)
		TextLabel2.Font = GothamMedium
		TextLabel2.TextSize = 12
		TextLabel2.TextColor3 = t1.TextDim
		TextLabel2.Text = p42
		TextLabel2.TextXAlignment = Enum.TextXAlignment.Left
		TextLabel2.TextTruncate = Enum.TextTruncate.AtEnd
		TextLabel2.Parent = Frame
	end

	local v86 = tostring(tick()) .. tostring(math.random())
	table.insert(t2.Notifications, { id = v86, key = v74, gui = ScreenGui, card = Frame, height = v79 })

	local function v87()
		local n2 = 16
		for i = #t2.Notifications, 1, -1 do
			local v90 = t2.Notifications[i]
			if v90 and v90.card and v90.card.Parent then
				v3:Create(v90.card, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
					Position = UDim2.new(0.5, 0, 1, -n2)
				}):Play()
				n2 = n2 + v90.height + 8
			end
		end
	end
	v87()

	local u91 = false
	local function v92()
		if u91 then return end
		u91 = true
		for i, notification in ipairs(t2.Notifications) do
			if notification.id == v86 then table.remove(t2.Notifications, i); break end
		end
		v3:Create(Frame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
			Position = UDim2.new(0.5, 0, 1, v79 + 24)
		}):Play()
		task.delay(0.22, function()
			if ScreenGui then ScreenGui:Destroy() end
			v87()
		end)
	end

	local TextButton = Instance.new("TextButton")
	TextButton.BackgroundTransparency = 1
	TextButton.Text = ""
	TextButton.Size = UDim2.fromScale(1, 1)
	TextButton.Parent = Frame
	TextButton.MouseButton1Click:Connect(v92)
	task.delay(v72, v92)

	return true
end

local function v96(p45)
	if not t2.Validate or not p45 or p45 == "" then return false, false end
	local ok, result = pcall(t2.Validate, p45)
	if not ok then return false, true end
	if type(result) ~= "table" then
		if type(result) == "boolean" then return result, false end
		return false, true
	end
	local v99 = tostring(result.error or "")
	return result.valid == true, v99 == "NETWORK" or v99 == "ERROR"
end

local function v100()
	getgenv().OnyxUILoaded = false
	getgenv().OnyxClosed = true
	v21()
	t2.WindowGeneration += 1
	t2.CurrentWindow = nil
	v17()
	for _, v in { "OnyxKeyWindow", "OnyxKeylessWindow" } do
		for _, v2 in v7:GetChildren() do
			if v2.Name == v then v2:Destroy() end
		end
	end
end

-- ★ Window builder with logo + matching dark style
local function v105(p46, p47, p48)
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = p46
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.DisplayOrder = 1000000
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = v7

	local Frame = Instance.new("Frame")
	Frame.Active = true
	Frame.Size = UDim2.fromScale(1, 1)
	Frame.BackgroundColor3 = t1.Scrim
	Frame.BackgroundTransparency = 1
	Frame.BorderSizePixel = 0
	Frame.Parent = ScreenGui

	local v109 = v37()
	local scale = math.clamp(math.min(math.clamp(math.min(v109.X, v109.Y) / 860, 0.82, 1.12), (v109.X - 20) / p47, (v109.Y - 20) / p48), 0.6, 1.15)

	local CanvasGroup = Instance.new("CanvasGroup")
	CanvasGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	CanvasGroup.Position = UDim2.new(0.5, 0, 0.5, 10)
	CanvasGroup.Size = UDim2.fromOffset(p47, p48)
	CanvasGroup.BackgroundColor3 = t1.Card
	CanvasGroup.BorderSizePixel = 0
	CanvasGroup.GroupTransparency = 1
	CanvasGroup.Parent = ScreenGui
	createUICorner(CanvasGroup, 16)
	createUIStroke(CanvasGroup, t1.Hairline, 1, 0)

	local UIScale = Instance.new("UIScale")
	UIScale.Scale = scale
	UIScale.Parent = CanvasGroup

	local Frame2 = Instance.new("Frame")
	Frame2.Name = "Header"
	Frame2.Active = true
	Frame2.Size = UDim2.new(1, 0, 0, 56)
	Frame2.BackgroundTransparency = 1
	Frame2.Parent = CanvasGroup

	-- ★ Logo
	local LogoHolder = Instance.new("Frame")
	LogoHolder.BackgroundColor3 = t1.Field
	LogoHolder.BorderSizePixel = 0
	LogoHolder.Position = UDim2.fromOffset(18, 16)
	LogoHolder.Size = UDim2.fromOffset(24, 24)
	LogoHolder.Parent = Frame2
	createUICorner(LogoHolder, 6)
	createUIStroke(LogoHolder, t1.Hairline, 1, 0)

	local Logo = Instance.new("ImageLabel")
	Logo.BackgroundTransparency = 1
	Logo.AnchorPoint = Vector2.new(0.5, 0.5)
	Logo.Position = UDim2.fromScale(0.5, 0.5)
	Logo.Size = UDim2.fromOffset(16, 16)
	Logo.ScaleType = Enum.ScaleType.Fit
	Logo.Image = onyxUI.Appearance.Logo
	Logo.ImageColor3 = t1.Text
	Logo.Parent = LogoHolder

	local TextLabel = Instance.new("TextLabel")
	TextLabel.BackgroundTransparency = 1
	TextLabel.Position = UDim2.fromOffset(52, 0)
	TextLabel.Size = UDim2.new(1, -100, 1, 0)
	TextLabel.Font = GothamBold
	TextLabel.TextSize = 17
	TextLabel.TextColor3 = t1.Text
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.Text = ""
	TextLabel.Parent = Frame2

	local TextButton = Instance.new("TextButton")
	TextButton.AnchorPoint = Vector2.new(1, 0.5)
	TextButton.Position = UDim2.new(1, -14, 0.5, 0)
	TextButton.Size = UDim2.fromOffset(28, 28)
	TextButton.BackgroundColor3 = t1.Field
	TextButton.BackgroundTransparency = 1
	TextButton.AutoButtonColor = false
	TextButton.Text = ""
	TextButton.Parent = Frame2
	createUICorner(TextButton, 8)

	local v116
	if lib then
		v116 = createImageLabel(TextButton, "x", 15, t1.TextDim)
		v116.AnchorPoint = Vector2.new(0.5, 0.5)
		v116.Position = UDim2.fromScale(0.5, 0.5)
	else
		v49(TextButton, 11, t1.TextDim)
	end

	local function v117(p49)
		if v116 then v63(v116, p49) else v53(TextButton, p49) end
	end

	TextButton.MouseEnter:Connect(function()
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
		v117(t1.Text)
	end)
	TextButton.MouseLeave:Connect(function()
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
		v117(t1.TextDim)
	end)

	local Frame3 = Instance.new("Frame")
	Frame3.Position = UDim2.fromOffset(18, 56)
	Frame3.Size = UDim2.new(1, -36, 0, 1)
	Frame3.BackgroundColor3 = t1.Hairline
	Frame3.BorderSizePixel = 0
	Frame3.Parent = CanvasGroup

	return {
		gui = ScreenGui,
		scrim = Frame,
		card = CanvasGroup,
		header = Frame2,
		title = TextLabel,
		closeBtn = TextButton
	}
end

local function v119(p50)
	v3:Create(p50.scrim, TweenInfo.new(0.2), { BackgroundTransparency = 0.45 }):Play()
	v3:Create(p50.card, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		GroupTransparency = 0,
		Position = UDim2.new(0.5, 0, 0.5, 0)
	}):Play()
end

local function v120(p51, p52)
	v3:Create(p51.scrim, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
	local tween = v3:Create(p51.card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 10)
	})
	tween:Play()
	tween.Completed:Connect(function()
		if p51.gui then p51.gui:Destroy() end
		if p52 then p52() end
	end)
end

local function createTextButton(p53, p54, p55)
	local TextButton = Instance.new("TextButton")
	TextButton.AutomaticSize = Enum.AutomaticSize.X
	TextButton.Size = UDim2.fromOffset(0, 18)
	TextButton.BackgroundTransparency = 1
	TextButton.AutoButtonColor = false
	TextButton.Text = ""
	TextButton.Parent = p53

	local UIListLayout = Instance.new("UIListLayout")
	UIListLayout.FillDirection = Enum.FillDirection.Horizontal
	UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	UIListLayout.Padding = UDim.new(0, 6)
	UIListLayout.Parent = TextButton

	local v125
	if lib and p55 then
		v125 = createImageLabel(TextButton, p55, 14, t1.TextDim)
		v125.LayoutOrder = 1
	end

	local TextLabel = Instance.new("TextLabel")
	TextLabel.AutomaticSize = Enum.AutomaticSize.X
	TextLabel.Size = UDim2.fromOffset(0, 18)
	TextLabel.BackgroundTransparency = 1
	TextLabel.Font = GothamMedium
	TextLabel.TextSize = 12.5
	TextLabel.TextColor3 = t1.TextDim
	TextLabel.Text = p54
	TextLabel.TextYAlignment = Enum.TextYAlignment.Center
	TextLabel.LayoutOrder = 2
	TextLabel.Parent = TextButton

	TextButton.MouseEnter:Connect(function()
		v3:Create(TextLabel, TweenInfo.new(0.12), { TextColor3 = t1.Text }):Play()
		if v125 then v63(v125, t1.Text) end
	end)
	TextButton.MouseLeave:Connect(function()
		v3:Create(TextLabel, TweenInfo.new(0.12), { TextColor3 = t1.TextDim }):Play()
		if v125 then v63(v125, t1.TextDim) end
	end)
	return TextButton
end

local function v127(p56, p57, p58)
	local Frame = Instance.new("Frame")
	Frame.Position = UDim2.fromOffset(16, p57)
	Frame.Size = UDim2.new(1, -32, 0, 1)
	Frame.BackgroundColor3 = t1.Hairline
	Frame.BorderSizePixel = 0
	Frame.Parent = p56

	local Frame2 = Instance.new("Frame")
	Frame2.Position = UDim2.fromOffset(0, p57 + 1)
	Frame2.Size = UDim2.new(1, 0, 0, p58 - 1)
	Frame2.BackgroundTransparency = 1
	Frame2.Parent = p56
	createUIPadding(Frame2, 16, 16, 0, 0)

	local n3 = 0
	if onyxUI.Shop.Icon and onyxUI.Shop.Icon ~= "" then
		local Frame3 = Instance.new("Frame")
		Frame3.AnchorPoint = Vector2.new(0, 0.5)
		Frame3.Position = UDim2.new(0, 0, 0.5, 0)
		Frame3.Size = UDim2.fromOffset(34, 34)
		Frame3.BackgroundColor3 = t1.Field
		Frame3.BorderSizePixel = 0
		Frame3.Parent = Frame2
		createUICorner(Frame3, 8)
		local ImageLabel = Instance.new("ImageLabel")
		ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		ImageLabel.Position = UDim2.fromScale(0.5, 0.5)
		ImageLabel.Size = UDim2.fromOffset(22, 22)
		ImageLabel.BackgroundTransparency = 1
		ImageLabel.ScaleType = Enum.ScaleType.Fit
		ImageLabel.Image = onyxUI.Shop.Icon
		ImageLabel.Parent = Frame3
		n3 = 46
	end

	local TextLabel = Instance.new("TextLabel")
	TextLabel.BackgroundTransparency = 1
	TextLabel.Position = UDim2.fromOffset(n3, 10)
	TextLabel.Size = UDim2.new(1, -(n3 + 64 + 12), 0, 16)
	TextLabel.Font = GothamBold
	TextLabel.TextSize = 13
	TextLabel.TextColor3 = t1.Text
	TextLabel.Text = onyxUI.Shop.Title or ""
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TextLabel.Parent = Frame2

	local TextLabel2 = Instance.new("TextLabel")
	TextLabel2.BackgroundTransparency = 1
	TextLabel2.Position = UDim2.fromOffset(n3, 29)
	TextLabel2.Size = UDim2.new(1, -(n3 + 64 + 12), 0, 14)
	TextLabel2.Font = GothamMedium
	TextLabel2.TextSize = 11.5
	TextLabel2.TextColor3 = t1.TextDim
	TextLabel2.Text = onyxUI.Shop.Subtitle or ""
	TextLabel2.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel2.TextTruncate = Enum.TextTruncate.AtEnd
	TextLabel2.Parent = Frame2

	local TextButton = Instance.new("TextButton")
	TextButton.AnchorPoint = Vector2.new(1, 0.5)
	TextButton.Position = UDim2.new(1, 0, 0.5, 0)
	TextButton.Size = UDim2.fromOffset(64, 30)
	TextButton.BackgroundColor3 = t1.Accent
	TextButton.AutoButtonColor = false
	TextButton.Text = ""
	TextButton.Parent = Frame2
	createUICorner(TextButton, 8)

	local UIListLayout = Instance.new("UIListLayout")
	UIListLayout.FillDirection = Enum.FillDirection.Horizontal
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	UIListLayout.Padding = UDim.new(0, 5)
	UIListLayout.Parent = TextButton

	if lib then createImageLabel(TextButton, "shopping-cart", 13, t1.Text).LayoutOrder = 1 end

	local TextLabel3 = Instance.new("TextLabel")
	TextLabel3.AutomaticSize = Enum.AutomaticSize.X
	TextLabel3.Size = UDim2.fromOffset(0, 30)
	TextLabel3.BackgroundTransparency = 1
	TextLabel3.Font = GothamBold
	TextLabel3.TextSize = 12.5
	TextLabel3.TextColor3 = t1.Text
	TextLabel3.Text = onyxUI.Shop.ButtonText or "Buy"
	TextLabel3.TextYAlignment = Enum.TextYAlignment.Center
	TextLabel3.LayoutOrder = 2
	TextLabel3.Parent = TextButton

	TextButton.MouseEnter:Connect(function()
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundColor3 = t1.AccentDeep }):Play()
	end)
	TextButton.MouseLeave:Connect(function()
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundColor3 = t1.Accent }):Play()
	end)
	TextButton.MouseButton1Click:Connect(function()
		if onyxUI.Shop.Link == "" then
			onyxUI:Notify("Shop", "No shop link configured", 3, "warning")
		else
			v71(onyxUI.Shop.Link)
			onyxUI:Notify("Shop", "Link copied to clipboard", 2, "copy")
		end
	end)
end

local function v138()
	local v139 = v20()
	t2.CurrentWindow = "KeyWindow"
	for _, v in v7:GetChildren() do
		if v.Name == "OnyxKeyWindow" then v:Destroy() end
	end

	local Enabled = onyxUI.Shop.Enabled
	local v143 = Enabled and 56
	local OnyxKeyWindow = v105("OnyxKeyWindow", 360, 250 + (v143 or 0))
	local gui = OnyxKeyWindow.gui
	local card = OnyxKeyWindow.card

	OnyxKeyWindow.title.Text = onyxUI.Appearance.Title

	local TextLabel = Instance.new("TextLabel")
	TextLabel.BackgroundTransparency = 1
	TextLabel.Position = UDim2.fromOffset(18, 68)
	TextLabel.Size = UDim2.new(1, -36, 0, 16)
	TextLabel.Font = GothamMedium
	TextLabel.TextSize = 12.5
	TextLabel.TextColor3 = t1.TextDim
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TextLabel.Text = onyxUI.Appearance.Subtitle
	TextLabel.Parent = card

	local Frame = Instance.new("Frame")
	Frame.Position = UDim2.fromOffset(18, 94)
	Frame.Size = UDim2.new(1, -36, 0, 46)
	Frame.BackgroundColor3 = t1.Field
	Frame.BorderSizePixel = 0
	Frame.Parent = card
	createUICorner(Frame, 10)
	createUIPadding(Frame, 14, 14, 0, 0)

	local TextBox = Instance.new("TextBox")
	TextBox.BackgroundTransparency = 1
	TextBox.Size = UDim2.fromScale(1, 1)
	TextBox.Font = RobotoMono
	TextBox.TextSize = 14
	TextBox.TextColor3 = t1.Text
	TextBox.PlaceholderText = "key"
	TextBox.PlaceholderColor3 = t1.TextFaint
	TextBox.Text = ""
	TextBox.ClearTextOnFocus = false
	TextBox.TextXAlignment = Enum.TextXAlignment.Center
	TextBox.TextTruncate = Enum.TextTruncate.AtEnd
	TextBox.Parent = Frame

	local Frame2 = Instance.new("Frame")
	Frame2.AnchorPoint = Vector2.new(0.5, 1)
	Frame2.Position = UDim2.new(0.5, 0, 1, 0)
	Frame2.Size = UDim2.new(1, 0, 0, 1.5)
	Frame2.BackgroundColor3 = t1.Hairline
	Frame2.BorderSizePixel = 0
	Frame2.Parent = Frame
	createUICorner(Frame2, 100)

	local function v151(p59)
		v3:Create(Frame2, TweenInfo.new(0.14), { BackgroundColor3 = p59 }):Play()
	end

	local TextButton = Instance.new("TextButton")
	TextButton.Position = UDim2.fromOffset(18, 154)
	TextButton.Size = UDim2.new(1, -36, 0, 44)
	TextButton.BackgroundColor3 = t1.Primary
	TextButton.AutoButtonColor = false
	TextButton.Text = ""
	TextButton.Parent = card
	createUICorner(TextButton, 10)

	local TextLabel2 = Instance.new("TextLabel")
	TextLabel2.BackgroundTransparency = 1
	TextLabel2.Size = UDim2.fromScale(1, 1)
	TextLabel2.Font = GothamBold
	TextLabel2.TextSize = 14
	TextLabel2.TextColor3 = t1.PrimaryText
	TextLabel2.Text = "Verify"
	TextLabel2.Parent = TextButton

	TextButton.MouseEnter:Connect(function()
		if TextButton.Active == false then return end
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundTransparency = 0.12 }):Play()
	end)
	TextButton.MouseLeave:Connect(function()
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
	end)

	local Frame3 = Instance.new("Frame")
	Frame3.Position = UDim2.fromOffset(18, 212)
	Frame3.Size = UDim2.new(1, -36, 0, 18)
	Frame3.BackgroundTransparency = 1
	Frame3.Parent = card

	local UIListLayout = Instance.new("UIListLayout")
	UIListLayout.FillDirection = Enum.FillDirection.Horizontal
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	UIListLayout.Padding = UDim.new(0, 14)
	UIListLayout.Parent = Frame3

	local getKey = createTextButton(Frame3, "Get key", "key-round")
	getKey.LayoutOrder = 1

	if onyxUI.Links.Discord ~= "" then
		local discord = createTextButton(Frame3, "Discord", "message-circle")
		discord.LayoutOrder = 2
		discord.MouseButton1Click:Connect(function()
			v71(onyxUI.Links.Discord)
			onyxUI:Notify("Discord", "Invite link copied", 2, "discord")
		end)
	end

	if Enabled then v127(card, 250, 56) end

	local u158, u159, u160 = false, false, false
	local n4 = 0

	local function v162(p60, p61)
		TextButton.Active = p60
		TextLabel2.Text = p61 or "Verify"
		TextLabel2.TextTransparency = p60 and 0 or 0.4
		TextBox.TextEditable = p60
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundTransparency = p60 and 0 or 0.45 }):Play()
	end

	local function v163(p62, p63)
		if p62 == "idle" then
			TextLabel.Text = onyxUI.Appearance.Subtitle
			TextLabel.TextColor3 = t1.TextDim
			v151(t1.Hairline)
		elseif p62 == "focus" then
			v151(t1.Accent)
		elseif p62 == "verifying" then
			TextLabel.Text = "Verifying…"
			TextLabel.TextColor3 = t1.Accent
			v151(t1.Accent)
		elseif p62 == "error" then
			TextLabel.Text = p63 or "Invalid key"
			TextLabel.TextColor3 = t1.Error
			v151(t1.Error)
		elseif p62 == "success" then
			TextLabel.Text = "Verified"
			TextLabel.TextColor3 = t1.Success
			v151(t1.Success)
		end
	end

	local function v169()
		if not u158 then
			if not u159 and not u160 then
				u158 = true
				local v170 = v139
				local scriptKey = TextBox.Text:gsub("%s+", "")
				if scriptKey == "" then
					u158 = false
					onyxUI:Notify("Hold on", "Enter your key first", 3, "warning")
					return
				end

				v162(false, "Checking…")
				v163("verifying")
				task.wait(0.3)
				if not v24(v170, gui) then return end

				local v172 = false
				local s1 = "Invalid key"
				local v174 = false

				if t2.Validate then
					local ok, result, result2 = pcall(t2.Validate, scriptKey)
					if not ok then
						s1 = "Network error"; v174 = true
					elseif type(result) == "table" then
						v172 = result.valid == true
						local t3 = {
							KEY_INVALID = "Key not found", KEY_EXPIRED = "Key has expired",
							HWID_BANNED = "Hardware banned", KEY_INVALIDATED = "Key was revoked",
							HWID_MISMATCH = "HWID limit reached", ALREADY_USED = "Key already redeemed",
							REVOKED = "Key was revoked", SERVICE_NOT_FOUND = "Service not found",
							SERVICE_MISMATCH = "Wrong service", PREMIUM_REQUIRED = "Premium required",
							ERROR = "Network error", NETWORK = "Network error"
						}
						local v179 = tostring(result.error or "")
						s1 = t3[v179] or result.message or v179 ~= "" and v179 or "Invalid key"
						v174 = v179 == "NETWORK" or v179 == "ERROR"
						if v179 == "HWID_BANNED" then
							task.delay(2, function()
								if v24(v170, gui) then
									pcall(function() cloneref_(v5.LocalPlayer):Kick("Hardware banned") end)
								end
							end)
						end
					elseif type(result) == "boolean" then
						v172 = result
						s1 = result2 or s1
					else
						s1 = "Invalid verification response"; v174 = true
					end
				else
					s1 = "No verify function set"
				end

				if not v24(v170, gui) then return end

				if v172 then
					u160 = true
					OnyxKeyWindow.closeBtn.Active = false
					TextButton.Active = false
					v31(scriptKey)
					getgenv().SCRIPT_KEY = scriptKey
					getgenv().OnyxUILoaded = false
					n4 = 0
					v163("success")
					onyxUI:Notify("Welcome", "Key verified", 2, "success")
					task.wait(0.6)
					if not v24(v170, gui) then return end
					v120(OnyxKeyWindow, function()
						v14(onyxUI.Callbacks.OnSuccess)
					end)
				else
					v163("error", s1)
					onyxUI:Notify(v174 and "Error" or "Denied", s1, 4, "error")
					v14(onyxUI.Callbacks.OnFail, s1)
					if v174 then
						u158 = false; v162(true); return
					end
					n4 += 1
					if n4 >= 3 then
						local v180 = n4 >= 5 and 15 or 5
						u159 = true; u158 = false
						v162(false, string.format("Wait %ds", v180))
						v22(task.spawn(function()
							for i = v180, 1, -1 do
								if not v24(v170, gui) then return end
								TextLabel.Text = string.format("Too many attempts — wait %ds", i)
								TextLabel.TextColor3 = t1.Error
								TextLabel2.Text = string.format("Wait %ds", i)
								task.wait(1)
							end
							if not v24(v170, gui) then return end
							u159 = false
							v162(true)
							v163("idle")
						end))
					else
						u158 = false; v162(true)
					end
				end
				return
			end
		end
	end

	TextButton.MouseButton1Click:Connect(v169)
	TextBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			v169()
		elseif not u159 and not u158 and TextLabel.TextColor3 ~= t1.Error then
			v163("idle")
		end
	end)
	TextBox.Focused:Connect(function()
		if not u159 and not u158 and TextLabel.TextColor3 ~= t1.Error then
			v163("focus")
		end
	end)
	TextBox:GetPropertyChangedSignal("Text"):Connect(function()
		if not u159 then
			if not u158 and TextLabel.TextColor3 == t1.Error then
				v163("idle"); v151(t1.Accent)
			end
		end
	end)
	getKey.MouseButton1Click:Connect(function()
		if onyxUI.Links.GetKey == "" then
			onyxUI:Notify("Unavailable", "No key link configured", 3, "warning")
		else
			v71(onyxUI.Links.GetKey)
			onyxUI:Notify("Get key", "Link copied to clipboard", 2, "copy")
		end
	end)
	OnyxKeyWindow.closeBtn.MouseButton1Click:Connect(function()
		if u160 then return end
		u160 = true
		OnyxKeyWindow.closeBtn.Active = false
		TextButton.Active = false
		TextBox.TextEditable = false
		getgenv().OnyxClosed = true
		onyxUI:Notify("Closed", "Key window dismissed", 2, "close")
		v120(OnyxKeyWindow, function()
			v100()
			v14(onyxUI.Callbacks.OnClose)
		end)
	end)

	v64(OnyxKeyWindow.header, card)
	v162(true)
	v163("idle")
	v119(OnyxKeyWindow)
end

local function v182()
	v20()
	t2.CurrentWindow = "KeylessWindow"
	for _, v in v7:GetChildren() do
		if v.Name == "OnyxKeylessWindow" then v:Destroy() end
	end

	local Enabled = onyxUI.Shop.Enabled
	local OnyxKeylessWindow = v105("OnyxKeylessWindow", 360, 210 + (Enabled and 56 or 0))
	local card = OnyxKeylessWindow.card

	OnyxKeylessWindow.title.Text = onyxUI.Appearance.KeylessTitle

	local TextLabel = Instance.new("TextLabel")
	TextLabel.BackgroundTransparency = 1
	TextLabel.Position = UDim2.fromOffset(18, 72)
	TextLabel.Size = UDim2.new(1, -36, 0, 40)
	TextLabel.Font = GothamMedium
	TextLabel.TextSize = 13
	TextLabel.TextColor3 = t1.TextDim
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.TextYAlignment = Enum.TextYAlignment.Top
	TextLabel.TextWrapped = true
	TextLabel.Text = onyxUI.Appearance.KeylessSubtitle
	TextLabel.Parent = card

	local TextButton = Instance.new("TextButton")
	TextButton.Position = UDim2.fromOffset(18, 124)
	TextButton.Size = UDim2.new(1, -36, 0, 44)
	TextButton.BackgroundColor3 = t1.Primary
	TextButton.AutoButtonColor = false
	TextButton.Text = ""
	TextButton.Parent = card
	createUICorner(TextButton, 10)

	local TextLabel2 = Instance.new("TextLabel")
	TextLabel2.BackgroundTransparency = 1
	TextLabel2.Size = UDim2.fromScale(1, 1)
	TextLabel2.Font = GothamBold
	TextLabel2.TextSize = 14
	TextLabel2.TextColor3 = t1.PrimaryText
	TextLabel2.Text = "Continue"
	TextLabel2.Parent = TextButton

	TextButton.MouseEnter:Connect(function()
		if TextButton.Active == false then return end
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundTransparency = 0.12 }):Play()
	end)
	TextButton.MouseLeave:Connect(function()
		v3:Create(TextButton, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
	end)

	if onyxUI.Links.Discord ~= "" then
		local Frame = Instance.new("Frame")
		Frame.Position = UDim2.fromOffset(18, 180)
		Frame.Size = UDim2.new(1, -36, 0, 18)
		Frame.BackgroundTransparency = 1
		Frame.Parent = card
		local UIListLayout = Instance.new("UIListLayout")
		UIListLayout.FillDirection = Enum.FillDirection.Horizontal
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		UIListLayout.Parent = Frame
		createTextButton(Frame, "Discord", "message-circle").MouseButton1Click:Connect(function()
			v71(onyxUI.Links.Discord)
			onyxUI:Notify("Discord", "Invite link copied", 2, "discord")
		end)
	end

	if Enabled then v127(card, 210, 56) end

	local u193 = false
	TextButton.MouseButton1Click:Connect(function()
		if u193 then return end
		u193 = true
		OnyxKeylessWindow.closeBtn.Active = false
		TextButton.Active = false
		getgenv().SCRIPT_KEY = "KEYLESS"
		getgenv().OnyxUILoaded = false
		onyxUI:Notify("Ready", "Script loaded", 2, "success")
		v120(OnyxKeylessWindow, function()
			v14(onyxUI.Callbacks.OnSuccess)
		end)
	end)
	OnyxKeylessWindow.closeBtn.MouseButton1Click:Connect(function()
		if u193 then return end
		u193 = true
		OnyxKeylessWindow.closeBtn.Active = false
		TextButton.Active = false
		getgenv().OnyxClosed = true
		onyxUI:Notify("Closed", "Window dismissed", 2, "close")
		v120(OnyxKeylessWindow, function()
			v100()
			v14(onyxUI.Callbacks.OnClose)
		end)
	end)
	v64(OnyxKeylessWindow.header, card)
	v119(OnyxKeylessWindow)
end

local function v194(p64) v57(); v30(); v14(p64) end

local function v195(p65)
	onyxUI:Notify("Access granted", "Keyless access approved", 3, "success")
	task.wait(0.3)
	if p65 and p65 ~= t2.SessionGeneration then return end
	getgenv().SCRIPT_KEY = "KEYLESS"
	getgenv().OnyxUILoaded = false
	v14(onyxUI.Callbacks.OnSuccess)
end

onyxUI.Launch = function()
	local v196 = v21()
	t2.IsJunkieMode = false
	t2.Junkie = nil
	t2.Validate = onyxUI.Callbacks.OnVerify
	getgenv().OnyxClosed = false

	local SCRIPT_KEY = getgenv().SCRIPT_KEY
	if SCRIPT_KEY and SCRIPT_KEY ~= "" then
		if SCRIPT_KEY == "KEYLESS" and onyxUI.Options.Keyless == true then
			onyxUI:Notify("Welcome back", "Script loaded", 2, "success")
			v14(onyxUI.Callbacks.OnSuccess)
			return
		end
		if SCRIPT_KEY ~= "KEYLESS" and t2.Validate and v96(SCRIPT_KEY) then
			onyxUI:Notify("Welcome back", "Key validated", 2, "success")
			v14(onyxUI.Callbacks.OnSuccess)
			return
		end
		getgenv().SCRIPT_KEY = nil
	end

	v194(function()
		if v196 ~= t2.SessionGeneration then return end
		if onyxUI.Options.Keyless == true then
			if onyxUI.Options.KeylessUI == false then v195(v196); return end
			v182()
			while v196 == t2.SessionGeneration and not getgenv().SCRIPT_KEY do task.wait(0.1) end
			return
		end

		if onyxUI.Storage.AutoLoad and t2.Validate then
			local v198 = v32()
			if v198 and v198 ~= "" then
				onyxUI:Notify("Checking", "Validating saved key…", 2, "info")
				task.wait(0.4)
				if v196 ~= t2.SessionGeneration then return end
				local v199, v200 = v96(v198)
				if v199 then
					getgenv().SCRIPT_KEY = v198
					onyxUI:Notify("Welcome back", "Saved key confirmed", 2, "success")
					v14(onyxUI.Callbacks.OnSuccess)
					return
				end
				if v200 then
					onyxUI:Notify("Network error", "Saved key could not be verified", 4, "error")
				else
					v35()
					onyxUI:Notify("Expired", "Saved key is no longer valid", 3, "warning")
				end
				task.wait(0.6)
				if v196 ~= t2.SessionGeneration then return end
			end
		end

		v138()
		while v196 == t2.SessionGeneration and not getgenv().SCRIPT_KEY do task.wait(0.1) end
	end)
end

onyxUI.LaunchJunkie = function(p66, p67)
	assert(p67 and p67.Service and p67.Identifier and p67.Provider, "Config required: Service, Identifier, Provider")
	local v201 = v21()
	t2.IsJunkieMode = true
	local SCRIPT_KEY = getgenv().SCRIPT_KEY
	getgenv().OnyxClosed = false

	v194(function()
		if v201 ~= t2.SessionGeneration then return end
		local ok, junkie = pcall(function()
			return loadstring(game:HttpGet("https://jnkie.com/sdk/library.lua"))()
		end)
		if v201 ~= t2.SessionGeneration then return end
		if not ok or not junkie then
			onyxUI:Notify("Error", "Failed to load Junkie SDK", 5, "error")
			return
		end

		junkie.service = p67.Service
		junkie.identifier = p67.Identifier
		junkie.provider = p67.Provider
		t2.Junkie = junkie

		if onyxUI.Links.GetKey == "" then
			pcall(function() onyxUI.Links.GetKey = junkie.get_key_link() end)
		end

		t2.Validate = function(p68) return junkie.check_key(p68) end

		if SCRIPT_KEY and SCRIPT_KEY ~= "" then
			local ok2, result = pcall(function() return junkie.check_key(SCRIPT_KEY) end)
			if v201 ~= t2.SessionGeneration then return end
			if ok2 and result and result.valid then
				onyxUI:Notify("Welcome back", "Key validated", 2, "success")
				v14(onyxUI.Callbacks.OnSuccess)
				return
			end
			getgenv().SCRIPT_KEY = nil
			local error = type(result) == "table" and result.error or nil
			if not ok2 or error == "NETWORK" or error == "ERROR" then
				onyxUI:Notify("Network error", "Existing key could not be verified", 4, "error")
			end
		end

		if onyxUI.Options.Keyless == nil then
			local ok2, result = pcall(function() return junkie.check_key("KEYLESS") end)
			if v201 ~= t2.SessionGeneration then return end
			if ok2 and result and result.valid then
				if onyxUI.Options.KeylessUI == false then v195(v201); return end
				v182()
				while v201 == t2.SessionGeneration and not getgenv().SCRIPT_KEY do task.wait(0.1) end
				return
			end
		elseif onyxUI.Options.Keyless == true then
			if onyxUI.Options.KeylessUI == false then v195(v201); return end
			v182()
			while v201 == t2.SessionGeneration and not getgenv().SCRIPT_KEY do task.wait(0.1) end
			return
		end

		if onyxUI.Storage.AutoLoad then
			local v210 = v32()
			if v210 and v210 ~= "" then
				onyxUI:Notify("Checking", "Validating saved key…", 2, "info")
				task.wait(0.4)
				if v201 ~= t2.SessionGeneration then return end
				local ok2, result = pcall(function() return junkie.check_key(v210) end)
				if v201 ~= t2.SessionGeneration then return end
				if ok2 and result and result.valid then
					getgenv().SCRIPT_KEY = v210
					onyxUI:Notify("Welcome back", "Saved key confirmed", 2, "success")
					v14(onyxUI.Callbacks.OnSuccess)
					return
				end
				local error = type(result) == "table" and result.error or nil
				if not ok2 or error == "NETWORK" or error == "ERROR" then
					onyxUI:Notify("Network error", "Saved key could not be verified", 4, "error")
				else
					v35()
					onyxUI:Notify("Expired", "Saved key is no longer valid", 3, "warning")
				end
				task.wait(0.6)
				if v201 ~= t2.SessionGeneration then return end
			end
		end

		v138()
		while v201 == t2.SessionGeneration and not getgenv().SCRIPT_KEY do task.wait(0.1) end
	end)
end

onyxUI.GetSavedKey = function() return v32() end
onyxUI.ClearSavedKey = function() return v35() end
onyxUI.Destroy = function() v100() end
getgenv().OnyxUI = onyxUI

return onyxUI