--==================================================
-- HYPER X | UNIVERSAL ULTIMATE V4.0
-- DELTA EXECUTOR EDITION (ANDROID)
-- DEVELOPER: KIMINO666O
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")
local Teams = game:GetService("Teams")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
    Name = "HYPER X",
    Version = "4.0",
    Creator = "KIMINO666O",
    Logo = "rbxassetid://121128304512194",
    Background = "rbxassetid://101567167383890",
    Discord = "https://discord.gg/G5Qen2n6Q",
    W = 396,
    H = 360,
}

local C = {
    Black = Color3.fromRGB(8, 8, 12),
    Surface = Color3.fromRGB(20, 20, 26),
    Surface2 = Color3.fromRGB(30, 30, 38),
    Off = Color3.fromRGB(54, 54, 66),
    White = Color3.fromRGB(247, 247, 249),
    Gray = Color3.fromRGB(152, 152, 166),
    Green = Color3.fromRGB(64, 220, 128),
    Amber = Color3.fromRGB(255, 190, 60),
    Red = Color3.fromRGB(235, 70, 80),
}

local THEMES = {
    {Name = "แดงเข้ม", Main = Color3.fromRGB(204, 35, 48), Light = Color3.fromRGB(240, 70, 82), Dark = Color3.fromRGB(86, 22, 30), Hover = Color3.fromRGB(46, 27, 32), Border = Color3.fromRGB(78, 44, 50)},
    {Name = "น้ำเงิน", Main = Color3.fromRGB(46, 120, 255), Light = Color3.fromRGB(100, 165, 255), Dark = Color3.fromRGB(18, 42, 90), Hover = Color3.fromRGB(24, 34, 54), Border = Color3.fromRGB(40, 54, 82)},
    {Name = "ม่วง", Main = Color3.fromRGB(139, 92, 246), Light = Color3.fromRGB(178, 142, 255), Dark = Color3.fromRGB(48, 30, 96), Hover = Color3.fromRGB(36, 28, 58), Border = Color3.fromRGB(56, 46, 82)},
    {Name = "เขียว", Main = Color3.fromRGB(16, 185, 129), Light = Color3.fromRGB(54, 214, 156), Dark = Color3.fromRGB(8, 72, 54), Hover = Color3.fromRGB(20, 44, 38), Border = Color3.fromRGB(36, 66, 56)},
    {Name = "ส้มทอง", Main = Color3.fromRGB(245, 158, 11), Light = Color3.fromRGB(252, 194, 60), Dark = Color3.fromRGB(96, 60, 6), Hover = Color3.fromRGB(54, 42, 22), Border = Color3.fromRGB(78, 62, 38)},
    {Name = "กำหนดเอง", Main = Color3.fromRGB(204, 35, 48), Light = Color3.fromRGB(240, 70, 82), Dark = Color3.fromRGB(86, 22, 30), Hover = Color3.fromRGB(46, 27, 32), Border = Color3.fromRGB(78, 44, 50)},
}

local HEAD = Enum.Font.GothamBold
local BODY = Enum.Font.GothamMedium
local App = {Destroyed = false, Controls = {}}

-- ล้างเวอร์ชันก่อนหน้า (ป้องกัน UI และ Connection ซ้ำ)
if _G.HyperXShutdown then pcall(_G.HyperXShutdown) end
local oldGui = PlayerGui:FindFirstChild("HyperXUI")
if oldGui then oldGui:Destroy() end

--==================================================
-- การตั้งค่าและการบันทึกไฟล์
--==================================================

local DEFAULT_G = {
    theme = 1, custom = {r = 204, g = 35, b = 48},
    scale = 1, opacity = 0.34, textScale = 1,
    anim = true, sound = true, menuPos = "center",
    toggleX = -1, toggleY = -1, snapEdge = false,
    favorites = {}, searchHistory = {}, history = {},
    notif = {join = true, leave = true, target = true, system = true, fps = true},
    confirmWarp = true, targetHud = true, showFps = false, showPing = false, autoLoad = true,
}

local DEFAULT_GS = {
    esp = {on = false, name = true, user = false, avatar = false, dist = true, health = true, team = true, box = false, hl = true, outline = false, teamColor = true, color = 1, textSize = 12, range = 1500, eco = false},
    move = {speedOn = false, walk = 16, sprint = 40, sprintOn = false, jumpOn = false, jumpMode = "power", jp = 50, jh = 7.2},
    cam = {fovOn = false, fov = 70, zoomLock = false, zoom = 12, third = false, sensOn = false, sens = 1, smoothMode = false, smooth = 0.5, dist = 12, height = 2, pitch = 15},
    target = {auto = false, interval = 6, mode = "ถัดไป"},
    perf = {lowFps = 25, eco = false, quality = 0},
    waypoints = {},
}

local function trim(s)
    s = tostring(s or "")
    s = s:gsub("^%s+", "")
    s = s:gsub("%s+$", "")
    return s
end

local function Merge(def, src)
    local out = {}
    for k, v in pairs(def) do
        local s
        if type(src) == "table" then s = src[k] end
        if type(v) == "table" then
            local isMap = false
            for kk in pairs(v) do
                if type(kk) == "string" then isMap = true break end
            end
            if isMap and type(s) == "table" then
                out[k] = Merge(v, s)
            elseif type(s) == "table" then
                out[k] = s
            else
                out[k] = Merge(v, nil)
            end
        else
            if type(s) == type(v) then out[k] = s else out[k] = v end
        end
    end
    return out
end

local hasFS = (writefile and readfile and isfile) and true or false
local GLOBAL_FILE = "HyperX_Global.json"
local GAME_FILE = "HyperX_Game_" .. tostring(game.PlaceId) .. ".json"

local function ReadJson(name)
    if not hasFS then return nil end
    local ok, data = pcall(function()
        if isfile(name) then return HttpService:JSONDecode(readfile(name)) end
        return nil
    end)
    if ok and type(data) == "table" then return data end
    return nil
end

local function WriteJson(name, tbl)
    if not hasFS then return false end
    return (pcall(function() writefile(name, HttpService:JSONEncode(tbl)) end))
end

local G = Merge(DEFAULT_G, ReadJson(GLOBAL_FILE))
local GS = Merge(DEFAULT_GS, G.autoLoad and ReadJson(GAME_FILE) or nil)

G.scale = math.clamp(G.scale, 0.7, 1.1)
G.opacity = math.clamp(G.opacity, 0.1, 0.75)
G.textScale = math.clamp(G.textScale, 0.85, 1.25)
if not THEMES[G.theme] then G.theme = 1 end

local pendingSave = {g = false, s = false, busy = false}
local function QueueSave(which)
    pendingSave[which or "g"] = true
    if pendingSave.busy then return end
    pendingSave.busy = true
    task.delay(1.2, function()
        pendingSave.busy = false
        if pendingSave.g then pendingSave.g = false WriteJson(GLOBAL_FILE, G) end
        if pendingSave.s then pendingSave.s = false WriteJson(GAME_FILE, GS) end
    end)
end

--==================================================
-- ระบบธีม
--==================================================

local Theme = {index = G.theme, current = THEMES[G.theme], hooks = {}}

local function MakeTheme(r, g, b)
    local main = Color3.fromRGB(r, g, b)
    return {
        Name = "กำหนดเอง", Main = main,
        Light = main:Lerp(Color3.new(1, 1, 1), 0.3),
        Dark = main:Lerp(Color3.new(0, 0, 0), 0.68),
        Hover = main:Lerp(Color3.fromRGB(30, 30, 38), 0.85),
        Border = main:Lerp(Color3.fromRGB(70, 70, 80), 0.78),
    }
end
THEMES[6] = MakeTheme(G.custom.r, G.custom.g, G.custom.b)
Theme.current = THEMES[G.theme]

local function Animate(obj, time, props, style, dir)
    local tween = TweenService:Create(obj, TweenInfo.new(G.anim and time or 0.001, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end

local function OnTheme(fn)
    table.insert(Theme.hooks, fn)
    pcall(fn, Theme.current, false)
end

local function Bind(obj, prop, key)
    OnTheme(function(t, animate)
        if animate then Animate(obj, 0.35, {[prop] = t[key]}) else obj[prop] = t[key] end
    end)
end

local function ApplyTheme(index, animate)
    if index == 6 then THEMES[6] = MakeTheme(G.custom.r, G.custom.g, G.custom.b) end
    if not THEMES[index] then return end
    Theme.index = index
    Theme.current = THEMES[index]
    for _, fn in ipairs(Theme.hooks) do pcall(fn, Theme.current, animate) end
end

--==================================================
-- ตัวช่วยสร้าง UI
--==================================================

local TextReg = setmetatable({}, {__mode = "k"})

-- props._t = {Property = "คีย์ธีม"} ผูกสีกับธีมอัตโนมัติ / props._ns = ไม่ปรับขนาดตัวอักษรตามเมนู
local function Create(class, props, parent)
    local obj = Instance.new(class)
    local tmap, noScale
    for k, v in pairs(props) do
        if k == "_t" then tmap = v
        elseif k == "_ns" then noScale = true
        else obj[k] = v end
    end
    obj.Parent = parent
    if tmap then
        for prop, key in pairs(tmap) do Bind(obj, prop, key) end
    end
    if not noScale and (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
        TextReg[obj] = obj.TextSize
        if G.textScale ~= 1 then obj.TextSize = math.max(6, math.floor(obj.TextSize * G.textScale + 0.5)) end
    end
    return obj
end

function App.ApplyTextScale()
    for obj, base in pairs(TextReg) do
        if obj.Parent then obj.TextSize = math.max(6, math.floor(base * G.textScale + 0.5)) end
    end
end

local function Round(obj, radius)
    return Create("UICorner", {CornerRadius = UDim.new(0, radius)}, obj)
end

local function Stroke(obj, color, thickness, transparency)
    local props = {Thickness = thickness or 1, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}
    if type(color) == "string" then props._t = {Color = color} else props.Color = color or C.White end
    return Create("UIStroke", props, obj)
end

local function Label(parent, props)
    props.BackgroundTransparency = 1
    props.BorderSizePixel = 0
    props.Font = props.Font or BODY
    props.TextSize = props.TextSize or 12
    props.Text = props.Text or ""
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    if not props.TextColor3 and not (props._t and props._t.TextColor3) then props.TextColor3 = C.White end
    return Create("TextLabel", props, parent)
end

local function ThemedGradient(parent, rotation, keys)
    local g = Instance.new("UIGradient")
    g.Rotation = rotation or 0
    g.Parent = parent
    OnTheme(function(t)
        local pts = {}
        for i, k in ipairs(keys) do
            pts[i] = ColorSequenceKeypoint.new((i - 1) / (#keys - 1), t[k] or C[k])
        end
        g.Color = ColorSequence.new(pts)
    end)
    return g
end

local function Ripple(button, x, y)
    if App.Destroyed or not button.Parent then return end
    local pos, size = button.AbsolutePosition, button.AbsoluteSize
    if size.X <= 0 or size.Y <= 0 then return end
    local px = math.clamp((x - pos.X) / size.X, 0, 1)
    local py = math.clamp((y - pos.Y) / size.Y, 0, 1)
    local r = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(px, py), Size = UDim2.fromScale(0, 0),
        BackgroundColor3 = C.White, BackgroundTransparency = 0.82, BorderSizePixel = 0,
    }, button)
    Round(r, 1000)
    local t = Animate(r, 0.45, {Size = UDim2.fromScale(2.4, 2.4 * size.X / size.Y), BackgroundTransparency = 1})
    t.Completed:Connect(function() r:Destroy() end)
end

--==================================================
-- บันทึกระบบ / จัดการ Error / Connection / Ticker
--==================================================

local LogBuf, ErrCount = {}, {}

local function Log(level, msg)
    local line = string.format("[%s] %s %s", os.date("%H:%M:%S"), level, tostring(msg))
    table.insert(LogBuf, line)
    if #LogBuf > 200 then table.remove(LogBuf, 1) end
end

local function Guard(name, fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            ErrCount[name] = (ErrCount[name] or 0) + 1
            Log("ERR", name .. ": " .. tostring(err))
        end
    end
end

local function Signal()
    local s = {fns = {}}
    function s.Connect(fn) table.insert(s.fns, Guard("evt", fn)) end
    function s.Fire(...)
        for _, f in ipairs(s.fns) do task.spawn(f, ...) end
    end
    return s
end

local Connections, Cleanups = {}, {}

local function Connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(Connections, c)
    return c
end

local function OnCleanup(fn) table.insert(Cleanups, fn) end

local Tickers = {}
local TickerScale = 1

local function Every(interval, fn, name)
    table.insert(Tickers, {i = interval, t = 0, fn = Guard(name or "ticker", fn)})
end

Connect(RunService.Heartbeat, function(dt)
    for _, k in ipairs(Tickers) do
        k.t = k.t + dt
        if k.t >= k.i * TickerScale then
            local d = k.t
            k.t = 0
            k.fn(d)
        end
    end
end)

function App.SetTickerScale(v) TickerScale = v end

--==================================================
-- ไอคอนที่วาดจาก Frame (Roblox ไม่รองรับ SVG โดยตรง)
--==================================================

local function IconBuilder(parent, size)
    local holder = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
    }, parent)
    local parts, strokes = {}, {}
    local api = {holder = holder}

    local function frame(w, h, x, y, rot)
        return Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y),
            Size = UDim2.fromOffset(w, h), Rotation = rot or 0, BackgroundColor3 = C.Gray, BorderSizePixel = 0,
        }, holder)
    end

    function api.bar(w, h, x, y, rot, radius)
        local f = frame(w, h, x, y, rot)
        Round(f, radius or 2)
        table.insert(parts, f)
        return f
    end

    function api.ring(d, x, y, thick)
        local f = frame(d, d, x, y, 0)
        f.BackgroundTransparency = 1
        Round(f, 100)
        table.insert(strokes, Stroke(f, C.Gray, thick or 2, 0))
        return f
    end

    function api.pill(w, h, x, y, rot, thick)
        local f = frame(w, h, x, y, rot)
        f.BackgroundTransparency = 1
        Round(f, 100)
        table.insert(strokes, Stroke(f, C.Gray, thick or 2, 0))
        return f
    end

    function api.paint(color, animate)
        for _, p in ipairs(parts) do
            if animate then Animate(p, 0.2, {BackgroundColor3 = color}) else p.BackgroundColor3 = color end
        end
        for _, s in ipairs(strokes) do
            if animate then Animate(s, 0.2, {Color = color}) else s.Color = color end
        end
    end
    return api
end

local IconDefs = {
    home = function(a) a.bar(12, 8, 0, 4, 0, 2) a.bar(11, 2, -3.5, -3, -40, 1) a.bar(11, 2, 3.5, -3, 40, 1) end,
    users = function(a) a.ring(8, 0, -5, 2) a.bar(16, 8, 0, 6, 0, 4) end,
    target = function(a) a.ring(16, 0, 0, 2) a.bar(4, 4, 0, 0, 0, 10) a.bar(2, 5, 0, -10, 0, 1) a.bar(2, 5, 0, 10, 0, 1) a.bar(5, 2, -10, 0, 0, 1) a.bar(5, 2, 10, 0, 0, 1) end,
    eye = function(a) a.pill(19, 11, 0, 0, 0, 2) a.bar(5, 5, 0, 0, 0, 10) end,
    char = function(a) a.ring(6, 2, -7, 2) a.bar(2, 9, 0, 0, 18, 1) a.bar(2, 8, -3, 8, 28, 1) a.bar(2, 8, 4, 8, -28, 1) a.bar(2, 7, 4, -1, 65, 1) end,
    gauge = function(a) a.ring(18, 0, 1, 2) a.bar(2, 8, 2.5, -2, 40, 1) a.bar(4, 4, 0, 1, 0, 10) end,
    gear = function(a)
        a.ring(9, 0, 0, 2)
        for i = 0, 7 do
            local g = math.rad(i * 45)
            a.bar(2, 4, math.sin(g) * 8.5, -math.cos(g) * 8.5, i * 45, 1)
        end
    end,
    star = function(a) a.bar(8, 8, 0, 0, 0, 1) a.bar(8, 8, 0, 0, 45, 1) end,
    x = function(a) a.bar(13, 2, 0, 0, 45, 1) a.bar(13, 2, 0, 0, -45, 1) end,
    xs = function(a) a.bar(9, 2, 0, 0, 45, 1) a.bar(9, 2, 0, 0, -45, 1) end,
    minus = function(a) a.bar(12, 2.5, 0, 0, 0, 1) end,
    search = function(a) a.ring(10, -2, -2, 2) a.bar(6, 2, 5, 5, 45, 1) end,
    left = function(a) a.bar(8, 2, 0, -2.8, -45, 1) a.bar(8, 2, 0, 2.8, 45, 1) end,
    right = function(a) a.bar(8, 2, 0, -2.8, 45, 1) a.bar(8, 2, 0, 2.8, -45, 1) end,
    arrow = function(a) a.bar(2, 12, 0, 1, 0, 1) a.bar(7, 2, -2.5, -3, -45, 1) a.bar(7, 2, 2.5, -3, 45, 1) end,
}

local function CopyText(text, label)
    local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if clip then
        local ok = pcall(clip, text)
        if ok then
            App.Notify("คัดลอกแล้ว", label .. " ถูกคัดลอกไปยังคลิปบอร์ด", "success", "system")
            return
        end
    end
    App.Notify("คัดลอกไม่ได้", "ตัวรันสคริปต์ไม่รองรับ คัดลอกเอง: " .. text, "warn", "system")
end--==================================================
-- ข้อมูลผู้เล่น / ตัวช่วย
--==================================================

local function GetChar(p) return p and p.Character end

local function GetHum(p)
    local c = GetChar(p)
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function GetRoot(p)
    local c = GetChar(p)
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
end

local function MyPos()
    local r = GetRoot(Player)
    if r then return r.Position end
    local cam = workspace.CurrentCamera
    return cam and cam.CFrame.Position or Vector3.zero
end

local function Dist(p)
    local r = GetRoot(p)
    if not r then return nil end
    return (r.Position - MyPos()).Magnitude
end

local function FmtDist(d)
    if not d then return "ไม่ทราบ" end
    return math.floor(d + 0.5) .. " studs"
end

local function HealthOf(p)
    local h = GetHum(p)
    if not h then return nil end
    return h.Health, h.MaxHealth
end

local function TeamOf(p)
    if p.Team then return p.Team.Name, p.Team.TeamColor.Color end
    return "ไม่มีทีม", C.Gray
end

local function Ago(ts)
    local d = os.time() - (ts or os.time())
    if d < 60 then return "เมื่อสักครู่" end
    if d < 3600 then return math.floor(d / 60) .. " นาทีที่แล้ว" end
    if d < 86400 then return math.floor(d / 3600) .. " ชั่วโมงที่แล้ว" end
    return math.floor(d / 86400) .. " วันที่แล้ว"
end

local function Fmt1(x) return string.format("%.1f", x) end

-- โหลดรูป Avatar แบบเข้าคิว (ไม่ให้เกมกระตุก)
local Avatar = {cache = {}, queue = {}, busy = false}

function Avatar.Request(userId, img)
    local c = Avatar.cache[userId]
    if c then img.Image = c return end
    table.insert(Avatar.queue, {userId, img})
    if Avatar.busy then return end
    Avatar.busy = true
    task.spawn(function()
        while #Avatar.queue > 0 and not App.Destroyed do
            local item = table.remove(Avatar.queue, 1)
            local id, target = item[1], item[2]
            local url = Avatar.cache[id]
            if not url then
                local ok, res = pcall(function()
                    return Players:GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                end)
                if ok and res then
                    url = res
                    Avatar.cache[id] = res
                end
            end
            if url and target and target.Parent then target.Image = url end
        end
        Avatar.busy = false
    end)
end

--==================================================
-- ระบบแจ้งเตือน (มีประวัติ)
--==================================================

local ToastQueue, NotifHistory = {}, {}

function App.Notify(title, message, kind, category)
    table.insert(NotifHistory, 1, {t = os.time(), title = title, msg = message, kind = kind or "info"})
    if #NotifHistory > 60 then table.remove(NotifHistory) end
    if App.OnNotifHistory then pcall(App.OnNotifHistory) end
    if category and G.notif[category] == false then return end
    if App.Destroyed then return end
    table.insert(ToastQueue, {title, message, kind})
    if #ToastQueue > 4 then table.remove(ToastQueue, 1) end
    if App.ToastBusy or not App.ShowToast then return end
    App.ToastBusy = true
    task.spawn(function()
        while #ToastQueue > 0 and not App.Destroyed do
            local it = table.remove(ToastQueue, 1)
            pcall(App.ShowToast, it[1], it[2], it[3])
        end
        App.ToastBusy = false
    end)
end
local Notify = App.Notify

--==================================================
-- Hook ตัวละคร / ผู้เล่นเข้าออก / ประวัติ / คนโปรด
--==================================================

local Hooks = {Join = {}, Leave = {}, Char = {}}
local function Hook(name, fn) table.insert(Hooks[name], Guard("hook-" .. name, fn)) end
local function Fire(name, ...)
    for _, f in ipairs(Hooks[name]) do task.spawn(f, ...) end
end

local function OnChar(fn)
    Hook("Char", fn)
    if Player.Character then
        task.spawn(function()
            local c = Player.Character
            if c then
                c:WaitForChild("Humanoid", 10)
                Fire("Char", c)
            end
        end)
    end
end

Connect(Player.CharacterAdded, function(char)
    char:WaitForChild("Humanoid", 10)
    Fire("Char", char)
end)

local Session = {start = os.clock(), seen = {}, joined = 0, left = 0}

local function RecordSeen(p)
    local key = tostring(p.UserId)
    local h = G.history[key]
    if not h then
        h = {n = p.Name, d = p.DisplayName, first = os.time(), c = 0}
        G.history[key] = h
    end
    h.n, h.d, h.last = p.Name, p.DisplayName, os.time()
    if not Session.seen[key] then
        Session.seen[key] = true
        h.c = (h.c or 0) + 1
    end
    local n = 0
    for _ in pairs(G.history) do n = n + 1 end
    if n > 150 then
        local oldK, oldT
        for k, v in pairs(G.history) do
            if not Session.seen[k] and (not oldT or (v.last or 0) < oldT) then oldK, oldT = k, v.last or 0 end
        end
        if oldK then G.history[oldK] = nil end
    end
    QueueSave("g")
end

local function IsFav(uid) return table.find(G.favorites, uid) ~= nil end

local function ToggleFav(uid)
    local i = table.find(G.favorites, uid)
    if i then table.remove(G.favorites, i) else table.insert(G.favorites, uid) end
    QueueSave("g")
    return i == nil
end

for _, p in ipairs(Players:GetPlayers()) do RecordSeen(p) end

Connect(Players.PlayerAdded, function(p)
    RecordSeen(p)
    Session.joined = Session.joined + 1
    Notify("ผู้เล่นเข้าเกม", p.DisplayName .. " (@" .. p.Name .. ")", "info", "join")
    Fire("Join", p)
end)

Connect(Players.PlayerRemoving, function(p)
    local h = G.history[tostring(p.UserId)]
    if h then h.last = os.time() end
    Session.left = Session.left + 1
    Notify("ผู้เล่นออกจากเกม", p.DisplayName .. " (@" .. p.Name .. ")", "info", "leave")
    Fire("Leave", p)
end)

--==================================================
-- ระบบค้นหาผู้เล่นอัจฉริยะ
--==================================================

local function Lev(a, b)
    local la, lb = #a, #b
    if la == 0 then return lb end
    if lb == 0 then return la end
    local prev = {}
    for j = 0, lb do prev[j] = j end
    for i = 1, la do
        local cur = {[0] = i}
        for j = 1, lb do
            local cost = (a:byte(i) == b:byte(j)) and 0 or 1
            cur[j] = math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost)
        end
        prev = cur
    end
    return prev[lb]
end

-- คืนค่า 0-100 (ไม่สนตัวพิมพ์เล็กใหญ่ รองรับพิมพ์ไม่ครบและสะกดใกล้เคียง)
local function SearchScore(p, q)
    local best = 0
    local fields = {p.Name:lower(), p.DisplayName:lower(), tostring(p.UserId)}
    for i, f in ipairs(fields) do
        local s = 0
        if f == q then
            s = 100
        elseif f:sub(1, #q) == q then
            s = 92 - math.min(10, #f - #q) * 0.5
        elseif f:find(q, 1, true) then
            s = 78
        else
            local pos, ok = 1, true
            for c in q:gmatch(".") do
                local found = f:find(c, pos, true)
                if not found then ok = false break end
                pos = found + 1
            end
            if ok and #q >= 2 then s = 62 end
            if s == 0 and i <= 2 then
                local d = math.min(Lev(f, q), Lev(f:sub(1, #q), q))
                local sim = 1 - d / math.max(#q, 1)
                if d <= 2 and sim >= 0.5 then s = 35 + sim * 20 end
            end
        end
        if i == 3 and s < 100 and not f:find(q, 1, true) then s = 0 end
        best = math.max(best, s)
    end
    return best
end

local function FindPlayer(q)
    q = trim(q):lower()
    if q == "" then return nil end
    local best, bs = nil, 0
    for _, p in ipairs(Players:GetPlayers()) do
        local s = SearchScore(p, q)
        if s > bs then best, bs = p, s end
    end
    if bs >= 35 then return best, bs end
    return nil
end

--==================================================
-- ข้อมูลเกม
--==================================================

local GameInfo = {Name = (game.Name ~= "" and game.Name) or "ไม่ทราบชื่อเกม"}

task.spawn(function()
    local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
    if ok and info and info.Name then
        GameInfo.Name = info.Name
        if App.OnGameName then pcall(App.OnGameName) end
    end
end)

local function HasTeams()
    local ok, n = pcall(function() return #Teams:GetTeams() end)
    return ok and n > 0
end

local function RigName()
    local h = GetHum(Player)
    if not h then return "ไม่ทราบ" end
    return (h.RigType == Enum.HumanoidRigType.R15) and "R15" or "R6"
end--==================================================
-- ระบบล็อกเป้าหมาย (ติดตามกล้องและดูข้อมูลเท่านั้น ไม่มีระบบเล็งหรือยิง)
--==================================================

local Target = {player = nil, locked = false, evt = Signal()}
local TS = GS.target

local function Valid(p)
    return p ~= nil and p ~= Player and p.Parent == Players and GetHum(p) ~= nil and GetRoot(p) ~= nil
end

local function Others()
    local l = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then table.insert(l, p) end
    end
    table.sort(l, function(a, b) return a.Name:lower() < b.Name:lower() end)
    return l
end

local function NextValid(list, current, dir)
    if #list == 0 then return nil end
    local idx = table.find(list, current) or (dir > 0 and 0 or #list + 1)
    for k = 1, #list do
        local i = ((idx - 1 + dir * k) % #list) + 1
        if Valid(list[i]) then return list[i] end
    end
    return nil
end

function Target.Lock(p, quiet)
    if not p or p == Player then return false end
    if p.Parent ~= Players then
        Notify("ล็อกเป้าหมายไม่ได้", "ผู้เล่นออกจากเกมแล้ว", "warn", "target")
        return false
    end
    Target.player, Target.locked = p, true
    if not quiet then Notify("ล็อกเป้าหมาย", p.DisplayName .. " (@" .. p.Name .. ")", "success", "target") end
    Target.evt.Fire()
    return true
end

function Target.Unlock(quiet)
    if not Target.locked then return end
    Target.player, Target.locked = nil, false
    if not quiet then Notify("ปลดล็อกเป้าหมาย", "ยกเลิกการล็อกแล้ว", "info", "target") end
    Target.evt.Fire()
end

function Target.Nearest(excludeCurrent)
    local best, bd
    for _, p in ipairs(Others()) do
        if Valid(p) and not (excludeCurrent and p == Target.player) then
            local d = Dist(p)
            if d and (not bd or d < bd) then best, bd = p, d end
        end
    end
    return best
end

function Target.Step(dir, quiet)
    local list = Others()
    if #list == 0 then
        Notify("ไม่มีผู้เล่นอื่น", "ไม่มีเป้าหมายให้เลือก", "warn", "target")
        return false
    end
    local p = NextValid(list, Target.player, dir)
    if p then return Target.Lock(p, quiet) end
    Notify("ไม่พบเป้าหมาย", "ผู้เล่นอื่นยังไม่มีตัวละคร", "warn", "target")
    return false
end

function Target.Pick(quiet)
    if TS.mode == "ใกล้ที่สุด" then
        local p = Target.Nearest(true) or Target.Nearest(false)
        if p then return Target.Lock(p, quiet) end
        return false
    end
    return Target.Step(1, quiet)
end

local autoT = 0
Every(0.5, function(dt)
    if not TS.auto then autoT = 0 return end
    if #Others() == 0 then return end
    autoT = autoT + dt
    if not Valid(Target.player) then
        Target.Pick(true)
        autoT = 0
    elseif autoT >= TS.interval then
        autoT = 0
        Target.Pick(true)
    end
end, "target-auto")

Hook("Leave", function(p)
    if p == Target.player then
        Notify("เป้าหมายหายไป", p.DisplayName .. " ออกจากเกมแล้ว", "warn", "target")
        Target.player, Target.locked = nil, false
        Target.evt.Fire()
        if TS.auto then Target.Pick(true) end
    end
end)

--==================================================
-- ระบบกล้องและติดตามผู้เล่น (Spectate)
--==================================================

local Cam = {subject = nil, evt = Signal(), orig = {}, yaw = 0}
local CS = GS.cam

local function camera() return workspace.CurrentCamera end

local UGS
pcall(function() UGS = UserSettings():GetService("UserGameSettings") end)

do
    local c = camera()
    Cam.orig.fov = c and c.FieldOfView or 70
    Cam.orig.min, Cam.orig.max = Player.CameraMinZoomDistance, Player.CameraMaxZoomDistance
    Cam.orig.mode = Player.CameraMode
    pcall(function() Cam.orig.sens = UGS.MouseSensitivity end)
end

local function SetZoomRange(minV, maxV)
    pcall(function()
        if maxV >= Player.CameraMaxZoomDistance then
            Player.CameraMaxZoomDistance = maxV
            Player.CameraMinZoomDistance = minV
        else
            Player.CameraMinZoomDistance = minV
            Player.CameraMaxZoomDistance = maxV
        end
    end)
end

local function unbindCam()
    pcall(function() RunService:UnbindFromRenderStep("HyperXCam") end)
end

function Cam.Apply()
    local c = camera()
    if c and CS.fovOn and math.abs(c.FieldOfView - CS.fov) > 0.4 then c.FieldOfView = CS.fov end
    if CS.zoomLock then
        local z = math.max(1, CS.zoom)
        if Player.CameraMinZoomDistance ~= z or Player.CameraMaxZoomDistance ~= z then SetZoomRange(z, z) end
    end
    if CS.third and Player.CameraMode ~= Enum.CameraMode.Classic then
        pcall(function() Player.CameraMode = Enum.CameraMode.Classic end)
    end
    if CS.sensOn and UGS then pcall(function() UGS.MouseSensitivity = CS.sens end) end
end

function Cam.RestoreSome()
    local c = camera()
    if c and not CS.fovOn then c.FieldOfView = Cam.orig.fov end
    if not CS.zoomLock then SetZoomRange(Cam.orig.min, Cam.orig.max) end
    if not CS.third then pcall(function() Player.CameraMode = Cam.orig.mode end) end
    if not CS.sensOn and UGS and Cam.orig.sens then pcall(function() UGS.MouseSensitivity = Cam.orig.sens end) end
end

Every(0.15, function() Cam.Apply() end, "cam-apply")

function Cam.Follow(dt)
    local plr = Cam.subject
    local root = plr and GetRoot(plr)
    local c = camera()
    if not root or not c then return end
    local focus = root.Position + Vector3.new(0, CS.height, 0)
    local rot = CFrame.Angles(0, math.rad(Cam.yaw), 0) * CFrame.Angles(math.rad(-CS.pitch), 0, 0)
    local desired = focus + rot:VectorToWorldSpace(Vector3.new(0, 0, CS.dist))
    local speed = 2 + 28 * (1 - CS.smooth)
    local a = 1 - math.exp(-dt * speed)
    c.CFrame = c.CFrame:Lerp(CFrame.lookAt(desired, focus), a)
end

function Cam.Spectate(p)
    if not p or p == Player then return false end
    local hum, root = GetHum(p), GetRoot(p)
    local c = camera()
    if not hum or not root or not c then
        Notify("ติดตามไม่ได้", "ผู้เล่นยังไม่มีตัวละคร", "warn", "target")
        return false
    end
    Cam.subject = p
    unbindCam()
    if CS.smoothMode then
        c.CameraType = Enum.CameraType.Scriptable
        RunService:BindToRenderStep("HyperXCam", Enum.RenderPriority.Camera.Value + 1, Guard("cam-follow", function(dt) Cam.Follow(dt) end))
    else
        c.CameraType = Enum.CameraType.Custom
        c.CameraSubject = hum
    end
    Notify("ติดตามผู้เล่น", p.DisplayName .. " (@" .. p.Name .. ")", "success", "target")
    Cam.evt.Fire()
    return true
end

function Cam.Stop(reason)
    if not Cam.subject then return end
    Cam.subject = nil
    unbindCam()
    local c = camera()
    if c then
        c.CameraType = Enum.CameraType.Custom
        local h = GetHum(Player)
        if h then c.CameraSubject = h end
    end
    if reason then Notify("หยุดติดตาม", reason, "info", "target") end
    Cam.evt.Fire()
end

function Cam.Step(dir)
    local p = NextValid(Others(), Cam.subject, dir)
    if p then Cam.Spectate(p) else Notify("ไม่พบผู้เล่น", "ไม่มีผู้เล่นให้ติดตามต่อ", "warn", "target") end
end

Every(0.5, function()
    local p = Cam.subject
    if not p then return end
    if p.Parent ~= Players then
        Cam.Stop("ผู้เล่นออกจากเกมแล้ว")
        return
    end
    if not CS.smoothMode then
        local h, c = GetHum(p), camera()
        if h and c and c.CameraSubject ~= h then c.CameraSubject = h end
    end
end, "cam-watch")

function Cam.Reset(quiet)
    Cam.Stop()
    CS.fovOn, CS.zoomLock, CS.third, CS.sensOn = false, false, false, false
    Cam.yaw = 0
    local c = camera()
    if c then c.FieldOfView = Cam.orig.fov end
    SetZoomRange(Cam.orig.min, Cam.orig.max)
    pcall(function() Player.CameraMode = Cam.orig.mode end)
    if UGS and Cam.orig.sens then pcall(function() UGS.MouseSensitivity = Cam.orig.sens end) end
    if not quiet then Notify("รีเซ็ตกล้อง", "คืนค่ากล้องเริ่มต้นแล้ว", "success", "system") end
    Cam.evt.Fire()
    QueueSave("s")
end

OnCleanup(function() Cam.Reset(true) end)

--==================================================
-- ระบบการเคลื่อนไหว
--==================================================

local Move = {evt = Signal(), status = "ยังไม่ได้เปิดใช้", orig = {}}
local MS = GS.move

local function capOrig(h)
    if not Move.orig[h] then
        Move.orig[h] = {ws = h.WalkSpeed, jp = h.JumpPower, jh = h.JumpHeight, ujp = h.UseJumpPower}
    end
    return Move.orig[h]
end

function Move.Apply()
    local h = GetHum(Player)
    if not h then return end
    capOrig(h)
    if MS.speedOn then
        local want = MS.sprintOn and MS.sprint or MS.walk
        if h.WalkSpeed ~= want then h.WalkSpeed = want end
    end
    if MS.jumpOn then
        if MS.jumpMode == "power" then
            if not h.UseJumpPower then h.UseJumpPower = true end
            if h.JumpPower ~= MS.jp then h.JumpPower = MS.jp end
        else
            if h.UseJumpPower then h.UseJumpPower = false end
            if h.JumpHeight ~= MS.jh then h.JumpHeight = MS.jh end
        end
    end
end

function Move.Verify()
    task.delay(0.7, function()
        local h = GetHum(Player)
        if not h then return end
        local bad = false
        if MS.speedOn and math.abs(h.WalkSpeed - (MS.sprintOn and MS.sprint or MS.walk)) > 0.5 then bad = true end
        if MS.jumpOn then
            local cur = (MS.jumpMode == "power") and h.JumpPower or h.JumpHeight
            local want = (MS.jumpMode == "power") and MS.jp or MS.jh
            if math.abs(cur - want) > 0.5 then bad = true end
        end
        if MS.speedOn or MS.jumpOn then
            Move.status = bad and "เกมนี้รีเซ็ตค่ากลับ (รองรับบางส่วน)" or "ใช้งานได้ปกติ"
        else
            Move.status = "ยังไม่ได้เปิดใช้"
        end
        Move.evt.Fire()
    end)
end

function Move.Restore(which)
    local h = GetHum(Player)
    local o = h and Move.orig[h]
    if not o then return end
    if which ~= "jump" then h.WalkSpeed = o.ws end
    if which ~= "speed" then
        h.UseJumpPower = o.ujp
        h.JumpPower = o.jp
        h.JumpHeight = o.jh
    end
end

function Move.ResetAll()
    MS.speedOn, MS.jumpOn, MS.sprintOn = false, false, false
    Move.Restore()
    Move.status = "ยังไม่ได้เปิดใช้"
    Move.evt.Fire()
    QueueSave("s")
    Notify("คืนค่าการเคลื่อนไหว", "คืนค่าความเร็วและการกระโดดแล้ว", "success", "system")
end

Every(0.1, function() Move.Apply() end, "move-apply")

OnChar(function()
    local h = GetHum(Player)
    if h then capOrig(h) end
    if MS.speedOn or MS.jumpOn then Move.Verify() end
end)

OnCleanup(function() Move.Restore() end)

--==================================================
-- ระบบบันทึกตำแหน่งและวาร์ป
--==================================================

local Warp = {history = {}, start = nil, evt = Signal(), found = {}, scanning = false}

function Warp.Cur()
    local c = GetChar(Player)
    if not c then return nil end
    local ok, cf = pcall(function() return c:GetPivot() end)
    if ok then return cf end
    return nil
end

OnChar(function()
    if not Warp.start then
        task.wait(0.6)
        Warp.start = Warp.Cur()
    end
end)

function Warp.Go(cf, label, skipConfirm)
    local function run()
        local char, root = GetChar(Player), GetRoot(Player)
        if not char or not root then
            Notify("วาร์ปไม่ได้", "ยังไม่มีตัวละคร", "warn", "system")
            return
        end
        local before = Warp.Cur()
        if before then
            table.insert(Warp.history, 1, {cf = before, label = "ก่อนวาร์ปไป " .. label, t = os.time()})
            if #Warp.history > 20 then table.remove(Warp.history) end
        end
        local ok = pcall(function() char:PivotTo(cf) end)
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
        Notify(ok and "วาร์ปสำเร็จ" or "วาร์ปไม่สำเร็จ", label, ok and "success" or "error", "system")
        Warp.evt.Fire()
    end
    if G.confirmWarp and not skipConfirm then
        App.Confirm("ยืนยันการวาร์ป", "ต้องการวาร์ปไปที่ \"" .. label .. "\" ใช่ไหม?", run)
    else
        run()
    end
end

function Warp.Save(name)
    local cf = Warp.Cur()
    if not cf then
        Notify("บันทึกไม่ได้", "ยังไม่มีตัวละคร", "warn", "system")
        return
    end
    if #GS.waypoints >= 30 then
        Notify("บันทึกไม่ได้", "จุดบันทึกเต็ม 30 จุดแล้ว", "warn", "system")
        return
    end
    name = trim(name)
    if name == "" then name = "จุดที่ " .. (#GS.waypoints + 1) end
    table.insert(GS.waypoints, {n = name, c = {cf:GetComponents()}, t = os.time()})
    QueueSave("s")
    Warp.evt.Fire()
    Notify("บันทึกตำแหน่งแล้ว", name, "success", "system")
end

function Warp.Delete(i)
    local w = GS.waypoints[i]
    if not w then return end
    App.Confirm("ลบจุดบันทึก", "ต้องการลบ \"" .. w.n .. "\" ใช่ไหม?", function()
        table.remove(GS.waypoints, i)
        QueueSave("s")
        Warp.evt.Fire()
    end)
end

function Warp.Rename(i, name)
    local w = GS.waypoints[i]
    name = trim(name)
    if not w or name == "" then return end
    w.n = name
    QueueSave("s")
    Warp.evt.Fire()
end

function Warp.WaypointCF(w) return CFrame.new(table.unpack(w.c)) end

function Warp.SpawnCF()
    local rl = Player.RespawnLocation
    if rl and rl.Parent then return rl.CFrame + Vector3.new(0, 4, 0) end
    local best
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("SpawnLocation") and d.Enabled then
            if Player.Team and d.TeamColor == Player.TeamColor and not d.Neutral then
                return d.CFrame + Vector3.new(0, 4, 0)
            end
            best = best or d
        end
    end
    if best then return best.CFrame + Vector3.new(0, 4, 0) end
    return nil
end

function Warp.Scan()
    if Warp.scanning then return end
    Warp.scanning = true
    task.spawn(function()
        local found, seen, n = {}, {}, 0
        for _, d in ipairs(workspace:GetDescendants()) do
            n = n + 1
            if n % 1500 == 0 then task.wait() end
            if d:IsA("BasePart") or d:IsA("Model") then
                local nm = d.Name:lower()
                if nm:find("checkpoint", 1, true) or nm:find("check_point", 1, true) or nm:find("savepoint", 1, true) or nm:match("^stage%s*%d+$") or nm:match("^cp%d+$") then
                    local pos
                    if d:IsA("BasePart") then
                        pos = d.Position
                    else
                        local ok, cf = pcall(function() return d:GetPivot() end)
                        if ok then pos = cf.Position end
                    end
                    if pos then
                        local key = d.Name .. math.floor(pos.X / 4) .. "_" .. math.floor(pos.Z / 4)
                        if not seen[key] then
                            seen[key] = true
                            table.insert(found, {name = d.Name, pos = pos})
                        end
                    end
                    if #found >= 60 then break end
                end
            end
        end
        Warp.found = found
        Warp.scanning = false
        Warp.evt.Fire()
    end)
--==================================================
-- ระบบแสดงตำแหน่ง (ESP)
-- ใช้เฉพาะในเกมของตัวเองหรือเกมที่ได้รับอนุญาตให้ทดสอบ
--==================================================

local ESP = {objs = {}, active = false, evt = Signal()}
local ES = GS.esp
local PALETTE = {
    {"แดง", Color3.fromRGB(235, 70, 80)}, {"ขาว", Color3.fromRGB(247, 247, 249)}, {"เขียว", Color3.fromRGB(64, 220, 128)},
    {"ฟ้า", Color3.fromRGB(80, 170, 255)}, {"เหลือง", Color3.fromRGB(255, 205, 70)}, {"ม่วง", Color3.fromRGB(170, 120, 255)},
}

local function espColor(p)
    if ES.teamColor and p.Team then return p.Team.TeamColor.Color end
    return PALETTE[ES.color] and PALETTE[ES.color][2] or C.White
end

local function espClear(p)
    local o = ESP.objs[p]
    if not o then return end
    for _, k in ipairs({"gui", "hl", "box"}) do
        if o[k] then pcall(function() o[k]:Destroy() end) end
    end
    ESP.objs[p] = nil
end

local function espClearAll()
    for p in pairs(ESP.objs) do espClear(p) end
end

local function espLabel(parent, order, h, bold)
    return Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, Text = "", TextColor3 = C.White,
        Font = bold and HEAD or BODY, TextSize = 12, TextStrokeTransparency = 0.45, LayoutOrder = order, _ns = true,
    }, parent)
end

local function espBuild(p)
    local char = GetChar(p)
    if not char then return nil end
    local head = char:FindFirstChild("Head") or GetRoot(p)
    if not head then return nil end
    local o = {char = char}
    o.gui = Create("BillboardGui", {
        Name = "HX_ESP", Adornee = head, AlwaysOnTop = true, Size = UDim2.fromOffset(190, 72),
        StudsOffset = Vector3.new(0, 2.8, 0), ResetOnSpawn = false, LightInfluence = 0, MaxDistance = ES.range,
    }, PlayerGui)
    local list = Create("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, o.gui)
    Create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 1)}, list)
    o.av = Create("ImageLabel", {Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.Surface2, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop, LayoutOrder = 1}, list)
    Round(o.av, 100)
    Avatar.Request(p.UserId, o.av)
    o.nameL = espLabel(list, 2, 15, true)
    o.userL = espLabel(list, 3, 12, false)
    o.infoL = espLabel(list, 4, 12, false)
    o.teamL = espLabel(list, 5, 12, false)
    o.hpBack = Create("Frame", {Size = UDim2.fromOffset(80, 5), BackgroundColor3 = C.Black, BackgroundTransparency = 0.3, BorderSizePixel = 0, LayoutOrder = 6}, list)
    Round(o.hpBack, 3)
    o.hpFill = Create("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Green, BorderSizePixel = 0}, o.hpBack)
    Round(o.hpFill, 3)
    return o
end

local function espUpdate(p, o, myPos)
    local char, hum, root = GetChar(p), GetHum(p), GetRoot(p)
    if not (char and hum and root) or o.char ~= char then
        espClear(p)
        return
    end
    local d = (root.Position - myPos).Magnitude
    local inRange = d <= ES.range
    local col = espColor(p)
    o.gui.Enabled = inRange
    o.gui.MaxDistance = ES.range

    o.av.Visible = ES.avatar and not ES.eco
    o.nameL.Visible = ES.name
    o.nameL.Text = p.DisplayName
    o.nameL.TextColor3 = col
    o.nameL.TextSize = ES.textSize
    o.userL.Visible = ES.user
    o.userL.Text = "@" .. p.Name
    o.userL.TextSize = math.max(8, ES.textSize - 2)
    o.userL.TextColor3 = C.Gray

    local parts = {}
    if ES.dist then table.insert(parts, math.floor(d + 0.5) .. " studs") end
    if ES.health then table.insert(parts, math.floor(hum.Health + 0.5) .. "/" .. math.floor(hum.MaxHealth + 0.5)) end
    o.infoL.Visible = #parts > 0
    o.infoL.Text = table.concat(parts, "  |  ")
    o.infoL.TextSize = math.max(8, ES.textSize - 2)

    if ES.team and p.Team then
        o.teamL.Visible = true
        o.teamL.Text = p.Team.Name
        o.teamL.TextColor3 = p.Team.TeamColor.Color
        o.teamL.TextSize = math.max(8, ES.textSize - 2)
    else
        o.teamL.Visible = false
    end

    local showHp = ES.health and hum.MaxHealth > 0 and hum.MaxHealth < 1e6
    o.hpBack.Visible = showHp
    if showHp then
        local r = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        o.hpFill.Size = UDim2.fromScale(r, 1)
        o.hpFill.BackgroundColor3 = Color3.fromRGB(235, 70, 80):Lerp(C.Green, r)
    end

    local wantHl = (ES.hl or ES.outline) and inRange
    if wantHl and not o.hl then
        local count = 0
        for _, other in pairs(ESP.objs) do
            if other.hl then count = count + 1 end
        end
        if count < 30 then
            local ok, h = pcall(function()
                local hl = Instance.new("Highlight")
                hl.Name = "HX_HL"
                hl.Adornee = char
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = char
                return hl
            end)
            if ok then o.hl = h end
        end
    end
    if o.hl then
        o.hl.Enabled = wantHl
        o.hl.FillColor = col
        o.hl.OutlineColor = col
        o.hl.FillTransparency = ES.hl and 0.6 or 1
        o.hl.OutlineTransparency = (ES.outline or ES.hl) and 0 or 1
    end

    if ES.box and inRange then
        if not o.box then
            local ok, b = pcall(function()
                local bx = Instance.new("BoxHandleAdornment")
                bx.Name = "HX_BOX"
                bx.Adornee = root
                bx.Size = Vector3.new(4.2, 6.2, 2.2)
                bx.AlwaysOnTop = true
                bx.ZIndex = 2
                bx.Transparency = 0.78
                bx.Parent = root
                return bx
            end)
            if ok then o.box = b end
        end
        if o.box then o.box.Color3 = col end
    elseif o.box then
        pcall(function() o.box:Destroy() end)
        o.box = nil
    end
end

function ESP.Refresh()
    if not ES.on then
        if ESP.active then
            espClearAll()
            ESP.active = false
        end
        return
    end
    ESP.active = true
    local myPos = MyPos()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then
            local o = ESP.objs[p]
            if not o and GetChar(p) then
                o = espBuild(p)
                ESP.objs[p] = o
            end
            if o then espUpdate(p, o, myPos) end
        end
    end
end

function ESP.SetEco(v)
    ES.eco = v
    ESP.Refresh()
end

Every(0.12, function() ESP.Refresh() end, "esp")
Hook("Leave", function(p) espClear(p) end)
OnCleanup(espClearAll)

--==================================================
-- ระบบตรวจสอบประสิทธิภาพ
--==================================================

local Perf = {fps = 60, ping = nil, mem = nil, fpsHist = {}, pingHist = {}, evt = Signal(), low = 0, lastAlert = 0}
local PS = GS.perf

Connect(RunService.Heartbeat, function(dt)
    Perf.fps = Perf.fps + (1 / math.max(dt, 0.001) - Perf.fps) * 0.08
end)

local function readPing()
    local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if ok and v then return v end
    return nil
end

local function readMem()
    local ok, v = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
    if ok and v then return v end
    return nil
end

Every(1, function()
    local f = math.floor(Perf.fps + 0.5)
    Perf.ping, Perf.mem = readPing(), readMem()
    table.insert(Perf.fpsHist, f)
    table.insert(Perf.pingHist, Perf.ping and math.floor(Perf.ping + 0.5) or 0)
    if #Perf.fpsHist > 30 then table.remove(Perf.fpsHist, 1) end
    if #Perf.pingHist > 30 then table.remove(Perf.pingHist, 1) end
    if f < PS.lowFps then Perf.low = Perf.low + 1 else Perf.low = 0 end
    if Perf.low >= 3 and os.time() - Perf.lastAlert > 30 then
        Perf.lastAlert = os.time()
        Notify("FPS ต่ำ", "FPS ตอนนี้ " .. f .. " ลองเปิดโหมดประหยัดประสิทธิภาพ", "warn", "fps")
    end
    Perf.evt.Fire()
end, "perf")

local origQuality
function Perf.SetQuality(level)
    PS.quality = level
    local ok = pcall(function()
        local r = settings().Rendering
        if level > 0 then
            origQuality = origQuality or r.QualityLevel
            r.QualityLevel = Enum.QualityLevel["Level" .. string.format("%02d", level)]
        elseif origQuality then
            r.QualityLevel = origQuality
            origQuality = nil
        end
    end)
    if not ok then Notify("กราฟิก", "เกมหรือตัวรันสคริปต์ไม่อนุญาตให้ปรับกราฟิก", "warn", "system") end
    return ok
end

function Perf.SetEco(on)
    PS.eco = on
    App.SetTickerScale(on and 2.5 or 1)
    ES.eco = on
    if on then
        Perf.SetQuality(math.max(PS.quality, 1))
    else
        Perf.SetQuality(0)
    end
end
if PS.eco then App.SetTickerScale(2.5) end

OnCleanup(function()
    pcall(function()
        if origQuality then settings().Rendering.QualityLevel = origQuality end
    end)
end)

--==================================================
-- ชุดการตั้งค่าสำเร็จรูป + ซิงก์ UI
--==================================================

function App.SyncAll()
    for _, f in ipairs(App.Controls) do pcall(f) end
end

App.Presets = {
    {name = "สมดุล", desc = "ค่าเริ่มต้นสำหรับใช้งานทั่วไป", fn = function()
        ES.on = false
        Perf.SetEco(false)
        G.anim, G.showFps, G.showPing = true, false, false
    end},
    {name = "ประหยัดแบตเตอรี่", desc = "ลดแอนิเมชัน กราฟิก และความถี่การอัปเดต", fn = function()
        Perf.SetEco(true)
        G.anim, G.showFps, G.showPing = false, false, false
    end},
    {name = "สังเกตการณ์", desc = "เปิดข้อมูลผู้เล่น ระยะ พลังชีวิต และ FPS", fn = function()
        ES.on, ES.name, ES.dist, ES.health, ES.hl = true, true, true, true, true
        G.targetHud, G.showFps, G.showPing = true, true, true
    end},
}

function App.ApplyPreset(i)
    local pr = App.Presets[i]
    if not pr then return end
    pr.fn()
    ESP.Refresh()
    App.SyncAll()
    if App.RefreshOverlay then App.RefreshOverlay() end
    QueueSave("g")
    QueueSave("s")
    Notify("ใช้ชุดการตั้งค่า", pr.name, "success", "system")
end

--==================================================
-- ปิดระบบทั้งหมด (คืนค่าและเคลียร์ทรัพยากร)
--==================================================

_G.HyperXShutdown = function()
    if App.Destroyed then return end
    App.Destroyed = true
    pcall(function() RunService:UnbindFromRenderStep("HyperXCam") end)
    for _, fn in ipairs(Cleanups) do pcall(fn) end
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    if App.Gui and App.Gui.Parent then App.Gui:Destroy() end
    WriteJson(GLOBAL_FILE, G)
    WriteJson(GAME_FILE, GS)
    _G.HyperXShutdown = nil
    print("HYPER X: ปิดระบบเรียบร้อย")
end--==================================================
-- หน้าต่างหลัก (ล็อกตำแหน่ง ขอบโค้งมนหนา)
--==================================================

local W, H = CONFIG.W, CONFIG.H

local Gui = Create("ScreenGui", {
    Name = "HyperXUI", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
}, PlayerGui)
pcall(function() Gui.ScreenInsets = Enum.ScreenInsets.None end)
App.Gui = Gui

local function ScreenSize()
    local s = Gui.AbsoluteSize
    if s.X < 10 then
        local cam = workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(800, 400)
    end
    return s
end

local Holder = Create("Frame", {
    Name = "Holder", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1,
}, Gui)
local FitScale = Create("UIScale", {Scale = 1}, Holder)

local Main = Create("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Black, BorderSizePixel = 0, ClipsDescendants = true,
}, Holder)
Round(Main, 28)
local BorderStroke = Stroke(Main, C.White, 3.5, 0)
local BorderGrad = ThemedGradient(BorderStroke, 0, {"Light", "Dark", "Main", "Dark", "Light"})
local AnimScale = Create("UIScale", {Scale = 1}, Main)

local Dim
do
    local bg = Create("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CONFIG.Background,
        ImageTransparency = 0.12, ScaleType = Enum.ScaleType.Crop,
    }, Main)
    Round(bg, 28)
    Dim = Create("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Black, BackgroundTransparency = G.opacity, BorderSizePixel = 0}, Main)
    Round(Dim, 28)
    local tint = Create("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.White, BackgroundTransparency = 0.82, BorderSizePixel = 0}, Main)
    Round(tint, 28)
    ThemedGradient(tint, 125, {"Dark", "Black"})
end

-- แถบหัว (แผ่นลอย ไม่มีระบบลากหน้าต่าง)
local Header = Create("Frame", {
    Name = "Header", Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 40),
    BackgroundColor3 = C.Black, BackgroundTransparency = 0.25, BorderSizePixel = 0,
}, Main)
Round(Header, 16)
Stroke(Header, "Border", 1, 0.3)

Create("ImageLabel", {
    Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1,
    Image = CONFIG.Logo, ScaleType = Enum.ScaleType.Fit,
}, Header)
Label(Header, {Position = UDim2.fromOffset(46, 3), Size = UDim2.new(1, -140, 0, 20), Text = CONFIG.Name, Font = HEAD, TextSize = 16})
Label(Header, {
    Position = UDim2.fromOffset(47, 22), Size = UDim2.new(1, -140, 0, 13), Text = "ศูนย์ควบคุมแมพ  V" .. CONFIG.Version,
    Font = HEAD, TextSize = 9, _t = {TextColor3 = "Light"},
})

local function HeaderButton(offsetX, iconName, onClick)
    local b = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, offsetX, 0.5, 0), Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = C.Surface2, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = true,
    }, Header)
    Round(b, 14)
    local ic = IconBuilder(b, 16)
    IconDefs[iconName](ic)
    ic.paint(C.White)
    Connect(b.MouseEnter, function() Animate(b, 0.15, {BackgroundColor3 = Theme.current.Main}) end)
    Connect(b.MouseLeave, function() Animate(b, 0.15, {BackgroundColor3 = C.Surface2}) end)
    Connect(b.MouseButton1Down, function(x, y) Ripple(b, x, y) end)
    Connect(b.Activated, onClick)
    return b
end

-- เมนูข้าง
local Sidebar = Create("Frame", {
    Name = "Sidebar", Position = UDim2.fromOffset(10, 58), Size = UDim2.new(0, 58, 1, -96),
    BackgroundColor3 = C.Black, BackgroundTransparency = 0.4, BorderSizePixel = 0,
}, Main)
Round(Sidebar, 16)
Stroke(Sidebar, "Border", 1, 0.4)

local NavScroll = Create("ScrollingFrame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.Y,
}, Sidebar)
Create("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center}, NavScroll)
Create("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, NavScroll)

-- พื้นที่เนื้อหา
local Content = Create("Frame", {
    Name = "Content", Position = UDim2.fromOffset(76, 58), Size = UDim2.new(1, -86, 1, -96),
    BackgroundTransparency = 1, ClipsDescendants = true,
}, Main)

local TabBar = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X,
}, Content)
Create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}, TabBar)

local PageArea = Create("Frame", {
    Name = "PageArea", Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 1, -30),
    BackgroundTransparency = 1, ClipsDescendants = true,
}, Content)

-- แถบท้าย
local Footer = Create("Frame", {
    AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.new(1, -20, 0, 22),
    BackgroundColor3 = C.Black, BackgroundTransparency = 0.35, BorderSizePixel = 0,
}, Main)
Round(Footer, 11)
local FooterText = Label(Footer, {
    Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), TextSize = 9, TextColor3 = C.Gray,
    TextTruncate = Enum.TextTruncate.AtEnd,
})

Every(1, function()
    FooterText.Text = GameInfo.Name .. "   |   ผู้เล่น " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. "   |   FPS " .. math.floor(Perf.fps + 0.5)
end, "footer")

--==================================================
-- ขนาดหน้าจอ / ตำแหน่งเมนู (ล็อก เลือกจากค่าที่กำหนดเท่านั้น)
--==================================================

function App.ApplyMenuPos()
    local s = FitScale.Scale
    local halfW, halfH = W * s / 2, H * s / 2
    local x, y, ox, oy = 0.5, 0.5, 0, 0
    local pos = G.menuPos
    if pos == "left" then x = 0 ox = halfW + 10
    elseif pos == "right" then x = 1 ox = -(halfW + 10)
    elseif pos == "top" then y = 0 oy = halfH + 8
    elseif pos == "bottom" then y = 1 oy = -(halfH + 8) end
    Holder.Position = UDim2.new(x, ox, y, oy)
end

function App.UpdateScale()
    local vp = ScreenSize()
    local fit = math.min((vp.X - 12) / W, (vp.Y - 16) / H)
    FitScale.Scale = math.clamp(math.min(fit, fit * 0 + 1) * G.scale, 0.4, math.max(0.4, fit))
    App.ApplyMenuPos()
end
App.UpdateScale()
if workspace.CurrentCamera then
    Connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() App.UpdateScale() end)
end

function App.SetOpacity(v)
    G.opacity = v
    Dim.BackgroundTransparency = v
end

--==================================================
-- หน้า / แท็บ / การนำทาง
--==================================================

local GROUPS = {
    {id = "home", label = "หน้าหลัก", icon = "home", tabs = {{"quick", "ควบคุมด่วน"}}},
    {id = "players", label = "ผู้เล่น", icon = "users", tabs = {{"plist", "รายชื่อ"}, {"pinfo", "ข้อมูล"}, {"phist", "ประวัติ"}}},
    {id = "target", label = "เป้าหมาย", icon = "target", tabs = {{"lock", "ล็อกเป้า"}, {"spec", "ติดตาม"}, {"cam", "กล้อง"}}},
    {id = "esp", label = "แสดงผล", icon = "eye", tabs = {{"esp", "แสดงตำแหน่ง"}}},
    {id = "char", label = "ตัวละคร", icon = "char", tabs = {{"move", "เคลื่อนไหว"}, {"warp", "วาร์ป"}, {"inspect", "ตรวจสอบ"}}},
    {id = "sys", label = "ระบบ", icon = "gauge", tabs = {{"perf", "ประสิทธิภาพ"}, {"game", "โปรไฟล์เกม"}, {"notif", "แจ้งเตือน"}, {"debug", "ดีบัก"}}},
    {id = "set", label = "ตั้งค่า", icon = "gear", tabs = {{"menu", "เมนู"}, {"preset", "ชุดค่า"}, {"dev", "ผู้พัฒนา"}}},
}

local Pages, Nav, PageToGroup = {}, {}, {}
App.Pages = Pages
for gi, g in ipairs(GROUPS) do
    for _, t in ipairs(g.tabs) do PageToGroup[t[1]] = gi end
end

local CurrentPage, CurrentGroup, PageBusy = "quick", 1, false
local TabButtons = {}

local function PaintNav(animate)
    local t = Theme.current
    for gi, n in ipairs(Nav) do
        local active = (gi == CurrentGroup)
        local col = active and t.Light or C.Gray
        n.icon.paint(col, animate)
        if animate then
            Animate(n.label, 0.2, {TextColor3 = col})
            Animate(n.btn, 0.2, {BackgroundTransparency = active and 0.78 or 1, BackgroundColor3 = active and t.Main or C.White})
        else
            n.label.TextColor3 = col
            n.btn.BackgroundTransparency = active and 0.78 or 1
            n.btn.BackgroundColor3 = active and t.Main or C.White
        end
        n.bar.Visible = active
    end
end
OnTheme(function(_, animate) PaintNav(animate) end)

local function PaintTabs()
    local t = Theme.current
    for _, tb in ipairs(TabButtons) do
        local active = (tb.id == CurrentPage)
        Animate(tb.btn, 0.18, {BackgroundColor3 = active and t.Main or C.Surface2, BackgroundTransparency = active and 0.1 or 0.4})
        tb.btn.TextColor3 = active and C.White or C.Gray
    end
end
OnTheme(function() PaintTabs() end)

local function BuildTabs(gi)
    for _, tb in ipairs(TabButtons) do tb.btn:Destroy() end
    TabButtons = {}
    local g = GROUPS[gi]
    local multi = #g.tabs > 1
    TabBar.Visible = multi
    PageArea.Position = UDim2.fromOffset(0, multi and 30 or 0)
    PageArea.Size = UDim2.new(1, 0, 1, multi and -30 or 0)
    if not multi then return end
    for i, t in ipairs(g.tabs) do
        local b = Create("TextButton", {
            Size = UDim2.new(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.Surface2,
            BackgroundTransparency = 0.4, BorderSizePixel = 0, Text = t[2], Font = HEAD, TextSize = 11,
            TextColor3 = C.Gray, AutoButtonColor = false, LayoutOrder = i, ClipsDescendants = true,
        }, TabBar)
        Round(b, 12)
        Create("UIPadding", {PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11)}, b)
        Connect(b.MouseButton1Down, function(x, y) Ripple(b, x, y) end)
        Connect(b.Activated, function() task.spawn(App.Goto, t[1]) end)
        table.insert(TabButtons, {id = t[1], btn = b})
    end
    PaintTabs()
end

function App.Goto(id)
    if PageBusy or App.Destroyed or not Pages[id] or id == CurrentPage then return end
    PageBusy = true
    local gi = PageToGroup[id]
    local old, new = Pages[CurrentPage], Pages[id]
    local dir = (gi > CurrentGroup) and 1 or -1
    if gi ~= CurrentGroup then
        CurrentGroup = gi
        BuildTabs(gi)
        PaintNav(true)
    end
    CurrentPage = id
    PaintTabs()
    Animate(old, 0.12, {Position = UDim2.fromOffset(0, -14 * dir)})
    task.wait(0.12)
    if App.Destroyed then return end
    old.Visible = false
    old.Position = UDim2.fromOffset(0, 0)
    new.Position = UDim2.fromOffset(0, 14 * dir)
    new.Visible = true
    Animate(new, 0.24, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back)
    task.wait(0.1)
    PageBusy = false
    if App.OnPageShown then pcall(App.OnPageShown, id) end
end

for gi, g in ipairs(GROUPS) do
    local b = Create("TextButton", {
        Name = g.id, Size = UDim2.new(1, -10, 0, 38), BackgroundColor3 = C.White, BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = gi,
    }, NavScroll)
    Round(b, 10)
    local bar = Create("Frame", {
        Position = UDim2.fromOffset(0, 9), Size = UDim2.new(0, 3, 1, -18), BackgroundColor3 = C.White, BorderSizePixel = 0,
        Visible = false, _t = {BackgroundColor3 = "Light"},
    }, b)
    Round(bar, 3)
    local holder = Create("Frame", {Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1}, b)
    local ico = IconBuilder(holder, 20)
    IconDefs[g.icon](ico)
    local lbl = Label(b, {
        Position = UDim2.fromOffset(0, 25), Size = UDim2.new(1, 0, 0, 11), Text = g.label, TextColor3 = C.Gray,
        Font = HEAD, TextSize = 8, TextXAlignment = Enum.TextXAlignment.Center,
    })
    Nav[gi] = {btn = b, icon = ico, label = lbl, bar = bar}
    Connect(b.MouseButton1Down, function(x, y) Ripple(b, x, y) end)
    Connect(b.Activated, function() task.spawn(App.Goto, g.tabs[1][1]) end)
end

BuildTabs(1)
PaintNav(false)

--==================================================
-- เปิด/ปิด/ย่อเมนู
--==================================================

App.MenuOpen = false
local MenuBusy, Minimized = false, false

function App.SetMenu(open)
    if MenuBusy or App.Destroyed or open == App.MenuOpen then return end
    MenuBusy = true
    App.MenuOpen = open
    if open then
        Main.Visible = true
        AnimScale.Scale = 0.85
        Animate(AnimScale, 0.32, {Scale = 1}, Enum.EasingStyle.Back)
        task.wait(0.32)
    else
        Animate(AnimScale, 0.16, {Scale = 0.9})
        task.wait(0.17)
        if not App.Destroyed then
            Main.Visible = false
            AnimScale.Scale = 1
        end
    end
    MenuBusy = false
end

function App.SetMin(m)
    if m == Minimized then return end
    Minimized = m
    if m then
        Content.Visible, Sidebar.Visible, Footer.Visible = false, false, false
        Animate(Main, 0.28, {Size = UDim2.new(1, 0, 0, 62)}, Enum.EasingStyle.Back)
    else
        Animate(Main, 0.28, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Back)
        task.delay(0.15, function()
            if not Minimized and not App.Destroyed then
                Content.Visible, Sidebar.Visible, Footer.Visible = true, true, true
            end
        end)
    end
end

HeaderButton(-42, "minus", function() App.SetMin(not Minimized) end)
HeaderButton(-8, "x", function() task.spawn(App.SetMenu, false) end)

Connect(Main:GetPropertyChangedSignal("Visible"), function()
    if Main.Visible then Main.Active = true end
end)--==================================================
-- หน้าต่างยืนยัน
--==================================================

function App.Confirm(title, message, onYes)
    local ov = Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.Black,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Active = true,
    }, Main)

    Round(ov, 28)

    local card = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(290, 136),
        BackgroundColor3 = C.Surface2,
        BorderSizePixel = 0,
    }, ov)

    Round(card, 18)
    Stroke(card, "Main", 2, 0.2)

    Label(card, {
        Position = UDim2.fromOffset(16, 12),
        Size = UDim2.new(1, -32, 0, 20),
        Text = title,
        Font = HEAD,
        TextSize = 14,
        _t = {TextColor3 = "Light"},
    })

    Label(card, {
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.new(1, -32, 0, 44),
        Text = message,
        TextColor3 = C.Gray,
        TextSize = 12,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })

    local function btn(text, x, main, cb)
        local b = Create("TextButton", {
            Position = UDim2.new(0, x, 1, -42),
            Size = UDim2.new(0.5, -22, 0, 30),
            BackgroundColor3 = main and Theme.current.Main or C.Off,
            Text = text,
            Font = HEAD,
            TextSize = 12,
            TextColor3 = C.White,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ClipsDescendants = true,
        }, card)

        Round(b, 10)

        Connect(b.MouseButton1Down, function(px, py)
            Ripple(b, px, py)
        end)

        Connect(b.Activated, function()
            ov:Destroy()
            if cb then
                task.spawn(cb)
            end
        end)
    end

    btn("ยกเลิก", 16, false, nil)
    btn("ยืนยัน", 158, true, onYes)
end

--==================================================
-- แจ้งเตือนแบบเลื่อนลง
--==================================================

function App.ShowToast(title, message, kind)
    local col =
        (kind == "success" and C.Green)
        or (kind == "warn" and C.Amber)
        or (kind == "error" and C.Red)
        or Theme.current.Light

    local toast = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, -70),
        Size = UDim2.fromOffset(300, 50),
        BackgroundColor3 = C.Surface2,
        BorderSizePixel = 0,
    }, Gui)

    Round(toast, 14)
    Stroke(toast, col, 1.2, 0.35)

    Round(Create("Frame", {
        Position = UDim2.fromOffset(0, 10),
        Size = UDim2.new(0, 3, 1, -20),
        BackgroundColor3 = col,
        BorderSizePixel = 0,
    }, toast), 3)

    Label(toast, {
        Position = UDim2.fromOffset(14, 6),
        Size = UDim2.new(1, -24, 0, 16),
        Text = title,
        Font = HEAD,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    Label(toast, {
        Position = UDim2.fromOffset(14, 24),
        Size = UDim2.new(1, -24, 0, 16),
        Text = message,
        TextSize = 10,
        TextColor3 = C.Gray,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local prog = Create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = col,
        BorderSizePixel = 0,
    }, toast)

    Animate(toast, 0.35, {
        Position = UDim2.new(0.5, 0, 0, 12)
    }, Enum.EasingStyle.Back)

    Animate(prog, 2.4, {
        Size = UDim2.new(0, 0, 0, 2)
    }, Enum.EasingStyle.Linear)

    task.wait(2.5)

    if App.Destroyed then
        return
    end

    Animate(toast, 0.25, {
        Position = UDim2.new(0.5, 0, 0, -70)
    })

    task.wait(0.28)
    toast:Destroy()
end

--==================================================
-- HUD: FPS / PING
--==================================================

local Overlay = Create("Frame", {
    Position = UDim2.fromOffset(12, 40),
    Size = UDim2.fromOffset(112, 40),
    BackgroundColor3 = C.Black,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
    Visible = false,
}, Gui)

Round(Overlay, 10)
Stroke(Overlay, "Main", 1, 0.3)

local OvFps = Label(Overlay, {
    Position = UDim2.fromOffset(10, 4),
    Size = UDim2.new(1, -16, 0, 15),
    Font = HEAD,
    TextSize = 11,
    _ns = true,
})

local OvPing = Label(Overlay, {
    Position = UDim2.fromOffset(10, 20),
    Size = UDim2.new(1, -16, 0, 15),
    Font = HEAD,
    TextSize = 11,
    _ns = true,
})

function App.RefreshOverlay()
    Overlay.Visible = G.showFps or G.showPing

    OvFps.Visible = G.showFps
    OvPing.Visible = G.showPing

    local n =
        (G.showFps and 1 or 0)
        + (G.showPing and 1 or 0)

    Overlay.Size = UDim2.fromOffset(112, 8 + n * 16)

    OvPing.Position = UDim2.fromOffset(
        10,
        G.showFps and 20 or 4
    )
end

App.RefreshOverlay()

Every(0.5, function()
    if not Overlay.Visible then
        return
    end

    OvFps.Text = "FPS: " .. math.floor(Perf.fps + 0.5)

    OvPing.Text = "Ping: " ..
        (Perf.ping and
        (math.floor(Perf.ping + 0.5) .. " ms")
        or "N/A")
end, "overlay")

--==================================================
-- เสียงคลิก
--==================================================

do
    local snd = Create("Sound", {
        SoundId = "rbxasset://sounds/button.wav",
        Volume = 0.4,
    }, Gui)

    function App.Click()
        if G.sound then
            pcall(function()
                snd:Play()
            end)
        end
    end
end

--==================================================
-- การ์ดเป้าหมายบนจอ
--==================================================

do
    local hud = Create("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 40),
        Size = UDim2.fromOffset(176, 52),
        BackgroundColor3 = C.Black,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Visible = false,
    }, Gui)

    Round(hud, 14)
    Stroke(hud, "Main", 1.5, 0.2)

    local av = Create("ImageLabel", {
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = C.Surface2,
        ScaleType = Enum.ScaleType.Crop,
        BorderSizePixel = 0,
    }, hud)

    Round(av, 100)

    local nm = Label(hud, {
        Position = UDim2.fromOffset(52, 6),
        Size = UDim2.new(1, -60, 0, 15),
        Font = HEAD,
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        _ns = true,
    })

    local inf = Label(hud, {
        Position = UDim2.fromOffset(52, 22),
        Size = UDim2.new(1, -60, 0, 12),
        TextSize = 9,
        TextColor3 = C.Gray,
        _ns = true,
    })

    local bk = Create("Frame", {
        Position = UDim2.fromOffset(52, 38),
        Size = UDim2.new(1, -62, 0, 5),
        BackgroundColor3 = C.Off,
        BorderSizePixel = 0,
    }, hud)

    Round(bk, 3)

    local fl = Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.Green,
        BorderSizePixel = 0,
    }, bk)

    Round(fl, 3)

    local last

    Every(0.25, function()
        local p = Target.player

        local show =
            G.targetHud
            and Target.locked
            and p ~= nil
            and p.Parent == Players

        hud.Visible = show

        if not show then
            last = nil
            return
        end

        if p ~= last then
            last = p
            av.Image = ""
            Avatar.Request(p.UserId, av)
        end

        nm.Text = p.DisplayName

        local hp, mh = HealthOf(p)

        local r = (
            hp ~= nil
            and mh ~= nil
            and mh > 0
        ) and math.clamp(hp / mh, 0, 1) or 0

        fl.Size = UDim2.fromScale(r, 1)

        fl.BackgroundColor3 =
            Color3.fromRGB(235, 70, 80):Lerp(C.Green, r)

        inf.Text = FmtDist(Dist(p)) ..
            (hp and ("  |  " .. math.floor(hp + 0.5) .. " HP") or "")
    end, "hud")
end

--==================================================
-- แถบควบคุมตอนติดตามผู้เล่น
--==================================================

do
    local bar = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 68),
        Size = UDim2.fromOffset(252, 38),
        BackgroundColor3 = C.Black,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Visible = false,
    }, Gui)

    Round(bar, 19)
    Stroke(bar, "Main", 1.5, 0.2)

    local name = Label(bar, {
        Position = UDim2.fromOffset(40, 0),
        Size = UDim2.new(1, -112, 1, 0),
        Font = HEAD,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        _ns = true,
    })

    local function sb(ax, x, icon, fn)
        local b = Create("TextButton", {
            AnchorPoint = Vector2.new(ax, 0.5),
            Position = UDim2.new(ax, x, 0.5, 0),
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = C.Surface2,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
        }, bar)

        Round(b, 14)

        local ic = IconBuilder(b, 16)
        IconDefs[icon](ic)
        ic.paint(C.White)

        Connect(b.Activated, fn)
    end

    sb(0, 6, "left", function()
        Cam.Step(-1)
    end)

    sb(1, -40, "right", function()
        Cam.Step(1)
    end)

    sb(1, -6, "x", function()
        Cam.Stop("หยุดติดตามแล้ว")
    end)

    local function upd()
        local p = Cam.subject

        bar.Visible = (p ~= nil)

        if p then
            name.Text = p.DisplayName .. "  |  " .. FmtDist(Dist(p))
        end
    end

    Cam.evt.Connect(upd)

    Every(0.5, upd, "specbar")
end

--==================================================
-- ปุ่มเปิดเมนูลอย
--==================================================

do
    local SZ = 52

    local function def()
        return 14, math.floor(ScreenSize().Y * 0.4)
    end

    local dx, dy = def()

    local btn = Create("TextButton", {
        Name = "FloatingToggle",

        Position = UDim2.fromOffset(
            G.toggleX >= 0 and G.toggleX or dx,
            G.toggleY >= 0 and G.toggleY or dy
        ),

        Size = UDim2.fromOffset(SZ, SZ),
        BackgroundColor3 = C.Black,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, Gui)

    Round(btn, 100)

    ThemedGradient(
        Stroke(btn, C.White, 2.5, 0),
        0,
        {"Main", "Light", "Dark", "Main"}
    )

    local sc = Create("UIScale", {
        Scale = 1,
    }, btn)

    local pulse = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(56, 56),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 19,
    }, btn)

    Round(pulse, 100)

    local ps = Stroke(pulse, "Light", 2, 0.4)

    TweenService:Create(
        pulse,
        TweenInfo.new(
            1.6,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out,
            -1
        ),
        {
            Size = UDim2.fromOffset(84, 84)
        }
    ):Play()

    TweenService:Create(
        ps,
        TweenInfo.new(
            1.6,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out,
            -1
        ),
        {
            Transparency = 1
        }
    ):Play()

    Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(44, 44),
        BackgroundTransparency = 1,
        Image = CONFIG.Logo,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 21,
    }, btn)

    App.Toggle = btn

    local function clamp(x, y)
        local s = ScreenSize()

        return
            math.clamp(x, 0, math.max(0, s.X - SZ)),
            math.clamp(y, 0, math.max(0, s.Y - SZ))
    end

    local drag, start, origin, moved

    Connect(btn.InputBegan, function(i)
        if
            i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1
        then
            drag, moved = i, false

            start = i.Position

            origin = Vector2.new(
                btn.Position.X.Offset,
                btn.Position.Y.Offset
            )

            Animate(sc, 0.1, {
                Scale = 0.9
            })
        end
    end)

    Connect(UIS.InputChanged, function(i)
        if not drag then
            return
        end

        if
            i == drag
            or (
                drag.UserInputType == Enum.UserInputType.MouseButton1
                and i.UserInputType == Enum.UserInputType.MouseMovement
            )
        then
            local d = i.Position - start

            if d.Magnitude > 6 then
                moved = true
            end

            if d.Magnitude > 3 then
                local x, y = clamp(
                    origin.X + d.X,
                    origin.Y + d.Y
                )

                btn.Position = UDim2.fromOffset(x, y)
            end
        end
    end)

    Connect(UIS.InputEnded, function(i)
        if not drag then
            return
        end

        if
            i == drag
            or (
                drag.UserInputType == Enum.UserInputType.MouseButton1
                and i.UserInputType == Enum.UserInputType.MouseButton1
            )
        then
            drag = nil

            Animate(sc, 0.2, {
                Scale = 1
            }, Enum.EasingStyle.Back)

            if moved then
                local x = btn.Position.X.Offset
                local y = btn.Position.Y.Offset

                if G.snapEdge then
                    local s = ScreenSize()

                    x = (
                        x + SZ / 2 < s.X / 2
                    ) and 6 or (s.X - SZ - 6)

                    Animate(btn, 0.3, {
                        Position = UDim2.fromOffset(x, y)
                    }, Enum.EasingStyle.Back)
                end

                G.toggleX, G.toggleY = x, y

                QueueSave("g")
            else
                App.Click()

                task.spawn(
                    App.SetMenu,
                    not App.MenuOpen
                )
            end
        end
    end)

    function App.ResetToggle()
        G.toggleX, G.toggleY = -1, -1

        local x, y = def()

        Animate(btn, 0.3, {
            Position = UDim2.fromOffset(x, y)
        }, Enum.EasingStyle.Back)
    end

    local cam = workspace.CurrentCamera

    if cam then
        Connect(
            cam:GetPropertyChangedSignal("ViewportSize"),
            function()
                local x, y = clamp(
                    btn.Position.X.Offset,
                    btn.Position.Y.Offset
                )

                btn.Position = UDim2.fromOffset(x, y)
            end
        )
    end
end--==================================================
-- ชุดคอมโพเนนต์ UI (K)
--==================================================

local K = {}

K.fmt = {
    num = function(v) return tostring(math.floor(v * 10 + 0.5) / 10) end,
    pct = function(v) return math.floor(v * 100 + 0.5) .. "%" end,
    deg = function(v) return math.floor(v + 0.5) .. "°" end,
    stud = function(v) return math.floor(v + 0.5) .. " studs" end,
    sec = function(v) return math.floor(v + 0.5) .. " วินาที" end,
    x = function(v) return string.format("%.1fx", v) end,
}

App.Shown = {}
App.OnPageShown = function(id)
    local f = App.Shown[id]
    if f then f() end
end

function K.shown(inst)
    local p = inst
    while p and p ~= Gui do
        if p:IsA("GuiObject") and not p.Visible then return false end
        p = p.Parent
    end
    return p == Gui
end

function K.live(inst, fn, iv)
    Every(iv or 0.5, function()
        if K.shown(inst) then fn() end
    end, "live")
end

function K.bind(t, k, after, save)
    return function() return t[k] end, function(v)
        t[k] = v
        if after then after(v) end
        QueueSave(save or "s")
    end
end

function K.page(id)
    local p = Create("ScrollingFrame", {
        Name = id, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, Active = true, Visible = false, _t = {ScrollBarImageColor3 = "Main"},
    }, PageArea)
    Create("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, p)
    Create("UIPadding", {PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6)}, p)
    Pages[id] = p
    return p
end

function K.card(parent, order, h)
    local f = Create("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.Surface, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = order}, parent)
    Round(f, 12)
    Stroke(f, "Border", 1, 0.35)
    return f
end

function K.sec(parent, order, text)
    return Label(parent, {Size = UDim2.new(1, 0, 0, 16), Text = text, Font = HEAD, TextSize = 10, LayoutOrder = order, _t = {TextColor3 = "Light"}})
end

local function two(row, title, desc, rw)
    rw = rw or 90
    Label(row, {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -rw, 0, 16), Text = title, Font = HEAD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd})
    Label(row, {Position = UDim2.fromOffset(12, 23), Size = UDim2.new(1, -rw, 0, 14), Text = desc or "", TextSize = 9, TextColor3 = C.Gray, TextTruncate = Enum.TextTruncate.AtEnd})
end

function K.btn(parent, text, pos, size, anchor)
    local b = Create("TextButton", {
        AnchorPoint = anchor or Vector2.new(0, 0), Position = pos, Size = size, BackgroundColor3 = C.White, Text = text,
        TextColor3 = C.White, Font = HEAD, TextSize = 10, AutoButtonColor = false, ClipsDescendants = true, BorderSizePixel = 0,
        _t = {BackgroundColor3 = "Main"},
    }, parent)
    Round(b, 10)
    Connect(b.MouseEnter, function() Animate(b, 0.15, {BackgroundColor3 = Theme.current.Light}) end)
    Connect(b.MouseLeave, function() Animate(b, 0.15, {BackgroundColor3 = Theme.current.Main}) end)
    Connect(b.MouseButton1Down, function(x, y)
        Ripple(b, x, y)
        App.Click()
    end)
    return b
end

function K.tog(parent, order, title, desc, get, set)
    local row = K.card(parent, order, 44)
    two(row, title, desc, 64)
    local tr = Create("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(38, 20), BackgroundColor3 = C.Off, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, row)
    Round(tr, 10)
    local kn = Create("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C.White, BorderSizePixel = 0}, tr)
    Round(kn, 10)
    local function draw(anim)
        local on = get() and true or false
        local pos = on and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        local col = on and Theme.current.Main or C.Off
        if anim then
            Animate(kn, 0.18, {Position = pos}, Enum.EasingStyle.Back)
            Animate(tr, 0.18, {BackgroundColor3 = col})
        else
            kn.Position = pos
            tr.BackgroundColor3 = col
        end
    end
    OnTheme(function(_, a) draw(a) end)
    table.insert(App.Controls, function() draw(false) end)
    Connect(tr.Activated, function()
        App.Click()
        set(not get())
        draw(true)
    end)
    return row
end

function K.act(parent, order, title, desc, text, cb)
    local row = K.card(parent, order, 44)
    two(row, title, desc, 100)
    local b = K.btn(row, text, UDim2.new(1, -10, 0.5, 0), UDim2.fromOffset(80, 26), Vector2.new(1, 0.5))
    Connect(b.Activated, function() task.spawn(cb) end)
    return row
end

function K.sli(parent, order, title, lo, hi, step, fmt, done, get, set)
    local row = K.card(parent, order, 50)
    Label(row, {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -100, 0, 16), Text = title, Font = HEAD, TextSize = 12})
    local vl = Label(row, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(84, 16), Font = HEAD, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, _t = {TextColor3 = "Light"}})
    local tk = Create("Frame", {Position = UDim2.new(0, 12, 0, 34), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = C.Off, BorderSizePixel = 0}, row)
    Round(tk, 3)
    local fl = Create("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.White, BorderSizePixel = 0, _t = {BackgroundColor3 = "Main"}}, tk)
    Round(fl, 3)
    local kn = Create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C.White, BorderSizePixel = 0}, tk)
    Round(kn, 10)
    Stroke(kn, "Light", 2, 0)
    local hit = Create("TextButton", {Position = UDim2.new(0, 6, 0, 22), Size = UDim2.new(1, -12, 0, 28), BackgroundTransparency = 1, Text = ""}, row)
    local function draw()
        local v = get()
        local a = math.clamp((v - lo) / (hi - lo), 0, 1)
        fl.Size = UDim2.fromScale(a, 1)
        kn.Position = UDim2.fromScale(a, 0.5)
        vl.Text = fmt and fmt(v) or tostring(v)
    end
    table.insert(App.Controls, draw)
    draw()
    local function lockScroll(v)
        if parent:IsA("ScrollingFrame") then parent.ScrollingEnabled = v end
    end
    local function from(x)
        local a = math.clamp((x - tk.AbsolutePosition.X) / math.max(tk.AbsoluteSize.X, 1), 0, 1)
        local v = math.clamp(math.floor((lo + (hi - lo) * a) / step + 0.5) * step, lo, hi)
        set(v)
        draw()
    end
    local drag
    Connect(hit.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = i
            lockScroll(false)
            from(i.Position.X)
        end
    end)
    Connect(UIS.InputChanged, function(i)
        if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then from(i.Position.X) end
    end)
    Connect(UIS.InputEnded, function(i)
        if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseButton1) then
            drag = nil
            lockScroll(true)
            if done then done(get()) end
        end
    end)
    return row
end

function K.seg(parent, order, title, opts, get, set)
    local row = K.card(parent, order, 58)
    Label(row, {Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 16), Text = title, Font = HEAD, TextSize = 12})
    local box = Create("Frame", {Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 26), BackgroundTransparency = 1}, row)
    Create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, box)
    local n, btns = #opts, {}
    for i, o in ipairs(opts) do
        local b = Create("TextButton", {Size = UDim2.new(1 / n, -math.ceil(4 * (n - 1) / n), 1, 0), BackgroundColor3 = C.Surface2, Text = o[2], Font = HEAD, TextSize = 10, TextColor3 = C.Gray, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i, ClipsDescendants = true}, box)
        Round(b, 9)
        btns[i] = b
        Connect(b.MouseButton1Down, function(x, y) Ripple(b, x, y) end)
        Connect(b.Activated, function()
            App.Click()
            set(o[1])
            for j, oo in ipairs(opts) do
                local on = (get() == oo[1])
                Animate(btns[j], 0.15, {BackgroundColor3 = on and Theme.current.Main or C.Surface2})
                btns[j].TextColor3 = on and C.White or C.Gray
            end
        end)
    end
    local function draw()
        for i, o in ipairs(opts) do
            local on = (get() == o[1])
            Animate(btns[i], 0.15, {BackgroundColor3 = on and Theme.current.Main or C.Surface2})
            btns[i].TextColor3 = on and C.White or C.Gray
        end
    end
    OnTheme(function() draw() end)
    table.insert(App.Controls, draw)
    return row
end

function K.inp(parent, order, ph, onChange, onEnter)
    local f = Create("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Surface2, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = order}, parent)
    Round(f, 12)
    local st = Stroke(f, "Border", 1, 0.2)
    local ic = Create("Frame", {Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1}, f)
    local ib = IconBuilder(ic, 18)
    IconDefs.search(ib)
    ib.paint(C.Gray)
    local box = Create("TextBox", {Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -68, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = ph, PlaceholderColor3 = C.Off, TextColor3 = C.White, Font = BODY, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false}, f)
    local x = Create("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.Off, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Visible = false}, f)
    Round(x, 12)
    local xi = IconBuilder(x, 12)
    IconDefs.xs(xi)
    xi.paint(C.White)
    Connect(box:GetPropertyChangedSignal("Text"), function()
        x.Visible = box.Text ~= ""
        if onChange then onChange(box.Text) end
    end)
    Connect(box.Focused, function() Animate(st, 0.15, {Color = Theme.current.Main}) end)
    Connect(box.FocusLost, function(enter)
        Animate(st, 0.15, {Color = Theme.current.Border})
        if enter and onEnter then onEnter(box.Text) end
    end)
    Connect(x.Activated, function() box.Text = "" end)
    return {frame = f, box = box}
end

function K.txt(parent, order, text, color)
    local f = Create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Surface, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = order}, parent)
    Round(f, 12)
    Stroke(f, "Border", 1, 0.35)
    Create("UIPadding", {PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, f)
    local l = Label(f, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text, TextColor3 = color or C.White, TextSize = 11, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.15})
    return f, l
end

function K.grid(parent, order, items)
    local rows = math.ceil(#items / 2)
    local f = Create("Frame", {Size = UDim2.new(1, 0, 0, rows * 38 - 4), BackgroundTransparency = 1, LayoutOrder = order}, parent)
    Create("UIGridLayout", {CellSize = UDim2.new(0.5, -3, 0, 34), CellPadding = UDim2.fromOffset(6, 4), SortOrder = Enum.SortOrder.LayoutOrder}, f)
    for i, it in ipairs(items) do
        local b = Create("TextButton", {BackgroundColor3 = C.Surface2, Text = it[1], TextColor3 = C.White, Font = HEAD, TextSize = 11, AutoButtonColor = false, ClipsDescendants = true, BorderSizePixel = 0, LayoutOrder = i, TextWrapped = true}, f)
        Round(b, 10)
        Stroke(b, "Border", 1, 0.4)
        local function draw()
            local on = it[3] and it[3]()
            Animate(b, 0.15, {BackgroundColor3 = on and Theme.current.Main or C.Surface2})
        end
        if it[3] then
            OnTheme(function() draw() end)
            table.insert(App.Controls, draw)
        end
        Connect(b.MouseButton1Down, function(x, y)
            Ripple(b, x, y)
            App.Click()
        end)
        Connect(b.Activated, function()
            task.spawn(it[2])
            if it[3] then task.defer(draw) end
        end)
    end
    return f
end

function K.item(parent, order, title, desc, b1, f1, b2, f2)
    local row = K.card(parent, order, 42)
    two(row, title, desc, (b1 and 74 or 0) + (b2 and 74 or 0) + 12)
    local x = -8
    for _, bf in ipairs({{b2, f2}, {b1, f1}}) do
        if bf[1] then
            local b = K.btn(row, bf[1], UDim2.new(1, x, 0.5, 0), UDim2.fromOffset(66, 24), Vector2.new(1, 0.5))
            Connect(b.Activated, function() task.spawn(bf[2]) end)
            x = x - 72
        end
    end
    return row
end

function K.prof(parent, order, getP, getS)
    local f = K.card(parent, order, 86)
    local av = Create("ImageLabel", {Position = UDim2.fromOffset(10, 11), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.Surface2, ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0}, f)
    Round(av, 100)
    ThemedGradient(Stroke(av, C.White, 2, 0), 45, {"Light", "Dark", "Main"})
    local n = Label(f, {Position = UDim2.fromOffset(80, 8), Size = UDim2.new(1, -90, 0, 18), Font = HEAD, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd})
    local u = Label(f, {Position = UDim2.fromOffset(81, 27), Size = UDim2.new(1, -90, 0, 13), TextSize = 9, TextColor3 = C.Gray, TextTruncate = Enum.TextTruncate.AtEnd})
    local i = Label(f, {Position = UDim2.fromOffset(81, 41), Size = UDim2.new(1, -90, 0, 13), TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd})
    local bk = Create("Frame", {Position = UDim2.new(0, 81, 0, 58), Size = UDim2.new(1, -92, 0, 6), BackgroundColor3 = C.Off, BorderSizePixel = 0}, f)
    Round(bk, 3)
    local fl = Create("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Green, BorderSizePixel = 0}, bk)
    Round(fl, 3)
    local s = Label(f, {Position = UDim2.fromOffset(81, 68), Size = UDim2.new(1, -90, 0, 12), Font = HEAD, TextSize = 9, _t = {TextColor3 = "Light"}})
    local last
    local function upd()
        local p = getP()
        if not p or p.Parent ~= Players then
            n.Text, u.Text, i.Text, s.Text = "ยังไม่ได้เลือก", "", "", ""
            fl.Size = UDim2.fromScale(0, 1)
            av.Image = ""
            last = nil
            return
        end
        if p ~= last then
            last = p
            av.Image = ""
            Avatar.Request(p.UserId, av)
        end
        n.Text = p.DisplayName
        u.Text = "@" .. p.Name .. "  |  ID " .. p.UserId
        local tn = TeamOf(p)
        local hp, mh = HealthOf(p)
        i.Text = tn .. "  |  " .. FmtDist(Dist(p))
        local r = (hp and mh > 0) and math.clamp(hp / mh, 0, 1) or 0
        fl.Size = UDim2.fromScale(r, 1)
        fl.BackgroundColor3 = Color3.fromRGB(235, 70, 80):Lerp(C.Green, r)
        s.Text = (hp and (math.floor(hp + 0.5) .. "/" .. math.floor(mh + 0.5) .. " HP") or "ไม่มีตัวละคร") .. "  |  " .. (getS and getS(p) or "")
    end
    upd()
    K.live(f, upd, 0.4)
    return f
end

function K.build(page, items, order)
    order = order or 0
    for _, it in ipairs(items) do
        order = order + 1
        local t = it[1]
        if t == "sec" then K.sec(page, order, it[2])
        elseif t == "tog" then K.tog(page, order, it[2], it[3], it[4], it[5])
        elseif t == "sli" then K.sli(page, order, it[2], it[3], it[4], it[5], it[6], it[7], it[8], it[9])
        elseif t == "seg" then K.seg(page, order, it[2], it[3], it[4], it[5])
        elseif t == "act" then K.act(page, order, it[2], it[3], it[4], it[5])
        elseif t == "txt" then K.txt(page, order, it[2], it[3])
        elseif t == "grid" then K.grid(page, order, it[2]) end
    end
    return order
--==================================================
-- ตัวเลือกผู้เล่น (ใช้ร่วมกันหลายหน้า) / การเลือกผู้เล่น
--==================================================

App.SelEvt = Signal()
App.Sel = nil

function App.Select(p, go)
    App.Sel = p
    App.SelEvt.Fire()
    if go then task.spawn(App.Goto, "pinfo") end
end

function App.AddSearch(q)
    q = trim(q)
    if q == "" then return end
    local h = G.searchHistory
    local i = table.find(h, q)
    if i then table.remove(h, i) end
    table.insert(h, 1, q)
    while #h > 12 do table.remove(h) end
    QueueSave("g")
end

function K.picker(parent, order, opts)
    local o = {q = "", sort = "name", fav = "all", dirty = true, rows = {}}
    local box = Create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order}, parent)
    Create("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, box)
    local inp = K.inp(box, 1, "ค้นหาชื่อ / ชื่อบัญชี / User ID", function(t)
        o.q = t
        o.dirty = true
    end, function(t) App.AddSearch(t) end)
    K.seg(box, 2, "เรียงลำดับ", {{"name", "ชื่อ"}, {"dist", "ระยะห่าง"}, {"hp", "พลังชีวิต"}}, function() return o.sort end, function(v) o.sort = v o.dirty = true end)
    K.seg(box, 3, "แสดง", {{"all", "ทั้งหมด"}, {"fav", "คนโปรด"}}, function() return o.fav end, function(v) o.fav = v o.dirty = true end)
    local info = Label(box, {Size = UDim2.new(1, 0, 0, 14), TextSize = 10, TextColor3 = C.Gray, LayoutOrder = 4})
    local list = Create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 5}, box)
    Create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, list)

    local function makeRow(p, idx)
        local f = Create("TextButton", {Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.Surface, BackgroundTransparency = 0.2, Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = idx, ClipsDescendants = true}, list)
        Round(f, 12)
        Stroke(f, "Border", 1, 0.4)
        local av = Create("ImageLabel", {Position = UDim2.fromOffset(8, 9), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C.Surface2, ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0}, f)
        Round(av, 100)
        Avatar.Request(p.UserId, av)
        Label(f, {Position = UDim2.fromOffset(50, 5), Size = UDim2.new(1, -96, 0, 16), Text = p.DisplayName, Font = HEAD, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd})
        Label(f, {Position = UDim2.fromOffset(50, 21), Size = UDim2.new(1, -96, 0, 13), Text = "@" .. p.Name .. "  |  ID " .. p.UserId, TextSize = 9, TextColor3 = C.Gray, TextTruncate = Enum.TextTruncate.AtEnd})
        local inf = Label(f, {Position = UDim2.fromOffset(50, 35), Size = UDim2.new(1, -96, 0, 13), TextSize = 9, TextTruncate = Enum.TextTruncate.AtEnd})
        local star = Create("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Text = ""}, f)
        local si = IconBuilder(star, 18)
        IconDefs.star(si)
        local function upd()
            local tn, tc = TeamOf(p)
            local hp, mh = HealthOf(p)
            inf.Text = tn .. "  |  " .. (hp and (math.floor(hp + 0.5) .. "/" .. math.floor(mh + 0.5)) or "ไม่มีตัวละคร") .. "  |  " .. FmtDist(Dist(p))
            inf.TextColor3 = tc
            si.paint(IsFav(p.UserId) and C.Amber or C.Off)
        end
        upd()
        Connect(star.Activated, function()
            local added = ToggleFav(p.UserId)
            upd()
            Notify(added and "เพิ่มคนโปรด" or "ลบคนโปรด", p.DisplayName, "info", "system")
            if o.fav == "fav" then o.dirty = true end
        end)
        Connect(f.MouseButton1Down, function(x, y) Ripple(f, x, y) end)
        Connect(f.Activated, function()
            App.AddSearch(o.q)
            opts.onPick(p)
        end)
        return upd
    end

    function o.refresh()
        o.dirty = false
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
        end
        o.rows = {}
        local q = trim(o.q):lower()
        local arr = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if opts.self or p ~= Player then
                local s = (q == "") and 100 or SearchScore(p, q)
                if s >= 35 and (o.fav == "all" or IsFav(p.UserId)) then
                    arr[#arr + 1] = {p = p, s = s, d = Dist(p) or 1e9, h = (HealthOf(p)) or -1}
                end
            end
        end
        table.sort(arr, function(a, b)
            if q ~= "" and a.s ~= b.s then return a.s > b.s end
            if o.sort == "dist" then return a.d < b.d end
            if o.sort == "hp" then return a.h > b.h end
            return a.p.Name:lower() < b.p.Name:lower()
        end)
        info.Text = "พบ " .. #arr .. " คน" .. ((#arr > 40) and " (แสดง 40 คนแรก)" or "")
        for i = 1, math.min(#arr, 40) do
            table.insert(o.rows, makeRow(arr[i].p, i))
        end
        if #arr == 0 then
            Label(list, {Size = UDim2.new(1, 0, 0, 30), Text = (q == "") and "ไม่มีผู้เล่นให้แสดง" or ("ไม่พบผู้เล่นที่ตรงกับ \"" .. o.q .. "\""), TextSize = 11, TextColor3 = C.Gray, TextXAlignment = Enum.TextXAlignment.Center})
            if q ~= "" and o.warned ~= q then
                o.warned = q
                Notify("ไม่พบผู้เล่น", "ไม่พบ \"" .. o.q .. "\" ในเซิร์ฟเวอร์นี้", "warn", "system")
            end
        end
    end

    Every(0.25, function()
        if o.dirty and K.shown(box) then o.refresh() end
    end, "picker")
    Every(1, function()
        if K.shown(box) then
            for _, u in ipairs(o.rows) do u() end
        end
    end, "picker-live")
    Hook("Join", function() o.dirty = true end)
    Hook("Leave", function() o.dirty = true end)
    function o.setQuery(t) inp.box.Text = t end
    function o.focus() inp.box:CaptureFocus() end
    return o
end

--==================================================
-- หน้า: ควบคุมด่วน
--==================================================

do
    local pg = K.page("quick")
    pg.Visible = true
    local _, st = K.txt(pg, 1, "")
    K.live(pg, function()
        local t = Target.player
        st.Text = GameInfo.Name .. "\nผู้เล่น " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. "   |   FPS " .. math.floor(Perf.fps + 0.5)
            .. "\nเป้าหมาย: " .. (t and (t.DisplayName .. " (" .. FmtDist(Dist(t)) .. ")") or "ยังไม่ได้ล็อก")
            .. "   |   ติดตาม: " .. (Cam.subject and Cam.subject.DisplayName or "ไม่ได้ติดตาม")
    end)
    K.sec(pg, 2, "ควบคุมด่วน")
    K.grid(pg, 3, {
        {"ล็อกเป้าหมาย", function()
            local p = Target.Nearest(false)
            if p then Target.Lock(p) else Notify("ไม่พบเป้าหมาย", "ไม่มีผู้เล่นอื่นที่มีตัวละคร", "warn", "target") end
        end},
        {"ปลดล็อกเป้าหมาย", function() Target.Unlock() end},
        {"ติดตามผู้เล่น", function()
            local p = Target.player
            if Valid(p) then Cam.Spectate(p) else Notify("ยังไม่ได้ล็อกเป้าหมาย", "ล็อกเป้าหมายก่อนแล้วจึงติดตาม", "warn", "target") end
        end},
        {"หยุดติดตาม", function()
            if Cam.subject then Cam.Stop("กลับมุมมองตัวเองแล้ว") else Notify("ไม่ได้ติดตามใคร", "ยังไม่ได้เปิดโหมดติดตาม", "info", "target") end
        end},
        {"เปิดรายชื่อผู้เล่น", function() App.Goto("plist") end},
        {"ค้นหาผู้เล่น", function()
            App.Goto("plist")
            task.delay(0.5, function() if App.PL then App.PL.focus() end end)
        end},
        {"แสดง FPS", function() G.showFps = not G.showFps App.RefreshOverlay() QueueSave("g") end, function() return G.showFps end},
        {"แสดง Ping", function() G.showPing = not G.showPing App.RefreshOverlay() QueueSave("g") end, function() return G.showPing end},
        {"รีเซ็ตกล้อง", function() Cam.Reset() end},
        {"ซ่อนเมนู", function()
            App.SetMenu(false)
            Notify("ซ่อนเมนูแล้ว", "แตะปุ่มลอยเพื่อเปิดเมนูอีกครั้ง", "info", "system")
        end},
    })
end

--==================================================
-- หน้า: รายชื่อผู้เล่น
--==================================================

do
    local pg = K.page("plist")
    App.PL = K.picker(pg, 1, {self = true, onPick = function(p) App.Select(p, true) end})
end

--==================================================
-- หน้า: ข้อมูลผู้เล่น
--==================================================

do
    local pg = K.page("pinfo")
    local empty = K.txt(pg, 1, "ยังไม่ได้เลือกผู้เล่น\nไปที่แท็บ \"รายชื่อ\" แล้วแตะผู้เล่นเพื่อดูข้อมูลส่วนตัว", C.Gray)
    local box = Create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Visible = false}, pg)
    Create("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, box)
    K.prof(box, 1, function() return App.Sel end, function(p) return IsFav(p.UserId) and "คนโปรด" or "ผู้เล่นในเซิร์ฟเวอร์" end)
    local _, info = K.txt(box, 2, "")
    K.grid(box, 3, {
        {"ล็อกเป้าหมาย", function() if Valid(App.Sel) then Target.Lock(App.Sel) else Notify("ล็อกไม่ได้", "ผู้เล่นนี้ยังไม่มีตัวละคร", "warn", "target") end end},
        {"ติดตามผู้เล่น", function() if Valid(App.Sel) then Cam.Spectate(App.Sel) else Notify("ติดตามไม่ได้", "ผู้เล่นนี้ยังไม่มีตัวละคร", "warn", "target") end end},
        {"คนโปรด", function()
            if App.Sel then
                local added = ToggleFav(App.Sel.UserId)
                Notify(added and "เพิ่มคนโปรด" or "ลบคนโปรด", App.Sel.DisplayName, "info", "system")
            end
        end, function() return App.Sel ~= nil and IsFav(App.Sel.UserId) end},
        {"ตรวจสอบตัวละคร", function() App.InspectSel = true App.Goto("inspect") end},
        {"คัดลอก User ID", function() if App.Sel then CopyText(tostring(App.Sel.UserId), "User ID") end end},
        {"คัดลอกชื่อบัญชี", function() if App.Sel then CopyText(App.Sel.Name, "ชื่อบัญชี") end end},
    })
    local function upd()
        local p = App.Sel
        if p and p.Parent ~= Players then
            App.Sel = nil
            p = nil
            Notify("ผู้เล่นออกจากเกม", "ผู้เล่นที่เลือกไว้ได้ออกไปแล้ว", "warn", "system")
        end
        empty.Visible = (p == nil)
        box.Visible = (p ~= nil)
        if not p then return end
        local tn = TeamOf(p)
        local hp, mh = HealthOf(p)
        local h = GetHum(p)
        info.Text = table.concat({
            "ชื่อที่แสดง: " .. p.DisplayName, "ชื่อบัญชี: @" .. p.Name, "User ID: " .. p.UserId, "อายุบัญชี: " .. p.AccountAge .. " วัน",
            "ทีม: " .. tn, "พลังชีวิต: " .. (hp and (math.floor(hp + 0.5) .. " / " .. math.floor(mh + 0.5)) or "ไม่มีตัวละคร"),
            "ระยะห่าง: " .. FmtDist(Dist(p)), "ตัวละคร: " .. (h and ((h.RigType == Enum.HumanoidRigType.R15) and "R15" or "R6") or "ไม่ทราบ"),
        }, "\n")
    end
    K.live(pg, upd)
    App.SelEvt.Connect(upd)
end

--==================================================
-- หน้า: ประวัติผู้เล่น / คนโปรด / ประวัติการค้นหา
--==================================================

do
    local pg = K.page("phist")
    local box = Create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1}, pg)
    Create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, box)
    local rebuild
    rebuild = function()
        for _, c in ipairs(box:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        local o = 0
        local function nx() o = o + 1 return o end
        K.sec(box, nx(), "ผู้เล่นคนโปรด (" .. #G.favorites .. ")")
        for _, uid in ipairs(G.favorites) do
            local h = G.history[tostring(uid)]
            local p = Players:GetPlayerByUserId(uid)
            K.item(box, nx(), h and tostring(h.d) or ("ID " .. uid), p and "อยู่ในเซิร์ฟเวอร์" or "ไม่อยู่ในเซิร์ฟเวอร์", p and "เลือก" or nil, p and function() App.Select(p, true) end or nil, "ลบ", function()
                ToggleFav(uid)
                rebuild()
            end)
        end
        K.sec(box, nx(), "ประวัติการค้นหา")
        for _, q in ipairs(G.searchHistory) do
            K.item(box, nx(), q, nil, "ค้นหา", function()
                App.PL.setQuery(q)
                App.Goto("plist")
            end, "ลบ", function()
                local i = table.find(G.searchHistory, q)
                if i then table.remove(G.searchHistory, i) end
                QueueSave("g")
                rebuild()
            end)
        end
        if #G.searchHistory > 0 then
            K.act(box, nx(), "ล้างประวัติการค้นหา", nil, "ล้าง", function()
                G.searchHistory = {}
                QueueSave("g")
                rebuild()
            end)
        end
        local arr = {}
        for k, v in pairs(G.history) do
            local id = tonumber(k)
            if id and type(v) == "table" then arr[#arr + 1] = {id = id, v = v} end
        end
        table.sort(arr, function(a, b) return (a.v.last or 0) > (b.v.last or 0) end)
        K.sec(box, nx(), "ผู้เล่นที่เคยเจอ (" .. #arr .. ")")
        for i = 1, math.min(#arr, 25) do
            local a = arr[i]
            local p = Players:GetPlayerByUserId(a.id)
            K.item(box, nx(), tostring(a.v.d or "?") .. "  (@" .. tostring(a.v.n or "?") .. ")", "ID " .. a.id .. " | เจอ " .. (a.v.c or 1) .. " ครั้ง | " .. (p and "อยู่ในเซิร์ฟเวอร์" or Ago(a.v.last)), p and "เลือก" or nil, p and function() App.Select(p, true) end or nil)
        end
        K.act(box, nx(), "ล้างประวัติผู้เล่น", "ลบรายชื่อที่เคยเจอทั้งหมด", "ล้าง", function()
            App.Confirm("ล้างประวัติผู้เล่น", "ต้องการลบรายชื่อผู้เล่นที่เคยเจอทั้งหมดใช่ไหม?", function()
                G.history = {}
                for _, p in ipairs(Players:GetPlayers()) do RecordSeen(p) end
                QueueSave("g")
                rebuild()
            end)
        end)
    end
    App.Shown.phist = rebuild
    rebuild()
end--==================================================
-- หน้า: ล็อกเป้าหมาย
--==================================================

do
    local pg = K.page("lock")
    K.sec(pg, 1, "เป้าหมายปัจจุบัน")
    K.prof(pg, 2, function() return Target.player end, function() return Target.locked and "ล็อกอยู่" or "ยังไม่ล็อก" end)
    K.grid(pg, 3, {
        {"ล็อกใกล้ที่สุด", function()
            local p = Target.Nearest(false)
            if p then Target.Lock(p) else Notify("ไม่พบเป้าหมาย", "ไม่มีผู้เล่นอื่นที่มีตัวละคร", "warn", "target") end
        end},
        {"ปลดล็อก", function() Target.Unlock() end},
        {"คนก่อนหน้า", function() Target.Step(-1) end},
        {"คนถัดไป", function() Target.Step(1) end},
    })
    local n = K.build(pg, {
        {"sec", "เปลี่ยนเป้าหมายอัตโนมัติ"},
        {"tog", "เปลี่ยนอัตโนมัติ", "ข้ามคนที่ออกหรือไม่มีตัวละคร", K.bind(TS, "auto")},
        {"seg", "วิธีเลือกคนต่อไป", {{"ถัดไป", "คนถัดไป"}, {"ใกล้ที่สุด", "ใกล้ที่สุด"}}, K.bind(TS, "mode")},
        {"sli", "ช่วงเวลาเปลี่ยนเป้าหมาย", 2, 30, 1, K.fmt.sec, nil, K.bind(TS, "interval")},
        {"sec", "เลือกด้วยชื่อ / Display Name / User ID"},
    }, 3)
    local q = ""
    n = n + 1
    K.inp(pg, n, "พิมพ์ชื่อหรือ ID", function(t) q = t end, function(t) App.AddSearch(t) end)
    n = K.build(pg, {
        {"act", "ล็อกตามที่พิมพ์", "เลือกผู้เล่นที่ชื่อใกล้เคียงที่สุด", "ล็อก", function()
            local p = FindPlayer(q)
            if p and p ~= Player then
                App.AddSearch(q)
                Target.Lock(p)
            else
                Notify("ไม่พบผู้เล่น", "ลองพิมพ์ชื่อให้ใกล้เคียงกว่านี้", "warn", "target")
            end
        end},
        {"sec", "เลือกจากรายชื่อ"},
    }, n)
    K.picker(pg, n + 1, {onPick = function(p) Target.Lock(p) end})
end

--==================================================
-- หน้า: ติดตามผู้เล่น (Spectate)
--==================================================

do
    local pg = K.page("spec")
    K.sec(pg, 1, "กำลังติดตาม")
    K.prof(pg, 2, function() return Cam.subject end, function() return "ติดตามกล้อง" end)
    K.build(pg, {
        {"grid", {
            {"ติดตามเป้าหมายที่ล็อก", function()
                if Valid(Target.player) then Cam.Spectate(Target.player) else Notify("ยังไม่ได้ล็อกเป้าหมาย", "ไปที่แท็บ ล็อกเป้า ก่อน", "warn", "target") end
            end},
            {"ติดตามคนใกล้ที่สุด", function()
                local p = Target.Nearest(false)
                if p then Cam.Spectate(p) else Notify("ไม่พบผู้เล่น", "ไม่มีผู้เล่นอื่นที่มีตัวละคร", "warn", "target") end
            end},
            {"คนก่อนหน้า", function() Cam.Step(-1) end},
            {"คนถัดไป", function() Cam.Step(1) end},
            {"หยุดติดตาม / กลับมุมมองตัวเอง", function()
                if Cam.subject then Cam.Stop("กลับมุมมองตัวเองแล้ว") else Notify("ไม่ได้ติดตามใคร", "ยังไม่ได้เปิดโหมดติดตาม", "info", "target") end
            end},
            {"รีเซ็ตกล้อง", function() Cam.Reset() App.SyncAll() end},
        }},
        {"sec", "กล้องติดตามแบบลื่นไหล"},
        {"tog", "กล้องลื่นไหล", "กล้องหมุนรอบเป้าหมายอย่างนุ่มนวล", K.bind(CS, "smoothMode", function()
            local p = Cam.subject
            if p then Cam.Spectate(p) end
        end)},
        {"sli", "ความลื่นไหล", 0, 0.95, 0.05, K.fmt.pct, nil, K.bind(CS, "smooth")},
        {"sli", "ระยะกล้อง", 4, 40, 1, K.fmt.stud, nil, K.bind(CS, "dist")},
        {"sli", "ความสูงกล้อง", 0, 10, 0.5, K.fmt.num, nil, K.bind(CS, "height")},
        {"sli", "มุมก้ม", 0, 60, 1, K.fmt.deg, nil, K.bind(CS, "pitch")},
        {"sli", "หมุนกล้องรอบเป้าหมาย", -180, 180, 5, K.fmt.deg, nil, function() return Cam.yaw end, function(v) Cam.yaw = v end},
    }, 2)
end

--==================================================
-- หน้า: ตั้งค่ากล้อง
--==================================================

do
    local pg = K.page("cam")
    local function apply() Cam.Apply() end
    local function off(v) if not v then Cam.RestoreSome() end end
    K.build(pg, {
        {"sec", "มุมมองกล้อง"},
        {"tog", "ปรับ FOV", "เปิดเพื่อล็อกค่า FOV", K.bind(CS, "fovOn", off)},
        {"sli", "ค่า FOV", 30, 120, 1, K.fmt.deg, nil, K.bind(CS, "fov", apply)},
        {"tog", "ล็อกระยะซูม", "กำหนดระยะกล้องคงที่", K.bind(CS, "zoomLock", off)},
        {"sli", "ระยะซูม", 1, 60, 1, K.fmt.stud, nil, K.bind(CS, "zoom", apply)},
        {"tog", "มุมมองบุคคลที่สาม", "บังคับโหมดกล้องแบบคลาสสิก", K.bind(CS, "third", function(v) if v then Cam.Apply() else Cam.RestoreSome() end end)},
        {"tog", "ปรับความไวกล้อง", "ใช้ได้เมื่ออุปกรณ์รองรับ", K.bind(CS, "sensOn", off)},
        {"sli", "ความไวกล้อง", 0.2, 3, 0.1, K.fmt.x, nil, K.bind(CS, "sens", apply)},
        {"sli", "ความลื่นไหลกล้องติดตาม", 0, 0.95, 0.05, K.fmt.pct, nil, K.bind(CS, "smooth")},
        {"act", "รีเซ็ตกล้อง", "คืนค่ากล้องเริ่มต้นทั้งหมด", "รีเซ็ต", function() Cam.Reset() App.SyncAll() end},
    })
end

--==================================================
-- หน้า: แสดงตำแหน่ง (ESP)
--==================================================

do
    local pg = K.page("esp")
    local function r() ESP.Refresh() end
    K.build(pg, {
        {"txt", "ใช้เฉพาะในเกมของคุณเองหรือเกมที่ได้รับอนุญาตให้ทดสอบเท่านั้น ระบบนี้แสดงข้อมูลผู้เล่นบนหน้าจอ ไม่ได้ควบคุมหรือเล็งผู้เล่น", C.Amber},
        {"tog", "เปิดแสดงตำแหน่ง (ESP)", "แสดงข้อมูลเหนือหัวผู้เล่น", K.bind(ES, "on", r)},
        {"sec", "ข้อมูลที่แสดง"},
        {"tog", "ชื่อผู้เล่น", nil, K.bind(ES, "name", r)},
        {"tog", "รูปโปรไฟล์", nil, K.bind(ES, "avatar", r)},
        {"tog", "ชื่อบัญชี", nil, K.bind(ES, "user", r)},
        {"tog", "ระยะห่าง", nil, K.bind(ES, "dist", r)},
        {"tog", "พลังชีวิต", nil, K.bind(ES, "health", r)},
        {"tog", "ทีม", nil, K.bind(ES, "team", r)},
        {"sec", "กรอบและสี"},
        {"tog", "กรอบตัวละคร", nil, K.bind(ES, "box", r)},
        {"tog", "ไฮไลต์ (Highlight)", nil, K.bind(ES, "hl", r)},
        {"tog", "โครงร่างตัวละคร", nil, K.bind(ES, "outline", r)},
        {"tog", "ใช้สีของทีม", "ถ้าเกมไม่มีทีมจะใช้สีที่เลือก", K.bind(ES, "teamColor", r)},
        {"seg", "สีกรอบ", {{1, "แดง"}, {2, "ขาว"}, {3, "เขียว"}, {4, "ฟ้า"}, {5, "เหลือง"}, {6, "ม่วง"}}, K.bind(ES, "color", r)},
        {"sec", "การแสดงผล"},
        {"sli", "ขนาดข้อความ", 8, 20, 1, K.fmt.num, nil, K.bind(ES, "textSize")},
        {"sli", "ระยะการแสดงผล", 100, 5000, 50, K.fmt.stud, nil, K.bind(ES, "range")},
        {"tog", "โหมดประหยัดประสิทธิภาพ", "ปิดรูปโปรไฟล์เพื่อลดภาระ", K.bind(ES, "eco", r)},
        {"act", "ปิดการแสดงผลทั้งหมด", "ลบ ESP ออกจากหน้าจอ", "ปิดทั้งหมด", function()
            ES.on = false
            ESP.Refresh()
            App.SyncAll()
            QueueSave("s")
            Notify("แสดงตำแหน่ง", "ปิดการแสดงผลทั้งหมดแล้ว", "info", "system")
        end},
    })
--==================================================
-- หน้า: การเคลื่อนไหว
--==================================================

do
    local pg = K.page("move")
    local _, st = K.txt(pg, 1, "")
    K.live(pg, function()
        local h = GetHum(Player)
        st.Text = h and ("ความเร็วตอนนี้: " .. Fmt1(h.WalkSpeed) .. "\nJumpPower: " .. Fmt1(h.JumpPower) .. "   |   JumpHeight: " .. Fmt1(h.JumpHeight) .. "\nสถานะ: " .. Move.status) or "ยังไม่มีตัวละคร"
    end)
    local function verify() Move.Verify() end
    K.build(pg, {
        {"txt", "ทำงานเฉพาะในเกมที่อนุญาตให้ฝั่งผู้เล่นควบคุมค่าเหล่านี้ บางเกมจะรีเซ็ตค่ากลับเอง", C.Gray},
        {"sec", "ความเร็วเดิน"},
        {"tog", "ปรับความเร็วเดิน", "ล็อกความเร็วตามค่าที่ตั้ง", K.bind(MS, "speedOn", function(v)
            if v then
                Move.Apply()
                Move.Verify()
            else
                Move.Restore("speed")
                Move.status = "ยังไม่ได้เปิดใช้"
            end
        end)},
        {"sli", "ความเร็วเดิน", 4, 200, 1, K.fmt.num, verify, K.bind(MS, "walk")},
        {"seg", "ความเร็วสำเร็จรูป", {{16, "ปกติ"}, {32, "เร็ว"}, {60, "เร็วมาก"}, {100, "สูงสุด"}}, function() return MS.walk end, function(v)
            MS.walk = v
            MS.speedOn = true
            Move.Apply()
            Move.Verify()
            QueueSave("s")
            App.SyncAll()
        end},
        {"tog", "วิ่งเร็ว", "สลับไปใช้ความเร็ววิ่ง", K.bind(MS, "sprintOn", function(v)
            if v then MS.speedOn = true end
            Move.Apply()
            Move.Verify()
            App.SyncAll()
        end)},
        {"sli", "ความเร็ววิ่ง", 16, 300, 1, K.fmt.num, verify, K.bind(MS, "sprint")},
        {"sec", "การกระโดด"},
        {"tog", "ปรับการกระโดด", "ล็อกค่ากระโดดตามที่ตั้ง", K.bind(MS, "jumpOn", function(v)
            if v then
                Move.Apply()
                Move.Verify()
            else
                Move.Restore("jump")
            end
        end)},
        {"seg", "ชนิดค่ากระโดด", {{"power", "JumpPower"}, {"height", "JumpHeight"}}, K.bind(MS, "jumpMode", verify)},
        {"sli", "ค่า JumpPower", 0, 300, 1, K.fmt.num, verify, K.bind(MS, "jp")},
        {"sli", "ค่า JumpHeight", 0, 100, 0.5, K.fmt.num, verify, K.bind(MS, "jh")},
        {"act", "คืนค่าเริ่มต้น", "คืนความเร็วและการกระโดด", "คืนค่า", function() Move.ResetAll() App.SyncAll() end},
    }, 1)
end

--==================================================
-- หน้า: วาร์ปตำแหน่ง
--==================================================

do
    local pg = K.page("warp")
    local _, pos = K.txt(pg, 1, "")
    K.live(pg, function()
        local c = Warp.Cur()
        local p = c and c.Position
        pos.Text = p and string.format("พิกัดปัจจุบัน:  X %.1f   Y %.1f   Z %.1f", p.X, p.Y, p.Z) or "ยังไม่มีตัวละคร"
    end)
    local nm = ""
    local n = K.build(pg, {{"sec", "บันทึกตำแหน่ง"}}, 1)
    n = n + 1
    K.inp(pg, n, "ตั้งชื่อจุดบันทึก (ไม่บังคับ)", function(t) nm = t end)
    n = K.build(pg, {
        {"act", "บันทึกตำแหน่งปัจจุบัน", "เก็บได้สูงสุด 30 จุด", "บันทึก", function() Warp.Save(nm) end},
        {"grid", {
            {"วาร์ปไปจุดเกิด", function()
                local cf = Warp.SpawnCF()
                if cf then Warp.Go(cf, "จุดเกิด") else Notify("ไม่พบจุดเกิด", "เกมนี้ไม่มี SpawnLocation", "warn", "system") end
            end},
            {"ย้อนตำแหน่งก่อนหน้า", function()
                local h = Warp.history[1]
                if h then Warp.Go(h.cf, h.label) else Notify("ยังไม่มีประวัติ", "ยังไม่เคยวาร์ป", "info", "system") end
            end},
            {"รีเซ็ตไปจุดเริ่มต้น", function()
                if Warp.start then Warp.Go(Warp.start, "จุดเริ่มต้น") else Notify("ไม่มีจุดเริ่มต้น", "ยังไม่มีตัวละคร", "warn", "system") end
            end},
            {"สแกนหา Checkpoint", function()
                Notify("กำลังสแกน", "กำลังค้นหา Checkpoint ในแมพ", "info", "system")
                Warp.Scan()
            end},
        }},
        {"tog", "ยืนยันก่อนวาร์ป", "ถามทุกครั้งก่อนย้ายตำแหน่ง", K.bind(G, "confirmWarp", nil, "g")},
    }, n)
    local box = Create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = n + 1}, pg)
    Create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, box)
    local function rebuild()
        for _, c in ipairs(box:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        local o = 0
        local function nx() o = o + 1 return o end
        K.sec(box, nx(), "จุดที่บันทึกไว้ (" .. #GS.waypoints .. ")")
        for i, w in ipairs(GS.waypoints) do
            K.item(box, nx(), w.n, "บันทึก " .. Ago(w.t), "ไป", function() Warp.Go(Warp.WaypointCF(w), w.n) end, "ลบ", function() Warp.Delete(i) end)
        end
        K.sec(box, nx(), "Checkpoint ที่พบ (" .. #Warp.found .. ")")
        for i, f in ipairs(Warp.found) do
            if i > 15 then break end
            K.item(box, nx(), f.name, "X " .. math.floor(f.pos.X) .. "  Z " .. math.floor(f.pos.Z), "ไป", function() Warp.Go(CFrame.new(f.pos + Vector3.new(0, 4, 0)), f.name) end)
        end
        K.sec(box, nx(), "ประวัติตำแหน่ง")
        for i, h in ipairs(Warp.history) do
            if i > 8 then break end
            K.item(box, nx(), h.label, Ago(h.t), "ไป", function() Warp.Go(h.cf, h.label) end)
        end
    end
    Warp.evt.Connect(rebuild)
    App.Shown.warp = rebuild
    rebuild()
end

--==================================================
-- หน้า: ตรวจสอบตัวละคร
--==================================================

do
    local pg = K.page("inspect")
    local src = "me"
    local STATE = {
        Running = "วิ่ง/เดิน", RunningNoPhysics = "วิ่ง/เดิน", Jumping = "กระโดด", Freefall = "ตกอยู่กลางอากาศ", Landed = "ลงพื้น",
        Climbing = "ปีน", Swimming = "ว่ายน้ำ", Seated = "นั่ง", Dead = "ตาย", GettingUp = "ลุกขึ้น", FallingDown = "ล้ม",
        Ragdoll = "ล้มกลิ้ง", Flying = "บิน", PlatformStanding = "ยืนบนแพลตฟอร์ม", Physics = "ฟิสิกส์", None = "ไม่มี", StrafingNoPhysics = "เคลื่อนที่",
    }
    local function subject()
        if src == "me" then return Player end
        if src == "target" then return Target.player end
        return App.Sel
    end
    K.build(pg, {{"seg", "ตรวจสอบ", {{"me", "ตัวเอง"}, {"target", "เป้าหมาย"}, {"sel", "ผู้เล่นที่เลือก"}}, function() return src end, function(v) src = v end}}, 0)
    K.prof(pg, 2, subject, function(p) return p == Player and "ตัวละครของฉัน" or "กำลังตรวจสอบ" end)
    local _, info = K.txt(pg, 3, "")
    local function upd()
        local p = subject()
        if not p then
            info.Text = "ยังไม่ได้เลือกผู้เล่น"
            return
        end
        local h, r = GetHum(p), GetRoot(p)
        if not h or not r then
            info.Text = "ผู้เล่นนี้ยังไม่มีตัวละคร"
            return
        end
        local pos, vel = r.Position, r.AssemblyLinearVelocity
        local st = h:GetState().Name
        info.Text = table.concat({
            "ประเภทตัวละคร: " .. ((h.RigType == Enum.HumanoidRigType.R15) and "R15" or "R6"),
            "สถานะ Humanoid: " .. (STATE[st] or st),
            "พลังชีวิต: " .. math.floor(h.Health + 0.5) .. " / " .. math.floor(h.MaxHealth + 0.5),
            "ความเร็วเดิน (ค่าตั้ง): " .. Fmt1(h.WalkSpeed),
            "ความเร็วจริง: " .. Fmt1(Vector3.new(vel.X, 0, vel.Z).Magnitude) .. " studs/วินาที",
            string.format("ตำแหน่ง: X %.1f  Y %.1f  Z %.1f", pos.X, pos.Y, pos.Z),
            "ทีม: " .. TeamOf(p),
            "ระยะห่างจากฉัน: " .. FmtDist(Dist(p)),
        }, "\n")
    end
    K.act(pg, 4, "รีเฟรชข้อมูล", "อัปเดตทันที", "รีเฟรช", upd)
    K.live(pg, upd)
    App.Shown.inspect = function()
        if App.InspectSel then
            src = "sel"
            App.InspectSel = false
            App.SyncAll()
        end
        upd()
    end
end

--==================================================
-- หน้า: ประสิทธิภาพ
--==================================================

do
    local pg = K.page("perf")
    local tiles = {}
    local row = Create("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = 1}, pg)
    Create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, row)
    for i, nm in ipairs({"FPS", "PING", "หน่วยความจำ"}) do
        local f = Create("Frame", {Size = UDim2.new(1 / 3, -4, 1, 0), BackgroundColor3 = C.Surface, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = i}, row)
        Round(f, 10)
        Stroke(f, "Border", 1, 0.4)
        Label(f, {Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 11), Text = nm, TextSize = 8, TextColor3 = C.Gray, Font = HEAD, TextXAlignment = Enum.TextXAlignment.Center})
        tiles[i] = Label(f, {Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 24), Font = HEAD, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center})
    end

    local function graph(order, title)
        local f = K.card(pg, order, 62)
        Label(f, {Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 12), Text = title, TextSize = 9, TextColor3 = C.Gray, Font = HEAD})
        local holder = Create("Frame", {Position = UDim2.fromOffset(12, 20), Size = UDim2.new(1, -24, 0, 36), BackgroundTransparency = 1}, f)
        Create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, holder)
        local bars = {}
        for i = 1, 30 do
            local slot = Create("Frame", {Size = UDim2.new(1 / 30, -2, 1, 0), BackgroundTransparency = 1, LayoutOrder = i}, holder)
            local fl = Create("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.05), BackgroundColor3 = C.Green, BorderSizePixel = 0}, slot)
            Round(fl, 2)
            bars[i] = fl
        end
        return bars
    end
    local fpsBars = graph(2, "กราฟ FPS ย้อนหลัง 30 วินาที")
    local pingBars = graph(3, "กราฟ Ping ย้อนหลัง 30 วินาที")

    local function draw(bars, hist, maxV, colorFn)
        local off = 30 - #hist
        for i = 1, 30 do
            local v, b = hist[i - off], bars[i]
            if v then
                b.Visible = true
                b.Size = UDim2.fromScale(1, math.clamp(v / maxV, 0.05, 1))
                b.BackgroundColor3 = colorFn(v)
            else
                b.Visible = false
            end
        end
    end

    local _, dev = K.txt(pg, 4, "")
    Perf.evt.Connect(function()
        if not K.shown(pg) then return end
        local f = math.floor(Perf.fps + 0.5)
        tiles[1].Text = tostring(f)
        tiles[1].TextColor3 = (f >= 55 and C.Green) or (f >= 30 and C.Amber) or C.Red
        tiles[2].Text = Perf.ping and (math.floor(Perf.ping + 0.5) .. " ms") or "N/A"
        tiles[2].TextColor3 = (not Perf.ping and C.Gray) or (Perf.ping <= 90 and C.Green) or (Perf.ping <= 180 and C.Amber) or C.Red
        tiles[3].Text = Perf.mem and (math.floor(Perf.mem) .. " MB") or "N/A"
        draw(fpsBars, Perf.fpsHist, 90, function(v) return (v >= 55 and C.Green) or (v >= 30 and C.Amber) or C.Red end)
        draw(pingBars, Perf.pingHist, 300, function(v) return (v <= 90 and C.Green) or (v <= 180 and C.Amber) or C.Red end)
        local vp = ScreenSize()
        local q = "ไม่ทราบ"
        pcall(function() q = tostring(settings().Rendering.QualityLevel.Value) end)
        dev.Text = "ความละเอียดหน้าจอ: " .. math.floor(vp.X) .. " x " .. math.floor(vp.Y) .. "  (" .. ((vp.X < vp.Y) and "แนวตั้ง" or "แนวนอน") .. ")"
            .. "\nอุปกรณ์รับข้อมูล: " .. (UIS.TouchEnabled and "หน้าจอสัมผัส " or "") .. (UIS.KeyboardEnabled and "คีย์บอร์ด " or "") .. (UIS.GamepadEnabled and "จอยเกม" or "")
            .. "\nคุณภาพกราฟิกตอนนี้: " .. q
    end)

    K.build(pg, {
        {"sec", "แสดงบนหน้าจอและแจ้งเตือน"},
        {"tog", "แสดง FPS บนจอ", nil, K.bind(G, "showFps", function() App.RefreshOverlay() end, "g")},
        {"tog", "แสดง Ping บนจอ", nil, K.bind(G, "showPing", function() App.RefreshOverlay() end, "g")},
        {"tog", "แจ้งเตือนเมื่อ FPS ต่ำ", nil, K.bind(G.notif, "fps", nil, "g")},
        {"sli", "เกณฑ์ FPS ต่ำ", 10, 60, 1, K.fmt.num, nil, K.bind(PS, "lowFps")},
        {"sec", "ปรับประสิทธิภาพ (เฉพาะเมื่อเกมอนุญาต)"},
        {"tog", "โหมดประหยัดประสิทธิภาพ", "ลดกราฟิกและความถี่การอัปเดต", K.bind(PS, "eco", function(v) Perf.SetEco(v) App.SyncAll() end)},
        {"seg", "ระดับกราฟิก", {{0, "ค่าเดิม"}, {1, "ต่ำสุด"}, {3, "ต่ำ"}, {6, "กลาง"}}, function() return PS.quality end, function(v) Perf.SetQuality(v) QueueSave("s") end},
    }, 4)
end--==================================================
-- ตัวช่วยโปรไฟล์ / การตั้งค่า
--==================================================

local function applyInto(dst, src)
    for k in pairs(dst) do
        if src[k] == nil then dst[k] = nil end
    end
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            applyInto(dst[k], v)
        else
            dst[k] = v
        end
    end
end

local function afterProfile()
    ESP.Refresh()
    Cam.Apply()
    Cam.RestoreSome()
    Move.Apply()
    Perf.SetEco(PS.eco)
    App.SyncAll()
    Warp.evt.Fire()
end

function App.LoadProfile()
    if not hasFS then
        Notify("โหลดไม่ได้", "ตัวรันสคริปต์ไม่รองรับการอ่านไฟล์", "warn", "system")
        return
    end
    applyInto(GS, Merge(DEFAULT_GS, ReadJson(GAME_FILE)))
    afterProfile()
    Notify("โหลดโปรไฟล์เกม", "โหลดค่าของเกมนี้แล้ว", "success", "system")
end

function App.ResetProfile()
    applyInto(GS, Merge(DEFAULT_GS, nil))
    Cam.Reset(true)
    Move.Restore()
    afterProfile()
    QueueSave("s")
    Notify("รีเซ็ตโปรไฟล์เกม", "คืนค่าเริ่มต้นของเกมนี้แล้ว", "success", "system")
end

function App.ReapplyG()
    ApplyTheme(G.theme, true)
    App.UpdateScale()
    App.SetOpacity(G.opacity)
    App.ApplyTextScale()
    App.ApplyMenuPos()
    App.RefreshOverlay()
    App.SyncAll()
end

--==================================================
-- หน้า: โปรไฟล์เกม / ความเข้ากันได้
--==================================================

do
    local pg = K.page("game")
    local LV = {[2] = {"รองรับ", C.Green}, [1] = {"รองรับบางส่วน", C.Amber}, [0] = {"ไม่รองรับ", C.Red}}
    local function row(level, name, note)
        local l = LV[level]
        return string.format('<font color="#%s">[%s]</font> %s - %s', l[2]:ToHex(), l[1], name, note)
    end
    local function compat()
        local clip = (setclipboard or toclipboard or (syn and syn.write_clipboard)) and true or false
        local okEsp = pcall(function()
            Instance.new("Highlight"):Destroy()
            Instance.new("BillboardGui"):Destroy()
        end)
        local okGfx = pcall(function() return settings().Rendering.QualityLevel end)
        local hum, root = GetHum(Player), GetRoot(Player)
        local bad = tostring(Move.status):find("รีเซ็ต", 1, true)
        return table.concat({
            row(hasFS and 2 or 0, "บันทึกการตั้งค่า", hasFS and "บันทึกไฟล์ได้" or "ไม่มี writefile"),
            row(clip and 2 or 1, "คัดลอกข้อความ", clip and "ใช้งานได้" or "ไม่มี setclipboard"),
            row(okEsp and 2 or 1, "แสดงตำแหน่ง (ESP)", okEsp and "สร้างองค์ประกอบได้" or "สร้าง Highlight หรือ Billboard ไม่ได้"),
            row(hum and (bad and 1 or 2) or 0, "การเคลื่อนไหว", hum and (bad and "เกมรีเซ็ตค่ากลับ" or "ปรับค่าได้") or "ไม่มี Humanoid"),
            row(root and 2 or 0, "วาร์ปตำแหน่ง", root and "พร้อมใช้งาน" or "ยังไม่มีตัวละคร"),
            row(workspace.CurrentCamera and 2 or 0, "กล้องและติดตามผู้เล่น", "พร้อมใช้งาน"),
            row(Perf.ping and 2 or 1, "ตรวจสอบประสิทธิภาพ", Perf.ping and "อ่าน FPS และ Ping ได้" or "อ่าน Ping ไม่ได้"),
            row(okGfx and 2 or 1, "ปรับกราฟิก", okGfx and "อ่านค่าได้ (เกมอาจไม่ให้เปลี่ยน)" or "ไม่รองรับ"),
        }, "\n")
    end
    local function sysInfo()
        local h = GetHum(Player)
        return table.concat({
            "ชื่อเกม: " .. GameInfo.Name, "Game ID: " .. game.GameId, "Place ID: " .. game.PlaceId,
            "Job ID: " .. (game.JobId ~= "" and (game.JobId:sub(1, 13) .. "...") or "ไม่มี"),
            "ผู้เล่นในเซิร์ฟเวอร์: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers,
            "ตัวละคร: " .. (h and (RigName() .. " / มี Humanoid") or "ยังไม่มีตัวละคร"),
            "ระบบทีม: " .. (HasTeams() and (#Teams:GetTeams() .. " ทีม") or "ไม่มีระบบทีม"),
            "ระบบ Health: " .. ((h and h.MaxHealth > 0) and ("มี (สูงสุด " .. math.floor(h.MaxHealth) .. ")") or "ไม่พบ"),
        }, "\n")
    end
    K.sec(pg, 1, "ข้อมูลเกม")
    local _, a = K.txt(pg, 2, "")
    K.sec(pg, 3, "ความเข้ากันได้ของระบบ")
    local _, b = K.txt(pg, 4, "")
    b.RichText = true
    local function upd()
        a.Text = sysInfo()
        b.Text = compat()
    end
    K.live(pg, upd, 1)
    App.Shown.game = upd
    App.OnGameName = upd
    K.build(pg, {
        {"sec", "โปรไฟล์ของเกมนี้ (แยกตาม Place ID)"},
        {"tog", "โหลดโปรไฟล์อัตโนมัติ", "ใช้ค่าที่บันทึกไว้ตอนเปิดสคริปต์", K.bind(G, "autoLoad", nil, "g")},
        {"act", "บันทึกโปรไฟล์เกม", "เก็บค่าของเกมนี้ลงไฟล์", "บันทึก", function()
            if WriteJson(GAME_FILE, GS) then Notify("บันทึกโปรไฟล์เกม", "บันทึกค่าของเกมนี้แล้ว", "success", "system") else Notify("บันทึกไม่ได้", "ตัวรันสคริปต์ไม่รองรับการเขียนไฟล์", "warn", "system") end
        end},
        {"act", "โหลดโปรไฟล์เกม", "อ่านค่าที่บันทึกไว้", "โหลด", function() App.LoadProfile() end},
        {"act", "รีเซ็ตโปรไฟล์เกมนี้", "คืนค่าเริ่มต้นเฉพาะเกมนี้", "รีเซ็ต", function()
            App.Confirm("รีเซ็ตโปรไฟล์เกม", "ต้องการคืนค่าเริ่มต้นของเกมนี้ใช่ไหม?", function() App.ResetProfile() end)
        end},
        {"act", "คัดลอก Place ID", nil, "คัดลอก", function() CopyText(tostring(game.PlaceId), "Place ID") end},
        {"act", "คัดลอก Job ID", "ใช้อ้างอิงเซิร์ฟเวอร์นี้", "คัดลอก", function() CopyText(game.JobId ~= "" and game.JobId or "ไม่มี", "Job ID") end},
        {"act", "เข้าเซิร์ฟเวอร์ใหม่ (Rejoin)", "เชื่อมต่อแมพนี้อีกครั้ง", "เข้าใหม่", function()
            Notify("เข้าเซิร์ฟเวอร์ใหม่", "กำลังเชื่อมต่อ...", "info", "system")
            if not pcall(function() TeleportService:Teleport(game.PlaceId, Player) end) then Notify("เข้าใหม่ไม่ได้", "การเทเลพอร์ตล้มเหลว", "error", "system") end
        end},
    }, 4)
end

--==================================================
-- หน้า: แจ้งเตือน (ประวัติ)
--==================================================

do
    local pg = K.page("notif")
    local n = K.build(pg, {
        {"sec", "เลือกรับการแจ้งเตือน"},
        {"tog", "ผู้เล่นเข้าเกม", nil, K.bind(G.notif, "join", nil, "g")},
        {"tog", "ผู้เล่นออกเกม", nil, K.bind(G.notif, "leave", nil, "g")},
        {"tog", "ล็อก/เปลี่ยน/เป้าหมายหาย", nil, K.bind(G.notif, "target", nil, "g")},
        {"tog", "ระบบและการตั้งค่า", nil, K.bind(G.notif, "system", nil, "g")},
        {"tog", "FPS ต่ำ", nil, K.bind(G.notif, "fps", nil, "g")},
        {"act", "ล้างการแจ้งเตือนทั้งหมด", "ลบประวัติที่เก็บไว้", "ล้าง", function()
            table.clear(NotifHistory)
            if App.OnNotifHistory then App.OnNotifHistory() end
        end},
        {"sec", "ประวัติการแจ้งเตือน"},
    }, 0)
    local box = Create("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = n + 1}, pg)
    Create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, box)
    local dirty = true
    local function rebuild()
        dirty = false
        for _, c in ipairs(box:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        if #NotifHistory == 0 then
            Label(box, {Size = UDim2.new(1, 0, 0, 30), Text = "ยังไม่มีการแจ้งเตือน", TextSize = 11, TextColor3 = C.Gray, TextXAlignment = Enum.TextXAlignment.Center})
        end
        for i = 1, math.min(#NotifHistory, 25) do
            local h = NotifHistory[i]
            K.item(box, i, h.title, h.msg .. "  |  " .. Ago(h.t))
        end
    end
    App.OnNotifHistory = function() dirty = true end
    Every(0.5, function()
        if dirty and K.shown(box) then rebuild() end
    end, "notif-list")
    App.Shown.notif = rebuild
end

--==================================================
-- หน้า: ดีบัก
--==================================================

do
    local pg = K.page("debug")
    local _, t = K.txt(pg, 1, "")
    local _, lg = K.txt(pg, 2, "")
    lg.Font = Enum.Font.Code
    lg.TextSize = 9
    K.live(pg, function()
        local errs = {}
        for k, v in pairs(ErrCount) do errs[#errs + 1] = k .. "=" .. v end
        local sec = os.clock() - Session.start
        t.Text = string.format("เวลาเซสชัน: %02d:%02d\nผู้เล่นเข้า/ออก: %d/%d\nConnection: %d   |   ตัวจับเวลา: %d\nข้อผิดพลาด: %s",
            math.floor(sec / 60), math.floor(sec) % 60, Session.joined, Session.left, #Connections, #Tickers, (#errs > 0) and table.concat(errs, ", ") or "ไม่มี")
        lg.Text = (#LogBuf == 0) and "ยังไม่มีบันทึกข้อผิดพลาด" or table.concat(LogBuf, "\n", math.max(1, #LogBuf - 24))
    end, 1)
    K.build(pg, {
        {"act", "คัดลอกบันทึกระบบ", "ส่งให้ผู้พัฒนาเมื่อมีปัญหา", "คัดลอก", function() CopyText(#LogBuf > 0 and table.concat(LogBuf, "\n") or "ไม่มีบันทึก", "บันทึกระบบ") end},
        {"act", "ล้างบันทึกระบบ", nil, "ล้าง", function() table.clear(LogBuf) table.clear(ErrCount) end},
        {"act", "ทดสอบแจ้งเตือน", "ส่งการแจ้งเตือนตัวอย่าง", "ทดสอบ", function() Notify("ทดสอบ", "การแจ้งเตือนทำงานปกติ", "success") end},
        {"act", "รีเฟรชรายชื่อผู้เล่น", "อ่านรายชื่อใหม่", "รีเฟรช", function()
            for _, p in ipairs(Players:GetPlayers()) do RecordSeen(p) end
            if App.PL then App.PL.dirty = true end
            Notify("รีเฟรชรายชื่อ", #Players:GetPlayers() .. " คนในเซิร์ฟเวอร์", "info", "system")
        end},
    }, 2)
end

--==================================================
-- หน้า: ตั้งค่าเมนู
--==================================================

do
    local pg = K.page("menu")
    local sw = {}
    local function paint()
        for i, s in ipairs(sw) do Animate(s.st, 0.2, {Transparency = (i == Theme.index) and 0 or 1}) end
    end
    local function setCustom(k, v)
        G.custom[k] = v
        G.theme = 6
        ApplyTheme(6, false)
        if sw[6] then sw[6].btn.BackgroundColor3 = THEMES[6].Main end
        paint()
        QueueSave("g")
    end
    local n = K.build(pg, {
        {"sec", "ขนาดและการแสดงผล"},
        {"sli", "ขนาดเมนู", 0.7, 1.1, 0.05, K.fmt.pct, nil, K.bind(G, "scale", function() App.UpdateScale() end, "g")},
        {"sli", "ความมืดพื้นหลัง", 0.1, 0.75, 0.05, function(v) return math.floor((1 - v) * 100 + 0.5) .. "%" end, nil, K.bind(G, "opacity", function(v) App.SetOpacity(v) end, "g")},
        {"sli", "ขนาดตัวอักษร", 0.85, 1.25, 0.05, K.fmt.pct, function() App.ApplyTextScale() end, K.bind(G, "textScale", nil, "g")},
        {"tog", "แอนิเมชัน", "เอฟเฟกต์เปิดปิดและเลื่อนหน้า", K.bind(G, "anim", nil, "g")},
        {"tog", "เสียงคลิก", nil, K.bind(G, "sound", nil, "g")},
        {"sec", "ตำแหน่ง (เมนูล็อกไว้ ลากไม่ได้ เลือกจากด้านล่าง)"},
        {"seg", "ตำแหน่งเมนู", {{"center", "กลาง"}, {"left", "ซ้าย"}, {"right", "ขวา"}, {"top", "บน"}, {"bottom", "ล่าง"}}, K.bind(G, "menuPos", function() App.ApplyMenuPos() end, "g")},
        {"tog", "ดูดปุ่มลอยติดขอบจอ", "ปุ่มลอยเลื่อนชิดขอบเมื่อปล่อยนิ้ว", K.bind(G, "snapEdge", nil, "g")},
        {"tog", "การ์ดเป้าหมายบนจอ", nil, K.bind(G, "targetHud", nil, "g")},
        {"act", "รีเซ็ตตำแหน่งเมนู", "เมนูกลับกลางจอ และปุ่มลอยกลับที่เดิม", "รีเซ็ต", function()
            G.menuPos = "center"
            App.ApplyMenuPos()
            App.ResetToggle()
            App.SyncAll()
            QueueSave("g")
        end},
        {"sec", "สีธีม"},
    }, 0)
    local card = K.card(pg, n + 1, 54)
    for i, th in ipairs(THEMES) do
        local b = Create("TextButton", {Position = UDim2.fromOffset(12 + (i - 1) * 42, 11), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = th.Main, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, card)
        Round(b, 100)
        sw[i] = {btn = b, st = Stroke(b, C.White, 2, 1)}
        Connect(b.Activated, function()
            G.theme = i
            ApplyTheme(i, true)
            paint()
            QueueSave("g")
            Notify("เปลี่ยนธีม", th.Name, "success", "system")
        end)
    end
    paint()
    table.insert(App.Controls, function()
        sw[6].btn.BackgroundColor3 = THEMES[6].Main
        paint()
    end)
    K.build(pg, {
        {"sli", "สีหลัก (แดง)", 0, 255, 1, K.fmt.num, nil, function() return G.custom.r end, function(v) setCustom("r", v) end},
        {"sli", "สีหลัก (เขียว)", 0, 255, 1, K.fmt.num, nil, function() return G.custom.g end, function(v) setCustom("g", v) end},
        {"sli", "สีหลัก (น้ำเงิน)", 0, 255, 1, K.fmt.num, nil, function() return G.custom.b end, function(v) setCustom("b", v) end},
        {"sec", "จัดการการตั้งค่า"},
        {"act", "บันทึกการตั้งค่า", "เก็บค่าเมนูและค่าเกมลงไฟล์", "บันทึก", function()
            local a, b = WriteJson(GLOBAL_FILE, G), WriteJson(GAME_FILE, GS)
            if a and b then Notify("บันทึกการตั้งค่า", "บันทึกเรียบร้อย", "success", "system") else Notify("บันทึกไม่ได้", "ตัวรันสคริปต์ไม่รองรับการเขียนไฟล์", "warn", "system") end
        end},
        {"act", "โหลดการตั้งค่า", "อ่านค่าที่บันทึกไว้", "โหลด", function()
            if not hasFS then
                Notify("โหลดไม่ได้", "ตัวรันสคริปต์ไม่รองรับการอ่านไฟล์", "warn", "system")
                return
            end
            applyInto(G, Merge(DEFAULT_G, ReadJson(GLOBAL_FILE)))
            THEMES[6] = MakeTheme(G.custom.r, G.custom.g, G.custom.b)
            App.ReapplyG()
            Notify("โหลดการตั้งค่า", "โหลดเรียบร้อย", "success", "system")
        end},
        {"act", "คืนค่าเริ่มต้น", "เฉพาะค่าเมนู (คนโปรดและประวัติไม่หาย)", "คืนค่า", function()
            App.Confirm("คืนค่าเริ่มต้น", "ต้องการคืนค่าการตั้งค่าเมนูทั้งหมดใช่ไหม?", function()
                local d = Merge(DEFAULT_G, nil)
                for _, k in ipairs({"theme", "scale", "opacity", "textScale", "anim", "sound", "menuPos", "snapEdge", "targetHud", "showFps", "showPing", "confirmWarp", "autoLoad"}) do
                    G[k] = d[k]
                end
                applyInto(G.custom, d.custom)
                applyInto(G.notif, d.notif)
                THEMES[6] = MakeTheme(G.custom.r, G.custom.g, G.custom.b)
                App.ReapplyG()
                QueueSave("g")
                Notify("คืนค่าเริ่มต้น", "คืนค่าการตั้งค่าเมนูแล้ว", "success", "system")
            end)
        end},
    }, n + 1)
end

--==================================================
-- หน้า: ชุดการตั้งค่าสำเร็จรูป
--==================================================

do
    local pg = K.page("preset")
    K.txt(pg, 1, "เลือกชุดการตั้งค่าเพื่อปรับหลายอย่างพร้อมกัน เปลี่ยนกลับได้ตลอด", C.Gray)
    for i, pr in ipairs(App.Presets) do
        K.act(pg, i + 1, pr.name, pr.desc, "ใช้ชุดนี้", function() App.ApplyPreset(i) end)
    end
end

--==================================================
-- หน้า: ผู้พัฒนา
--==================================================

do
    local pg = K.page("dev")
    local prof = K.card(pg, 1, 68)
    local holder = Create("Frame", {Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = C.Surface2, BorderSizePixel = 0}, prof)
    Round(holder, 100)
    ThemedGradient(Stroke(holder, C.White, 2, 0), 45, {"Light", "Dark", "Main"})
    local av = Create("ImageLabel", {Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), BackgroundColor3 = C.Black, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop}, holder)
    Round(av, 100)
    Label(prof, {Position = UDim2.fromOffset(70, 11), Size = UDim2.new(1, -104, 0, 20), Text = CONFIG.Creator, Font = HEAD, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd})
    Label(prof, {Position = UDim2.fromOffset(71, 32), Size = UDim2.new(1, -90, 0, 13), Text = "ผู้พัฒนาสคริปต์", Font = HEAD, TextSize = 9, _t = {TextColor3 = "Light"}})
    Label(prof, {Position = UDim2.fromOffset(71, 46), Size = UDim2.new(1, -90, 0, 12), Text = "HYPER X เวอร์ชัน " .. CONFIG.Version, TextSize = 9, TextColor3 = C.Gray})
    local tick = Create("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 12), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Color3.fromRGB(60, 150, 255), BorderSizePixel = 0}, prof)
    Round(tick, 100)
    local ti = IconBuilder(tick, 12)
    ti.bar(5, 2, -2.5, 1.5, 45, 1)
    ti.bar(9, 2, 1.5, 0, -45, 1)
    ti.paint(C.White)
    task.spawn(function()
        local ok, uid = pcall(function() return Players:GetUserIdFromNameAsync(CONFIG.Creator) end)
        if not ok or not uid or App.Destroyed then return end
        for _ = 1, 5 do
            local ok2, url, ready = pcall(function() return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
            if ok2 and url and av.Parent then av.Image = url end
            if ok2 and ready then break end
            task.wait(1)
            if App.Destroyed or not av.Parent then return end
        end
    end)
    K.sec(pg, 2, "ข้อความจากผู้พัฒนา")
    K.txt(pg, 3, "ขอขอบคุณที่ให้ความสนใจและเลือกใช้งาน HYPER X สคริปต์นี้ถูกพัฒนาขึ้นเพื่อมอบประสบการณ์ที่ดียิ่งขึ้นแก่ผู้เล่นทุกคน")
    K.sec(pg, 4, "รายละเอียดการอัปเดต V" .. CONFIG.Version)
    K.txt(pg, 5, "- ศูนย์ควบคุมใช้ได้หลายแมพ ตรวจสอบความเข้ากันได้ของแต่ละระบบ\n- ค้นหาผู้เล่นแบบใกล้เคียง พร้อมรูปโปรไฟล์ คนโปรด และประวัติ\n- ล็อกเป้าหมาย เปลี่ยนเป้าหมายอัตโนมัติ และติดตามผู้เล่น\n- กล้อง แสดงตำแหน่ง เคลื่อนไหว วาร์ป และตรวจสอบตัวละคร\n- กราฟ FPS และ Ping ชุดการตั้งค่าสำเร็จรูป และหน้าต่างดีบัก\n- เมนูล็อกตำแหน่ง ขอบโค้งมนหนา ปุ่มลอยลากแล้วติดนิ้ว")
    K.sec(pg, 6, "ขอบคุณผู้ใช้งาน")
    K.txt(pg, 7, "ขอบคุณทุกคนที่ใช้งานและส่งข้อเสนอแนะ ทุกความเห็นช่วยให้ HYPER X ดีขึ้น")
    K.sec(pg, 8, "แจ้งปัญหาการใช้งาน")
    K.txt(pg, 9, "HYPER X ยังอยู่ในระหว่างการพัฒนา ฟังก์ชันบางส่วนอาจใช้ไม่ได้ในบางเกม หากพบข้อผิดพลาด โปรดแจ้งผ่าน Facebook หรือ Discord ของผู้พัฒนา พร้อมแนบบันทึกระบบจากหน้า ดีบัก")
    K.build(pg, {
        {"act", "คัดลอกลิงก์ Discord", CONFIG.Discord, "คัดลอก", function() CopyText(CONFIG.Discord, "ลิงก์ Discord") end},
        {"act", "ปิดสคริปต์", "คืนค่าทุกอย่างและปิด HYPER X", "ปิดสคริปต์", function()
            App.Confirm("ปิดสคริปต์", "ต้องการปิด HYPER X และคืนค่าทั้งหมดใช่ไหม?", function() _G.HyperXShutdown() end)
        end},
    }, 9)
end

--==================================================
-- การเริ่มต้นระบบ
--==================================================

Main.Visible = false
App.Toggle.Visible = false
ApplyTheme(G.theme, false)
App.RefreshOverlay()

local function Splash()
    local sp = Create("Frame", {Name = "Splash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Black, BorderSizePixel = 0, Active = true, ZIndex = 200}, Gui)
    local bg = Create("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CONFIG.Background, ImageTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 201}, sp)
    Animate(bg, 0.6, {ImageTransparency = 0.6})
    local logo = Create("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -40), Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Image = CONFIG.Logo, ScaleType = Enum.ScaleType.Fit, ZIndex = 202}, sp)
    Animate(logo, 0.5, {Size = UDim2.fromOffset(84, 84)}, Enum.EasingStyle.Back)
    task.wait(0.45)
    Label(sp, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 28), Size = UDim2.fromOffset(300, 30), Text = CONFIG.Name, Font = HEAD, TextSize = 28, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 202, _ns = true})
    Label(sp, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 52), Size = UDim2.fromOffset(300, 14), Text = "กำลังโหลด...", TextSize = 11, TextColor3 = Theme.current.Light, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 202, _ns = true})
    local back = Create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 76), Size = UDim2.fromOffset(180, 3), BackgroundColor3 = C.Surface2, BorderSizePixel = 0, ZIndex = 202}, sp)
    Round(back, 3)
    local fill = Create("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.current.Light, BorderSizePixel = 0, ZIndex = 203}, back)
    Round(fill, 3)
    Animate(fill, 0.9, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
    task.wait(1.05)
    for _, d in ipairs(sp:GetDescendants()) do
        if d:IsA("TextLabel") then Animate(d, 0.4, {TextTransparency = 1})
        elseif d:IsA("ImageLabel") then Animate(d, 0.4, {ImageTransparency = 1})
        elseif d:IsA("Frame") then Animate(d, 0.4, {BackgroundTransparency = 1}) end
    end
    Animate(sp, 0.45, {BackgroundTransparency = 1})
    task.wait(0.5)
    sp:Destroy()
end

task.spawn(function()
    local ok, err = pcall(Splash)
    if not ok then Log("ERR", "splash: " .. tostring(err)) end
    local s = Gui:FindFirstChild("Splash")
    if s then s:Destroy() end
    if App.Destroyed then return end
    App.Toggle.Visible = true
    task.spawn(App.SetMenu, true)
    Notify("ยินดีต้อนรับ", "สวัสดี " .. Player.DisplayName .. "  |  HYPER X V" .. CONFIG.Version, "success", "system")
end)

print("===================================")
print(" HYPER X UNIVERSAL ULTIMATE V" .. CONFIG.Version)
print(" ผู้พัฒนา: " .. CONFIG.Creator)
print(" บันทึกไฟล์: " .. (hasFS and "ใช้งานได้" or "ไม่รองรับ"))
print("===================================")
