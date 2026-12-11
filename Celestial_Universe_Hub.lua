-- Celestial Universe Hub
-- New menu layout (themes, animated border, tabs, draggable, floating toggle button)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

------------------------------------------------------------------ gui parent
local function getParent()
	local ok, ui = pcall(function()
		return (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if ok and ui then
		return ui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local parent = getParent()
if parent:FindFirstChild("CelestialUniverseHub") then
	parent.CelestialUniverseHub:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CelestialUniverseHub"
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.ResetOnSpawn = false
screenGui.Parent = parent

------------------------------------------------------------------ themes
local themes = {
	{name = "Demon Purple", mainBg = Color3.fromRGB(20, 10, 30), accent = Color3.fromRGB(170, 0, 255), text = Color3.fromRGB(220, 180, 255), buttonBg = Color3.fromRGB(35, 20, 50), g1 = Color3.fromRGB(170, 0, 255), g2 = Color3.fromRGB(80, 0, 160)},
	{name = "Cyber Blue", mainBg = Color3.fromRGB(10, 15, 30), accent = Color3.fromRGB(0, 170, 255), text = Color3.fromRGB(180, 220, 255), buttonBg = Color3.fromRGB(20, 30, 50), g1 = Color3.fromRGB(0, 170, 255), g2 = Color3.fromRGB(0, 80, 180)},
	{name = "Blood Red", mainBg = Color3.fromRGB(25, 8, 8), accent = Color3.fromRGB(255, 40, 40), text = Color3.fromRGB(255, 180, 180), buttonBg = Color3.fromRGB(40, 15, 15), g1 = Color3.fromRGB(255, 40, 40), g2 = Color3.fromRGB(150, 0, 0)},
	{name = "Toxic Green", mainBg = Color3.fromRGB(8, 20, 10), accent = Color3.fromRGB(0, 255, 100), text = Color3.fromRGB(180, 255, 200), buttonBg = Color3.fromRGB(15, 35, 20), g1 = Color3.fromRGB(0, 255, 100), g2 = Color3.fromRGB(0, 140, 50)},
	{name = "Gold Royal", mainBg = Color3.fromRGB(20, 15, 5), accent = Color3.fromRGB(255, 200, 50), text = Color3.fromRGB(255, 230, 150), buttonBg = Color3.fromRGB(35, 28, 10), g1 = Color3.fromRGB(255, 200, 50), g2 = Color3.fromRGB(180, 120, 0)},
	{name = "Neon Pink", mainBg = Color3.fromRGB(25, 8, 20), accent = Color3.fromRGB(255, 50, 180), text = Color3.fromRGB(255, 180, 230), buttonBg = Color3.fromRGB(40, 15, 30), g1 = Color3.fromRGB(255, 50, 180), g2 = Color3.fromRGB(160, 0, 100)},
	{name = "Midnight", mainBg = Color3.fromRGB(8, 8, 12), accent = Color3.fromRGB(120, 120, 255), text = Color3.fromRGB(200, 200, 255), buttonBg = Color3.fromRGB(18, 18, 28), g1 = Color3.fromRGB(100, 100, 255), g2 = Color3.fromRGB(40, 40, 120)},
	{name = "Aqua Cyan", mainBg = Color3.fromRGB(5, 18, 22), accent = Color3.fromRGB(0, 230, 255), text = Color3.fromRGB(160, 240, 255), buttonBg = Color3.fromRGB(10, 30, 35), g1 = Color3.fromRGB(0, 220, 255), g2 = Color3.fromRGB(0, 120, 160)},
}

local theme = themes[1]
local updaters = {}

local function themed(fn)
	table.insert(updaters, fn)
	fn()
end

local function applyTheme(t)
	theme = t
	for _, fn in ipairs(updaters) do
		pcall(fn)
	end
end

------------------------------------------------------------------ dragging
local function makeDraggable(obj)
	local dragging, startInput, startPos, startObj

	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = input.Position
			startObj = obj.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - startPos
			obj.Position = UDim2.new(startObj.X.Scale, startObj.X.Offset + d.X, startObj.Y.Scale, startObj.Y.Offset + d.Y)
		end
	end)
end

------------------------------------------------------------------ main window
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 430, 0, 370)
frame.Position = UDim2.new(0.5, -215, 0.5, -185)
frame.BackgroundTransparency = 0.25
frame.Active = true
frame.ClipsDescendants = true
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 20)
makeDraggable(frame)

local frameGrad = Instance.new("UIGradient", frame)
local frameStroke = Instance.new("UIStroke", frame)

themed(function()
	frame.BackgroundColor3 = theme.mainBg
	frameGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.g1),
		ColorSequenceKeypoint.new(0.5, theme.g2),
		ColorSequenceKeypoint.new(1, theme.g1),
	})
end)

task.spawn(function()
	while frame.Parent do
		local t = tick()
		frameGrad.Offset = Vector2.new(t % 5 / 5, 0)
		frameStroke.Color = Color3.fromHSV(t % 5 / 5, 1, 1)
		frameStroke.Thickness = 2 + math.sin(t * 3)
		RunService.Heartbeat:Wait()
	end
end)

-- title
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -20, 0, 26)
title.Position = UDim2.new(0, 10, 0, 6)
title.BackgroundTransparency = 1
title.Text = "CELESTIAL UNIVERSE HUB 🌌"
title.Font = Enum.Font.GothamBold
title.TextSize = 15
themed(function()
	title.TextColor3 = theme.text
end)

-- tab column + pages
local tabList = Instance.new("ScrollingFrame", frame)
tabList.Size = UDim2.new(0, 110, 1, -46)
tabList.Position = UDim2.new(0, 15, 0, 36)
tabList.BackgroundTransparency = 1
tabList.ScrollBarThickness = 0
tabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabList.CanvasSize = UDim2.new()
Instance.new("UIListLayout", tabList).Padding = UDim.new(0, 6)

local pageHolder = Instance.new("Frame", frame)
pageHolder.Size = UDim2.new(1, -145, 1, -46)
pageHolder.Position = UDim2.new(0, 135, 0, 36)
pageHolder.BackgroundTransparency = 1

local pages = {}

local function styleButton(btn, height)
	btn.Size = UDim2.new(1, -10, 0, height)
	btn.Font = Enum.Font.GothamSemibold
	btn.AutoButtonColor = false
	btn.TextWrapped = true
	Instance.new("UICorner", btn)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Thickness = 1.2
	themed(function()
		btn.BackgroundColor3 = theme.buttonBg
		btn.TextColor3 = theme.text
		stroke.Color = theme.accent
	end)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = theme.buttonBg:Lerp(Color3.new(1, 1, 1), 0.12)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = theme.buttonBg}):Play()
	end)
end

local function addTab(name)
	local page = Instance.new("ScrollingFrame", pageHolder)
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 3
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new()
	page.Visible = false
	Instance.new("UIListLayout", page).Padding = UDim.new(0, 6)
	table.insert(pages, page)

	local tab = Instance.new("TextButton", tabList)
	tab.Text = name
	tab.TextSize = 13.5
	styleButton(tab, 42)
	tab.MouseButton1Click:Connect(function()
		for _, p in ipairs(pages) do
			p.Visible = false
		end
		page.Visible = true
	end)

	if #pages == 1 then
		page.Visible = true
	end
	return page
end

local function addButton(page, text, callback)
	local b = Instance.new("TextButton", page)
	b.Text = text
	b.TextSize = 13
	styleButton(b, 40)
	b.MouseButton1Click:Connect(function()
		callback(b)
	end)
	return b
end

local function addToggle(page, text, callback)
	local state = false
	local b = Instance.new("TextButton", page)
	b.TextSize = 13
	styleButton(b, 40)
	local function refresh()
		b.Text = text .. ": " .. (state and "ON" or "OFF")
	end
	refresh()
	b.MouseButton1Click:Connect(function()
		state = not state
		refresh()
		callback(state)
	end)
	return b
end

local function addLabel(page, text, height)
	local l = Instance.new("TextLabel", page)
	l.Size = UDim2.new(1, -10, 0, height or 40)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = Enum.Font.GothamBold
	l.TextSize = 14
	l.TextWrapped = true
	l.TextYAlignment = Enum.TextYAlignment.Top
	themed(function()
		l.TextColor3 = theme.text
	end)
	return l
end

------------------------------------------------------------------ helpers
local function getHumanoid()
	local c = LocalPlayer.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

------------------------------------------------------------------ SHIELD tab
local shield = addTab("SHIELD 🛡")

local defaultFallHeight = workspace.FallenPartsDestroyHeight
addToggle(shield, "💨 Anti-Void", function(on)
	workspace.FallenPartsDestroyHeight = on and (0 / 0) or defaultFallHeight
end)

local antiVoidTP = false
addToggle(shield, "👑 Anti-Void Rescue", function(on)
	antiVoidTP = on
end)

local antiSit = false
addToggle(shield, "🚫 Anti-Sit", function(on)
	antiSit = on
	local hum = getHumanoid()
	if hum then
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, not on)
		if on then
			hum.Sit = false
		end
	end
end)

local antiFling = false
addToggle(shield, "🔥 Anti-Fling", function(on)
	antiFling = on
end)

local antiAfkConn
addToggle(shield, "😴 Anti-AFK", function(on)
	if on then
		antiAfkConn = LocalPlayer.Idled:Connect(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	elseif antiAfkConn then
		antiAfkConn:Disconnect()
		antiAfkConn = nil
	end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	if antiSit then
		local hum = char:WaitForChild("Humanoid")
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	end
end)

------------------------------------------------------------------ MOVE tab
local move = addTab("MOVE ⚡")

local noclip = false
addToggle(move, "👻 Noclip", function(on)
	noclip = on
end)

local infJump = false
addToggle(move, "🦘 Infinite Jump", function(on)
	infJump = on
end)

local speeds = {16, 32, 50, 80, 120}
local speedIndex = 1
addButton(move, "🏃 Walk Speed: 16", function(b)
	speedIndex = speedIndex % #speeds + 1
	local hum = getHumanoid()
	if hum then
		hum.WalkSpeed = speeds[speedIndex]
	end
	b.Text = "🏃 Walk Speed: " .. speeds[speedIndex]
end)

local jumps = {50, 80, 120, 200}
local jumpIndex = 0
addButton(move, "⬆ Jump Power: 50", function(b)
	jumpIndex = jumpIndex % #jumps + 1
	local hum = getHumanoid()
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = jumps[jumpIndex]
	end
	b.Text = "⬆ Jump Power: " .. jumps[jumpIndex]
end)

local spin = false
addToggle(move, "🌀 Spin", function(on)
	spin = on
end)

------------------------------------------------------------------ THEMES tab
local themeTab = addTab("THEMES 🎨")
for _, t in ipairs(themes) do
	addButton(themeTab, "🎨 " .. t.name, function()
		applyTheme(t)
	end)
end

------------------------------------------------------------------ CREDITS tab
local credits = addTab("CREDITS 🍂")
addLabel(credits, "CELESTIAL UNIVERSE HUB 🌌\n\nCELESTIAL GODVERSE\n\nDrag the window by its background. Use the round button to hide or show the menu.", 200)

------------------------------------------------------------------ loops
RunService.Stepped:Connect(function()
	local char = LocalPlayer.Character
	if not char then return end

	if noclip then
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then
				p.CanCollide = false
			end
		end
	end

	if antiFling then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				for _, p in ipairs(plr.Character:GetDescendants()) do
					if p:IsA("BasePart") then
						p.CanCollide = false
					end
				end
			end
		end
	end

	if spin then
		local root = getRoot()
		if root then
			root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(20), 0)
		end
	end
end)

RunService.Heartbeat:Connect(function()
	if antiVoidTP then
		local root = getRoot()
		if root and root.Position.Y < -50 then
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = CFrame.new(root.Position.X, 45, root.Position.Z)
		end
	end
end)

UserInputService.JumpRequest:Connect(function()
	if infJump then
		local hum = getHumanoid()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

------------------------------------------------------------------ floating toggle button
local toggleBtn = Instance.new("TextButton", screenGui)
toggleBtn.Size = UDim2.new(0, 70, 0, 70)
toggleBtn.Position = UDim2.new(0, 20, 0.5, 0)
toggleBtn.BackgroundTransparency = 0.2
toggleBtn.Text = "🌌"
toggleBtn.TextSize = 32
toggleBtn.Font = Enum.Font.GothamBlack
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)
local toggleStroke = Instance.new("UIStroke", toggleBtn)
toggleStroke.Thickness = 3
toggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
themed(function()
	toggleBtn.BackgroundColor3 = theme.mainBg
	toggleBtn.TextColor3 = theme.accent
end)
task.spawn(function()
	while toggleBtn.Parent do
		toggleStroke.Color = Color3.fromHSV(tick() % 5 / 5, 0.85, 1)
		task.wait(0.03)
	end
end)
makeDraggable(toggleBtn)
toggleBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)
