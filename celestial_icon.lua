-- Celestial Godverse icon, built from UI shapes (no image upload needed).
-- Paste this ABOVE `local function func1()` in your script.

local function createIcon(parent, size)
	size = size or 80
	local icon = Instance.new("Frame")
	icon.Name = "CelestialIcon"
	icon.Size = UDim2.new(0, size, 0, size)
	-- floats just above the parent window, centered
	icon.Position = UDim2.new(0.5, -size / 2, 0, -size - 8)
	icon.BackgroundColor3 = Color3.fromRGB(20, 12, 50)
	icon.BorderSizePixel = 0
	icon.ZIndex = 5
	icon.Parent = parent
	Instance.new("UICorner", icon).CornerRadius = UDim.new(0.22, 0)

	local grad = Instance.new("UIGradient")
	grad.Rotation = 45
	grad.Color = ColorSequence.new(Color3.fromRGB(11, 8, 32), Color3.fromRGB(88, 44, 160))
	grad.Parent = icon

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(183, 156, 255)
	stroke.Transparency = 0.3
	stroke.Parent = icon

	-- portal ring (gold)
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.new(0.5, 0, 0.55, 0)
	ring.Size = UDim2.new(0.62, 0, 0.62, 0)
	ring.BackgroundColor3 = Color3.fromRGB(26, 16, 70)
	ring.BorderSizePixel = 0
	ring.ZIndex = 6
	ring.Parent = icon
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local ringStroke = Instance.new("UIStroke")
	ringStroke.Thickness = math.max(3, size / 16)
	ringStroke.Color = Color3.fromRGB(240, 205, 120)
	ringStroke.Parent = ring

	-- galaxy core (glowing)
	local core = Instance.new("Frame")
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.Position = UDim2.new(0.5, 0, 0.5, 0)
	core.Size = UDim2.new(0.38, 0, 0.38, 0)
	core.BackgroundColor3 = Color3.fromRGB(255, 214, 150)
	core.BorderSizePixel = 0
	core.ZIndex = 7
	core.Parent = ring
	Instance.new("UICorner", core).CornerRadius = UDim.new(1, 0)
	local coreGrad = Instance.new("UIGradient")
	coreGrad.Color = ColorSequence.new(Color3.fromRGB(255, 244, 205), Color3.fromRGB(154, 91, 224))
	coreGrad.Rotation = 90
	coreGrad.Parent = core

	-- top star
	local star = Instance.new("TextLabel")
	star.AnchorPoint = Vector2.new(0.5, 0.5)
	star.Position = UDim2.new(0.5, 0, 0.14, 0)
	star.Size = UDim2.new(0.3, 0, 0.3, 0)
	star.BackgroundTransparency = 1
	star.Text = "✦"
	star.TextScaled = true
	star.TextColor3 = Color3.fromRGB(255, 231, 168)
	star.ZIndex = 8
	star.Parent = icon

	-- side crystals
	for _, x in ipairs({0.14, 0.86}) do
		local crystal = Instance.new("Frame")
		crystal.AnchorPoint = Vector2.new(0.5, 0.5)
		crystal.Position = UDim2.new(x, 0, 0.5, 0)
		crystal.Size = UDim2.new(0.1, 0, 0.1, 0)
		crystal.Rotation = 45
		crystal.BackgroundColor3 = Color3.fromRGB(159, 230, 255)
		crystal.BorderSizePixel = 0
		crystal.ZIndex = 8
		crystal.Parent = icon
	end

	-- tiny stars
	for _, p in ipairs({{0.18, 0.2}, {0.82, 0.22}, {0.2, 0.82}, {0.8, 0.84}}) do
		local dot = Instance.new("Frame")
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.new(p[1], 0, p[2], 0)
		dot.Size = UDim2.new(0, 3, 0, 3)
		dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		dot.BorderSizePixel = 0
		dot.ZIndex = 8
		dot.Parent = icon
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	end

	-- slow spin on the portal ring glow
	task.spawn(function()
		while icon.Parent do
			coreGrad.Rotation = (coreGrad.Rotation + 3) % 360
			task.wait(0.03)
		end
	end)

	return icon
end

-- USAGE: right after each `frame.Parent = screenGui` line in the
-- NameInputGUI, TargetSelectionGUI and TargetNameInputGUI windows, add:
--     createIcon(frame, 80)
--
-- If you uploaded the PNG to Roblox instead, swap this whole function for:
--     local img = Instance.new("ImageLabel")
--     img.Size = UDim2.new(0, 80, 0, 80)
--     img.Position = UDim2.new(0.5, -40, 0, -88)
--     img.BackgroundTransparency = 1
--     img.Image = "rbxassetid://YOUR_ID_HERE"
--     img.Parent = frame
