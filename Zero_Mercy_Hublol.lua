--[[
	Zero Mercy | New Update
	Owner   : otc3130 and Zenex_20102
	Creator : Yadsan_GodVerse
	Discord : https://discord.gg/gW65gk7tg
]]
--I am not responsible for bans!
if _G.ZeroMercyUnload then
	pcall(_G.ZeroMercyUnload)
	task.wait(0.2)
end
local okUI, WindUI = pcall(function()
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
end)
if not okUI or not WindUI then
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title    = "Zero Mercy",
			Text     = "Failed to load WindUI. Check your internet or executor.",
			Duration = 6,
		})
	end)
	error("Zero Mercy: WindUI failed to load — " .. tostring(WindUI), 0)
end
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local Stats            = game:GetService("Stats")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local StarterGui       = game:GetService("StarterGui")
local Lighting         = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera      = workspace.CurrentCamera
local Running        = true
local StartTime      = os.time()
local FPS, Ping      = 0, 0
local OverlayEnabled = false
local CleanScreen    = false
local AutoRejoin     = false
local ShowSpeed      = false
local AfkConnection  = nil
local AfkCount       = 0
local DefaultFOV     = Camera and Camera.FieldOfView or 70
local NamesHidden    = false
local Move = {
	WalkSpeedOn = false, WalkSpeed = 16,
	JumpOn      = false, JumpValue = 50,
	InfJump     = false,
	Fly         = false, FlySpeed  = 60,
	Noclip      = false,
	AutoJump    = false,
	Spin        = false, SpinSpeed = 5,
	Freeze      = false,
	ClickTP     = false,
	AntiVoid    = false,
	LastSafePos = nil,
}
local Esp = { Names = false, Highlight = false }
local DefaultGravity  = workspace.Gravity
local OriginalLighting = {
	Brightness    = Lighting.Brightness,
	ClockTime     = Lighting.ClockTime,
	FogEnd        = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient       = Lighting.Ambient,
}
local Waypoints = {}
local Connections = {}
local function Track(conn)
	table.insert(Connections, conn)
	return conn
end
local function HttpFetch(url)
	local req = (syn and syn.request) or request or http_request
	if req then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and res and (res.StatusCode == 200 or res.Success) then
			return res.Body
		end
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	return ok and body or nil
end
local function FetchJson(url)
	local body = HttpFetch(url)
	if not body then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	return ok and data or nil
end
local function GetChar()
	return LocalPlayer.Character
end
local function GetHum()
	local char = GetChar()
	return char and char:FindFirstChildOfClass("Humanoid")
end
local function GetHRP()
	local char = GetChar()
	return char and char:FindFirstChild("HumanoidRootPart")
end
do
	local frames, elapsed = 0, 0
	Track(RunService.RenderStepped:Connect(function(dt)
		frames  += 1
		elapsed += dt
		if elapsed >= 0.5 then
			FPS = math.floor(frames / elapsed + 0.5)
			frames, elapsed = 0, 0
		end
	end))
end
local function GetPing()
	local ok, item = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]
	end)
	if not ok or not item then return 0 end
	local okV, value = pcall(function() return item:GetValue() end)
	if okV and tonumber(value) then
		return math.floor(value + 0.5)
	end
	okV, value = pcall(function()
		return tonumber(item:GetValueString():gsub(",", "."):match("[%d%.]+"))
	end)
	return (okV and tonumber(value)) and math.floor(value + 0.5) or 0
end
local function GetSpeed()
	local root = GetHRP()
	if not root then return 0 end
	local v = root.AssemblyLinearVelocity
	return math.floor(Vector3.new(v.X, 0, v.Z).Magnitude + 0.5)
end
local function FormatTime(sec)
	sec = math.floor(sec)
	return string.format("%02d:%02d:%02d", sec // 3600, (sec % 3600) // 60, sec % 60)
end
local function Clipboard(text)
	local write = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if write then
		pcall(write, text)
		return true
	end
	return false
end
local function Notify(title, content, icon, duration)
	WindUI:Notify({
		Title    = title,
		Content  = content,
		Icon     = icon or "info",
		Duration = duration or 3,
	})
end
local function CopyWithToast(text, label)
	if Clipboard(text) then
		Notify("Copied", label, "copy", 2)
	else
		Notify("Failed", "Clipboard is not available in this executor", "circle-alert", 3)
	end
end
local HISTORY_FILE = "ZeroMercy/history.json"
local History = {}
local function LoadHistory()
	pcall(function()
		if isfile and isfile(HISTORY_FILE) then
			local data = HttpService:JSONDecode(readfile(HISTORY_FILE))
			if type(data) == "table" then History = data end
		end
	end)
end
local function SaveHistory()
	pcall(function()
		if writefile then
			if makefolder and not (isfolder and isfolder("ZeroMercy")) then
				makefolder("ZeroMercy")
			end
			writefile(HISTORY_FILE, HttpService:JSONEncode(History))
		end
	end)
end
local function PushHistory()
	if game.JobId == "" then return end
	table.insert(History, 1, {
		jobId   = game.JobId,
		placeId = game.PlaceId,
		time    = os.time(),
	})
	while #History > 10 do table.remove(History) end
	SaveHistory()
end
LoadHistory()
local Overlay = Instance.new("ScreenGui")
Overlay.Name           = "ZeroMercy_Overlay"
Overlay.ResetOnSpawn   = false
Overlay.IgnoreGuiInset = true
Overlay.DisplayOrder   = 999
local Box = Instance.new("Frame")
Box.AnchorPoint            = Vector2.new(0.5, 0)
Box.Position               = UDim2.new(0.5, 0, 0, 6)
Box.Size                   = UDim2.fromOffset(230, 28)
Box.BackgroundColor3       = Color3.fromRGB(12, 12, 16)
Box.BackgroundTransparency = 0.2
Box.BorderSizePixel        = 0
Box.Parent                 = Overlay
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent       = Box
local Stroke = Instance.new("UIStroke")
Stroke.Color        = Color3.fromRGB(90, 90, 105)
Stroke.Transparency = 0.5
Stroke.Parent       = Box
local Label = Instance.new("TextLabel")
Label.BackgroundTransparency = 1
Label.Size       = UDim2.fromScale(1, 1)
Label.Font       = Enum.Font.GothamBold
Label.TextSize   = 14
Label.TextColor3 = Color3.fromRGB(240, 240, 245)
Label.Text       = "FPS --  ·  PING --"
Label.Parent     = Box
pcall(function()
	local parent = (gethui and gethui()) or game:GetService("CoreGui")
	local old = parent:FindFirstChild("ZeroMercy_Overlay")
	if old then old:Destroy() end
end)
if not pcall(function()
	Overlay.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end) then
	Overlay.Parent = LocalPlayer:WaitForChild("PlayerGui")
end
local function SyncOverlay()
	Box.Visible = OverlayEnabled and not CleanScreen
end
local Cross = Instance.new("ScreenGui")
Cross.Name           = "ZeroMercy_Crosshair"
Cross.ResetOnSpawn   = false
Cross.IgnoreGuiInset = true
Cross.DisplayOrder   = 998
Cross.Enabled        = false
pcall(function()
	Cross.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not Cross.Parent then Cross.Parent = LocalPlayer:WaitForChild("PlayerGui") end
local CrossColor = Color3.fromRGB(255, 255, 255)
local CrossSize  = 8
local CrossStyle = "Cross"
local CrossParts = {}
local function RebuildCrosshair()
	for _, p in ipairs(CrossParts) do p:Destroy() end
	table.clear(CrossParts)
	local function part(w, h, dx, dy)
		local f = Instance.new("Frame")
		f.AnchorPoint      = Vector2.new(0.5, 0.5)
		f.Position         = UDim2.new(0.5, dx, 0.5, dy)
		f.Size             = UDim2.fromOffset(w, h)
		f.BackgroundColor3 = CrossColor
		f.BorderSizePixel  = 0
		f.Parent           = Cross
		table.insert(CrossParts, f)
		return f
	end
	if CrossStyle == "Dot" then
		local d = part(CrossSize, CrossSize, 0, 0)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = d
	else
		local gap, len, thick = 4, CrossSize, 2
		part(len, thick, -(gap + len // 2), 0)
		part(len, thick,  (gap + len // 2), 0)
		part(thick, len, 0, -(gap + len // 2))
		part(thick, len, 0,  (gap + len // 2))
	end
end
RebuildCrosshair()
local function ApplyMovement()
	local hum = GetHum()
	if not hum then return end
	if Move.WalkSpeedOn then hum.WalkSpeed = Move.WalkSpeed end
	if Move.JumpOn then
		if hum.UseJumpPower then hum.JumpPower = Move.JumpValue
		else hum.JumpHeight = Move.JumpValue end
	end
end
local function ResetMovement()
	local hum = GetHum()
	if hum then
		hum.WalkSpeed = 16
		if hum.UseJumpPower then hum.JumpPower = 50 else hum.JumpHeight = 7.2 end
	end
end
Track(LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.5)
	if Running then ApplyMovement() end
end))
Track(UserInputService.JumpRequest:Connect(function()
	if Running and Move.InfJump then
		local hum = GetHum()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))
local flyBV, flyGyro
local function StopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyGyro then flyGyro:Destroy() flyGyro = nil end
	local hum = GetHum()
	if hum then hum.PlatformStand = false end
end
Track(RunService.RenderStepped:Connect(function()
	if not Running or not Move.Fly then return end
	local hrp, hum = GetHRP(), GetHum()
	if not hrp or not hum then return end
	if not flyBV or flyBV.Parent ~= hrp then
		StopFly()
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		flyBV.Velocity = Vector3.zero
		flyBV.Parent = hrp
		flyGyro = Instance.new("BodyGyro")
		flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		flyGyro.P = 9e4
		flyGyro.Parent = hrp
		hum.PlatformStand = true
	end
	local cam = workspace.CurrentCamera
	local dir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
	flyBV.Velocity = (dir.Magnitude > 0 and dir.Unit or Vector3.zero) * Move.FlySpeed
	flyGyro.CFrame = cam.CFrame
end))
local NoclipParts = {}
local function HookNoclipCache(char)
	table.clear(NoclipParts)
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			table.insert(NoclipParts, part)
		end
	end
	Track(char.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then table.insert(NoclipParts, d) end
	end))
end
if GetChar() then HookNoclipCache(GetChar()) end
Track(LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(0.3)
	if Running then HookNoclipCache(char) end
end))
Track(RunService.Stepped:Connect(function()
	if not Running or not Move.Noclip then return end
	for _, part in ipairs(NoclipParts) do
		if part.Parent and part.CanCollide then
			part.CanCollide = false
		end
	end
end))
local spinBAV
local function SetSpin(state)
	Move.Spin = state
	if state then
		local hrp = GetHRP()
		if hrp then
			spinBAV = Instance.new("BodyAngularVelocity")
			spinBAV.MaxTorque = Vector3.new(0, 9e9, 0)
			spinBAV.AngularVelocity = Vector3.new(0, Move.SpinSpeed, 0)
			spinBAV.Parent = hrp
		end
	elseif spinBAV then
		spinBAV:Destroy()
		spinBAV = nil
	end
end
task.spawn(function()
	while Running do
		task.wait(1)
		local hrp, hum = GetHRP(), GetHum()
		if hrp and hum and hum.FloorMaterial ~= Enum.Material.Air then
			Move.LastSafePos = hrp.CFrame
		end
	end
end)
Track(RunService.Heartbeat:Connect(function()
	if not Running or not Move.AntiVoid then return end
	local hrp = GetHRP()
	if hrp and hrp.Position.Y < (workspace.FallenPartsDestroyHeight or -500) + 50 then
		if Move.LastSafePos then
			hrp.CFrame = Move.LastSafePos + Vector3.new(0, 5, 0)
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
	end
end))
local EspObjects = {}
local function RemoveEsp(player)
	local obj = EspObjects[player]
	if obj then
		if obj.highlight then pcall(function() obj.highlight:Destroy() end) end
		if obj.billboard then pcall(function() obj.billboard:Destroy() end) end
		EspObjects[player] = nil
	end
end
local function CreateEsp(player)
	if player == LocalPlayer then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	RemoveEsp(player)
	local obj = {}
	if Esp.Highlight then
		local hl = Instance.new("Highlight")
		hl.FillColor = Color3.fromRGB(255, 80, 80)
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.6
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Adornee = char
		hl.Parent = char
		obj.highlight = hl
	end
	if Esp.Names then
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.new(0, 200, 0, 40)
		bb.StudsOffset = Vector3.new(0, 3, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = hrp
		bb.Parent = hrp
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextStrokeTransparency = 0.3
		label.TextScaled = true
		label.Font = Enum.Font.GothamBold
		label.Name = "ESPLabel"
		label.Parent = bb
		obj.billboard = bb
	end
	EspObjects[player] = obj
end
local function RefreshAllEsp()
	for _, p in ipairs(Players:GetPlayers()) do
		if Esp.Names or Esp.Highlight then CreateEsp(p) else RemoveEsp(p) end
	end
end
local function ClearAllEsp()
	for player in pairs(EspObjects) do RemoveEsp(player) end
end
Track(RunService.Heartbeat:Connect(function()
	if not Running or not Esp.Names then return end
	local myHRP = GetHRP()
	if not myHRP then return end
	for player, obj in pairs(EspObjects) do
		if obj.billboard and obj.billboard.Parent then
			local label = obj.billboard:FindFirstChild("ESPLabel")
			local tHRP = obj.billboard.Adornee
			if label and tHRP then
				local dist = math.floor((tHRP.Position - myHRP.Position).Magnitude)
				label.Text = player.DisplayName .. " [" .. dist .. "m]"
			end
		end
	end
end))
local function HookEspRespawn(p)
	Track(p.CharacterAdded:Connect(function()
		task.wait(1)
		if Running and (Esp.Names or Esp.Highlight) then CreateEsp(p) end
	end))
end
for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then HookEspRespawn(p) end
end
local function Rejoin()
	local ok, err = pcall(function()
		if #Players:GetPlayers() <= 1 then
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end
	end)
	if not ok then
		Notify("Error", tostring(err), "circle-alert", 5)
	end
end
local HopMinPlayers = 0
local function ServerHop()
	local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
		.. "/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"
	local data = FetchJson(url)
	if not data or not data.data then
		Notify("Error", "Could not fetch the server list", "circle-alert", 4)
		return
	end
	local candidates = {}
	for _, server in ipairs(data.data) do
		if server.id ~= game.JobId and server.playing and server.maxPlayers
			and server.playing < server.maxPlayers
			and server.playing >= HopMinPlayers then
			table.insert(candidates, server.id)
		end
	end
	if #candidates == 0 then
		Notify("Empty", "No servers matching the filter", "circle-alert", 4)
		return
	end
	PushHistory()
	Notify("Server Hop", "Jumping to another server...", "shuffle", 3)
	TeleportService:TeleportToPlaceInstance(game.PlaceId, candidates[math.random(1, #candidates)], LocalPlayer)
end
local function ReturnToPrevious()
	local prev = History[1]
	if not prev then
		Notify("History", "No previous server recorded", "circle-alert", 3)
		return
	end
	if prev.jobId == game.JobId then
		table.remove(History, 1)
		prev = History[1]
		if not prev then
			Notify("History", "No previous server recorded", "circle-alert", 3)
			return
		end
	end
	Notify("History", "Returning to previous server...", "undo-2", 3)
	local ok = pcall(function()
		TeleportService:TeleportToPlaceInstance(prev.placeId, prev.jobId, LocalPlayer)
	end)
	if not ok then
		Notify("Error", "That server is probably gone", "circle-alert", 4)
	end
end
local function Respawn()
	local char = GetChar()
	if not char then
		Notify("No character", "Wait for the respawn", "circle-alert", 3)
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Health = 0
	else
		pcall(function() char:BreakJoints() end)
	end
end
local function SetNamesHidden(state)
	NamesHidden = state
	for _, plr in ipairs(Players:GetPlayers()) do
		local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.DisplayDistanceType = state
					and Enum.HumanoidDisplayDistanceType.None
					or Enum.HumanoidDisplayDistanceType.Viewer
			end)
		end
	end
end
local Window = WindUI:CreateWindow({
	Title        = "Zero Mercy",
	Icon         = "zap",
	Author       = "by Yadsan_GodVerse",
	Folder       = "ZeroMercy",
	Size         = UDim2.fromOffset(580, 460),
	Theme        = "Dark",
	Transparent  = true,
	SideBarWidth = 165,
	User = {
		Enabled   = true,
		Anonymous = false,
		Callback  = function()
			CopyWithToast(LocalPlayer.Name, "@" .. LocalPlayer.Name)
		end,
	},
})
pcall(function()
	Window:Tag({ Title = "@" .. LocalPlayer.Name, Icon = "user", Border = true })
end)
local ChatSection = Window:Section({ Title = "General", Icon = "message-circle", Opened = true })
local RanksTab  = ChatSection:Tab({ Title = "Ranks",  Icon = "trophy" })
local CreditTab = ChatSection:Tab({ Title = "Credit", Icon = "info" })
local MainTab = Window:Tab({ Title = "Main",        Icon = "gauge" })
local MovTab  = Window:Tab({ Title = "Player",      Icon = "user" })
local TPTab   = Window:Tab({ Title = "Teleport",    Icon = "map-pin" })
local ESPTab  = Window:Tab({ Title = "ESP",         Icon = "scan-eye" })
local VisTab  = Window:Tab({ Title = "Visual",      Icon = "eye" })
local PerfTab = Window:Tab({ Title = "Performance", Icon = "cpu" })
local PlrTab  = Window:Tab({ Title = "Players",     Icon = "users" })
local UITab   = Window:Tab({ Title = "Interface",   Icon = "layout-dashboard" })
Window:SelectTab(1)
pcall(function()
	Window:Tag({ Title = "New Update", Icon = "sparkles", Border = true })
end)
local Config
pcall(function()
	Config = Window.ConfigManager:CreateConfig("zero_mercy")
end)
;(function()
	local BASE    = "https://onlinechat-dbe37-default-rtdb.asia-southeast1.firebasedatabase.app"
	local DISCORD = "https://discord.gg/gW65gk7tg"
	local ROLES   = { Yadsan_GodVerse = "Creator", otc3130 = "Owner", Zenex_20102 = "Owner" }
	local STAFF   = { "Yadsan_GodVerse", "otc3130", "Zenex_20102" }
	local AdminList = { "HutaoCute_YTB", "Roblox" }
	local function RoleOf(name)
		local key = name:lower()
		for user, role in pairs(ROLES) do
			if user:lower() == key then return role end
		end
		for _, user in ipairs(AdminList) do
			if user:lower() == key then return "Admin" end
		end
	end
	local ROLE_COLOR = {
		Admin   = Color3.fromRGB(80, 220, 140),
		Creator = Color3.fromRGB(255, 200, 40),
		Owner   = Color3.fromRGB(255, 90, 110),
		Member  = Color3.fromRGB(235, 235, 245),
	}
	local BG     = Color3.fromRGB(30, 30, 32)
	local CARD   = Color3.fromRGB(46, 46, 50)
	local ACCENT = Color3.fromRGB(92, 92, 100)
	local BLUE   = Color3.fromRGB(32, 99, 235)
	local WHITE  = Color3.fromRGB(240, 240, 248)
	local GREY   = Color3.fromRGB(145, 145, 165)

	local function New(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function Round(o, r) New("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) end
	local function Text(parent, props)
		local base = {
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13,
			TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}
		for k, v in pairs(props) do base[k] = v end
		return New("TextLabel", base, parent)
	end
	local function Button(parent, props, callback)
		local base = {
			BackgroundColor3 = CARD, BorderSizePixel = 0, Font = Enum.Font.GothamBold,
			TextSize = 12, TextColor3 = WHITE, AutoButtonColor = true,
		}
		for k, v in pairs(props) do base[k] = v end
		local b = New("TextButton", base, parent)
		Round(b)
		if callback then Track(b.Activated:Connect(callback)) end
		return b
	end
	local function Scroll(parent, props)
		local base = {
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}
		for k, v in pairs(props) do base[k] = v end
		return New("ScrollingFrame", base, parent)
	end
	local function List(parent, pad)
		New("UIListLayout", { Padding = UDim.new(0, pad or 6), SortOrder = Enum.SortOrder.LayoutOrder }, parent)
	end
	local function Clear(parent)
		for _, c in ipairs(parent:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
	end
	local function Head(id)
		return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150"
	end
	local function Request(method, url, data)
		local req = (syn and syn.request) or request or http_request
		if not req then return false end
		local ok, res = pcall(req, {
			Url = url, Method = method,
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(data),
		})
		return ok and res and (res.StatusCode == 200 or res.Success) and true or false
	end
	local function Read(url)
		local body = HttpFetch(url)
		if not body then return false end
		local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok or (data ~= nil and (type(data) ~= "table" or data.error)) then return false end
		return true, data
	end

	-- pages live inside the hub tabs; a popup is used only if the tab container is missing
	local function Page(tab, name)
		local container
		pcall(function() container = tab.UIElements.ContainerFrame end)
		if typeof(container) == "Instance" and container:IsA("GuiObject") then
			local page = New("Frame", { Name = name, BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 300), LayoutOrder = 1 }, container)
			local function Fit()
				local scale = page.AbsoluteSize.Y / page.Size.Y.Offset
				if scale <= 0 or container.AbsoluteSize.Y <= 0 then return end
				local height = math.max(260, math.floor(container.AbsoluteSize.Y / scale) - 16)
				if math.abs(height - page.Size.Y.Offset) > 2 then
					page.Size = UDim2.new(1, 0, 0, height)
				end
			end
			Track(container:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit))
			Track(page:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit))
			task.defer(Fit)
			return page
		end
		local parent = LocalPlayer:WaitForChild("PlayerGui")
		pcall(function() parent = (gethui and gethui()) or game:GetService("CoreGui") end)
		local gui = New("ScreenGui", { Name = "ZeroMercy_" .. name, ResetOnSpawn = false,
			DisplayOrder = 1000, Enabled = false }, parent)
		Track({ Disconnect = function() gui:Destroy() end })
		local popup = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(410, 340), BackgroundColor3 = BG, Active = true }, gui)
		Round(popup, 12)
		Button(popup, { Text = "X", Position = UDim2.new(1, -34, 0, 6), Size = UDim2.fromOffset(28, 24) },
			function() gui.Enabled = false end)
		tab:Button({ Title = "Open " .. name, Callback = function() gui.Enabled = true end })
		return New("Frame", { BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 34), Size = UDim2.new(1, -16, 1, -42) }, popup)
	end
	local pages = { Ranks = Page(RanksTab, "Ranks"), Credit = Page(CreditTab, "Credit") }

	-- RANKS
	local Search = New("TextBox", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = CARD, BorderSizePixel = 0,
		Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = WHITE, Text = "", ClearTextOnFocus = false,
		PlaceholderText = "Search by nickname or @username...", PlaceholderColor3 = GREY }, pages.Ranks)
	Round(Search)
	local Board = Scroll(pages.Ranks, { Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36) })
	List(Board, 6)
	local Members, staffIds, savedMinutes = {}, {}, nil

	local function Level(minutes)
		return math.min(100, 1 + math.floor(minutes / 30))
	end

	local Profile = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BG, Visible = false, ZIndex = 5, Active = true }, pages.Ranks)
	local function OpenProfile(m)
		Clear(Profile)
		local holder = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, Profile)
		New("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(160, 160),
			Image = "rbxthumb://type=Avatar&id=" .. m.id .. "&w=420&h=420" }, holder)
		local role = RoleOf(m.name) or "Member"
		local lines = {
			{ m.display, ROLE_COLOR[role], 16 },
			{ "@" .. m.name, GREY, 12 },
			{ role .. (m.minutes and ("  |  Level " .. Level(m.minutes)) or ""), WHITE, 13 },
		}
		for i, l in ipairs(lines) do
			Text(holder, { Text = l[1], TextColor3 = l[2], TextSize = l[3], TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 160 + (i - 1) * 20), Size = UDim2.new(1, 0, 0, 20) })
		end
		Button(holder, { Text = "Copy profile link", BackgroundColor3 = ACCENT,
			Position = UDim2.new(0.5, -135, 1, -32), Size = UDim2.fromOffset(130, 28) },
			function() CopyWithToast("https://www.roblox.com/users/" .. m.id .. "/profile", "Profile link") end)
		Button(holder, { Text = "Back", Position = UDim2.new(0.5, 5, 1, -32), Size = UDim2.fromOffset(130, 28) },
			function() Profile.Visible = false end)
		Profile.Visible = true
	end

	local function Draw()
		Clear(Board)
		local query = Search.Text:lower():gsub("^@", "")
		local order, known = 0, {}
		local function Header(text, color)
			order = order + 1
			Text(Board, { LayoutOrder = order, Text = text, TextColor3 = color, TextSize = 12, Size = UDim2.new(1, -6, 0, 18) })
		end
		local function Card(rank, m)
			if query ~= "" and not (m.name:lower():find(query, 1, true) or m.display:lower():find(query, 1, true)) then return end
			order = order + 1
			local role = RoleOf(m.name) or "Member"
			local card = New("Frame", { LayoutOrder = order, BackgroundColor3 = CARD, Size = UDim2.new(1, -6, 0, 52) }, Board)
			Round(card, 10)
			Text(card, { Text = tostring(rank), TextColor3 = GREY, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0, 26, 1, 0) })
			local img = New("ImageLabel", { BackgroundColor3 = BG, Position = UDim2.fromOffset(36, 6),
				Size = UDim2.fromOffset(40, 40), Image = Head(m.id) }, card)
			Round(img, 20)
			Text(card, { Text = (role ~= "Member" and ("[" .. role:upper() .. "] ") or "") .. m.display, TextColor3 = ROLE_COLOR[role],
				Position = UDim2.fromOffset(84, 7), Size = UDim2.new(1, -170, 0, 18) })
			Text(card, { Text = "@" .. m.name .. (m.minutes and ("  •  Lv " .. Level(m.minutes)) or ""), TextColor3 = GREY, TextSize = 11,
				Position = UDim2.fromOffset(84, 27), Size = UDim2.new(1, -170, 0, 16) })
			Button(card, { Text = "View", BackgroundColor3 = ACCENT,
				Position = UDim2.new(1, -76, 0.5, -12), Size = UDim2.fromOffset(68, 24) },
				function() OpenProfile(m) end)
		end

		local rank = 0
		for _, section in ipairs({ { "Creator", "👑 CREATOR" }, { "Owner", "⭐ OWNERS" } }) do
			Header(section[2], ROLE_COLOR[section[1]])
			for _, name in ipairs(STAFF) do
				if ROLES[name] == section[1] then
					local found
					for _, m in ipairs(Members) do
						if m.name == name then found = m end
					end
					if not found and staffIds[name] then found = { id = staffIds[name], name = name, display = name } end
					if found then
						known[name] = true
						rank = rank + 1
						Card(rank, found)
					end
				end
			end
		end
		Header("👤 MEMBERS — ranked by level (" .. #Members .. " total)", GREY)
		for _, m in ipairs(Members) do
			if not known[m.name] and rank < 100 then
				rank = rank + 1
				Card(rank, m)
			end
		end
	end

	local function LoadBoard()
		local ok, data = Read(BASE .. "/members.json")
		if not ok then return end
		local list = {}
		for id, m in pairs(data or {}) do
			if tonumber(id) and type(m) == "table" and type(m.name) == "string" and m.name:match("^[%w_]+$") then
				-- display name comes from the database: only trust it for people in this server
				local plr = Players:GetPlayerByUserId(tonumber(id))
				table.insert(list, {
					id = tonumber(id), name = m.name,
					display = plr and plr.DisplayName or m.name,
					minutes = tonumber(m.minutes) or 0,
				})
			end
		end
		table.sort(list, function(a, b) return a.minutes > b.minutes end)
		Members = list
		Draw()
	end

	local function SaveMe()
		local url = BASE .. "/members/" .. LocalPlayer.UserId .. ".json"
		if not savedMinutes then
			local ok, data = Read(url)
			if not ok then return end
			savedMinutes = data and tonumber(data.minutes) or 0
		end
		Request("PUT", url, {
			name = LocalPlayer.Name, display = LocalPlayer.DisplayName,
			minutes = savedMinutes + math.floor((os.time() - StartTime) / 60),
		})
	end

	Track(Search:GetPropertyChangedSignal("Text"):Connect(Draw))
	Track(Search.FocusLost:Connect(function(enter)
		local query = Search.Text:match("^%s*@?(.-)%s*$")
		if not enter or query == "" then return end
		local q = query:lower()
		for _, m in ipairs(Members) do
			if m.name:lower() == q or m.display:lower() == q then return OpenProfile(m) end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Name:lower() == q or p.DisplayName:lower() == q then
				return OpenProfile({ id = p.UserId, name = p.Name, display = p.DisplayName })
			end
		end
		local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(query) end)
		if ok and id then
			OpenProfile({ id = id, name = query, display = query })
		else
			Notify("Profile", "No user found", "circle-alert", 3)
		end
	end))

-- CREDIT
	local Credits = Scroll(pages.Credit, { Size = UDim2.fromScale(1, 1) })
	List(Credits, 2)
	local rows = {
		{ "Z E R O  M E R C Y ⚡", ROLE_COLOR.Creator, 20 },
		{ "ZM NEW UPDATE", ACCENT, 13 },
		{ " ", WHITE, 8 },
		{ "C R E A T O R - Universe_DaddyXD 👑", ROLE_COLOR.Creator, 15 },
		{ "O W N E R - Z M O W N E R_S H A F I ⭐", ROLE_COLOR.Owner, 15 },
		{ "O W N E R - Z M_Z E N E X 🔥", Color3.fromRGB(80, 200, 255), 15 },
		{ " ", WHITE, 8 },
		{ "-------------B R O T H E R 👤-------------", WHITE, 15 },
		{ "C S X_L U F F Y", WHITE, 14 },
		{ " ", WHITE, 8 },
		{ "------A D M I N I S T R A T I V E------ 😈", Color3.fromRGB(18, 12, 28), 15 },
		{ "Z M_S A I F", Color3.fromRGB(28, 18, 42), 14 },
		{ "Z M_KUMAIL", Color3.fromRGB(28, 18, 42), 14 },
		{ "Z M_L U F F Y", Color3.fromRGB(28, 18, 42), 14 },
		{ "P R E S I D E N T - Z M_K A I S E R 💀", Color3.fromRGB(150, 90, 45), 14 },
		{ " ", WHITE, 8 },
		{ "-------------L E A D E R S 💫-------------", Color3.fromRGB(80, 170, 255), 15 },
		{ "Z M_U M A I R", Color3.fromRGB(80, 170, 255), 14 },
		{ "Z M_A L P H A", Color3.fromRGB(80, 170, 255), 14 },
		{ "Z M_B R A N D", Color3.fromRGB(80, 170, 255), 14 },
		{ "Z M_S H I V", Color3.fromRGB(80, 170, 255), 14 },
		{ "Z M_B U N N Y", Color3.fromRGB(80, 170, 255), 14 },
		{ "Z M_T A L H A", Color3.fromRGB(80, 170, 255), 14 },
		{ "L A D Y  L E A D E R - Z M_J A N N A 😝", Color3.fromRGB(255, 105, 180), 14 },
		{ " ", WHITE, 8 },
	}
	for i, r in ipairs(rows) do
		Text(Credits, { LayoutOrder = i, Text = r[1], TextColor3 = r[2], TextSize = r[3],
			TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, r[3] + 8) })
	end
	Button(Credits, { LayoutOrder = #rows + 1, Text = "Copy Discord invite", BackgroundColor3 = ACCENT,
		Size = UDim2.new(1, 0, 0, 32) }, function() CopyWithToast(DISCORD, "Discord invite") end)

	task.spawn(function()
		for _, name in ipairs(STAFF) do
			local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
			if ok then staffIds[name] = id end
		end
		Draw()
		while Running do
			SaveMe()
			LoadBoard()
			task.wait(60)
		end
	end)
end)()
do
	
	local MARK = "`~ Zero•Mercy Anti Stealer Is Enabled ~`"
	local enabled, prevBio, warned = false, nil, false

	-- Life Together RP uses the game's Net module, Brookhaven uses a remote
	local function SendBio(text)
		local RS = game:GetService("ReplicatedStorage")
		local folder = RS:FindFirstChild("RE")
		local remote = folder and folder:FindFirstChild("1RPNam1eTex1t")
		if remote then
			return (pcall(function() remote:FireServer("RolePlayBio", text) end))
		end
		return (pcall(function()
			local send = getgenv and getgenv().Send
			if not send then
				local base = RS:FindFirstChild("Modules", true)
				send = require(base).net.send
			end
			send("bio", text)
		end))
	end

	local function SetAntiStealer(v)
		if v == enabled then return end
		enabled = v
		if v then
			local current = LocalPlayer:GetAttribute("bio")
			if type(current) == "string" and current ~= MARK then prevBio = current end
			if SendBio(MARK) then
				Notify("Zero Mercy", "~ Zero•Mercy Anti Stealer Is Enabled ~", "shield", 6)
			elseif not warned then
				warned = true
				Notify("Zero Mercy", "Bio could not be set in this game", "circle-alert", 4)
			end
		elseif prevBio then
			SendBio(prevBio)
		end
	end

	MainTab:Toggle({
		Title = "Anti Stealer bio",
		Desc  = "Shows the Zero Mercy tag in your bio",
		Icon  = "shield",
		Value = true,
		Callback = SetAntiStealer,
	})
	Track({ Disconnect = function() SetAntiStealer(false) end })
	task.spawn(function()
		SetAntiStealer(true)
		local lastNotice = 0
		while Running do
			task.wait(1)
			local current = LocalPlayer:GetAttribute("bio")
			if enabled and Running and type(current) == "string" and current ~= MARK then
				if SendBio(MARK) and os.clock() - lastNotice > 5 then
					lastNotice = os.clock()
					Notify("Zero Mercy", "Bio was changed, reverted back.", "shield", 3)
				end
			end
		end
	end)
end
MainTab:Section({ Title = "Stats" })
local Info = MainTab:Paragraph({
	Title     = "FPS: --   ·   Ping: -- ms",
	Desc      = "Measuring...",
	Image     = "activity",
	ImageSize = 22,
})
MainTab:Toggle({
	Title = "On-screen overlay",
	Desc  = "FPS and ping counter on top of the game",
	Icon  = "monitor",
	Value = false,
	Callback = function(state)
		OverlayEnabled = state
		SyncOverlay()
	end,
})
MainTab:Toggle({
	Flag  = "SpeedInOverlay",
	Title = "Show speed in overlay",
	Desc  = "Horizontal speed of your character (studs/s)",
	Icon  = "gauge",
	Value = false,
	Callback = function(state)
		ShowSpeed = state
		Box.Size = UDim2.fromOffset(state and 300 or 230, 28)
	end,
})
MainTab:Section({ Title = "This game" })
local GameInfo = MainTab:Paragraph({
	Title     = "Game info",
	Desc      = "Press the button to load",
	Image     = "info",
	ImageSize = 22,
	Buttons   = {
		{
			Title = "Load",
			Icon  = "download",
			Callback = function()
				task.spawn(function()
					local data = FetchJson("https://games.roblox.com/v1/games?universeIds=" .. game.GameId)
					local g = data and data.data and data.data[1]
					if not g then
						Notify("Error", "Could not load game info", "circle-alert", 3)
						return
					end
					pcall(function()
						GameInfo:SetTitle(tostring(g.name))
						GameInfo:SetDesc(string.format(
							"by %s  ·  playing now: %s  ·  visits: %s  ·  created: %s",
							tostring(g.creator and g.creator.name or "?"),
							tostring(g.playing or "?"),
							tostring(g.visits or "?"),
							tostring(g.created and g.created:sub(1, 10) or "?")
						))
					end)
				end)
			end,
		},
	},
})
MainTab:Section({ Title = "Server" })
MainTab:Button({
	Title = "Rejoin",
	Desc  = "Reconnect to this same server",
	Icon  = "refresh-cw",
	Callback = function()
		Notify("Rejoin", "Reconnecting...", "refresh-cw", 2)
		PushHistory()
		task.wait(0.3)
		Rejoin()
	end,
})
MainTab:Button({
	Title = "Server Hop",
	Desc  = "Teleport to a random different server",
	Icon  = "shuffle",
	Callback = ServerHop,
})
MainTab:Slider({
	Flag  = "HopMinPlayers",
	Title = "Hop filter: minimum players",
	Desc  = "0 = any server, higher = livelier servers",
	Step  = 1,
	Value = { Min = 0, Max = 30, Default = 0 },
	Callback = function(value) HopMinPlayers = value end,
})
MainTab:Button({
	Title = "Return to previous server",
	Desc  = "Go back to where you were before the last hop",
	Icon  = "undo-2",
	Callback = ReturnToPrevious,
})
MainTab:Toggle({
	Flag  = "AutoRejoin",
	Title = "Auto-rejoin on disconnect",
	Desc  = "Catches the 'Disconnected' prompt and joins back",
	Icon  = "plug-zap",
	Value = false,
	Callback = function(state) AutoRejoin = state end,
})
MainTab:Section({ Title = "Copy" })
MainTab:Button({
	Title = "Copy JobId",
	Icon  = "copy",
	Callback = function() CopyWithToast(game.JobId, "Server JobId") end,
})
MainTab:Button({
	Title = "Copy PlaceId",
	Icon  = "copy",
	Callback = function() CopyWithToast(tostring(game.PlaceId), "PlaceId") end,
})
MainTab:Button({
	Title = "Copy game link",
	Icon  = "link",
	Callback = function()
		CopyWithToast("https://www.roblox.com/games/" .. game.PlaceId, "Game link")
	end,
})
MainTab:Button({
	Title = "Copy invite link",
	Desc  = "Web link that joins this exact server",
	Icon  = "link",
	Callback = function()
		CopyWithToast(
			"https://www.roblox.com/games/start?placeId=" .. game.PlaceId
				.. "&gameInstanceId=" .. game.JobId,
			"Invite link"
		)
	end,
})
MainTab:Section({ Title = "Character" })
MainTab:Button({
	Title = "Respawn",
	Desc  = "Kill the character (same as the Reset button)",
	Icon  = "skull",
	Callback = Respawn,
})
task.spawn(function()
	pcall(function()
		local prompt = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 10)
		local overlay = prompt and prompt:WaitForChild("promptOverlay", 10)
		if overlay then
			Track(overlay.ChildAdded:Connect(function(child)
				if AutoRejoin and child.Name == "ErrorPrompt" then
					task.wait(1)
					Rejoin()
				end
			end))
		end
	end)
end)
MovTab:Section({ Title = "Movement" })
MovTab:Toggle({
	Flag  = "WalkSpeedOn",
	Title = "WalkSpeed",
	Desc  = "Custom walking speed",
	Icon  = "footprints",
	Value = false,
	Callback = function(state)
		Move.WalkSpeedOn = state
		if state then ApplyMovement() else ResetMovement() ; if Move.JumpOn then ApplyMovement() end end
	end,
})
MovTab:Slider({
	Flag  = "WalkSpeed",
	Title = "Speed",
	Step  = 1,
	Value = { Min = 16, Max = 300, Default = 16 },
	Callback = function(value)
		Move.WalkSpeed = value
		if Move.WalkSpeedOn then ApplyMovement() end
	end,
})
MovTab:Toggle({
	Flag  = "JumpOn",
	Title = "Jump (Power/Height)",
	Desc  = "Custom jump strength",
	Icon  = "arrow-up",
	Value = false,
	Callback = function(state)
		Move.JumpOn = state
		if state then ApplyMovement() else ResetMovement() ; if Move.WalkSpeedOn then ApplyMovement() end end
	end,
})
MovTab:Slider({
	Flag  = "JumpValue",
	Title = "Jump strength",
	Step  = 1,
	Value = { Min = 50, Max = 500, Default = 50 },
	Callback = function(value)
		Move.JumpValue = value
		if Move.JumpOn then ApplyMovement() end
	end,
})
MovTab:Toggle({
	Flag  = "InfJump",
	Title = "Infinite Jump",
	Desc  = "Jump again while in the air",
	Icon  = "chevrons-up",
	Value = false,
	Callback = function(state) Move.InfJump = state end,
})
MovTab:Section({ Title = "Flight" })
MovTab:Toggle({
	Flag  = "Fly",
	Title = "Fly (WASD + Space/Ctrl)",
	Desc  = "Camera-relative flight",
	Icon  = "feather",
	Value = false,
	Callback = function(state)
		Move.Fly = state
		if not state then StopFly() end
	end,
})
MovTab:Slider({
	Flag  = "FlySpeed",
	Title = "Fly speed",
	Step  = 5,
	Value = { Min = 10, Max = 300, Default = 60 },
	Callback = function(v) Move.FlySpeed = v end,
})
MovTab:Toggle({
	Flag  = "Noclip",
	Title = "Noclip",
	Desc  = "Walk through walls",
	Icon  = "ghost",
	Value = false,
	Callback = function(state) Move.Noclip = state end,
})
MovTab:Section({ Title = "Misc" })
MovTab:Toggle({
	Flag  = "AutoJump",
	Title = "Auto Jump",
	Desc  = "Jumps automatically every half a second",
	Icon  = "repeat",
	Value = false,
	Callback = function(state)
		Move.AutoJump = state
		task.spawn(function()
			while Running and Move.AutoJump do
				local hum = GetHum()
				if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
				task.wait(0.5)
			end
		end)
	end,
})
MovTab:Toggle({
	Title = "Spin",
	Desc  = "Character keeps rotating",
	Icon  = "rotate-cw",
	Value = false,
	Callback = SetSpin,
})
MovTab:Slider({
	Flag  = "SpinSpeed",
	Title = "Spin speed",
	Step  = 1,
	Value = { Min = 1, Max = 50, Default = 5 },
	Callback = function(v)
		Move.SpinSpeed = v
		if spinBAV then spinBAV.AngularVelocity = Vector3.new(0, v, 0) end
	end,
})
MovTab:Toggle({
	Title = "Freeze",
	Desc  = "Anchor the character in place",
	Icon  = "snowflake",
	Value = false,
	Callback = function(state)
		Move.Freeze = state
		local hrp = GetHRP()
		if hrp then hrp.Anchored = state end
	end,
})
MovTab:Button({
	Title = "Sit / stand up",
	Icon  = "armchair",
	Callback = function()
		local hum = GetHum()
		if hum then hum.Sit = not hum.Sit end
	end,
})
MovTab:Button({
	Title = "Reset movement",
	Desc  = "Restore default speed and jump",
	Icon  = "rotate-ccw",
	Callback = function()
		Move.WalkSpeedOn, Move.JumpOn = false, false
		ResetMovement()
		Notify("Zero Mercy", "Movement reset", "check", 2)
	end,
})
TPTab:Section({ Title = "To players" })
local selectedPlayer = nil
local function PlayerNames()
	local names = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then table.insert(names, p.Name) end
	end
	return names
end
local playerDropdown = TPTab:Dropdown({
	Title  = "Select player",
	Values = PlayerNames(),
	Value  = nil,
	Callback = function(option) selectedPlayer = option end,
})
TPTab:Button({
	Title = "Refresh player list",
	Icon  = "refresh-cw",
	Callback = function()
		pcall(function() playerDropdown:Refresh(PlayerNames()) end)
		Notify("Zero Mercy", "List refreshed", "refresh-cw", 2)
	end,
})
local function TpToPlayer(name)
	local target = Players:FindFirstChild(name)
	local myHRP = GetHRP()
	if target and target.Character and myHRP then
		local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
		if tHRP then
			myHRP.CFrame = tHRP.CFrame * CFrame.new(0, 0, 3)
			return true
		end
	end
	return false
end
TPTab:Button({
	Title = "TP to selected player",
	Icon  = "locate",
	Callback = function()
		if selectedPlayer and TpToPlayer(selectedPlayer) then
			Notify("Zero Mercy", "Teleported to " .. selectedPlayer, "check", 2)
		else
			Notify("Zero Mercy", "Player not found", "circle-alert", 3)
		end
	end,
})
TPTab:Button({
	Title = "TP to random player",
	Icon  = "dices",
	Callback = function()
		local list = PlayerNames()
		if #list > 0 then TpToPlayer(list[math.random(1, #list)]) end
	end,
})
TPTab:Section({ Title = "Positioning" })
TPTab:Toggle({
	Flag  = "ClickTP",
	Title = "Click TP",
	Desc  = "Ctrl + LMB = teleport to the clicked spot",
	Icon  = "mouse-pointer-click",
	Value = false,
	Callback = function(state) Move.ClickTP = state end,
})
local Mouse = LocalPlayer:GetMouse()
Track(Mouse.Button1Down:Connect(function()
	if Running and Move.ClickTP and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		local hrp = GetHRP()
		if hrp and Mouse.Hit then
			hrp.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 4, 0))
		end
	end
end))
TPTab:Button({
	Title = "TP forward 10 studs",
	Icon  = "arrow-right",
	Callback = function()
		local hrp = GetHRP()
		if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -10) end
	end,
})
TPTab:Toggle({
	Flag  = "AntiVoid",
	Title = "Anti-Void",
	Desc  = "Teleports you back to safety when falling into the void",
	Icon  = "shield",
	Value = false,
	Callback = function(state) Move.AntiVoid = state end,
})
TPTab:Section({ Title = "Waypoints" })
local waypointName = "spot1"
local selectedWaypoint = nil
local waypointDropdown
TPTab:Input({
	Title = "Waypoint name",
	Value = "spot1",
	Placeholder = "Enter a name...",
	Callback = function(text)
		if text and text ~= "" then waypointName = text end
	end,
})
TPTab:Button({
	Title = "Save waypoint",
	Desc  = "Remember the current position",
	Icon  = "bookmark",
	Callback = function()
		local hrp = GetHRP()
		if hrp then
			Waypoints[waypointName] = hrp.CFrame
			local names = {}
			for n in pairs(Waypoints) do table.insert(names, n) end
			table.sort(names)
			pcall(function() waypointDropdown:Refresh(names) end)
			Notify("Zero Mercy", "Saved: " .. waypointName, "bookmark", 2)
		end
	end,
})
waypointDropdown = TPTab:Dropdown({
	Title  = "Select waypoint",
	Values = {},
	Callback = function(option) selectedWaypoint = option end,
})
TPTab:Button({
	Title = "TP to waypoint",
	Icon  = "map-pin",
	Callback = function()
		local hrp = GetHRP()
		if hrp and selectedWaypoint and Waypoints[selectedWaypoint] then
			hrp.CFrame = Waypoints[selectedWaypoint]
		end
	end,
})
TPTab:Button({
	Title = "Delete all waypoints",
	Icon  = "trash-2",
	Callback = function()
		table.clear(Waypoints)
		pcall(function() waypointDropdown:Refresh({}) end)
	end,
})
ESPTab:Section({ Title = "Players" })
ESPTab:Toggle({
	Flag  = "EspNames",
	Title = "Names + distance",
	Desc  = "Nickname and distance above heads",
	Icon  = "tag",
	Value = false,
	Callback = function(state)
		Esp.Names = state
		RefreshAllEsp()
	end,
})
ESPTab:Toggle({
	Flag  = "EspHighlight",
	Title = "Highlight",
	Desc  = "Players visible through walls",
	Icon  = "lightbulb",
	Value = false,
	Callback = function(state)
		Esp.Highlight = state
		RefreshAllEsp()
	end,
})
ESPTab:Button({
	Title = "Refresh ESP",
	Icon  = "refresh-cw",
	Callback = function()
		RefreshAllEsp()
		Notify("Zero Mercy", "ESP refreshed", "refresh-cw", 2)
	end,
})
VisTab:Section({ Title = "Crosshair" })
VisTab:Toggle({
	Flag  = "Crosshair",
	Title = "Custom crosshair",
	Desc  = "Cosmetic overlay in the middle of the screen",
	Icon  = "crosshair",
	Value = false,
	Callback = function(state) Cross.Enabled = state end,
})
VisTab:Dropdown({
	Flag   = "CrossStyle",
	Title  = "Style",
	Values = { "Cross", "Dot" },
	Value  = "Cross",
	Callback = function(style)
		CrossStyle = style
		RebuildCrosshair()
	end,
})
VisTab:Slider({
	Flag  = "CrossSize",
	Title = "Size",
	Step  = 1,
	Value = { Min = 4, Max = 20, Default = 8 },
	Callback = function(value)
		CrossSize = value
		RebuildCrosshair()
	end,
})
VisTab:Dropdown({
	Flag   = "CrossColor",
	Title  = "Color",
	Values = { "White", "Red", "Green", "Cyan", "Yellow", "Magenta" },
	Value  = "White",
	Callback = function(name)
		CrossColor = ({
			White   = Color3.fromRGB(255, 255, 255),
			Red     = Color3.fromRGB(255, 70, 70),
			Green   = Color3.fromRGB(80, 255, 120),
			Cyan    = Color3.fromRGB(80, 220, 255),
			Yellow  = Color3.fromRGB(255, 230, 80),
			Magenta = Color3.fromRGB(255, 90, 220),
		})[name] or Color3.new(1, 1, 1)
		RebuildCrosshair()
	end,
})
VisTab:Section({ Title = "Camera" })
VisTab:Slider({
	Flag  = "FOV",
	Title = "Field of view",
	Desc  = "Default is 70",
	Step  = 1,
	Value = { Min = 40, Max = 120, Default = math.floor(DefaultFOV) },
	Callback = function(value)
		pcall(function() workspace.CurrentCamera.FieldOfView = value end)
	end,
})
VisTab:Button({
	Title = "Reset FOV",
	Icon  = "rotate-ccw",
	Callback = function()
		pcall(function() workspace.CurrentCamera.FieldOfView = DefaultFOV end)
	end,
})
VisTab:Button({
	Title = "Unlock zoom",
	Desc  = "Remove the camera zoom-out limit",
	Icon  = "zoom-out",
	Callback = function()
		LocalPlayer.CameraMaxZoomDistance = math.huge
		Notify("Zero Mercy", "Zoom unlocked", "check", 2)
	end,
})
VisTab:Section({ Title = "Lighting & world" })
VisTab:Toggle({
	Flag  = "Fullbright",
	Title = "Fullbright",
	Desc  = "Maximum brightness, no darkness",
	Icon  = "sun",
	Value = false,
	Callback = function(state)
		if state then
			Lighting.Brightness    = 2
			Lighting.ClockTime     = 14
			Lighting.GlobalShadows = false
			Lighting.Ambient       = Color3.fromRGB(178, 178, 178)
		else
			Lighting.Brightness    = OriginalLighting.Brightness
			Lighting.ClockTime     = OriginalLighting.ClockTime
			Lighting.GlobalShadows = OriginalLighting.GlobalShadows
			Lighting.Ambient       = OriginalLighting.Ambient
		end
	end,
})
VisTab:Toggle({
	Flag  = "NoFog",
	Title = "No Fog",
	Desc  = "Remove fog",
	Icon  = "cloud-off",
	Value = false,
	Callback = function(state)
		Lighting.FogEnd = state and 1e9 or OriginalLighting.FogEnd
	end,
})
VisTab:Slider({
	Flag  = "ClockTime",
	Title = "Time of day",
	Step  = 1,
	Value = { Min = 0, Max = 24, Default = math.floor(OriginalLighting.ClockTime) },
	Callback = function(v) Lighting.ClockTime = v end,
})
VisTab:Slider({
	Flag  = "Gravity",
	Title = "Gravity",
	Desc  = "Default is 196",
	Step  = 5,
	Value = { Min = 0, Max = 350, Default = math.floor(DefaultGravity) },
	Callback = function(v) workspace.Gravity = v end,
})
VisTab:Section({ Title = "Screenshot mode" })
VisTab:Toggle({
	Flag  = "HideNames",
	Title = "Hide player names",
	Desc  = "Hides nametags above characters (client-side)",
	Icon  = "venetian-mask",
	Value = false,
	Callback = SetNamesHidden,
})
VisTab:Button({
	Title = "Screenshot mode: everything off",
	Desc  = "Hides Roblox UI, this hub, overlay and nametags for 5 seconds",
	Icon  = "camera",
	Callback = function()
		local namesWere = NamesHidden
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
		pcall(function() StarterGui:SetCore("TopbarEnabled", false) end)
		SetNamesHidden(true)
		Box.Visible = false
		Cross.Enabled = false
		pcall(function() Window:ToggleUI() end)
		task.delay(5, function()
			if not Running then return end
			pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, not CleanScreen) end)
			pcall(function() StarterGui:SetCore("TopbarEnabled", not CleanScreen) end)
			SetNamesHidden(namesWere)
			SyncOverlay()
			pcall(function() Window:ToggleUI() end)
			Notify("Screenshot mode", "Back to normal", "camera", 2)
		end)
	end,
})
PerfTab:Section({ Title = "Graphics presets" })
local Saved = {}
local SavedCaptured = false
local function CaptureDefaults()
	if SavedCaptured then return end
	SavedCaptured = true
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	pcall(function()
		Saved.Quality       = settings().Rendering.QualityLevel
		Saved.GlobalShadows = Lighting.GlobalShadows
		Saved.FogEnd        = Lighting.FogEnd
		if terrain then
			Saved.WaveSize     = terrain.WaterWaveSize
			Saved.WaveSpeed    = terrain.WaterWaveSpeed
			Saved.Reflectance  = terrain.WaterReflectance
			Saved.Transparency = terrain.WaterTransparency
			Saved.Decoration   = terrain.Decoration
		end
	end)
end
local function ApplyPreset(name)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	CaptureDefaults()
	if name == "Default" then
		pcall(function() settings().Rendering.QualityLevel = Saved.Quality or Enum.QualityLevel.Automatic end)
		pcall(function()
			if Saved.GlobalShadows ~= nil then Lighting.GlobalShadows = Saved.GlobalShadows end
			if Saved.FogEnd then Lighting.FogEnd = Saved.FogEnd end
		end)
		if terrain then
			pcall(function()
				terrain.WaterWaveSize     = Saved.WaveSize or 0.15
				terrain.WaterWaveSpeed    = Saved.WaveSpeed or 10
				terrain.WaterReflectance  = Saved.Reflectance or 1
				terrain.WaterTransparency = Saved.Transparency or 0.3
				if Saved.Decoration ~= nil then terrain.Decoration = Saved.Decoration end
			end)
		end
		Notify("Graphics", "Restored defaults", "check", 2)
		return
	end
	local level = (name == "Ultra Low") and Enum.QualityLevel.Level01
		or (name == "Low") and Enum.QualityLevel.Level03
		or Enum.QualityLevel.Level07
	pcall(function() settings().Rendering.QualityLevel = level end)
	if name == "Ultra Low" or name == "Low" then
		pcall(function()
			Lighting.GlobalShadows = false
			if name == "Ultra Low" then Lighting.FogEnd = 9e9 end
		end)
		if terrain and name == "Ultra Low" then
			pcall(function()
				terrain.WaterWaveSize     = 0
				terrain.WaterWaveSpeed    = 0
				terrain.WaterReflectance  = 0
				terrain.WaterTransparency = 0
				terrain.Decoration        = false
			end)
		end
	end
	Notify("Graphics", name .. " applied", "zap", 2)
end
PerfTab:Dropdown({
	Flag   = "GfxPreset",
	Title  = "Quality preset",
	Values = { "Default", "Medium", "Low", "Ultra Low" },
	Value  = "Default",
	Callback = ApplyPreset,
})
PerfTab:Section({ Title = "Granular" })
PerfTab:Toggle({
	Flag  = "NoParticles",
	Title = "Disable particles",
	Desc  = "Turns off emitters, trails, smoke, fire (new ones too)",
	Icon  = "sparkles",
	Value = false,
	Callback = function(state)
		local classes = { "ParticleEmitter", "Trail", "Smoke", "Fire", "Sparkles" }
		local function isEffect(v)
			for _, c in ipairs(classes) do
				if v:IsA(c) then return true end
			end
			return false
		end
		if state then
			task.spawn(function()
				local n = 0
				for _, v in ipairs(workspace:GetDescendants()) do
					n += 1
					if n % 800 == 0 then task.wait() end
					if isEffect(v) then pcall(function() v.Enabled = false end) end
				end
			end)
			Saved.ParticleConn = Track(workspace.DescendantAdded:Connect(function(v)
				if isEffect(v) then pcall(function() v.Enabled = false end) end
			end))
		else
			if Saved.ParticleConn then
				Saved.ParticleConn:Disconnect()
				Saved.ParticleConn = nil
			end
			Notify("Particles", "New effects allowed again. Existing ones stay off until rejoin.", "info", 4)
		end
	end,
})
PerfTab:Button({
	Title = "Strip textures and effects",
	Desc  = "Big boost, but only revertible by rejoining",
	Icon  = "eraser",
	Callback = function()
		Window:Dialog({
			Title   = "Are you sure?",
			Content = "All textures, decals and particles will be removed until you rejoin the server.",
			Buttons = {
				{ Title = "Cancel" },
				{
					Title   = "Strip",
					Variant = "Primary",
					Callback = function()
						task.spawn(function()
							local char = GetChar()
							local count = 0
							for _, v in ipairs(workspace:GetDescendants()) do
								count += 1
								if count % 700 == 0 then task.wait() end
								if char and v:IsDescendantOf(char) then continue end
								pcall(function()
									if v:IsA("BasePart") then
										v.Material    = Enum.Material.SmoothPlastic
										v.Reflectance = 0
										v.CastShadow  = false
									elseif v:IsA("Decal") or v:IsA("Texture") then
										v.Transparency = 1
									elseif v:IsA("ParticleEmitter") or v:IsA("Trail")
										or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
										v.Enabled = false
									end
								end)
							end
							Notify("Done", "Objects processed: " .. count, "check", 4)
						end)
					end,
				},
			},
		})
	end,
})
PerfTab:Section({ Title = "Frame cap" })
PerfTab:Slider({
	Flag  = "FPSCap",
	Title = "FPS cap",
	Desc  = "Works if your executor supports setfpscap",
	Step  = 10,
	Value = { Min = 30, Max = 360, Default = 240 },
	Callback = function(value)
		local cap = setfpscap or set_fps_cap or (syn and syn.set_fps_cap)
		if cap then pcall(cap, value) end
	end,
})
PerfTab:Section({ Title = "Sound" })
PerfTab:Slider({
	Flag  = "Volume",
	Title = "Master volume",
	Step  = 5,
	Value = { Min = 0, Max = 100, Default = 100 },
	Callback = function(value)
		pcall(function()
			game:GetService("UserSettings"):GetService("UserGameSettings").MasterVolume = value / 100
		end)
	end,
})
PerfTab:Section({ Title = "Other" })
local AfkInfo
PerfTab:Toggle({
	Flag  = "AntiAFK",
	Title = "Anti-AFK",
	Desc  = "Prevents the 20 minute idle kick",
	Icon  = "coffee",
	Value = false,
	Callback = function(state)
		if AfkConnection then
			AfkConnection:Disconnect()
			AfkConnection = nil
		end
		if state then
			local ok = pcall(function()
				local VirtualUser = game:GetService("VirtualUser")
				AfkConnection = Track(LocalPlayer.Idled:Connect(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
					AfkCount += 1
					pcall(function()
						AfkInfo:SetDesc("Idle kicks prevented this session: " .. AfkCount)
					end)
				end))
			end)
			if not ok then
				Notify("Failed", "VirtualUser is not available in this environment", "circle-alert", 4)
			end
		end
	end,
})
AfkInfo = PerfTab:Paragraph({
	Title     = "Anti-AFK stats",
	Desc      = "Idle kicks prevented this session: 0",
	Image     = "shield",
	ImageSize = 22,
})
local Cards = {}
local function ClearCards()
	for _, card in ipairs(Cards) do
		pcall(function() card:Destroy() end)
	end
	table.clear(Cards)
end
local function BuildCard(plr)
	local config = {
		Title     = plr.DisplayName .. (plr == LocalPlayer and "  (you)" or ""),
		Desc      = string.format("@%s  ·  UserId: %d  ·  account age %d days", plr.Name, plr.UserId, plr.AccountAge),
		Image     = "rbxthumb://type=AvatarHeadShot&id=" .. plr.UserId .. "&w=48&h=48",
		ImageSize = 36,
		Buttons   = {
			{
				Title = "Username",
				Icon  = "copy",
				Callback = function() CopyWithToast(plr.Name, "@" .. plr.Name) end,
			},
			{
				Title = "Profile",
				Icon  = "link",
				Callback = function()
					CopyWithToast("https://www.roblox.com/users/" .. plr.UserId .. "/profile", "Profile link")
				end,
			},
		},
	}
	local ok, card = pcall(function() return PlrTab:Paragraph(config) end)
	if not ok or not card then
		config.Image = "user"
		config.ImageSize = 22
		card = PlrTab:Paragraph(config)
	end
	return card
end
local function Refresh()
	ClearCards()
	local list = Players:GetPlayers()
	table.sort(list, function(a, b)
		if a == b then return false end
		if a == LocalPlayer then return true end
		if b == LocalPlayer then return false end
		return a.DisplayName:lower() < b.DisplayName:lower()
	end)
	for _, plr in ipairs(list) do
		table.insert(Cards, BuildCard(plr))
	end
end
PlrTab:Section({ Title = "Actions" })
PlrTab:Button({
	Title = "Refresh list",
	Icon  = "refresh-cw",
	Callback = Refresh,
})
PlrTab:Section({ Title = "In server" })
Track(Players.PlayerAdded:Connect(function(plr)
	HookEspRespawn(plr)
	if NamesHidden then
		task.delay(1, function()
			if NamesHidden then SetNamesHidden(true) end
		end)
	end
end))
Track(Players.PlayerRemoving:Connect(RemoveEsp))
UITab:Section({ Title = "Appearance" })
UITab:Dropdown({
	Flag   = "Theme",
	Title  = "Theme",
	Values = { "Dark", "Light", "Rose", "Plant", "Indigo", "Sky", "Violet", "Amber" },
	Value  = "Dark",
	Callback = function(theme)
		pcall(function() WindUI:SetTheme(theme) end)
	end,
})
UITab:Slider({
	Flag  = "UIScale",
	Title = "Menu scale",
	Step  = 5,
	Value = { Min = 60, Max = 130, Default = 100 },
	Callback = function(value)
		pcall(function() Window:SetUIScale(value / 100) end)
	end,
})
UITab:Keybind({
	Flag  = "ToggleKey",
	Title = "Menu toggle key",
	Desc  = "Opens and closes the hub",
	Value = "RightControl",
	Callback = function(key)
		pcall(function() Window:SetToggleKey(Enum.KeyCode[key]) end)
	end,
})
UITab:Section({ Title = "Roblox UI" })
UITab:Toggle({
	Flag  = "CleanScreen",
	Title = "Clean screen",
	Desc  = "Hides the whole Roblox interface, handy for screenshots",
	Icon  = "camera",
	Value = false,
	Callback = function(state)
		CleanScreen = state
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, not state) end)
		pcall(function() StarterGui:SetCore("TopbarEnabled", not state) end)
		SyncOverlay()
	end,
})
UITab:Toggle({
	Flag  = "HideChat",
	Title = "Hide chat",
	Icon  = "message-square-off",
	Value = false,
	Callback = function(state)
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not state) end)
	end,
})
UITab:Toggle({
	Flag  = "HideList",
	Title = "Hide player list",
	Icon  = "list-x",
	Value = false,
	Callback = function(state)
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not state) end)
	end,
})
UITab:Section({ Title = "Script" })
UITab:Button({
	Title = "Save settings",
	Desc  = "They will be restored on the next launch",
	Icon  = "save",
	Callback = function()
		local ok = pcall(function() Config:Save() end)
		Notify(ok and "Saved" or "Failed",
			ok and "Settings written to disk" or "This executor cannot write files",
			ok and "check" or "circle-alert", 3)
	end,
})
local function Unload()
	if not Running then return end
	Running = false
	for _, conn in ipairs(Connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(Connections)
	StopFly()
	SetSpin(false)
	pcall(function()
		local hrp = GetHRP()
		if hrp then hrp.Anchored = false end
	end)
	pcall(ResetMovement)
	pcall(function() workspace.Gravity = DefaultGravity end)
	ClearAllEsp()
	pcall(function()
		Lighting.Brightness    = OriginalLighting.Brightness
		Lighting.ClockTime     = OriginalLighting.ClockTime
		Lighting.GlobalShadows = OriginalLighting.GlobalShadows
		Lighting.Ambient       = OriginalLighting.Ambient
		Lighting.FogEnd        = OriginalLighting.FogEnd
	end)
	pcall(function() Overlay:Destroy() end)
	pcall(function() Cross:Destroy() end)
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
	pcall(function() StarterGui:SetCore("TopbarEnabled", true) end)
	pcall(function() workspace.CurrentCamera.FieldOfView = DefaultFOV end)
	SetNamesHidden(false)
	pcall(function() ApplyPreset("Default") end)
	pcall(function() Window:Destroy() end)
	_G.ZeroMercyUnload = nil
end
_G.ZeroMercyUnload = Unload
UITab:Button({
	Title = "Unload script",
	Desc  = "Disconnects everything, restores UI, FOV, graphics and physics",
	Icon  = "log-out",
	Color = Color3.fromHex("#ff4830"),
	Callback = Unload,
})
pcall(function()
	Window:OnDestroy(Unload)
end)
task.spawn(function()
	while Running and task.wait(0.5) do
		Ping = GetPing()
		pcall(function()
			Info:SetTitle(string.format("FPS: %d   ·   Ping: %d ms", FPS, Ping))
			Info:SetDesc(string.format(
				"Players: %d/%d   ·   in server: %s",
				#Players:GetPlayers(), Players.MaxPlayers, FormatTime(os.time() - StartTime)
			))
			if ShowSpeed then
				Label.Text = string.format("FPS %d  ·  PING %d ms  ·  SPD %d", FPS, Ping, GetSpeed())
			else
				Label.Text = string.format("FPS %d  ·  PING %d ms", FPS, Ping)
			end
		end)
	end
end)
-- OTHER TAB (inside a function so the script stays under Lua's local limit)
;(function()
	local Tab = Window:Tab({ Title = "Other", Icon = "sparkles" })
	local targets = {}

	local function getP(name) return name and Players:FindFirstChild(name) end
	local function root(plr)
		local c = plr and plr.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end
	local function myAnimator()
		local c = LocalPlayer.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		return h and h:FindFirstChildOfClass("Animator")
	end
	local function newSec(title) Tab:Section({ Title = title }) end
	local function targetDrop(key)
		local function names()
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then table.insert(list, p.Name) end
			end
			return list
		end
		local drop = Tab:Dropdown({ Title = "Player", Values = names(), Multi = false, AllowNone = true,
			Callback = function(o) targets[key] = type(o) == "table" and (o.Title or o[1]) or o end })
		local function refresh() task.defer(function() pcall(function() drop:Refresh(names()) end) end) end
		Track(Players.PlayerAdded:Connect(refresh))
		Track(Players.PlayerRemoving:Connect(refresh))
	end

	-- Sky Destroyer v2
	do
		newSec("Sky Destroyer v2")
		local SK = { on = false, speed = 1, track = nil }
		local function stopTrack()
			if SK.track then pcall(function() SK.track:Stop() end) SK.track = nil end
		end
		local function play()
			local an = myAnimator()
			if not an then return end
			local ok, obj = pcall(function() return game:GetObjects("rbxassetid://93224413172183") end)
			local a = ok and obj and obj[1]
			if not (a and a:IsA("Animation")) then
				Notify("Sky Destroyer", "Emote failed to load", "circle-alert", 3)
				return
			end
			stopTrack()
			local t = an:LoadAnimation(a)
			t.Looped = true
			t.Priority = Enum.AnimationPriority.Action
			t:Play()
			t:AdjustSpeed(SK.speed)
			SK.track = t
		end
		Tab:Toggle({ Title = "Sky Destroyer v2", Desc = "Plays the emote (replays after respawn).", Icon = "hammer", Value = false,
			Callback = function(state)
				SK.on = state
				if state then play() else stopTrack() end
			end })
		Tab:Slider({ Title = "Speed", Step = 1, Value = { Min = 1, Max = 100, Default = 1 },
			Callback = function(v)
				SK.speed = math.floor(v)
				if SK.track then pcall(function() SK.track:AdjustSpeed(SK.speed) end) end
			end })
		Track({ Disconnect = function() SK.on = false stopTrack() end })
		task.spawn(function()
			while Running do
				task.wait(0.6)
				if SK.on and not (SK.track and SK.track.IsPlaying) then pcall(play) end
			end
		end)
	end

	-- Stand By + Headstand share a BodyPosition follower
	local function follower(key, offsetFn)
		local F = { conn = nil, bp = nil }
		local function stop()
			if F.conn then F.conn:Disconnect() F.conn = nil end
			if F.bp then F.bp:Destroy() F.bp = nil end
		end
		local function start()
			stop()
			F.conn = RunService.RenderStepped:Connect(function()
				local mr, tr = root(LocalPlayer), root(getP(targets[key]))
				if not (mr and tr) then
					if F.bp then F.bp:Destroy() F.bp = nil end
					return
				end
				if not F.bp or F.bp.Parent ~= mr then
					if F.bp then F.bp:Destroy() end
					F.bp = Instance.new("BodyPosition")
					F.bp.MaxForce = Vector3.new(1e7, 1e7, 1e7)
					F.bp.P = 50000
					F.bp.D = 200
					F.bp.Parent = mr
				end
				F.bp.Position = tr.Position + offsetFn(tr)
				mr.CFrame = CFrame.new(mr.Position) * CFrame.Angles(0, math.rad(tr.Orientation.Y), 0)
				mr.AssemblyLinearVelocity = Vector3.zero
			end)
		end
		Track({ Disconnect = stop })
		return start, stop
	end

	do
		newSec("Stand By")
		local mode = "BACK"
		targetDrop("stand")
		Tab:Dropdown({ Title = "Side", Values = { "BACK", "FRONT", "LEFT", "RIGHT" }, Value = "BACK", Multi = false,
			Callback = function(o) mode = o end })
		local start, stop = follower("stand", function(tr)
			if mode == "FRONT" then return tr.CFrame.LookVector * 5
			elseif mode == "LEFT" then return -tr.CFrame.RightVector * 5
			elseif mode == "RIGHT" then return tr.CFrame.RightVector * 5 end
			return -tr.CFrame.LookVector * 5
		end)
		Tab:Toggle({ Title = "Stand By", Desc = "Follow and stand next to the selected player.", Icon = "user", Value = false,
			Callback = function(state) if state then start() else stop() end end })
	end

	do
		newSec("Headstand")
		local height = 13
		targetDrop("head")
		Tab:Slider({ Title = "Height", Step = 1, Value = { Min = 3, Max = 40, Default = 13 },
			Callback = function(v) height = v end })
		local start, stop = follower("head", function() return Vector3.new(0, height, 0) end)
		Tab:Toggle({ Title = "Headstand", Desc = "Hover above the selected player.", Icon = "arrow-down", Value = false,
			Callback = function(state) if state then start() else stop() end end })
	end

	-- Celestial Emote Mirror
	do
		newSec("Celestial Emote Mirror")
		local MR = { conn = nil, anim = nil, id = nil }
		local function stop()
			if MR.conn then MR.conn:Disconnect() MR.conn = nil end
			if MR.anim then pcall(function() MR.anim:Stop() end) MR.anim = nil end
			MR.id = nil
		end
		local function start()
			stop()
			MR.conn = RunService.Heartbeat:Connect(function()
				local tp = getP(targets.mirror)
				local tc = tp and tp.Character
				local th = tc and tc:FindFirstChildOfClass("Humanoid")
				local ta = th and th:FindFirstChildOfClass("Animator")
				local ma = myAnimator()
				if not (ta and ma) then return end
				local tr = ta:GetPlayingAnimationTracks()[1]
				if not (tr and tr.Animation) then
					if MR.anim then pcall(function() MR.anim:Stop() end) MR.anim = nil MR.id = nil end
					return
				end
				local id = tr.Animation.AnimationId
				if id ~= MR.id then
					if MR.anim then pcall(function() MR.anim:Stop() end) end
					local a = Instance.new("Animation")
					a.AnimationId = id
					MR.anim = ma:LoadAnimation(a)
					MR.anim.Priority = Enum.AnimationPriority.Action2
					MR.anim.Looped = tr.Looped
					MR.anim:Play()
					MR.id = id
				end
				if MR.anim and tr.IsPlaying then
					MR.anim.TimePosition = tr.TimePosition
					MR.anim:AdjustSpeed(tr.Speed)
				end
			end)
		end
		targetDrop("mirror")
		Tab:Toggle({ Title = "Mirror Emotes", Desc = "Copy the emote the selected player is playing.", Icon = "copy", Value = false,
			Callback = function(state)
				if state and not targets.mirror then Notify("Emote Mirror", "Select a player first", "info", 3) end
				if state then start() else stop() end
			end })
		Track({ Disconnect = stop })
	end
end)()
-- SHIELD TAB
;(function()
	local Tab = Window:Tab({ Title = "Shield", Icon = "shield" })
	local RS = game:GetService("RunService")
	local lp = LocalPlayer
	local origHeight = workspace.FallenPartsDestroyHeight
	local conns, loops = {}, {}

	local function stop(key)
		if conns[key] then conns[key]:Disconnect() conns[key] = nil end
		loops[key] = nil
	end
	local function loop(key, delay, fn)
		local token = {}
		loops[key] = token
		task.spawn(function()
			while Running and loops[key] == token do
				pcall(fn)
				task.wait(delay)
			end
		end)
	end
	local function rootOf(plr)
		return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	end
	local function zero(root)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	local function myVehicle()
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		local seat = h and h.SeatPart
		local folder = workspace:FindFirstChild("Vehicles")
		if not (seat and folder) then return nil end
		for _, car in ipairs(folder:GetChildren()) do
			if seat:IsDescendantOf(car) then return car end
		end
	end
	local function toggle(title, desc, icon, callback)
		Tab:Toggle({ Title = title, Desc = desc, Icon = icon, Value = false, Callback = callback })
	end

	toggle("Anti Void", "Stops you dying in the void.", "shield", function(v)
		workspace.FallenPartsDestroyHeight = v and 0/0 or origHeight
	end)

	do
		local sitConns, on, token, seatModule, sendNet = {}, false, nil, nil, nil
		local function drop()
			for _, c in ipairs(sitConns) do c:Disconnect() end
			sitConns = {}
		end
		local function humOf()
			return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		end
		-- Life Together's own modules; does nothing in other games
		local function loadGame()
			local base = game:GetService("ReplicatedStorage"):FindFirstChild("Modules", true)
			if not base then return end
			pcall(function() sendNet = (getgenv and getgenv().Send) or require(base).net.send end)
			pcall(function() seatModule = require(base:FindFirstChild("Seat", true)) end)
		end
		local lastSend = 0
		local function stand()
			local h = humOf()
			if not h then return end
			local seat = h.SeatPart
			local carried = h:GetAttribute("InHumanoidVehicle") ~= nil
			if not (h.Sit or seat or carried) then return end
			if seat then
				-- switch the seat off for a moment so you do not sit straight back down
				pcall(function() seat.Disabled = true seat:SetAttribute("Disabled", true) end)
				task.delay(0.35, function()
					pcall(function() seat.Disabled = false seat:SetAttribute("Disabled", false) end)
				end)
				local weld = seat:FindFirstChild("SeatWeld")
				if weld then weld:Destroy() end
			end
			h.Sit = false
			h:ChangeState(Enum.HumanoidStateType.Jumping)
			if sendNet and os.clock() - lastSend > 0.15 then
				lastSend = os.clock()
				pcall(sendNet, "stop_sitting")
			end
			local root = rootOf(lp)
			if root and (seat or carried) then root.CFrame = root.CFrame * CFrame.new(0, 3, -2) end
		end
		local function hook(char)
			drop()
			local h = char and char:WaitForChild("Humanoid", 5)
			if not (h and on) then return end
			h:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
			local function check() task.defer(function() if on then pcall(stand) end end) end
			table.insert(sitConns, h:GetPropertyChangedSignal("Sit"):Connect(check))
			table.insert(sitConns, h:GetPropertyChangedSignal("SeatPart"):Connect(check))
			table.insert(sitConns, h:GetAttributeChangedSignal("InHumanoidVehicle"):Connect(check))
			check()
		end
		toggle("Anti Sit", "Gets you out of seats and carry vehicles.", "armchair", function(v)
			on = v
			stop("sit")
			drop()
			if v then
				loadGame()
				if seatModule then pcall(function() seatModule.enabled.set(false) end) end
				conns.sit = lp.CharacterAdded:Connect(hook)
				task.spawn(hook, lp.Character)
				token = {}
				local mine = token
				task.spawn(function()
					while Running and on and token == mine do
						pcall(stand)
						task.wait(0.2)
					end
				end)
			else
				if seatModule then pcall(function() seatModule.enabled.set(true) end) end
				local h = humOf()
				if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end
			end
		end)
		Track({ Disconnect = function() on = false drop() end })
	end

	toggle("Anti AFK", "Stops the idle kick.", "clock", function(v)
		stop("afk")
		if not v then return end
		conns.afk = lp.Idled:Connect(function()
			local vu = game:GetService("VirtualUser")
			vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			task.wait(1)
			vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
		end)
	end)

	toggle("Anti Fling (no collide)", "Turns off your collisions.", "shield-check", function(v)
		stop("collide")
		if not v then return end
		conns.collide = RS.Stepped:Connect(function()
			if not lp.Character then return end
			for _, d in ipairs(lp.Character:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = false end
			end
		end)
	end)

	toggle("Anti Fling (speed)", "Stops sudden spinning or flying.", "shield", function(v)
		stop("speed")
		if not v then return end
		loop("speed", 0.1, function()
			local root = rootOf(lp)
			if not root or myVehicle() then return end
			if root.AssemblyLinearVelocity.Magnitude > 220 or root.AssemblyAngularVelocity.Magnitude > 60 then zero(root) end
		end)
	end)

	local touched = {}
	toggle("Anti Car Fling", "Other players' cars cannot push you.", "car", function(v)
		stop("car")
		if not v then
			for p in pairs(touched) do pcall(function() p.CanCollide = true end) end
			touched = {}
			return
		end
		loop("car", 0.3, function()
			local folder = workspace:FindFirstChild("Vehicles")
			if not folder then return end
			local mine = myVehicle()
			for _, car in ipairs(folder:GetChildren()) do
				if car ~= mine then
					for _, d in ipairs(car:GetDescendants()) do
						if d:IsA("BasePart") and d.CanCollide then
							touched[d] = true
							d.CanCollide = false
						end
					end
				end
			end
		end)
	end)

	local function antiBang(key, title, desc, dist, enter, hold, leave)
		local inside, saved, lastRoot = false, nil, nil
		toggle(title, desc, "shield", function(v)
			stop(key)
			if not v then
				local root = rootOf(lp)
				if inside and root then pcall(leave, root, lp.Character, saved) end
				inside = false
				return
			end
			workspace.FallenPartsDestroyHeight = 0/0
			conns[key] = RS.Heartbeat:Connect(function()
				local root = rootOf(lp)
				if not root then return end
				if root ~= lastRoot then lastRoot, inside = root, false end
				local ref = inside and saved.Position or root.Position
				local near = false
				for _, p in ipairs(Players:GetPlayers()) do
					local r = p ~= lp and rootOf(p)
					if r and (ref - r.Position).Magnitude <= dist then near = true break end
				end
				if near then
					if not inside then saved, inside = root.CFrame, true pcall(enter, root, lp.Character, saved)
					else pcall(hold, root, lp.Character, saved) end
				elseif inside then
					inside = false
					pcall(leave, root, lp.Character, saved)
				end
			end)
		end)
	end

	local function hide(root, ch, sv)
		root.CFrame = CFrame.new(sv.X, -2400, sv.Z)
		zero(root)
	end
	local function back(root, ch, sv)
		for _, c in ipairs(ch:GetChildren()) do
			if c:IsA("BasePart") then c.CanTouch, c.CanCollide, c.Anchored = true, true, false end
		end
		root.CFrame = sv
		zero(root)
	end
	local function hideNoTouch(root, ch, sv)
		for _, c in ipairs(ch:GetChildren()) do
			if c:IsA("BasePart") then c.CanTouch, c.CanCollide = false, false end
		end
		root.CFrame = CFrame.new(sv.X, -2500, sv.Z)
		zero(root)
	end
	antiBang("bang1", "Anti Bang v1", "Hides under the map.", 9, hide, hide, back)
	antiBang("bang2", "Anti Bang v2", "Hides and turns touch off.", 7, hideNoTouch, hideNoTouch, back)
	antiBang("bang3", "Anti Bang v3", "Freezes you high in the sky.", 9,
		function(root, ch, sv) root.Anchored = true root.CFrame = sv + Vector3.new(0, 5000, 0) end,
		function(root) root.Anchored = true end,
		function(root, ch, sv) root.Anchored = false root.CFrame = sv zero(root) end)

	Track({ Disconnect = function()
		for key in pairs(conns) do stop(key) end
		loops = {}
		workspace.FallenPartsDestroyHeight = origHeight
	end })
end)()

-- TROLL TAB (inside a function so the script stays under Lua's local limit)
;(function()
	local Tab = Window:Tab({ Title = "Troll", Icon = "smile" })

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local StarterGui = game:GetService("StarterGui")
	local CoreGui = game:GetService("CoreGui")
	local LocalPlayer = Players.LocalPlayer

	local selectedName = nil

	local function notifyMsg(title, text, icon, dur)
		if type(Notify) == "function" then
			pcall(function() Notify(title or "Troll", tostring(text), icon or "info", dur or 3) end)
			return
		end
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = title or "Troll",
				Text = tostring(text),
				Duration = dur or 3,
			})
		end)
	end

	local function getTarget()
		if selectedName then
			local plr = Players:FindFirstChild(selectedName)
			if plr then return plr end
		end
		if typeof(_G.ArwaTarget) == "Instance" and _G.ArwaTarget:IsA("Player") and _G.ArwaTarget.Parent then
			return _G.ArwaTarget
		end
		return nil
	end

	local function getRoot(char)
		if not char then return nil end
		local hum = char:FindFirstChildOfClass("Humanoid")
		return (hum and hum.RootPart) or char:FindFirstChild("HumanoidRootPart")
	end

	local function getTorso(char)
		if not char then return nil end
		return char:FindFirstChild("Torso")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("LowerTorso")
			or char:FindFirstChild("HumanoidRootPart")
	end

	local function isR15(char)
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.RigType == Enum.HumanoidRigType.R15
	end

	local function hasLowerTorso(char)
		return char ~= nil and char:FindFirstChild("LowerTorso") ~= nil
	end

	local function ensureAnimator(hum)
		if not hum then return nil end
		local anim = hum:FindFirstChildOfClass("Animator")
		if not anim then
			anim = Instance.new("Animator")
			anim.Parent = hum
		end
		return anim
	end

	-- Target selector + auto-refreshing dropdown
	do
		Tab:Section({ Title = "Target" })
		local function playerNames()
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then
					table.insert(list, p.Name)
				end
			end
			return list
		end

		local drop = Tab:Dropdown({
			Title = "Select Target",
			Values = playerNames(),
			Multi = false,
			AllowNone = true,
			Callback = function(o)
				local pick = type(o) == "table" and (o.Title or o[1]) or o
				selectedName = (pick and pick ~= "") and pick or nil
				if selectedName then
					local p = Players:FindFirstChild(selectedName)
					if p then _G.ArwaTarget = p end
				end
			end
		})

		local function refresh()
			task.defer(function()
				pcall(function() drop:Refresh(playerNames()) end)
			end)
		end

		Track(Players.PlayerAdded:Connect(refresh))
		Track(Players.PlayerRemoving:Connect(refresh))
	end

	-- 1. Bang
	do
		Tab:Section({ Title = "Bang" })
		local S = { on = false, conn = nil, noclipConn = nil, diedConn = nil, track = nil, anim = nil }
		local offset = CFrame.new(0, 0, 1.1)

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			if S.noclipConn then S.noclipConn:Disconnect() S.noclipConn = nil end
			if S.diedConn then S.diedConn:Disconnect() S.diedConn = nil end
			if S.track then pcall(function() S.track:Stop() end) S.track = nil end
			if S.anim then pcall(function() S.anim:Destroy() end) S.anim = nil end
		end

		Tab:Toggle({
			Title = "Bang",
			Desc = "Bang the selected target.",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local myRoot = getRoot(char)
				if not char or not hum or not myRoot then
					notifyMsg("Troll", "❌ No character", "circle-alert", 3)
					return
				end

				S.on = true
				S.noclipConn = RunService.Stepped:Connect(function()
					for _, p in ipairs(Players:GetPlayers()) do
						if p ~= LocalPlayer and p.Character then
							for _, part in ipairs(p.Character:GetChildren()) do
								if part:IsA("BasePart") and part.CanCollide then
									part.CanCollide = false
								end
							end
						end
					end
				end)

				S.anim = Instance.new("Animation")
				S.anim.AnimationId = isR15(char) and "rbxassetid://5918726674" or "rbxassetid://148840371"
				S.track = hum:LoadAnimation(S.anim)
				S.track:Play(0.1, 1, 1)
				S.track:AdjustSpeed(3)

				local targetName = target.Name
				S.conn = RunService.Heartbeat:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local tp = Players:FindFirstChild(targetName)
					local torso = tp and tp.Character and getTorso(tp.Character)
					local rp = getRoot(LocalPlayer.Character)
					if torso and rp then
						rp.CFrame = torso.CFrame * offset
						rp.AssemblyLinearVelocity = Vector3.zero
						rp.AssemblyAngularVelocity = Vector3.zero
					end
				end)

				S.diedConn = hum.Died:Connect(stop)
				notifyMsg("Troll", "💕 Bang ON", "heart", 3)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 2. Bang Target Face
	do
		Tab:Section({ Title = "Bang Target Face" })
		local S = { on = false, conn = nil, startTick = 0 }

		local function getFaceDir(plr, head)
			local lv = head.CFrame.LookVector
			if lv.Magnitude > 0.001 then return lv.Unit end
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if hrp and hrp.CFrame.LookVector.Magnitude > 0.001 then
				return hrp.CFrame.LookVector.Unit
			end
			return Vector3.new(0, 0, -1)
		end

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.Sit = false end
		end

		Tab:Toggle({
			Title = "Bang Target Face",
			Desc = "Sit and bang against the target's face.",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end
				S.on = true
				S.startTick = tick()
				notifyMsg("Troll", string.format("🍆 Banging %s's face", target.DisplayName), "info", 3)

				S.conn = RunService.Heartbeat:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local tp = getTarget()
					local tChar = tp and tp.Character
					local myChar = LocalPlayer.Character
					local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					local head = tChar and tChar:FindFirstChild("Head")
					if not (myHum and myRoot and head) then return end

					myHum.Sit = true
					local dir = getFaceDir(tp, head)
					local wave = math.sin((tick() - S.startTick) * 22)
					local pos = head.Position + dir * 0.9 + Vector3.new(0, 0.3, 0) + (-dir * (wave * 0.55))
					myRoot.CFrame = CFrame.lookAt(pos, head.Position)
					myRoot.AssemblyLinearVelocity = Vector3.zero
					myRoot.AssemblyAngularVelocity = Vector3.zero
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 3. Jerk on Target
	do
		Tab:Section({ Title = "Jerk on Target" })
		local S = { on = false, conn = nil, track = nil }

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			if S.track then
				pcall(function() S.track:Stop() S.track:Destroy() end)
				S.track = nil
			end
			local char = LocalPlayer.Character
			if char then
				for _, part in ipairs(char:GetChildren()) do
					if part:IsA("BasePart") then part.CanCollide = true end
				end
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then
					hrp.Velocity = Vector3.zero
					hrp.RotVelocity = Vector3.zero
				end
				local anim = ensureAnimator(char:FindFirstChildOfClass("Humanoid"))
				if anim then
					for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
						local id = tr.Animation and tr.Animation.AnimationId
						if id == "rbxassetid://698251653" or id == "rbxassetid://72042024" then
							pcall(function() tr:Stop() tr:Destroy() end)
						end
					end
				end
			end
		end

		Tab:Toggle({
			Title = "Jerk on Target",
			Desc = "Lock behind target and loop jerk animation.",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end

				S.on = true
				notifyMsg("Troll", string.format("💦 Jerking on %s", target.DisplayName), "info", 3)

				task.spawn(function()
					local lastChar = nil
					while S.on and (Running == nil or Running) do
						local char = LocalPlayer.Character
						local hum = char and char:FindFirstChildOfClass("Humanoid")
						local animator = hum and hum:FindFirstChildOfClass("Animator")
						if hum and animator and hum.Health > 0 then
							local r15 = hum.RigType == Enum.HumanoidRigType.R15
							if lastChar ~= char then
								lastChar = char
								if S.track then
									pcall(function() S.track:Stop() S.track:Destroy() end)
									S.track = nil
								end
							end
							if not S.track then
								local a = Instance.new("Animation")
								a.AnimationId = r15 and "rbxassetid://698251653" or "rbxassetid://72042024"
								S.track = animator:LoadAnimation(a)
								S.track.Priority = Enum.AnimationPriority.Action
							end
							S.track:Play()
							local spd = r15 and 0.7 or 0.65
							S.track:AdjustSpeed(spd)
							S.track.TimePosition = 0.6
							while S.on and S.track and S.track.TimePosition < spd do
								task.wait()
							end
							if S.track then pcall(function() S.track:Stop() end) end
						else
							task.wait(0.5)
						end
					end
				end)

				S.conn = RunService.Stepped:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local tp = getTarget()
					if not tp then
						notifyMsg("Troll", "💦 Target left", "info", 3)
						stop()
						return
					end
					local myChar = LocalPlayer.Character
					local tChar = tp.Character
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
					local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
					if myRoot and myHum and myHum.Health > 0 and tRoot and tHum and tHum.Health > 0 then
						for _, part in ipairs(myChar:GetChildren()) do
							if part:IsA("BasePart") then part.CanCollide = false end
						end
						myRoot.Velocity = Vector3.zero
						myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, -2.5) * CFrame.Angles(0, math.pi, 0)
					end
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 4. Hug Target
	do
		Tab:Section({ Title = "Hug Target" })
		local S = { on = false, conn = nil, track = nil }

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			if S.track then pcall(function() S.track:Stop(0) end) S.track = nil end
		end

		local function updatePos()
			local char = LocalPlayer.Character
			local myRoot = char and char:FindFirstChild("HumanoidRootPart")
			local tp = getTarget()
			local tRoot = tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart")
			if myRoot and tRoot then
				myRoot.CFrame = CFrame.new((tRoot.CFrame * CFrame.new(0, -0.2, -1.2)).Position, tRoot.Position)
			end
		end

		Tab:Toggle({
			Title = "Hug Target",
			Desc = "Hug the selected target (R15 only).",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not hum then return end
				if hum.RigType ~= Enum.HumanoidRigType.R15 then
					notifyMsg("Troll", "⚠️ R15 only", "circle-alert", 3)
					return
				end

				S.on = true
				updatePos()
				pcall(function()
					local ok, res = pcall(function()
						return hum:PlayEmoteAndGetAnimTrackById(80878214292612)
					end)
					if ok and res then
						res.Looped = true
						S.track = res
					else
						local a = Instance.new("Animation")
						a.AnimationId = "rbxassetid://80878214292612"
						local tr = hum:LoadAnimation(a)
						tr.Priority = Enum.AnimationPriority.Action4
						tr.Looped = true
						tr:Play(0)
						S.track = tr
					end
				end)

				S.conn = RunService.Heartbeat:Connect(function()
					if S.on and (Running == nil or Running) then
						updatePos()
					end
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 5. Sit on Target
	do
		Tab:Section({ Title = "Sit on Target" })
		local S = { on = false, conn = nil }

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.Sit = false end
		end

		Tab:Toggle({
			Title = "Sit on Target",
			Desc = "Sit on top of the selected target.",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end
				S.on = true
				notifyMsg("Troll", string.format("💺 Sitting on %s", target.DisplayName), "info", 3)
				S.conn = RunService.Heartbeat:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local tp = getTarget()
					local tRoot = tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart")
					local myChar = LocalPlayer.Character
					local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					if tRoot and myHum and myRoot then
						myHum.Sit = true
						myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 2.2, 0)
						myRoot.AssemblyLinearVelocity = Vector3.zero
						myRoot.AssemblyAngularVelocity = Vector3.zero
					end
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 6. Backpack
	do
		Tab:Section({ Title = "Backpack" })
		local S = { on = false, conn = nil, track = nil }

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			if S.track then
				pcall(function() S.track:Stop() S.track:Destroy() end)
				S.track = nil
			end
			local char = LocalPlayer.Character
			if char then
				local hum = char:FindFirstChildOfClass("Humanoid")
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hum then
					hum.PlatformStand = false
					hum.AutoRotate = true
					hum.Sit = false
				end
				if hrp then
					hrp.Velocity = Vector3.zero
					hrp.RotVelocity = Vector3.zero
				end
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Massless = false
						part.CanCollide = true
					end
				end
			end
		end

		Tab:Toggle({
			Title = "Backpack",
			Desc = "Ride on the selected target's back.",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local animator = ensureAnimator(hum)
				local isR6 = hum and hum.RigType == Enum.HumanoidRigType.R6

				S.on = true
				if hum then
					if isR6 then
						hum.PlatformStand = false
						hum.Sit = true
					else
						hum.PlatformStand = true
					end
					hum.AutoRotate = false
				end

				if animator and not isR6 then
					pcall(function()
						local a = Instance.new("Animation")
						a.AnimationId = "rbxassetid://2506281703"
						S.track = animator:LoadAnimation(a)
						S.track.Priority = Enum.AnimationPriority.Action4
						S.track.Looped = true
						S.track:Play()
					end)
				end

				notifyMsg("Troll", string.format("🎒 Carrying: %s", target.DisplayName), "info", 3)
				S.conn = RunService.Heartbeat:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local myChar = LocalPlayer.Character
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					local tp = getTarget()
					local torso = tp and tp.Character and getTorso(tp.Character)
					if not myRoot or not torso then return end

					if isR6 then
						if myHum then
							myHum.Sit = true
							myHum.AutoRotate = false
						end
						local lv = torso.CFrame.LookVector
						local flat = Vector3.new(lv.X, 0, lv.Z)
						if flat.Magnitude < 0.001 then flat = Vector3.new(0, 0, -1) end
						local unit = flat.Unit
						local pos = torso.Position - unit * 1
						myRoot.CFrame = CFrame.lookAt(pos, pos + unit)
						myRoot.AssemblyLinearVelocity = Vector3.zero
						myRoot.AssemblyAngularVelocity = Vector3.zero
					else
						for _, part in ipairs(myChar:GetDescendants()) do
							if part:IsA("BasePart") then
								part.Massless = true
								part.CanCollide = false
								part.Velocity = Vector3.zero
								part.RotVelocity = Vector3.zero
							end
						end
						if myHum then
							myHum.PlatformStand = true
							myHum.AutoRotate = false
						end
						myRoot.Velocity = Vector3.zero
						myRoot.CFrame = torso.CFrame * CFrame.new(0, 0.2, 1.2) * CFrame.Angles(0, math.pi, 0)
					end
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 7. Carry
	do
		Tab:Section({ Title = "Carry" })
		local S = { on = false, yOffset = -7, holdUp = false, holdDown = false, hbConn = nil, adjConn = nil, gui = nil }

		local function destroyUi()
			S.holdUp = false
			S.holdDown = false
			if S.adjConn then S.adjConn:Disconnect() S.adjConn = nil end
			if S.gui then S.gui:Destroy() S.gui = nil end
		end

		local function makeControls()
			destroyUi()
			local sg = Instance.new("ScreenGui")
			sg.Name = "TrollCarryUI"
			sg.ResetOnSpawn = false
			pcall(function() sg.Parent = CoreGui end)
			if not sg.Parent then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end
			S.gui = sg

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(0, 65, 0, 140)
			frame.Position = UDim2.new(1, -85, 0.5, -70)
			frame.BackgroundTransparency = 1
			frame.Parent = sg

			local upBtn = Instance.new("TextButton")
			upBtn.Size = UDim2.new(1, 0, 0.5, -5)
			upBtn.Text = "🔼"
			upBtn.TextScaled = true
			upBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
			upBtn.BackgroundTransparency = 0.2
			upBtn.TextColor3 = Color3.new(1, 1, 1)
			upBtn.Parent = frame

			local dnBtn = Instance.new("TextButton")
			dnBtn.Size = UDim2.new(1, 0, 0.5, -5)
			dnBtn.Position = UDim2.new(0, 0, 0.5, 5)
			dnBtn.Text = "🔽"
			dnBtn.TextScaled = true
			dnBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
			dnBtn.BackgroundTransparency = 0.2
			dnBtn.TextColor3 = Color3.new(1, 1, 1)
			dnBtn.Parent = frame

			upBtn.MouseButton1Down:Connect(function() S.holdUp = true end)
			upBtn.MouseButton1Up:Connect(function() S.holdUp = false end)
			upBtn.MouseLeave:Connect(function() S.holdUp = false end)
			dnBtn.MouseButton1Down:Connect(function() S.holdDown = true end)
			dnBtn.MouseButton1Up:Connect(function() S.holdDown = false end)
			dnBtn.MouseLeave:Connect(function() S.holdDown = false end)

			S.adjConn = RunService.RenderStepped:Connect(function()
				if S.holdUp then S.yOffset = S.yOffset + 0.5 end
				if S.holdDown then S.yOffset = S.yOffset - 0.5 end
			end)
		end

		local function stop()
			S.on = false
			if S.hbConn then S.hbConn:Disconnect() S.hbConn = nil end
			destroyUi()
			local char = LocalPlayer.Character
			if char then
				local hum = char:FindFirstChildOfClass("Humanoid")
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hum then hum.PlatformStand = false end
				if hrp then
					hrp.Velocity = Vector3.zero
					hrp.RotVelocity = Vector3.zero
					hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(-90), 0, 0)
				end
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Massless = false
						part.CanCollide = true
					end
				end
			end
		end

		Tab:Toggle({
			Title = "Carry",
			Desc = "Carry the selected target with on-screen height buttons.",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not char or not hum then return end

				S.on = true
				S.yOffset = -7
				hum.PlatformStand = true
				makeControls()
				notifyMsg("Troll", "🤗 Carry ON (use buttons to adjust height)", "info", 3)

				S.hbConn = RunService.Heartbeat:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local tp = getTarget()
					local tRoot = tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart")
					local myChar = LocalPlayer.Character
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					if not (tRoot and myRoot and myHum) then return end

					for _, part in ipairs(myChar:GetDescendants()) do
						if part:IsA("BasePart") then
							part.CanCollide = (part.Name == "HumanoidRootPart" or part.Name == "Torso" or part.Name == "UpperTorso")
							part.Massless = true
						end
					end

					if (tRoot.AssemblyLinearVelocity or tRoot.Velocity).Y < -40 and S.yOffset > -7 then
						S.yOffset = -7
					end

					myRoot.CFrame = CFrame.new(tRoot.Position.X, tRoot.Position.Y + S.yOffset, tRoot.Position.Z)
						* CFrame.Angles(math.rad(90), 0, 0)
					myRoot.Velocity = Vector3.new(0, 15, 0)
					myRoot.RotVelocity = Vector3.zero
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- Shared helper for R15/LowerTorso offset-lock Troll actions
	local function offsetLockSection(secTitle, toggleTitle, toggleDesc, animId, offsetCf, speed, useMidHeight)
		Tab:Section({ Title = secTitle })
		local S = { on = false, conn = nil, track = nil }

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			if S.track then pcall(function() S.track:Stop() end) S.track = nil end
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum.PlatformStand = false end) end
		end

		local function startAnim()
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local animator = ensureAnimator(hum)
			if not animator then return end
			local a = Instance.new("Animation")
			a.AnimationId = animId
			local tr = animator:LoadAnimation(a)
			tr.Priority = Enum.AnimationPriority.Action4
			tr:Play()
			tr:AdjustSpeed(speed or 1.5)
			S.track = tr
		end

		Tab:Toggle({
			Title = toggleTitle,
			Desc = toggleDesc,
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not hasLowerTorso(char) then
					notifyMsg("Troll", "Your character must be R15 to use this feature", "circle-alert", 3)
					return
				end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end

				S.on = true
				if hum then pcall(function() hum.PlatformStand = false end) end
				startAnim()

				S.conn = RunService.Heartbeat:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local tp = getTarget()
					local tChar = tp and tp.Character
					local myChar = LocalPlayer.Character
					local myRoot = getRoot(myChar)
					local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
					if not (myRoot and tRoot) then return end

					local rel = tRoot.CFrame * offsetCf
					local yPos = tRoot.Position.Y
					if useMidHeight then
						local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
						local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
						local hip = (tHum and tHum.HipHeight or 2)
						local bot = tRoot.Position.Y - hip - (tRoot.Size.Y / 2)
						local head = tChar:FindFirstChild("Head")
						local top = head and (head.Position.Y + head.Size.Y / 2) or (bot + 5)
						local mid = (bot + top) / 2
						local myHip = (myHum and myHum.HipHeight or 2)
						yPos = mid + (myHip + myRoot.Size.Y / 2)
					end

					local dest = Vector3.new(rel.Position.X, yPos, rel.Position.Z)
					local look = Vector3.new(dest.X - tRoot.Position.X, 0, dest.Z - tRoot.Position.Z)
					if look.Magnitude <= 0.1 then
						local lv = tRoot.CFrame.LookVector
						look = Vector3.new(-lv.X, 0, -lv.Z)
						if look.Magnitude <= 0.1 then look = Vector3.new(0, 0, -1) end
					end

					myRoot.CFrame = CFrame.new(dest, dest + look)
					myRoot.Velocity = Vector3.zero
					myRoot.RotVelocity = Vector3.zero

					if S.track and not S.track.IsPlaying then
						pcall(function() S.track:Play() S.track:AdjustSpeed(speed or 1.5) end)
					end
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 8. Whip Target
	offsetLockSection("Whip Target", "🐎 Whip Target", "Whip the selected target (R15).", "rbxassetid://86151037747413", CFrame.new(0, 0, 3), 1.5, false)

	-- 9. Punch Target
	do
		Tab:Section({ Title = "Punch Target" })
		local S = { on = false, conn = nil, track = nil }

		local function stop()
			S.on = false
			if S.conn then S.conn:Disconnect() S.conn = nil end
			if S.track then pcall(function() S.track:Stop() end) S.track = nil end
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum.PlatformStand = false end) end
		end

		Tab:Toggle({
			Title = "👊 Punch Target",
			Desc = "Punch the selected target.",
			Value = false,
			Callback = function(state)
				stop()
				if not state then return end
				local target = getTarget()
				if not target or not target.Character then
					notifyMsg("Troll", "❌ No target selected", "circle-alert", 3)
					return
				end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local animator = ensureAnimator(hum)
				if not (char and hum and animator) then return end

				S.on = true
				pcall(function() hum.PlatformStand = false end)
				local a = Instance.new("Animation")
				a.AnimationId = isR15(char) and "rbxassetid://99593375638616" or "rbxassetid://126753849"
				S.track = animator:LoadAnimation(a)
				S.track.Priority = Enum.AnimationPriority.Action4
				S.track:Play()
				S.track:AdjustSpeed(1.5)

				S.conn = RunService.Heartbeat:Connect(function()
					if not S.on or (Running ~= nil and not Running) then return end
					local tp = getTarget()
					local tRoot = tp and tp.Character and tp.Character:FindFirstChild("HumanoidRootPart")
					local myRoot = getRoot(LocalPlayer.Character)
					if not (tRoot and myRoot) then return end

					local rel = tRoot.CFrame * CFrame.new(0, 0, -2.5)
					local dest = Vector3.new(rel.Position.X, tRoot.Position.Y, rel.Position.Z)
					myRoot.CFrame = (tRoot.Position - dest).Magnitude > 0.1
						and CFrame.new(dest, tRoot.Position)
						or (CFrame.new(dest) * (tRoot.CFrame - tRoot.CFrame.Position))
					myRoot.Velocity = Vector3.zero
					myRoot.RotVelocity = Vector3.zero

					if S.track and not S.track.IsPlaying then
						pcall(function() S.track:Play() S.track:AdjustSpeed(1.5) end)
					end
				end)
			end
		})
		Track({ Disconnect = stop })
	end

	-- 10. Poop on Target
	offsetLockSection("Poop on Target", "💩 Poop on Target", "Poop on the selected target (R15).", "rbxassetid://121561448415799", CFrame.new(0, 0, -2), 1.5, true)
end)()

-- ZM SPAMMER TAB (inside a function so the script stays under Lua's local limit)
;(function()
	local Tab = Window:Tab({ Title = "Zm Spammer", Icon = "message-square" })

	local Players = game:GetService("Players")
	local TextChatService = game:GetService("TextChatService")
	local SoundService = game:GetService("SoundService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local LocalPlayer = Players.LocalPlayer

	local customName = (_G.CustomName and tostring(_G.CustomName) ~= "") and tostring(_G.CustomName) or nil
	local function getTagName()
		if customName and customName ~= "" then
			return customName
		end
		if _G.CustomName and tostring(_G.CustomName) ~= "" then
			return tostring(_G.CustomName)
		end
		return LocalPlayer.DisplayName:upper()
	end

	local function getRawOrDisplayName()
		if customName and customName ~= "" then
			return customName
		end
		if _G.CustomName and tostring(_G.CustomName) ~= "" then
			return tostring(_G.CustomName)
		end
		return LocalPlayer.DisplayName
	end

	local emojis = { "👑", "🔥", "💀", "😛😎", "😎", "🖤", "🤍" }
	local function randEmoji()
		return emojis[math.random(1, #emojis)]
	end

	local function sendChat(msg)
		if not msg or msg == "" then return end
		local clipped = string.sub(tostring(msg), 1, 190)
		pcall(function()
			if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
				local channels = TextChatService:FindFirstChild("TextChannels")
				local rbxGeneral = channels and channels:FindFirstChild("RBXGeneral")
				if rbxGeneral then
					rbxGeneral:SendAsync(clipped)
					return
				end
			end
			local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
			local sayReq = events and events:FindFirstChild("SayMessageRequest")
			if sayReq then
				sayReq:FireServer(clipped, "All")
			end
		end)
	end

	local function playAlertSound()
		task.spawn(function()
			pcall(function()
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://18667264971"
				sound.Volume = 1
				sound.Parent = SoundService
				sound:Play()
				sound.Ended:Once(function()
					sound:Destroy()
				end)
			end)
		end)
	end

	local function sendLoadingBanner(suffixText)
		task.spawn(function()
			local v1 = getTagName()
			local v2 = randEmoji()
			local v3 = "SPAMMER BY " .. v1 .. " " .. v2 .. " "
			local v4 = " " .. v1 .. " " .. suffixText
			local v5 = 190 - (#v3 + #v4)
			if v5 < 5 then v5 = 5 end
			sendChat(v3 .. string.rep("_", v5) .. v4)
		end)
	end

	local function buildPatternList(v1)
		local list = {
			"TMX MEH HALWA 🍮",
			"TMX MEH MULI 🥕",
			"TMX MEH GAJAR 🥕",
			"TMX MEH TINDA 🍈",
			"TMX MEH KARELA 🥒",
			"TMX MEH PYAAZ 🧅",
			"TMX MEH GOBHI 🥦",
			"TMX MEH NIMBU 🍋",
			"TMX MEH AAG 🔥",
			"TMX MEH PAANI 💧",
			"TMX MEH BARAF ❄️",
			"TMX MEH DHUA 💨",
			"TMX MEH BADAL ☁️",
			"TMX MEH BAARISH 🌧️",
			"TMX MEH BIJLI ⚡",
			"TMX MEH SURAJ ☀️",
			"TMX MEH TARA ⭐",
			"TMX MEH CHAND 🌙",
			"TMX MEH AASMAN 🌌",
			"TMX MEH MITTI 🪨",
			"TMX MEH PATHAR 🪨",
			"TMX MEH KANTA 🌵",
			"TMX MEH PHOOL 🌸",
			"TMX MEH GHAAS 🌱",
			"TMX MEH JUNGLE 🌳",
			"TMX MEH PED 🌲",
			"TMX MEH LAKDI 🪵",
			"TMX MEH LOHA ⛓️",
			"TMX MEH SONA 🏆",
			"TMX MEH CHANDI 🥈",
			"TMX MEH HEERA 💎",
			"TMX MEH KATHI 🪑",
			"TMX MEH MEZ 🪑",
			"TMX MEH ALMARI 🗄️",
			"TMX MEH DABBA 📦",
			"TMX MEH THAILI 🛍️",
			"TMX MEH BOTAL 🍼",
			"TMX MEH GLASS 🥃",
			"TMX MEH THALI 🍽️",
			"TMX MEH KATORA 🥣",
			"TMX MEH CHAMMACH 🥄",
			"TMX MEH FIRE 🔥",
			"FYTER BNEGA?🤣",
			"BCHE " .. v1 .. " ON TOP👑",
			"TMX MEH ROCKET 🚀",
			"TMX MEH ELECTRICITY ⚡",
			"TMX MEH SURF 😆",
			"LEAVE MARDE 🤣",
			v1 .. " PAPA ON TOP BOL 🔥",
			"TMX MEH BOOK 📚",
			"PIL GYA ITNI JALDI 🤣",
			"ITNA LALLU FYTER🤧",
			"CVR BYE BACCHA👑",
			"TMX MEH HALWA 🍮",
			"TMX MEH KARELA 🥒",
			"TMX MEH MULI 🥕",
			"TMX MEH BATATA 🥔",
			"TMX MEH PYAAZ 🧅",
			"TMX MEH GOBHI 🥦",
			"TMX MEH TINDA 🍈",
			"TMX MEH GAJAR 🥕",
			"TMX MEH NIMBU 🍋",
			"TMX MEH MIRCHI 🌶️",
			"TMX MEH ADRAK 🥔",
			"TMX MEH LASUN 🧄",
			"TMX MEH DAHI 🥛",
			"TMX MEH LASSI 🥛",
			"TMX MEH KHEER 🥣",
			"TMX MEH BISCUIT 🍪",
			"TMX MEH CHAI ☕",
			"TMX MEH COFFEE ☕",
			"TMX MEH JUICE 🍹",
			"TMX MEH SAMOSA 🥟",
			"TMX MEH PAKORA 🍤",
			"TMX MEH CHUTNEY 🍯",
			"TMX MEH ACHAR 🥒",
			"TMX MEH PAPAD 🥞",
			"TMX MEH ROTI 🍞",
			"TMX MEH CHAWAL 🍚",
			"TMX MEH DAL 🥣",
			"TMX MEH PANEER 🧀",
			"TMX MEH PETROLEUM",
			"DFFN?😔",
			"TMX MEH HELICOPTER",
			"TMX MEH QUANTUM",
			"TMX MEH ENTROPY",
			"TMX MEH EVOLUTION",
			"TMX MEH DNA",
			"TMX MEH NEURON",
			"TMX MEH PHOTOSYNTHESIS",
			"TMX MEH BLACK HOLE",
			"TMX MEH RELATIVITY",
			"TMX MEH OXIDATION",
			"TMX MEH FUSION",
			"TMX MEH FISSION",
			"TMX MEH GENETICS",
			"TMX MEH MITOCHONDRIA",
			"TMX MEH CELL",
			"TMX MEH ATOM",
			"TMX MEH MOLECULE",
			"TMX MEH PROTON",
			"TMX MEH NEUTRON",
			"TMX MEH ELECTRON",
			"TMX MEH PHOTON",
			"TMX MEH WAVE FUNCTION",
			"TMX MEH BIG BANG",
			"TMX MEH DARK MATTER",
			"TMX MEH DARK ENERGY",
			"TMX MEH SUPERNOVA",
			"TMX MEH NEUTRON STAR",
			"TMX MEH QUASAR",
			"TMX MEH HYPERSONIC",
			"TMX MEH THERMODYNAMICS",
			"TMX MEH DOOR",
			"TMX MEH HONEY",
			"TMX MEH TOY",
			"TMX MEH AIR",
			"TMX MEH BAG",
			"TMX MEH AIR CONDITIONER",
			"TMX MEH REMOTE",
			"TMX MEH TABLE",
			"TMX MEH TV",
			"TMX MEH CAR",
			"TMX MEH TYRE",
			"TMX MEH SHOES",
			"TMX MEH WIFI",
			"TMX MEH CHASHMA",
			"TMX MEH EARPHONE",
			"TMX MEH DIO",
			"TMX MEH SUZUKI ACCESS 125",
			"TMX MEH PERFUME",
			"TMX MEH SCREEN",
			"TMX MEH PANIPURI",
			"TMX MEH PILLOW",
			"TMX MEH FAN",
			"TMX MEH BAR",
			"TMX MEH HOSTEL",
			"BHAG JA BACHE",
			"TMX MEH DINO",
			"TMX MEH MAJDOOR",
			"TMX MEH SCRIPT",
			"TMX MEH TREE🌴",
			"TMX MEH CLIP",
			"TMX ALLU",
		}

		local onTop = v1 .. " ON TOP👑"
		local useSp = "USE " .. v1 .. " SPAMMER👑"

		list[145] = "TMX MEH GOAT"
		list[146] = "TMX MEH BLAZE"
		list[147] = "TMX MEH SALT"
		list[148] = "TMX MEH ROD"
		list[149] = "TMX MEH UNIVERSE"
		list[150] = "TMX MEH SOFA"
		list[151] = "TMX MEH KEYBOARD"
		list[152] = "TMX MEH SNIPER"
		list[153] = onTop
		list[154] = "TMX MEH CHUHA 🐀"
		list[155] = "TMX MEH BILLI 🐈"
		list[156] = "TMX MEH KUTTA 🐕"
		list[157] = "TMX MEH GADHA 🫏"
		list[158] = "TMX MEH SUAR 🐖"
		list[159] = "TMX MEH MENDAK 🐸"
		list[160] = "TMX MEH SAANP 🐍"
		list[161] = "TMX MEH CHIPKALI 🦎"
		list[162] = "TMX MEH MACHAR 🦟"
		list[163] = "TMX MEH MAKKHI 🪰"
		list[164] = "TMX MEH COCKROACH 🪳"
		list[165] = "TMX MEH BANDAR 🐒"
		list[166] = "TMX MEH BHALU 🐻"
		list[167] = "TMX MEH SHER 🦁"
		list[168] = "TMX MEH HATHI 🐘"
		list[169] = "TMX MEH OONT 🐪"
		list[170] = "TMX MEH BAKRI 🐐"
		list[171] = "TMX MEH MURGA 🐓"
		list[172] = "TMX MEH BATTAKH 🦆"
		list[173] = "TMX MEH TOTA 🦜"
		list[174] = "TMX MEH MONITOR"
		list[175] = "TMX MEH TABLE"
		list[176] = "TMX MEH GALAXLY"
		list[177] = "TMX MEH MUSHROOM"
		list[178] = "TMX MEH STONE"
		list[179] = "TMX MEH BOT"
		list[180] = "TMX MEH TAB"
		list[181] = "TMX MEH CYLINDER"
		list[182] = "TMX MEH KING"
		list[183] = "TMX MEH VOID"
		list[184] = "TMX MEH REAPER"
		list[185] = "TMX MEH GOD"
		list[186] = "TMX MEH MASTER"
		list[187] = "TMX MEH SCREEN 👻"
		list[188] = "TMX MEH PANIPURI 👾"
		list[189] = "TMX MEH BEAST"
		list[190] = "TMX MEH LEGEND"
		list[191] = "TMX MEH GHOST"
		list[192] = "TMX MEH NINJA"
		list[193] = "TMX MEH STAR"
		list[194] = "TMX MEH MOON"
		list[195] = "TMX MEH NEON"
		list[196] = "TMX MEH OMEGA"
		list[197] = "TMX MEH STICK"
		list[198] = "TMX MEH PAPER"
		list[199] = "TMX MEH STYLE"
		list[200] = "TMX MEH ALPHA"
		list[201] = "TMX MEH FISH"
		list[202] = "TMX MEH VENOM"
		list[203] = "TMX MEH CHAOS"
		list[204] = "TMX MEH BUILDING"
		list[205] = useSp
		list[206] = "TMX MEH JHADOO 🧹"
		list[207] = "TMX MEH POCHA 🧼"
		list[208] = "TMX MEH SABUN 🧼"
		list[209] = "TMX MEH BUCKET 🪣"
		list[210] = "TMX MEH LIGHT 💡"
		list[211] = "TMX MEH FAN 🌀"
		list[212] = "TMX MEH AC ❄️"
		list[213] = "TMX MEH HEATER 🔥"
		list[214] = "TMX MEH SWITCH 🔘"
		list[215] = "TMX MEH WIRE 🔌"
		list[216] = "TMX MEH BATTERY 🔋"
		list[217] = "TMX MEH REMOTE 📺"
		list[218] = "TMX MEH PHONE 📱"
		list[219] = "TMX MEH LAPTOP 💻"
		list[220] = "TMX MEH MOUSE 🖱️"
		list[221] = "TMX MEH KEYBOARD ⌨️"
		list[222] = "TMX MEH MIC 🎙️"
		list[223] = "TMX MEH SPEAKER 📢"
		list[224] = "TMX MEH CAMERA 📷"
		list[225] = "TMX MEH LENS 🔭"
		list[226] = "TMX MEH PAPER 📄"
		list[227] = "TMX MEH PEN 🖊️"
		list[228] = "TMX MEH PENCIL ✏️"
		list[229] = "TMX MEH ERASER 🧼"
		list[230] = "TMX MEH SCALE 📏"
		list[231] = "TMX MEH COMPASS 🧭"
		list[232] = "TMX MEH BAG 🎒"
		list[233] = "TMX MEH BOTTLE 🍼"
		list[234] = "TMX MEH SPOON 🥄"
		list[235] = "TMX MEH PLATE 🍽️"
		list[236] = "TMX MEH GLASS 🥃"
		list[237] = "TMX MEH JUG 🏺"
		list[238] = "TMX MEH TABLE 🪑"
		list[239] = "TMX MEH CHAIR 🪑"
		list[240] = "TMX MEH BED 🛏️"
		list[241] = "TMX MEH PILLOW ☁️"
		list[242] = "TMX MEH BLANKET 🛌"
		list[243] = "TMX MEH CURTAIN 🎞️"
		list[244] = "TMX MEH WINDOW 🪟"
		list[245] = "TMX MEH DOOR 🚪"
		list[246] = "TMX MEH WALL 🧱"
		list[247] = "TMX MEH FLOOR 🧱"
		list[248] = "TMX MEH ROOF 🏠"
		list[249] = "TMX MEH GATE ⛩️"
		list[250] = "TMX MEH ROAD 🛣️"
		list[251] = "TMX MEH STREET 🏘️"
		list[252] = "TMX MEH GALI 🏙️"
		list[253] = "TMX MEH CHOWK ⛲"
		list[254] = "TMX MEH PARK 🌳"
		list[255] = "TMX MEH TREE 🌴"
		list[256] = "TMX MEH FLOWER 🌸"
		list[257] = "TMX MEH GRASS 🌱"
		list[258] = "TMX MEH CLOUD ☁️"
		list[259] = "TMX MEH RAIN 🌧️"
		list[260] = "TMX MEH SUN ☀️"
		list[261] = "TMX MEH STAR ⭐"
		list[262] = "TMX MEH SKY 🌌"
		list[263] = "TMX MEH EARTH 🌍"
		list[264] = "TMX MEH MARS 🔴"
		list[265] = "TMX MEH JUPITER 🪐"
		list[266] = "TMX MEH BICYCLE 🚲"
		list[267] = "TMX MEH BIKE 🏍️"
		list[268] = "TMX MEH CAR 🚗"
		list[269] = "TMX MEH BUS 🚌"
		list[270] = "TMX MEH TRUCK 🚚"
		list[271] = "TMX MEH PLANE ✈️"
		list[272] = "TMX MEH SHIP 🚢"
		list[273] = "TMX MEH BOAT 🚤"
		list[274] = "TMX MEH CYCLE 🚲"
		list[275] = "TMX MEH RICKSHAW 🛺"
		list[276] = "TMX MEH AUTO 🛺"
		list[277] = "TMX MEH TAXI 🚕"
		list[278] = "TMX MEH HELMET 🪖"
		list[279] = "TMX MEH ENGINE ⚙️"
		list[280] = "TMX MEH WHEEL 🎡"
		list[281] = "TMX MEH HORN 📢"
		list[282] = "TMX MEH BRAKE 🛑"
		list[283] = "TMX MEH CLUTCH ⚙️"
		list[284] = "TMX MEH GEAR ⚙️"
		list[285] = "TMX MEH FUEL ⛽"
		list[286] = "TMX MEH PETROL ⛽"
		list[287] = "TMX MEH DIESEL ⛽"
		list[288] = "TMX MEH OIL 🛢️"
		list[289] = "TMX MEH AIR 💨"
		list[290] = "TMX MEH DUST 💨"
		list[291] = "TMX MEH SMOKE 🚬"
		list[292] = "TMX MEH FIRE 🔥"
		list[293] = "TMX MEH WATER 💧"
		list[294] = "TMX MEH ICE ❄️"
		list[295] = "TMX MEH STEAM 💨"
		list[296] = "TMX MEH GAS 💨"
		list[297] = "TMX MEH MUD 💩"
		list[298] = "TMX MEH STONE 🪨"
		list[299] = "TMX MEH SAND 🏖️"
		list[300] = "TMX MEH GOLD 🏆"
		list[301] = "TMX MEH SILVER 🥈"
		list[302] = "TMX MEH IRON ⛓️"
		list[303] = "TMX MEH PLASTIC 🧴"
		list[304] = "TMX MEH GLASS 🥛"
		list[305] = "TMX MEH WOOD 🪵"
		list[306] = "TMX MEH COAL ⬛"
		list[307] = "TMX MEH DIAMOND 💎"
		list[308] = "TMX MEH PEARL ⚪"
		list[309] = "TMX MEH RUBY 🔴"
		list[310] = "TMX MEH EMERALD 🟢"
		list[311] = "TMX MEH SAPPHIRE 🔵"
		list[312] = "TMX MEH CRYSTAL 🔮"
		list[313] = "TMX MEH MAGNET 🧲"
		list[314] = "TMX MEH MIRROR 🪞"
		list[315] = "TMX MEH LENS 🔭"
		list[316] = "TMX MEH PRISM 🌈"
		list[317] = "TMX MEH SHADOW 👤"
		list[318] = "TMX MEH ECHO 📢"
		list[319] = "TMX MEH SOUND 🎵"
		list[320] = "TMX MEH WAVE 🌊"
		list[321] = "TMX MEH PULSE 💓"

		return list
	end

	-- Global Name Input
	do
		Tab:Section({ Title = "Zero Mercy Config" })
		Tab:Input({
			Title = "Enter Your Name",
			Desc = "Custom tag name (blank uses DisplayName).",
			Placeholder = "Enter your name...",
			Value = customName or "",
			Callback = function(v)
				customName = (v and v ~= "") and v or nil
				_G.CustomName = customName
			end
		})
	end

	-- 3 Target Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer V1" })
		local S3 = {
			on = false,
			t1 = "",
			t2 = "",
			t3 = "",
			delay = 1.5,
			style = "@",
			announced = false,
		}
		local pool3 = {
			"TMX MEH STAR ⭐",
			"TMX MEH ICE ❄️",
			"TMX MEH AC ❄️",
			"TMX MEH AIR 💨",
			"TMX MEH WIRE 🔌",
			"TMX MEH MEZ 🪑",
			"TMX MEH TREE 🌲",
			"TMX MEH HATHI 🐘",
			"TMX MEH BAG 🎒",
			"TMX MEH GOLD 🏆",
			"TMX MEH JUG 🏺",
			"TMX MEH TABLE 🪑",
			"TMX MEH DHUA 💨",
		}
		local function format3(a1, a2, a3, a4, a5)
			local v1 = getTagName()
			local v2 = "SCRIPT BY " .. v1 .. " " .. randEmoji() .. " > "
			local v3 = "---- [ " .. a1 .. " ] ---→ " .. a4
			local v4 = "---- [ " .. a2 .. " ] ---→ " .. a4
			local v5 = "---- [ " .. a3 .. " ] ---→ " .. a4
			local v6 = 195 - (#v2 + #v3 + #v4 + #v5 + 8)
			if v6 < 8 then v6 = 8 end
			local v7 = math.floor(v6 / 4)
			if v7 < 2 then v7 = 2 end
			local str = ""
			if #a5 > 0 then
				while #str + #a5 <= v7 do
					str = str .. a5
				end
			end
			local v8 = v2 .. "\n" .. str .. "\n" .. v3 .. "\n" .. str .. "\n" .. v4 .. "\n" .. str .. "\n" .. v5 .. "\n" .. str
			if #v8 > 195 then
				v8 = string.sub(v8, 1, 195)
			end
			return v8
		end

		Tab:Input({ Title = "Target 1", Placeholder = "Name...", Callback = function(v) S3.t1 = v or "" end })
		Tab:Input({ Title = "Target 2", Placeholder = "Name...", Callback = function(v) S3.t2 = v or "" end })
		Tab:Input({ Title = "Target 3", Placeholder = "Name...", Callback = function(v) S3.t3 = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "1.5", Value = "1.5", Callback = function(v) S3.delay = tonumber(v) or 1.5 end })
		Tab:Input({ Title = "Line Style", Placeholder = "@", Value = "@", Callback = function(v) S3.style = (v and v ~= "") and v or "@" end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer",
			Desc = "Starts/stops Zero Mercy spam V1.",
			Value = false,
			Callback = function(state)
				S3.on = state
				if not state then return end
				if not S3.announced then
					S3.announced = true
					playAlertSound()
					sendLoadingBanner("ZERO MERCY SPAM V1 LOADING....")
				end
				task.spawn(function()
					while S3.on and (Running == nil or Running) do
						local p1 = S3.t1 ~= "" and S3.t1 or "PLAYER1"
						local p2 = S3.t2 ~= "" and S3.t2 or "PLAYER2"
						local p3 = S3.t3 ~= "" and S3.t3 or "PLAYER3"
						local line = pool3[math.random(1, #pool3)]
						sendChat(format3(p1, p2, p3, line, S3.style))
						task.wait(S3.delay)
					end
					S3.on = false
				end)
			end
		})
		Track({ Disconnect = function() S3.on = false end })
	end

	-- 2 Target Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer V2" })
		local S2 = {
			on = false,
			t1 = "",
			t2 = "",
			delay = 1.5,
			style = "@",
			announced = false,
		}
		local pool2 = buildPatternList(getTagName())
		local function format2(a1, a2, a3, a4, a5)
			local v1 = getTagName()
			local v2 = "SCRIPT BY " .. v1 .. " " .. randEmoji() .. " > "
			local v3 = "---- [ " .. a1 .. " ] ---→ " .. a3
			local v4 = "---- [ " .. a2 .. " ] ---→ " .. a4
			local v5 = 190 - (#v2 + #v3 + #v4 + 4)
			if v5 < 0 then v5 = 0 end
			local v6 = math.floor(v5 / 2)
			local str = ""
			if #a5 > 0 and v6 > 0 then
				while #str + #a5 <= v6 do
					str = str .. a5
				end
			end
			local v7 = v2 .. "\n" .. str .. "\n" .. v3 .. "\n" .. str .. "\n" .. v4
			if #v7 > 190 then
				v7 = string.sub(v7, 1, 190)
			end
			return v7
		end

		Tab:Input({ Title = "Target 1", Placeholder = "Name...", Callback = function(v) S2.t1 = v or "" end })
		Tab:Input({ Title = "Target 2", Placeholder = "Name...", Callback = function(v) S2.t2 = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "1.5", Value = "1.5", Callback = function(v) S2.delay = tonumber(v) or 1.5 end })
		Tab:Input({ Title = "Line Style", Placeholder = "@", Value = "@", Callback = function(v) S2.style = (v and v ~= "") and v or "@" end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer V2",
			Desc = "Starts/stops Zero Mercy 2 Target spam.",
			Value = false,
			Callback = function(state)
				S2.on = state
				if not state then return end
				if not S2.announced then
					S2.announced = true
					pool2 = buildPatternList(getTagName())
					playAlertSound()
					sendLoadingBanner("ZERO MERCY SPAM LOADING....")
				end
				task.spawn(function()
					while S2.on and (Running == nil or Running) do
						local p1 = S2.t1 ~= "" and S2.t1 or "PLAYER1"
						local p2 = S2.t2 ~= "" and S2.t2 or "PLAYER2"
						local item = pool2[math.random(1, #pool2)]
						sendChat(format2(p1, p2, item, item, S2.style))
						task.wait(S2.delay)
					end
					S2.on = false
				end)
			end
		})
		Track({ Disconnect = function() S2.on = false end })
	end

	-- New Pattern-1 Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV1" })
		local P1 = {
			on = false,
			target = "",
			delay = 2,
			style = "_",
			announced = false,
		}

		Tab:Input({ Title = "Target Name", Placeholder = "Enter Name...", Callback = function(v) P1.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "2", Value = "2", Callback = function(v) P1.delay = tonumber(v) or 2 end })
		Tab:Input({ Title = "Line Style", Placeholder = "_ @ # + ~", Value = "_", Callback = function(v) P1.style = (v and v ~= "") and v or "_" end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer UV1",
			Desc = "Starts/stops Zero Mercy spam UV1.",
			Value = false,
			Callback = function(state)
				P1.on = state
				if not state then return end
				if P1.target == "" then
					if Notify then Notify("Zero Mercy", "Enter a target name first", "info", 3) end
					P1.on = false
					return
				end
				if not P1.announced then
					P1.announced = true
					playAlertSound()
					task.spawn(function()
						local v1 = getTagName()
						local v2 = randEmoji()
						local v3 = string.rep("_", 153)
						sendChat("SPAMMER BY " .. v1 .. " " .. v2 .. " " .. v3 .. " " .. v1 .. " SPAM LOADING....")
					end)
				end
				task.spawn(function()
					while P1.on and (Running == nil or Running) do
						local v1 = getTagName()
						local list = buildPatternList(v1)
						for _, item in pairs(list) do
							if not P1.on or (Running ~= nil and not Running) then break end
							local header = "SCRIPT BY " .. v1 .. " " .. randEmoji()
							local body = "[ " .. P1.target .. " ] " .. item
							local rem = 190 - (#header + #body + 4)
							if rem < 0 then rem = 0 end
							local half = math.floor(rem / 2)
							local pad = ""
							while #pad + #P1.style <= half do
								pad = pad .. P1.style
							end
							sendChat(header .. "\n" .. pad .. "\n" .. body .. "\n" .. pad)
							task.wait(P1.delay)
						end
					end
					P1.on = false
				end)
			end
		})
		Track({ Disconnect = function() P1.on = false end })
	end

	-- New Pattern-2 Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV2" })
		local P2 = {
			on = false,
			target = "",
			delay = 0.9,
			announced = false,
		}
		local dividerPattern = "___________@@@@@@@@@@@@@@@@@@@@@@@@@@@@@_________@@@@@@@@@@@@@@@@@@@@@@@________@@@@@@@@@@@@@@@@@@@@@@@@@@@@_______________________"

		Tab:Input({ Title = "Target Name", Placeholder = "Target name...", Callback = function(v) P2.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "0.9", Value = "0.9", Callback = function(v) P2.delay = tonumber(v) or 0.9 end })
		Tab:Toggle({
			Title = "Zero Mercy Spammer UV2",
			Desc = "Starts/stops Zero Mercy Spam UV2.",
			Value = false,
			Callback = function(state)
				P2.on = state
				if not state then return end
				if not P2.announced then
					P2.announced = true
					sendLoadingBanner("ZERO MERCY SPAM LOADING....")
				end
				task.spawn(function()
					while P2.on and (Running == nil or Running) do
						local v1 = getTagName()
						local list = buildPatternList(v1)
						for _, item in ipairs(list) do
							if not P2.on or (Running ~= nil and not Running) then break end
							local tgt = P2.target ~= "" and P2.target or "PLAYER"
							local header = "SCRIPT BY " .. v1 .. " " .. randEmoji()
							local line = "> " .. tgt .. " " .. item
							local len = 190 - (#header + #line + 2)
							if len < 0 then len = 0 end
							local mid = string.sub(dividerPattern, 1, len)
							sendChat(header .. "\n" .. mid .. "\n" .. line)
							task.wait(P2.delay)
						end
					end
					P2.on = false
				end)
			end
		})
		Track({ Disconnect = function() P2.on = false end })
	end

	-- 100+ ROAST Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV3" })
		local R100 = {
			on = false,
			target = "",
			delay = 2,
			style = "_",
			announced = false,
		}

		Tab:Input({ Title = "Target Name", Placeholder = "Enter Name...", Callback = function(v) R100.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "2", Value = "2", Callback = function(v) R100.delay = tonumber(v) or 2 end })
		Tab:Input({ Title = "Line Style", Placeholder = "_ @ # + ~", Value = "_", Callback = function(v) R100.style = (v and v ~= "") and v or "_" end })
		Tab:Toggle({
			Title = "ZM ROAST Spammer",
			Desc = "Starts/stops Zero Mercy 100+ ROAST spam.",
			Value = false,
			Callback = function(state)
				R100.on = state
				if not state then return end
				if R100.target == "" then
					if Notify then Notify("Zero Mercy", "Enter a target name first", "info", 3) end
					R100.on = false
					return
				end
				if not R100.announced then
					R100.announced = true
					playAlertSound()
					task.spawn(function()
						local v1 = getRawOrDisplayName()
						local v2 = randEmoji()
						local v3 = string.rep("_", 153)
						sendChat("SPAMMER BY " .. v1 .. " " .. v2 .. " " .. v3 .. " " .. v1 .. " SPAM LOADING....")
					end)
				end
				task.spawn(function()
					while R100.on and (Running == nil or Running) do
						local v1 = getRawOrDisplayName()
						local list = buildPatternList(v1)
						for _, item in pairs(list) do
							if not R100.on or (Running ~= nil and not Running) then break end
							local v5 = "SCRIPT BY " .. v1 .. " " .. randEmoji()
							local v6 = " [ " .. R100.target .. " ] " .. item
							local v7 = 195 - (#v5 + #v6 + 2)
							if v7 < 0 then v7 = 0 end
							local str = ""
							while #str + #R100.style <= v7 do
								str = str .. R100.style
							end
							sendChat(v5 .. "\n" .. str .. "\n" .. v6)
							task.wait(R100.delay)
						end
					end
					R100.on = false
				end)
			end
		})
		Track({ Disconnect = function() R100.on = false end })
	end

	-- MINI ROASTER Spammer
	do
		Tab:Section({ Title = "Zero Mercy Spammer UV4" })
		local MR = {
			on = false,
			target = "",
			delay = 2,
			announced = false,
		}

		Tab:Input({ Title = "Target Name", Placeholder = "Enter Name...", Callback = function(v) MR.target = v or "" end })
		Tab:Input({ Title = "Delay (sec)", Placeholder = "2", Value = "2", Callback = function(v) MR.delay = tonumber(v) or 2 end })
		Tab:Toggle({
			Title = "MINI ROASTER Spammer",
			Desc = "Starts/stops Zero Mercy MINI ROASTER spam.",
			Value = false,
			Callback = function(state)
				MR.on = state
				if not state then return end
				if MR.target == "" then
					if Notify then Notify("Zero Mercy", "Enter a target name first", "info", 3) end
					MR.on = false
					return
				end
				if not MR.announced then
					MR.announced = true
					playAlertSound()
					task.spawn(function()
						local v1 = getRawOrDisplayName()
						local v2 = string.rep("_", 153)
						sendChat("ROASTER BY " .. v1 .. " 👑 " .. v2 .. " " .. v1 .. "ZERO MERCY SPAM LOADING....")
					end)
				end
				task.spawn(function()
					while MR.on and (Running == nil or Running) do
						local v1 = getRawOrDisplayName()
						local list = buildPatternList(v1)
						local pick = list[math.random(1, #list)]
						sendChat(MR.target .. " " .. pick)
						task.wait(MR.delay)
					end
					MR.on = false
				end)
			end
		})
		Track({ Disconnect = function() MR.on = false end })
	end

-- ZEROXMERCYZ TAB (inside a function so the script stays under Lua's local limit)
;(function()
	local Tab = Window:Tab({ Title = "ZeroXMercyZ", Icon = "zap" })

	local Players = game:GetService("Players")
	local LocalPlayer = Players.LocalPlayer
	local env = (type(g) == "table" and g) or (getgenv and getgenv()) or _G

	local function sleep(sec)
		if type(fw) == "function" then
			fw(sec)
		else
			task.wait(sec)
		end
	end

	local function toast(title, text, icon, dur)
		if type(env.notify) == "function" then
			pcall(function() env.notify(title, text, dur or 3) end)
			return
		end
		if type(Notify) == "function" then
			pcall(function() Notify(title, text, icon or "info", dur or 3) end)
		end
	end

	local function resolvePlayer(query)
		if type(env.findplr) == "function" then
			local ok, res = pcall(env.findplr, query)
			if ok and res then return res end
		end
		if not query or tostring(query) == "" then return nil end
		local q = string.lower(tostring(query))
		for _, p in ipairs(Players:GetPlayers()) do
			if string.find(string.lower(p.Name), q, 1, true)
				or (p.DisplayName and string.find(string.lower(p.DisplayName), q, 1, true)) then
				return p
			end
		end
		return nil
	end

	local function waitForBus(timeout)
		local ws = env.Workspace or workspace
		local vehiclesFolder = ws and ws:FindFirstChild("Vehicles")
		if not vehiclesFolder then return nil end
		local ownerPlr = env.LocalPlayer or LocalPlayer
		local elapsed = 0
		while elapsed < (timeout or 5) do
			for _, v in ipairs(vehiclesFolder:GetChildren()) do
				if v:IsA("Model") and v.Name == "SchoolBus" then
					local ownerVal = v:FindFirstChild("owner")
					if ownerVal and ownerVal.Value == ownerPlr then
						return v
					end
				end
			end
			sleep(0.2)
			elapsed = elapsed + 0.2
		end
		return nil
	end

	local function ensureSchoolBus()
		local vehicle = type(env.get_vehicle) == "function" and env.get_vehicle() or nil
		if not vehicle or vehicle.Name ~= "SchoolBus" then
			if type(env.spawn_any_vehicle) == "function" then
				pcall(env.spawn_any_vehicle, "SchoolBus")
			end
			sleep(0.5)
			vehicle = waitForBus(5)
		end
		return (vehicle and vehicle.Name == "SchoolBus") and vehicle or nil
	end

	local selectedTarget = nil

	local function runBusAction(inputVal, fnName, actionLabel, successFmt)
		local query = (inputVal and tostring(inputVal) ~= "") and tostring(inputVal) or selectedTarget
		local target = resolvePlayer(query)
		if not target then
			toast("Error", "Target not found.", "circle-alert", 5)
			return
		end
		if env.Not_Ever_Sitting then
			toast("Error", "Anti-Sit is enabled, turn it off first!", "circle-alert", 5)
			return
		end

		local bus = ensureSchoolBus()
		if not bus then
			toast("Error", "Failed to spawn/find SchoolBus.", "circle-alert", 3)
			return
		end

		local actionFn = env[fnName]
		if type(actionFn) ~= "function" then
			toast("Error", "Missing helper: " .. tostring(fnName), "circle-alert", 3)
			return
		end

		local ok, err = pcall(actionFn, target)
		if ok then
			toast("Success", string.format(successFmt, tostring(target.Name)), "check", 3)
		else
			toast("Error", actionLabel .. " failed: " .. tostring(err), "circle-alert", 4)
		end
	end

	do
		Tab:Section({ Title = "ZeroXMercyZ Target" })
		local function playerNames()
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then
					table.insert(list, p.Name)
				end
			end
			return list
		end

		local drop = Tab:Dropdown({
			Title = "Player",
			Values = playerNames(),
			Multi = false,
			AllowNone = true,
			Callback = function(o)
				local pick = type(o) == "table" and (o.Title or o[1]) or o
				selectedTarget = (pick and pick ~= "") and pick or nil
			end
		})

		local function refresh()
			task.defer(function()
				pcall(function() drop:Refresh(playerNames()) end)
			end)
		end

		Track(Players.PlayerAdded:Connect(refresh))
		Track(Players.PlayerRemoving:Connect(refresh))
	end

	do
		Tab:Section({ Title = "SchoolBus Actions (YS)" })

		Tab:Input({
			Title = "Bring Player (YS)",
			Placeholder = "user or display...",
			Callback = function(v)
				runBusAction(v, "vehicle_bring_player", "Bring Player", "Bringing player: %s")
			end
		})

		Tab:Input({
			Title = "Kill Player (YS)",
			Placeholder = "user or display...",
			Callback = function(v)
				runBusAction(v, "vehicle_kill_player", "Kill Player", "Killing player: %s")
			end
		})

		Tab:Input({
			Title = "Void Player (YS)",
			Placeholder = "user or display...",
			Callback = function(v)
				runBusAction(v, "vehicle_void_player", "Void Player", "Sending player to the Void | player: %s")
			end
		})

		Tab:Input({
			Title = "Skydive Player (YS)",
			Placeholder = "user or display...",
			Callback = function(v)
				runBusAction(v, "vehicle_skydive_player", "Skydive Player", "Skydiving player: %s")
			end
		})
	end
end)()

pcall(function()
	Config:Load()
end)
SyncOverlay()
Notify("Zero Mercy", "New Update loaded ✓", "check", 4)
print("Zero Mercy (New Update) loaded!")
--enjoy!
