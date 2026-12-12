-- Celestial Godverse | Celestial Syndicate
-- Discord: https://discord.gg/zEeSMmdaaQ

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
local Window

localPlayer.CharacterAdded:Connect(function(c)
    if c:GetAttribute("NaNFake") ~= true then playerCharacter = c end
end)

local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/72msreal-pixel/WindUI/refs/heads/main/Main.luau"))()
local Modules = loadstring(game:HttpGet("https://raw.githubusercontent.com/72msreal-pixel/WindUI/refs/heads/main/Modules.luau"))()
local LangController = Modules:Install(WindUI)

WindUI.Creator.AddIcons("Celestial", {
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
        ChamLimit = 30,
        ChamRecheck = 1,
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
    local drive = localPlayer.Character
    if obj == localPlayer or obj == playerCharacter or obj == drive then return true end
    if typeof(obj) ~= "Instance" then return false end
    return (playerCharacter ~= nil and obj:IsDescendantOf(playerCharacter))
        or (drive ~= nil and obj:IsDescendantOf(drive))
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
        if #List >= self.Config.ChamLimit then break end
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
        local Now = os.clock()

        if C.ChamTarget ~= C.Adornee or Now >= (C.ChamCheck or 0) then
            C.ChamCheck = Now + self.Config.ChamRecheck
            local Signature = C.Humanoid and #C.Adornee:GetChildren() or 0

            if C.ChamTarget ~= C.Adornee or C.ChamSignature ~= Signature then
                C.ChamTarget, C.ChamSignature = C.Adornee, Signature
                self:BuildChams(d)
            end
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
    pcall(old.flipStop, true)
    pcall(old.cut, old.conns)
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
    flipBusy = false, flipLast = 0, flipWait = 0, flipGap = 0.25, flipDist = 12, flipHeight = 6,
    flipAuto = {},
    flipKinds = {
        {
            Key = "Front", Dir = 1, Icon = "rotate-cw",
            Title = "Front Flip", Desc = "Spring forward into a smooth flip.",
            AutoDesc = "Keep flipping forward on repeat.",
        },
        {
            Key = "Back", Dir = -1, Icon = "rotate-ccw",
            Title = "Back Flip", Desc = "Launch backward into a smooth flip.",
            AutoDesc = "Keep flipping backward on repeat.",
        },
    },
    srvId = "", srvMinutes = 30, srvJobs = {}, voidUsers = {},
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
    inpTouches = {}, inpHitch = 0.2, inpDue = nil,
    inpLive = { [Enum.UserInputState.Begin] = true, [Enum.UserInputState.Change] = true },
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
    dcInvite = "https://discord.gg/zEeSMmdaaQ",
    dcCustomBanner = "", -- PASTE the direct image link of your Celestial Godverse banner here (must end in .png/.jpg)
    dcDefBanner = "35981388401406a4b7dffd6f447a64c4",
    dcIcon = "rbxassetid://0", dcIconSize = 48,
    cfgName = "",
    binds = {}, toggles = {}, keyStamp = 0,
    theme = "Dark", themeNames = {},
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

function Main.fake(c)
    return c ~= nil and c:GetAttribute("NaNFake") == true
end

function Main.real()
    if not Main.bpOn then return Main.char() end
    local c, r, h = Main.bpGetReal()
    return c, h, r
end

function Main.ghosting()
    return Main.mvNoclip or Main.flJob ~= nil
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

function Main.first(o)
    return type(o) == "table" and o[1] or o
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
    if not Main.fake(c) and c ~= Main.bpRealChar then task.spawn(Main.toolOnChar, c) end
    task.spawn(Main.glideRespawn, c)
    task.spawn(Main.bpBind, c)
end)
localPlayer.CharacterRemoving:Connect(function(c)
    if not (Main.fake(c) or Main.bpOn) then Main.toolDropAll() end
end)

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

function Main.flLaunch()
    Main.flFollow(Main.flTime)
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

function Main.camCycle()
    if Main.camOn then Main.camTarget = Main.camNext() end
end

function Main.camSyncOriginal(cam, root)
    local ok, ctrl = pcall(function()
        local scripts = localPlayer:FindFirstChild("PlayerScripts")
        local module = scripts and scripts:FindFirstChild("PlayerModule")
        if not module then return end
        Main.camModule = Main.camModule or require(module)
        local cams = Main.camModule:GetCameras()
        return cams and cams.activeCameraController
    end)
    if not (ok and ctrl) then return end

    pcall(function()
        ctrl.lastCameraTransform = cam.CFrame
        ctrl.lastCameraFocus = cam.Focus
        if root then ctrl.lastSubjectPosition = root.Position end
    end)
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

function Main.camStep()
    local cam = Main.cam()
    if not cam or not Main.camOn then return end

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
    Main.camSyncOriginal(cam, root)
end

function Main.camToggle(on)
    Main.camOn = on
    Main.camUpdateQuick()

    RunService:UnbindFromRenderStep("Camlock_SyncRender")
    Main.camRelease()
    if not on then return end

    RunService:BindToRenderStep("Camlock_SyncRender", 250, Main.camStep)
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
            if Main.fake(c) then return end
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
    if parent == nil then return false end
    if parent:IsDescendantOf(localPlayer) then return true end

    for _, c in ipairs({ localPlayer.Character, Main.bpRealChar }) do
        if c and (parent == c or parent:IsDescendantOf(c)) then return true end
    end
    return false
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
        if n % 500 == 0 then task.wait() end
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
    local parent = self.Tool and self.Tool.Parent
    return parent ~= nil and (parent == localPlayer.Character or parent == Main.bpRealChar)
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

    local char, hum, root = Main.char()

    if not (hum and root) or hum.Health <= 0 then return end
    if hum.FloorMaterial ~= Enum.Material.Air then return end
    if now - Main.hopLast < Main.hopCooldown then return end

    if Main.hopChar ~= char then
        Main.hopChar = char
        Main.hopParams.FilterDescendantsInstances = { char, Main.bpRealChar }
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

function Main.flipStop(all)
    Main.listen("FlipRun", false)
    if all then Main.listen("FlipAuto", false) end

    local hum, root = Main.flipHum, Main.flipRoot
    if root and root.Parent then
        root.CFrame = CFrame.new(root.Position) * (Main.flipRot or CFrame.identity)
        root.AssemblyAngularVelocity = Vector3.zero
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(0, math.min(v.Y, 0), 0)
    end
    if hum then
        hum.PlatformStand = Main.flipStand
        if hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end

    Main.flipHum, Main.flipRoot, Main.flipRot = nil, nil, nil
    Main.flipBusy = false
    Main.flipWait = os.clock() + Main.flipGap
end

function Main.flipRun(dir)
    local char, hum, root = Main.char()
    if Main.flipBusy or not (hum and root) or hum.Health <= 0 then return end

    local look = root.CFrame.LookVector
    local face = Vector3.new(look.X, 0, look.Z)
    face = face.Magnitude > 0.01 and face.Unit or Vector3.new(0, 0, -1)

    local jump = math.sqrt(2 * Workspace.Gravity * Main.flipHeight)
    local airtime = 2 * jump / Workspace.Gravity

    local rot = CFrame.lookAt(Vector3.zero, face)
    local axis = rot.RightVector
    local omega = -dir * math.pi * 2 / airtime
    local drift = face * (Main.flipDist * dir / airtime)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.RespectCanCollide = true
    params.FilterDescendantsInstances = { char, Main.bpFakeChar, Main.bpRealChar }
    local reach = math.max(root.Size.Y / 2 + hum.HipHeight, 3) + 0.6

    Main.flipBusy, Main.flipHum, Main.flipRoot, Main.flipRot = true, hum, root, rot
    Main.flipStand = hum.PlatformStand
    hum.PlatformStand = true

    local v = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(drift.X, math.max(v.Y, 0) + jump, drift.Z)

    local angle, started = 0, os.clock()

    Main.listen("FlipRun", true, RunService.Heartbeat, function(dt)
        if hum.Health <= 0 or not root:IsDescendantOf(Workspace) then return Main.flipStop() end

        local now = os.clock() - started
        local vel = root.AssemblyLinearVelocity

        local move = hum.MoveDirection * hum.WalkSpeed
        root.AssemblyLinearVelocity = Vector3.new(drift.X + move.X, vel.Y, drift.Z + move.Z)

        if angle < math.pi * 2 then
            root.AssemblyAngularVelocity = axis * omega
            angle += math.abs(omega) * dt
        else
            root.AssemblyAngularVelocity = Vector3.zero
        end

        local landed = now > airtime * 0.5 and vel.Y <= 1
            and Workspace:Raycast(root.Position, Vector3.new(0, -reach, 0), params) ~= nil

        if landed or now > airtime * 2 + 1 then
            Main.flipStop()
        end
    end)
end

function Main.flipAutoStep()
    if Main.flipBusy or os.clock() < Main.flipWait then return end

    local kinds = Main.flipKinds
    for i = 1, #kinds do
        local idx = (Main.flipLast + i - 1) % #kinds + 1
        if Main.flipAuto[kinds[idx].Key] then
            Main.flipLast = idx
            return Main.flipRun(kinds[idx].Dir)
        end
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

function Main.glideRestore()
    for hum, states in pairs(Main.mvSaved) do
        for s in pairs(states) do
            pcall(hum.SetStateEnabled, hum, s, true)
        end
        Main.mvSaved[hum] = nil
    end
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

    Main.glideRestore()

    local hum = Main.mvHum
    if hum and hum.Parent then
        if cfg.Freeze then hum.AutoRotate = true end
        if cfg.State and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end

    Main.mvHum = nil
end

function Main.glideStart(name, hum, root)
    local cfg = Main.mvGlide[name]
    Main.mvMode, Main.mvHum = name, hum

    Main.mvSaved[hum] = Main.mvSaved[hum] or {}

    for _, s in ipairs(cfg.State and Enum.HumanoidStateType:GetEnumItems() or {}) do
        if s ~= cfg.State and not Main.mvSkip[s] then
            local ok, was = pcall(hum.GetStateEnabled, hum, s)
            if ok and was then
                Main.mvSaved[hum][s] = true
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

    local char, drive = Main.char()
    local _, hum = Main.real()
    if not (drive and hum) then return end

    if not Main.mvMode and next(Main.mvSaved) then Main.glideRestore() end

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

function Main.inpCount()
    local n = 0
    for i in pairs(Main.inpTouches) do
        if Main.inpLive[i.UserInputState] then
            n += 1
        else
            Main.inpTouches[i] = nil
        end
    end
    return n
end

function Main.inpResetControls(module)
    local controls = require(module):GetControls()
    controls:Disable()
    controls:Enable()
end

function Main.inpResetCamera(module)
    local input = require(module.CameraModule.CameraInput)
    input.setInputEnabled(false)
    input.setInputEnabled(true)
end

function Main.inpReset()
    local scripts = localPlayer:FindFirstChild("PlayerScripts")
    local module = scripts and scripts:FindFirstChild("PlayerModule")
    if not module then return end

    for _, step in ipairs({ Main.inpResetControls, Main.inpResetCamera }) do
        pcall(step, module)
    end
end

Main.listen("InputTouchBegan", true, UserInputService.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch then Main.inpTouches[input] = true end
end)

Main.listen("InputTouchEnded", true, UserInputService.InputEnded, function(input)
    Main.inpTouches[input] = nil
end)

Main.listen("InputGuard", true, RunService.Heartbeat, function(dt)
    local now = os.clock()
    if dt > Main.inpHitch then Main.inpDue = now + 0.15 end

    if Main.inpDue and now >= Main.inpDue and Main.inpCount() == 0 then
        Main.inpDue = nil
        Main.inpReset()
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

        self.Connection = self.Source.Signal():Connect(function(o) self:Add(o) end)

        task.spawn(function()
            local n = 0
            for _, o in ipairs(self.Source.Pool(self.Scoped)) do
                if not self.Active then return end
                self:Add(o)
                n += 1
                if n % 300 == 0 then task.wait() end
            end
        end)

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
    local targets = on and getTargets()
    if on then
        Main.fxSaved[key] = Main.fxSnapshot(targets)
    else
        Main.fxSetAll(Main.fxSaved[key])
        Main.fxSaved[key] = nil
    end
    Main.listen(key, on, RunService.Heartbeat, function() Main.fxSetAll(targets) end)
    Main.listen(key .. "Add", on, Lighting.ChildAdded, function() targets = getTargets() end)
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

function Main.voidGuard(key, on)
    local was = next(Main.voidUsers) ~= nil
    Main.voidUsers[key] = on or nil

    local now = next(Main.voidUsers) ~= nil
    if now ~= was then Main.fxOverride("AntiVoid", now, Main.fxTargets.AntiVoid) end
end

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

function Main.fxApply(inst, level)
    for i = 1, level do Main.fxEach[i](inst) end
end

function Main.fxRun(inst, level)
    pcall(Main.fxApply, inst, level)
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
Main.bpFakeChar:SetAttribute("NaNFake", true)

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
    Main.bpFakeHRP.CanCollide = not Main.ghosting()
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
    Main.bpOn = on
    Main.voidGuard("AntiFallDamage", on)
    Main.listen("BypassStep", false)

    local char, hrp, hum = Main.bpGetReal()
    if on then
        if char and hrp and hum then Main.bpEnter(hrp, hum) end
        Main.listen("BypassStep", true, RunService.RenderStepped, Main.bpStep)
    else
        if localPlayer.Character == Main.bpFakeChar and char then Main.bpRestore(char, hum) end
        Main.bpFakeChar.Parent = nil
    end
end

function Main.bpBind(char)
    if Main.fake(char) then return end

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
    Main.voidGuard("AntiFallDamage", false)
    pcall(function()
        if localPlayer.Character == Main.bpFakeChar then Main.bpRestore(Main.bpRealChar, Main.bpRealHum) end
    end)
    pcall(Main.bpFakeChar.Destroy, Main.bpFakeChar)
end

function Main.bpStep()
    local char, hrp, hum = Main.bpGetReal()
    local fh, fhrp = Main.bpFakeHum, Main.bpFakeHRP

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
    local c = Main.dcCustomBanner
    if type(c) == "string" and c:match("%S") then return c end

    if g.banner then return Main.dcCdn("banners", g.id, g.banner, 512) end
    return Main.dcCdn("banners", g.id, Main.dcDefBanner, 512)
end

function Main.dcFetch()
    local code = Main.dcExtract(Main.dcInvite)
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

function Main.keyOf(bind)
    return bind.Ui.Value or bind.Key
end

function Main.rebind(bind, key)
    if bind.Key == key then return end
    bind.Key = key
    Main.keyStamp = os.clock()
    if bind.OnSet then bind.OnSet(key) end

    for name, other in pairs(Main.binds) do
        if other ~= bind and Main.keyOf(other) == key then
            Main.notify("Keybind", key .. " is already used by " .. name, "keyboard")
        end
    end
end

function Main.hotkey(section, name, key, desc, run, onSet)
    local bind = { Key = key, Run = run, OnSet = onSet }
    bind.Ui = section:Keybind({
        Title = name .. " Key",
        Desc = desc,
        Flag = name:gsub("%s", "") .. "Key",
        Value = key,
        Callback = function(v) Main.rebind(bind, v) end,
    })
    Main.binds[name] = bind
end

function Main.hotkeyToggle(section, name, key, desc)
    local toggle = Main.toggles[name]
    Main.hotkey(section, name, key, desc, function() toggle:Set(not toggle.Value) end)
end

function Main.keyPress(code)
    if os.clock() - Main.keyStamp < 0.2 then return end
    for _, bind in pairs(Main.binds) do
        if bind.Run and Main.keyOf(bind) == code.Name then bind.Run() end
    end
end

Main.listen("Hotkeys", true, UserInputService.InputBegan, function(input, typing)
    if not typing and input.UserInputType == Enum.UserInputType.Keyboard then
        task.defer(Main.keyPress, input.KeyCode)
    end
end)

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
    cfg:Save("now")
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

Main.themes = {
    { Name = "Dark", Accent = "#18181b", Dialog = "#18181b",
      Outline = "#FFFFFF", Text = "#FFFFFF", Placeholder = "#999999",
      Background = "#0e0e10", Button = "#52525b", Icon = "#a1a1aa" },
    { Name = "Light", Accent = "#f4f4f5", Dialog = "#f4f4f5",
      Outline = "#000000", Text = "#000000", Placeholder = "#666666",
      Background = "#ffffff", Button = "#e4e4e7", Icon = "#52525b" },
    { Name = "Gray", Accent = "#374151", Dialog = "#374151",
      Outline = "#d1d5db", Text = "#f9fafb", Placeholder = "#9ca3af",
      Background = "#1f2937", Button = "#4b5563", Icon = "#d1d5db" },
    { Name = "Blue", Accent = "#1e40af", Dialog = "#1e3a8a",
      Outline = "#93c5fd", Text = "#f0f9ff", Placeholder = "#60a5fa",
      Background = "#1e293b", Button = "#3b82f6", Icon = "#93c5fd" },
    { Name = "Green", Accent = "#059669", Dialog = "#047857",
      Outline = "#6ee7b7", Text = "#ecfdf5", Placeholder = "#34d399",
      Background = "#064e3b", Button = "#10b981", Icon = "#6ee7b7" },
    { Name = "Purple", Accent = "#7c3aed", Dialog = "#6d28d9",
      Outline = "#c4b5fd", Text = "#faf5ff", Placeholder = "#a78bfa",
      Background = "#581c87", Button = "#8b5cf6", Icon = "#c4b5fd" },
    { Name = "Amoled", Accent = "#0a0a0a", Dialog = "#0a0a0a",
      Outline = "#ffffff", Text = "#ffffff", Placeholder = "#737373",
      Background = "#000000", Button = "#262626", Icon = "#d4d4d4" },
    { Name = "Midnight", Accent = "#14142b", Dialog = "#14142b",
      Outline = "#6366f1", Text = "#e0e7ff", Placeholder = "#818cf8",
      Background = "#0a0a1a", Button = "#4338ca", Icon = "#a5b4fc" },
    { Name = "Ocean", Accent = "#0e7490", Dialog = "#155e75",
      Outline = "#67e8f9", Text = "#ecfeff", Placeholder = "#22d3ee",
      Background = "#083344", Button = "#06b6d4", Icon = "#a5f3fc" },
    { Name = "Aurora", Accent = "#134e4a", Dialog = "#115e59",
      Outline = "#5eead4", Text = "#f0fdfa", Placeholder = "#2dd4bf",
      Background = "#042f2e", Button = "#14b8a6", Icon = "#99f6e4" },
    { Name = "Matcha", Accent = "#3f6212", Dialog = "#365314",
      Outline = "#bef264", Text = "#f7fee7", Placeholder = "#a3e635",
      Background = "#1a2e05", Button = "#65a30d", Icon = "#d9f99d" },
    { Name = "Sunset", Accent = "#c2410c", Dialog = "#9a3412",
      Outline = "#fdba74", Text = "#fff7ed", Placeholder = "#fb923c",
      Background = "#431407", Button = "#ea580c", Icon = "#fed7aa" },
    { Name = "Gold", Accent = "#78350f", Dialog = "#451a03",
      Outline = "#fbbf24", Text = "#fffbeb", Placeholder = "#f59e0b",
      Background = "#1c1003", Button = "#d97706", Icon = "#fde68a" },
    { Name = "Crimson", Accent = "#7f1d1d", Dialog = "#450a0a",
      Outline = "#f87171", Text = "#fef2f2", Placeholder = "#ef4444",
      Background = "#1c0505", Button = "#b91c1c", Icon = "#fca5a5" },
    { Name = "Rose", Accent = "#be123c", Dialog = "#9f1239",
      Outline = "#fda4af", Text = "#fff1f2", Placeholder = "#fb7185",
      Background = "#4c0519", Button = "#e11d48", Icon = "#fecdd3" },
    { Name = "Dracula", Accent = "#44475a", Dialog = "#282a36",
      Outline = "#bd93f9", Text = "#f8f8f2", Placeholder = "#6272a4",
      Background = "#1e1f29", Button = "#6272a4", Icon = "#ff79c6" },
    { Name = "Nord", Accent = "#3b4252", Dialog = "#2e3440",
      Outline = "#88c0d0", Text = "#eceff4", Placeholder = "#81a1c1",
      Background = "#242933", Button = "#5e81ac", Icon = "#8fbcbb" },
    { Name = "Mocha", Accent = "#313244", Dialog = "#313244",
      Outline = "#cba6f7", Text = "#cdd6f4", Placeholder = "#7f849c",
      Background = "#1e1e2e", Button = "#585b70", Icon = "#f5c2e7" },
    { Name = "Cyberpunk", Accent = "#1a0b2e", Dialog = "#1a0b2e",
      Outline = "#00f0ff", Text = "#f0f0ff", Placeholder = "#ff2a6d",
      Background = "#0d0221", Button = "#ff2a6d", Icon = "#05d9e8" },
    { Name = "Sakura", Accent = "#fbcfe8", Dialog = "#fce7f3",
      Outline = "#be185d", Text = "#500724", Placeholder = "#9d174d",
      Background = "#fff1f7", Button = "#f9a8d4", Icon = "#be185d" },
    { Name = "Lavender", Accent = "#ede9fe", Dialog = "#ede9fe",
      Outline = "#7c3aed", Text = "#2e1065", Placeholder = "#6d28d9",
      Background = "#faf5ff", Button = "#ddd6fe", Icon = "#7c3aed" },
    { Name = "Ice", Accent = "#e0f2fe", Dialog = "#e0f2fe",
      Outline = "#0369a1", Text = "#082f49", Placeholder = "#0284c7",
      Background = "#f0f9ff", Button = "#bae6fd", Icon = "#0369a1" },
}

for _, theme in ipairs(Main.themes) do
    WindUI:AddTheme(theme)
    table.insert(Main.themeNames, theme.Name)
end

function Main.setTheme(name)
    name = Main.first(name)
    if name == Main.theme then return end

    Main.theme = name
    WindUI:SetTheme(name)
    WindUI:Notify({ Title = "loc:ThemeChanged", Content = name, Duration = 2, Icon = "palette" })
end

WindUI:SetNotificationLower(true)

WindUI:Localization({
    Enabled = true,
    Prefix = "loc:",
    DefaultLanguage = "en",
    SourceLanguage = "en",
    AutoTranslate = true,
    Notifications = true,
    NoTranslations = { "Celestial Godverse", "Celestial Syndicate", "Main UI" },

    Translations = {
        en = {
            HubTitle = "Celestial Godverse",
            GameTitle = "Yadsan Script",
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
            UpdateDesc = "- Hotkeys for fling, camlock, speed and fly \n- Theme dropdown in Settings \n- Menu key you can rebind \n- Fix config list not updating \n- Anti Fall Damage now works with every feature",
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

if not getgenv().TransparencyEnabled then
    getgenv().TransparencyEnabled = true
end

Window = WindUI:CreateWindow({
    Title = "loc:HubTitle",
    Icon = "sparkles",
    Background = "rbxassetid://0",
    Author = "loc:GameTitle",
    Folder = "Celestial Godverse - Yadsan Script",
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
    Title = "Main UI",
    Icon = "sparkles",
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

-- ===== Celestial Godverse: gold spinning 5-circle icon (replaces the old "N") =====
local CG_ICON_ASSET_ID = "" -- optional: paste an uploaded image id here (numbers only) to use an image instead

local function cgCircle(parent, size, pos)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = pos or UDim2.new(0.5, 0, 0.5, 0)
    f.Size = size
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
    return f
end

local function cgCreateIcon(parent, size)
    local C_GOLD = Color3.fromRGB(255, 200, 70)
    local C_GOLD_LIGHT = Color3.fromRGB(255, 236, 160)
    local C_AMBER = Color3.fromRGB(235, 150, 30)

    local icon = Instance.new("Frame")
    icon.Name = "CelestialIcon"
    icon.Size = UDim2.new(0, size, 0, size)
    icon.BackgroundTransparency = 1
    icon.BorderSizePixel = 0
    icon.Parent = parent

    local glow = cgCircle(icon, UDim2.new(0.95, 0, 0.95, 0))
    glow.BackgroundTransparency = 0.82
    glow.BackgroundColor3 = C_GOLD

    local arc = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(0.501, 1),
        NumberSequenceKeypoint.new(1, 1),
    })
    local ringColors = {C_GOLD, C_GOLD_LIGHT, C_AMBER, C_GOLD, C_GOLD_LIGHT}
    local ringSizes = {0.96, 0.80, 0.64, 0.48, 0.32}
    local ringSpeeds = {120, -180, 240, -300, 360}
    local rings = {}
    for i = 1, 5 do
        local r = cgCircle(icon, UDim2.new(ringSizes[i], 0, ringSizes[i], 0))
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = i == 1 and 3 or 2
        stroke.Color = ringColors[i]
        stroke.Parent = r
        local g = Instance.new("UIGradient")
        g.Transparency = arc
        g.Rotation = (i - 1) * 60
        g.Parent = stroke
        rings[i] = g
    end

    local core = cgCircle(icon, UDim2.new(0.16, 0, 0.16, 0))
    core.BackgroundTransparency = 0
    core.BackgroundColor3 = C_GOLD_LIGHT

    task.spawn(function()
        local t = 0
        while icon.Parent do
            t += RunService.Heartbeat:Wait()
            for i, g in ipairs(rings) do
                g.Rotation = (t * ringSpeeds[i] + (i - 1) * 60) % 360
            end
            local c = 0.16 + 0.03 * math.sin(t * 6)
            core.Size = UDim2.new(c, 0, c, 0)
            glow.BackgroundTransparency = 0.78 + 0.1 * math.sin(t * 4)
        end
    end)
    return icon
end

do
    -- hide WindUI's own open button (the old "N") and use our gold icon instead
    pcall(function() Window:EditOpenButton({ Enabled = false }) end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "CelestialGodverseButton"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then gui.Parent = PlayerGui end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(64, 64)
    btn.Position = UDim2.new(0, 20, 0.5, -32)
    btn.BackgroundColor3 = Color3.fromRGB(20, 10, 40)
    btn.BackgroundTransparency = 0.25
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = gui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

    if CG_ICON_ASSET_ID ~= "" then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.fromScale(1, 1)
        img.BackgroundTransparency = 1
        img.Image = "rbxassetid://" .. CG_ICON_ASSET_ID
        img.Parent = btn
        Instance.new("UICorner", img).CornerRadius = UDim.new(1, 0)
    else
        local ic = cgCreateIcon(btn, 56)
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        ic.Position = UDim2.fromScale(0.5, 0.5)
        ic.Active = false
    end

    local isOpen = true
    local function toggleWindow()
        if type(Window.Toggle) == "function" then
            pcall(function() Window:Toggle() end)
        else
            isOpen = not isOpen
            pcall(function() if isOpen then Window:Open() else Window:Close() end end)
        end
    end

    -- drag (mouse + touch); a tap without movement toggles the window
    local dragging, dragStart, startPos, moved = false, nil, nil, false
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            dragStart, startPos = input.Position, btn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved then toggleWindow() end
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            if d.Magnitude > 6 then moved = true end
            if moved then
                btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
end

Window:Tag({
    Title = "v2.0 XD",
    Color = WindUI:Gradient({
        ["0"]   = { Color = "#FF8C00", Transparency = 0 },
        ["50"]  = { Color = "#FFB000", Transparency = 0 },
        ["100"] = { Color = "#FFD700", Transparency = 0 },
    }, {
        Rotation = 45
    }),
})

local Tabs = {
    Features = Window:Section({ Title = "loc:Features", Opened = true }),
    Script   = Window:Section({ Title = "Script", Opened = true }),
    System   = Window:Section({ Title = "loc:System", Opened = true }),
}

local TabHandles = {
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

    Troll = Tabs.Script:Tab({
        Title = "Troll", Icon = "smile", Desc = "Troll", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Spammer = Tabs.Script:Tab({
        Title = "Spammer", Icon = "message-square", Desc = "Spammer", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Bang = Tabs.Script:Tab({
        Title = "Bang", Icon = "zap", Desc = "Bang", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Other = Tabs.Script:Tab({
        Title = "Other", Icon = "menu", Desc = "Other", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Shield = Tabs.Script:Tab({
        Title = "Shield", Icon = "shield", Desc = "Shield", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Fakeout = Tabs.Script:Tab({
        Title = "Fakeout", Icon = "ghost", Desc = "Fakeout", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Misc = Tabs.System:Tab({
        Title = "loc:Misc", Icon = "menu", Desc = "loc:MiscDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Settings = Tabs.System:Tab({
        Title = "loc:Settings", Icon = "settings", Desc = "loc:SettingsDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),

    Info = Tabs.System:Tab({
        Title = "loc:Information", Icon = "badge-info", Desc = "loc:InformationDesc", IconThemed = true,
        Locked = false, ShowTabTitle = true, Border = true, LayoutOrder = 1
    }),
}

local GENERAL_CHAT_URL = "" -- paste YOUR OWN Firebase Realtime Database URL to enable General chat
if GENERAL_CHAT_URL ~= "" then
ChatTab = Tabs.Features:GeneralTab({
    Title = "General",
    Desc = "General Chat",
    Icon = "message-circle",
    LayoutOrder = 1,
    Url = GENERAL_CHAT_URL,
    AdminList = { "AGKaBaap_YadsanAsuka", "Yadsan_Godverse", "CSXLuffy01" },
    Blacklist = {
    "fuck", "fck", "fuk", "fuq", "fvck", "phuck", "stfu", "gtfo",
    "shit", "sh1t", "bullshit", "bitch", "b1tch", "biatch", "bastard",
    "asshole", "arsehole", "dumbass", "jackass", "douche", "wanker", "twat",
    "bollocks", "cunt", "pussy", "whore", "slut", "porn",
    "idiot", "stupid", "dumbfuck", "dickhead", "motherfucker",
    "nigger", "nigga", "n1gger", "n1gga", "faggot", "niggers",
    "cc", "lòn", "lồn", "cặc", "cu", "khấc", "cl", "địt", "lọ", "mày",
    "ngu", "óc", "ngáo", "chim", "bướm", "khắm", "buồi", "nig",
    },
    NameColor = Color3.fromRGB(32, 99, 235),
    Cooldown = 5,
    BatchInterval = 1.2,
    PollInterval = 3,
    MaxLength = 150,
})
end

local Sections = {}

for _, s in ipairs({
    { key = "AdminPanel", tab = "Main", title = "Admin Panel", desc = "Show Admin Panel Plus.", icon = "code" },
    { key = "Fling", tab = "Main", title = "Fling", desc = "Launch targets using physics.", icon = "zap" },
    { key = "Camlock", tab = "Main", title = "Camlock", desc = "Configure target detection and camera locking settings.", icon = "crosshair" },
    { key = "GodMode", tab = "Main", title = "God Mode", desc = "Configure god mode settings and protection options.", icon = "infinity" },
    { key = "GetTool", tab = "Main", title = "Get Tool", desc = "Claim special tools provided by the script.", icon = "wrench" },
    { key = "WallHop", tab = "Main", title = "Wall Hop", desc = "Configure wall hop settings and movement options.", icon = "brick-wall" },
    { key = "Flip", tab = "Main", title = "Flip", desc = "Glide through the air with smooth front and back flips.", icon = "rotate-cw" },
    { key = "Server", tab = "Server", title = "Server", desc = "Explore server options and manage your connection.", icon = "server" },
    { key = "Character", tab = "Player", title = "Character", desc = "Enhance your character with unrestricted movement abilities.", icon = "user-round" },
    { key = "WalkSpeed", tab = "Player", title = "Walk Speed", desc = "Move faster with enhanced walking speed.", icon = "footprints" },
    { key = "JumpPower", tab = "Player", title = "Jump Power", desc = "Reach greater heights with enhanced jumping power.", icon = "arrow-up-from-line" },
    { key = "Swim", tab = "Player", title = "Swim", desc = "Swim freely through the water.", icon = "waves" },
    { key = "Fly", tab = "Player", title = "Fly", desc = "Take flight and explore the world freely.", icon = "wind" },
    { key = "Gravity", tab = "Player", title = "Gravity", desc = "Adjust gravity settings and control fall speed.", icon = "replace" },
    { key = "Tracer", tab = "Visual", title = "Tracer Settings", desc = "Customize tracer lines and their visual behavior.", icon = "crosshair" },
    { key = "EspPlayer", tab = "Visual", title = "Esp Player", desc = "Track players and reveal their presence across the map.", icon = "users" },
    { key = "EspModel", tab = "Visual", title = "Esp Model", desc = "Detect and highlight objects throughout the environment.", icon = "box" },
    { key = "EspNPC", tab = "Visual", title = "Esp NPC", desc = "Locate and highlight NPCs around the world.", icon = "bot" },
    { key = "Camera", tab = "Misc", title = "Camera", desc = "Customize your camera settings.", icon = "camera" },
    { key = "Bypass", tab = "Misc", title = "Bypass", desc = "Manage bypass options.", icon = "shield-check" },
    { key = "FixLag", tab = "Misc", title = "Fix Lag", desc = "Improve performance and reduce lag.", icon = "cog" },
    { key = "Teleport", tab = "Teleport", title = "Teleport", desc = "Manage teleport options and location settings.", icon = "map-pinned" },
    { key = "Interface", tab = "Settings", title = "Interface", desc = "Pick a theme and set the key that opens the menu.", icon = "palette" },
    { key = "Language", tab = "Settings", title = "loc:Language", desc = "Switch between different languages.", icon = "settings" },
    { key = "Config", tab = "Settings", title = "Config", desc = "Manage your configurations.", icon = "folder-cog" },
}) do
    Sections[s.key] = TabHandles[s.tab]:Section({
        Title = s.title, Desc = s.desc, Icon = s.icon, Box = true, BoxBorder = true,
        FontWeight = Enum.FontWeight.SemiBold, TextTransparency = 0.05, TextXAlignment = "Left", TextSize = 17, Opened = false,
    })
end

Window:SelectTab(1)

Main.dcInit(TabHandles.Info)

TabHandles.Info:Paragraph({
    Title = "Celestial Godverse",
    Desc = "Owner: Luffy\nFounder: Yadsan\nAdmin: Victor and Yash\nJoin the Celestial Syndicate Team :)",
})

-- ===== Script > Other =====
local function runRemote(url)
    local ok, err = pcall(function()
        loadstring(game:HttpGet(url))()
    end)
    if not ok then warn("[Other] failed: " .. tostring(err)) end
end

local function sendChat(msg)
    pcall(function()
        local TextChatService = game:GetService("TextChatService")
        if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
            TextChatService.TextChannels.RBXGeneral:SendAsync(msg)
        else
            game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
        end
    end)
end

local Embedded = {}
Embedded.CELESTIAL = [===[
local cam = workspace.CurrentCamera
local UIS = game:GetService("UserInputService")

local function scl(ax, v)
    local t = UIS.TouchEnabled and not UIS.KeyboardEnabled
    local rW, rH = 1920, 1080
    local m = t and 2 or 1.5
    local vs = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    if ax == "X" then return v * (vs.X / rW) * m
    elseif ax == "Y" then return v * (vs.Y / rH) * m end
end

local function gSv(n)
    local gs = type(cloneref) == "function" and cloneref or function(...) return ... end
    return gs(game:GetService(n))
end

local srv = setmetatable({}, {__index = function(_, n) return gSv(n) end})
local rIdC = {}

local function gRId(inp)
    local function rSg(id)
        local nI = tonumber(id)
        if not nI then return nil end
        if rIdC[nI] then return rIdC[nI] end
        local rI = nil
        pcall(function()
            local d = Instance.new("HumanoidDescription")
            d.WalkAnimation = nI; d.RunAnimation = nI; d.JumpAnimation = nI
            d.FallAnimation = nI; d.ClimbAnimation = nI; d.SwimAnimation = nI
            local dm = srv.Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
            local an = dm:FindFirstChild("Animate")
            if an then
                for _, f in ipairs(an:GetChildren()) do
                    if f:IsA("Folder") and string.lower(f.Name) ~= "idle" then
                        for _, c in ipairs(f:GetChildren()) do
                            if c:IsA("Animation") and c.AnimationId ~= "" then
                                rI = tonumber(c.AnimationId:match("%d+"))
                                if rI then break end
                            end
                        end
                    end
                    if rI then break end
                end
            end
            dm:Destroy()
        end)
        if rI then rIdC[nI] = rI return rI end
        pcall(function()
            local ob = game:GetObjects("rbxassetid://" .. tostring(nI))
            if ob and #ob > 0 then
                local function sc(cn)
                    if cn:IsA("Animation") and cn.AnimationId ~= "" then
                        rI = tonumber(cn.AnimationId:match("%d+"))
                        if rI then return end
                    end
                    for _, c in ipairs(cn:GetChildren()) do
                        if rI then return end
                        sc(c)
                    end
                end
                sc(ob[1])
            end
        end)
        if rI then rIdC[nI] = rI end
        return rI
    end
    if type(inp) == "table" then
        local t = {}
        for k, v in pairs(inp) do t[k] = rSg(v) end
        return t
    end
    return rSg(inp)
end

local Plrs = srv.Players
local RS = srv.RunService
local TS = srv.TweenService
local AES = srv.AvatarEditorService
local HS = srv.HttpService

local lP = Plrs.LocalPlayer
local chr = lP.Character or lP.CharacterAdded:Wait()
local hum = chr:WaitForChild("Humanoid")
local r6 = hum.RigType == Enum.HumanoidRigType.R6
local lPs = chr.PrimaryPart and chr.PrimaryPart.Position or Vector3.new()

local tRef, cTRef, sTRef, cFRef, sFRef

lP.CharacterAdded:Connect(function(nc)
    chr = nc
    hum = nc:WaitForChild("Humanoid")
    r6 = hum.RigType == Enum.HumanoidRigType.R6
    if tRef then tRef.Text = r6 and "CELESTIAL EMOTES" or "Celestial Emotes" end
    if cTRef then cTRef.Text = r6 and "Anim" or "Catalog" end
    if sTRef then sTRef.Visible = not r6 end
    if r6 and cFRef and sFRef then
        cFRef.Visible = true; sFRef.Visible = false
        cTRef.BackgroundColor3 = Color3.fromRGB(30, 30, 80)
        sTRef.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    end
    lPs = chr.PrimaryPart and chr.PrimaryPart.Position or Vector3.new()
end)

local cfg = {
    ["Stop Emote When Moving"] = true, ["Fade In"] = 0.1, ["Fade Out"] = 0.1,
    ["Weight"] = 1, ["Speed"] = 1, ["Time Position"] = 0, ["Freeze On Finish"] = false,
    ["Looped"] = true, ["Stop Other Animations On Play"] = true, ["High Priority"] = true,
    _s = {}, _t = {}
}

local sEmt = {}
local sFn = "CelestialEmotes_Saved.json"

local function svEmt()
    pcall(function() if writefile then writefile(sFn, HS:JSONEncode(sEmt)) end end)
end

local function lEmt()
    local s, r = pcall(function()
        if readfile and isfile and isfile(sFn) then return HS:JSONDecode(readfile(sFn)) end
        return {}
    end)
    sEmt = (s and type(r) == "table") and r or {}
    local u = false
    for i, e in ipairs(sEmt) do
        if not e.AnimationId then e.AnimationId = "rbxassetid://" .. tostring(e.AssetId or e.Id); u = true end
        if e.Favorite == nil then e.Favorite = false; u = true end
        if not e.Price then e.Price = 0; u = true end
        if not e.Idx then e.Idx = i; u = true end
    end
    if u then svEmt() end
end

lEmt()

local cTr = nil

local function plEmt(aId)
    if cTr then cTr:Stop(cfg["Fade Out"]) end
    local an = Instance.new("Animation")
    an.AnimationId = "rbxassetid://" .. gRId(aId)
    local tr = hum:LoadAnimation(an)
    local pr = cfg["High Priority"] and Enum.AnimationPriority.Action4 or Enum.AnimationPriority.Action
    tr.Priority = pr
    local wt = cfg["Weight"] == 0 and 0.001 or cfg["Weight"]
    if cfg["Stop Other Animations On Play"] then
        for _, pT in pairs(hum.Animator:GetPlayingAnimationTracks()) do
            if pT.Priority ~= pr then pT:Stop() end
        end
    end
    tr:Play(cfg["Fade In"], wt, cfg["Speed"])
    cTr = tr
    cTr.TimePosition = math.clamp(cfg["Time Position"], 0, 1) * (cTr.Length or 1)
    cTr.Priority = pr
    cTr.Looped = cfg["Looped"]
    return tr
end

RS.RenderStepped:Connect(function()
    if cfg["Looped"] and cTr and cTr.IsPlaying then cTr.Looped = cfg["Looped"] end
    if chr:FindFirstChild("HumanoidRootPart") then
        local hrp = chr.HumanoidRootPart
        if cfg["Stop Emote When Moving"] and cTr and cTr.IsPlaying then
            local mv = (hrp.Position - lPs).Magnitude > 0.1
            local jp = hum and hum:GetState() == Enum.HumanoidStateType.Jumping
            if mv or jp then cTr:Stop(cfg["Fade Out"]); cTr = nil end
        end
        lPs = hrp.Position
    end
end)

local cG = srv.CoreGui
local mG = Instance.new("ScreenGui")
mG.Name = "CelestialEmoteGUI"
mG.Parent = cG
mG.Enabled = false
mG.DisplayOrder = 999

local function mkCr(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = p
    return c
end

local function mkSt(p, c, t)
    local s = Instance.new("UIStroke")
    s.Color = c or Color3.fromRGB(100, 100, 140)
    s.Thickness = t or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = p
    return s
end

local function mkPr(cd, pr)
    local pL = Instance.new("TextLabel", cd)
    pL.Size = UDim2.new(0, scl("X", 45), 0, scl("Y", 20))
    pL.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 10))
    pL.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    pL.BackgroundTransparency = 0.4
    pL.TextColor3 = Color3.fromRGB(255, 255, 255)
    pL.Font = Enum.Font.GothamBold
    pL.TextScaled = true
    pL.ZIndex = 2
    pL.Text = (pr and tonumber(pr) and tonumber(pr) > 0) and "R$"..tostring(pr) or "Free"
    mkCr(pL, 6)
end

local mF = Instance.new("Frame")
mF.Size = UDim2.new(0, scl("X", 470), 0, scl("Y", 450))
mF.Position = UDim2.new(0.5, -scl("X", 325), 0.5, -scl("Y", 225))
mF.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
mF.BackgroundTransparency = 0.15
mF.Active = true
mF.Draggable = true
mF.Parent = mG
mkCr(mF, 8)
mkSt(mF, Color3.fromRGB(80, 80, 120), 1.5)

local rB = Instance.new("TextButton")
rB.Size = UDim2.new(0, 24, 0, 24)
rB.Position = UDim2.new(1, -24, 1, -24)
rB.BackgroundTransparency = 1
rB.Text = "◢"
rB.TextColor3 = Color3.fromRGB(100, 100, 140)
rB.TextSize = 18
rB.ZIndex = 10
rB.Parent = mF

local iRz = false
local dSP, sFS

rB.InputBegan:Connect(function(ip)
    if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then
        iRz = true; dSP = ip.Position; sFS = mF.AbsoluteSize
    end
end)

UIS.InputChanged:Connect(function(ip)
    if iRz and (ip.UserInputType == Enum.UserInputType.MouseMovement or ip.UserInputType == Enum.UserInputType.Touch) then
        local dt = ip.Position - dSP
        mF.Size = UDim2.new(0, math.max(150, sFS.X + dt.X), 0, math.max(100, sFS.Y + dt.Y))
    end
end)

UIS.InputEnded:Connect(function(ip)
    if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then
        iRz = false
    end
end)

local tL = Instance.new("TextLabel")
tRef = tL
tL.Size = UDim2.new(1, 0, 0, scl("Y", 36))
tL.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
tL.BackgroundTransparency = 0.5
tL.Text = r6 and "Celestial Emotes (R6)" or "Celestial Emotes"
tL.TextColor3 = Color3.new(1, 1, 1)
tL.Font = Enum.Font.GothamBold
tL.TextScaled = true
tL.Parent = mF
mkCr(tL, 8)

local cTb = Instance.new("TextButton")
cTRef = cTb
cTb.Size = UDim2.new(0.3, 0, 0, scl("Y", 24))
cTb.Position = UDim2.new(0.05, 0, 0, scl("Y", 40))
cTb.BackgroundColor3 = Color3.fromRGB(30, 30, 80)
cTb.BackgroundTransparency = 0.2
cTb.Text = r6 and "Anim" or "Catalog"
cTb.TextColor3 = Color3.new(1, 1, 1)
cTb.Font = Enum.Font.GothamBold
cTb.TextScaled = true
cTb.Parent = mF
mkCr(cTb, 4)
mkSt(cTb, Color3.fromRGB(60, 60, 100), 1)

local sTb = Instance.new("TextButton")
sTRef = sTb
sTb.Size = UDim2.new(0.3, 0, 0, scl("Y", 24))
sTb.Position = UDim2.new(0.35, 0, 0, scl("Y", 40))
sTb.BackgroundColor3 = Color3.fromRGB(20, 50, 20)
sTb.BackgroundTransparency = 0.2
sTb.Text = "Saved"
sTb.TextColor3 = Color3.new(1, 1, 1)
sTb.Font = Enum.Font.GothamBold
sTb.TextScaled = true
sTb.Visible = not r6
sTb.Parent = mF
mkCr(sTb, 4)
mkSt(sTb, Color3.fromRGB(60, 60, 100), 1)

local dv = Instance.new("Frame")
dv.Size = UDim2.new(0, scl("X", 2), 1, -scl("Y", 70))
dv.Position = UDim2.new(0.6, -scl("X", 1), 0, scl("Y", 70))
dv.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
dv.BackgroundTransparency = 0.5
dv.Parent = mF

local cFm = Instance.new("Frame")
cFRef = cFm
cFm.Size = UDim2.new(0.6, -scl("X", 10), 1, -scl("Y", 70))
cFm.Position = UDim2.new(0, scl("X", 5), 0, scl("Y", 70))
cFm.BackgroundTransparency = 1
cFm.Visible = true
cFm.Parent = mF

local sBx = Instance.new("TextBox")
sBx.Size = UDim2.new(0.6, -scl("X", 8), 0, scl("Y", 28))
sBx.Position = UDim2.new(0, scl("X", 8), 0, 0)
sBx.PlaceholderText = "Search..."
sBx.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
sBx.BackgroundTransparency = 0.3
sBx.TextColor3 = Color3.new(1, 1, 1)
sBx.Font = Enum.Font.Gotham
sBx.TextScaled = true
sBx.ClearTextOnFocus = false
sBx.Text = ""
sBx.Parent = cFm
mkCr(sBx, 4)
mkSt(sBx, Color3.fromRGB(60, 60, 100), 1)

local rfB = Instance.new("TextButton")
rfB.Size = UDim2.new(0.2, -scl("X", 4), 0, scl("Y", 28))
rfB.Position = UDim2.new(0.6, scl("X", 4), 0, 0)
rfB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
rfB.BackgroundTransparency = 0.2
rfB.Text = "Refresh"
rfB.Font = Enum.Font.GothamBold
rfB.TextScaled = true
rfB.TextColor3 = Color3.new(1, 1, 1)
rfB.Parent = cFm
mkCr(rfB, 4)
mkSt(rfB, Color3.fromRGB(80, 80, 120), 1)

local srtB = Instance.new("TextButton")
srtB.Size = UDim2.new(0.2, -scl("X", 8), 0, scl("Y", 28))
srtB.Position = UDim2.new(0.8, scl("X", 4), 0, 0)
srtB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
srtB.BackgroundTransparency = 0.2
srtB.Text = "Sort: Rel"
srtB.Font = Enum.Font.GothamBold
srtB.TextScaled = true
srtB.TextColor3 = Color3.new(1, 1, 1)
srtB.Parent = cFm
mkCr(srtB, 4)
mkSt(srtB, Color3.fromRGB(80, 80, 120), 1)

local sFm = Instance.new("Frame")
sFRef = sFm
sFm.Size = UDim2.new(0.6, -scl("X", 10), 1, -scl("Y", 70))
sFm.Position = UDim2.new(0, scl("X", 5), 0, scl("Y", 70))
sFm.BackgroundTransparency = 1
sFm.Visible = false
sFm.Parent = mF

local sSBx = Instance.new("TextBox")
sSBx.Size = UDim2.new(0.35, -scl("X", 8), 0, scl("Y", 28))
sSBx.Position = UDim2.new(0, scl("X", 8), 0, 0)
sSBx.PlaceholderText = "Search Saved..."
sSBx.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
sSBx.BackgroundTransparency = 0.3
sSBx.TextColor3 = Color3.new(1, 1, 1)
sSBx.Font = Enum.Font.Gotham
sSBx.TextScaled = true
sSBx.ClearTextOnFocus = false
sSBx.Text = ""
sSBx.Parent = sFm
mkCr(sSBx, 4)
mkSt(sSBx, Color3.fromRGB(60, 60, 100), 1)

local sSrtB = Instance.new("TextButton", sFm)
sSrtB.Size = UDim2.new(0.25, -scl("X", 8), 0, scl("Y", 28))
sSrtB.Position = UDim2.new(0.35, scl("X", 4), 0, 0)
sSrtB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
sSrtB.BackgroundTransparency = 0.2
sSrtB.Text = "Sort: New"
sSrtB.Font = Enum.Font.GothamBold
sSrtB.TextScaled = true
sSrtB.TextColor3 = Color3.new(1, 1, 1)
mkCr(sSrtB, 4)
mkSt(sSrtB, Color3.fromRGB(80, 80, 120), 1)

local fltB = Instance.new("TextButton", sFm)
fltB.Size = UDim2.new(0.2, -scl("X", 8), 0, scl("Y", 28))
fltB.Position = UDim2.new(0.60, scl("X", 4), 0, 0)
fltB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
fltB.BackgroundTransparency = 0.2
fltB.Text = "Filter"
fltB.Font = Enum.Font.GothamBold
fltB.TextScaled = true
fltB.TextColor3 = Color3.new(1, 1, 1)
mkCr(fltB, 4)
mkSt(fltB, Color3.fromRGB(80, 80, 120), 1)

local aEB = Instance.new("TextButton", sFm)
aEB.Size = UDim2.new(0.2, -scl("X", 4), 0, scl("Y", 28))
aEB.Position = UDim2.new(0.80, scl("X", 4), 0, 0)
aEB.BackgroundColor3 = Color3.fromRGB(40, 100, 160)
aEB.BackgroundTransparency = 0.2
aEB.Text = "+ Add"
aEB.Font = Enum.Font.GothamBold
aEB.TextScaled = true
aEB.TextColor3 = Color3.new(1, 1, 1)
mkCr(aEB, 4)
mkSt(aEB, Color3.fromRGB(30, 90, 150), 1)

local sSFm = Instance.new("ScrollingFrame")
sSFm.Size = UDim2.new(1, -scl("X", 16), 1, -scl("Y", 100))
sSFm.Position = UDim2.new(0, scl("X", 8), 0, scl("Y", 36))
sSFm.CanvasSize = UDim2.new(0, 0, 0, 0)
sSFm.ScrollBarThickness = 0
sSFm.BackgroundTransparency = 1
sSFm.Parent = sFm

local eSL = Instance.new("TextLabel")
eSL.Size = UDim2.new(1, 0, 0, scl("Y", 36))
eSL.Position = UDim2.new(0, 0, 0.5, -scl("Y", 18))
eSL.BackgroundTransparency = 1
eSL.Text = "Sorry I Was Changing Save Files Again 😅"
eSL.TextColor3 = Color3.new(1, 1, 1)
eSL.Font = Enum.Font.GothamBold
eSL.TextScaled = true
eSL.Visible = false
eSL.Parent = sSFm

local sGL = Instance.new("UIGridLayout")
sGL.CellSize = UDim2.new(0, scl("X", 120), 0, scl("Y", 200))
sGL.CellPadding = UDim2.new(0, scl("X", 8), 0, scl("Y", 8))
sGL.HorizontalAlignment = Enum.HorizontalAlignment.Center
sGL.Parent = sSFm

local sPrvB = Instance.new("TextButton", sFm)
sPrvB.Size = UDim2.new(0.4, -scl("X", 6), 0, scl("Y", 32))
sPrvB.Position = UDim2.new(0, scl("X", 4), 1, -scl("Y", 36))
sPrvB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
sPrvB.BackgroundTransparency = 0.2
sPrvB.Text = "< Prev"
sPrvB.Font = Enum.Font.GothamBold
sPrvB.TextScaled = true
sPrvB.TextColor3 = Color3.new(1, 1, 1)
mkCr(sPrvB, 6)
mkSt(sPrvB, Color3.fromRGB(60, 60, 100), 1)

local sNxtB = Instance.new("TextButton", sFm)
sNxtB.Size = UDim2.new(0.4, -scl("X", 6), 0, scl("Y", 32))
sNxtB.Position = UDim2.new(0.6, scl("X", 2), 1, -scl("Y", 36))
sNxtB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
sNxtB.BackgroundTransparency = 0.2
sNxtB.Text = "Next >"
sNxtB.Font = Enum.Font.GothamBold
sNxtB.TextScaled = true
sNxtB.TextColor3 = Color3.new(1, 1, 1)
mkCr(sNxtB, 6)
mkSt(sNxtB, Color3.fromRGB(60, 60, 100), 1)

local sPgB = Instance.new("TextBox", sFm)
sPgB.Size = UDim2.new(0.2, 0, 0, scl("Y", 32))
sPgB.Position = UDim2.new(0.4, scl("X", 2), 1, -scl("Y", 36))
sPgB.BackgroundTransparency = 1
sPgB.Font = Enum.Font.Gotham
sPgB.TextScaled = true
sPgB.TextColor3 = Color3.new(1, 1, 1)
sPgB.Text = "1 / 1"

local stFm = Instance.new("Frame")
stFm.Size = UDim2.new(0.4, -scl("X", 10), 1, -scl("Y", 70))
stFm.Position = UDim2.new(0.6, scl("X", 5), 0, scl("Y", 70))
stFm.BackgroundTransparency = 1
stFm.Parent = mF

local stT = Instance.new("TextLabel")
stT.Size = UDim2.new(1, 0, 0, scl("Y", 28))
stT.BackgroundTransparency = 1
stT.Text = "Settings"
stT.TextColor3 = Color3.new(1, 1, 1)
stT.Font = Enum.Font.GothamBold
stT.TextScaled = true
stT.Parent = stFm

local stSF = Instance.new("ScrollingFrame")
stSF.Size = UDim2.new(1, -scl("X", 20), 1, -scl("Y", 40))
stSF.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 30))
stSF.BackgroundTransparency = 1
stSF.CanvasSize = UDim2.new(0, 0, 0, 0)
stSF.ScrollBarThickness = 4
stSF.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 140)
stSF.Parent = stFm

stSF:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    stSF.CanvasPosition = Vector2.new(0, stSF.CanvasPosition.Y)
end)

local stLL = Instance.new("UIListLayout", stSF)
stLL.Padding = UDim.new(0, 8)
stLL.FillDirection = Enum.FillDirection.Vertical
stLL.SortOrder = Enum.SortOrder.LayoutOrder

stLL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    stSF.CanvasSize = UDim2.new(0, 0, 0, stLL.AbsoluteContentSize.Y + 10)
end)

--=============================================
-- POPUPS SYSTEM
--=============================================
local pOvl = Instance.new("Frame", mF)
pOvl.Size = UDim2.new(1, 0, 1, 0)
pOvl.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
pOvl.BackgroundTransparency = 0.6
pOvl.Active = true
pOvl.Visible = false
pOvl.ZIndex = 50
mkCr(pOvl, 8)

local function mkPopFm(h)
    local fm = Instance.new("Frame", pOvl)
    fm.Size = UDim2.new(0, scl("X", 260), 0, scl("Y", h))
    fm.Position = UDim2.new(0.5, -scl("X", 130), 0.5, -scl("Y", h/2))
    fm.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    fm.ZIndex = 51
    fm.Visible = false
    mkCr(fm, 8)
    mkSt(fm, Color3.fromRGB(60, 60, 100), 1)
    return fm
end

local function clPops()
    pOvl.Visible = false
    for _, c in ipairs(pOvl:GetChildren()) do
        if c:IsA("Frame") then c.Visible = false end
    end
end

-- 1. ADD ID POPUP
local aPFm = mkPopFm(170)

local aPT = Instance.new("TextLabel", aPFm)
aPT.Size = UDim2.new(1, 0, 0, scl("Y", 30))
aPT.BackgroundTransparency = 1
aPT.Text = "Add Custom Emote"
aPT.TextColor3 = Color3.new(1, 1, 1)
aPT.Font = Enum.Font.GothamBold
aPT.TextScaled = true
aPT.ZIndex = 52

local aPId = Instance.new("TextBox", aPFm)
aPId.Size = UDim2.new(1, -scl("X", 20), 0, scl("Y", 30))
aPId.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 40))
aPId.PlaceholderText = "Animation or Asset ID"
aPId.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
aPId.TextColor3 = Color3.new(1, 1, 1)
aPId.Font = Enum.Font.Gotham
aPId.TextScaled = true
aPId.ClearTextOnFocus = false
aPId.Text = ""
aPId.ZIndex = 52
mkCr(aPId, 4)
mkSt(aPId, Color3.fromRGB(50, 50, 70), 1)

local aPNm = Instance.new("TextBox", aPFm)
aPNm.Size = UDim2.new(1, -scl("X", 20), 0, scl("Y", 30))
aPNm.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 80))
aPNm.PlaceholderText = "Custom Name (Optional)"
aPNm.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
aPNm.TextColor3 = Color3.new(1, 1, 1)
aPNm.Font = Enum.Font.Gotham
aPNm.TextScaled = true
aPNm.ClearTextOnFocus = false
aPNm.Text = ""
aPNm.ZIndex = 52
mkCr(aPNm, 4)
mkSt(aPNm, Color3.fromRGB(50, 50, 70), 1)

local aPCnl = Instance.new("TextButton", aPFm)
aPCnl.Size = UDim2.new(0.45, 0, 0, scl("Y", 30))
aPCnl.Position = UDim2.new(0.025, 0, 0, scl("Y", 125))
aPCnl.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
aPCnl.Text = "Cancel"
aPCnl.TextColor3 = Color3.new(1, 1, 1)
aPCnl.Font = Enum.Font.GothamBold
aPCnl.TextScaled = true
aPCnl.ZIndex = 52
mkCr(aPCnl, 4)
aPCnl.MouseButton1Click:Connect(clPops)

local aPAdd = Instance.new("TextButton", aPFm)
aPAdd.Size = UDim2.new(0.45, 0, 0, scl("Y", 30))
aPAdd.Position = UDim2.new(0.525, 0, 0, scl("Y", 125))
aPAdd.BackgroundColor3 = Color3.fromRGB(40, 180, 80)
aPAdd.Text = "Add Emote"
aPAdd.TextColor3 = Color3.new(1, 1, 1)
aPAdd.Font = Enum.Font.GothamBold
aPAdd.TextScaled = true
aPAdd.ZIndex = 52
mkCr(aPAdd, 4)

-- 2. FILTER POPUP
local fPFm = mkPopFm(210)

local fPT = Instance.new("TextLabel", fPFm)
fPT.Size = UDim2.new(1, 0, 0, scl("Y", 26))
fPT.BackgroundTransparency = 1
fPT.Text = "Filters"
fPT.TextColor3 = Color3.new(1, 1, 1)
fPT.Font = Enum.Font.GothamBold
fPT.TextScaled = true
fPT.ZIndex = 52

local f_FavOnly = false
local f_MaxPrice = -1
local f_MinPrice = -1

local rstFiltB = Instance.new("TextButton", fPFm)
rstFiltB.Size = UDim2.new(1, -scl("X", 20), 0, scl("Y", 26))
rstFiltB.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 30))
rstFiltB.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
rstFiltB.Text = "Reset Filters"
rstFiltB.TextColor3 = Color3.new(1, 1, 1)
rstFiltB.Font = Enum.Font.GothamBold
rstFiltB.TextScaled = true
rstFiltB.ZIndex = 52
mkCr(rstFiltB, 4)
mkSt(rstFiltB, Color3.fromRGB(60, 60, 100), 1)

local fPFavB = Instance.new("TextButton", fPFm)
fPFavB.Size = UDim2.new(1, -scl("X", 20), 0, scl("Y", 26))
fPFavB.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 60))
fPFavB.BackgroundColor3 = Color3.fromRGB(30, 30, 80)
fPFavB.Text = "Show favorites? NO"
fPFavB.TextColor3 = Color3.new(1, 1, 1)
fPFavB.Font = Enum.Font.GothamBold
fPFavB.TextScaled = true
fPFavB.ZIndex = 52
mkCr(fPFavB, 4)
mkSt(fPFavB, Color3.fromRGB(50, 50, 70), 1)

fPFavB.MouseButton1Click:Connect(function()
    f_FavOnly = not f_FavOnly
    fPFavB.Text = "Show favorites? " .. (f_FavOnly and "YES" or "NO")
    fPFavB.BackgroundColor3 = f_FavOnly and Color3.fromRGB(200, 160, 30) or Color3.fromRGB(30, 30, 80)
end)

local fPMaxP = Instance.new("TextBox", fPFm)
fPMaxP.Size = UDim2.new(1, -scl("X", 20), 0, scl("Y", 26))
fPMaxP.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 90))
fPMaxP.PlaceholderText = "Max prices?"
fPMaxP.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
fPMaxP.TextColor3 = Color3.new(1, 1, 1)
fPMaxP.Font = Enum.Font.Gotham
fPMaxP.TextScaled = true
fPMaxP.ClearTextOnFocus = false
fPMaxP.Text = ""
fPMaxP.ZIndex = 52
mkCr(fPMaxP, 4)
mkSt(fPMaxP, Color3.fromRGB(50, 50, 70), 1)

local fPMinP = Instance.new("TextBox", fPFm)
fPMinP.Size = UDim2.new(1, -scl("X", 20), 0, scl("Y", 26))
fPMinP.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 120))
fPMinP.PlaceholderText = "Min prices?"
fPMinP.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
fPMinP.TextColor3 = Color3.new(1, 1, 1)
fPMinP.Font = Enum.Font.Gotham
fPMinP.TextScaled = true
fPMinP.ClearTextOnFocus = false
fPMinP.Text = ""
fPMinP.ZIndex = 52
mkCr(fPMinP, 4)
mkSt(fPMinP, Color3.fromRGB(50, 50, 70), 1)

local fPAply = Instance.new("TextButton", fPFm)
fPAply.Size = UDim2.new(1, -scl("X", 20), 0, scl("Y", 30))
fPAply.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 155))
fPAply.BackgroundColor3 = Color3.fromRGB(40, 100, 160)
fPAply.Text = "Apply filters"
fPAply.TextColor3 = Color3.new(1, 1, 1)
fPAply.Font = Enum.Font.GothamBold
fPAply.TextScaled = true
fPAply.ZIndex = 52
mkCr(fPAply, 4)

local rSvd

rstFiltB.MouseButton1Click:Connect(function()
    f_FavOnly = false
    fPFavB.Text = "Show favorites? NO"
    fPFavB.BackgroundColor3 = Color3.fromRGB(30, 30, 80)
    fPMaxP.Text = ""
    fPMinP.Text = ""
    f_MaxPrice = -1
    f_MinPrice = -1
    clPops()
    if rSvd then rSvd() end
end)

fPAply.MouseButton1Click:Connect(function()
    local maxP = tonumber(fPMaxP.Text)
    f_MaxPrice = maxP or -1
    if not maxP then fPMaxP.Text = "" end

    local minP = tonumber(fPMinP.Text)
    f_MinPrice = minP or -1
    if not minP then fPMinP.Text = "" end

    clPops()
    if rSvd then rSvd() end
end)

aEB.MouseButton1Click:Connect(function()
    pOvl.Visible = true; aPFm.Visible = true; fPFm.Visible = false
    aPId.Text = ""; aPNm.Text = ""
end)

fltB.MouseButton1Click:Connect(function()
    pOvl.Visible = true; fPFm.Visible = true; aPFm.Visible = false
end)

aPAdd.MouseButton1Click:Connect(function()
    local id = tonumber(aPId.Text)
    local nm = aPNm.Text
    if nm == "" then nm = "Custom ID: " .. tostring(id or "") end

    if id then
        local ex = false
        for _, e in ipairs(sEmt) do
            if e.Id == id then ex = true; break end
        end
        if not ex then
            aPAdd.Text = "Adding..."
            task.spawn(function()
                local rI = gRId(id)
                table.insert(sEmt, {
                    Id = id, AssetId = id, Name = nm,
                    AnimationId = "rbxassetid://" .. tostring(rI or id),
                    Favorite = false, Price = 0, Idx = #sEmt + 1
                })
                svEmt()
                if rSvd then rSvd() end
                clPops()
                aPAdd.Text = "Add Emote"
            end)
        else
            aPAdd.Text = "Already Exists!"
            task.wait(1)
            aPAdd.Text = "Add Emote"
        end
    else
        aPAdd.Text = "Invalid ID!"
        task.wait(1)
        aPAdd.Text = "Add Emote"
    end
end)

local function mkSl(sN, mnV, mxV, dV)
    cfg[sN] = dV or mnV
    local cn = Instance.new("Frame")
    cn.Size = UDim2.new(1, 0, 0, scl("Y", 65))
    cn.BackgroundTransparency = 1
    cn.Parent = stSF
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    bg.BackgroundTransparency = 0.4
    bg.Parent = cn
    mkCr(bg, 6)
    mkSt(bg, Color3.fromRGB(50, 50, 70), 1)
    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(0.5, -scl("X", 10), 0, scl("Y", 20))
    lb.Position = UDim2.new(0, 10, 0, 5)
    lb.BackgroundTransparency = 1
    lb.Text = string.format("%s: %.2f", sN, cfg[sN])
    lb.TextColor3 = Color3.new(1, 1, 1)
    lb.Font = Enum.Font.Gotham
    lb.TextScaled = true
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Parent = bg
    local ib = Instance.new("TextBox")
    ib.Size = UDim2.new(0.5, -scl("X", 20), 0, scl("Y", 20))
    ib.Position = UDim2.new(0.5, scl("X", 10), 0, scl("Y", 5))
    ib.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    ib.Text = tostring(cfg[sN])
    ib.TextColor3 = Color3.new(1, 1, 1)
    ib.Font = Enum.Font.Gotham
    ib.TextScaled = true
    ib.ClearTextOnFocus = false
    ib.Parent = bg
    mkCr(ib, 4)
    mkSt(ib, Color3.fromRGB(60, 60, 100), 1)
    local bB = Instance.new("Frame")
    bB.Size = UDim2.new(1, -scl("X", 40), 0, scl("Y", 12))
    bB.Position = UDim2.new(0, scl("X", 20), 0, scl("Y", 35))
    bB.BackgroundColor3 = Color3.fromRGB(30, 30, 80)
    bB.Parent = bg
    mkCr(bB, 6)
    local bF = Instance.new("Frame")
    bF.Size = UDim2.new(0, 0, 1, 0)
    bF.BackgroundColor3 = Color3.fromRGB(230, 230, 250)
    bF.Parent = bB
    mkCr(bF, 6)
    local sK = Instance.new("Frame")
    sK.Size = UDim2.new(0, scl("X", 20), 0, scl("Y", 20))
    sK.AnchorPoint = Vector2.new(0.5, 0.5)
    sK.Position = UDim2.new(0, 0, 0.5, 0)
    sK.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sK.Parent = bB
    mkCr(sK, 10)
    mkSt(sK, Color3.fromRGB(0, 0, 0), 1)
    local function uV(al)
        al = math.clamp(al, 0, 1)
        TS:Create(bF, TweenInfo.new(0.15), {Size = UDim2.new(al, 0, 1, 0)}):Play()
        TS:Create(sK, TweenInfo.new(0.15), {Position = UDim2.new(al, 0, 0.5, 0)}):Play()
    end
    local function sV(v)
        cfg[sN] = math.clamp(v, mnV, mxV)
        lb.Text = string.format("%s: %.2f", sN, cfg[sN])
        ib.Text = tostring(cfg[sN])
        uV((cfg[sN] - mnV) / (mxV - mnV))
        if cTr and cTr.IsPlaying then
            if sN == "Speed" then cTr:AdjustSpeed(cfg["Speed"])
            elseif sN == "Weight" then local w = cfg["Weight"]; cTr:AdjustWeight(w == 0 and 0.001 or w)
            elseif sN == "Time Position" and cTr.Length > 0 then cTr.TimePosition = math.clamp(v, 0, 1) * cTr.Length end
        end
    end
    local iD = false
    local function uD(ip)
        local al = math.clamp((ip.Position.X - bB.AbsolutePosition.X) / bB.AbsoluteSize.X, 0, 1)
        local nV = math.floor((mnV + (mxV - mnV) * al) * 100) / 100
        sV(nV)
    end
    bB.InputBegan:Connect(function(ip)
        if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then iD = true; uD(ip) end
    end)
    sK.InputBegan:Connect(function(ip)
        if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then iD = true; uD(ip) end
    end)
    UIS.InputChanged:Connect(function(ip)
        if iD and (ip.UserInputType == Enum.UserInputType.MouseMovement or ip.UserInputType == Enum.UserInputType.Touch) then uD(ip) end
    end)
    UIS.InputEnded:Connect(function(ip)
        if ip.UserInputType == Enum.UserInputType.MouseButton1 or ip.UserInputType == Enum.UserInputType.Touch then iD = false end
    end)
    ib.FocusLost:Connect(function(eP)
        if eP then
            local p = tonumber(ib.Text)
            if p then sV(p) else ib.Text = tostring(cfg[sN]) end
        end
    end)
    cfg._s[sN] = sV
    sV(cfg[sN])
end

local function mkTg(sN)
    cfg[sN] = cfg[sN] or false
    local cn = Instance.new("Frame")
    cn.Size = UDim2.new(1, 0, 0, scl("Y", 40))
    cn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    cn.BackgroundTransparency = 0.4
    cn.Parent = stSF
    mkCr(cn, 6)
    mkSt(cn, Color3.fromRGB(50, 50, 70), 1)
    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(1, -scl("X", 90), 1, 0)
    lb.Position = UDim2.new(0, scl("X", 10), 0, 0)
    lb.BackgroundTransparency = 1
    lb.Text = sN
    lb.TextColor3 = Color3.new(1, 1, 1)
    lb.Font = Enum.Font.Gotham
    lb.TextScaled = true
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Parent = cn
    local tB = Instance.new("TextButton")
    tB.Size = UDim2.new(0, scl("X", 60), 0, scl("Y", 24))
    tB.Position = UDim2.new(1, -scl("X", 70), 0.5, -scl("Y", 12))
    tB.TextColor3 = Color3.new(1, 1, 1)
    tB.Font = Enum.Font.GothamBold
    tB.TextScaled = true
    tB.Parent = cn
    mkCr(tB, 4)
    mkSt(tB, Color3.fromRGB(100, 100, 140), 1)
    local function uV(st)
        tB.Text = st and "ON" or "OFF"
        tB.BackgroundColor3 = st and Color3.fromRGB(210, 210, 235) or Color3.fromRGB(30, 30, 80)
        tB.TextColor3 = st and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
        tB.BackgroundTransparency = 0.2
    end
    tB.MouseButton1Click:Connect(function()
        cfg[sN] = not cfg[sN]
        uV(cfg[sN])
    end)
    uV(cfg[sN])
    cfg._t[sN] = uV
end

function cfg:ES(n, v)
    local sF = self._s[n]; if sF then sF(v) end
end

function cfg:ET(n, v)
    local tF = self._t[n]; if tF then self[n] = v; tF(v) end
end

local function mkB(tx, cb)
    local cn = Instance.new("Frame")
    cn.Size = UDim2.new(1, 0, 0, scl("Y", 45))
    cn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    cn.BackgroundTransparency = 0.4
    cn.Parent = stSF
    mkCr(cn, 6)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -scl("X", 20), 1, -scl("Y", 10))
    b.Position = UDim2.new(0, scl("X", 10), 0, scl("Y", 5))
    b.BackgroundColor3 = Color3.fromRGB(30, 30, 80)
    b.BackgroundTransparency = 0.2
    b.Text = tx
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextScaled = true
    b.Parent = cn
    mkCr(b, 6)
    mkSt(b, Color3.fromRGB(100, 100, 140), 1)
    b.MouseButton1Click:Connect(function() if typeof(cb) == "function" then cb() end end)
    return b
end

local rstB = mkB("Reset Settings", function() end)
mkTg("Stop Emote When Moving")
mkTg("Looped")
mkSl("Speed", 0, 5, cfg["Speed"])
mkSl("Time Position", 0, 1, cfg["Time Position"])
mkSl("Weight", 0, 1, cfg["Weight"])
mkSl("Fade In", 0, 2, cfg["Fade In"])
mkSl("Fade Out", 0, 2, cfg["Fade Out"])
mkTg("Stop Other Animations On Play")
mkTg("High Priority")

rstB.MouseButton1Click:Connect(function()
    cfg:ET("Stop Emote When Moving", true)
    cfg:ET("Stop Other Animations On Play", true)
    cfg:ET("High Priority", true)
    cfg:ES("Fade In", 0.1)
    cfg:ES("Fade Out", 0.1)
    cfg:ES("Weight", 1)
    cfg:ES("Speed", 1)
    cfg:ES("Time Position", 0)
    cfg:ET("Freeze On Finish", false)
    cfg:ET("Looped", true)
end)

local sT = {
    {Enum.CatalogSortType.Relevance, "Relevance"},
    {Enum.CatalogSortType.PriceHighToLow, "Price H→L"},
    {Enum.CatalogSortType.PriceLowToHigh, "Price L→H"},
    {Enum.CatalogSortType.MostFavorited, "Most Fav"},
    {Enum.CatalogSortType.RecentlyCreated, "Recent"},
    {Enum.CatalogSortType.Bestselling, "Bestsell"}
}

local cSI = 1
local cSQ = ""
local cPC = nil
local cPN = 1
local cTId = 1

local function fCP(kw)
    if r6 then
        return {
            IsFinished = true,
            GetCurrentPage = function() return {{Id = 115314801778772, Name = "Dance If Youre The Best", AssetId = 115314801778772, Price = 0}} end,
            AdvanceToNextPageAsync = function() end
        }
    end
    local sP = CatalogSearchParams.new()
    sP.SearchKeyword = kw or ""
    sP.CategoryFilter = Enum.CatalogCategoryFilter.None
    sP.SalesTypeFilter = Enum.SalesTypeFilter.All
    sP.AssetTypes = {Enum.AvatarAssetType.EmoteAnimation}
    sP.IncludeOffSale = true
    sP.SortType = sT[cSI][1]
    sP.Limit = 10
    local s, r = pcall(function() return AES:SearchCatalog(sP) end)
    return s and r or nil
end

local function mkCCd(it)
    local cd = Instance.new("Frame")
    cd.Size = UDim2.new(0, scl("X", 120), 0, scl("Y", 180))
    cd.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    cd.BackgroundTransparency = 0.1
    mkCr(cd, 10)
    mkSt(cd, Color3.fromRGB(50, 50, 70), 1.5)
    
    local aI = it.AssetId or it.Id
    local tn = Instance.new("ImageLabel")
    tn.Size = UDim2.new(1, -scl("X", 10), 0, scl("Y", 90))
    tn.Position = UDim2.new(0, scl("X", 5), 0, scl("Y", 5))
    tn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    tn.BackgroundTransparency = 0.5
    tn.ScaleType = Enum.ScaleType.Fit
    tn.Image = "rbxthumb://type=Asset&id=" .. tonumber(aI) .. "&w=150&h=150"
    tn.Parent = cd
    mkCr(tn, 6)
    
    local nL = Instance.new("TextLabel")
    nL.Size = UDim2.new(1, -scl("X", 10), 0, scl("Y", 32))
    nL.Position = UDim2.new(0, scl("X", 5), 0, scl("Y", 100))
    nL.BackgroundTransparency = 1
    nL.Text = it.Name or "Unknown"
    nL.TextScaled = true
    nL.TextWrapped = true
    nL.Font = Enum.Font.GothamSemibold
    nL.TextColor3 = Color3.fromRGB(230, 230, 250)
    nL.Parent = cd
    
    mkPr(cd, it.Price)
    
    local sU = "https://www.roblox.com/catalog/" .. tonumber(it.Id)
    local lB = Instance.new("TextButton")
    lB.Parent = cd
    lB.Size = UDim2.new(0, scl("X", 26), 0, scl("Y", 26))
    lB.Position = UDim2.new(1, -scl("X", 31), 0, scl("Y", 10))
    lB.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    lB.BackgroundTransparency = 0.2
    lB.Text = "🔗"
    lB.Font = Enum.Font.GothamBold
    lB.TextScaled = true
    lB.TextColor3 = Color3.fromRGB(255, 255, 255)
    lB.AutoButtonColor = false
    mkCr(lB, 6)
    mkSt(lB, Color3.fromRGB(60, 60, 100), 1)
    lB.MouseButton1Click:Connect(function()
        if setclipboard then setclipboard(sU) end
        lB.Text = "✅"
        lB.BackgroundColor3 = Color3.fromRGB(40, 180, 80)
        task.wait(0.7)
        lB.Text = "🔗"
        lB.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    end)
    
    local pB = Instance.new("TextButton")
    pB.Size = UDim2.new(0.45, -scl("X", 5), 0, scl("Y", 26))
    pB.Position = UDim2.new(0, scl("X", 5), 1, -scl("Y", 32))
    pB.BackgroundColor3 = Color3.fromRGB(210, 210, 235)
    pB.BackgroundTransparency = 0.1
    pB.Text = "Play"
    pB.Font = Enum.Font.GothamBold
    pB.TextScaled = true
    pB.TextColor3 = Color3.fromRGB(10, 10, 10)
    pB.Parent = cd
    mkCr(pB, 6)
    pB.MouseButton1Click:Connect(function() plEmt(aI) end)
    
    local sB = Instance.new("TextButton")
    sB.Size = UDim2.new(0.45, -scl("X", 5), 0, scl("Y", 26))
    sB.Position = UDim2.new(0.55, 0, 1, -scl("Y", 32))
    sB.BackgroundColor3 = Color3.fromRGB(40, 100, 160) 
    sB.BackgroundTransparency = 0.2
    sB.Text = "Save"
    sB.Font = Enum.Font.GothamBold
    sB.TextScaled = true
    sB.TextColor3 = Color3.fromRGB(255, 255, 255)
    sB.Parent = cd
    mkCr(sB, 6)
    mkSt(sB, Color3.fromRGB(30, 90, 150), 1)
    sB.MouseButton1Click:Connect(function()
        local ex = false
        for _, sI in ipairs(sEmt) do
            if sI.Id == it.Id then ex = true; break end
        end
        if not ex then
            sB.Text = "..."
            task.spawn(function()
                local rI = gRId(aI)
                table.insert(sEmt, {
                    Id = it.Id, AssetId = aI, Name = it.Name or "Unknown",
                    AnimationId = "rbxassetid://" .. tostring(rI or aI),
                    Favorite = false, Price = it.Price or 0, Idx = #sEmt + 1
                })
                svEmt()
                sB.Text = "Saved!"
                sB.BackgroundColor3 = Color3.fromRGB(40, 180, 80)
                if rSvd then rSvd() end
                task.wait(1)
                sB.Text = "Save"
                sB.BackgroundColor3 = Color3.fromRGB(40, 100, 160)
            end)
        else
            sB.Text = "Already"
            task.wait(0.7)
            sB.Text = "Save"
        end
    end)
    return cd
end

local cSFm = Instance.new("ScrollingFrame")
cSFm.Size = UDim2.new(1, -scl("X", 16), 1, -scl("Y", 100))
cSFm.Position = UDim2.new(0, scl("X", 8), 0, scl("Y", 36))
cSFm.CanvasSize = UDim2.new(0, 0, 0, 0)
cSFm.ScrollBarThickness = 6
cSFm.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 140)
cSFm.BackgroundTransparency = 1
cSFm.Parent = cFm

local cGL = Instance.new("UIGridLayout", cSFm)
cGL.CellSize = UDim2.new(0, scl("X", 120), 0, scl("Y", 180))
cGL.CellPadding = UDim2.new(0, scl("X", 8), 0, scl("Y", 8))

local eCL = Instance.new("TextLabel", cSFm)
eCL.Size = UDim2.new(1, 0, 0, scl("Y", 36))
eCL.Position = UDim2.new(0, 0, 0.5, -scl("Y", 18))
eCL.BackgroundTransparency = 1
eCL.Text = "Nothing Silly Here :3 (except me)"
eCL.TextColor3 = Color3.new(1, 1, 1)
eCL.Font = Enum.Font.GothamBold
eCL.TextScaled = true
eCL.Visible = false

local cPrvB = Instance.new("TextButton", cFm)
cPrvB.Size = UDim2.new(0.4, -scl("X", 6), 0, scl("Y", 32))
cPrvB.Position = UDim2.new(0, scl("X", 4), 1, -scl("Y", 36))
cPrvB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
cPrvB.BackgroundTransparency = 0.2
cPrvB.Text = "< Prev"
cPrvB.Font = Enum.Font.GothamBold
cPrvB.TextScaled = true
cPrvB.TextColor3 = Color3.new(1, 1, 1)
mkCr(cPrvB, 6)
mkSt(cPrvB, Color3.fromRGB(60, 60, 100), 1)

local cNxtB = Instance.new("TextButton", cFm)
cNxtB.Size = UDim2.new(0.4, -scl("X", 6), 0, scl("Y", 32))
cNxtB.Position = UDim2.new(0.6, scl("X", 2), 1, -scl("Y", 36))
cNxtB.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
cNxtB.BackgroundTransparency = 0.2
cNxtB.Text = "Next >"
cNxtB.Font = Enum.Font.GothamBold
cNxtB.TextScaled = true
cNxtB.TextColor3 = Color3.new(1, 1, 1)
mkCr(cNxtB, 6)
mkSt(cNxtB, Color3.fromRGB(60, 60, 100), 1)

local cPgB = Instance.new("TextBox", cFm)
cPgB.Size = UDim2.new(0.2, 0, 0, scl("Y", 32))
cPgB.Position = UDim2.new(0.4, scl("X", 2), 1, -scl("Y", 36))
cPgB.BackgroundTransparency = 1
cPgB.Font = Enum.Font.Gotham
cPgB.TextScaled = true
cPgB.TextColor3 = Color3.new(1, 1, 1)
cPgB.Text = "1 / Enter page"

local pEL = Instance.new("TextLabel", cFm)
pEL.Size = UDim2.new(0.3, 0, 0, scl("Y", 24))
pEL.Position = UDim2.new(0.35, 0, 1, -scl("Y", 68))
pEL.BackgroundTransparency = 1
pEL.TextColor3 = Color3.fromRGB(190, 190, 220)
pEL.Font = Enum.Font.Gotham
pEL.TextScaled = true
pEL.Text = ""
pEL.Visible = false

local function uPUI()
    cPrvB.Visible = (cPN > 1)
    if cPC and typeof(cPC.IsFinished) == "boolean" then
        cNxtB.Visible = not cPC.IsFinished
    else cNxtB.Visible = true end
end

local cRId = 0
local function rCP(pD)
    cRId = cRId + 1
    local mR = cRId
    cPgB.Text = "Loading..."
    for _, c in ipairs(cSFm:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    local it = nil
    local s, r = pcall(function() return pD:GetCurrentPage() end)
    if s then it = r else cPgB.Text = "ERROR"; return end
    if mR ~= cRId then return end
    if it and #it > 0 then
        eCL.Visible = false
        local mTI = cTId
        local sT = os.clock()
        for _, i in ipairs(it) do
            if cTId ~= mTI or mR ~= cRId then break end
            local cd = mkCCd(i)
            cd.Parent = cSFm
            if os.clock() - sT > 0.005 then
                RS.RenderStepped:Wait()
                sT = os.clock()
            end
        end
    else
        eCL.Visible = true
    end
    if mR == cRId then
        cSFm.CanvasSize = UDim2.new(0, 0, 0, cGL.AbsoluteContentSize.Y + 8)
        cPgB.Text = tostring(cPN) .. " / Enter page"
        uPUI()
    end
end

local function gPO(tP)
    local iP = fCP(cSQ)
    if not iP then return nil end
    for i = 2, tP do
        if iP.IsFinished then break end
        local s = pcall(function() iP:AdvanceToNextPageAsync() end)
        if not s then break end
    end
    return iP
end

local function pSr(q)
    cSQ = q or ""
    cPN = 1
    cPgB.Text = "Loading..."
    cPC = fCP(cSQ)
    if cPC then rCP(cPC) end
end

rfB.MouseButton1Click:Connect(function() pSr(sBx.Text) end)
sBx.FocusLost:Connect(function(eP) if eP then pSr(sBx.Text) end end)

srtB.MouseButton1Click:Connect(function()
    cSI = cSI % #sT + 1
    srtB.Text = "Sort: " .. sT[cSI][2]
    pSr(cSQ)
end)

local function gNP()
    if not cPC or cPC.IsFinished then return end
    local s = pcall(function() cPC:AdvanceToNextPageAsync() end)
    if s then
        cPN = cPN + 1
        rCP(cPC)
    else
        local tP = cPN + 1
        local nC = gPO(tP)
        if nC then
            cPC = nC
            cPN = math.min(tP, cPN + 1)
            rCP(cPC)
        end
    end
end

local function gPP()
    if not cPC or cPN <= 1 then return end
    local s = pcall(function() cPC:AdvanceToPreviousPageAsync() end)
    if s then
        cPN = math.max(1, cPN - 1)
        rCP(cPC)
    else
        local tP = math.max(1, cPN - 1)
        local nC = gPO(tP)
        if nC then
            cPC = nC
            cPN = tP
            rCP(cPC)
        end
    end
end

cNxtB.MouseButton1Click:Connect(gNP)
cPrvB.MouseButton1Click:Connect(gPP)

UIS.InputBegan:Connect(function(ip, gP)
    if gP then return end
    if ip.UserInputType == Enum.UserInputType.Keyboard then
        if ip.KeyCode == Enum.KeyCode.Right then gNP()
        elseif ip.KeyCode == Enum.KeyCode.Left then gPP() end
    end
end)

cPgB.FocusLost:Connect(function(eP)
    if not eP then return end
    local sn = cPgB.Text:gsub("%s+", "")
    local pN = tonumber(sn:match("%d+"))
    if not pN or pN < 1 then
        pEL.Text = "Invalid page"
        pEL.Visible = true
        task.delay(2, function() if pEL then pEL.Visible = false end end)
        cPgB.Text = tostring(cPN) .. " / Enter page"
        return
    end
    local tN = math.floor(pN)
    if tN == cPN then
        cPgB.Text = tostring(cPN) .. " / Enter page"
        return
    end
    cPgB.Text = "Loading..."
    local s, r = pcall(function() return gPO(tN) end)
    if not s or not r then
        pEL.Text = "Fetch failed"
        pEL.Visible = true
        task.delay(2, function() if pEL then pEL.Visible = false end end)
        cPgB.Text = tostring(cPN) .. " / Enter page"
        return
    end
    cPC = r
    cPN = math.max(1, tN)
    rCP(cPC)
end)

local function mkSCd(it)
    local cd = Instance.new("Frame")
    cd.Size = UDim2.new(0, scl("X", 120), 0, scl("Y", 200))
    cd.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    cd.BackgroundTransparency = 0.1
    mkCr(cd, 10)
    mkSt(cd, Color3.fromRGB(50, 50, 70), 1.5)
    
    local tn = Instance.new("ImageLabel")
    tn.Size = UDim2.new(1, -scl("X", 10), 0, scl("Y", 100))
    tn.Position = UDim2.new(0, scl("X", 5), 0, scl("Y", 5))
    tn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    tn.BackgroundTransparency = 0.5
    tn.ScaleType = Enum.ScaleType.Fit
    tn.Image = "rbxthumb://type=Asset&id=" .. tonumber(it.AssetId or it.Id) .. "&w=150&h=150"
    tn.Parent = cd
    mkCr(tn, 6)
    
    local nL = Instance.new("TextLabel")
    nL.Size = UDim2.new(1, -scl("X", 10), 0, scl("Y", 36))
    nL.Position = UDim2.new(0, scl("X", 5), 0, scl("Y", 110))
    nL.BackgroundTransparency = 1
    nL.Text = it.Name or "Unknown"
    nL.TextScaled = true
    nL.TextWrapped = true
    nL.Font = Enum.Font.GothamSemibold
    nL.TextColor3 = Color3.fromRGB(230, 230, 250)
    nL.Parent = cd
    
    mkPr(cd, it.Price)
    
    local pB = Instance.new("TextButton")
    pB.Size = UDim2.new(0.45, -scl("X", 5), 0, scl("Y", 26))
    pB.Position = UDim2.new(0, scl("X", 5), 1, -scl("Y", 32))
    pB.BackgroundColor3 = Color3.fromRGB(210, 210, 235)
    pB.BackgroundTransparency = 0.1
    pB.Text = "Play"
    pB.Font = Enum.Font.GothamBold
    pB.TextScaled = true
    pB.TextColor3 = Color3.fromRGB(10, 10, 10)
    pB.Parent = cd
    mkCr(pB, 6)
    pB.MouseButton1Click:Connect(function() plEmt(it.Id) end)
    
    local rB = Instance.new("TextButton")
    rB.Size = UDim2.new(0.45, -scl("X", 5), 0, scl("Y", 26))
    rB.Position = UDim2.new(0.55, 0, 1, -scl("Y", 32))
    rB.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    rB.BackgroundTransparency = 0.2
    rB.Text = "Remove"
    rB.Font = Enum.Font.GothamBold
    rB.TextScaled = true
    rB.TextColor3 = Color3.fromRGB(255, 255, 255)
    rB.Parent = cd
    mkCr(rB, 6)
    mkSt(rB, Color3.fromRGB(120, 40, 40), 1)
    
    local cB = Instance.new("TextButton")
    cB.Size = UDim2.new(0, scl("X", 26), 0, scl("Y", 26))
    cB.Position = UDim2.new(1, -scl("X", 31), 0, scl("Y", 10))
    cB.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    cB.BackgroundTransparency = 0.2
    cB.Text = "📋"
    cB.Font = Enum.Font.GothamBold
    cB.TextScaled = true
    cB.TextColor3 = Color3.new(1, 1, 1)
    cB.Parent = cd
    mkCr(cB, 6)
    mkSt(cB, Color3.fromRGB(60, 60, 100), 1)
    cB.MouseButton1Click:Connect(function()
        if setclipboard then setclipboard(it.AnimationId:gsub("rbxassetid://", "")) end
        cB.Text = "✅"
        cB.BackgroundColor3 = Color3.fromRGB(40, 180, 80)
        task.wait(0.7)
        cB.Text = "📋"
        cB.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    end)
    
    local fB = Instance.new("TextButton")
    fB.Size = UDim2.new(0, scl("X", 26), 0, scl("Y", 26))
    fB.Position = UDim2.new(1, -scl("X", 31), 0, scl("Y", 42))
    fB.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    fB.BackgroundTransparency = 0.2
    fB.Text = it.Favorite and "★" or "☆"
    fB.Font = Enum.Font.GothamBold
    fB.TextScaled = true
    fB.TextColor3 = it.Favorite and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(190, 190, 220)
    fB.Parent = cd
    mkCr(fB, 6)
    mkSt(fB, Color3.fromRGB(60, 60, 100), 1)
    fB.MouseButton1Click:Connect(function()
        it.Favorite = not it.Favorite
        fB.Text = it.Favorite and "★" or "☆"
        fB.TextColor3 = it.Favorite and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(190, 190, 220)
        svEmt()
        if rSvd then rSvd() end
    end)
    
    rB.MouseButton1Click:Connect(function()
        for i, sI in ipairs(sEmt) do
            if sI.Id == it.Id then
                table.remove(sEmt, i)
                svEmt()
                if rSvd then rSvd() end
                break
            end
        end
    end)
    return cd
end

local sSrtI = 1
local sSrtA = {"Newest", "Oldest", "A-Z", "Z-A", "Price H-L", "Price L-H"}
local sPN = 1
local sRId = 0
local sMxP = 1

sSrtB.MouseButton1Click:Connect(function()
    sSrtI = (sSrtI % #sSrtA) + 1
    sSrtB.Text = "Sort: " .. sSrtA[sSrtI]
    sPN = 1
    rSvd()
end)

sPgB.FocusLost:Connect(function(eP)
    if eP then
        local p = tonumber(sPgB.Text:match("%d+"))
        if p then
            sPN = math.clamp(p, 1, sMxP)
            rSvd()
        else sPgB.Text = sPN .. " / " .. sMxP end
    end
end)

sPrvB.MouseButton1Click:Connect(function()
    if sPN > 1 then sPN = sPN - 1; rSvd() end
end)

sNxtB.MouseButton1Click:Connect(function()
    if sPN < sMxP then sPN = sPN + 1; rSvd() end
end)

rSvd = function()
    sRId = sRId + 1
    local mR = sRId
    for _, c in ipairs(sSFm:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    local sQ = (sSBx.Text or ""):lower()
    local fL = {}
    
    for _, it in ipairs(sEmt) do
        if sQ == "" or (it.Name and it.Name:lower():find(sQ)) then
            local pass = true
            if f_FavOnly and not it.Favorite then pass = false end
            local p = tonumber(it.Price) or 0
            if f_MaxPrice >= 0 and p > f_MaxPrice then pass = false end
            if f_MinPrice >= 0 and p < f_MinPrice then pass = false end
            
            if pass then table.insert(fL, it) end
        end
    end
    
    table.sort(fL, function(a, b)
        if a.Favorite ~= b.Favorite then return a.Favorite end
        if sSrtI == 1 then return (a.Idx or 0) > (b.Idx or 0)
        elseif sSrtI == 2 then return (a.Idx or 0) < (b.Idx or 0)
        elseif sSrtI == 3 then return (a.Name or ""):lower() < (b.Name or ""):lower()
        elseif sSrtI == 4 then return (a.Name or ""):lower() > (b.Name or ""):lower()
        elseif sSrtI == 5 then return (tonumber(a.Price) or 0) > (tonumber(b.Price) or 0)
        elseif sSrtI == 6 then return (tonumber(a.Price) or 0) < (tonumber(b.Price) or 0) end
        return false
    end)
    sMxP = math.max(1, math.ceil(#fL / 12))
    if sPN > sMxP then sPN = sMxP end
    sPgB.Text = sPN .. " / " .. sMxP
    sPrvB.Visible = (sPN > 1)
    sNxtB.Visible = (sPN < sMxP)
    local st = (sPN - 1) * 12 + 1
    local en = math.min(st + 11, #fL)
    if #fL > 0 then
        eSL.Visible = false
        local mTI = cTId
        local sT = os.clock()
        for i = st, en do
            if cTId ~= mTI or mR ~= sRId then break end
            local cd = mkSCd(fL[i])
            cd.Parent = sSFm
            if os.clock() - sT > 0.005 then
                RS.RenderStepped:Wait()
                sT = os.clock()
            end
        end
    else
        eSL.Visible = true
    end
    if mR == sRId then
        sSFm.CanvasSize = UDim2.new(0, 0, 0, sGL.AbsoluteContentSize.Y + 8)
    end
end

cTb.MouseButton1Click:Connect(function()
    cTId = cTId + 1
    cFm.Visible = true; sFm.Visible = false
    cTb.BackgroundColor3 = Color3.fromRGB(30, 30, 80)
    sTb.BackgroundColor3 = Color3.fromRGB(20, 50, 20)
end)

sSBx:GetPropertyChangedSignal("Text"):Connect(function()
    sPN = 1; rSvd()
end)

sTb.MouseButton1Click:Connect(function()
    cTId = cTId + 1
    cFm.Visible = false; sFm.Visible = true
    cTb.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
    sTb.BackgroundColor3 = Color3.fromRGB(30, 80, 30)
    rSvd()
end)

pSr("")

local function tMUI() mG.Enabled = not mG.Enabled end

local tG = Instance.new("ScreenGui")
tG.Name = "ToggleButtonGui"
tG.ResetOnSpawn = false
tG.Parent = cG
tG.Enabled = true

local tB = Instance.new("TextButton")
tB.Parent = tG
tB.Text = "G"
tB.Font = Enum.Font.GothamSemibold
tB.TextScaled = true
tB.Size = UDim2.new(0, 50, 0, 50)
tB.Position = UDim2.new(0, 20, 0.5, -50)
tB.AnchorPoint = Vector2.new(0, 0.5)
tB.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
tB.BackgroundTransparency = 0.2
tB.TextColor3 = Color3.new(1, 1, 1)
tB.Active = true
pcall(function() tB.Draggable = true end)
mkCr(tB, 12)
mkSt(tB, Color3.fromRGB(60, 60, 100), 2)
local aRC = Instance.new("UIAspectRatioConstraint")
aRC.Parent = tB
aRC.AspectRatio = 1
tB.MouseButton1Click:Connect(tMUI)

UIS.InputBegan:Connect(function(ip, gP)
    if gP then return end
    if ip.UserInputType == Enum.UserInputType.Keyboard and ip.KeyCode == Enum.KeyCode.G then tMUI() end
end)

mG.Enabled = true
rSvd()

task.spawn(function()
    local function sCl(c)
        local h = c:WaitForChild("HumanoidRootPart")
        local bP = {}
        h.CanCollide = true
        local function aP(p)
            if p:IsA("BasePart") and p ~= h then table.insert(bP, p) end
        end
        for _, p in pairs(c:GetDescendants()) do aP(p) end
        local dC = c.DescendantAdded:Connect(aP)
        local hC
        hC = RS.Heartbeat:Connect(function()
            if not c or not c.Parent then hC:Disconnect(); dC:Disconnect(); return end
            for i = 1, #bP do
                local p = bP[i]
                if p and p.Parent then p.CanCollide = false end
            end
        end)
    end
    if lP.Character then sCl(lP.Character) end
    lP.CharacterAdded:Connect(sCl)
end)

]===]

Embedded.COPY = [===[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer

local map = {
	["rbxassetid://333333333"] = "7yd7 Dance",
	["rbxassetid://444444444"] = "7yd7 Laugh",
	["rbxassetid://555555555"] = "Celestial Sit",
	["rbxassetid://666666666"] = "Celestial Wave",
}

local emoteMimicGui = Instance.new("ScreenGui")
emoteMimicGui.Name = "EmoteMimicGui"
emoteMimicGui.ResetOnSpawn = false
emoteMimicGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 250, 0, 300)
mainFrame.Position = UDim2.new(0.5, -125, 0.5, -150)
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = emoteMimicGui
local mainFrameCorner = Instance.new("UICorner")
mainFrameCorner.CornerRadius = UDim.new(0, 8)
mainFrameCorner.Parent = mainFrame
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 30)
titleLabel.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
titleLabel.Text = " 🎭 Lakshy Emote Mirror"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame
local titleLabelCorner = Instance.new("UICorner")
titleLabelCorner.CornerRadius = UDim.new(0, 8)
titleLabelCorner.Parent = titleLabel
local contentContainerFrame = Instance.new("Frame")
contentContainerFrame.Name = "ContentContainer"
contentContainerFrame.Size = UDim2.new(1, 0, 1, -30)
contentContainerFrame.Position = UDim2.new(0, 0, 0, 30)
contentContainerFrame.BackgroundTransparency = 1
contentContainerFrame.Parent = mainFrame
local textButton = Instance.new("TextButton")
textButton.Size = UDim2.new(0, 30, 0, 30)
textButton.Position = UDim2.new(1, -60, 0, 0)
textButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
textButton.Text = "—"
textButton.TextColor3 = Color3.new(1, 1, 1)
textButton.Font = Enum.Font.SourceSansBold
textButton.TextSize = 20
textButton.Parent = titleLabel
textButton.ZIndex = 2
local xButton = Instance.new("TextButton")
xButton.Size = UDim2.new(0, 30, 0, 30)
xButton.Position = UDim2.new(1, -30, 0, 0)
xButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
xButton.Text = "X"
xButton.TextColor3 = Color3.new(1, 1, 1)
xButton.Font = Enum.Font.SourceSansBold
xButton.Parent = titleLabel
xButton.ZIndex = 2
local flag = false
local size = mainFrame.Size

textButton.MouseButton1Click:Connect(function()
	local flag2 = not flag
	if not flag2 then
		mainFrame.Size = size
		contentContainerFrame.Visible = true
		textButton.Text = "—"
	else
		size = mainFrame.Size
		contentContainerFrame.Visible = false
		mainFrame.Size = UDim2.new(0, size.X.Offset, 0, 30)
		textButton.Text = "□"
	end
	flag = flag2
end)

xButton.MouseButton1Click:Connect(function()
	emoteMimicGui:Destroy()
end)

local playerList = Instance.new("ScrollingFrame")
playerList.Name = "PlayerList"
playerList.Size = UDim2.new(0.9, 0, 0.5, 0)
playerList.Position = UDim2.new(0.05, 0, 0.05, 0)
playerList.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
playerList.BorderSizePixel = 0
playerList.CanvasSize = UDim2.new(0, 0, 0, 0)
playerList.Parent = contentContainerFrame
local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Parent = playerList
playerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
playerListLayout.Padding = UDim.new(0, 4)
local mirrorOnButton = Instance.new("TextButton")
mirrorOnButton.Size = UDim2.new(0.4, 0, 0, 35)
mirrorOnButton.Position = UDim2.new(0.08, 0, 0.65, 0)
mirrorOnButton.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
mirrorOnButton.Text = "▶ Mirror ON"
mirrorOnButton.TextColor3 = Color3.new(1, 1, 1)
mirrorOnButton.Font = Enum.Font.SourceSansBold
mirrorOnButton.TextSize = 13
mirrorOnButton.Parent = contentContainerFrame
local mirrorOnButtonCorner = Instance.new("UICorner")
mirrorOnButtonCorner.CornerRadius = UDim.new(0, 6)
mirrorOnButtonCorner.Parent = mirrorOnButton
local mirrorOffButton = Instance.new("TextButton")
mirrorOffButton.Size = UDim2.new(0.4, 0, 0, 35)
mirrorOffButton.Position = UDim2.new(0.52, 0, 0.65, 0)
mirrorOffButton.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
mirrorOffButton.Text = "⏹ Mirror OFF"
mirrorOffButton.TextColor3 = Color3.new(1, 1, 1)
mirrorOffButton.Font = Enum.Font.SourceSansBold
mirrorOffButton.TextSize = 13
mirrorOffButton.Parent = contentContainerFrame
local mirrorOffButtonCorner = Instance.new("UICorner")
mirrorOffButtonCorner.CornerRadius = UDim.new(0, 6)
mirrorOffButtonCorner.Parent = mirrorOffButton
local selectAPlayerLabel = Instance.new("TextLabel")
selectAPlayerLabel.Size = UDim2.new(1, 0, 0, 50)
selectAPlayerLabel.Position = UDim2.new(0, 0, 0.81, 0)
selectAPlayerLabel.BackgroundTransparency = 1
selectAPlayerLabel.Text = "Select a player to mirror"
selectAPlayerLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
selectAPlayerLabel.Font = Enum.Font.SourceSansItalic
selectAPlayerLabel.TextSize = 14
selectAPlayerLabel.TextWrapped = true
selectAPlayerLabel.Parent = contentContainerFrame
local enabled = false
local position, position2

titleLabel.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		enabled = true
		position = input.Position
		position2 = mainFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if
		enabled
		and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
		and enabled
		and position2
	then
		local delta = input.Position - position
		mainFrame.Position = UDim2.new(
			position2.X.Scale,
			position2.X.Offset + delta.X,
			position2.Y.Scale,
			position2.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		enabled = false
	end
end)

local player
local enabled2 = false
local humanoid, animation, value, connection

local function onHeartbeat()
	if not enabled2 or not player then
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if animation then
			animation:Stop()
			animation = nil
		end
		value = nil
		return
	end
	local character = player.Character
	local character2 = LocalPlayer.Character
	if character and character.Parent and character2 and character2.Parent then
		local humanoid2 = character:FindFirstChild("Humanoid")
		local humanoid3 = character2:FindFirstChild("Humanoid")
		if humanoid2 and humanoid3 then
			local animator = humanoid2:FindFirstChild("Animator")
			if not humanoid then
				humanoid = humanoid3:FindFirstChild("Animator")
			end
			if humanoid and animator then
				local playingAnimationTracks = animator:GetPlayingAnimationTracks()
				if #playingAnimationTracks ~= 0 then
					local object = playingAnimationTracks[1]
					local animation2 = object.Animation
					if animation2 then
						local animationId = animation2.AnimationId
						if animationId ~= value then
							if animation then
								animation:Stop()
								animation = nil
							end
							local animation3 = Instance.new("Animation")
							animation3.AnimationId = animationId
							animation = humanoid:LoadAnimation(animation3)
							animation.Priority = Enum.AnimationPriority.Action2
							animation.Looped = object.Looped
							animation:Play()
							value = animationId
							local value2
							if animation2.Name and animation2.Name ~= "" and animation2.Name ~= "Animation" then
								value2 = animation2.Name
							elseif not map[animationId] then
								value2 = nil
							else
								value2 = map[animationId]
							end
							if not value2 then
								selectAPlayerLabel.Text = "🎵 Mirroring: " .. animationId .. "\nEmote: (loading...)"
								local amount = tonumber(string.match(animationId, "rbxassetid://(%d+)"))
								if amount then
									task.spawn(function()
										local ok, result = pcall(function()
											return MarketplaceService:GetProductInfo(amount, Enum.InfoType.Asset)
										end)
										if ok and result and value == animationId then
											selectAPlayerLabel.Text = "🎵 Mirroring: "
												.. animationId
												.. "\nEmote: "
												.. (result.Name or "Emote")
										end
									end)
								end
							else
								selectAPlayerLabel.Text = "🎵 Mirroring: " .. animationId .. "\nEmote: " .. value2
							end
						end
						if animation and object.IsPlaying then
							animation.TimePosition = object.TimePosition
							animation:AdjustSpeed(object.Speed)
						end
					end
				elseif animation then
					animation:Stop()
					animation = nil
					value = nil
					selectAPlayerLabel.Text = "Waiting for " .. player.Name .. "..."
				end
			end
		end
	end
end



local function onPlayerAdded()
	for _, child in ipairs(playerList:GetChildren()) do
		if not child:IsA("TextButton") then
			continue
		end
		child:Destroy()
	end
	for _, player2 in ipairs(Players:GetPlayers()) do
		if player2 == LocalPlayer then
			continue
		end
		local textButton = Instance.new("TextButton")
		textButton.Size = UDim2.new(1, 0, 0, 28)
		textButton.BackgroundColor3 = player == player2 and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(45, 45, 45)
		textButton.Text = "🎮 " .. player2.DisplayName
		textButton.TextColor3 = Color3.new(1, 1, 1)
		textButton.Font = Enum.Font.SourceSans
		textButton.TextSize = 14
		textButton.Parent = playerList
		textButton.MouseButton1Click:Connect(function()
			player = player2
			enabled2 = false
			if connection then
				connection:Disconnect()
				connection = nil
			end
			if animation then
				animation:Stop()
				animation = nil
			end
			value = nil
			selectAPlayerLabel.Text = "Mirror stopped"
			selectAPlayerLabel.Text = "Selected: " .. player2.Name .. " (Press Mirror ON)"
			onPlayerAdded()
		end)
	end
	playerList.CanvasSize = UDim2.new(0, 0, 0, playerListLayout.AbsoluteContentSize.Y)
end

Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player2)
	if player == player2 then
		player = nil
		enabled2 = false
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if animation then
			animation:Stop()
			animation = nil
		end
		value = nil
		selectAPlayerLabel.Text = "Mirror stopped"
		selectAPlayerLabel.Text = "Player left! Select someone else"
	end
	onPlayerAdded()
end)

LocalPlayer.CharacterAdded:Connect(function(character)
	task.wait(0.5)
	humanoid = character:WaitForChild("Humanoid"):WaitForChild("Animator")
end)

if LocalPlayer.Character then
	local humanoid2 = LocalPlayer.Character:FindFirstChild("Humanoid")
	if humanoid2 then
		humanoid = humanoid2:FindFirstChild("Animator")
	end
end

onPlayerAdded()

mirrorOnButton.MouseButton1Click:Connect(function()
	if not player then
		selectAPlayerLabel.Text = "Select a player first!"
		return
	end
	if connection then
		return
	end
	enabled2 = true
	value = nil
	connection = RunService.Heartbeat:Connect(onHeartbeat)
	selectAPlayerLabel.Text = "🔄 Mirroring: " .. (player and player.Name or "?")
end)

mirrorOffButton.MouseButton1Click:Connect(function()
	enabled2 = false
	if connection then
		connection:Disconnect()
		connection = nil
	end
	if animation then
		animation:Stop()
		animation = nil
	end
	value = nil
	selectAPlayerLabel.Text = "Mirror stopped"
end)

]===]

Embedded.STAND = [===[
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local text = "BACK"
local enabled = false
local standByGui = Instance.new("ScreenGui")
standByGui.Parent = game.CoreGui
standByGui.Name = "StandByGUI"
standByGui.ResetOnSpawn = false
local frame = Instance.new("Frame")
frame.Parent = standByGui
frame.Size = UDim2.new(0, 300, 0, 210)
frame.Position = UDim2.new(0.02, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Active = true
Instance.new("UICorner", frame)
local standByLakshyLabel = Instance.new("TextLabel")
standByLakshyLabel.Parent = frame
standByLakshyLabel.Size = UDim2.new(1, 0, 0, 30)
standByLakshyLabel.Text = "Stand By (LAKSHY)"
standByLakshyLabel.TextScaled = true
standByLakshyLabel.TextColor3 = Color3.new(1, 1, 1)
standByLakshyLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
standByLakshyLabel.BorderSizePixel = 0
standByLakshyLabel.Active = true
Instance.new("UICorner", standByLakshyLabel)
local enabled2 = false
local size = frame.Size
local textButton = Instance.new("TextButton")
textButton.Parent = frame
textButton.Size = UDim2.new(0, 30, 0, 30)
textButton.Position = UDim2.new(1, -35, 0, 0)
textButton.Text = "-"
textButton.TextScaled = true
textButton.TextColor3 = Color3.new(1, 1, 1)
textButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
textButton.BorderSizePixel = 0
Instance.new("UICorner", textButton)
local enabled3 = false
local position, position2

standByLakshyLabel.InputBegan:Connect(function(input)
	if
		not enabled2
		and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
	then
		enabled3 = true
		position = input.Position
		position2 = frame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				enabled3 = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if
		not enabled2
		and enabled3
		and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
	then
		local delta = input.Position - position
		frame.Position = UDim2.new(
			position2.X.Scale,
			position2.X.Offset + delta.X,
			position2.Y.Scale,
			position2.Y.Offset + delta.Y
		)
	end
end)

local textBox = Instance.new("TextBox")
textBox.Parent = frame
textBox.Size = UDim2.new(0.9, 0, 0, 30)
textBox.Position = UDim2.new(0.05, 0, 0.25, 0)
textBox.PlaceholderText = "Enter Username or DisplayName"
textBox.Text = ""
textBox.TextColor3 = Color3.new(1, 1, 1)
textBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
textBox.BorderSizePixel = 0
textBox.ClearTextOnFocus = false
Instance.new("UICorner", textBox)
local modeButton = Instance.new("TextButton")
modeButton.Parent = frame
modeButton.Size = UDim2.new(0.9, 0, 0, 30)
modeButton.Position = UDim2.new(0.05, 0, 0.45, 0)
modeButton.Text = "Mode: BACK"
modeButton.TextColor3 = Color3.new(1, 1, 1)
modeButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
modeButton.BorderSizePixel = 0
Instance.new("UICorner", modeButton)
local list = {"BACK", "FRONT", "LEFT", "RIGHT"}
local index = 1

modeButton.MouseButton1Click:Connect(function()
	index = index + 1
	if #list < index then
		index = 1
	end
	text = list[index]
	modeButton.Text = "Mode: " .. text
end)

local startButton = Instance.new("TextButton")
startButton.Parent = frame
startButton.Size = UDim2.new(0.42, 0, 0, 30)
startButton.Position = UDim2.new(0.05, 0, 0.7, 0)
startButton.Text = "START"
startButton.TextColor3 = Color3.new(1, 1, 1)
startButton.BackgroundColor3 = Color3.fromRGB(50, 170, 50)
startButton.BorderSizePixel = 0
Instance.new("UICorner", startButton)
local stopButton = Instance.new("TextButton")
stopButton.Parent = frame
stopButton.Size = UDim2.new(0.42, 0, 0, 30)
stopButton.Position = UDim2.new(0.53, 0, 0.7, 0)
stopButton.Text = "STOP"
stopButton.TextColor3 = Color3.new(1, 1, 1)
stopButton.BackgroundColor3 = Color3.fromRGB(170, 50, 50)
stopButton.BorderSizePixel = 0
Instance.new("UICorner", stopButton)
local statusLabel = Instance.new("TextLabel")
statusLabel.Parent = frame
statusLabel.Size = UDim2.new(0.9, 0, 0, 25)
statusLabel.Position = UDim2.new(0.05, 0, 0.88, 0)
statusLabel.Text = "Status: OFF"
statusLabel.TextScaled = true
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.BackgroundTransparency = 1



local function updateVisible(visible)
	for _, child in pairs(frame:GetChildren()) do
		if not child:IsA("GuiObject") or child == standByLakshyLabel or child == textButton then
			continue
		end
		child.Visible = visible
	end
end

textButton.MouseButton1Click:Connect(function()
	enabled2 = not enabled2
	if not enabled2 then
		frame:TweenSize(size, "Out", "Quad", 0.2, true)
		updateVisible(true)
		textButton.Text = "-"
		return
	end
	frame:TweenSize(UDim2.new(0, 300, 0, 30), "Out", "Quad", 0.2, true)
	updateVisible(false)
	textButton.Text = "+"
end)

local function getPlayer(text)
	local text2 = tostring(text):lower()
	if text2 ~= "" then
		for _, player in pairs(Players:GetPlayers()) do
			local text3 = player.Name:lower()
			local text4 = player.DisplayName:lower()
			if text3:sub(1, #text2) == text2 or text4:sub(1, #text2) == text2 then
				return player
			end
		end
	end
	return nil
end

local bodyPosition

startButton.MouseButton1Click:Connect(function()
	enabled = true
	statusLabel.Text = "Status: ON"
end)

stopButton.MouseButton1Click:Connect(function()
	enabled = false
	statusLabel.Text = "Status: OFF"
	if bodyPosition then
		bodyPosition:Destroy()
		bodyPosition = nil
	end
end)

RunService.RenderStepped:Connect(function()
	if enabled then
		local player = getPlayer(textBox.Text)
		if not player or player == LocalPlayer then
			statusLabel.Text = "Status: ON (NO TARGET)"
			return
		else
			local humanoidRootPart = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):FindFirstChild(
				"HumanoidRootPart"
			)
			local humanoidRootPart2 = (player.Character or player.CharacterAdded:Wait()):FindFirstChild(
				"HumanoidRootPart"
			)
			if humanoidRootPart and humanoidRootPart2 then
				if not bodyPosition or bodyPosition.Parent ~= humanoidRootPart then
					if bodyPosition then
						bodyPosition:Destroy()
					end
					bodyPosition = Instance.new("BodyPosition")
					bodyPosition.MaxForce = Vector3.new(10000000, 10000000, 10000000)
					bodyPosition.P = 50000
					bodyPosition.D = 200
					bodyPosition.Parent = humanoidRootPart
				end
				local amount
				if text == "FRONT" then
					amount = humanoidRootPart2.CFrame.LookVector * 5
				elseif text == "BACK" then
					amount = -humanoidRootPart2.CFrame.LookVector * 5
				elseif text == "LEFT" then
					amount = -humanoidRootPart2.CFrame.RightVector * 5
				elseif text == "RIGHT" then
					amount = humanoidRootPart2.CFrame.RightVector * 5
				end
				bodyPosition.Position = humanoidRootPart2.Position + amount
				humanoidRootPart.CFrame = CFrame.new(humanoidRootPart.Position) * CFrame.Angles(0, math.rad(humanoidRootPart2.Orientation.Y), 0)
				statusLabel.Text = "Status: ON (" .. player.Name .. ")"
				return
			end
		end
	elseif bodyPosition then
		bodyPosition:Destroy()
		bodyPosition = nil
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	if bodyPosition then
		bodyPosition:Destroy()
		bodyPosition = nil
	end
end)

]===]

Embedded.HEAD = [===[
--// 🔥 HEAD STAND (ULTRA FAST + REALTIME + MINIMIZE + DRAG PC/MOBILE)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local HEIGHT = 13 -- 🔥 change this to adjust height
local running = false
local minimized = false

--------------------------------------------------
-- GUI
--------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Parent = game.CoreGui
gui.Name = "HeadStandGUI"
gui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.new(0, 260, 0, 170)
frame.Position = UDim2.new(0.02, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.BorderSizePixel = 0
frame.Active = true

Instance.new("UICorner", frame)

local originalSize = frame.Size

--------------------------------------------------
-- TITLE
--------------------------------------------------

local title = Instance.new("TextLabel")
title.Parent = frame
title.Size = UDim2.new(1,0,0,30)
title.Text = "Head Stand (Username OR DisplayName)"
title.TextScaled = true
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(35,35,35)
title.BorderSizePixel = 0
title.Active = true

Instance.new("UICorner", title)

--------------------------------------------------
-- MINIMIZE BUTTON
--------------------------------------------------

local minBtn = Instance.new("TextButton")
minBtn.Parent = frame
minBtn.Size = UDim2.new(0,30,0,30)
minBtn.Position = UDim2.new(1,-35,0,0)
minBtn.Text = "-"
minBtn.TextScaled = true
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.BackgroundColor3 = Color3.fromRGB(70,70,70)
minBtn.BorderSizePixel = 0

Instance.new("UICorner", minBtn)

minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized

	if minimized then
		frame:TweenSize(UDim2.new(0,260,0,30), "Out", "Quad", 0.2, true)

		for _,v in pairs(frame:GetChildren()) do
			if v ~= title and v ~= minBtn and v:IsA("GuiObject") then
				v.Visible = false
			end
		end

		minBtn.Text = "+"
	else
		frame:TweenSize(originalSize, "Out", "Quad", 0.2, true)

		for _,v in pairs(frame:GetChildren()) do
			if v ~= title and v ~= minBtn and v:IsA("GuiObject") then
				v.Visible = true
			end
		end

		minBtn.Text = "-"
	end
end)

--------------------------------------------------
-- ✅ DRAG (PC + MOBILE)
--------------------------------------------------

local dragging = false
local dragStart
local startFramePos

local function updateDrag(input)
	local delta = input.Position - dragStart
	frame.Position = UDim2.new(
		startFramePos.X.Scale,
		startFramePos.X.Offset + delta.X,
		startFramePos.Y.Scale,
		startFramePos.Y.Offset + delta.Y
	)
end

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then

		dragging = true
		dragStart = input.Position
		startFramePos = frame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
	) then
		updateDrag(input)
	end
end)

--------------------------------------------------
-- TEXTBOX
--------------------------------------------------

local box = Instance.new("TextBox")
box.Parent = frame
box.Size = UDim2.new(0.9,0,0,30)
box.Position = UDim2.new(0.05,0,0.32,0)
box.PlaceholderText = "Enter Username OR DisplayName"
box.Text = ""
box.TextColor3 = Color3.new(1,1,1)
box.BackgroundColor3 = Color3.fromRGB(40,40,40)
box.BorderSizePixel = 0
box.ClearTextOnFocus = false

Instance.new("UICorner", box)

--------------------------------------------------
-- START BUTTON
--------------------------------------------------

local startBtn = Instance.new("TextButton")
startBtn.Parent = frame
startBtn.Size = UDim2.new(0.42,0,0,30)
startBtn.Position = UDim2.new(0.05,0,0.72,0)
startBtn.Text = "START"
startBtn.TextColor3 = Color3.new(1,1,1)
startBtn.BackgroundColor3 = Color3.fromRGB(50,170,50)
startBtn.BorderSizePixel = 0

Instance.new("UICorner", startBtn)

--------------------------------------------------
-- STOP BUTTON
--------------------------------------------------

local stopBtn = Instance.new("TextButton")
stopBtn.Parent = frame
stopBtn.Size = UDim2.new(0.42,0,0,30)
stopBtn.Position = UDim2.new(0.53,0,0.72,0)
stopBtn.Text = "STOP"
stopBtn.TextColor3 = Color3.new(1,1,1)
stopBtn.BackgroundColor3 = Color3.fromRGB(170,50,50)
stopBtn.BorderSizePixel = 0

Instance.new("UICorner", stopBtn)

--------------------------------------------------
-- HELPERS
--------------------------------------------------

local function getChar(plr)
	return plr.Character or plr.CharacterAdded:Wait()
end

-- SUPPORT USERNAME + DISPLAYNAME
local function findPlayer(name)
	name = name:lower()
	for _, p in pairs(Players:GetPlayers()) do
		if p.Name:lower():sub(1, #name) == name
		or p.DisplayName:lower():sub(1, #name) == name then
			return p
		end
	end
end

--------------------------------------------------
-- BODY POSITION
--------------------------------------------------

local bodyPos

local function setupBP(root)
	if bodyPos then bodyPos:Destroy() end

	bodyPos = Instance.new("BodyPosition")
	bodyPos.MaxForce = Vector3.new(1e7, 1e7, 1e7)
	bodyPos.P = 50000
	bodyPos.D = 200
	bodyPos.Parent = root
end

--------------------------------------------------
-- BUTTONS
--------------------------------------------------

startBtn.MouseButton1Click:Connect(function()
	running = true
end)

stopBtn.MouseButton1Click:Connect(function()
	running = false

	if bodyPos then
		bodyPos:Destroy()
		bodyPos = nil
	end
end)

--------------------------------------------------
-- MAIN LOOP
--------------------------------------------------

RunService.RenderStepped:Connect(function()

	if not running then return end

	local target = findPlayer(box.Text)
	if not target or target == player then return end

	local myRoot = getChar(player):FindFirstChild("HumanoidRootPart")
	local targetRoot = getChar(target):FindFirstChild("HumanoidRootPart")

	if not myRoot or not targetRoot then return end

	if not bodyPos or bodyPos.Parent ~= myRoot then
		setupBP(myRoot)
	end

	-- 🔥 ABOVE TARGET HEAD
	bodyPos.Position = targetRoot.Position + Vector3.new(0, HEIGHT, 0)

	-- FACE SAME DIRECTION
	myRoot.CFrame = CFrame.new(myRoot.Position) *
		CFrame.Angles(0, math.rad(targetRoot.Orientation.Y), 0)

	-- EXTRA SPEED BOOST
	myRoot.AssemblyLinearVelocity = Vector3.zero
end)

--------------------------------------------------
-- CLEANUP ON RESPAWN
--------------------------------------------------

player.CharacterAdded:Connect(function()
	if bodyPos then
		bodyPos:Destroy()
		bodyPos = nil
	end
end)
]===]

Embedded.SKY = [===[
local players = game:GetService("Players")
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local localPlayer = players.LocalPlayer
local humanoid = (localPlayer.Character or localPlayer.CharacterAdded:Wait()):WaitForChild("Humanoid")
local animator = humanoid:FindFirstChildOfClass("Animator")
if not animator then
    animator = Instance.new("Animator", humanoid)
end
localPlayer.CharacterAdded:Connect(function(character)
    humanoid = character:WaitForChild("Humanoid")
    animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
end)
local v1 = {}
local function f1(p1)
    local v2, v3 = pcall(function() return game:GetObjects(p1) end)
    if v2 and v3 and v3[1] and v3[1]:IsA("Animation") then
        return v3[1]
    end
end
local v4 = false
local v5 = 1
humanoid.StateChanged:Connect(function()
    if v4 then
        for index, value in ipairs(v1) do
            if not value.IsPlaying then
                value:Play()
                value:AdjustSpeed(v5)
            end
        end
    end
end)
local instance = Instance.new("ScreenGui", game.CoreGui)
instance.ResetOnSpawn = false
local instance2 = Instance.new("Frame", instance)
instance2.Size = UDim2.new(0, 260, 0, 200)
instance2.Position = UDim2.new(0.5, -130, 0.5, -100)
instance2.BackgroundColor3 = Color3.fromRGB(140, 0, 200)
instance2.Active = true
instance2.Draggable = true
Instance.new("UICorner", instance2)
local instance3 = Instance.new("TextLabel", instance2)
instance3.Size = UDim2.new(1, 0, 0, 30)
instance3.BackgroundTransparency = 1
instance3.Text = "sky destroyer v2 | AXEZZ"
instance3.TextColor3 = Color3.new(1, 1, 1)
instance3.Font = Enum.Font.GothamBold
instance3.TextSize = 14
local instance4 = Instance.new("TextButton", instance2)
instance4.Size = UDim2.new(0.8, 0, 0, 38)
instance4.Position = UDim2.new(0.1, 0, 0.28, 0)
instance4.Text = "BROKEN"
instance4.BackgroundColor3 = Color3.fromRGB(190, 0, 255)
instance4.TextColor3 = Color3.new(1, 1, 1)
instance4.Font = Enum.Font.GothamBold
instance4.TextSize = 16
Instance.new("UICorner", instance4)
local instance5 = Instance.new("TextButton", instance2)
instance5.Size = UDim2.new(0.8, 0, 0, 34)
instance5.Position = UDim2.new(0.1, 0, 0.52, 0)
instance5.Text = "STOP"
instance5.BackgroundColor3 = Color3.fromRGB(90, 0, 140)
instance5.TextColor3 = Color3.new(1, 1, 1)
instance5.Font = Enum.Font.GothamBold
instance5.TextSize = 14
Instance.new("UICorner", instance5)
local instance6 = Instance.new("TextLabel", instance2)
instance6.Size = UDim2.new(1, 0, 0, 20)
instance6.Position = UDim2.new(0, 0, 0.72, 0)
instance6.BackgroundTransparency = 1
instance6.Text = "Speed : 1"
instance6.TextColor3 = Color3.new(1, 1, 1)
instance6.Font = Enum.Font.GothamBold
instance6.TextSize = 13
local instance7 = Instance.new("Frame", instance2)
instance7.Size = UDim2.new(0.85, 0, 0, 14)
instance7.Position = UDim2.new(0.075, 0, 0.85, 0)
instance7.BackgroundColor3 = Color3.fromRGB(80, 0, 120)
Instance.new("UICorner", instance7)
local instance8 = Instance.new("Frame", instance7)
instance8.Size = UDim2.new(0, 26, 1, 8)
instance8.Position = UDim2.new(0, 0, -0.3, 0)
instance8.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", instance8)
local function f2(p2)
    local v6 = math.clamp((p2 - instance7.AbsolutePosition.X) / instance7.AbsoluteSize.X, 0, 1)
    instance8.Position = UDim2.new(
    v6, -instance8.AbsoluteSize.X / 2, instance8.Position.Y.Scale, instance8.Position.Y.Offset
    )
    v5 = math.max(1, math.floor(v6 * 100))
    instance6.Text = "Speed : " .. v5
    if v4 then
        for index2, value2 in ipairs(v1) do
            value2:AdjustSpeed(v5)
        end
    end
end
instance7.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        f2(input.Position.X)
    end
end)
instance7.InputChanged:Connect(function(input2)
    if input2.UserInputType == Enum.UserInputType.Touch
    or input2.UserInputType == Enum.UserInputType.MouseMovement then
        f2(input2.Position.X)
    end
end)
local instance9 = Instance.new("TextButton", instance)
instance9.Size = UDim2.new(0, 44, 0, 44)
instance9.Position = UDim2.new(0.02, 0, 0.5, 0)
instance9.Text = "X"
instance9.BackgroundColor3 = Color3.fromRGB(140, 0, 200)
instance9.TextColor3 = Color3.new(1, 1, 1)
instance9.Font = Enum.Font.GothamBold
instance9.TextSize = 18
instance9.Active = true
instance9.Draggable = true
Instance.new("UICorner", instance9)
instance9.MouseButton1Click:Connect(function()
    instance2.Visible = not instance2.Visible
    instance9.Text = instance2.Visible and "X" or "SHOW"
end)
instance4.MouseButton1Click:Connect(function()
    v4 = true
    for index3, value3 in ipairs(v1) do
    end
    v1 = {}
    local rbxassetid93224413172183 = f1("rbxassetid://93224413172183")
    if not rbxassetid93224413172183 then
        return warn("Emote gagal dimuat")
    else
        local loadAnimation = animator:LoadAnimation(rbxassetid93224413172183)
        loadAnimation.Looped = true
        loadAnimation.Priority = Enum.AnimationPriority.Action
        loadAnimation:Play()
        loadAnimation:AdjustSpeed(v5)
        table.insert(v1, loadAnimation)
        return
    end
end)
instance5.MouseButton1Click:Connect(function()
    v4 = false
    for index4, value4 in ipairs(v1) do
    end
    v1 = {}
end)
]===]

local function runEmbedded(code)
    local ok, err = pcall(function()
        local fn, perr = loadstring(code)
        if not fn then error(perr) end
        fn()
    end)
    if not ok then warn("[Other] failed: " .. tostring(err)) end
end

local OtherList = {
    { "OUTFIT REVEALER", "Reveal a player's outfit.", "shirt", function()
        sendChat("CELESTIAL OUTFIT REVEALER 💀 ___________________________SEARCH THE NAME OR ID IN THE AVATAR SHOP 🍃🍃____________________________GET WHOLE FIT INCLUDING BODY AND ANIMATIONS 👀🔥...")
        runRemote("https://pastefy.app/xqmGeByg/raw")
    end },
    { "7YD7 EMOTE", "Emote script.", "drama", function() runRemote("https://rawscripts.net/raw/Universal-Script-7yd7-I-Emote-Script-48024") end },
    { "CELESTIAL EMOTE", "Emote menu.", "sparkles", function() runEmbedded(Embedded.CELESTIAL) end },
    { "COPY EMOTE (UPDATED)", "Copy other players' emotes.", "copy", function() runEmbedded(Embedded.COPY) end },
    { "SKY DESTROYER", "Sky destroyer V2.", "hammer", function() runEmbedded(Embedded.SKY) end },
    { "STAND BY", "Stand by.", "user", function() runEmbedded(Embedded.STAND) end },
    { "HEADSTAND", "Headstand.", "arrow-down", function() runEmbedded(Embedded.HEAD) end },
}

for _, item in ipairs(OtherList) do
    TabHandles.Other:Button({
        Title = item[1],
        Desc = item[2],
        Icon = item[3],
        Callback = item[4],
    })
end

-- ===== Script > Fakeout =====
do
    local line = string.rep("_", 100)
    local FakeoutList = {
        { "TELEPORTER", "Teleporter V1.", "map-pin",
          "TELEPORTER V1 BY LAKSHY " .. line .. "AJA TERI RAIL BNATA HU ...",
          "https://pastebin.com/raw/EUSknnAF" },
        { "TELEPORTER + VOID", "Teleporter V2 with void.", "map",
          "TELEPORTER V2 BY LAKSHY " .. line .. "LAKSHY KA TELEPORTER SA LAG HORA ?...",
          "https://pastebin.com/raw/216FSAFS" },
        { "AUTO FAKEOUT (UNLIMITED)", "Automatic unlimited fakeout.", "wind",
          "FAKEOUT BY LAKSHY " .. line .. "LAKSHY FAKEOUT Loaded...",
          "https://pastefy.app/2tDbRvzo/raw" },
        { "ANTI-BANG V1", "Anti-bang version 1.", "shield",
          "LAKSHY ANTI-BANG V1 LOADED " .. line .. "TABAHI MODE ON BANG KAR AB MX",
          "https://pastefy.app/LWt8j0ex/raw" },
        { "ANTI-BANG V2", "Anti-bang version 2.", "shield",
          "LAKSHY ANTI-BANG V2 LOADED " .. line .. "AO BETA LAKSHY KA ANTI-BANG KI POWER DEKHO",
          "https://pastefy.app/6XjwR6a0/raw" },
        { "ANTI-BANG V3", "Anti-bang version 3.", "shield",
          "LAKSHY ANTI-BANG V3 LOADED " .. line .. "KYA HUA BETA ? BANG LAKSHY KA ANTI-BANG SA DFFN H0 GYA",
          "https://pastefy.app/Kdj1vXgq/raw" },
        { "SKY AND VOID FALL", "Fall into the sky and void.", "arrow-down",
          "SKY AND VOID FALLER BY LAKSHY " .. line .. "KOI SA BHI BANG KAR LE AB ...",
          "https://pastefy.app/R19boYKQ/raw" },
    }

    for _, item in ipairs(FakeoutList) do
        TabHandles.Fakeout:Button({
            Title = item[1],
            Desc = item[2],
            Icon = item[3],
            Callback = function()
                sendChat(item[4])
                runRemote(item[5])
            end,
        })
    end
end

-- ===== Script > Spammer (placeholder buttons, no functionality) =====
do
    local names = {
        "3 TARGET OWNER SPAMMER",
        "2 TARGET OWNER SPAMMER",
        "OWNER SPAMMER V1",
        "OWNER SPAMMER V2",
        "OWNER SPAMMER V3",
    }
    for _, name in ipairs(names) do
        TabHandles.Spammer:Button({
            Title = name,
            Desc = "Placeholder.",
            Icon = "message-square",
            Callback = function() end,
        })
    end
end

-- ===== Script > Shield =====
do
    local lp = Players.LocalPlayer
    local origDestroyHeight = workspace.FallenPartsDestroyHeight

    TabHandles.Shield:Toggle({
        Title = "ANTI-VOID (BEST TO USE)",
        Desc = "Stops you from dying when you fall into the void.",
        Icon = "shield",
        Value = false,
        Callback = function(state)
            if state then
                workspace.FallenPartsDestroyHeight = 0/0
            else
                workspace.FallenPartsDestroyHeight = origDestroyHeight
            end
        end,
    })

    local antiSitConn
    TabHandles.Shield:Toggle({
        Title = "ANTI-SIT",
        Desc = "Stops your character from sitting.",
        Icon = "armchair",
        Value = false,
        Callback = function(state)
            if state then
                if antiSitConn then return end
                local function apply(char)
                    local hum = char:WaitForChild("Humanoid")
                    hum.Sit = false
                    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                end
                if lp.Character then task.spawn(apply, lp.Character) end
                antiSitConn = lp.CharacterAdded:Connect(apply)
            else
                if antiSitConn then antiSitConn:Disconnect() antiSitConn = nil end
                local hum = lp.Character and lp.Character:FindFirstChild("Humanoid")
                if hum then
                    hum.Sit = false
                    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                end
            end
        end,
    })

    TabHandles.Shield:Toggle({
        Title = "ANTIVOID (GOD MODE)",
        Desc = "Sets _G.AntiVoid (flag only, needs a script that reads it).",
        Icon = "infinity",
        Value = false,
        Callback = function(state)
            _G.AntiVoid = state
        end,
    })

    local spin
    TabHandles.Shield:Toggle({
        Title = "REVERSE FLING",
        Desc = "Spin your character to fling anyone who touches you.",
        Icon = "rotate-cw",
        Value = false,
        Callback = function(state)
            if state then
                local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if not hrp or spin then return end
                spin = Instance.new("BodyAngularVelocity")
                spin.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                spin.AngularVelocity = Vector3.new(0, 999999, 0)
                spin.Parent = hrp
            elseif spin then
                spin:Destroy()
                spin = nil
            end
        end,
    })

    local antiFlingConn
    TabHandles.Shield:Toggle({
        Title = "ANTI-FLING",
        Desc = "Turns off collisions on your character so flings can't hit you.",
        Icon = "shield-check",
        Value = false,
        Callback = function(state)
            if state then
                if antiFlingConn then return end
                antiFlingConn = RunService.Stepped:Connect(function()
                    local char = lp.Character
                    if not char then return end
                    for _, d in ipairs(char:GetDescendants()) do
                        if d:IsA("BasePart") then d.CanCollide = false end
                    end
                end)
            elseif antiFlingConn then
                antiFlingConn:Disconnect()
                antiFlingConn = nil
            end
        end,
    })

    local antiAfkConn
    TabHandles.Shield:Toggle({
        Title = "ANTI-AFK",
        Desc = "Stops you from being kicked for idling.",
        Icon = "clock",
        Value = false,
        Callback = function(state)
            if state then
                if antiAfkConn then return end
                antiAfkConn = lp.Idled:Connect(function()
                    local vu = game:GetService("VirtualUser")
                    vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                    task.wait(1)
                    vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
                end)
            elseif antiAfkConn then
                antiAfkConn:Disconnect()
                antiAfkConn = nil
            end
        end,
    })
end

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

Main.toggles["Fling Plus"] = Sections.Fling:Toggle({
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

Main.hotkeyToggle(Sections.Fling, "Fling Plus", "P", "Tap to switch your fling aura on, tap again to calm it down.")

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
    Callback = function(o) Main.flName = Main.first(o) end,
})

Sections.Fling:Button({
    Title = "Fling Target",
    Desc = "Start flinging the selected target.",
    Locked = false,
    Callback = Main.flLaunch,
})

Main.hotkey(Sections.Fling, "Fling Target", "B", "Tap to launch whoever you picked as the target.", Main.flLaunch)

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
    Callback = Main.camCycle,
})

Main.hotkey(Sections.Camlock, "Switch Target", "RightBracket", "Tap to snap your camera onto the next target in line.", Main.camCycle)

Main.toggles["Camlock"] = Sections.Camlock:Toggle({
    Title = "Camlock",
    Desc = "Automatically detect and lock onto suitable targets.",
    Flag = "Camlock",
    Value = false,
    Callback = Main.camToggle,
})

Main.hotkeyToggle(Sections.Camlock, "Camlock", "Q", "Tap to lock your camera onto the nearest player, tap again to let go.")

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

for _, k in ipairs(Main.flipKinds) do
    Sections.Flip:Button({
        Title = k.Title,
        Desc = k.Desc,
        Icon = k.Icon,
        Callback = function() Main.flipRun(k.Dir) end,
    })

    Sections.Flip:Toggle({
        Title = "Auto " .. k.Title,
        Desc = k.AutoDesc,
        Icon = k.Icon,
        Flag = "Auto" .. k.Key .. "Flip",
        Value = false,
        Callback = function(on)
            Main.flipAuto[k.Key] = on or nil
            Main.listen("FlipAuto", next(Main.flipAuto) ~= nil, RunService.Heartbeat, Main.flipAutoStep)
        end,
    })
end

Sections.Flip:Slider({
    Title = "Flip Distance",
    Desc = "Set how far each flip carries you.",
    Flag = "FlipDistance",
    Step = 1,
    Value = { Min = 2, Max = 200, Default = Main.flipDist },
    Callback = function(v) Main.flipDist = v end,
})

Sections.Flip:Slider({
    Title = "Flip Height",
    Desc = "Control how high you jump (also sets how long the flip lasts).",
    Flag = "FlipHeight",
    Step = 1,
    Value = { Min = 2, Max = 20, Default = Main.flipHeight },
    Callback = function(v) Main.flipHeight = v end,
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
    Placeholder = "Enter server ID...",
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
    Placeholder = "Enter minutes...",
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
    { sec = Sections.WalkSpeed, rec = Main.mvProps.Walk, flag = "WalkSpeed", ph = "Enter speed...",
      inTitle = "Walk Speed Value", inDesc = "Set your walking speed.", inFlag = "WalkSpeedValue",
      title = "Walk Speed", desc = "Enable custom walking speed.", icon = "footprints",
      key = "X", keyDesc = "Tap to sprint at your custom speed, tap again to slow down." },
    { sec = Sections.JumpPower, rec = Main.mvProps.Jump, flag = "JumpPower", ph = "Enter jump power...",
      inTitle = "Jump Power Value", inDesc = "Set your jump power.", inFlag = "JumpPowerValue",
      title = "Jump Power", desc = "Enable custom jump power.", icon = "arrow-up" },
    { sec = Sections.Swim, rec = Main.mvGlide.Swim, flag = "Swim", ph = "Enter speed...", glide = true,
      inTitle = "Swim Speed", inDesc = "Adjust your swimming movement speed.", inFlag = "SwimSpeed",
      title = "Swim", desc = "Swim freely anywhere, even outside water.", icon = "waves" },
    { sec = Sections.Fly, rec = Main.mvGlide.Fly, flag = "Fly", ph = "Enter fly speed...", glide = true,
      inTitle = "Fly Speed", inDesc = "Adjust your flying speed.", inFlag = "FlySpeed",
      title = "Fly", desc = "Fly toward where your camera looks.", icon = "plane",
      key = "F", keyDesc = "Tap to lift off, tap again to land." },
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

    Main.toggles[r.title] = r.sec:Toggle({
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

    if r.key then Main.hotkeyToggle(r.sec, r.title, r.key, r.keyDesc) end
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
    Callback = function(o) ESP.TracerOrigin = Main.first(o) end,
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
    Flag = "TeleportPlayer",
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
    Flag = "SavedPoint",
    Desc = "Choose one of your saved points.",
    Values = {},
    AllowNone = true,
    Callback = function(o) Main.tpPoint = o end,
})

Main.freeToggle = Sections.Teleport:Toggle({
    Title = "Set Point Mode",
    Flag = "SetPointMode",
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

Sections.Camera:Toggle({
    Title = "Full Bright",
    Desc = "Illuminate the entire environment for better visibility.",
    Icon = "sun",
    Flag = "FullBright",
    Value = false,
    Callback = function(on) Main.fxOverride("FullBright", on, Main.fxTargets.FullBright) end,
})

Sections.Camera:Toggle({
    Title = "No Fog",
    Desc = "Remove environmental fog for clearer visibility.",
    Icon = "cloud-fog",
    Flag = "NoFog",
    Value = false,
    Callback = function(on) Main.fxOverride("NoFog", on, Main.fxTargets.NoFog) end,
})

Sections.Bypass:Toggle({
    Title = "Anti AFK",
    Desc = "Prevent automatic idle disconnection.",
    Icon = "mouse-pointer-click",
    Flag = "AntiAFK",
    Value = true,
    Callback = Main.fxAntiAFK,
})
Main.fxAntiAFK(true)

Sections.Bypass:Toggle({
    Title = "Anti Fling",
    Desc = "Protect your character from unwanted flinging.",
    Icon = "shield-check",
    Flag = "AntiFling",
    Value = false,
    Callback = Main.fxAntiFling,
})

Sections.Bypass:Toggle({
    Title = "Anti Void",
    Desc = "Prevent falling into the void.",
    Icon = "atom",
    Flag = "AntiVoid",
    Value = false,
    Callback = function(on) Main.voidGuard("AntiVoid", on) end,
})

Sections.Bypass:Toggle({
    Title = "Anti Fall Damage",
    Desc = "Dual-character controller bypassing fall damage",
    Flag = "AntiFallDamage",
    Icon = "shield",
    Value = false,
    Callback = Main.bpToggle,
})

Sections.FixLag:Dropdown({
    Title = "Fix Lag Mode",
    Desc = "Select optimization mode.",
    Values = Main.fxNames,
    Value = Main.fxNames[1],
    Multi = false,
    AllowNone = false,
    Flag = "FixLagMode",
    Callback = Main.fxSetLevel,
})

Sections.FixLag:Button({
    Title = "Apply Fix Lag",
    Desc = "Apply performance optimizations.",
    Locked = false,
    Callback = function()
        Main.notify("Fix Lag", "Working on it...")
        Main.fxLaunch()
    end,
})

Sections.FixLag:Toggle({
    Title = "Auto Fix Lag",
    Desc = "Automatically apply optimizations.",
    Icon = "zap",
    Flag = "AutoFixLag",
    Value = false,
    Callback = Main.fxSetAuto,
})

Sections.Interface:Dropdown({
    Title = "Theme",
    Desc = "Swap the whole look of the menu.",
    Flag = "Theme",
    Values = Main.themeNames,
    Value = Main.theme,
    Multi = false,
    AllowNone = false,
    Callback = Main.setTheme,
})

Main.hotkey(Sections.Interface, "Menu", "V", "Hit it to hide the menu or bring it back.", nil, function(k)
    Window:SetToggleKey(Enum.KeyCode[k])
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
    Title = "Celestial Godverse",
    Content = "Script loaded successfully!",
    Duration = 4,
    Icon = "rocket",
})

WindUI:Notify({
    Title = "Celestial Godverse",
    Content = "Join the Celestial Syndicate Discord for updates and support!",
    Duration = 4,
    Icon = "Celestial:Discord",
})
