-- If you're struggling with coding, feel free to use this source, and you can join my Discord to learn and improve your coding skills together with us 😚: discord.gg/gFC9eqRKA

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local localPlayer = Players.LocalPlayer
local PlayerGui = localPlayer:WaitForChild("PlayerGui", 10)
local playerCharacter = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local Camera = Workspace.CurrentCamera

localPlayer.CharacterAdded:Connect(function(c)
    playerCharacter = c
end)

local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/72msreal-pixel/WindUI/refs/heads/main/Main.luau"))()
local Modules = loadstring(game:HttpGet("https://raw.githubusercontent.com/72msreal-pixel/WindUI/refs/heads/main/Modules.luau"))()
local LangController = Modules:Install(WindUI)

WindUI.Creator.AddIcons("NaN", {
    Discord = "rbxassetid://76958837964147",
    Robux = "rbxassetid://92207254124270",
    Youtube = "rbxassetid://117641022373030",
    Tiktok = "rbxassetid://81692384839738",
})

if getgenv().MyESPFramwork then
    getgenv().MyESPFramwork:RemoveAllEsp()
end

ESP = {
    Objects = {},
    Order = {},
    Cursor = 1,
    TracerOrigin = "Bottom",
    Connections = {},
    Config = {
        MaxDistance = 500,
        UpdateInterval = 0.12,
    },
    Cache = {
        ViewSize = Camera.ViewportSize,
        LocalPos = Vector3.zero,
    },
    Gui = {},
    Kinds = {
        {Setting = "UseText", Key = "TextBill", Prop = "Enabled"},
        {Setting = "UseBox", Key = "Box", Prop = "Enabled"},
        {Setting = "UseTracer", Key = "Tracer", Prop = "Visible"},
    },
    Defaults = {
        ShowName = true,
        UseHighlight = false,
        UseText = false,
        UseBox = false,
        UseTracer = false,
        ShowHP = false,
        ShowDistance = false,
        FillTransparency = 0.5,
        Color = Color3.new(1, 1, 1),
    },
}
getgenv().MyESPFramwork = ESP

for Key, Class in next, {Folder = "Folder", TracerGui = "ScreenGui"} do
    local Gui = CoreGui:FindFirstChild("MyHybridESP_" .. Key) or Instance.new(Class)
    Gui.Name = "MyHybridESP_" .. Key
    Gui.Parent = CoreGui
    Gui:ClearAllChildren()
    ESP.Gui[Key] = Gui
end
ESP.Gui.TracerGui.IgnoreGuiInset = true

function ESP.New(Class, Props, Parent)
    local Object = Instance.new(Class)
    for Key, Value in next, Props do
        Object[Key] = Value
    end
    Object.Parent = Parent
    return Object
end

function ESP:SetProp(obj, key, value)
    if obj and obj[key] ~= value then
        obj[key] = value
    end
end

function ESP:IsSelf(obj)
    if obj == localPlayer or (playerCharacter and obj == playerCharacter) then return true end
    return playerCharacter ~= nil and typeof(obj) == "Instance" and obj:IsDescendantOf(playerCharacter)
end

function ESP:GetLocalPosition()
    local Root = self.Cache.LocalRoot

    if not (Root and playerCharacter and Root.Parent == playerCharacter) then
        Root = playerCharacter and (playerCharacter:FindFirstChild("HumanoidRootPart") or playerCharacter:FindFirstChild("Head"))
        self.Cache.LocalRoot = Root
    end

    return Root and Root.Position or Camera.CFrame.Position
end

function ESP:GetTracerPos()
    local Size, Origin = self.Cache.ViewSize, self.TracerOrigin

    if Origin == "Mouse" then
        return UserInputService:GetMouseLocation()
    end

    return Vector2.new(Size.X * 0.5, Origin == "Center" and Size.Y * 0.5 or Origin == "Top" and 0 or Size.Y)
end

function ESP:BuildChams(d)
    local Draw, Target, Humanoid = d.Drawings, d.Cache.Adornee, d.Cache.Humanoid

    for _, Cham in ipairs(Draw.Chams or {}) do
        Cham:Destroy()
    end

    local Pool = Target:IsA("BasePart") and {Target} or Humanoid and Target:GetChildren() or Target:GetDescendants()
    local List = {}

    for _, Part in ipairs(Pool) do
        if Part:IsA("BasePart") and Part.Name ~= "HumanoidRootPart" and Part.Transparency < 1 then
            List[#List + 1] = self.New("BoxHandleAdornment", {
                Adornee = Part,
                Size = Part.Size,
                AlwaysOnTop = true,
                ZIndex = 1,
                Visible = false,
            }, self.Gui.Folder)
        end
    end

    Draw.Chams = List
end

function ESP:AllocateDrawings(d)
    local S, C = d.Settings, d.Cache
    d.Drawings = d.Drawings or {}
    local Draw = d.Drawings

    if S.UseHighlight then
        local Signature = C.Humanoid and #C.Adornee:GetChildren() or 0

        if C.ChamTarget ~= C.Adornee or C.ChamSignature ~= Signature then
            C.ChamTarget, C.ChamSignature = C.Adornee, Signature
            self:BuildChams(d)
        end
    end

    if S.UseText and not Draw.TextBill then
        Draw.TextBill = self.New("BillboardGui", {
            AlwaysOnTop = true,
            Size = UDim2.new(0, 200, 0, 50),
            StudsOffset = Vector3.new(0, 4, 0),
            Enabled = false,
        }, self.Gui.Folder)

        Draw.TextLabel = self.New("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            TextStrokeTransparency = 0,
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 13,
            FontFace = Font.new("rbxassetid://12187361116", Enum.FontWeight.Bold),
        }, Draw.TextBill)
    end

    if S.UseBox and not Draw.Box then
        Draw.Box = self.New("BillboardGui", {
            AlwaysOnTop = true,
            Size = UDim2.new(4.5, 0, 6.5, 0),
            Enabled = false,
        }, self.Gui.Folder)

        Draw.BoxStroke = self.New("UIStroke", {Thickness = 1.5}, self.New("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
        }, Draw.Box))
    end

    if S.UseTracer and not Draw.Tracer then
        Draw.Tracer = self.New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BorderSizePixel = 0,
            Visible = false,
        }, self.Gui.TracerGui)
    end

    return Draw
end

function ESP:SetAllVisible(draw, value)
    if not draw then return end

    for _, Kind in ipairs(self.Kinds) do
        if draw[Kind.Key] then self:SetProp(draw[Kind.Key], Kind.Prop, value) end
    end
    for _, Cham in ipairs(draw.Chams or {}) do
        self:SetProp(Cham, "Visible", value)
    end
end

function ESP:Hide(d)
    if d.Visible then
        d.Visible = false
        self:SetAllVisible(d.Drawings, false)
    end
end

function ESP:BuildText(d, dist)
    local Parts, S, Humanoid = d.Cache.TextParts, d.Settings, d.Cache.Humanoid
    table.clear(Parts)

    if S.ShowName ~= false then Parts[#Parts + 1] = d.BaseName end
    if S.ShowHP and Humanoid then
        Parts[#Parts + 1] = string.format("[%d/%d]", math.floor(Humanoid.Health), math.floor(Humanoid.MaxHealth))
    end
    if S.ShowDistance then Parts[#Parts + 1] = string.format("[%dm]", math.floor(dist)) end

    return table.concat(Parts, " ")
end

function ESP:ClearTargetCache(d)
    d.Cache.Root = nil
    d.Cache.Adornee = nil
    d.Cache.Humanoid = nil
    return false
end

function ESP:GetFallbackPart(obj)
    if obj:IsA("BasePart") then return obj end
    return obj:FindFirstChild("HumanoidRootPart") or
           obj.PrimaryPart or
           obj:FindFirstChild("Head") or
           obj:FindFirstChild("UpperTorso") or
           obj:FindFirstChild("Torso") or
           obj:FindFirstChildWhichIsA("BasePart", true)
end

function ESP:RefreshTargetCache(d)
    local C, Object = d.Cache, d.Object

    if not (d.IsInstance and Object.Parent) then
        return self:ClearTargetCache(d)
    end

    local Target = d.IsPlayer and Object.Character or Object
    if not Target or self:IsSelf(Target) then
        return self:ClearTargetCache(d)
    end

    if Target:IsA("Model") then
        if not (C.Root and C.Root:IsDescendantOf(Target)) then
            C.Root = self:GetFallbackPart(Target)
        end
        if not (C.Humanoid and C.Humanoid:IsDescendantOf(Target)) then
            C.Humanoid = Target:FindFirstChildOfClass("Humanoid")
        end
    elseif Target:IsA("BasePart") then
        local Parent = Target.Parent
        C.Root = Target
        if not (C.Humanoid and C.Humanoid.Parent == Parent) then
            C.Humanoid = Parent and Parent:FindFirstChildOfClass("Humanoid")
        end
    else
        return self:ClearTargetCache(d)
    end

    C.Adornee = Target
    return C.Root ~= nil and not (C.Humanoid and C.Humanoid.Health <= 0)
end

function ESP:UpdateTracer(frame, fromPos, toPos, color)
    local Delta = toPos - fromPos

    frame.Size = UDim2.fromOffset(Delta.Magnitude, 1.5)
    frame.Position = UDim2.fromOffset((fromPos.X + toPos.X) * 0.5, (fromPos.Y + toPos.Y) * 0.5)
    frame.Rotation = math.deg(math.atan2(Delta.Y, Delta.X))
    self:SetProp(frame, "BackgroundColor3", color)
end

function ESP:Process(d)
    local S, C = d.Settings, d.Cache

    if not d.IsActive then
        self:Hide(d)
        return
    end

    if d.IsInstance and not d.Object.Parent then
        self:Huy(d.Id)
        return true
    end

    if not self:RefreshTargetCache(d) then
        self:Hide(d)
        return
    end

    local Root = C.Root
    local Distance = (self.Cache.LocalPos - Root.Position).Magnitude
    if Distance > self.Config.MaxDistance then
        self:Hide(d)
        return
    end

    local Draw = self:AllocateDrawings(d)
    local Color = S.Color
    d.Visible = true

    for _, Cham in ipairs(Draw.Chams or {}) do
        self:SetProp(Cham, "Visible", S.UseHighlight and true or false)
        self:SetProp(Cham, "Color3", Color)
        self:SetProp(Cham, "Transparency", S.FillTransparency)
    end

    for _, Kind in ipairs(self.Kinds) do
        local Inst = Draw[Kind.Key]

        if Inst then
            if Kind.Prop == "Enabled" then
                self:SetProp(Inst, "Adornee", Root)
                self:SetProp(Inst, "Enabled", S[Kind.Setting] and true or false)
            elseif not S[Kind.Setting] then
                self:SetProp(Inst, "Visible", false)
            end
        end
    end

    if S.UseText and Draw.TextLabel then
        self:SetProp(Draw.TextLabel, "Text", self:BuildText(d, Distance))
        self:SetProp(Draw.TextLabel, "TextColor3", Color)
    end
    if S.UseBox and Draw.BoxStroke then
        self:SetProp(Draw.BoxStroke, "Color", Color)
    end
end

function ESP:ApplyDefaults(settings)
    settings = settings or {}
    for key, value in next, self.Defaults do
        if settings[key] == nil then
            settings[key] = value
        end
    end
    return settings
end

function ESP:DangKy(id, obj, settings)
    if not obj or self:IsSelf(obj) then return end
    settings = self:ApplyDefaults(settings)

    local IsInstance = typeof(obj) == "Instance"
    local Info = {
        Object = obj,
        Settings = settings,
        IsInstance = IsInstance,
        IsPlayer = IsInstance and obj:IsA("Player"),
        BaseName = settings.CustomName or (IsInstance and obj.Name or tostring(obj)),
    }

    local Existing = self.Objects[id]
    if Existing then
        for Key, Value in next, Info do
            Existing[Key] = Value
        end
        return
    end

    Info.Id = id
    Info.IsActive = true
    Info.Cache = {TextParts = {}}
    Info.Slot = #self.Order + 1

    self.Order[Info.Slot] = Info
    self.Objects[id] = Info
end

function ESP:Huy(id)
    local d = self.Objects[id]
    if not d then return end

    local Draw = d.Drawings
    if Draw then
        for _, Kind in ipairs(self.Kinds) do
            if Draw[Kind.Key] then Draw[Kind.Key]:Destroy() end
        end
        for _, Cham in ipairs(Draw.Chams or {}) do
            Cham:Destroy()
        end
    end

    local Last = table.remove(self.Order)
    if Last ~= d then
        self.Order[d.Slot] = Last
        Last.Slot = d.Slot
    end

    self.Objects[id] = nil
end

function ESP:RemoveAllEsp()
    for id in next, self.Objects do
        self:Huy(id)
    end

    for Key, Connection in next, self.Connections do
        Connection:Disconnect()
        self.Connections[Key] = nil
    end
end

ESP.Connections.PlayerRemoving = Players.PlayerRemoving:Connect(function(p)
    for id, d in next, ESP.Objects do
        if d.Object == p then ESP:Huy(id) end
    end
end)

ESP.Connections.ViewSize = Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    ESP.Cache.ViewSize = Camera.ViewportSize
end)

ESP.Connections.Render = RunService.RenderStepped:Connect(function(dt)
    local Order = ESP.Order
    if #Order == 0 then return end

    ESP.Cache.LocalPos = ESP:GetLocalPosition()
    for _ = 1, math.min(#Order, math.ceil(#Order * dt / ESP.Config.UpdateInterval)) do
        if #Order == 0 then break end
        if ESP.Cursor > #Order then ESP.Cursor = 1 end

        if not ESP:Process(Order[ESP.Cursor]) then
            ESP.Cursor = ESP.Cursor + 1
        end
    end

    local Origin = ESP:GetTracerPos()
    for _, d in ipairs(Order) do
        local Tracer = d.Drawings and d.Drawings.Tracer

        if Tracer then
            local Root = d.Cache.Root
            local Pos, OnScreen

            if d.Visible and d.Settings.UseTracer and Root and Root.Parent then
                Pos, OnScreen = Camera:WorldToViewportPoint(Root.Position)
            end

            ESP:SetProp(Tracer, "Visible", OnScreen and true or false)
            if OnScreen then
                ESP:UpdateTracer(Tracer, Origin, Vector2.new(Pos.X, Pos.Y), d.Settings.Color)
            end
        end
    end
end)

local old = getgenv().NaNMain
if old then
    pcall(old.adToggle, false)
    pcall(old.bpUnload)
end

local Main = {
    conns = {},
    adOn = false, adCount = 4, adArc = 90, adThick = 0.05, adTilt = 12, adBob = 0.12, adSway = 0.1,
    adMaxLines = 6, adGlide = 4, adBank = 0.035, adDrift = 9, adStagger = 0.1, adLagEase = 12,
    adSpinRef = 3, adSpeed = 16, adSmooth = 10, adSpin = 0, adMove = Vector3.zero, adHist = {},
    adFlickRate = 0.07, adChaos = 0.3, adJitter = 0.04, adAlpha = 0.55, adNext = 0, adPanels = {},
    adColor = Color3.fromRGB(60, 175, 215),
    adRadius = { Min = 4.5, Max = 8 },
    adHeight = { Min = -0.5, Max = 3.5 },
    adWidth = { Min = 3, Max = 4.6 },
    adTall = { Min = 1.3, Max = 2.1 },
    adInterval = { Min = 2, Max = 5 },
    adTypeEvery = { Min = 0.15, Max = 0.6 },
    adSpring = { Min = 14, Max = 40 },
    adRatio = { Min = 0.45, Max = 0.7 },
    adFlicker = { Min = 0.3, Max = 0.85 },
    adDots = '<font color="#FF5F56">●</font> <font color="#FFBD2E">●</font> <font color="#27C93F">●</font>',
    adTitles = { "admin.lua", "console", "cmdbar", "output", "scheduler" },
    adTints = { [":"] = "#7CFFB2", ["-"] = "#6F8FA0", ["["] = "#FFD479", Default = "#C8F5FF" },
    adLines = {
        ":fly all", ":speed me 100", ":noclip me", ":tp me spawn", ":god all", "like and sub!!",
        "local cmd = args[1]:lower()", "for _, p in ipairs(Players:GetPlayers()) do",
        "  if p.Name:find(args[2]) then", "    Admin.Run(cmd, p)", "  end", "end",
        "-- admin level: 5", "-- loading modules...", "[OK] auth passed", "[WARN] rate limit",
        "[ADMIN] loaded", "while task.wait() do", "  workspace.Gravity = 196.2", "return true",
    },
    flOn = false, flAuto = false, flFollowing = false, flForce = 10000, flTime = 1.5, flSince = 0,
    flCC = setmetatable({}, { __mode = "k" }),
    camOn = false, camHeight = 1.5, camPart = "Head", camQuick = false, camSwitch = false,
    camScale = 1, camSmooth = 1, camFov = false, camRadius = 150,
    godOn = false, godConns = {}, godSel = { Undead = true }, godActive = {}, godHp = 100,
    toolAuto = false, toolList = {}, toolDrops = {}, toolDropConns = {}, toolClass = {},
    toolRoots = { PlayerGui, CoreGui },
    toolHint = { "hotbar", "inventory", "backpack", "toolbar", "tools" },
    toolBar = { "hotbar", "backpack", "toolbar", "inventory" },
    toolDropWords = { "drop", "throw", "discard", "toss", "thả", "vứt" },
    toolNotDrop = { "dropdown" },
    toolWords = {
        Equip = { "equip" },
        Refresh = { "refresh", "update", "render", "rebuild", "reload", "sync" },
    },
    hopOn = false, hopLast = 0, hopCheck = 0, hopInterval = 0.01, hopCooldown = 0.3, hopMargin = 0.5,
    hopMin = 2, hopMult = 1, hopParams = OverlapParams.new(),
    hopCache = setmetatable({}, { __mode = "k" }),
    srvId = "", srvMinutes = 30, srvJobs = {},
    mvNoclip = false, mvInfJump = false, mvSaved = {}, mvParts = {}, mvGlideConns = {},
    mvProps = {
        Walk = { Prop = "WalkSpeed", Value = 50, Wanted = false },
        Jump = { Prop = "JumpPower", Use = "UseJumpPower", Value = 100, Wanted = false },
    },
    mvGlide = {
        Swim = { State = Enum.HumanoidStateType.Swimming, Value = 35, Wanted = false },
        Fly = { Value = 50, Freeze = true, Tilt = true, Wanted = false },
    },
    mvSkip = {
        [Enum.HumanoidStateType.Dead] = true,
        [Enum.HumanoidStateType.None] = true,
    },
    gravOrig = Workspace.Gravity,
    tpNames = {}, tpPos = {}, tpCount = 0,
    freeOn = false, freeSpeed = 60, freeVel = Vector3.zero, freeDist = 10,
    fxSaved = {}, fxLevel = 1, fxToken = 0, fxAuto = false,
    fxTerrain = Workspace.Terrain,
    fxNames = { "Lite", "Medium", "High", "Extreme" },
    fxClasses = {
        Effect = { "ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles", "PointLight", "SpotLight", "SurfaceLight" },
        PostFx = { "BlurEffect", "SunRaysEffect", "BloomEffect", "DepthOfFieldEffect" },
        Clothes = { "Accessory", "Shirt", "Pants", "ShirtGraphic" },
        Decal = { "Decal", "Texture" },
    },
    bpOn = false, bpRespawning = false, bpTracks = {},
    bpStateAnim = {
        [Enum.HumanoidStateType.Freefall] = "fall",
        [Enum.HumanoidStateType.Jumping] = "jump",
        [Enum.HumanoidStateType.Climbing] = "climb",
        [Enum.HumanoidStateType.Seated] = "sit",
    },
    espContainers = {}, espConns = {}, espClass = {},
    espFormKeys = { UseHighlight = "Highlight", UseText = "Text", UseBox = "Box", UseTracer = "Tracer" },
    espTextKeys = { ShowName = "Name", ShowHP = "HP", ShowDistance = "Distance" },
    dcUrl = "https://raw.githubusercontent.com/72msreal-pixel/Link/refs/heads/main/Discord.lua",
    dcCustomBanner = "https://raw.githubusercontent.com/72msreal-pixel/Link/main/20261104_061437.jpg",
    dcDefBanner = "35981388401406a4b7dffd6f447a64c4",
    dcIcon = "rbxassetid://0", dcIconSize = 48,
    cfgName = "",
}

getgenv().NaNMain = Main
Main.toolClass.__index = Main.toolClass
Main.hopParams.MaxParts = 10
Main.espClass.__index = Main.espClass

function Main.new(class, props, parent)
    local o = Instance.new(class)
    for k, v in next, props do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

function Main.root(c)
    return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso"))
end

function Main.char()
    local c = localPlayer.Character
    return c, c and c:FindFirstChildOfClass("Humanoid"), Main.root(c)
end

function Main.alive(c)
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0
end

function Main.cam()
    return Workspace.CurrentCamera
end

function Main.clone(v)
    return (WindUI.cloneref or function(x) return x end)(v)
end

function Main.fresh(name)
    local o = CoreGui:FindFirstChild(name)
    if o then o:Destroy() end
end

function Main.listen(key, on, signal, fn)
    local c = Main.conns[key]
    if c then
        c:Disconnect()
        Main.conns[key] = nil
    end
    if on then Main.conns[key] = signal:Connect(fn) end
end

function Main.cut(t)
    for k, c in pairs(t) do
        c:Disconnect()
        t[k] = nil
    end
end

function Main.kill(t, keys)
    for _, k in ipairs(keys) do
        if t[k] then
            t[k]:Destroy()
            t[k] = nil
        end
    end
end

function Main.set(obj, props)
    for k, v in pairs(props) do
        if obj[k] ~= v then obj[k] = v end
    end
end

function Main.num(x)
    local n = tonumber(x)
    return n and n > 0 and n or nil
end

function Main.names(skip)
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer and p ~= skip then list[#list + 1] = p.Name end
    end
    table.sort(list)
    return list
end

function Main.notify(title, text, icon)
    WindUI:Notify({ Title = title, Content = tostring(text), Duration = 3, Icon = icon })
end

function Main.tween(obj, props, t)
    if obj then
        TweenService:Create(obj, TweenInfo.new(t or 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), props):Play()
    end
end

function Main.rand(r) return r.Min + (r.Max - r.Min) * math.random() end
function Main.noise(n) return (math.random() * 2 - 1) * n end
function Main.pick(list) return list[math.random(#list)] end
function Main.ease(dt, rate) return 1 - math.exp(-dt * rate) end

function Main.moveDir(hum, jump)
    local cam = Main.cam()
    local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
    local move = hum.MoveDirection
    local flat = Vector3.new(look.X, 0, look.Z)

    local dir = right * move:Dot(right) + look * (flat.Magnitude > 0 and move:Dot(flat.Unit) or 0)
    if dir.Magnitude > 1 then dir = dir.Unit end

    local up = ((UserInputService:IsKeyDown(Enum.KeyCode.Space) or jump) and 1 or 0)
        - (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
    return dir + Vector3.yAxis * up, flat
end

function Main.refreshPlayers(leaving)
    local names = Main.names(leaving)

    if Main.flName and not Players:FindFirstChild(Main.flName) then Main.flName = nil end
    if Main.flDrop then pcall(Main.flDrop.Refresh, Main.flDrop, names) end

    if Main.tpDrop then
        Main.tpDrop:Refresh(names)
        if Main.tpPlayer and not table.find(names, Main.tpPlayer) then
            Main.tpPlayer = nil
        elseif Main.tpPlayer then
            Main.tpDrop:Select(Main.tpPlayer)
        end
    end

    if Main.srvStatus then Main.srvStatus:SetDesc(Main.srvText()) end
end

Players.PlayerAdded:Connect(function() Main.refreshPlayers() end)
Players.PlayerRemoving:Connect(function(p) task.defer(Main.refreshPlayers, p) end)

localPlayer.CharacterAdded:Connect(function(c)
    Main.flOrigCF, Main.flSince = nil, tick()
    Main.freeStop()
    task.spawn(Main.toolOnChar, c)
    task.spawn(Main.glideRespawn, c)
    task.spawn(Main.bpBind, c)
end)
localPlayer.CharacterRemoving:Connect(function() Main.toolDropAll() end)

function Main.adLine()
    local t = Main.pick(Main.adLines)
    return ('<font color="%s">%s</font>'):format(Main.adTints[t:sub(1, 1)] or Main.adTints.Default, t)
end

function Main.adType(panel, now)
    table.insert(panel.Lines, Main.adLine())
    if #panel.Lines > Main.adMaxLines then table.remove(panel.Lines, 1) end

    local text = table.concat(panel.Lines, "\n")
    for _, l in ipairs(panel.Labels) do l.Text = text end
    panel.NextType = now + Main.rand(Main.adTypeEvery)
end

function Main.adPlace(panel, now)
    local slot = Main.adArc * 2 / Main.adCount
    local ang = math.rad(slot * (panel.Index - 0.5 + Main.noise(0.3)) - Main.adArc)
    local r = Main.rand(Main.adRadius)
    local pos = Vector3.new(math.sin(ang) * r, Main.rand(Main.adHeight), -math.cos(ang) * r)

    panel.Side = ang / math.rad(Main.adArc)
    panel.Target = CFrame.lookAt(pos, Vector3.new(0, pos.Y, 0)) * CFrame.Angles(0, 0, math.rad(Main.noise(Main.adTilt)))
    panel.Size = Vector3.new(Main.rand(Main.adWidth), Main.rand(Main.adTall), Main.adThick)
    panel.Next = now + Main.rand(Main.adInterval)
end

function Main.adLabel(props, parent)
    props.BackgroundTransparency, props.RichText, props.Font = 1, true, Enum.Font.Code
    props.TextXAlignment, props.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
    return Main.new("TextLabel", props, parent)
end

function Main.adMake(index)
    local now = os.clock()
    local part = Main.new("Part", {
        Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
        Material = Enum.Material.SmoothPlastic, Color = Main.adColor, Transparency = Main.adAlpha,
    }, Main.adFolder)
    local stiff = Main.rand(Main.adSpring)
    local panel = {
        Part = part, Index = index, Labels = {}, Lines = {},
        Phase = math.random() * math.pi * 2, Vel = 0, Lag = 0,
        Stiff = stiff, Damp = 2 * math.sqrt(stiff) * Main.rand(Main.adRatio),
    }

    Main.adPlace(panel, now)
    panel.Current, part.Size = panel.Target, panel.Size

    local title = Main.adDots .. "  " .. Main.pick(Main.adTitles)
    local edge = Main.adColor:Lerp(Color3.new(1, 1, 1), 0.6)

    for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
        local gui = Main.new("SurfaceGui", {
            Face = face, LightInfluence = 0,
            SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 80,
        }, part)
        local frame = Main.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true }, gui)

        Main.new("UIStroke", { Color = edge, Thickness = 2, Transparency = 0.15 }, frame)
        Main.new("Frame", {
            Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2),
            BackgroundColor3 = edge, BorderSizePixel = 0,
        }, frame)
        Main.adLabel({ Text = title, TextSize = 9, TextColor3 = edge, Position = UDim2.fromOffset(6, 3), Size = UDim2.new(1, -12, 0, 12) }, frame)
        table.insert(panel.Labels, Main.adLabel({
            TextSize = 10, TextColor3 = Color3.new(1, 1, 1),
            Position = UDim2.fromOffset(6, 19), Size = UDim2.new(1, -12, 1, -24),
        }, frame))
    end

    for _ = 1, Main.adMaxLines do Main.adType(panel, now) end
    table.insert(Main.adPanels, panel)
end

function Main.adSample(time)
    local h = Main.adHist
    for i = #h, 1, -1 do
        local a = h[i]
        if a.Time <= time or i == 1 then
            local b = h[i + 1] or a
            local span = b.Time - a.Time
            local t = span > 0 and math.clamp((time - a.Time) / span, 0, 1) or 0
            return a.Yaw + (b.Yaw - a.Yaw) * t, a.Pos:Lerp(b.Pos, t)
        end
    end
end

function Main.adStep(dt)
    local root = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    dt = math.min(dt, 1 / 30)
    local now, look = os.clock(), root.CFrame.LookVector
    local glitch = now >= Main.adNext
    if glitch then Main.adNext = now + Main.adFlickRate end

    local glide, ease = Main.ease(dt, Main.adGlide), Main.ease(dt, Main.adSmooth)
    local fade, drift = Main.ease(dt, Main.adLagEase), Main.ease(dt, Main.adDrift)

    local goal = math.atan2(-look.X, -look.Z)
    local last = Main.adYaw or goal
    Main.adYaw = last + (goal - last + math.pi) % (math.pi * 2) - math.pi

    local vel = root.AssemblyLinearVelocity / Main.adSpeed
    Main.adSpin += ((Main.adYaw - last) / dt - Main.adSpin) * ease
    Main.adMove = Main.adMove:Lerp(vel.Magnitude > 1 and vel.Unit or vel, ease)

    local h = Main.adHist
    table.insert(h, { Time = now, Yaw = Main.adYaw, Pos = root.Position })
    while h[2] and h[2].Time < now - Main.adStagger * Main.adCount - 0.5 do table.remove(h, 1) end

    local turn = math.clamp(Main.adSpin / Main.adSpinRef, -1, 1)
    local active = math.max(math.abs(turn), math.min(Main.adMove.Magnitude, 1))
    local facing = CFrame.Angles(0, Main.adYaw, 0)
    local spread = Main.adStagger * (#Main.adPanels - 1) * active
    local shake = glitch and Main.adJitter or 0

    for _, p in ipairs(Main.adPanels) do
        if now >= p.Next then Main.adPlace(p, now) end
        if now >= p.NextType then Main.adType(p, now) end

        local lead = math.clamp(-p.Side * turn + facing:VectorToWorldSpace(p.Target.Position.Unit):Dot(Main.adMove), -1, 1)
        p.Lag += ((1 - lead) / 2 * spread - p.Lag) * fade

        local yaw, pos = Main.adSample(now - p.Lag)
        p.Pos = p.Pos and p.Pos:Lerp(pos, drift) or pos
        p.Yaw = p.Yaw or yaw
        p.Vel += (p.Stiff * (yaw - p.Yaw) - p.Damp * p.Vel) * dt
        p.Yaw += p.Vel * dt

        p.Current = p.Current:Lerp(p.Target, glide)
        p.Part.Size = p.Part.Size:Lerp(p.Size, glide)
        p.Part.CFrame = CFrame.new(p.Pos) * CFrame.Angles(0, p.Yaw, 0) * p.Current
            * CFrame.new(
                Main.noise(shake) + math.sin(now * 0.9 + p.Phase * 2) * Main.adSway,
                Main.noise(shake) + math.sin(now * 1.5 + p.Phase) * Main.adBob,
                0
            )
            * CFrame.Angles(0, 0, -p.Vel * Main.adBank)

        if glitch then
            p.Part.Transparency = math.random() < Main.adChaos and Main.rand(Main.adFlicker) or Main.adAlpha
        end
    end
end

function Main.adToggle(on)
    if on == Main.adOn then return end
    Main.adOn = on

    Main.listen("Admin", false)
    Main.kill(Main, { "adFolder" })
    table.clear(Main.adPanels)
    table.clear(Main.adHist)
    Main.adYaw, Main.adSpin, Main.adMove = nil, 0, Vector3.zero

    if on then
        Main.adFolder = Main.new("Folder", { Name = "AdminPanelFX" }, Workspace)
        for i = 1, Main.adCount do Main.adMake(i) end
        Main.listen("Admin", true, RunService.Heartbeat, Main.adStep)
    end
end

function Main.adRebuild()
    if Main.adOn then
        Main.adToggle(false)
        Main.adToggle(true)
    end
end

function Main.flTgt()
    local p = Players:FindFirstChild(Main.flName or "")
    local c = p and p.Character
    return Main.alive(c) and Main.root(c) or nil
end

function Main.flStep()
    local c = localPlayer.Character
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if Main.flCC[p] == nil then Main.flCC[p] = p.CanCollide end
            p.CanCollide = false
        end
    end
end

function Main.flLoop()
    while true do
        RunService.Heartbeat:Wait()
        local c, h, r = Main.char()
        if r and h and h.Health > 0 then
            if tick() - Main.flSince < 0.3 then
                r.AssemblyLinearVelocity = Vector3.zero
            else
                local v = r.AssemblyLinearVelocity
                r.AssemblyLinearVelocity = v * Main.flForce + Vector3.new(Main.flForce / 2, 5, Main.flForce / 2)
                RunService.RenderStepped:Wait()
                r.AssemblyLinearVelocity = v
                RunService.Stepped:Wait()
                r.AssemblyLinearVelocity = v + Vector3.new(0, 0.1, 0)
            end
        end
    end
end

function Main.flReset()
    for p, v in pairs(Main.flCC) do
        if p.Parent then p.CanCollide = v end
        Main.flCC[p] = nil
    end
    local r = Main.root(localPlayer.Character)
    if r then
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
    end
end

function Main.flSync()
    if Main.flOn or Main.flFollowing then
        if not Main.flJob then
            Main.flSince = tick()
            Main.listen("FlingNoclip", true, RunService.Stepped, Main.flStep)
            Main.flJob = task.spawn(Main.flLoop)
        end
    elseif Main.flJob then
        task.cancel(Main.flJob)
        Main.flJob = nil
        Main.listen("FlingNoclip", false)
        Main.flReset()
    end
end

function Main.flEnd(back)
    if not Main.flFollowing then return end
    Main.flFollowing = false
    Main.listen("FlingFollow", false)
    Main.flSync()

    local r = Main.root(localPlayer.Character)
    if back and r and Main.flOrigCF then
        r.CFrame = Main.flOrigCF
        r.AssemblyLinearVelocity = Vector3.zero
        Main.flSince = tick()
    end
    Main.flOrigCF, Main.flUntil = nil, nil
end

function Main.flFollow(duration)
    if not (Main.flTgt() and Main.root(localPlayer.Character)) then return false end
    Main.flEnd(true)
    Main.flUntil = duration and tick() + duration
    Main.flFollowing = true

    Main.listen("FlingFollow", true, RunService.Heartbeat, function()
        local t = Main.flTgt()
        if not t or (Main.flUntil and tick() > Main.flUntil) then
            Main.flEnd(true)
            return
        end
        local r = Main.root(localPlayer.Character)
        if r then
            Main.flOrigCF = Main.flOrigCF or r.CFrame
            r.CFrame = t.CFrame
        end
    end)

    Main.flSync()
    return true
end

function Main.flWatch(on)
    Main.listen("FlingWatch", on, RunService.Heartbeat, function()
        if not Main.flFollowing then Main.flFollow(nil) end
    end)
end

function Main.camSubject()
    local cam = Main.cam()
    local s = cam and cam.CameraSubject
    if not s then return end
    if s:IsA("Humanoid") then
        local m = s.Parent
        return m, s.RootPart or (m and m:FindFirstChild("HumanoidRootPart"))
    elseif s:IsA("BasePart") then
        return s.Parent, s
    end
end

function Main.camAimPos(model)
    if not model then return end
    local p = model:FindFirstChild(Main.camPart) or model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
    return p and p.Position
end

function Main.camValid(root)
    if not (root and root.Parent and root:IsDescendantOf(Workspace)) then return false end
    local plr = Players:GetPlayerFromCharacter(root.Parent)
    return plr ~= nil and plr.Parent ~= nil and plr.Character == root.Parent and Main.alive(root.Parent)
end

function Main.camInFov(root, margin)
    if not Main.camFov then return true end
    local cam = Main.cam()
    if not cam then return false end

    local rel = (Main.camCF or cam.CFrame):PointToObjectSpace(root.Position)
    if rel.Z >= 0 then return false end

    local focal = cam.ViewportSize.Y / 2 / math.tan(math.rad(cam.FieldOfView) / 2)
    return Vector2.new(rel.X, rel.Y).Magnitude / -rel.Z * focal <= Main.camRadius * (margin or 1)
end

function Main.camTargets()
    local model, root = Main.camSubject()
    if not root then return {} end

    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local c = plr.Character
        if plr ~= localPlayer and c and c ~= model and Main.alive(c) then
            local r = c:FindFirstChild("HumanoidRootPart")
            if r and r:IsDescendantOf(Workspace) and Main.camInFov(r) then
                table.insert(list, { r = r, d = (r.Position - root.Position).Magnitude })
            end
        end
    end
    table.sort(list, function(a, b) return a.d < b.d end)
    return list
end

function Main.camNearest()
    local t = Main.camTargets()
    return t[1] and t[1].r
end

function Main.camNext()
    local list = Main.camTargets()
    if #list <= 1 then return list[1] and list[1].r end

    for i, t in ipairs(list) do
        if t.r == Main.camTarget then return list[(i % #list) + 1].r end
    end
    return list[1].r
end

function Main.camRelease()
    Main.camTarget, Main.camCF, Main.camSeen = nil, nil, nil
end

function Main.camUpdateQuick()
    if not Main.camBtn then return end
    local on = Main.camOn
    Main.camBtn.Text = on and "CAMLOCK: ON" or "CAMLOCK: OFF"
    Main.tween(Main.camBtn, { TextColor3 = on and Color3.fromRGB(255, 75, 75) or Color3.fromRGB(200, 200, 200) }, 0.3)
    Main.tween(Main.camStroke, { Color = on and Color3.fromRGB(255, 75, 75) or Color3.fromRGB(60, 60, 60) }, 0.3)
end

function Main.camResize()
    local s = Main.camScale
    local size = UDim2.new(0, 130 * s, 0, 45 * s)
    for _, p in ipairs({ { Main.camFrame, Main.camBtn }, { Main.camSFrame, Main.camSBtn } }) do
        if p[1] then
            Main.tween(p[1], { Size = size }, 0.2)
            if p[2] then p[2].TextSize = 14 * s end
        end
    end
end

function Main.camSetupFov()
    Main.fresh("CamlockFov")
    local gui = Main.new("ScreenGui", { Name = "CamlockFov", ResetOnSpawn = false, IgnoreGuiInset = true }, CoreGui)

    local circle = Main.new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, Main.camRadius * 2, 0, Main.camRadius * 2),
        BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, Visible = Main.camFov,
    }, gui)
    Main.new("UICorner", { CornerRadius = UDim.new(1, 0) }, circle)
    Main.new("UIStroke", { Thickness = 1, Color = Color3.fromRGB(0, 255, 100) }, circle)

    Main.camCircle = circle
end

function Main.camUpdateFov()
    if not Main.camCircle then return end
    Main.camCircle.Visible = Main.camFov
    Main.tween(Main.camCircle, { Size = UDim2.new(0, Main.camRadius * 2, 0, Main.camRadius * 2) }, 0.1)
end

function Main.camDrag(frame, button, onClick)
    local dragInput, dragging, startPos, dragStart, dist = nil, false, nil, nil, 0

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragInput, dragStart, startPos, dist = true, input, input.Position, frame.Position, 0
            Main.tween(frame, { Size = UDim2.new(0, 120 * Main.camScale, 0, 40 * Main.camScale) }, 0.1)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local d = input.Position - dragStart
            dist = d.Magnitude
            if dist > 5 then
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then
            dragging, dragInput = false, nil
            Main.tween(frame, { Size = UDim2.new(0, 130 * Main.camScale, 0, 45 * Main.camScale) }, 0.15)
            if dist < 10 and onClick then onClick() end
        end
    end)
end

function Main.camMakeBtn(gui, y, text)
    local s = Main.camScale
    local frame = Main.new("Frame", {
        Size = UDim2.new(0, 130 * s, 0, 45 * s), Position = UDim2.new(0.85, 0, y, 0),
        BackgroundColor3 = Color3.fromRGB(20, 20, 20), BorderSizePixel = 0, Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5),
    }, gui)
    Main.new("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
    local stroke = Main.new("UIStroke", { Thickness = 2, Color = Color3.fromRGB(60, 60, 60) }, frame)
    local btn = Main.new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
        TextSize = 14 * s, Text = text or "", TextColor3 = Color3.fromRGB(200, 200, 200),
    }, frame)
    return frame, btn, stroke
end

function Main.camSetupGui()
    Main.fresh("QuickCamlock")
    local gui = Main.new("ScreenGui", { Name = "QuickCamlock", ResetOnSpawn = false }, CoreGui)

    Main.camFrame, Main.camBtn, Main.camStroke = Main.camMakeBtn(gui, 0.45)
    Main.camFrame.Visible = Main.camQuick
    Main.camSFrame, Main.camSBtn, Main.camSStroke = Main.camMakeBtn(gui, 0.55, "Switch Target")
    Main.camSFrame.Visible = Main.camSwitch

    Main.camDrag(Main.camFrame, Main.camBtn, function() Main.camToggle(not Main.camOn) end)
    Main.camDrag(Main.camSFrame, Main.camSBtn, function()
        if not Main.camOn then return end
        Main.camTarget = Main.camNext()
        Main.tween(Main.camSBtn, { TextColor3 = Color3.fromRGB(255, 255, 255) }, 0.1)
        Main.tween(Main.camSStroke, { Color = Color3.fromRGB(255, 170, 0) }, 0.1)
        task.delay(0.2, function()
            Main.tween(Main.camSBtn, { TextColor3 = Color3.fromRGB(200, 200, 200) }, 0.2)
            Main.tween(Main.camSStroke, { Color = Color3.fromRGB(60, 60, 60) }, 0.2)
        end)
    end)

    Main.camUpdateQuick()
end

function Main.camToggle(on)
    Main.camOn = on
    Main.camUpdateQuick()

    RunService:UnbindFromRenderStep("Camlock_SyncRender")
    Main.camRelease()
    if not on then return end

    RunService:BindToRenderStep("Camlock_SyncRender", 250, function()
        local cam = Main.cam()
        if not cam then return end

        local _, root = Main.camSubject()
        if not root then
            Main.camRelease()
            return
        end

        local t, now = Main.camTarget, os.clock()
        local valid = Main.camValid(t)
        if valid and Main.camInFov(t, 1.15) then Main.camSeen = now end

        if not (valid and now - (Main.camSeen or 0) < 0.5) then
            t = Main.camNearest()
            if not t then
                Main.camRelease()
                return
            end
            Main.camTarget, Main.camSeen = t, now
        end

        local zoom = (cam.CFrame.Position - cam.Focus.Position).Magnitude
        local aim = Main.camAimPos(t.Parent) or t.Position
        local anchor = root.Position + Vector3.new(0, Main.camHeight, 0)
        local want = (aim - anchor).Unit
        local dir = (Main.camCF or cam.CFrame).LookVector:Lerp(want, Main.camSmooth).Unit
        local pos = anchor - dir * zoom

        Main.camCF = CFrame.lookAt(pos, pos + dir)
        cam.CFrame = Main.camCF
        cam.Focus = CFrame.new(anchor)
    end)
end

function Main.camShow(frame, on)
    if not frame then return end

    local pos = frame.Position
    local out = UDim2.new(1.3, 0, pos.Y.Scale, pos.Y.Offset)
    local a = on and 0 or 1

    if on then
        frame.Visible = true
        frame.Position = out
        frame.BackgroundTransparency = 1
    end

    Main.tween(frame, { Position = on and pos or out, BackgroundTransparency = a }, 0.35)
    for _, c in ipairs(frame:GetChildren()) do
        if c:IsA("TextButton") then Main.tween(c, { TextTransparency = a }, 0.35) end
        if c:IsA("UIStroke") then Main.tween(c, { Transparency = a }, 0.35) end
    end

    if not on then
        task.delay(0.35, function()
            frame.Visible = false
            frame.Position = pos
        end)
    end
end

Main.camSetupGui()
Main.camSetupFov()

Main.godModes = {
    Undead = function(h, on)
        h.RequiresNeck, h.BreakJointsOnDeath = not on, not on
        h:SetStateEnabled(Enum.HumanoidStateType.Dead, not on)
        if on then
            Main.godConn(h.StateChanged, function(_, s)
                if s == Enum.HumanoidStateType.Dead then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
            end)
        end
    end,
    ["Inf Health"] = function(h, on)
        if on then Main.godHp = h.MaxHealth end
        h.MaxHealth = on and math.huge or Main.godHp
        h.Health = h.MaxHealth
        if on then
            Main.godConn(h.HealthChanged, function()
                if h.Health < h.MaxHealth then h.Health = h.MaxHealth end
            end)
        end
    end,
}

function Main.godConn(sig, fn)
    table.insert(Main.godConns, sig:Connect(fn))
end

function Main.godRun(char, on)
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not h then return end
    if on then Main.godActive = table.clone(Main.godSel) end
    for n in pairs(Main.godActive) do Main.godModes[n](h, on) end
    if not on then table.clear(Main.godActive) end

    local ff = char:FindFirstChild("GodFF")
    if ff then ff:Destroy() end
    if on then
        Main.new("ForceField", { Name = "GodFF", Visible = false }, char)
    end
end

function Main.godSet(on)
    Main.cut(Main.godConns)
    Main.godRun(playerCharacter, false)
    Main.godOn = on
    if on then
        task.spawn(Main.godRun, playerCharacter, true)
        Main.godConn(localPlayer.CharacterAdded, function(c)
            c:WaitForChild("Humanoid", 5)
            Main.godRun(c, true)
        end)
    end
end

function Main.toolHas(text, list)
    text = text:lower()
    for _, w in ipairs(list) do
        if text:find(w, 1, true) then return true end
    end
    return false
end

function Main.toolIsDrop(text)
    return Main.toolHas(text, Main.toolDropWords) and not Main.toolHas(text, Main.toolNotDrop)
end

function Main.toolIsPress(input)
    local k = input.UserInputType
    return k == Enum.UserInputType.Touch or k == Enum.UserInputType.MouseButton1
end

function Main.toolOwn(parent)
    local c = localPlayer.Character
    return parent ~= nil and (parent:IsDescendantOf(localPlayer) or (c ~= nil and (parent == c or parent:IsDescendantOf(c))))
end

function Main.toolPack(wait)
    return localPlayer:FindFirstChildOfClass("Backpack") or (wait and localPlayer:WaitForChild("Backpack", 5)) or nil
end

function Main.toolCurrent()
    for _, t in ipairs(Main.toolList) do
        if t:Held() then return t end
    end
end

function Main.toolAny()
    for _, t in ipairs(Main.toolList) do
        if t.Tool and t.Tool.Parent then return true end
    end
    return false
end

function Main.toolDropAll()
    for _, t in ipairs(Main.toolList) do t:Drop() end
end

function Main.toolRestore()
    if not Main.toolAuto then return end
    for _, t in ipairs(Main.toolList) do
        if t.Owned then t:Give() end
    end
end

function Main.toolNew(def)
    def.Active = false
    def.Conns = {}
    table.insert(Main.toolList, def)
    return setmetatable(def, Main.toolClass)
end

function Main.toolEach(method, fn, ...)
    for _, root in ipairs(Main.toolRoots) do
        local ok, list = pcall(root[method], root, ...)
        for _, obj in ipairs(ok and list or {}) do
            local res = fn(obj)
            if res then return res end
        end
    end
end

function Main.toolWalk(fn)
    return Main.toolEach("GetDescendants", function(o)
        if o:IsA("GuiObject") then return fn(o) end
    end)
end

function Main.toolOverGui(pos)
    return Main.toolEach("GetGuiObjectsAtPosition", function(o)
        return o.Active or o:IsA("GuiButton")
    end, pos.X, pos.Y) == true
end

function Main.toolInBar(obj)
    local n = obj.Parent
    while n do
        if Main.toolHas(n.Name, Main.toolBar) then return true end
        n = n.Parent
    end
    return false
end

function Main.toolFind(name)
    local low = name:lower()
    return Main.toolWalk(function(o)
        if o.Visible and (o.Name:lower() == low
            or ((o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text:lower() == low))
            and Main.toolInBar(o) then
            return o
        end
    end)
end

function Main.toolDiscover()
    if Main.toolCtrl or not getgc then return end

    local n = 0
    for _, obj in ipairs(getgc(true)) do
        n += 1
        if n % 1500 == 0 then task.wait() end
        if type(obj) == "table" then
            local found = {}
            for k, v in pairs(obj) do
                if type(k) == "string" then
                    found.Hint = found.Hint or Main.toolHas(k, Main.toolHint)
                    if type(v) == "function" then
                        for role, words in pairs(Main.toolWords) do
                            if not found[role] and Main.toolHas(k, words) then found[role] = v end
                        end
                    end
                end
            end
            if found.Hint and found.Equip and found.Refresh then
                Main.toolCtrl = { Obj = obj, Refresh = found.Refresh }
                return
            end
        end
    end
end

function Main.toolScanDrops()
    for _, o in ipairs(ReplicatedStorage:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and Main.toolIsDrop(o.Name) then
            Main.toolDrops[o] = true
        end
    end
end

function Main.toolHookDrop()
    if Main.toolHooked or not next(Main.toolDrops) then return end
    if not (hookmetamethod and newcclosure and getnamecallmethod) then return end

    Main.toolHooked = true
    local env = getgenv()
    env.NaNTools = Main
    if env.NaNHooked then return end
    env.NaNHooked = true

    local oldNc
    oldNc = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local cur = env.NaNTools
        if cur and cur.toolDrops[self] then
            local m = getnamecallmethod()
            local t = (m == "FireServer" or m == "InvokeServer") and cur.toolCurrent()
            if t then
                t:DropLater(0)
                return
            end
        end
        return oldNc(self, ...)
    end))
end

function Main.toolSetup()
    if Main.toolReady then return end
    for _, step in ipairs({ Main.toolDiscover, Main.toolScanDrops, Main.toolHookDrop }) do
        pcall(step)
    end
    Main.toolReady = true
end

function Main.toolOnDropInput(input)
    local t = Main.toolIsPress(input) and Main.toolCurrent()
    if t then t:DropLater(0.1) end
end

function Main.toolBindDrop(on)
    for o, c in pairs(Main.toolDropConns) do
        if not (on and o.Parent) then
            c:Disconnect()
            Main.toolDropConns[o] = nil
        end
    end
    if not on or next(Main.toolDropConns) then return end

    Main.toolWalk(function(o)
        if o:IsA("GuiButton") and o.Visible
            and (Main.toolIsDrop(o.Name) or (o:IsA("TextButton") and Main.toolIsDrop(o.Text))) then
            Main.toolDropConns[o] = o.InputBegan:Connect(Main.toolOnDropInput)
        end
    end)
end

function Main.toolOnChar(char)
    Main.toolDropAll()

    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    if not hum or localPlayer.Character ~= char then return end

    hum.Died:Once(function()
        if localPlayer.Character == char then Main.toolDropAll() end
    end)
    Main.toolRestore()
end

function Main.toolClass:OnActive() end

function Main.toolClass:Held()
    local c = localPlayer.Character
    return self.Tool ~= nil and c ~= nil and self.Tool.Parent == c
end

function Main.toolClass:SetActive(state)
    if self.Active ~= state then
        self.Active = state
        self:OnActive(state)
    end
end

function Main.toolClass:OnTool(state)
    self:SetActive(state)
    task.delay(0.3, self.Check, self)
end

function Main.toolClass:Toggle()
    local want = not self.Active
    local _, hum = Main.char()
    local pack = Main.toolPack()

    if self.Tool and self.Tool.Parent and hum and pack then
        if want then
            pcall(hum.EquipTool, hum, self.Tool)
        else
            self.Tool.Parent = pack
        end
    end
    self:SetActive(want)
end

function Main.toolClass:OnSlotInput(input)
    if not Main.toolIsPress(input) then return end

    local before, tool = self.Active, self.Tool
    task.delay(0.2, function()
        if tool and tool == self.Tool and tool.Parent and self.Active == before then
            self:Toggle()
        end
    end)
end

function Main.toolClass:Bind(ui)
    if self.BindConn then
        self.BindConn:Disconnect()
        self.BindConn = nil
    end
    if not ui then return end

    local btn = ui:IsA("GuiButton") and ui or ui:FindFirstAncestorWhichIsA("GuiButton") or ui
    self.BindConn = btn.InputBegan:Connect(function(input)
        self:OnSlotInput(input)
    end)
end

function Main.toolClass:Check()
    if not (self.Tool and self.Tool.Parent) then return self:Clear() end

    if not (self.Ui and self.Ui.Parent) then
        self.Ui = Main.toolFind(self.Name)
        self:Bind(self.Ui)
    end
    Main.toolBindDrop(true)
end

function Main.toolClass:Clear()
    self.Tool, self.Ui = nil, nil
    Main.cut(self.Conns)
    self:Bind()
    self:SetActive(false)
    Main.toolBindDrop(Main.toolAny())
end

function Main.toolClass:Drop()
    local tool = self.Tool
    self:Clear()
    if tool then tool:Destroy() end
end

function Main.toolClass:DropLater(delay)
    local tool = self.Tool
    task.delay(delay, function()
        if tool == self.Tool then
            self.Owned = false
            self:Drop()
        end
    end)
end

function Main.toolClass:Give()
    Main.toolSetup()

    local pack = Main.toolPack(true)
    if not pack then return end
    self.Owned = true

    if not (self.Tool and self.Tool.Parent) then
        self:Drop()

        local tool = Main.new("Tool", { Name = self.Name, ToolTip = self.ToolTip, RequiresHandle = false, CanBeDropped = true })
        self.Tool = tool

        self.Conns.Equipped = tool.Equipped:Connect(function() self:OnTool(true) end)
        self.Conns.Unequipped = tool.Unequipped:Connect(function() self:OnTool(false) end)
        self.Conns.Ancestry = tool.AncestryChanged:Connect(function(child)
            task.delay(0.15, function()
                if child == self.Tool and not Main.toolOwn(child.Parent) then self:Drop() end
            end)
        end)
    end

    if not self:Held() then self.Tool.Parent = pack end
    if Main.toolCtrl then pcall(Main.toolCtrl.Refresh, Main.toolCtrl.Obj) end

    task.delay(0.6, self.Check, self)
end

Main.toolTeleport = Main.toolNew({
    Name = "Teleport",
    ToolTip = "Tap anywhere to teleport.",
    Input = {},
    Params = RaycastParams.new(),
})
Main.toolTeleport.Params.FilterType = Enum.RaycastFilterType.Exclude

function Main.toolTeleport:Go(pos)
    local c, _, root = Main.char()
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        c:PivotTo(CFrame.new(pos) * root.CFrame.Rotation)
    end
end

function Main.toolTeleport:Cast(pos)
    local cam = Main.cam()
    if not cam then return end

    self.Params.FilterDescendantsInstances = { localPlayer.Character, Main.bpRealChar }

    local ray = cam:ScreenPointToRay(pos.X, pos.Y)
    local hit = Workspace:Raycast(ray.Origin, ray.Direction * 5000, self.Params)
    if hit then self:Go(hit.Position + Vector3.new(0, 3, 0)) end
end

function Main.toolTeleport:OnBegin(input)
    if not Main.toolIsPress(input) then return end
    self.Tap = {
        Input = input,
        Pos = input.Position,
        Time = os.clock(),
        Blocked = Main.toolOverGui(input.Position),
    }
end

function Main.toolTeleport:OnEnd(input)
    local tap = self.Tap
    if not (tap and tap.Input == input) then return end
    self.Tap = nil

    if not tap.Blocked and not Main.toolOverGui(input.Position)
        and os.clock() - tap.Time < 0.35
        and (input.Position - tap.Pos).Magnitude < 15 then
        self:Cast(input.Position)
    end
end

function Main.toolTeleport:OnActive(state)
    self.Tap = nil
    Main.cut(self.Input)

    if state then
        self.Input.Begin = UserInputService.InputBegan:Connect(function(i) self:OnBegin(i) end)
        self.Input.End = UserInputService.InputEnded:Connect(function(i) self:OnEnd(i) end)
    end
end

Main.toolAnim = Main.toolNew({
    Name = "Animation",
    ToolTip = "Play loop animation.",
    Anims = {
        R6 = { Id = "rbxassetid://72042024", Speed = 0.65 },
        R15 = { Id = "rbxassetid://698251653", Speed = 0.7 },
    },
})

function Main.toolAnim:Stop()
    self.Looping = false
    if self.Track then
        pcall(self.Track.Stop, self.Track)
        self.Track = nil
    end
    if self.Thread then
        pcall(task.cancel, self.Thread)
        self.Thread = nil
    end
end

function Main.toolAnim:Start()
    if self.Looping then return end
    self.Looping = true

    self.Thread = task.spawn(function()
        while self.Looping do
            local _, hum = Main.char()
            if not hum or hum.Health <= 0 then break end

            local cfg = self.Anims[hum.RigType == Enum.HumanoidRigType.R15 and "R15" or "R6"]

            if not self.Track then
                local anim = Main.new("Animation", { AnimationId = cfg.Id })
                self.Track = (hum:FindFirstChildWhichIsA("Animator") or hum):LoadAnimation(anim)
            end

            self.Track:Play()
            self.Track:AdjustSpeed(cfg.Speed)
            self.Track.TimePosition = 0.6
            task.wait(0.1)

            while self.Looping and self.Track and self.Track.TimePosition < cfg.Speed do
                task.wait(0.1)
            end

            if self.Track then
                self.Track:Stop()
                self.Track = nil
            end
        end

        self.Looping = false
        self.Thread = nil
    end)
end

function Main.toolAnim:OnActive(state)
    if state then self:Start() else self:Stop() end
end

if localPlayer.Character then
    task.spawn(Main.toolOnChar, localPlayer.Character)
end

function Main.hopCreature(part)
    local cached = Main.hopCache[part]
    if cached ~= nil then return cached end

    local res = false
    local a = part.Parent
    while a and a ~= Workspace do
        if a:FindFirstChildOfClass("Humanoid") then
            res = true
            break
        end
        a = a.Parent
    end

    Main.hopCache[part] = res
    return res
end

function Main.hopStep()
    local now = os.clock()
    if now - Main.hopCheck < Main.hopInterval then return end
    Main.hopCheck = now

    local hum = playerCharacter:FindFirstChildOfClass("Humanoid")
    local root = playerCharacter:FindFirstChild("HumanoidRootPart")

    if not (hum and root) or hum.Health <= 0 then return end
    if hum.FloorMaterial ~= Enum.Material.Air then return end
    if now - Main.hopLast < Main.hopCooldown then return end

    if Main.hopChar ~= playerCharacter then
        Main.hopChar = playerCharacter
        Main.hopParams.FilterDescendantsInstances = { playerCharacter }
    end

    local walls = 0
    local parts = Workspace:GetPartBoundsInBox(
        root.CFrame,
        root.Size + Vector3.new(Main.hopMargin * 2, 0, Main.hopMargin * 2),
        Main.hopParams
    )
    for _, p in ipairs(parts) do
        if not Main.hopCreature(p) then walls += 1 end
    end

    if walls >= Main.hopMin then
        local v = root.AssemblyLinearVelocity
        local power = hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * Workspace.Gravity * hum.JumpHeight)

        Main.hopLast = now
        root.AssemblyLinearVelocity = Vector3.new(v.X, power * Main.hopMult, v.Z)
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end

function Main.srvText()
    return ("Players: %d/%d\nServer ID: %s"):format(#Players:GetPlayers(), Players.MaxPlayers, game.JobId)
end

function Main.srvJoin(id)
    if id ~= "" then
        pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, id, localPlayer)
    end
end

function Main.srvRejoin()
    if #Players:GetPlayers() <= 1 then
        TeleportService:Teleport(game.PlaceId, localPlayer)
    else
        Main.srvJoin(game.JobId)
    end
end

function Main.srvHop()
    local pool, cursor = {}, ""

    for _ = 1, 3 do
        local ok, data = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(
                ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&cursor=%s"):format(game.PlaceId, cursor)
            ))
        end)
        if not ok then break end

        for _, s in ipairs(data.data or {}) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then table.insert(pool, s.id) end
        end

        cursor = data.nextPageCursor
        if not cursor then break end
    end

    if #pool > 0 then Main.srvJoin(pool[math.random(#pool)]) end
end

function Main.srvAuto(name, on)
    if Main.srvJobs[name] then
        task.cancel(Main.srvJobs[name])
        Main.srvJobs[name] = nil
    end

    if on then
        Main.srvJobs[name] = task.spawn(function()
            local start = tick()
            while tick() - start < Main.srvMinutes * 60 do task.wait(1) end
            Main["srv" .. name]()
        end)
    end
end

function Main.glidePick()
    for _, n in ipairs({ "Fly", "Swim" }) do
        if Main.mvGlide[n].Wanted then return n end
    end
end

function Main.glideHold(_, new)
    local hum, cfg = Main.mvHum, Main.mvGlide[Main.mvMode]
    if cfg and cfg.State and hum.Health > 0 and new ~= cfg.State and not Main.mvSkip[new] then
        task.defer(function()
            if Main.mvGlide[Main.mvMode] == cfg and hum.Parent then hum:ChangeState(cfg.State) end
        end)
    end
end

function Main.glideUpdate()
    local cam, hum, cfg = Main.cam(), Main.mvHum, Main.mvGlide[Main.mvMode]
    if not (cam and hum and cfg and Main.mvVel) then return end

    local dir, flat = Main.moveDir(hum, hum.Jump)

    if Main.mvAligner then
        if cfg.Tilt then
            Main.mvAligner.CFrame = cam.CFrame.Rotation
        elseif flat.Magnitude > 0.01 then
            Main.mvAligner.CFrame = CFrame.lookAt(Vector3.zero, flat)
        end
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop(0) end
    end

    Main.mvVel.VectorVelocity = dir * cfg.Value
end

function Main.glideStop()
    local cfg = Main.mvGlide[Main.mvMode]
    Main.mvMode = nil

    Main.cut(Main.mvGlideConns)
    Main.kill(Main, { "mvVel", "mvAligner", "mvAttach" })

    if Main.mvAnimate then
        Main.mvAnimate.Disabled = false
        Main.mvAnimate = nil
    end

    local hum = Main.mvHum
    if hum and hum.Parent then
        if cfg.Freeze then hum.AutoRotate = true end
        for s, was in pairs(Main.mvSaved) do
            pcall(hum.SetStateEnabled, hum, s, was)
        end
        if cfg.State and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end

    table.clear(Main.mvSaved)
    Main.mvHum = nil
end

function Main.glideStart(name, hum, root)
    local cfg = Main.mvGlide[name]
    Main.mvMode, Main.mvHum = name, hum

    for _, s in ipairs(cfg.State and Enum.HumanoidStateType:GetEnumItems() or {}) do
        if s ~= cfg.State and not Main.mvSkip[s] then
            local ok, was = pcall(hum.GetStateEnabled, hum, s)
            if ok then
                Main.mvSaved[s] = was
                pcall(hum.SetStateEnabled, hum, s, false)
            end
        end
    end

    if cfg.State then
        hum:SetStateEnabled(cfg.State, true)
        hum:ChangeState(cfg.State)
    end

    Main.mvAttach = Main.new("Attachment", { Name = "NaNGlideAttachment" }, root)
    Main.mvVel = Main.new("LinearVelocity", {
        Name = "NaNGlideVelocity",
        Attachment0 = Main.mvAttach,
        RelativeTo = Enum.ActuatorRelativeTo.World,
        VelocityConstraintMode = Enum.VelocityConstraintMode.Vector,
        MaxForce = math.huge,
        VectorVelocity = Vector3.zero,
    }, root)

    if cfg.Freeze then
        Main.mvAligner = Main.new("AlignOrientation", {
            Name = "NaNGlideAligner",
            Mode = Enum.OrientationAlignmentMode.OneAttachment,
            Attachment0 = Main.mvAttach,
            RigidityEnabled = true,
            MaxTorque = math.huge,
        }, root)
        Main.mvAnimate = hum.Parent:FindFirstChild("Animate")
        if Main.mvAnimate then Main.mvAnimate.Disabled = true end
        hum.AutoRotate = false
    end

    local c = Main.mvGlideConns
    table.insert(c, hum.StateChanged:Connect(Main.glideHold))
    table.insert(c, RunService.Heartbeat:Connect(Main.glideUpdate))
    table.insert(c, hum.Died:Connect(Main.glideSync))
    table.insert(c, hum.AncestryChanged:Connect(Main.glideSync))
end

function Main.glideSync()
    local _, hum, root = Main.char()
    local want = hum ~= nil and root ~= nil and hum.Health > 0 and Main.glidePick()

    if Main.mvMode and (want ~= Main.mvMode or Main.mvHum ~= hum) then Main.glideStop() end
    if want and not Main.mvMode then Main.glideStart(want, hum, root) end
end

function Main.glideRespawn(char)
    Main.glideSync()

    if Main.glidePick() then
        char:WaitForChild("Humanoid")
        char:WaitForChild("HumanoidRootPart")
        task.wait(0.5)
        Main.glideSync()
    end
end

function Main.gravFmt(n)
    return tostring(math.round(n * 100) / 100)
end

function Main.gravStatus()
    if not Main.gravLabel then return end

    local text = "Gravity original: " .. Main.gravFmt(Main.gravOrig)
        .. "\nGravity custom: " .. (Main.gravCustom and Main.gravFmt(Main.gravCustom) or "None")

    if text ~= Main.gravShown then
        Main.gravShown = text
        Main.gravLabel:SetDesc(text)
    end
end

function Main.gravSet(n)
    Main.gravCustom = n
    Workspace.Gravity = n
    Main.gravStatus()
end

function Main.gravRestore()
    Main.gravCustom = nil
    Workspace.Gravity = Main.gravOrig
    Main.gravStatus()
end

function Main.mvStep()
    if Main.gravCustom ~= nil then
        if Workspace.Gravity ~= Main.gravCustom then Workspace.Gravity = Main.gravCustom end
    elseif Workspace.Gravity ~= Main.gravOrig then
        Main.gravOrig = Workspace.Gravity
        Main.gravStatus()
    end

    local char, hum = Main.char()
    if not hum then return end

    for _, p in pairs(Main.mvProps) do
        if p.Wanted then
            if p.Old == nil then p.Old = hum[p.Prop] end
            if p.Use and hum[p.Use] ~= true then hum[p.Use] = true end
            if hum[p.Prop] ~= p.Value then hum[p.Prop] = p.Value end
        elseif p.Old ~= nil then
            hum[p.Prop] = p.Old
            p.Old = nil
        end
    end

    if Main.mvNoclip then
        local now = os.clock()
        if Main.mvNcChar ~= char or now - Main.mvNcAt > 0.5 then
            Main.mvNcChar, Main.mvNcAt, Main.mvNcList = char, now, {}
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then table.insert(Main.mvNcList, p) end
            end
        end
        for _, p in ipairs(Main.mvNcList) do
            if Main.mvParts[p] == nil then Main.mvParts[p] = p.CanCollide end
            if p.CanCollide then p.CanCollide = false end
        end
    else
        for p, was in pairs(Main.mvParts) do
            if p.Parent then p.CanCollide = was end
            Main.mvParts[p] = nil
        end
    end
end

Main.listen("Movement", true, RunService.Stepped, Main.mvStep)

UserInputService.JumpRequest:Connect(function()
    local _, hum = Main.char()
    if Main.mvInfJump and not Main.mvMode and hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

function Main.espIsNPC(m)
    return typeof(m) == "Instance" and m:IsA("Model")
        and m:FindFirstChildOfClass("Humanoid") ~= nil
        and Players:GetPlayerFromCharacter(m) == nil
end

function Main.espIsStatic(m)
    if not (typeof(m) == "Instance" and m:IsA("Model")) or m:IsDescendantOf(Camera) then return false end

    local n = m
    while n and n ~= Workspace do
        if n:IsA("Model") and n:FindFirstChildOfClass("Humanoid") then return false end
        n = n.Parent
    end
    return true
end

function Main.espHook(container)
    if Main.espConns[container] then return end
    Main.espConns[container] = container.ChildAdded:Connect(function(child)
        Main.espNPC:Add(child)
    end)
end

function Main.espUnhook(container)
    local c = Main.espConns[container]
    if c then
        c:Disconnect()
        Main.espConns[container] = nil
    end
end

function Main.espLearn(model)
    local container = model.Parent
    if not container or container == Workspace or Main.espContainers[container] then return end

    Main.espContainers[container] = true
    container.Destroying:Once(function()
        Main.espContainers[container] = nil
        Main.espUnhook(container)
    end)

    if Main.espNPC.Active then Main.espHook(container) end
end

Main.espSrcPlayers = {
    Pool = function() return Players:GetPlayers() end,
    Signal = function() return Players.PlayerAdded end,
}

Main.espSrcWorld = {
    Pool = function(scoped)
        local res = {}
        local learned = scoped and next(Main.espContainers)
        for root in pairs(learned and Main.espContainers or { [Workspace] = true }) do
            for _, o in ipairs(learned and root:GetChildren() or root:GetDescendants()) do
                res[#res + 1] = o
            end
        end
        return res
    end,
    Signal = function() return Workspace.DescendantAdded end,
}

function Main.espNew(props)
    props.Forms = { "Highlight" }
    props.TextOptions = { "Name", "Distance" }
    props.Wanted = false
    props.Active = false
    return setmetatable(props, Main.espClass)
end

function Main.espClass:Settings()
    local s = { Color = self.Color, Group = self.Group }
    for _, m in ipairs({ { Main.espFormKeys, self.Forms }, { Main.espTextKeys, self.TextOptions } }) do
        for key, name in next, m[1] do
            s[key] = table.find(m[2], name) ~= nil
        end
    end
    return s
end

function Main.espClass:Each(fn)
    for id, d in next, ESP.Objects do
        if d.Settings.Group == self.Group then fn(id, d) end
    end
end

function Main.espClass:Add(obj)
    if not self.Active then return end

    local target = self.Resolve(self, obj)
    if not target then return end

    local cur = ESP.Objects[target]
    if cur and (cur.Settings.Group == self.Group or not self.Override) then return end

    ESP:DangKy(target, target, self:Settings())
end

function Main.espClass:Refresh()
    if not self.Active then return end
    self:Each(function(id, d)
        ESP:DangKy(id, d.Object, self:Settings())
    end)
end

function Main.espClass:Sync()
    if self.Wanted and not self.Active then
        self.Active = true
        if self.OnEnable then self.OnEnable() end

        for _, o in ipairs(self.Source.Pool(self.Scoped)) do self:Add(o) end
        self.Connection = self.Source.Signal():Connect(function(o) self:Add(o) end)

    elseif not self.Wanted and self.Active then
        self.Active = false
        if self.Connection then
            self.Connection:Disconnect()
            self.Connection = nil
        end
        if self.OnDisable then self.OnDisable() end

        self:Each(function(id) ESP:Huy(id) end)
    end
end

Main.espPlayer = Main.espNew({
    Group = "Player",
    Source = Main.espSrcPlayers,
    Color = Color3.fromRGB(203, 203, 203),
    Resolve = function(_, o) return o end,
})

Main.espNPC = Main.espNew({
    Group = "NPC",
    Source = Main.espSrcWorld,
    Scoped = true,
    Override = true,
    Color = Color3.fromRGB(0, 255, 0),
    Resolve = function(_, o)
        local m = o:IsA("Humanoid") and o.Parent or o
        if Main.espIsNPC(m) then
            Main.espLearn(m)
            return m
        end
    end,
    OnEnable = function()
        for c in pairs(Main.espContainers) do Main.espHook(c) end
    end,
    OnDisable = function()
        for c in pairs(Main.espConns) do Main.espUnhook(c) end
    end,
})

Main.espModel = Main.espNew({
    Group = "Model",
    Source = Main.espSrcWorld,
    Color = Color3.fromRGB(255, 140, 0),
    Resolve = function(self, o)
        if o:IsA("Humanoid") then
            local living = o.Parent
            self:Each(function(id, d)
                if d.Object ~= living and d.Object:IsDescendantOf(living)
                    or d.Object == living and not Main.espIsNPC(living) then
                    ESP:Huy(id)
                end
            end)
            return nil
        end
        if Main.espIsStatic(o) then return o end
    end,
})

function Main.tpZoom(min, max)
    localPlayer.CameraMaxZoomDistance = math.max(max, min)
    localPlayer.CameraMinZoomDistance = min
    localPlayer.CameraMaxZoomDistance = max
end

function Main.freeStop()
    if not Main.freeOn then return end
    Main.freeOn = false

    RunService:UnbindFromRenderStep("TeleportFreecam")

    local cam = Main.cam()
    local _, hum = Main.char()
    if cam and hum then
        cam.CameraSubject = hum
        cam.CameraType = Enum.CameraType.Custom
    end

    if Main.freeRoot and Main.freeRoot.Parent then Main.freeRoot.Anchored = Main.freeAnchored end

    local lim = Main.freeLimits
    if lim then
        local d = math.clamp(Main.freeDist, lim[1], lim[2])
        Main.tpZoom(d, d)
        task.delay(0.15, function() Main.tpZoom(lim[1], lim[2]) end)
    end

    Main.kill(Main, { "freePart", "freeMarker" })
    Main.freeRoot, Main.freeParams, Main.freeLimits, Main.freeHit = nil, nil, nil, nil
    Main.freeVel = Vector3.zero

    if Main.freeToggle then Main.freeToggle:Set(false) end
end

function Main.freeStep(dt)
    local cam = Main.cam()
    local _, hum = Main.char()

    if not (cam and hum and Main.freePart and hum.Health > 0) then
        Main.freeStop()
        return
    end

    local dir = Main.moveDir(hum, hum.Jump)
    hum.Jump = false

    Main.freeVel = Main.freeVel:Lerp(dir * Main.freeSpeed, Main.ease(dt, 10))
    Main.freePart.CFrame = CFrame.new(Main.freePart.Position + Main.freeVel * dt)

    local res = Workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 1000, Main.freeParams)
    if res then
        Main.freeHit = res.Position
        Main.freeMarker.CFrame = CFrame.new(res.Position)
        Main.freeMarker.Transparency = 0.2
    else
        Main.freeHit = nil
        Main.freeMarker.Transparency = 1
    end
end

function Main.freeStart()
    if Main.freeOn then return end

    local char, hum, root = Main.char()
    local cam = Main.cam()

    if not (hum and root and cam) or hum.Health <= 0 then
        if Main.freeToggle then Main.freeToggle:Set(false) end
        return
    end

    Main.freeOn = true
    Main.freeVel = Vector3.zero
    Main.freeHit = nil
    Main.freeDist = math.max((cam.CFrame.Position - cam.Focus.Position).Magnitude, 0.5)
    Main.freeLimits = { localPlayer.CameraMinZoomDistance, localPlayer.CameraMaxZoomDistance }
    Main.freeRoot, Main.freeAnchored = root, root.Anchored
    root.Anchored = true

    Main.freePart = Main.new("Part", {
        Name = "TeleportFreecamPart", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
        Transparency = 1, Size = Vector3.one, CFrame = CFrame.new(cam.CFrame.Position),
    }, Workspace)
    Main.freeMarker = Main.new("Part", {
        Name = "TeleportFreecamMarker", Shape = Enum.PartType.Ball, Material = Enum.Material.Neon,
        Color = Color3.fromRGB(0, 255, 100), Size = Vector3.one * 1.5,
        Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
    }, Workspace)

    Main.freeParams = RaycastParams.new()
    Main.freeParams.FilterType = Enum.RaycastFilterType.Exclude
    Main.freeParams.FilterDescendantsInstances = { char, Main.freePart, Main.freeMarker }

    Main.tpZoom(0.5, 0.5)
    cam.CameraSubject = Main.freePart
    cam.CameraType = Enum.CameraType.Custom

    RunService:BindToRenderStep("TeleportFreecam", Enum.RenderPriority.Camera.Value - 1, Main.freeStep)
end

function Main.tpGo(pos)
    local char, _, root = Main.char()
    if not root then return end

    Main.freeStop()
    char:PivotTo(CFrame.new(pos) * root.CFrame.Rotation)
    root.AssemblyLinearVelocity = Vector3.zero
end

function Main.tpToPlayer()
    local p = Main.tpPlayer and Players:FindFirstChild(Main.tpPlayer)
    local root = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if root then Main.tpGo(root.CFrame:PointToWorldSpace(Vector3.new(0, 0, 4))) end
end

function Main.tpAddPoint(pos)
    Main.tpCount += 1

    local name = string.format("Point %d (%d, %d, %d)", Main.tpCount,
        math.round(pos.X), math.round(pos.Y), math.round(pos.Z))

    Main.tpPos[name] = pos
    table.insert(Main.tpNames, name)
    Main.tpPoint = name

    if Main.tpPointDrop then
        Main.tpPointDrop:Refresh(table.clone(Main.tpNames))
        Main.tpPointDrop:Select(name)
    end
end

function Main.tpPick()
    if Main.freeOn then
        if not Main.freeHit then return end
        Main.tpAddPoint(Main.freeHit + Vector3.new(0, 3, 0))
        Main.freeStop()
        return
    end

    local _, _, root = Main.char()
    if root then Main.tpAddPoint(root.Position) end
end

function Main.tpToPoint()
    local pos = Main.tpPoint and Main.tpPos[Main.tpPoint]
    if pos then Main.tpGo(pos) end
end

function Main.fxIs(inst, classes)
    for _, c in ipairs(classes) do
        if inst:IsA(c) then return true end
    end
    return false
end

function Main.fxPlayerOf(inst)
    while inst and inst ~= Workspace do
        local p = Players:GetPlayerFromCharacter(inst)
        if p then return p end
        inst = inst.Parent
    end
end

function Main.fxWorldPart(inst)
    return inst:IsA("BasePart") and not inst:IsA("Terrain") and not Main.fxPlayerOf(inst)
end

function Main.fxSetAll(targets)
    for _, t in ipairs(targets or {}) do
        if t.Obj.Parent then Main.set(t.Obj, t.Props) end
    end
end

function Main.fxSnapshot(targets)
    local saved = {}
    for _, t in ipairs(targets) do
        local vals = {}
        for k in pairs(t.Props) do vals[k] = t.Obj[k] end
        saved[#saved + 1] = { Obj = t.Obj, Props = vals }
    end
    return saved
end

function Main.fxOverride(key, on, getTargets)
    if on then
        Main.fxSaved[key] = Main.fxSnapshot(getTargets())
    else
        Main.fxSetAll(Main.fxSaved[key])
        Main.fxSaved[key] = nil
    end
    Main.listen(key, on, RunService.Heartbeat, function() Main.fxSetAll(getTargets()) end)
end

Main.fxTargets = {
    FullBright = function()
        return { {
            Obj = Lighting,
            Props = {
                Brightness = 2, ClockTime = 14, GlobalShadows = false,
                Ambient = Color3.new(1, 1, 1), OutdoorAmbient = Color3.new(1, 1, 1),
            },
        } }
    end,
    AntiVoid = function()
        return { { Obj = Workspace, Props = { FallenPartsDestroyHeight = 0 / 0 } } }
    end,
    NoFog = function()
        local t = { { Obj = Lighting, Props = { FogStart = 1e6, FogEnd = 1e9 } } }
        for _, c in ipairs(Lighting:GetChildren()) do
            if c:IsA("Atmosphere") then t[#t + 1] = { Obj = c, Props = { Density = 0, Haze = 0 } } end
        end
        return t
    end,
}

function Main.fxAntiAFK(on)
    Main.listen("AntiAFK", on, localPlayer.Idled, function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end

function Main.fxAntiFling(on)
    Main.listen("AntiFling", on, RunService.RenderStepped, function()
        for _, p in ipairs(Players:GetPlayers()) do
            local c = p ~= localPlayer and p.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r and (r.AssemblyLinearVelocity.Magnitude > 60 or r.AssemblyAngularVelocity.Magnitude > 30) then
                for _, part in ipairs(c:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.AssemblyLinearVelocity = Vector3.zero
                        part.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end
        end
    end)
end

Main.fxGlobal = {
    function()
        Lighting.GlobalShadows = false
        for _, c in ipairs(Lighting:GetChildren()) do
            if Main.fxIs(c, Main.fxClasses.PostFx) then c.Enabled = false end
        end
    end,
    function()
        Main.set(Main.fxTerrain, { WaterWaveSize = 0, WaterWaveSpeed = 0, WaterReflectance = 0 })
    end,
    function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        if sethiddenproperty then
            pcall(sethiddenproperty, Lighting, "Technology", Enum.Technology.Compatibility)
            pcall(sethiddenproperty, Main.fxTerrain, "Decoration", false)
        end
        for _, c in ipairs(Lighting:GetChildren()) do
            if c:IsA("Atmosphere") then c.Density = 0 end
        end
    end,
    function() end,
}

Main.fxEach = {
    function(i)
        if Main.fxIs(i, Main.fxClasses.Effect) then
            i.Enabled = false
        elseif i:IsA("Explosion") then
            i.Visible = false
        elseif i:IsA("BasePart") then
            i.CastShadow = false
        end
    end,
    function(i)
        if Main.fxWorldPart(i) then
            Main.set(i, { Material = Enum.Material.SmoothPlastic, Reflectance = 0 })
        elseif Main.fxIs(i, Main.fxClasses.Decal) and not Main.fxPlayerOf(i) then
            i.Transparency = 1
        end
    end,
    function(i)
        if i:IsA("MeshPart") and Main.fxWorldPart(i) then
            i.TextureID = ""
        elseif i:IsA("SurfaceAppearance") and not Main.fxPlayerOf(i) then
            i:Destroy()
        elseif Main.fxIs(i, Main.fxClasses.Clothes) then
            local owner = Main.fxPlayerOf(i)
            if owner and owner ~= localPlayer then i:Destroy() end
        end
    end,
    function(i)
        if Main.fxWorldPart(i) then i.Transparency = 1 end
    end,
}

function Main.fxRun(inst, level)
    pcall(function()
        for i = 1, level do Main.fxEach[i](inst) end
    end)
end

function Main.fxStart(level)
    Main.fxToken += 1
    local token = Main.fxToken
    for i = 1, level do pcall(Main.fxGlobal[i]) end

    local n = 0
    for _, root in ipairs({ Workspace, Lighting }) do
        for _, inst in ipairs(root:GetDescendants()) do
            if token ~= Main.fxToken then return end
            Main.fxRun(inst, level)
            n += 1
            if n % 400 == 0 then task.wait() end
        end
    end
    Main.notify("Fix Lag", "Fix Lag applied: " .. Main.fxNames[level])
end

function Main.fxLaunch()
    task.spawn(Main.fxStart, Main.fxLevel)
end

function Main.fxSetAuto(on)
    if on == Main.fxAuto then return end
    Main.fxAuto = on
    if on then
        Main.fxLaunch()
    else
        Main.fxToken += 1
    end
    Main.listen("AutoFix", on, Workspace.DescendantAdded, function(i) Main.fxRun(i, Main.fxLevel) end)
end

function Main.fxSetLevel(opt)
    local l = table.find(Main.fxNames, opt) or 1
    if l == Main.fxLevel then return end
    Main.fxLevel = l
    if Main.fxAuto then Main.fxLaunch() end
end

Main.bpRealChar = playerCharacter or localPlayer.Character or localPlayer.CharacterAdded:Wait()
Main.bpRealHRP = Main.bpRealChar:WaitForChild("HumanoidRootPart", 5) or Main.bpRealChar:FindFirstChild("Torso")
Main.bpRealHum = Main.bpRealChar:WaitForChild("Humanoid", 5)

Main.bpFakeChar = Main.new("Model", { Name = localPlayer.Name .. "_ZEROHUB_FAKE" })
Main.bpFakeHRP = Main.new("Part", {
    Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CanCollide = true, Transparency = 0.8,
    CFrame = Main.bpRealChar:GetPivot(),
}, Main.bpFakeChar)
Main.bpFakeHum = Main.new("Humanoid", {}, Main.bpFakeChar)
Main.bpFakeChar.PrimaryPart = Main.bpFakeHRP

function Main.bpGetReal()
    local ch = Main.bpRealChar
    if not ch or not ch.Parent or ch == Main.bpFakeChar then
        local found = Workspace:FindFirstChild(localPlayer.Name)
        if found and found ~= Main.bpFakeChar then
            Main.bpRealChar = found
            ch = found
        end
    end
    if ch then
        if not Main.bpRealHRP or Main.bpRealHRP.Parent ~= ch then Main.bpRealHRP = Main.root(ch) end
        if not Main.bpRealHum or Main.bpRealHum.Parent ~= ch then Main.bpRealHum = ch:FindFirstChildOfClass("Humanoid") end
    end
    return Main.bpRealChar, Main.bpRealHRP, Main.bpRealHum
end

function Main.bpAnimate(hum)
    local fh = Main.bpFakeHum
    local animate = hum.Parent:FindFirstChild("Animate")
    local state = fh:GetState()
    local moving = fh.MoveDirection.Magnitude > 0
    local name = Main.bpStateAnim[state]
        or (state == Enum.HumanoidStateType.Swimming and (moving and "swim" or "swimidle"))
        or (moving and (animate and animate:FindFirstChild("run") and "run" or "walk"))
        or "idle"

    local tracks = Main.bpTracks
    if Main.bpCur ~= name then
        if tracks[Main.bpCur] then tracks[Main.bpCur]:Stop(0.2) end
        if not tracks[name] then
            local folder = animate and animate:FindFirstChild(name)
            local anim = folder and folder:FindFirstChildOfClass("Animation")
            local animator = hum:FindFirstChildOfClass("Animator")
            tracks[name] = anim and animator and animator:LoadAnimation(anim) or nil
        end
        if tracks[name] then tracks[name]:Play(0.2) end
        Main.bpCur = name
    end

    if tracks[name] then
        tracks[name]:AdjustSpeed(
            (name == "walk" or name == "run") and fh.WalkSpeed / 16
            or (name == "climb" and (Main.bpFakeHRP.AssemblyLinearVelocity.Magnitude > 0.1 and 1 or 0))
            or 1
        )
    end
end

function Main.bpEnter(hrp, hum)
    local fake, fh = Main.bpFakeChar, Main.bpFakeHum
    local animate = hum.Parent:FindFirstChild("Animate")
    if animate and animate.Enabled then
        animate.Enabled = false
        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop(0) end
    end
    if not fake.Parent then
        Main.bpFakeHRP.CFrame = hrp.CFrame
        fake.Parent = Workspace
    end
    fh.WalkSpeed = hum.WalkSpeed
    fh.JumpPower = hum.JumpPower
    Main.bpFakeHRP.CanCollide = true
    hum.PlatformStand = true
    if localPlayer.Character ~= fake then localPlayer.Character = fake end
    if Camera then Camera.CameraSubject = fh end
end

function Main.bpRestore(char, hum)
    char:PivotTo(Main.bpFakeChar:GetPivot())
    localPlayer.Character = char
    if hum then hum.PlatformStand = false end
    if Camera and hum then Camera.CameraSubject = hum end
    Main.bpFakeChar.Parent = nil
    if char:FindFirstChild("Animate") then char.Animate.Enabled = true end
    for _, t in pairs(Main.bpTracks) do t:Stop(0) end
    Main.bpCur = nil
    if char:FindFirstChild("HumanoidRootPart") then char.HumanoidRootPart.CanCollide = true end
end

function Main.bpToggle(on)
    local was = Main.bpOn
    Main.bpOn = on
    Main.listen("BypassStep", false)

    local char, hrp, hum = Main.bpGetReal()
    if on then
        if char and hrp and hum then Main.bpEnter(hrp, hum) end
        Main.listen("BypassStep", true, RunService.RenderStepped, Main.bpStep)
    else
        if was then Workspace.FallenPartsDestroyHeight = -500 end
        if localPlayer.Character == Main.bpFakeChar and char then Main.bpRestore(char, hum) end
        Main.bpFakeChar.Parent = nil
    end
end

function Main.bpBind(char)
    if char == Main.bpFakeChar or char.Name:find("FAKE") then return end

    Main.bpRealChar = char
    Main.bpTracks, Main.bpCur = {}, nil
    Main.bpRealHRP = char:WaitForChild("HumanoidRootPart", 10) or char:FindFirstChild("Torso")
    Main.bpRealHum = char:WaitForChild("Humanoid", 10)
    Main.bpRespawning = true

    Main.listen("BypassDied", Main.bpRealHum ~= nil, Main.bpRealHum and Main.bpRealHum.Died, function()
        Main.bpRespawning = true
    end)

    task.wait(0.2)
    Main.bpRespawning = false
    Main.bpFakeChar:PivotTo(char:GetPivot())
end

function Main.bpUnload()
    Main.listen("BypassStep", false)
    Main.listen("BypassDied", false)
    pcall(function()
        if localPlayer.Character == Main.bpFakeChar then Main.bpRestore(Main.bpRealChar, Main.bpRealHum) end
        Workspace.FallenPartsDestroyHeight = -500
    end)
    pcall(Main.bpFakeChar.Destroy, Main.bpFakeChar)
end

function Main.bpStep()
    local char, hrp, hum = Main.bpGetReal()
    local fh, fhrp = Main.bpFakeHum, Main.bpFakeHRP

    Workspace.FallenPartsDestroyHeight = 0 / 0

    if char and hrp and hum and not Main.bpRespawning then
        Main.bpEnter(hrp, hum)
        Main.bpAnimate(hum)

        fh.HipHeight = hum.HipHeight
        fh.RigType = hum.RigType
        fh.Health = math.clamp(hum.Health, 1, 100)
        fhrp.Size = hrp.Size

        hum:MoveTo(fhrp.Position + fh.MoveDirection * 50)

        if fhrp.Position.Y <= -25 then
            local v = fhrp.AssemblyLinearVelocity
            fhrp.AssemblyLinearVelocity = Vector3.new(v.X, math.abs(v.Y) * 0.9 + 20, v.Z)
            Main.bpFakeChar:PivotTo(fhrp.CFrame + Vector3.new(0, 10, 0))
        end

        char:PivotTo(Main.bpFakeChar:GetPivot())

        for _, p in ipairs(char:GetChildren()) do
            if p:IsA("BasePart") then
                local v = p.AssemblyLinearVelocity
                p.CanCollide = false
                p.AssemblyLinearVelocity = Vector3.new(math.clamp(v.X, -1, 1), 3, math.clamp(v.Z, -1, 1))
            end
        end
    end
end

task.spawn(Main.bpBind, localPlayer.Character)

function Main.dcRequest()
    return WindUI.Creator.Request or request or (syn and syn.request) or (http and http.request)
end

function Main.dcGet(url)
    local req = Main.dcRequest()
    if not req then return Main.clone(HttpService):GetAsync(url) end

    local res = req({ Url = url, Method = "GET" })
    if not res then error("Empty HTTP response") end

    local status = res.StatusCode or res.Status or 200
    if status < 200 or status >= 300 then error("HTTP Error: " .. tostring(status)) end

    return res.Body or res.body or res.text or ""
end

function Main.dcExtract(text)
    if type(text) ~= "string" then return end

    text = (text:match("^%s*(.-)%s*$") or ""):gsub("^[\"'`]+", ""):gsub("[\"'`]+$", "")

    local code = text:match("discord%.gg/([%w%-_]+)")
        or text:match("discord%.com/invite/([%w%-_]+)")
        or text:match("discordapp%.com/invite/([%w%-_]+)")

    if not code and not text:find("://", 1, true) then code = text:match("^([%w%-_]+)$") end
    return code
end

function Main.dcCdn(kind, id, hash, size)
    return ("https://cdn.discordapp.com/%s/%s/%s.png?size=%d"):format(kind, id, hash, size)
end

function Main.dcBannerUrl(g)
    if g.banner then return Main.dcCdn("banners", g.id, g.banner, 512) end

    local c = Main.dcCustomBanner
    if type(c) == "string" and c:match("%S") then return c end
    return Main.dcCdn("banners", g.id, Main.dcDefBanner, 512)
end

function Main.dcFetch()
    local code = Main.dcExtract(Main.dcGet(Main.dcUrl))
    if not code then error("No invite code found on GitHub") end

    local api = ("https://discord.com/api/v10/invites/%s?with_counts=true&with_expiration=true"):format(code)
    local data = Main.clone(HttpService):JSONDecode(Main.dcGet(api))
    if not data or not data.guild then error(data and data.message or "Invalid Discord invite") end

    return code, data
end

function Main.dcInit(tab)
    Main.dcPara = tab:Paragraph({
        Title = "Loading Discord...",
        Desc = "",
        Image = Main.dcIcon,
        ImageSize = Main.dcIconSize,
        Buttons = { {
            Title = "Copy link",
            Icon = "link",
            Callback = function()
                if Main.dcCode then setclipboard("https://discord.gg/" .. tostring(Main.dcCode)) end
            end,
        } },
    })

    task.spawn(function()
        local ok, code, data = pcall(Main.dcFetch)
        local p = Main.dcPara

        if ok and data and data.guild then
            local g = data.guild
            Main.dcCode = code

            p:SetTitle(tostring(g.name))
            p:SetDesc(tostring(g.description or ""))
            p:SetImage(g.icon and Main.dcCdn("icons", g.id, g.icon, 1024) or Main.dcIcon, Main.dcIconSize)
            p:SetThumbnail(Main.dcBannerUrl(g))
        else
            p:SetTitle("Failed to fetch Discord server info (Network slow or invalid link).")
        end
    end)
end

function Main.cfgList()
    local list = Window.ConfigManager:AllConfigs()
    table.sort(list)
    return list
end

function Main.cfgTarget(kind)
    local name = tostring(kind == "Name" and Main.cfgName or Main.cfgSel or "")
    name = name:gsub('[\\/:*?"<>|]', ""):match("^%s*(.-)%s*$")
    return name ~= "" and name or nil
end

function Main.cfgOpen(name)
    local old = Window.CurrentConfig
    local cfg, why = Window.ConfigManager:CreateConfig(name)
    if cfg and old and old ~= cfg then
        for flag, el in next, old.Elements do cfg:Register(flag, el) end
    end
    return cfg, why
end

function Main.cfgSave(name)
    local cfg, why = Main.cfgOpen(name)
    if not cfg then return false, why end
    cfg:Save()
    return true
end

function Main.cfgLoad(name)
    local cfg, why = Main.cfgOpen(name)
    if not cfg then return false, why end
    local data, reason = cfg:Load()
    return data ~= false, reason
end

function Main.cfgDelete(name)
    return Window.ConfigManager:DeleteConfig(name)
end

function Main.cfgReload(want)
    local list = Main.cfgList()
    Main.cfgSel = table.find(list, want) and want or (table.find(list, Main.cfgSel) and Main.cfgSel) or list[1]
    Main.cfgDrop:Refresh(list)
    if Main.cfgSel then Main.cfgDrop:Select(Main.cfgSel) end
end

function Main.cfgRun(label, kind, fn)
    local name = Main.cfgTarget(kind)
    if not name then return Main.notify("Config", "Enter a name or select a config first", "x") end

    local ok, why = fn(name)
    Main.notify("Config", ok and (label .. ": " .. name) or why or "Something went wrong", ok and "check" or "x")
    if ok then Main.cfgReload(name) end
end

WindUI:AddTheme({
    Name = "Dark",
    Accent = "#18181b",
    Dialog = "#18181b",
    Outline = "#FFFFFF",
    Text = "#FFFFFF",
    Placeholder = "#999999",
    Background = "#0e0e10",
    Button = "#52525b",
    Icon = "#a1a1aa",
})

WindUI:AddTheme({
    Name = "Light",
    Accent = "#f4f4f5",
    Dialog = "#f4f4f5",
    Outline = "#000000",
    Text = "#000000",
    Placeholder = "#666666",
    Background = "#ffffff",
    Button = "#e4e4e7",
    Icon = "#52525b",
})

WindUI:AddTheme({
    Name = "Gray",
    Accent = "#374151",
    Dialog = "#374151",
    Outline = "#d1d5db",
    Text = "#f9fafb",
    Placeholder = "#9ca3af",
    Background = "#1f2937",
    Button = "#4b5563",
    Icon = "#d1d5db",
})

WindUI:AddTheme({
    Name = "Blue",
    Accent = "#1e40af",
    Dialog = "#1e3a8a",
    Outline = "#93c5fd",
    Text = "#f0f9ff",
    Placeholder = "#60a5fa",
    Background = "#1e293b",
    Button = "#3b82f6",
    Icon = "#93c5fd",
})

WindUI:AddTheme({
    Name = "Green",
    Accent = "#059669",
    Dialog = "#047857",
    Outline = "#6ee7b7",
    Text = "#ecfdf5",
    Placeholder = "#34d399",
    Background = "#064e3b",
    Button = "#10b981",
    Icon = "#6ee7b7",
})

WindUI:AddTheme({
    Name = "Purple",
    Accent = "#7c3aed",
    Dialog = "#6d28d9",
    Outline = "#c4b5fd",
    Text = "#faf5ff",
    Placeholder = "#a78bfa",
    Background = "#581c87",
    Button = "#8b5cf6",
    Icon = "#c4b5fd",
})

WindUI:SetNotificationLower(true)

WindUI:Localization({
    Enabled = true,
    Prefix = "loc:",
    DefaultLanguage = "en",
    SourceLanguage = "en",
    AutoTranslate = true,
    Notifications = true,
    NoTranslations = { "Celestial GodverseY", "Luffy", "Yadsan", "Victor", "Yash" },

    Translations = {
        en = {
            HubTitle = "Celestial GodverseY",
            GameTitle = "",
            ThemeChanged = "Theme Changed",
            TransparencyTitle = "Transparency",
            TransparencyDisabled = "Transparency disabled",
            TransparencyEnabled = "Transparency enabled",
            About = "About",
            Features = "Features",
            GamePlay = "Gameplay",
            System = "System",
            Update = "Update",
            Information = "Information",
            Main = "Main",
            Server = "Server",
            Status = "Status",
            Player = "Player",
            Visual = "Visual",
            Teleport = "Teleport",
            Troll = "Troll",
            Misc = "Misc",
            Settings = "Settings",
            UpdateDesc = "- Fix auto fling \n- Fix teleport tool \n- New auto wall hop",
            InformationDesc = "About the hub",
            MainDesc = "Main features",
            StaminaDesc = "Stamina options",
            SurvivorsDesc = "Survivor tools",
            KillersDesc = "Killer tools",
            ServerDesc = "Server tools",
            StatusDesc = "Stats",
            PlayerDesc = "Player options",
            VisualDesc = "Visual options",
            TeleportDesc = "Teleport options",
            TrollDesc = "Fun stuff",
            MiscDesc = "Miscellaneous",
            SettingsDesc = "Configuration",
            Language = "Language",
            LanguageDesc = "Choose your preferred language.",
        },
    },
})

local themes = { "Dark", "Light", "Gray", "Blue", "Green", "Purple" }
local currentThemeIndex = 1

if not getgenv().TransparencyEnabled then
    getgenv().TransparencyEnabled = true
end

local Window = WindUI:CreateWindow({
    Title = "loc:HubTitle",
    Icon = "rbxassetid://105519970633948",
    Background = "rbxassetid://0",
    Author = "",
    Folder = "NaN Hub - Univereal Script",
    Size = UDim2.fromOffset(620, 480),
    MinSize = Vector2.new(620, 480),
    Transparent = getgenv().TransparencyEnabled,
    Theme = "Dark",
    Resizable = true,
    SideBarWidth = 150,
    BackgroundImageTransparency = 0.8,
    HideSearchBar = false,
    ScrollBarEnabled = true,
    User = {
        Enabled = true,
        Anonymous = true,
        Callback = function()
            currentThemeIndex = currentThemeIndex + 1
            if currentThemeIndex > #themes then
                currentThemeIndex = 1
            end

            local newTheme = themes[currentThemeIndex]
            WindUI:SetTheme(newTheme)

            WindUI:Notify({
                Title = "loc:ThemeChanged",
                Content = newTheme,
                Duration = 2,
                Icon = "palette"
            })
        end,
    },
})

Window:SetToggleKey(Enum.KeyCode.V)

pcall(function()
    Window:CreateTopbarButton("TransparencyToggle", "eye", function()
        if getgenv().TransparencyEnabled then
            getgenv().TransparencyEnabled = false
            pcall(function() Window:ToggleTransparency(false) end)

            WindUI:Notify({
                Title = "loc:TransparencyTitle",
                Content = "loc:TransparencyDisabled",
                Duration = 3,
                Icon = "eye"
            })
        else
            getgenv().TransparencyEnabled = true
            pcall(function() Window:ToggleTransparency(true) end)

            WindUI:Notify({
                Title = "loc:TransparencyTitle",
                Content = "loc:TransparencyEnabled",
                Duration = 3,
                Icon = "eye-off"
            })
        end
    end, 990)
end)

local OpenButtonConfig = {
    Title = "Celestial GodverseY",
    Icon = "rbxassetid://105519970633948",
    CornerRadius = UDim.new(0, 12),
    StrokeThickness = 2,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 8, 10)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235)),
    }),
    Draggable = true,
    Scale = 0.9,
    OnlyIcon = false,
}

Window:EditOpenButton(OpenButtonConfig)

Window:Tag({
    Title = "v0.2.1",
    Icon = "cog",
    Color = WindUI:Gradient({
        ["0"] = {
            Color = "#8B5CF6",
            Transparency = 0
        },
        ["50"] = {
            Color = "#6366F1",
            Transparency = 0
        },
        ["100"] = {
            Color = "#06B6D4",
            Transparency = 0
        },
    }, {
        Rotation = 45
    }),
})

--// ===== Celestial Backgrounds + Gold Spin Circle 5 =====
local CelestialFX = {}
do
    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end

    local function round(parent, size, pos)
        local f = mk("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = pos or UDim2.fromScale(0.5, 0.5),
            Size = size, BackgroundTransparency = 1, BorderSizePixel = 0,
        }, parent)
        mk("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
        return f
    end

    -- Find the window's main frame (WindUI keeps it in UIElements.Main)
    local function getMain()
        local ok, m = pcall(function() return Window.UIElements.Main end)
        if ok and typeof(m) == "Instance" then return m end
        return nil
    end

    --// Spin Circle 5 (5 rotating half-arc rings + core). colors = 3 colors
    local function buildSpin(parent, sizeScale, colors, transBase)
        transBase = transBase or 0
        local holder = mk("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(sizeScale, sizeScale), SizeConstraint = Enum.SizeConstraint.RelativeYY,
            BackgroundTransparency = 1, BorderSizePixel = 0,
        }, parent)
        local arc = NumberSequence.new({
            NumberSequenceKeypoint.new(0, transBase), NumberSequenceKeypoint.new(0.5, transBase),
            NumberSequenceKeypoint.new(0.501, 1), NumberSequenceKeypoint.new(1, 1),
        })
        local ringColors = { colors[1], colors[2], colors[3], colors[1], colors[2] }
        local sizes = { 0.96, 0.80, 0.64, 0.48, 0.32 }
        local speeds = { 120, -180, 240, -300, 360 }
        local grads = {}
        for i = 1, 5 do
            local r = round(holder, UDim2.fromScale(sizes[i], sizes[i]))
            local st = mk("UIStroke", { Thickness = i == 1 and 3 or 2, Color = ringColors[i] }, r)
            grads[i] = mk("UIGradient", { Transparency = arc, Rotation = (i - 1) * 60 }, st)
        end
        local core = round(holder, UDim2.fromScale(0.16, 0.16))
        core.BackgroundTransparency = transBase
        core.BackgroundColor3 = colors[2]
        return holder, function(t)
            for i, g in ipairs(grads) do g.Rotation = (t * speeds[i] + (i - 1) * 60) % 360 end
            local c = 0.16 + 0.03 * math.sin(t * 6)
            core.Size = UDim2.fromScale(c, c)
        end
    end

    local GOLD = { Color3.fromRGB(255, 200, 70), Color3.fromRGB(255, 236, 160), Color3.fromRGB(235, 150, 30) }
    local ORANGE = { Color3.fromRGB(255, 140, 30), Color3.fromRGB(255, 190, 90), Color3.fromRGB(230, 90, 10) }

    --// Image backgrounds (embedded, written to the executor workspace on first use)
    local IMAGES = {
        ["Solar System"] = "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",
        ["Rocket"] = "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",
        ["Bokeh"] = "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",
        ["Waves"] = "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",
        ["Prism"] = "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",
        ["Stardust"] = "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",
        ["Spin Circle 5"] = "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAA0JCgwKCA0MCwwPDg0QFCIWFBISFCkdHxgiMSszMjArLy42PE1CNjlJOi4vQ1xESVBSV1dXNEFfZl5UZU1VV1P/2wBDAQ4PDxQSFCcWFidTNy83U1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1P/wAARCAD8AcADASIAAhEBAxEB/8QAGwAAAwEBAQEBAAAAAAAAAAAAAwQFAgEGAAf/xABAEAACAQMDAgQDBgUCAwkBAQABAgMABBESITEFQRMiUWEUcYEyQpGhscEGI1LR4WLwJDOiFSVDU3JzgrLxkmP/xAAYAQADAQEAAAAAAAAAAAAAAAAAAQIDBP/EACMRAAMBAAIDAAIDAQEAAAAAAAABEQIhMQMSQSJREzJhQoH/2gAMAwEAAhEDEQA/APz6uk5OTX36VytiT6u18dzsMV0CgDld9q+xtXQOCRkUDPl5xsM7ZPavq7javgDSGcrW5QegO29dAx2/GuhCdqYHNIA5yazRvBOOKwy4A9e9MUOAbZ22r7TvR4IwqM7/AEFY5Py71SRJxQTsK0+FAHfvX2dKknntQmY+tU3EI4a5X1dwNvzrMo+FdArqg5yK7jegDaithcjIHFYBoi5yNgfnVoZwitjfHrWlTO9d8I+lMTBg771oqMggbV9up5+tdJGfLnHvSACRvxXxznOMfKjMuRsK+ERNS0MBjaskYNHYYGKxpzmpBg67jO9aK+grUaZODtmmIxj2ruN6KYypwRvXwQnO3HNAjAWuqBqAYkLncgZIren0rSwsx4obKSMIMttVWyj1Oo9TQbSxkkbyxs3uBXoOl9Kdp0BwCTvuPKO5rHe0aZRy6tj8BFtwD+e9eenTGa/QLiy127YyNYJTK7ZHGK8rdWGtzpKIe6M2MGsvHtfSmjz+nfFfAVUbpczfYUP/AOlg36UvJayQtiRGQ/6hiurOkzJpiyRlmCqN/nQyMUwy/wBIrIjLDABzWlM/oALsWPasHJJ9TTk8egCMcjn50uy6djS7KAkVlu+Bj2orJjtX3hkjilBgQN6Kq7VzwyDiilNCb7GiDSBnn2rSqe1ZXOqjkELTyqDZgpj60M7GtO2NhWO3sabQqcNfVytbY75qGMRr6u1ykSdxW1XNcUZpiGPPJ2FNIDKxFiNq6yKI9tiT60SRzpwo29aEQabRaM4rughsHmtCtaKUAEfxNEiBLAYriqSeKfsLYySjAB9qXQIyq4hOBuPWkipL5J5q1fBYrmSNSMcGpc6rGvlOSeaSYaBNvsTxWMYz2rhyCK6csBtsO9XTM4TqrJGTt+dECZGRXWBJzgDAGwFEGCI32roqnfWyxrYqF06498d/Nih9TtVtboJGCFZFYZOeR/fNRRwWiHNddfNtxWVBo6RkkZHvVDBKmTRkXT2zRo4RyfXjNaEJJ2G9GWOA9w3lzit6sjFbZNOAMFj29q1HHlxwfYVpfgvUVeMBsjJHritKnkK6Buee4qjNbCQqI6+lhS3h2Pnx+FDgJNqiQiITLbD3ru3b8KySScZNfKMHcbUmgR3QZ5TiPGT90bCtyWTIMkA9qNEpCMwODjY1lZJQCsnmUd6zXY9KCpjA5rJGTgCmnQEZTfNZWIk8VZkFjiZ4lmjJEiHcj8jQ/BeWTgsxPYc1Y6NbHxcMPI/lwe9UL3pz2WAEC6xn5/OufXkjhss3khQdOA3nbH+ldz/YVRt44Vj1QwJ8yNbHfHfb8q6zxQjMz4wSQoGW/wAfX8KUn6lnaJAi/wCrzH+35VH5aL4RR0s+SzFsZAxuB+1Uemy+FPq20ehI2rynxbyMDI5I+eao9OnZJVIP09ajWGkUnT3N2fDskdnygHkFeWmCJOxkcEk/ZLcVc6lKV6PCy8429q8TcSNqNR48th0ihJGH+xhxj1DH8s0FvEAKZbH9JPb5f4qU0hzRYbqQYGskeh3FdOfGzN6Q4ttHIcMgVsZOnb/H6UxD01IUaU5bAyoxjJ7Vvp8olcBlIJ4xuPwqz1CVDb+CETUhxkfuaequCVOzxckLayx9aGIQxAPPr6VeeFJDpcYY8EDf/P60u/T3jYZwVO4I4NbZa+inJLlsn1eRS3vjasNaSRsBLnOMAHsKrXOVB309tI71PubvxIQoYB04z6UU1mUCCrFuQCT7UN4PGJ0kbe9LtI7tufwpm180ZwRqquyXoXmj8JiMbihNL5e+qiTklu+fWuC3OkNzmjroxAk4yNjkc+lfAkgjApgWx5NaEaKpJ3NTSoK6d/avs19KxJrOstjPYYpRgKd966BmvsV1RvvSEbiUB/McD5UwPNuNgaW4NFVyKpAMgKEAznPO3FcEQZdvxrCEmm4AoTzce1OorKEnj01pGJGknYcU9LamSPUOMUsItEeaTZTTQOMoG8wOPaqcHUobOIiCL+aR9tu1SyMttX2kHtUNUmn08rysWY7neshgVG3m7k18EOrB49qLHHgYJHyq0iWwcgGhcIBjOT60LHvVDwNUZI/A0o0ZUmqahKZxBtTFvAZp0RQTkjigKMV7P+F+nKkbTyAeIAAAfU/4qN69VS8qsl/xHB4E/Tozsyxeb56if3rvXrMtaWN0BsYzGx9wSR+R/Khdevhe9RUov8uLyhv6t+a9J0VrfqvTJLKQbheD6dmB/wB/nXO9vMbNUk6eFCgUSNsOMnjat3tu9pdyQyDDIxU/ShhSR71utCZl5C0hAJ5qj0+IykIZlXWO54qdCjs2pfXmqNvHJAwOVpNP4C/0sP0A2tsZjIDqGxz2qaNVqwZPtDgimJuoyzQ6JG44pMTFtjxWa9vpbnw4JjpOCQe5FAld2Pm8wPrR/BWX7B39KA8MkbEEEits6SIYMIQwJo4jIG4OPWjQxBoAc7jiqVkkUMReTzAcD3rRuKoSzSdHCTHg7aq+khkjAVgcEYNU4bq3juB40Oc75zW5Ghu3xCwGPuttWUdom/hFELIBjcGq9r0/xMTTKBqwVQbA/P2/WmYOnhxll3zsPWnoFMTF53/ljkY7/vUb0+kGV9Yn4EiHW/lC4OTtijT3vxFm4RyZEGxPJGKB1W5eYagNManZBU6KUqdQNT/F9Y1snzMSxyM0sVJqhPEC5ZfstuKEIt9xmtRRi8anIqvYKS60qluasdLgy+ceVdzWW2oXlF+/TPR4V9Af1ryF3HvxXuLtAOmxoeU+19a8nfQOshVhgio8Tg2iIyZOMUW3hJcDb604tsc1uOHwzk811rgwZRt7cWdt8SSNS9vekfiHabIJp6O6j8Ao+/8AelYkHnI3BPFXV2LOW+Cl05Ybk4KhZB2PB+X9qNexeBFpYZzWI7OSO0MiqVyeSO1BmuzK3hM2dsAk8+x/vXJvl8HVnPqRbqJgS2Mg+tSZISz74X9q9NIg0lSuVPY7Y9vnUu6tjHJvnQeGxz/mrzu8C0iJNGY5Co3xtkcU1YSCBirxqcn7Xce1MrZNM4CqSKoWvRy5zgADkngU/ZIzeWxCK0iuJCFB+oo81itquX2HYd6qSCKxizEupuNVRr66MrZc571ab0jKRiNzP2UUi7EnfNNyRhmJwcHjND8MAHtVLINih3roGK26gHauAUALadq+C1o4rowBnIz6etQOGD6V8u9aIzxXwUimEDwEBsnj9aOsmRtilENFRsYqWVllG3uhGCr7g/lRmjjlyVwV74pBXVvuniupcvFGVUge+KmM19v2NPYhcEDANAmiCHGKbs7qWRdDhSueTtgV9eKGb+WDpx3q8ucEaS7RLkO2RQMktlsmnljG9Yki8MnAp8mbGbFoikgmkYMwAXH711oY29fnjvSK5DZpxZTkBgQcd60WlIzN5Bm3UEaWJNer6W5FjOwJ1ZY5+leatzify874zXpOm6n6dpBJ8RWBz2O4Fc/nfERt4kQun2huYZmIzpG1VP4TZor5B2ywJ9sZxTP8LqiCEPpyxJfPb0rNlEbPq8kJBUCZ+R2xXP5NWo1yuid/GEeevTkD7Wk7f+kVHEDOQPyr2P8AE8EUogudOmSTIx/pGMZ968u677V0+KPKZGuAQCwHGfwplrqOSMKqkMKXKDOTXUdY2zpGRWpByRiDvQ9ZLYyOcbmjSSiUHI+VB8LvS9RpmkdsgjkVQtrlX8koH1pDHcAD5VteM582eMVLxS0yxHZLNkwkas5xXZbOWBs+HkehoNvM0SLIDgk16G0vUuEVZhq9+DU8ro0RAe1OtXQHc8elOpYFmDtkeuO9XksYi4IOx4yP7UeW3PhHQVOOMDAqX5VIP1RKjmkizjCgDfPp6/Kpt1fGeQAZ0jgfvTfU9SARrsCMmpCxssnm70YX0jWf0UIUNzbSIecUg1u0JxjI71RtpRAwONu9MOiXKgJjVWumjDOWmSoYS3lIz6UVLEBsyHSvp3qtDbpCoC8nlv7VqZI7cAzEj0jUeY/P0rn1v9HQkAgtoUAKxqBnGX3J+WdjVSzgZ5FLBggGSCCAan/Ht/4IWIeqjLfid6xDNK0wcuxI3yTmstJso9NOgaBF51Ahj/v3qJNDMD5g5A76Tj8qo3dwx6emk4LZyRUFTIr5VmB9QcUvHlsU4D+BE2cxqcb5Gx/KgPZ+YsrZ/wBJ5FOC6fw/5yrIPU7MPrzWzEJIw0bEn+k8/wCa6uV2ZSnl7yTwZCAp/StWvUHXGmMbHvvmqr9OWaXVIPL60B7NI3woCgd6fsmXnOlyVJ7oy9LCud3PrxXnZJVWQ4YE+lOXLERLGjEgdqUhsJJpMDJzS4yuS2x+zf4mMnR5l7nfPv8AT9PlVRemZgxJ4mSMnR+GaZ6X0kW0avOQi877Gnri9jhDeFIqqRg5Ga5XrngVICQxQ6tSNpTu2+fkKQvOojdcYUbBRwP805e3Akby7IBgfP1/CotzGHyVAwPSt/Hiqmetcww16ujToLZO5J7UhPpLkitsuluKA+775xntXQm/pm8/oGxydt6z901sgAkjasMapMmAHXue9ZHFFkXAB23GdqHipY4KOCDWcUfnmu6N9hUpUuGUHlJNaJBUDBz3okSqzYYkbHj1r5oSNxvTeRzgEq7mtgV8FI2qhNbLBb2uca3JJ+VJ8EwTiPmpp7cSoCB5qJdWgt7sBf8AlyKHQ+1GhOG4prlUIfQWssEPi4JT1FN27wXk726FlXTkMRvn0pqG5bwDETlCc49anXFoyTl4zpB7is03eTRrg5d2oizo396SdGWq8BUqFk2Pc+tfTWmsDQQa1Rk0Ro4i7ABeaa6tH4V1Gn3hEob50/023UXmJBjSuoZ4pfqg8W8diCNICjJyT86y9r5J+htTNE7VSG8Q4AG2/evRdGYNbrEGXWCNs++agQgqxUDO1Wf4c800iuNSBMnHIwRuKjy0fjhQsYRbRYK6pCdh6n+wpvqEi3UInKhLqBtMmO4O2a7PEEIfUDKMAY4bPBoDDxLldRzrQq4zzgjvXN3mmy7PuvxtcdNtXiGoRAl8dgcb15NhlsDk17brUXwvRGztLIVXH9K84/KvFgfzB866vA36Eahy5ga3l0SDJwDt3BGaUcEnck16frVkXtLW7QZVowrEdiP8fpUDRhuAfnWvj375TM9ZjAAEqMnjYCiLuODnvRBFqpmGyZ98betX0JCqxnUM9/UVQihjCAqFY+9ESzjH2tR+uKcgsEYeVip7atwaz1tGmRKaNm+5jG2MU3YrpGGO36VmUPC5SQYIr4M8ihVckAYxVKIpNnoLSceHzkDmqUN5G6ospUqowMCvO2oZYd87mjSymBUVTgtvt/v51z7S0+C/hSvelpcqXgYOecd6hXFg8ZwVww74pyO7kjwyuapwXcV0AJ1ye5HNT+WAR5eONmyrZ1A/jVO2gCqFAJzyR3PpViSwiJJj3ONiEG4+lLPC1rFrQ5c7KcfZ96nXkoxS4lFqdCnMo5POj2+fvSqsJchtz2Jrjr5jkZPv2rUcRJyBtVJrIQ+Fv6UaGIgke1EddMYPcnFPzx4unxtuNvpQ2mI+eIyWqAehpdbZIxk7mqWgmAUjOCtxEg4YHNPDWQlF0hMsoB+zmtXjCPCpt8qaYeGmw3qfLu2WNavagLHJsO0iAf8AiY2/1f5oYtzIpVzj0bHFdjjaSQaQc5q4EWNcyeXb7q7k1za1Oim/hDt+jNIw2Zh8sD8adZ7bpcepQrSfkKLd3PhRtg/+rfP0rzl1K8z55b9KaT32Q0Fu+r3FzITqIA/KsrcC4UxnzE78c/7FIGKWRwMVuJWhnBXJIOcmtZlKInlsaMDEeH2xgY/L/fvUwl0lx2zV6VMSAoNgNj6Dkft+FSupoGlYgYDeYfXeljfIPNJs+WlYmgNG7nyjPyphIXkkVRyTT6SJb4QNpAO+P3rV6YvUi/DOOQaw8eB2q31BlKiSMAg8+49ajuraj3oy2xMWYUPBpkpWdFVSSeRvtWlbFdK54FZxigKFTnIp2Jda78UmgPanbZxjHFaJj9j5rfDasbUx1iIm4iA4EQ/U0VoGIVeSy6vkKN1SPVLCf/8AMfqahtPSB8oHfL/3bYt38wz+FKiQBfeqN/C7dGtWUZCMc47ZqVPA8LgMOQGHuKWHwDYQytyDxW1uWKkHvSuDWwDinEFNlywGe1NQXBEYXkjjNKomTR0jwdqYDlmJLm/OgY8m7Y2G9b6hbvLeKkCeRYwCx4G55PrWekal6hMoJw8R1D8MVRupfh0ZEx4jKAD6eprn5Xk47G+VCBcabd2i0liPtY7/AD/tVL+GARcSt3EefnuNqnzxhUJznnPzql/DhAmuCeBCf1FHkUQsstuSrRkDICxkg/Klp3/45cDSuGGPTcCqGMyDbOY0pG+TReJj+kn/AKhXG9fDdL6WuqxLdWvguAVZ8HJxvg8H1rw190+SyuND7qT5Xxz/AJ9q9T/Ebt/2SNBIInByPkalWN4bqBrW7AfI8rNXT428qmTV4GdDJ0IxH/lvgj5g7/tXnmgGo4r18CK/8PuJF1aUJXHzP7151o/Odqfgco98grW0DyYOdI3bFO3MiwRKFQByNl7KK7bLpQn1O9LTZlcse9at8kQRkZnYliSfU0a1uHgYFTj27Vvwfau+CR2pvSKWWUWxfQEqBqA2Hv6UjFlGFMWRMcmBtmiNDm4bA5O1Y+84NEh6PLRqp+6B/f8AegXTBpiPTYfSnEGJM+/70jKpZ+Mk1ktxlQ5G4zpO1Mx5VwVO/bFAVAcahuO9PRRZZGXtuQK0flF6woWshRgpON9sdjRnuoJgUOT/AKqVizhieQp/t/ehLCwOV3rDhjhqeyDtqQhgfSuJbYphAy87GmEAcAkcjI2pWDJMpEkojXgfrVd4Q8pakbKIG7bIz5jz9T+1U3ypCDlu9D0SzrJiMVM6kpVkdThl4PpVqWM/D47gVN6gNdoGI8wOM0e0EnQEbmeHUBg8Ee9D+F1NljgUTpxU2zAHJVzkV9raSaaP+hsAe1U9FnGlS2T+UPN/VQYLyd5wJGJVtsntRGiUPlgWHasMwUg4+Qp8CgExNLqUggtsfY//ALSSQRxtmRgT/TVeclixXbUA34ipdxGRIxI5OaFv4KNg5rtV8scYHvSgk1Pk5PzrToc8VlYzqqqVChkPbpyTjG3sf8ik76PyIcbjI/f96bgQ+Edtgf2/xQ7uMtAxG4U747bVOXyEJtsNHiMey4H1pKYMzHPzNU1jIh+ZzSboSx2roy+SGjtoniQyRMeBkUu8Y0D1G1O2QKzjbkEUOSMkuMcb0XkUJpj3r7w/am/D2zX3h1VJgjb2yM2CBvQ5bBg5wKbijLDKnBFGOdiwORWpkTEtpFH2TtWxEwySOKqiRSp4oUjBk3A3QtmlQNTTECNRsNO/vzR5l+KliUA50AClhH4hJJ+wpNP2mY2DHctGCD6b1Dc5K7GZA1tYxjuhORyGGf7Gp/VIgzwkDbwh+pqmjx3UB8VedgMnbcb/AJ0O/hj0x5Y5XKZ+X/7UZfPJT6ILW5RirKQw7VwR71dmgU3JkLAkhdicdhWLizWTDqNJ9t6tMUJSxZGe9HMDRSFH+0pwaIyrayxPqzgnbHfFaldgviS5Lnc+5prV1BNcH3SRnqcwA3ERP6Ux1hvCuCw/oUfKl+iPm4uXJIJRx+lG6rvqJ9APzrP/ALbD4ITqBbhfvFsflTXRCEa49dBH5ikJHOtj+fpTXTG0uwGNTqFXPqSKnT/EpdnrLI+NcAekS/liluqri6Q/6Dn/APqnujwrFfshOyx4JNI3dwl91LTCp0IMF/bO5rjeW3Uapzg71zD2Ug7CVf0NTLi2CRxTJyy5OOxFVr+LKBGGQ75wfTHHzpW7ULbRpnJQON+ea3zr4TB6w36CwPJjb/7GpiW+p8AbkHaqnSQH6WIzw0TD/qNJxJLb3sWB51bOOxGKE4nABi2yhwO1BFmx7U874mkCL5NRxj0oWZgSArVXsCQKOzIkTUNtQpmfp5eYsi4V8N8s0FZ2+IjDHADZP0qjN4hEZjBJxpI/SpbYxaLpbhgdPem16cA+rv60OGVwd1Ix600kspOSMiodKCr0/UAQpVuRSsvSJAc6fwpxZ3GyqR2FKy3UmrDFh86gSoNOmP3WmYrHwjuADjvz+FDSRv6s19Z3Bl8RyeWwM+gFJ0fI4bL+WVCkE96Ctu6nBB2plZSUOM5FLyy6TGBtqYAn2pLkSbOXiFLZmORkgV8bkmMR2yF5dIz6LtQ+pSjwvCzkk5oMcxt+nsVOHdwpI9McVaGb6fkSqxPIzv8AWqbNruELDSVG9T7UqEI5kwOPuj0+dOqJGKlgSdOM4ob5Ex98aOeRtUe92tyvbOfyp8zBsxYOpMH6VLuZtZZDjCk4pvnojCgvY27MJZIZMSofsf1DFbtT4l+T94qSfyoFjdpBduz7A7ZHb/eKDHcNFerKh5JB9xmhqs0K7xliQvI5oYsnZs6fxrXi5vZADyooaXR+JeIjzLuDUMdY2bTMYGgnSMaqBJYeKNhnA7c0w8+lQO+BkZpae4IGA/0BwBSJVAHo+fUfMVkdGfV/ivmuJdBfWQo71lLqQHOvNUqPkfi6d4KDWNs7CpllEtxa3II+3LIuoU3c3p/7NnbUdQQ49v8AeaS6SyxdJjwN2YknPqcftVInkX6bbfEWzKQNcbaTvXZOlMOx/CgWt0YOr3KjKiQkgE4z3H60xLctVu3geXxyDj6cyyqcUtfW5iVzjkGmreVnnGScAZpHqMx1Fck5H71StBgYIDJArY9q6YCO1YsrhkjZCdgdvrTDy4+0armiRDimwuxGaPHOeCM0ikL6cgVsNiuxo50wtxcxqzKiENwSTtS6vK23O2APatXEZYawD70DSSB8qhoB6BpMkAA6hg+YVShJ0x9iqY9e+aj22qPQwUEA75GdqclnYErke21ZulqFW3ty0Q8OVGPOnODyP7VuaOSZCJV0DcnVscn/APKkW4d8aQS3tVS3lufhHy+shwAHOf1qXl/sKYuIwxEiSq2wGB7bVoCVgAuaIJ/KS9r5Qd2jPH0osU1u+4lC+zjFUm0uR1E+5DC9t1kUHyswz2NCS2a8vZVdj4aN5jn8qP1d9F3b8fYJyDnatpOtn02WcLk6sn57Cj/Q7EOnL4L3IXga/wBqB1G5JvkB/oHf2NM2+lLcvnLSbk/Op96BJPGyg6sb/KgQaJ45QdURJPODTNsY0vIAqMB4ig5OamRwzZOlGI8RWGPambeKdLjU0UgHilgSp4qGhlu46oZbqZUdkDNg4/SrVpbx2sbgNj7zO/yzv7D+9eQVtMzBtiXyM7V6Xqis9tKgOzkAkegArHyKF55G2khuIInjYSRsRpYHg8V3qAtxbSgIniYO/JGd/ptULoVwU8aF/sAq49iGA/T9KuvY/EyTfzQoYgYxkjAxWfQz7pa56eo9Ym/U0CBpRd2ySnzI4KtzkU5EiWeiJZNQwQc/Og3LD4+3XA8svP0q00B28EiXcvhKuknIFLT3RhQlkJx7cUzfSs2p491B82O3+KAZwQFnjVgy8+1NAkS0lBZWkbPvV5LhTgmVAAdWdzkf7NSrqw8GESBtaHuO1N2a+MsYkB8NUCnHffajcfKBDL3Wg6Vw/uNqKkkrAHWgz2zvRXhtI4TkZCj60GWzEaq6the5Paoo6MBZ8kjcfOsa5oSVkTI9cZrMZkiz5++CKR6jf3cD4YAwtwQcGhZYUoSXSx2zkABgMqD3pbpTr8KzSDbUT/v8akm5FycABM89yfrVG1lWGLw3yN8gjG1LSiGVI5I8ZGMYOctSd9MrkBPLp7+9cSMzRppZsHPA9zXI7E3cccoYfZxv7bUsxdgKzPtHk/dGD71tIhIVDu2BuABVAWaLGVldNPoozQ/ChhB0OMfLemtpIKZ8KKDzyTYBxsV9KI9yjABbgKo+f9qGbaK4YNJJI3oAABXZenRIhZGcY7ZzS9kANpQZGYS5XAGrffel1mjMuNeSfb2oU7LHEI1LElgSzAgACgNOiKQi+cjGr29qtfsZm4kJMcgA3xn8K46Mp3BA537Zr61AlkEbHAJGKLcObjqNwR9nXwTitG0iQ3T7nTKikam4x60VJo16rIzHKkY2PsKF5o4isEIXVy/O3samXQkWUuSSfUDapSWmNnppJoXJ1EoSe+2KCFVyWVRISc7HNRouorpHihSfbmtjqMYBMUbBvUHFJYEVpIbifH8tSo4BoS9OZgzPKEGd99hXLW4uioMuw7Ab7e9GmfxMFpduy0owovfx+F0adVOsHhh8xS/T4wOmRKXBbUfLnc4J7U11Nx/2XcKOAAPzWpyRrHNauo+zqX5jB3/WhJCojMzz/wAQmNfKBLp432//ACqs0AH3snjaokcqj+IyzsEXxmJJ7VeuIgc/8QwHtW2uJBZYnNILZHII1EYGKmSSeISTydqfnt4kjDtIWHoKV8FmGUVAvbUN6rKBsSB0mjGfONS5xXzRPG2o6d6yy99qokIGUA4ULk+laW3t2JKkZ7ilviNS8DHfFJxXLRzc8HvW8MKWobMuCoUDFBn6ekLgyYGRnauW3VQHw4IX2NNTTRXcYAbjepbaZUTXBOkRChEIO1J4wRnkVcl0eESANhwPSkIzGxI5JNKglBiyPwyuCNeSMU9arI9tJpXCh1wfbfNJIjySllwFG2asWs6R2zBtlXFRH2acAwum2kCbbio9xcw+LIBsU2wPvHvV+AxXFsZIxpD4OD86gWkCS9WkEmNKMxIPffahMGhBnZrpS6kZU4PtT09w56PJAVQpqBzjcbih9SdJepMYt1QaWPbNJ3NwdDQhTnVkn2o7J6Dq3/DxqM/ZHHypC4fSdRzwOPmaq9JUSxzauUgOM/KpN6B4bAHJwOPnStcGMRyIhk3PkGT71QjvCfBj8T/mjI8vH51JUAtcemkfqKcgi/mWmcdv/sahpFJnfFE0+QdWl8cY+teskjMm4A8ux/AV5CBdDgY3yP3r3FrPFG0om21AYA+QrLy/14Kz2QLNAl9Jt2P6iql3fyQXd8FVTodSpIzyRn9aSSNheyMAcEHG3uKoSdOluLi60LlZcYYnbIwahFPs2Zi8rFu0jqB6DIpe9c/Ho2QVMmxFU06ekZd55FwWLBQPWpnUHiN3bhckBs5xviqTgjTkpMxQ4b9dq+udJsrVsYzq/Wjpom2Rl1RjzFgfU4okVqt1YxITgqW4+dC0qAqlyixmNotQI33rcN0iIFVDpHvRzYpbTwDOQxIIJ7Y/zWGuOnQZwWdhsQoqm0+gpie4RojpDZYgDNHuppPh5lYZXB3pWTquhVMdshzuC2+N6TuuoXFwVR3CoWHkUYpQKehTU2TpOCc5oF0IXjMc7IF553FBt5pHS4t3JKrCCPnig2tgftyHYj7NDU5EnWfaemR/ZRpD77Cvj1K3iGIraJPc719f2GYSyLhk3wO4pR7Fo7NJy255HoDTST7ALP1a5eMiOULGeyDFTbjqEyeGiysi4zgGsSIVfVHt6ilL3eUbjYYqvRBSxZX8kYDP475+8G2/Sg33WLg3AEEsiqOzYNTo5po9PncAds9q2XU3AJAJPOaS8aT6H7cFa2kmu4g911EoucaAMZ+oqzA9rbR6o5bdV75fUf1rzrOssbRKoGQTkUg5JjfJwfnWbxWP4ekuOr28rtGA7qPvK2FJqTNfyjZVQL/STk0gSYLZdWctuBX1laz9QnITBPcs2AK0WUlyFRT6fM81xC5jiCCVFYgYO5/waFPJJ8RMY30ZJJNNpZpZqo8YSMrh2K8AgHH61HmnKSsozxufw/tQkvguQnx1yrldbPn1JFakEkj6TI7+zGjWiwTOrFgGOwU1Ug6Y05LIQqf1Gq/FCI622Blvwp+26dKSrsgC8gHvX01sYrlYmYMp3yPSqkl+iJhVB29aTf6GgTQyhASFGecGjwxAMC759qSN2721zJsCiDT7ZocV2kciKpaRiRk42Wp56AF1IyJaznmOVzv6HVx+VBRm1jTlmExAH/wpuRRLayo2XVmbCA9wcjFI2Vw8bSxxEapcFWPoef0pLoRL6zH4d7jG7Rhzj1PNPQSu9rGpJOFxnNI9cJ+NhHcRIPzNbsLgBQpOAMfSujP9SPo1HKNW+ZAexNYmuBG2U2PpmhdPieaOTRuwbAFMJYAOxuGO1Umu2MBCzXE4BGr5bU3JDGBxiufybUEwtyKQkmc5yx3odb4ESVlKjY8Vx5A+Mfa9aLNZYGVNK6Sp3BrZOmMgzCfK5/pGadJaF1AOQyhgfUGkYfsSe604w1RW3/t/vU3mBOChHJhFPrWHgDSB48ChKcRhSeKIk6Dl1GKIiqxtH8NNI4rM9wFtZBndhgUs93H2DMflStxIZlK6SBjG5ocFyGh6rJHB4QbSvr60vHcGGQyc6s8/Ol2j0jzb+4rqxSTRuyBtEYBdgNl7CsizazbSyMeWLUrJKJZS2MAnPyo0nTrpbVZzrEEhIVsbNSngMDjBApN/oIXOhSERX++f5DAE/KlEIYgZVvmKZ6CB/OhzvLGygkZpBLeWKUrkh1JB+lTeRwdcCGASGGPSzFQwzyMf3pyHDSJGlukjHGnzYzSV/bztBbqgLRFS/wBScfoBW7VbgINSnC/ZaoeuSkuB5miVC5sIM+7Nn9aqz9SFraxukMQldQcnLEfjUu+E80g8OMHxFVzj1IyaWuYr2VQDGdOMCk3n6NJnsbXqC3MKyxYUHbAG6nuDQrmSaN/F1u0Z2dc7j3Fed6VNdWk2kwOyvgMMHHz+denUmUny7E8mocoxO6uAlsFDbOwTUN8hs70vdq3x7qlv4sKAJud9hyK31OzeBYlzs8ysqZyRjn9RT7QRROZmQsW5wanf9QXZOs8pem3YErPCc6uQRxVGxt3UFcBR7Nk0n46HrcBK6AEKjA9c4r50vGumfxAka7am8q/5+lQ1wivoze28QYHWfEAyG1bj3oclqssEE0wCSup1YGM77H61mFwvUYwWVhpIJKYHHvzXbybxlZxJsm41cvnkiqzw+QYn1G08KEvBKykDOAxINTIpPF06wA4I3HeqLMZUYHO45pGOPMyqBvnFdCILlo4iu5tf/lfsKxHeljgHfsKxDFO80jup3Qig2dsElDO3HI9KWlwPPbKCia5IwTn9aJOVt4WhkAdmGCD2rTdSjgQqibnv+1JSXKStqbOe9ZRsqkq9XwmBT7J7Gp7WzuSe/NXru3Se3/lSAsDnBrnToY/CbxkyTtv2rVa4FCNHF5MONuM+lckgYNk9u9XupQQ/DxmJRlDjI7isdL6cb2QmQhYI92JPPtT9qqKQWi6dNB04XjMiqwwFJ8xzSlzY/DMpd1cNuQO1MdX6h8XepHbn/homwP8AWfX5Vnqt1E01uY3VmCnUOfTY1C06mP4IsjXVyqAZycAelFiheB3J2IBAx2Paj24jXEi9+Aex9KYhbMuSCSa6ItIzrTFZJLu0tgjr5mXUdeCalgzTrq1bnivQdbQR3GsjIYDb2xiosWG0qBpGcVmspNlVtIb6Dbst94sg2VTgt616lLtVXQxyp22/apkkCu9uRnTFuN9q4ImM7yO3kxhVHArLX5FpQLfowOpPMp4YUisTurtqwEUsc1Yt3jRSsuPDPOe1CvoYY7SR4jkPgZxtyKFqcAycyGPplzq+8F/evrOIRpGW3OV3z3JovVv5VrIrEDIG2fnS5uYsxrDJrACknGN6Pa/+iM3tzHbajJnQpUKqnfJAOfpz9BSPUC1tOjx8t5xvsMnG3tkVjqz+INt/MP8A6CudUfLW49EQf9Rq0iWLXz/Ez686dKAHPY5NCgGtWIORGNieSM/5rU5/n3P0H50JCYLcE8Tjb2w3+K1XRBT6JfR2jyrJsT5lbtnHFOyTLcxK+MB98VItxC1jOr4EgOVJG/FHinxbxqOQP3pNc0pfoK0SqdWdh60pNIpPlFdmlODk7Um8o4FWmwaQ0isR60NrUHdvzNKG5f8Aq2oq3DOuAadZmEKxQxuQ+SR2FMKifCRM7YVRgn0qW2Qcls4PqaceRRZgZ5bjNSxhGa0HDO59hmhSXKIPIhHzwKXDayBjb0p2xgWa5RZB5T2FNZbE2kCludKgKoOVG5BNKtNIT9o/QYqkIERj5RjftmpXUYfClzjZtwat4gjcTyNMQpb3NWbQqnTOoBsbouw2z5ql2UTrHpK5Zj65Pt/v3rHUCYbl4Bk+EdLY7nvWT/JwrpHoOk38RtW6fcj/AIWTBUn7jetduekLY3DpdkeFLETHL2zyD/v1rz9rclHWNmyG+yT2Nek+Ke//AIelgfLPbeaMnnHOP1H4Vm1GUuRKCzjQ5WaMn2kFFnSGGFnKqzsNIwQd6gSz+GcOgz+dNdJi+NuC2CsSbuf0A9zTeLzQWvh6Wztvi7G3xpyqlTn5n+9PXNmkNjKzsNlOKR8QE8gAe+MUj1GR2tmk1MIs4UE8n1qPWulXgt2aCTp0bZ1ADSVUZP8AvGKFh0bMVq4x3aMmvLz3ptrXTrYZcbqTkYB/vQF6kHH252OP6j+9LXjoLUPXR38srSooGtSBgnSPf9qYHU/hYsTNCD/7oY/lmvJ2d1H8DLkZOrGg8mkLi7zukQUD3FC8aono9VL1Vby88bUBHAulR6k8n8KZsutG9hEYnjt5tRBDjAI7EHj6V4q1uWZmB2z6VtZSGbBKjPHP5Vq8LomnvH6U8j+I1zqk/qxRJknUl5IQz/8AmRbj/wDk/sa8ba9Uu7U4jkdUHYbqfoat2PX2jcG4zIsvmbT27bA/Ss3llpm54LpyZYrlZJMEFANJA+R3oQa4ijPxRJZtJUnHGNqsrd2PUVCCVCf6SNLfnWn6UGGmNzp7RyDUB+PH0pKXkdJMdxGdjWoEHxZYHI5H401N0MoNTQuo/qiOofgd/wA6HFbsjfy3V2x9n7Lfga1/Ekdtr4NOU+7vQWu4dX2QfXelFLRSNqUqwHcYqbLIwY9qfomhLsrPfRR5CqpB7d6Se4WR8RjFcuLZYenQXDNmWYny+g7UojFSWU4PbFJZUqLo/EJmOF470y8rRgErt6Hk1iSX+YjfZMiByO2TRVgabBcYNS/2OnFuQw06QM0v1DqBtuntBAcM/lJHvz+W1MTRpBC0mksF5A5rzl/MrzBEJIAzgjfJqOAY1Zx6l8TG2fKKJNZC41Mu0i1Qjt1+BhMY3CjOKGRNBGzJHG4P2g4OQPYjir1PQlLklWM4YNGTg7Ec7/7/AGq7asqAbZPyrz/StuoJqAChjkfjXqo7qKPSAob9qSbg4B6kwkkKFdvepvT7YIjs6jUW2z29KvXItrk+eQq2NsdqFD04eKDrPhAZ1Y5obGjCRyCPLIdJ4NZmVowBim5uoLGQqqCON6UDm4mZpvKmOBS9WOi0fUI0kMMkLGTPlIXVn05pq6jm6hGVaCaPG2Swx9d61aW0UvU0mAx4aHb6HH61Ju+r3Ec1zJ5ZUWQ4VuwG21S/GpSfZ2DEyTIQt1ElwoGBIOfrScthEZMmQRg7+RSSKP069+Nhnml1mKMZMYIGv2qZL12ASkW1oUGdtRH9qPRrpBUx64tre3s2KZkYDd2zknNSLt1YZd9JUbAjnG9UGFxewnxsQlsEebJ+tLz28igm4kjnA4yNx+VP2YepJnnBLMDkud61fuRZWONj4ZP/AFGhyuNZY+GAPuk4obXSThVYHyjCitVSGcSSRjk8H0o4llAwrjHoRSY1E4RyO4FcVZJTgscd6r1pNhR8bxRjv7cUHTvTEMOmEHjIobaQ2M71qkFEwfc0wgXG3NCSLO9GjiPrThnRec89jX2olAu/2qLKmZmBrQRQyn3zUwoftYViUagCxG9PWcAW6R14Hap8dyI05yT2NUrO8hbTlMNntQm0U8poFLbuHJHc0p1CyaeEaftpwPWqsnjSXGFVfCzg6jv8xQpMq2OafveA9SXZl47yAxjLgrgH12pPrGZeqXD6QjeIcheMjmq3SVDdYgJ48Slut2gh6jcHOQ8jHjg5rLKXuwf9SUykupzgHBz6V6j+HTJJ1WNUYoDq1H6HtXnlhklTyRs2CF8ozueK9B/Dp09Vj7EA/wD1o8qQYYnY9IN7dXT3SSeGzMqOOWbVyPw543r0dr0yGCJI4o10LwAdh7k9z71TjtohEHZslhuc9vSu6IZ7V5Uf+Wudhy2KzabHYTLqGBIWlGECH7ZPJ9BUb+InLYGNMakhF7ACtda6rFE5SRfEkAwsCnAjHufX2FR7jqZvkYPGI2AJGkkg/jRnL7KbQldTMLsDZvQGnbH4aaMuxYSKd0A/SpV6T8SG9v3pqxYKkjn0BqtrgWew0ziN/GRVUANgd81OVmZFXtvTM3iSxkHyq2W010wmO2LMMEAgUZXAtOAbT/nN6U5GpDsSQFHJNI2r+HLgjZhiqBheSYqNwTkCrYJGhOhbCK8hOw7U5FbPKyhlCHGwLZ/atLbLZ26DIE05wSeVUf3/AGo1pLHJLNMM6EAWP3rPWn8LWQ0vQeow4ZFEgxqwpDbfrXbPqd1CCPHKeHvoLEg/jXrLNyzxk8NCP0rw9yuqeQZ7kbVp/HTLO7wektf4u1eS4iyB96PzflzVAdUsb5o4sxyaweV4x29jXifh07HB59a5I0sMbDJLMRg59Peo14mWmj2tx07XEwt5mUcaGOQPx4pOXpcjIvjws+kaRJERnA4yDz+Neftv4hvICFeQsB2mGcf/ACG9WoP4oHwzDwD4hGFAOVJ+dZzSZVJ8cTXNv4cbLlZNtTBc7e/evntJrc4mRkPuOaY6FNAs8ttPpbuARnPArfVFhMwt7QyYB3AYlc+wqlpp+od8hQyeBBJjLeGAPTaupdNx2r636fdw2wEsDTRZ1AK2GX19azptlbHjPCfSZOPqM0JqQJyblmzC2+xrzV9GrOpxuV5HzIq5dywfDP4dxrYdtBGd/WoUmXfPYAD86MzoTPTWjLHaRJkbKKLCVld158uT+NKw2F3IsarC26jc8cetHhhlspH8UAeXkHIO4qNT1lLRBtl/71YcAyEfmarGJtQwRUOdibqbRnOstt2Go71XS4Z4UbPmIzn1q8/BD8VvFHLrnff0FMTdRQR+HHgDio2uR9TBSQOSBxQS+5OapZTfIwlzcFpRg8HamkuJBHgDJxknFSmkAJYVtrkiIebGrt61q/0Kl/o8g1TOTny15y/Cwi4IB0kEkehql0mfTFJ5sljipd7iRWV84OeKnWbwQny2B6TM0fSbp+wbG3fk1HmIWZXT7LHIq5bRpH0ySNdxq3z32NeefPisOACdjQ1zBIvSFZ3QEkFo8HBxUJbmUOVWSQA7YDGmILl45gTgqRjek8YkYgYxk1OVB6ZzOuTfJPrXDH/MA7ZrSIe1GcBY9+TWiMzAkHibD2FUYETRnGM/nU6NQxz67U14x1ADYVaVF0Mzy74WlxA7nU2wrauFOTXzXBfZaoBUyY4rsc5Db0r4m9d1DOxzSoFN1DkN7VvwgpyO4qfFMQwGdqN8WS2D2qfoxzwlIGeaNARE4IFJO3jQMgOCwrFvclYxHKkgZdhtkUmyisL06mXPv9K3I+q1dw2+nnvUV3OrNHE5+HKg8neh5+gtD/R2C39sf6XFN31s9/cTquAA5Jc8LvUy1jninjk0NgMCBjc7816SBELlpCQurIU7ge/zrB6a0VKgPSrD4dWSN20sPMxGC39qiw3Js5xNGAzK48p4I9K9JddVtYFOggEDfG5NeSbzZHB1AnPbeqXboj2N3PBJ/wARqZLcqGEZPmYkcfKudNu82cjFBGS7aFHYYqbLC0lla3BbEYXwmH9DDkn6Z/D3pboF2b2a9fGE28NfRRwKnx55F5H+J5SRj8UzMc5Y5JoqruN9vUUKUYdg3BY1ku4iKY9g3tW0JMyyGSRmB8ucCmLDLSBdWN+PWl4kH2W2owVoWV145oeeBpliOBTMokJEYxqb0FJdRk1TSFGOljsPaj3d2Ph9KgA4AY1MZmdFABwNs02llRBy3TkYIYEDJFej6c9pHAJ523x9kbmoQCogGd+5pmDzBVxlSdqy0qWg3UZZLhwyoyqcsFH3Vz3/ABprpx/4UDbcnIHpT4iSJiuM5UAmsxQIsYEQwnY0klwWz1PT38SG3Y8hBXlLuIrM/rk16npSYWE58qqc1HvrV5JmVMBSScmtHuGOccsioS7HAAH6U/BpONgT6msjpswUsysB2I4pi1VrePdfMO5oe00Wsg5emJcKTGuhuRtsf7VDnt57W4AKlSCD/v1r2drdoQAx1eoPalOp+DPBJ5M6VJGex9qz9qHqeSmleK6B8wIOxU4Iqr07r0ttJqBSYntKuG+hqRdnxLj0zWFA3BUdyR702kJM/QemfxHFeTrA0ZilbYBjkE/Oqa+DdpqKqw9GA2rwHTGhi+Hnt3ElxG+WRz6dvlXoIb6NpCyM9u+dTRSLkfMGubXfBokO9VW3iTwVeOInzsONvWvHCUTTTMoOkvgbdtqo9fuTPIJNJ8Pw9OT65NSLKTw2mUAENnOfatc8ZpL7h7ZunzxQLKkjAFBw2PSlbqSQKYmznvnc5q3a3MT2sEm2Cg544qP12yWSNrqF0QryqCub1rppeDyjSZuyQeSR+JNUeldSkW2ltnTWufLrGQp71Je28xZDkiiWlvcy3OpUZh94KcE10aX4kp8lTqtwLSxgKSZfOTjYZPep9rdNNbBnOWzufWmLuyimjwzgv90PkaaH03p06kg4aIN5hml49pDadBPIxB05rEPiMWJxhRnc4qvN06Ns+GxU/wBLf3FTZIjEfNkeme9dWd5fRm00Uemf8l8nelJDGSQxo9g2IGztUieUCQ5zmrhmmVF0/BPo2837VMFirFyRlnJ3PYmiLOxsHIznV+1fWivhXk1AcjPehoETmjYKPVOaJbWckyMRk75x607IoWRiR3z8xWo+oJApGnHoBWSLZuDp6iIeI2lsb0vcWUTtiNtx3pk34dQCu5rXhhMttk1fRJOitDGPNso/Osyac7CmbiXXsKAAO9OhwBYnishtOx5rrtjO9BySeaaExPvREHvQq6c524pCGAragV3NFj0oMt3odvlua28eTsce57VQBlfHmBGPTNZa4w3NJOxU+9M2dlJdedjoiHLn9qTiHRqNmuF0K3lXJAPr/sU7YmGA50+JKPvEbL8hXIenCQAQArGOXPLVQg6ei5zkqvOeKzeqVIcS9bLMoyx5ZtzXJTPONTvpizjzHSKb1RRjVpwBsAB+lI9SBMJkuX07ZWMHZPn6ms6viHz9Prm0+Ht2klcAgZCDt6Z96ixysZXydiKqXjNKp1cCFdI7Z0ipEWBcb+o/Wnlt9hoqKXayfzktLsMntx+gxTH8OD4dblh6AY9KTZjFpQ7aVFOdOdWSUr97AJHetcLime+SDPhy2Rk5NaiEaR+Y6m7CnhYIJJS++Tt7VMmjaGUrng/jV2cgjEqHXqByD3p+HE1qQ23Y0nGdWx4Na8wzGDnPIHeofI0dl/mEKowgPbvW442VCm5BOaZtbfMJbB1dhTkMBUFuGGw9ql9lpk42yhct9og7elN9LYGJywGxAB/OtyxbYxS8AEGVJOM5A9Kes1DTjKUt1pAY5JJApxlwSAcrnvUZnDgjsabhkZsAuT7mpaK9j1Ni+lM54B/OkpJ1jlcyP3xitWr6UO/apHUJA1zIWJxk4xSeauSVrk9BZXsLAoTlfSl+saNQMZGMbivPRzugJU5rD3khdnZsk9jULHNRbKUUmnfIrrXSs2kHIPNTrO9RSRIAQaahjjmmzFsO+9XBUWtrdEvpWlj1RgELqGxzSt1B4T6lyV+7n09DV10QJxlh61NuMuSh2U+nY00iXCbY2Blm+Kd1EWryrnc1Ru5SyhVLHAyc/rUM3U/TrhjFxndTwaOLhL/VJOQr44zwKx1jT1WUtJLgJeXIkRAnbtQ7Sfw31OuUJ3I4pWQojAKwb5HaiRykoyNnSe2atf6Seu6ZerFAiIrPGM45G2fWqck9tcwOS0gGkgoW/D515izUQ24WN9yPssTin4rmO3TJjUfPzVyNx8G3wnPJECcHNUOh3ywzsoWNvEGBqbGDUe6ZFuPICFJyCBj8q+hd0uFkWNCV7muh8oy+nrZBHIdXn8UE52B/2Kn3bxQxjx7kIOdLbH8qILi6nhRvHWM428NRn8TSl1EzjMkslwRySckVis8ml4EW6rCQxVHKg4BAxSM/UWnAEcehQckk5NUzpXKxjGNt1xn6UjNHGzElB/8AGtMxPol8/R+2lDW+pTzUq53nY8jNMQvHFEQMjG+KVZ1EhLhiD6V1LyJmLzBm3YLauCMijJOrYAwMbUrrWSMqmwrgjIG1X2CHpQHQgkbikEh0HVIct2FFVZCMCuMujdjk0QbCQBfFDOMj0rd0+T5TgCgB88VmZjp2pPsQCR8E0N5xp2r5hqPm4PpQJAAKYjDyFjXQ5U4PbsaFkg19zTJOAVtOd65kV9nFIYzG4HFfGXJAXk+tAjR5Wwo/xTkarH5UGuTuTwKLANpaxIyvMwkzwq8U/GrTY1YCjhewpWKPRyd+aOJDEp7E9zUNXspf4VY5RHhc5Nbe9OAgJ396ifEnO2ck/jXbhlEWqQ5k7AHAX/NS38Q5+ylNOIGLudUo47hfl6mpk0jyBpJm0INtTHj5epr53CxRSOcgL9SaQvpJJtLtso2CjgVKzRtjh6tBsrRyOAMas4/KllINypU5U4IP1pDTmm7TZQTsF/vVLMJtH+oNouAT95QRTfSnDK/zFRb6d5p/NsFGAPSmulXBTXk8Cts9EaHLicrOAFypOCR2pa4jWbfv+tZd8ynfvXzNpNMECSHS2CNq3GhE23et6tQxmuRFxLgjjv2qGh0pwFVTA7bCmolVhvUxZFRPfvXwvNG4P0pwpMfliXVsc0tPbAfOsrdK3mJr5bl5Xxwo7mgoX8MqcMSMVuHImADbZpn4cTjUWIHrzS4jaNwKXAmiyZSiHf7lSbiVmnb5047+Q57LUy4ciV9J2J3ptE5ZiWVkyNxisN5gSGyo7+tfMNXNZbYaVqEjRs0AuBhqdtZTGfK3NTirKRn0zRY2I71cM3Su98GGjDavXGxpYvnNKeLXwlxtSkFRLqY/nE+uDSCjDDO2ODVi4jS4iKtz2PpUuSJsFDs6fgRUtFU5/wAt87HfYU7aXCKwLINxU2ZshXHIOCKLG2hV7jJqdJMEy1L1SFYing6m9QcfnS1tfSXrOjSLEo7E5JqTK+TjtX1tkOx9qz9FDT2ZXeECRQkms98HiiNA+nLPv7d6lJcTLOQpHuMc07HfZB8QBT7UerFR6zkWPUJS2V4KntTi3sOAEkfPpwajowkI0jHtisTRMWyBv6UoFK0tyGPm1gn3zSzS740kr7UFEKKhlLYzznimovBccH6mqWRUACjnSFIPpTAthglt/T1ohjj9B86IkixqV59KpZCiXhkMCuxFGXzHjGa5LIn3eaWa4AU5O9V0KjjuEGBzSUzk0IXDavX51pnDAbYqkxBIztWJGyazr0isM4Jqh0y5ApeQnVg9qNkZ33oD7E4pCbMEV8BXMmiIM06SCNFjgLDU3lX1Pei2kStqZhkg7Vv7bnVwO1JsDq7jRHso70dF0rgcVxFAWtZ2pIDofRsOfX0rDyZHcknauqBoz3rg8sZcfa9fSh8jPmfwBqbHiH/poALSZyfx7f5rDkl2z2rreW3GO/NJIDTTBtA7KMV9M4aEgUuK7901pOBU4BvTtpGGRts8Un3qhZnGr5VmxoTulL3DketFtIyFkHfAr496Jbcv8q0QmAMhWY59a08mobc0GTeVvnXRQARJGHaieOQN6ATisMSaKEDPOT3rUbk9s0tTkR0oCOaBoYt01HBBBNNyqI4ie9LQSMGLZ3r6SZ2O5pMpG47rQgANFWfxXAYYHtU88/WmIj+tIKVmCmMe4qbNHmZtIpvJ0CgPu5obJSAGMAb0tMuDtTs2wpN981KKZhWNb3NDramrRLZtRtvQWfSa2WNLSEk0yUMJLk0OcjXkc4ocfNdu9owe4NQyibIcsdsZFFQnSNtqzLuqsecmtJ/y/rUDBlCXJ7UxGQu5OxFCf7X1rPekMJNIA4MZ3xXEWSb50MbsKo2gAXimIPawNGFZ+1NvOhwARmk5pGVdjSTSMXzmgCpLIHIBokZ0LkCpkLsSMnPzpoSMxIJ29qaAPJcE4GN6y0pK9hWI/tV2caRkU0IESWzvQip71lnYtzWgTQB94ZHeslyNuKIzHFBl3G9SM54hY71rO1CTeUCt45qkxG1GRmvmjzW1GBWjVCFfD3raDHainivsChgf/9k=",
    }

    local function b64decode(s)
        local ok, res = pcall(function()
            if crypt and crypt.base64decode then return crypt.base64decode(s) end
            if crypt and crypt.base64 and crypt.base64.decode then return crypt.base64.decode(s) end
            if base64_decode then return base64_decode(s) end
            if base64 and base64.decode then return base64.decode(s) end
        end)
        if ok and res then return res end
        local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local lut = {}
        for i = 1, #chars do lut[chars:byte(i)] = i - 1 end
        local out, n = {}, 0
        local buf, bits = 0, 0
        for i = 1, #s do
            local v = lut[s:byte(i)]
            if v then
                buf = buf * 64 + v
                bits += 6
                if bits >= 8 then
                    bits -= 8
                    local div = 2 ^ bits
                    local byte = math.floor(buf / div)
                    buf = buf - byte * div
                    n += 1
                    out[n] = string.char(byte)
                end
            end
        end
        return table.concat(out)
    end

    local assetCache = {}
    local function getImage(name)
        if assetCache[name] then return assetCache[name] end
        local ok, id = pcall(function()
            local folder = "CelestialGodverseY"
            if not isfolder(folder) then makefolder(folder) end
            local path = folder .. "/bg_" .. name:gsub("%s", "_") .. ".jpg"
            if not isfile(path) then writefile(path, b64decode(IMAGES[name])) end
            return (getcustomasset or getsynasset)(path)
        end)
        if ok and id then assetCache[name] = id return id end
        return nil
    end

    CelestialFX.Visibility = 0.5   -- 0 = hidden, 1 = fully visible

    local Backgrounds = {}
    for name in pairs(IMAGES) do
        Backgrounds[name] = function(root)
            local img = mk("ImageLabel", {
                Name = "BgImage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1 - CelestialFX.Visibility, Active = false,
            }, root)
            local id = getImage(name)
            if id then img.Image = id else
                pcall(function() WindUI:Notify({ Title = "Background", Content = "Your executor can't load custom images.", Duration = 4, Icon = "x" }) end)
            end
            CelestialFX.Image = img
            if name == "Waves" then
                local _, spinUpd = buildSpin(root, 0.9, ORANGE, 0.5)
                return function(t) spinUpd(t) end
            end
            return function() end
        end
    end

    function CelestialFX:SetVisibility(v)
        CelestialFX.Visibility = v
        if CelestialFX.Image and CelestialFX.Image.Parent then CelestialFX.Image.ImageTransparency = 1 - v end
    end

    CelestialFX.Names = { "None", "Spin Circle 5", "Stardust", "Prism", "Waves", "Bokeh", "Rocket", "Solar System" }

    local root, conn
    function CelestialFX:Set(name)
        if conn then conn:Disconnect() conn = nil end
        if root then root:Destroy() root = nil end
        if name == "None" or not Backgrounds[name] then return end
        local main = getMain()
        if not main then return end
        root = mk("Frame", {
            Name = "CelestialBackground", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, ClipsDescendants = true, Active = false, ZIndex = 1,
        }, main)
        pcall(function() mk("UICorner", { CornerRadius = UDim.new(0, 16) }, root) end)
        local update = Backgrounds[name](root)
        local t = 0
        conn = RunService.Heartbeat:Connect(function(dt)
            if not root or not root.Parent then return end
            t += dt
            update(t, dt)
        end)
    end

    --// Gold Spin Circle 5 icon in the header (top-left of the window)
    function CelestialFX:HeaderIcon()
        local main = getMain()
        if not main then return end
        local old = main:FindFirstChild("CelestialHeaderIcon")
        if old then old:Destroy() end
        local holder = mk("Frame", {
            Name = "CelestialHeaderIcon", Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(40, 40),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 50, Active = false,
        }, main)
        local ring, upd = buildSpin(holder, 1, GOLD, 0)
        ring.SizeConstraint = Enum.SizeConstraint.RelativeXY
        local t = 0
        task.spawn(function()
            while holder.Parent do
                t += RunService.Heartbeat:Wait()
                upd(t)
            end
        end)
    end

    --// Remove the "N" logo everywhere and put the gold Spin Circle 5 on the open button too
    local function findGui()
        local main = getMain()
        return main and main:FindFirstAncestorOfClass("ScreenGui")
    end

    function CelestialFX:Cleanup()
        local gui = findGui()
        if not gui then return end
        for _, d in ipairs(gui:GetDescendants()) do
            if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and typeof(d.Image) == "string" and d.Image:find("105519970633948") then
                d.ImageTransparency = 1
            end
            if d:IsA("TextLabel") and d.Text == "Celestial GodverseY" and not d:IsDescendantOf(getMain()) then
                local btn = d.Parent
                -- open button: small pill; skip the big window title
                if btn and btn.AbsoluteSize.X < 260 and btn.AbsoluteSize.Y < 80 and not btn:FindFirstChild("CelestialOpenIcon", true) then
                    local holder = mk("Frame", {
                        Name = "CelestialOpenIcon", Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 8, 0.5, 0), BackgroundTransparency = 1, ZIndex = 50, Active = false,
                    }, btn)
                    local ring, upd = buildSpin(holder, 1, GOLD, 0)
                    ring.SizeConstraint = Enum.SizeConstraint.RelativeXY
                    local t = 0
                    task.spawn(function()
                        while holder.Parent do t += RunService.Heartbeat:Wait() upd(t) end
                    end)
                end
            end
        end
    end
end

task.defer(function()
    pcall(function() CelestialFX:Set("Spin Circle 5") end)
    for _ = 1, 8 do
        pcall(function() CelestialFX:Cleanup() end)
        task.wait(0.5)
    end
end)

local Tabs = {
    About    = Window:Section({ Title = "loc:About", Opened = true }),
    Features = Window:Section({ Title = "loc:Features", Opened = true }),
    System   = Window:Section({ Title = "loc:System", Opened = true }),
}

local TabHandles = {
    Info = Tabs.About:Tab({
        Title = "loc:Information", Icon = "badge-info", Desc = "loc:InformationDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Main = Tabs.Features:Tab({
        Title = "loc:Main", Icon = "house", Desc = "loc:MainDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),
 
    Server = Tabs.Features:Tab({
        Title = "loc:Server", Icon = "server", Desc = "loc:ServerDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Player = Tabs.Features:Tab({
        Title = "loc:Player", Icon = "user", Desc = "loc:PlayerDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Visual = Tabs.Features:Tab({
        Title = "loc:Visual", Icon = "eye", Desc = "loc:VisualDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Teleport = Tabs.Features:Tab({
        Title = "loc:Teleport", Icon = "map", Desc = "loc:TeleportDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Settings = Tabs.System:Tab({
        Title = "loc:Settings", Icon = "settings", Desc = "loc:SettingsDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

}

local Sections = {
    AdminPanel = TabHandles.Main:Section({
        Title = "Admin Panel", Desc = "Show Admin Panel Plus.", Icon = "code", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Fling = TabHandles.Main:Section({
        Title = "Fling", Desc = "Launch targets using physics.", Icon = "zap", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Camlock = TabHandles.Main:Section({
        Title = "Camlock", Desc = "Configure target detection and camera locking settings.", Icon = "crosshair", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    GodMode = TabHandles.Main:Section({
        Title = "God Mode", Desc = "Configure god mode settings and protection options.", Icon = "infinity", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    GetTool = TabHandles.Main:Section({
        Title = "Get Tool", Desc = "Claim special tools provided by the script.", Icon = "wrench", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    WallHop = TabHandles.Main:Section({
        Title = "Wall Hop", Desc = "Configure wall hop settings and movement options.", Icon = "brick-wall", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Server = TabHandles.Server:Section({
        Title = "Server", Desc = "Explore server options and manage your connection.", Icon = "server", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Character = TabHandles.Player:Section({
        Title = "Character", Desc = "Enhance your character with unrestricted movement abilities.", Icon = "user-round", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    WalkSpeed = TabHandles.Player:Section({
        Title = "Walk Speed", Desc = "Move faster with enhanced walking speed.", Icon = "footprints", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    JumpPower = TabHandles.Player:Section({
        Title = "Jump Power", Desc = "Reach greater heights with enhanced jumping power.", Icon = "arrow-up-from-line", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Swim = TabHandles.Player:Section({
        Title = "Swim", Desc = "Swim freely through the water.", Icon = "waves", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Fly = TabHandles.Player:Section({
        Title = "Fly", Desc = "Take flight and explore the world freely.", Icon = "wind", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Gravity = TabHandles.Player:Section({
        Title = "Gravity", Desc = "Adjust gravity settings and control fall speed.", Icon = "replace", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Tracer = TabHandles.Visual:Section({
        Title = "Tracer Settingsr", Desc = "Customize tracer lines and their visual behavior.", Icon = "crosshair", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    EspPlayer = TabHandles.Visual:Section({
        Title = "Esp Player", Desc = "Track players and reveal their presence across the map.", Icon = "users", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    EspModel = TabHandles.Visual:Section({
        Title = "Esp Model", Desc = "Detect and highlight objects throughout the environment.", Icon = "box", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    EspNPC = TabHandles.Visual:Section({
        Title = "Esp NPC", Desc = "Locate and highlight NPCs around the world.", Icon = "bot", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Teleport = TabHandles.Teleport:Section({
        Title = "Teleport", Desc = "Manage teleport options and location settings.", Icon = "map-pinned", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Language = TabHandles.Settings:Section({
        Title = "loc:Language", Desc = "Switch between different languages.", Icon = "settings", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
    Config = TabHandles.Settings:Section({
        Title = "Config", Desc = "Manage your configurations.", Icon = "folder-cog", Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold,TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false
    }),
}

Window:SelectTab(1)

TabHandles.Info:Paragraph({
    Title = "Celestial GodverseY",
    Desc = "Owner: Luffy\nFounder: Yadsan\nAdmin: Victor and Yash\n\nJoin Celestial Syndicate Team :)",
    Buttons = { {
        Title = "Copy Discord link",
        Icon = "link",
        Callback = function()
            pcall(setclipboard, "https://discord.gg/zEeSMmdaaQ")
            WindUI:Notify({ Title = "Discord", Content = "Link copied!", Duration = 3, Icon = "check" })
        end,
    } },
})

Sections.AdminPanel:Toggle({
    Title = "Admin Panel FX",
    Desc = "Small, thin admin panels floating in front of you.",
    Icon = "terminal",
    Flag = "AdminPanelFX",
    Value = false,
    Callback = Main.adToggle,
})

Sections.AdminPanel:Slider({
    Title = "Admin Panel Count",
    Desc = "How many panels to show.",
    Flag = "AdminPanelCount",
    Step = 1,
    Value = { Min = 1, Max = 8, Default = Main.adCount },
    Callback = function(v)
        Main.adCount = math.floor(v)
        Main.adRebuild()
    end,
})

Sections.AdminPanel:Colorpicker({
    Title = "Admin Panel Color",
    Desc = "Change the panel glass color.",
    Flag = "AdminPanelColor",
    Default = Main.adColor,
    Transparency = 0,
    Locked = false,
    Callback = function(c)
        Main.adColor = c
        Main.adRebuild()
    end,
})

Sections.Fling:Toggle({
    Title = "Fling Plus",
    Desc = "Unleash an invisible, powerful fling aura.",
    Flag = "FlingPlus",
    Icon = "zap",
    Value = false,
    Callback = function(on)
        Main.flOn = on
        if not on and not Main.flAuto then Main.flEnd(true) end
        Main.flSync()
    end,
})

Sections.Fling:Slider({
    Title = "Fling Power",
    Desc = "Adjust the strength of the fling effect.",
    Flag = "FlingPower",
    Step = 1,
    Value = { Min = 1, Max = 1000000000, Default = 10000 },
    Callback = function(v) Main.flForce = v end,
})

Main.flDrop = Sections.Fling:Dropdown({
    Title = "Select Target",
    Desc = "Choose a target from the player list.",
    Flag = "SelectTarget",
    Values = Main.names(),
    Multi = false,
    AllowNone = true,
    Callback = function(o) Main.flName = type(o) == "table" and o[1] or o end,
})

Sections.Fling:Button({
    Title = "Fling Target",
    Desc = "Start flinging the selected target.",
    Locked = false,
    Callback = function() Main.flFollow(Main.flTime) end,
})

Sections.Fling:Slider({
    Title = "Hold Duration",
    Desc = "Set how long to maintain the target follow.",
    Flag = "HoldDuration",
    Step = 0.1,
    Value = { Min = 1, Max = 10, Default = 1.5 },
    Callback = function(v) Main.flTime = v end,
})

Sections.Fling:Toggle({
    Title = "Auto Fling Target",
    Desc = "Automatically follow and fling targets.",
    Flag = "AutoFlingTarget",
    Icon = "crosshair",
    Value = false,
    Callback = function(on)
        Main.flAuto = on
        Main.flWatch(on)
        if not on then Main.flEnd(true) end
    end,
})

Sections.Camlock:Button({
    Title = "Switch Target",
    Desc = "Switch to the next available target.",
    Callback = function()
        if Main.camOn then Main.camTarget = Main.camNext() end
    end,
})

Sections.Camlock:Toggle({
    Title = "Camlock",
    Desc = "Automatically detect and lock onto suitable targets.",
    Flag = "Camlock",
    Value = false,
    Callback = Main.camToggle,
})

Sections.Camlock:Toggle({
    Title = "FOV Check",
    Desc = "Only lock onto targets within the FOV circle.",
    Flag = "CamlockFov",
    Value = false,
    Callback = function(on)
        Main.camFov = on
        Main.camUpdateFov()
    end,
})

Sections.Camlock:Slider({
    Title = "FOV Radius",
    Desc = "Adjust the FOV circle size in pixels.",
    Flag = "CamlockFovSize",
    Step = 5,
    Value = { Min = 30, Max = 500, Default = 150 },
    Callback = function(v)
        Main.camRadius = tonumber(v) or 150
        Main.camUpdateFov()
    end,
})

Sections.Camlock:Toggle({
    Title = "Quick Toggle Button",
    Desc = "Show a quick toggle button on screen.",
    Flag = "CamlockQuickBtn",
    Value = false,
    Callback = function(on)
        Main.camQuick = on
        Main.camShow(Main.camFrame, on)
    end,
})

Sections.Camlock:Toggle({
    Title = "Switch Target Button",
    Desc = "Show an on-screen button to switch targets.",
    Flag = "CamlockSwitchBtn",
    Value = false,
    Callback = function(on)
        Main.camSwitch = on
        Main.camShow(Main.camSFrame, on)
    end,
})

Sections.Camlock:Input({
    Title = "Button Scale",
    Desc = "Set the size of the on-screen buttons.",
    Flag = "CamUIScale",
    Placeholder = "1",
    Value = "1",
    Callback = function(v)
        Main.camScale = tonumber(v) or 1
        Main.camResize()
    end,
})

Sections.Camlock:Input({
    Title = "Lock Smoothness",
    Desc = "Adjust how smoothly the camera tracks its target.",
    Flag = "CamSmooth",
    Placeholder = "1",
    Value = "1",
    Callback = function(v) Main.camSmooth = math.clamp(tonumber(v) or 1, 0.1, 1) end,
})

Sections.Camlock:Input({
    Title = "Camera Height",
    Desc = "Set the camera's vertical offset.",
    Flag = "CamHeight",
    Placeholder = "e.g. 1.5",
    Value = "1.5",
    Callback = function(v) Main.camHeight = tonumber(v) or 1.5 end,
})

Sections.Camlock:Dropdown({
    Title = "Aim Part",
    Desc = "Choose which body part to target.",
    Flag = "KillerAimPart",
    Values = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" },
    Value = "Head",
    Callback = function(v) Main.camPart = v end,
})

Sections.GodMode:Dropdown({
    Title = "God Mode Type",
    Desc = "Choose your preferred god mode method.",
    Flag = "GodModeType",
    Values = { "Undead", "Inf Health" },
    Value = { "Undead" },
    Multi = true,
    AllowNone = false,
    Callback = function(o)
        table.clear(Main.godSel)
        for _, n in ipairs(type(o) == "table" and o or { o }) do Main.godSel[n] = true end
        if Main.godOn then Main.godSet(true) end
    end,
})

Sections.GodMode:Toggle({
    Title = "God Mode",
    Desc = "Enable or disable god mode.",
    Flag = "GodMode",
    Icon = "shield",
    Value = false,
    Callback = Main.godSet,
})

Sections.GetTool:Toggle({
    Title = "Auto Get Tool",
    Desc = "Automatically get back the tools you picked up after you die.",
    Icon = "refresh-cw",
    Flag = "AutoGetTool",
    Value = false,
    Callback = function(on) Main.toolAuto = on end,
})

Sections.GetTool:Button({
    Title = "Get Teleport Tool",
    Desc = "Get a tool for quick teleportation.",
    Icon = "map-pin",
    Callback = function() Main.toolTeleport:Give() end,
})

Sections.GetTool:Button({
    Title = "Get Animation Tool",
    Desc = "Get a tool to play animations.",
    Icon = "sparkles",
    Callback = function() Main.toolAnim:Give() end,
})

Sections.WallHop:Input({
    Title = "Wall Hop Distance",
    Desc = "Set how close you must be to a wall to wall hop.",
    Flag = "WallHopDistance",
    Value = "0.5",
    Placeholder = "Enter distance...",
    Callback = function(v) Main.hopMargin = math.max(tonumber(v) or Main.hopMargin, 0) end,
})

Sections.WallHop:Toggle({
    Title = "Auto Wall Hop",
    Desc = "Enable or disable auto wall hop.",
    Flag = "AutoWallHop",
    Icon = "arrow-up",
    Value = false,
    Callback = function(on)
        Main.hopOn = on
        Main.listen("WallHop", on, RunService.Heartbeat, Main.hopStep)
    end,
})

Main.srvStatus = Sections.Server:Paragraph({
    Title = "Server Status",
    Desc = Main.srvText(),
})

Sections.Server:Input({
    Title = "Server ID",
    Desc = "Enter the server ID (JobId) you want to join.",
    Flag = "ServerId",
    Value = "",
    InputIcon = "hash",
    Type = "Input",
    Placeholder = "Nhập ID server...",
    Callback = function(v) Main.srvId = (v:gsub("%s", "")) end,
})

Sections.Server:Button({
    Title = "Copy Server ID",
    Desc = "Copy the current server ID to your clipboard.",
    Locked = false,
    Callback = function() setclipboard(game.JobId) end,
})

Sections.Server:Button({
    Title = "Join Server",
    Desc = "Join the server with the entered ID.",
    Locked = false,
    Callback = function() Main.srvJoin(Main.srvId) end,
})

Sections.Server:Button({
    Title = "Server Hop",
    Desc = "Jump to another public server.",
    Locked = false,
    Callback = Main.srvHop,
})

Sections.Server:Button({
    Title = "Rejoin",
    Desc = "Rejoin the current server.",
    Locked = false,
    Callback = Main.srvRejoin,
})

Sections.Server:Input({
    Title = "Auto Wait Time",
    Desc = "Minutes to wait before auto hop / auto rejoin.",
    Flag = "AutoWaitMinutes",
    Value = tostring(Main.srvMinutes),
    InputIcon = "timer",
    Type = "Input",
    Placeholder = "Nhập số phút...",
    Callback = function(v) Main.srvMinutes = Main.num(v) or Main.srvMinutes end,
})

Sections.Server:Toggle({
    Title = "Auto Hop",
    Desc = "Automatically server hop after the wait time.",
    Flag = "AutoHop",
    Icon = "shuffle",
    Value = false,
    Callback = function(on) Main.srvAuto("Hop", on) end,
})

Sections.Server:Toggle({
    Title = "Auto Rejoin",
    Desc = "Automatically rejoin after the wait time.",
    Flag = "AutoRejoin",
    Icon = "refresh-cw",
    Value = false,
    Callback = function(on) Main.srvAuto("Rejoin", on) end,
})

Sections.Character:Toggle({
    Title = "Noclip",
    Desc = "Walk through walls and objects.",
    Flag = "Noclip",
    Icon = "ghost",
    Value = false,
    Callback = function(on) Main.mvNoclip = on end,
})

Sections.Character:Toggle({
    Title = "Inf Jump",
    Desc = "Jump again and again in mid-air.",
    Flag = "InfJump",
    Icon = "chevrons-up",
    Value = false,
    Callback = function(on) Main.mvInfJump = on end,
})

for _, r in ipairs({
    { sec = Sections.WalkSpeed, rec = Main.mvProps.Walk, flag = "WalkSpeed", ph = "Nhập tốc độ...",
      inTitle = "Walk Speed Value", inDesc = "Set your walking speed.", inFlag = "WalkSpeedValue",
      title = "Walk Speed", desc = "Enable custom walking speed.", icon = "footprints" },
    { sec = Sections.JumpPower, rec = Main.mvProps.Jump, flag = "JumpPower", ph = "Nhập lực nhảy...",
      inTitle = "Jump Power Value", inDesc = "Set your jump power.", inFlag = "JumpPowerValue",
      title = "Jump Power", desc = "Enable custom jump power.", icon = "arrow-up" },
    { sec = Sections.Swim, rec = Main.mvGlide.Swim, flag = "Swim", ph = "Nhập tốc độ...", glide = true,
      inTitle = "Swim Speed", inDesc = "Adjust your swimming movement speed.", inFlag = "SwimSpeed",
      title = "Swim", desc = "Swim freely anywhere, even outside water.", icon = "waves" },
    { sec = Sections.Fly, rec = Main.mvGlide.Fly, flag = "Fly", ph = "Nhập tốc độ bay...", glide = true,
      inTitle = "Fly Speed", inDesc = "Adjust your flying speed.", inFlag = "FlySpeed",
      title = "Fly", desc = "Fly toward where your camera looks.", icon = "plane" },
}) do
    r.sec:Input({
        Title = r.inTitle,
        Desc = r.inDesc,
        Flag = r.inFlag,
        Value = tostring(r.rec.Value),
        InputIcon = "gauge",
        Type = "Input",
        Placeholder = r.ph,
        Callback = function(v) r.rec.Value = Main.num(v) or r.rec.Value end,
    })

    r.sec:Toggle({
        Title = r.title,
        Desc = r.desc,
        Flag = r.flag,
        Icon = r.icon,
        Value = false,
        Callback = function(on)
            r.rec.Wanted = on
            if r.glide then Main.glideSync() end
        end,
    })
end

Main.gravLabel = Sections.Gravity:Paragraph({
    Title = "Gravity Status",
    Desc = "Loading...",
})
Main.gravStatus()

Sections.Gravity:Input({
    Title = "Custom Gravity",
    Desc = "Set your own gravity value.",
    Flag = "GravityValue",
    Value = "",
    InputIcon = "arrow-down-to-line",
    Type = "Input",
    Placeholder = "Enter gravity...",
    Callback = function(v)
        local n = tonumber(v)
        if n then Main.gravSet(n) end
    end,
})

Sections.Gravity:Button({
    Title = "Restore Gravity",
    Desc = "Return gravity to the game's original value.",
    Icon = "rotate-ccw",
    Callback = Main.gravRestore,
})

Sections.Tracer:Dropdown({
    Title = "Tracer Mode",
    Desc = "Customize where your tracer lines originate.",
    Flag = "Tracer_Mode",
    Values = { "Bottom", "Center", "Top", "Mouse" },
    Value = "Bottom",
    Multi = false,
    AllowNone = false,
    Callback = function(o) ESP.TracerOrigin = type(o) == "table" and o[1] or o end,
})

for _, e in ipairs({
    { name = "Player", sec = Sections.EspPlayer, icon = "users",
      type = "Choose how players are highlighted across the world.",
      text = "Customize the information displayed above players.",
      color = "Personalize the visual appearance of player ESP.",
      toggle = "Reveal players throughout the entire server." },
    { name = "Model", sec = Sections.EspModel, icon = "box",
      type = "Choose your preferred visualization for world models.",
      text = "Select which model information appears on screen.",
      color = "Customize the highlight color of detected models.",
      toggle = "Reveal non-living models throughout the environment." },
    { name = "NPC", sec = Sections.EspNPC, icon = "eye",
      type = "Choose how NPCs are visually highlighted.",
      text = "Customize the information displayed for NPCs.",
      color = "Personalize the visual appearance of NPC ESP.",
      toggle = "Reveal NPCs and track their presence in the environment." },
}) do
    local obj = Main["esp" .. e.name]
    local flag = e.name .. "_ESP"

    e.sec:Dropdown({
        Title = e.name .. " ESP Type",
        Desc = e.type,
        Flag = flag .. "_Type",
        Values = { "Highlight", "Text", "Box", "Tracer" },
        Value = { "Highlight" },
        Multi = true,
        AllowNone = true,
        Callback = function(o)
            obj.Forms = o
            obj:Refresh()
        end,
    })

    e.sec:Dropdown({
        Title = e.name .. " ESP Text",
        Desc = e.text,
        Flag = flag .. "_Text",
        Values = { "Name", "HP", "Distance" },
        Value = { "Name", "Distance" },
        Multi = true,
        AllowNone = true,
        Callback = function(o)
            obj.TextOptions = o
            obj:Refresh()
        end,
    })

    e.sec:Colorpicker({
        Title = e.name .. " ESP Color",
        Desc = e.color,
        Flag = flag .. "_Color",
        Default = obj.Color,
        Transparency = 0,
        Locked = false,
        Callback = function(c)
            obj.Color = c
            obj:Refresh()
        end,
    })

    e.sec:Toggle({
        Title = e.name .. " ESP",
        Desc = e.toggle,
        Flag = flag,
        Icon = e.icon,
        Value = false,
        Callback = function(on)
            obj.Wanted = on
            obj:Sync()
        end,
    })
end

Main.tpDrop = Sections.Teleport:Dropdown({
    Title = "Select Player",
    Desc = "Choose a player to teleport to.",
    Values = Main.names(),
    AllowNone = true,
    Callback = function(o) Main.tpPlayer = o end,
})

Sections.Teleport:Button({
    Title = "Teleport to Player",
    Desc = "Teleport to the selected player.",
    Icon = "user-round",
    Callback = Main.tpToPlayer,
})

Main.tpPointDrop = Sections.Teleport:Dropdown({
    Title = "Saved Points",
    Desc = "Choose one of your saved points.",
    Values = {},
    AllowNone = true,
    Callback = function(o) Main.tpPoint = o end,
})

Main.freeToggle = Sections.Teleport:Toggle({
    Title = "Set Point Mode",
    Desc = "Free cam: aim the center of the screen to choose a point.",
    Icon = "crosshair",
    Value = false,
    Callback = function(on)
        if on then Main.freeStart() else Main.freeStop() end
    end,
})

Sections.Teleport:Button({
    Title = "Set Point",
    Desc = "Save the aimed point in free cam, or your current position if free cam is off.",
    Icon = "map-pin",
    Callback = Main.tpPick,
})

Sections.Teleport:Button({
    Title = "Teleport to Point",
    Desc = "Teleport to the point selected in Saved Points.",
    Icon = "navigation",
    Callback = Main.tpToPoint,
})

local BackgroundSection = TabHandles.Settings:Section({
    Title = "Background", Desc = "Pick an animated window background.", Icon = "sparkles", Box = true, BoxBorder = true,
    FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = true
})

BackgroundSection:Dropdown({
    Title = "Background",
    Desc = "Spin Circle 5, Stardust, Prism, Waves (orange), Bokeh, Rocket, Solar System.",
    Values = CelestialFX.Names,
    Value = "Spin Circle 5",
    Multi = false,
    AllowNone = false,
    Flag = "CelestialBackground",
    Callback = function(v) CelestialFX:Set(v) end,
})

pcall(function()
    BackgroundSection:Slider({
        Title = "Background Visibility",
        Desc = "Lower it if the image makes the menu hard to read.",
        Value = { Min = 0, Max = 100, Default = 50 },
        Callback = function(v) CelestialFX:SetVisibility(tonumber(v) / 100) end,
    })
end)

LangController:AddDropdown(Sections.Language, {
    Title = "loc:Language",
    Desc = "loc:LanguageDesc",
    Flag = "Language",
})

Sections.Config:Input({
    Title = "Config Name",
    Desc = "Set a name for your configuration.",
    Flag = "ConfigName",
    Placeholder = "Enter config name...",
    Callback = function(v) Main.cfgName = v end,
})

Main.cfgDrop = Sections.Config:Dropdown({
    Title = "Config List",
    Desc = "View and manage saved configurations.",
    Flag = "ConfigList",
    Values = Main.cfgList(),
    Callback = function(v) Main.cfgSel = v end,
})

Sections.Config:Button({
    Title = "Create Config",
    Desc = "Saves your current settings as a new config using the name you typed above.",
    Icon = "file-plus",
    Callback = function() Main.cfgRun("Created", "Name", Main.cfgSave) end,
})

Sections.Config:Button({
    Title = "Load Config",
    Desc = "Applies the settings saved in the selected config.",
    Icon = "folder-open",
    Callback = function() Main.cfgRun("Loaded", "Selected", Main.cfgLoad) end,
})

Sections.Config:Button({
    Title = "Overwrite Config",
    Desc = "Replaces the selected config with your current settings.",
    Icon = "save",
    Callback = function()
        local name = Main.cfgTarget("Selected")
        if not name then return Main.notify("Config", "Select a config first", "x") end

        Window:Dialog({
            Title = "Overwrite Config",
            Content = 'Replace "' .. name .. '" with your current settings?',
            Icon = "save",
            Buttons = {
                { Title = "Cancel", Variant = "Secondary", Callback = function() end },
                { Title = "Overwrite", Variant = "Primary", Callback = function()
                    Main.cfgRun("Overwritten", "Selected", Main.cfgSave)
                end },
            },
        })
    end,
})

Sections.Config:Button({
    Title = "Delete Config",
    Desc = "Permanently deletes the selected config. This can't be undone.",
    Icon = "trash-2",
    Callback = function()
        local name = Main.cfgTarget("Selected")
        if not name then return Main.notify("Config", "Select a config first", "x") end

        Window:Dialog({
            Title = "Delete Config",
            Content = 'Delete "' .. name .. '"? This can\'t be undone.',
            Icon = "trash-2",
            Buttons = {
                { Title = "Cancel", Variant = "Secondary", Callback = function() end },
                { Title = "Delete", Variant = "Primary", Callback = function()
                    Main.cfgRun("Deleted", "Selected", Main.cfgDelete)
                end },
            },
        })
    end,
})

Main.cfgReload()

WindUI:Notify({
    Title = "Celestial GodverseY",
    Content = "Script loaded successfully!",
    Duration = 4,
    Icon = "rocket",
})

WindUI:Notify({
    Title = "Celestial GodverseY",
    Content = "Join Celestial Syndicate Team :) discord.gg/zEeSMmdaaQ",
    Duration = 4,
    Icon = "Yadsan:Discord",
})
