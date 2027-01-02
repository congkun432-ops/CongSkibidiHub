-- CyberVibe_Nero: module NERO (pill pet + Nero 3D)
-- Cập nhật chính:
return function(Assistant, Deps)
local Settings = Deps.Settings
local New = Deps.New
local Corner = Deps.Corner
local Stroke = Deps.Stroke
local WHITE = Deps.WHITE
local Tween = Deps.Tween
local UserInputService = Deps.UserInputService
local SaveSettings = Deps.SaveSettings
local Library = Deps.Library
local Wardrobe = {
    list = { "santa", "glasses", "shades", "party", "crown", "scarf" },
    lines = {
        santa = { "Ho ho ho! Mũ Noel nè~", "Ho ho ho! Santa hat~" },
        glasses = { "Đeo kính vào trông tri thức chưa?", "Do I look smart?" },
        shades = { "Ngầu chưa nè 😎", "Too cool 😎" },
        party = { "Tiệc thôi!!", "Party time!!" },
        crown = { "Trẫm đã tới!", "Bow to me!" },
        scarf = { "Quàng khăn cho ấm~", "Nice and warm~" },
    },
    current = nil, fresh = nil, nextAt = os.clock() + 8, index = 0,
}
function Wardrobe.Step(now, enabled)
    if now >= Wardrobe.nextAt then
        if Wardrobe.current then
            Wardrobe.current = nil
            Wardrobe.nextAt = now + 15 + math.random() * 30
        elseif enabled then
            Wardrobe.current = Wardrobe.list[math.random(1, #Wardrobe.list)]
            Wardrobe.fresh = Wardrobe.current
            Wardrobe.nextAt = now + 35 + math.random() * 35
        end
    end
    return Wardrobe.current
end
function Wardrobe.Next()
    Wardrobe.index = Wardrobe.index % #Wardrobe.list + 1
    Wardrobe.current = Wardrobe.list[Wardrobe.index]
    Wardrobe.fresh = Wardrobe.current
    Wardrobe.nextAt = os.clock() + 60
end
Assistant.CreateNero3D = function(env)
    local Players = game:GetService("Players")
    local PathfindingService = game:GetService("PathfindingService")
    local rgb, V3, CF, ANG = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
    local T, VI = env.T, env.VI
    local me = Players.LocalPlayer

    local BODY, BELLY = rgb(12, 13, 20), rgb(24, 27, 39)
    local ARM, TIP = rgb(30, 33, 43), rgb(58, 63, 82)
    local ORANGE, ORANGE_D, FLESH = rgb(236, 112, 30), rgb(186, 78, 20), rgb(255, 204, 122)

    local alive, showLimbs = true, true
    local model = Instance.new("Model")
    model.Name = "CyberVibe_Nero3D"
    model.Parent = workspace.CurrentCamera or workspace

    local parts, cframes, count = {}, {}, 0
    local function Make(color, sx, sy, sz, material)
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.CastShadow = false
        p.Material = material or Enum.Material.SmoothPlastic
        p.Color = color
        p.Size = V3(sx, sy, sz)
        p.Transparency = 1
        local m = Instance.new("SpecialMesh")
        m.MeshType = Enum.MeshType.Sphere
        m.Parent = p
        p.Parent = model
        return { p = p, size = V3(sx, sy, sz) }
    end

    local function Put(o, cf, k, sx, sy, sz, alpha)
        local size = V3(math.max(0.02, (sx or o.size.X) * k), math.max(0.02, (sy or o.size.Y) * k), math.max(0.02, (sz or o.size.Z) * k))
        if o.last ~= size then
            o.last = size
            o.p.Size = size
        end
        local tr = alpha or 0
        if o.tr ~= tr then
            o.tr = tr
            o.p.Transparency = tr
        end
        count = count + 1
        parts[count] = o.p
        cframes[count] = cf
    end

    local function Hide(o)
        if o.tr ~= 1 then
            o.tr = 1
            o.p.Transparency = 1
        end
    end

    local function Flush()
        for i = #parts, count + 1, -1 do
            parts[i] = nil
            cframes[i] = nil
        end
        if count > 0 then
            workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
        end
        count = 0
    end

    local body = Make(BODY, 2.3, 2.1, 2.1)
    local belly = Make(BELLY, 1.55, 1.15, 0.5)
    local gloss = Make(rgb(190, 200, 235), 0.55, 0.3, 0.2)
    local tuft = { Make(BODY, 0.5, 0.75, 0.5), Make(BODY, 0.34, 0.55, 0.34), Make(BODY, 0.24, 0.24, 0.24) }
    local eyes, pupils, glints, brows, blush = {}, {}, {}, {}, {}
    for i = 1, 2 do
        eyes[i] = Make(rgb(245, 248, 255), 0.5, 0.68, 0.26, Enum.Material.Neon)
        pupils[i] = Make(BODY, 0.2, 0.3, 0.1)
        glints[i] = Make(rgb(255, 255, 255), 0.08, 0.08, 0.05, Enum.Material.Neon)
        brows[i] = Make(rgb(150, 162, 196), 0.5, 0.1, 0.12)
        blush[i] = Make(rgb(255, 122, 142), 0.34, 0.18, 0.08)
    end
    local mouth = Make(rgb(230, 234, 248), 0.36, 0.1, 0.1)
    local tongue = Make(rgb(196, 92, 108), 0.24, 0.12, 0.1)

    local arms, legs = {}, {}
    for i = 1, 2 do
        local a = { seg = {}, toe = {}, palm = Make(TIP, 0.42, 0.42, 0.42), pos = V3(0, 0, 0), vel = V3(0, 0, 0) }
        for n = 1, 5 do a.seg[n] = Make(ARM, 0.3 - n * 0.012, 0.3 - n * 0.012, 0.3 - n * 0.012) end
        for n = 1, 3 do a.toe[n] = Make(TIP, 0.19, 0.19, 0.19) end
        arms[i] = a
        legs[i] = { seg = { Make(ARM, 0.36, 0.36, 0.36), Make(ARM, 0.34, 0.34, 0.34) }, foot = Make(TIP, 0.62, 0.34, 0.82) }
    end

    local SEGS, SEG_LEN = 9, 0.2
    local car = { seg = {}, ring = {}, leaf = {}, flesh = Make(FLESH, 0.3, 0.1, 0.3), eaten = 0, state = "hand", pos = V3(0, 0, 0), vel = V3(0, 0, 0), spin = 0 }
    for i = 1, SEGS do
        local k = (i - 1) / (SEGS - 1)
        local d = 0.12 + 0.46 * math.sin(math.min(k / 0.85, 1) * math.pi / 2) - math.max(0, k - 0.85) * 0.5
        car.seg[i] = { o = Make(ORANGE_D:Lerp(ORANGE, math.min(1, k * 1.6)), d, SEG_LEN * 2.1, d), d = d }
        if i == 3 or i == 5 or i == 7 then car.ring[i] = Make(ORANGE_D, d * 1.02, 0.045, d * 1.02) end
    end
    for i = 1, 4 do
        car.leaf[i] = { stem = Make(rgb(92, 160, 74), 0.08, 0.5, 0.08), blade = Make(i % 2 == 0 and rgb(108, 200, 96) or rgb(62, 150, 80), 0.24, 0.5, 0.1), a = (i - 2.5) * 0.45 }
    end

    local light = Instance.new("PointLight")
    light.Color = rgb(170, 185, 255)
    light.Range = 7
    light.Brightness = 0.6
    light.Shadows = false
    light.Parent = body.p

    local outline = Instance.new("Highlight")
    outline.FillTransparency = 1
    outline.OutlineColor = rgb(150, 165, 220)
    outline.OutlineTransparency = 0.55
    outline.DepthMode = Enum.HighlightDepthMode.Occluded
    outline.Adornee = model
    outline.Parent = model

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    pcall(function() params.RespectCanCollide = true end)
    local filterAt = 0
    local function RefreshFilter(now)
        if now < filterAt then return end
        filterAt = now + 1
        local list = { model }
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl.Character then table.insert(list, pl.Character) end
        end
        params.FilterDescendantsInstances = list
    end
    local function Ray(from, dir) return workspace:Raycast(from, dir, params) end
    local function Flat(v) return V3(v.X, 0, v.Z) end
    local function Unit(v, alt)
        if v.Magnitude < 1e-3 then return alt or V3(0, 0, -1) end
        return v.Unit
    end

    local function Root()
        local c = me.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local N = {
        pos = V3(0, 0, 0), vy = 0, yaw = 0, grounded = true, speed = 0, phase = 0, peak = 0,
        mood = "normal", moodUntil = 0, stamina = 100,
        squash = 0, squashV = 0, lean = 0, roll = 0, sink = 0, headTurn = 0,
        eye = 1, happy = 0, brow = 0, browY = 0, mw = 0.36, mh = 0.1, cheek = 0,
        blinkAt = 0, blinkUntil = 0, bumpAt = 0, scareAt = 0,
        mimicAt = 0, chatAt = os.clock() + 9, pets = 0, petAt = 0,
    }
    local act = { name = "none", t = 0, dur = 0 }
    local move = { goal = nil, points = nil, index = 1, speed = 6, token = 0, checkAt = 0, checkPos = nil, stuck = 0, pathAt = 0, detour = nil, detourUntil = 0 }

    local function GroundAt(p)
        local hit = Ray(p + V3(0, 2.2, 0), V3(0, -220, 0))
        if hit then return hit.Position.Y, hit end
        return nil
    end

    local function SpawnPoint()
        local root = Root()
        local base = root and root.Position or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) or V3(0, 10, 0)
        local look = root and Flat(root.CFrame.LookVector) or V3(0, 0, -1)
        look = Unit(look)
        for _, a in ipairs({ 0, 0.8, -0.8, 1.6, -1.6, 3.14 }) do
            local dir = ANG(0, a, 0):VectorToWorldSpace(look)
            if not Ray(base, dir * 6) then
                local p = base + dir * 6
                local y = GroundAt(p)
                if y and math.abs(y - base.Y) < 14 then return V3(p.X, y, p.Z) end
            end
        end
        local y = GroundAt(base)
        return V3(base.X, y or (base.Y - 3), base.Z)
    end

    local function StopMove()
        move.token = move.token + 1
        move.goal, move.points, move.detour = nil, nil, nil
        move.stuck, move.checkPos = 0, nil
    end

    local function RequestPath(goal)
        move.pathAt = os.clock()
        local token = move.token
        local from = N.pos + V3(0, 1.5, 0)
        task.spawn(function()
            local ok, path = pcall(function()
                local p = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 3, AgentCanJump = true, WaypointSpacing = 4 })
                p:ComputeAsync(from, goal + V3(0, 1.5, 0))
                return p
            end)
            if not alive or token ~= move.token or not ok then return end
            if path.Status == Enum.PathStatus.Success then
                move.points = path:GetWaypoints()
                move.index = 2
            end
        end)
    end

    local function MoveTo(goal, speed)
        StopMove()
        move.goal, move.speed = goal, speed
        RequestPath(goal)
    end

    local function RandomGoal(center, rmin, rmax)
        for _ = 1, 6 do
            local a, r = math.random() * math.pi * 2, rmin + math.random() * (rmax - rmin)
            local p = center + V3(math.cos(a) * r, 8, math.sin(a) * r)
            local hit = Ray(p, V3(0, -40, 0))
            if hit and hit.Normal.Y > 0.7 and math.abs(hit.Position.Y - center.Y) < 14 then return hit.Position end
        end
        return nil
    end

    local function Jump(power)
        if N.grounded then
            N.vy = power or 24
            N.grounded = false
            N.squash = 0.22
        end
    end

    local function SetMood(m, seconds)
        N.mood = m
        N.moodUntil = os.clock() + seconds
    end

    local function Start(name, dur, data)
        act = data or {}
        act.name, act.t, act.dur = name, 0, dur
    end

    local bubbleGui = Instance.new("BillboardGui")
    bubbleGui.Name = "CyberVibe_NeroBubble"
    bubbleGui.Adornee = body.p
    bubbleGui.AlwaysOnTop = true
    bubbleGui.Size = UDim2.new(0, 230, 0, 130)
    bubbleGui.StudsOffsetWorldSpace = V3(0, 2.6, 0)
    bubbleGui.SizeOffset = Vector2.new(0, 0.5)
    bubbleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    bubbleGui.ResetOnSpawn = false
    bubbleGui.MaxDistance = 150
    bubbleGui.Enabled = false
    local function Ui(class, parent, props)
        local o = Instance.new(class)
        for key, v in pairs(props) do o[key] = v end
        o.Parent = parent
        return o
    end
    local INK = rgb(20, 20, 26)
    local holder = Ui("Frame", bubbleGui, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), BackgroundTransparency = 1 })
    local pop = Ui("UIScale", holder, { Scale = 1 })
    local tail = Ui("Frame", holder, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(0, 13, 0, 13), Rotation = 45, BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, ZIndex = 1 })
    Ui("UIStroke", tail, { Color = INK, Thickness = 2.2 })
    local card = Ui("Frame", holder, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, ZIndex = 2 })
    Ui("UICorner", card, { CornerRadius = UDim.new(0, 16) })
    Ui("UIStroke", card, { Color = INK, Thickness = 2.2 })
    Ui("Frame", holder, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(0, 14, 0, 6), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, ZIndex = 3 })
    local words = Ui("TextLabel", holder, { Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(1, -20, 1, -12), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = INK, TextWrapped = true, ZIndex = 4 })
    bubbleGui.Parent = env.host or model
    local talk = { t = 0, dur = 0, chars = 0 }

    local function Say(vi, en)
        local text = VI() and vi or en
        local size = game:GetService("TextService"):GetTextSize(text, 14, Enum.Font.GothamBold, Vector2.new(180, 400))
        holder.Size = UDim2.new(0, math.max(54, size.X + 24), 0, size.Y + 16)
        words.Text = text
        words.MaxVisibleGraphemes = 0
        talk.t, talk.chars = 0, utf8.len(text) or #text
        talk.dur = 1.8 + talk.chars * 0.07
        pop.Scale = 0.2
        bubbleGui.Enabled = true
    end

    local function StepBubble(dt, visible)
        if talk.t >= talk.dur then bubbleGui.Enabled = false return end
        talk.t = talk.t + dt
        bubbleGui.Enabled = visible
        words.MaxVisibleGraphemes = math.floor(talk.t * 32)
        local k = math.clamp(talk.t / 0.25, 0, 1)
        local u = k - 1
        local out = math.clamp((talk.dur - talk.t) / 0.18, 0, 1)
        pop.Scale = math.max(0.05, (1 + 2.7 * u * u * u + 1.7 * u * u) * out)
        holder.Rotation = math.sin(talk.t * 5) * 1.5
    end

    local wears = {}
    local function W(list, anchor, x, y, z, sx, sy, sz, color, box, alpha, rz)
        table.insert(list, { anchor = anchor, x = x, y = y, z = z, sx = sx, sy = sy, sz = sz, color = color, box = box, alpha = alpha, rz = rz })
    end
    local function WearList(name)
        local list = {}
        local red, white, gold = rgb(214, 40, 52), rgb(246, 246, 250), rgb(255, 204, 64)
        if name == "santa" then
            W(list, "face", 0, 1.22, 0, 1.15, 0.6, 1.15, red)
            W(list, "face", 0.14, 1.52, 0, 0.85, 0.58, 0.85, red)
            W(list, "face", 0.36, 1.76, 0, 0.58, 0.48, 0.58, red)
            W(list, "face", 0.64, 1.84, 0, 0.4, 0.36, 0.4, red)
            W(list, "face", 0, 1.02, 0, 1.55, 0.34, 1.55, white)
            W(list, "face", 0.9, 1.74, 0, 0.4, 0.4, 0.4, white)
        elseif name == "party" then
            for i = 1, 6 do
                local d = 1 - (i - 1) * 0.16
                W(list, "face", 0, 0.98 + i * 0.19, 0, d, 0.28, d, i % 2 == 0 and gold or rgb(80, 150, 255))
            end
            W(list, "face", 0, 2.3, 0, 0.28, 0.28, 0.28, rgb(255, 90, 160))
        elseif name == "crown" then
            W(list, "face", 0, 1.08, 0, 1.15, 0.34, 1.15, gold)
            for i = 1, 6 do
                local a = i * math.pi / 3
                W(list, "face", math.cos(a) * 0.45, 1.36, math.sin(a) * 0.45, 0.2, 0.5, 0.2, gold)
                W(list, "face", math.cos(a) * 0.45, 1.63, math.sin(a) * 0.45, 0.13, 0.13, 0.13, i % 2 == 0 and red or rgb(90, 180, 255))
            end
        elseif name == "glasses" then
            local frame = rgb(232, 190, 90)
            for _, sd in ipairs({ -1, 1 }) do
                W(list, "face", sd * 0.43, 0.68, -1.17, 0.66, 0.06, 0.06, frame, true)
                W(list, "face", sd * 0.43, -0.1, -1.17, 0.66, 0.06, 0.06, frame, true)
                W(list, "face", sd * 0.74, 0.29, -1.17, 0.06, 0.82, 0.06, frame, true)
                W(list, "face", sd * 0.12, 0.29, -1.17, 0.06, 0.82, 0.06, frame, true)
            end
            W(list, "face", 0, 0.42, -1.17, 0.18, 0.06, 0.06, frame, true)
        elseif name == "shades" then
            local dark = rgb(4, 4, 8)
            for _, sd in ipairs({ -1, 1 }) do
                W(list, "face", sd * 0.44, 0.3, -1.19, 0.72, 0.52, 0.12, dark)
                W(list, "face", sd * 0.56, 0.4, -1.26, 0.18, 0.06, 0.04, white, true, 0.2, 0.5)
            end
            W(list, "face", 0, 0.42, -1.19, 0.3, 0.08, 0.08, dark, true)
        elseif name == "scarf" then
            for i = 1, 18 do
                local a = i * math.pi * 2 / 18
                W(list, "torso", math.cos(a) * 1.03, -0.62, math.sin(a) * 0.93, 0.46, 0.34, 0.46, i % 3 == 0 and white or red)
            end
            W(list, "torso", 0.5, -0.88, -0.98, 0.34, 0.42, 0.2, red)
            W(list, "torso", 0.56, -1.18, -1.0, 0.34, 0.42, 0.18, white)
        end
        for _, w in ipairs(list) do
            w.o = Make(w.color, w.sx, w.sy, w.sz)
            if w.box then w.o.p:FindFirstChildOfClass("SpecialMesh"):Destroy() end
        end
        return list
    end
    local worn
    local function HideWear()
        if worn then
            for _, w in ipairs(wears[worn]) do Hide(w.o) end
            worn = nil
        end
    end

    local stars, hearts = {}, {}
    for i = 1, 3 do
        stars[i] = Make(rgb(255, 226, 90), 0.3, 0.3, 0.3, Enum.Material.Neon)
        hearts[i] = Make(rgb(255, 100, 140), 0.32, 0.32, 0.32, Enum.Material.Neon)
    end

    local function DropCarrot(away)
        if car.state ~= "hand" and car.state ~= "air" then return end
        if car.eaten >= SEGS - 1 then return end
        car.state = "dropped"
        car.vel = away * 9 + V3(0, 14, 0)
        car.rest = false
    end

    local function FetchCarrot()
        StopMove()
        Start("fetch", 14)
        MoveTo(car.pos, 11)
    end

    local morph
    local function ClearMorph()
        if morph then
            for _, o in ipairs(morph.blobs) do o.p:Destroy() end
            morph = nil
        end
    end

    local function BeginMorph(point)
        ClearMorph()
        StopMove()
        N.pos, N.vy, N.grounded, N.squash, N.squashV = point, 0, true, 0, 0
        local root = Root()
        if root then
            local d = Flat(root.Position - point)
            if d.Magnitude > 0.1 then N.yaw = math.atan2(-d.X, -d.Z) end
        end
        car.state = car.eaten < SEGS - 1 and "hand" or "none"
        car.pos = point
        morph = { t = 0, blobs = {} }
        morph.pool = Make(BODY, 4.6, 0.3, 4.6, Enum.Material.Glass)
        morph.pool.p.Reflectance = 0.12
        table.insert(morph.blobs, morph.pool)
        for i = 1, 12 do
            local o = Make(i % 3 == 0 and BELLY or BODY, 1, 1, 1)
            o.p.Reflectance = 0.08
            o.a = i * 2.399
            o.r = 1.1 + (i % 4) * 0.5
            o.s = 0.55 + (i % 5) * 0.14
            table.insert(morph.blobs, o)
        end
        Start("morph", 4.3)
    end

    local function Smooth(k) k = math.clamp(k, 0, 1); return k * k * (3 - 2 * k) end

    local function DrawMorph(t, now)
        local base = N.pos
        local spread = Smooth(t / 0.7)
        local gather = Smooth((t - 1.1) / 1.2)
        local shrink = Smooth((t - 2.4) / 0.9)
        local fade = Smooth((t - 3.2) / 0.6)
        local wob = math.sin(now * 9) * 0.12 * (1 - fade)
        local pool = 4.6 * spread * (1 - gather * 0.65) * (1 - fade)
        if pool > 0.05 then
            Put(morph.pool, CF(base + V3(0, 0.08, 0)), 1, pool * (1 + wob), 0.16 + gather * 0.2, pool * (1 - wob))
        else
            Hide(morph.pool)
        end
        for i = 2, #morph.blobs do
            local o = morph.blobs[i]
            local r = o.r * spread * (1 - gather * 0.8) * (1 - shrink * 0.8)
            local a = o.a + now * (0.4 + gather * 2.2)
            local n = math.noise(now * 2.4, i * 1.7, 0.5)
            local heap = gather * (1 - shrink * 0.35)
            local up = 0.08 + heap * (0.25 + (i % 4) * 0.34 + n * 0.5) + shrink * 0.5
            local s = o.s * spread * (0.6 + gather * 0.8 + n * 0.35) * (1 - fade)
            if s > 0.05 then
                local flat = 0.25 + heap * 0.75
                Put(o, CF(base + V3(math.cos(a) * r, up, math.sin(a) * r)), 1, s * (1.35 - gather * 0.25), s * flat, s * (1.35 - gather * 0.25))
            else
                Hide(o)
            end
        end
    end

    local function Choose(now)
        local root = Root()
        local dist = root and (root.Position - N.pos).Magnitude or 0
        local playful, curious, lazy, friendly = T("playfulness"), T("curiosity"), T("laziness"), T("friendliness")
        if car.state == "dropped" then FetchCarrot() return end
        if N.stamina < 25 then
            SetMood("tired", 10)
            Start("rest", 7 + lazy * 5)
            return
        end
        if root and dist > 34 then
            local g = RandomGoal(root.Position - V3(0, 3, 0), 5, 10)
            if g then Start("walk", 10, { why = "follow" }); MoveTo(g, dist > 60 and 18 or 12) return end
        end
        if not env.auto() then
            if root and dist > 14 then
                Start("walk", 8, { why = "follow" }); MoveTo(root.Position - V3(0, 3, 0) - Unit(Flat(root.Position - N.pos)) * 6, 9)
            else
                Start("idle", 3)
            end
            return
        end
        if car.state == "none" and now >= (car.regrowAt or 0) then
            car.eaten, car.state = 0, "hand"
            Start("inspect", 2.4)
            Say("Cà rốt mới!", "New carrot!")
            return
        end
        local list = {
            { "explore", 2 + curious * 2 }, { "near", 0.6 + friendly * 1.6 }, { "idle", 1.2 },
            { "look", 0.4 + curious * 2 }, { "rest", 0.15 + lazy }, { "happy", 0.3 + playful + T("happiness") },
            { "trip", 0.15 + T("mischief") * 0.3 },
        }
        if car.state == "hand" then
            table.insert(list, { "eat", 1.1 })
            table.insert(list, { "play", 0.4 + playful * 1.4 })
            table.insert(list, { "inspect", 0.5 })
        end
        table.insert(list, { "dance", 0.25 + playful * 0.8 })
        if root and dist < 16 then table.insert(list, { "wave", 0.2 + friendly }) end
        local total = 0
        for _, e in ipairs(list) do total = total + e[2] end
        local roll, pick = math.random() * total, "idle"
        for _, e in ipairs(list) do
            roll = roll - e[2]
            if roll <= 0 then pick = e[1] break end
        end
        local walkSpeed = 5 + T("energy") * 4
        if pick == "explore" then
            local g = RandomGoal(N.pos, 10, 30)
            if g then Start("walk", 9, { why = "explore" }); MoveTo(g, walkSpeed) return end
        elseif pick == "near" and root then
            local g = RandomGoal(root.Position - V3(0, 3, 0), 4, 7)
            if g then Start("walk", 8, { why = "near" }); MoveTo(g, walkSpeed + 5) return end
        elseif pick == "look" then
            local found = workspace:GetPartBoundsInRadius(N.pos, 24)
            local options = {}
            for _, p in ipairs(found) do
                if p.Transparency < 0.5 and p.Size.Magnitude < 14 and p.Size.Magnitude > 1.5 and not p:IsDescendantOf(model) then
                    local owner = p:FindFirstAncestorOfClass("Model")
                    if not (owner and Players:GetPlayerFromCharacter(owner)) then table.insert(options, p) end
                end
                if #options >= 12 then break end
            end
            if #options > 0 then
                local target = options[math.random(1, #options)].Position
                local g = target + Unit(Flat(N.pos - target)) * 4
                SetMood("curious", 8)
                Start("walk", 8, { why = "curious", target = target })
                MoveTo(V3(g.X, N.pos.Y, g.Z), walkSpeed * 0.75)
                return
            end
        elseif pick == "happy" then
            SetMood("happy", 7)
            Start("happy", 3.2)
            return
        elseif pick == "dance" then
            SetMood("happy", 5)
            Start("dance", 4.5)
            Say("Lắc lư nào~", "Let's dance~")
            return
        elseif pick == "wave" then
            Start("wave", 2.6)
            Say("Chào ông chủ!", "Hi boss!")
            return
        elseif pick == "eat" then
            Start("eat", 5)
            return
        elseif pick == "play" then
            SetMood("happy", 5)
            Start("play", 4.5)
            return
        elseif pick == "inspect" then
            Start("inspect", 3)
            return
        elseif pick == "rest" then
            Start("rest", 5 + lazy * 5)
            return
        elseif pick == "trip" then
            Start("trip", 1.9)
            return
        end
        Start("idle", 1.5 + math.random() * 2.5)
    end

    local function Flee(from)
        if os.clock() < N.scareAt then return end
        N.scareAt = os.clock() + 7
        DropCarrot(Unit(Flat(N.pos - from)))
        SetMood("scared", 5)
        StopMove()
        Start("startled", 0.55, { next = "flee", from = from })
        Jump(20)
        Say("Á á á!", "Eeek!")
    end

    local function Interact(now)
        local root = Root()
        if not root then return end
        local offset = N.pos - (root.Position - V3(0, 2.6, 0))
        local flat = Flat(offset)
        local vel = root.AssemblyLinearVelocity
        local speed = vel.Magnitude
        if vel.Y > 20 and flat.Magnitude < 12 and now >= N.mimicAt and N.grounded and act.name == "idle" then
            N.mimicAt = now + 2.5
            Jump(24)
            Say("Nhảy theo nè!", "Me too!")
        end
        if now >= N.bumpAt and flat.Magnitude < 2.4 and math.abs(offset.Y) < 3.5 then
            N.bumpAt = now + 3.5
            local away = Unit(flat, V3(1, 0, 0))
            StopMove()
            if speed < 3 then
                Start("walk", 2, { why = "step" })
                MoveTo(N.pos + away * 4, 6)
                return
            end
            DropCarrot(away)
            SetMood("angry", 6)
            if speed > 20 then
                Start("trip", 1.9, { next = "angry" })
            else
                Start("startled", 0.6, { next = "angry" })
            end
            Jump(speed > 20 and 26 or 16)
            Say("Ê! Đau đó!", "Hey! Watch it!")
        elseif speed > 42 - T("shyness") * 16 and flat.Magnitude < 20 and Flat(vel):Dot(flat) > 0 and Unit(Flat(vel)):Dot(Unit(flat)) > 0.85 then
            Flee(root.Position)
        end
    end

    local function Locomote(dt, now)
        local want = 0
        local dirWanted
        if move.goal then
            local target = move.goal
            if move.points then
                local wp = move.points[move.index]
                if wp then
                    target = wp.Position
                    if wp.Action == Enum.PathWaypointAction.Jump then Jump(26) end
                    if Flat(wp.Position - N.pos).Magnitude < 1.4 then move.index = move.index + 1 end
                end
            end
            local to = Flat(target - N.pos)
            if Flat(move.goal - N.pos).Magnitude < 1.3 then
                StopMove()
                act.arrived = true
            elseif to.Magnitude > 0.1 then
                dirWanted = to.Unit
                want = move.speed
                if N.mood == "tired" then want = math.min(want, 4) end
            end
        end
        if dirWanted and move.detour and now < move.detourUntil then dirWanted = move.detour end
        if dirWanted and want > 0 then
            local low = Ray(N.pos + V3(0, 0.7, 0), dirWanted * 2.2)
            if low and low.Normal.Y < 0.6 then
                if not Ray(N.pos + V3(0, 4.2, 0), dirWanted * 3) then
                    Jump(30)
                else
                    for _, a in ipairs({ 0.7, -0.7, 1.4, -1.4, 2.2, -2.2 }) do
                        local d = ANG(0, a, 0):VectorToWorldSpace(dirWanted)
                        if not Ray(N.pos + V3(0, 0.9, 0), d * 3.5) then
                            move.detour, move.detourUntil, dirWanted = d, now + 0.6, d
                            break
                        end
                    end
                end
            end
            if N.grounded and not Ray(N.pos + dirWanted * 2 + V3(0, 2, 0), V3(0, -16, 0)) then
                want = 0
                StopMove()
                act.arrived = true
            end
        end
        N.speed = N.speed + (want - N.speed) * math.min(1, dt * 6)
        if dirWanted then
            local targetYaw = math.atan2(-dirWanted.X, -dirWanted.Z)
            local diff = (targetYaw - N.yaw + math.pi) % (math.pi * 2) - math.pi
            N.yaw = N.yaw + diff * math.min(1, dt * 9)
        end
        if N.speed > 0.2 then
            local forward = dirWanted or ANG(0, N.yaw, 0):VectorToWorldSpace(V3(0, 0, -1))
            local step = forward * (N.speed * dt)
            local hit = Ray(N.pos + V3(0, 1.3, 0), forward * (step.Magnitude + 1.1))
            if hit and hit.Normal.Y < 0.6 then
                local normal = Unit(Flat(hit.Normal))
                step = step - normal * math.min(0, step:Dot(normal))
                if Ray(N.pos + V3(0, 1.3, 0), Unit(step) * 1.1) then step = V3(0, 0, 0) end
            end
            N.pos = N.pos + step
        end

        local ground = GroundAt(N.pos)
        if N.grounded and ground and ground >= N.pos.Y - 0.9 then
            if ground > N.pos.Y + 0.3 then N.squash = 0.12 end
            N.pos = V3(N.pos.X, N.pos.Y + (ground - N.pos.Y) * math.min(1, dt * 18), N.pos.Z)
            N.vy, N.peak = 0, N.pos.Y
        else
            N.grounded = false
            N.vy = N.vy - 75 * dt
            local y = N.pos.Y + N.vy * dt
            N.peak = math.max(N.peak, y)
            if ground and y <= ground and N.vy <= 0 then
                y = ground
                local fall = N.peak - y
                N.grounded = true
                N.squash = -math.clamp(-N.vy / 110, 0.1, 0.4)
                N.vy = 0
                if fall > 22 then
                    SetMood("scared", 4)
                    StopMove()
                    Start("trip", 2.2)
                end
            end
            N.pos = V3(N.pos.X, y, N.pos.Z)
        end

        if move.goal then
            if not move.checkPos then move.checkPos, move.checkAt = N.pos, now + 1.3 end
            if now >= move.checkAt then
                if Flat(N.pos - move.checkPos).Magnitude < 0.8 then
                    move.stuck = move.stuck + 1
                    if move.stuck == 1 then
                        Jump(30)
                        move.points = nil
                        RequestPath(move.goal)
                    elseif move.stuck == 2 then
                        local g = RandomGoal(N.pos, 5, 10)
                        if g then
                            move.detour, move.detourUntil = Unit(Flat(g - N.pos)), now + 1.2
                        end
                    elseif car.state == "dropped" or act.why == "follow" then
                        BeginMorph(SpawnPoint())
                        return
                    else
                        StopMove()
                        act.arrived = true
                        return
                    end
                end
                move.checkPos, move.checkAt = N.pos, now + 1.3
            elseif now - move.pathAt > 4 then
                RequestPath(move.goal)
            end
        end
    end

    local function UpdateCarrot(dt)
        if car.state ~= "dropped" then return end
        if not car.rest then
            car.vel = car.vel - V3(0, 55 * dt, 0)
            local nextPos = car.pos + car.vel * dt
            local hit = Ray(car.pos, nextPos - car.pos)
            if hit then
                nextPos = hit.Position + hit.Normal * 0.25
                car.vel = (car.vel - hit.Normal * (2 * car.vel:Dot(hit.Normal))) * 0.35
                if car.vel.Magnitude < 3 and hit.Normal.Y > 0.6 then car.rest = true end
            end
            car.spin = car.spin + dt * 11
            car.pos = nextPos
        end
        local root = Root()
        if car.pos.Y < N.pos.Y - 60 or (root and (car.pos - root.Position).Magnitude > 150) then
            car.state = "hand"
        end
    end

    local function Think(dt, now)
        act.t = act.t + dt
        local name = act.name
        if name == "morph" then
            if act.t >= act.dur then
                ClearMorph()
                SetMood("happy", 3)
                Start("happy", 1.6)
                Say("Nero ra ngoài rồi!", "Nero is out!")
            end
            return
        end
        if name == "fetch" then
            if car.state ~= "dropped" then
                Start("idle", 1)
            elseif Flat(car.pos - N.pos).Magnitude < 2 and math.abs(car.pos.Y - N.pos.Y) < 4 then
                StopMove()
                Start("pickup", 1.1)
            elseif act.t >= act.dur then
                car.state = "hand"
                Start("inspect", 2)
            elseif act.arrived or not move.goal or (move.goal - car.pos).Magnitude > 3 then
                act.arrived = false
                MoveTo(car.pos, 11)
            end
        elseif name == "pickup" then
            if act.t >= 0.55 and car.state == "dropped" then car.state = "hand" end
            if act.t >= act.dur then
                SetMood("happy", 3)
                Start("inspect", 1.8)
            end
        elseif name == "walk" then
            if act.arrived or act.t >= act.dur then
                StopMove()
                if act.why == "curious" and act.target then
                    local d = Flat(act.target - N.pos)
                    if d.Magnitude > 0.1 then N.yaw = math.atan2(-d.X, -d.Z) end
                    Start("inspectWorld", 2.8)
                else
                    Start("idle", 1 + math.random() * 2)
                end
            end
        elseif name == "startled" then
            if act.t >= act.dur then
                if act.next == "flee" then
                    local away = Unit(Flat(N.pos - act.from))
                    local g = RandomGoal(N.pos + away * 16, 0, 6)
                    Start("walk", 3.5, { why = "flee" })
                    MoveTo(g or (N.pos + away * 14), 19)
                else
                    Start("angry", 2.2)
                end
            end
        elseif name == "eat" then
            local bites = math.floor(math.max(0, act.t - 0.9) / 1.1)
            if car.state ~= "hand" then
                Start("idle", 1)
            elseif bites > (act.bites or 0) and bites <= 3 then
                act.bites = bites
                car.eaten = math.min(SEGS - 1, car.eaten + 2)
                N.squash = -0.08
                if car.eaten >= SEGS - 1 then
                    car.state, car.regrowAt = "none", now + 14
                    SetMood("happy", 4)
                    Start("happy", 2)
                end
            end
            if act.name == "eat" and act.t >= act.dur then Start("idle", 1.5) end
        elseif name == "play" then
            if car.state == "hand" or car.state == "air" then
                local k = (act.t % 1.5) / 1.5
                car.state = (k > 0.25 and k < 0.85 and act.t < act.dur - 0.4) and "air" or "hand"
            end
            if act.t >= act.dur then
                if car.state == "air" then car.state = "hand" end
                Start("idle", 1)
            end
        elseif name == "happy" then
            if N.grounded and act.t < act.dur - 0.5 then Jump(17) end
            N.yaw = N.yaw + dt * 3.2
            if act.t >= act.dur then Start("idle", 1) end
        elseif name == "rest" then
            N.stamina = math.min(100, N.stamina + dt * 14)
            if act.t >= act.dur then
                N.mood = "normal"
                Start("idle", 1)
            end
        elseif name == "trip" or name == "angry" then
            if act.t >= act.dur then
                if act.next == "angry" then
                    Start("angry", 2)
                elseif car.state == "dropped" then
                    FetchCarrot()
                else
                    Start("idle", 1)
                end
            end
        elseif act.t >= act.dur or name == "none" then
            Choose(now)
        end
    end

    local function Animate(dt, now)
        local name, t = act.name, act.t
        local walk = math.clamp(N.speed / 7, 0, 1)
        local run = math.clamp((N.speed - 9) / 8, 0, 1)
        N.phase = N.phase + dt * (3 + N.speed * 0.85)
        local s, c = math.sin(N.phase), math.cos(N.phase)

        local bob = math.abs(s) * 0.22 * walk + math.sin(now * 2.2) * 0.04
        local lean = -0.08 * walk - 0.3 * run
        local roll = s * 0.16 * walk
        local sink, head, shake = 0, 0, 0
        local eye, happy, brow, browY, mw, mh, cheek = 1, 0, 0, 0, 0.36, 0.1, 0
        local hand = {
            V3(-1.45, 0.85 + math.sin(now * 2 + 1) * 0.06, -0.2 + s * 0.6 * walk),
            V3(1.45, 0.85 + math.sin(now * 2) * 0.06, -0.2 - s * 0.6 * walk),
        }
        if run > 0.3 then
            hand = { V3(-1.6, 1.35 + s * 0.25, 0.7), V3(1.6, 1.35 - s * 0.25, 0.7) }
        end
        local foot = {
            V3(-0.55, 0.17 + math.max(0, c) * 0.55 * walk, -s * 0.65 * walk),
            V3(0.55, 0.17 + math.max(0, -c) * 0.55 * walk, s * 0.65 * walk),
        }

        if not N.grounded then
            hand = { V3(-1.6, 2.0, -0.2), V3(1.6, 2.0, -0.2) }
            foot = { V3(-0.6, 0.4, 0.2), V3(0.6, 0.3, -0.3) }
            mh = 0.26
        end

        if name == "idle" then
            head = math.sin(now * 0.9) * 0.45
        elseif name == "inspectWorld" then
            head = math.sin(t * 2.4) * 0.25
            roll = math.sin(t * 1.6) * 0.3
            lean = -0.25
            eye = 1.15
            hand[2] = V3(0.45, 0.8, -1.25)
        elseif name == "happy" then
            happy, cheek, mw, mh = 1, 1, 0.55, 0.3
            hand = { V3(-1.3, 2.3 + math.sin(t * 14) * 0.25, -0.3), V3(1.3, 2.3 - math.sin(t * 14) * 0.25, -0.3) }
            roll = math.sin(t * 10) * 0.18
        elseif name == "rest" then
            local k = Smooth(t / 1.2) * (1 - Smooth((t - act.dur + 0.8) / 0.8))
            sink, lean = 0.45 * k, 0.55 * k
            eye = 1 - 0.92 * k
            mw, mh = 0.2, 0.1 + math.max(0, math.sin(now * 1.6)) * 0.16 * k
            bob = math.sin(now * 1.6) * 0.06
            hand = { V3(-1.4, 0.35, 0.2), V3(1.4, 0.35, 0.2) }
            foot = { V3(-0.8, 0.17, -0.9 * k), V3(0.8, 0.17, -0.9 * k) }
        elseif name == "startled" then
            eye, mw, mh = 1.35, 0.3, 0.42
            shake = math.sin(now * 55) * 0.08
            lean = 0.25
            hand = { V3(-1.35, 2.2, -0.4), V3(1.35, 2.2, -0.4) }
        elseif name == "angry" then
            brow, browY, eye = 0.5, -0.1, 0.7
            mw, mh = 0.5, 0.14
            cheek = 1
            shake = math.sin(now * 34) * 0.04
            local pump = math.sin(t * 17)
            hand = { V3(-1.25, 1.5 + pump * 0.45, -0.75), V3(1.25, 1.5 - pump * 0.45, -0.75) }
            foot = { V3(-0.55, 0.17 + math.max(0, pump) * 0.5, -0.1), V3(0.55, 0.17 + math.max(0, -pump) * 0.5, -0.1) }
            lean = -0.15
        elseif name == "trip" then
            local down = Smooth(t / 0.3) * (1 - Smooth((t - act.dur + 0.55) / 0.55))
            lean = -1.35 * down
            sink = 0.35 * down
            eye, mw, mh = 1 - 0.85 * down, 0.22, 0.22
            hand = { V3(-1.6, 1.1, -0.9), V3(1.6, 1.1, -0.9) }
            foot = { V3(-0.6, 0.2 + down * 0.9 + math.sin(t * 16) * 0.2 * down, 0.8 * down), V3(0.6, 0.2 + down * 0.9 - math.sin(t * 16) * 0.2 * down, 0.8 * down) }
        elseif name == "pickup" then
            local k = math.sin(math.clamp(t / act.dur, 0, 1) * math.pi)
            lean, sink = -0.85 * k, 0.3 * k
            hand[2] = V3(0.5, 0.95 - k * 0.55, -1.2 - k * 0.4)
        elseif name == "eat" then
            local beat = (math.max(0, t - 0.9) % 1.1) / 1.1
            local near = t < 0.9 and Smooth(t / 0.9) or (1 - math.sin(beat * math.pi) * 0.45)
            hand[2] = V3(1.2, 0.9, -0.5):Lerp(V3(0.42, 0.98, -1.55), near)
            hand[1] = V3(-1.3, 0.9, -0.4):Lerp(V3(-0.2, 0.85, -1.6), near)
            happy, cheek = beat > 0.25 and 1 or 0, 1
            mw = 0.34
            mh = beat < 0.2 and 0.38 or (0.12 + math.abs(math.sin(t * 16)) * 0.16)
        elseif name == "play" then
            local k = (t % 1.5) / 1.5
            local up = k < 0.25 and Smooth(k / 0.25) or 1
            hand[2] = V3(0.95, 0.7 + up * 0.75, -1.1)
            eye, mw, mh = 1.15, 0.42, 0.24
            lean = car.state == "air" and 0.22 or -0.05
            happy = k > 0.85 and 1 or 0
        elseif name == "inspect" then
            hand[2] = V3(0.6, 2.05 + math.sin(t * 2) * 0.12, -1.35)
            hand[1] = V3(-1.3, 0.9, -0.4)
            head = 0.18
            roll = math.sin(t * 2.2) * 0.14
            eye = 1.2
        end

        if name == "dance" then
            local beat = math.sin(t * 8)
            roll = beat * 0.28
            bob = math.abs(math.sin(t * 8)) * 0.28
            head = math.sin(t * 4) * 0.3
            happy, cheek, mw, mh = 1, 1, 0.5, 0.24
            hand = { V3(-1.5, 1.4 + beat * 0.85, -0.4), V3(1.5, 1.4 - beat * 0.85, -0.4) }
            foot = { V3(-0.65, 0.17 + math.max(0, beat) * 0.4, -0.1), V3(0.65, 0.17 + math.max(0, -beat) * 0.4, -0.1) }
        elseif name == "wave" then
            roll = -0.1
            cheek, mw, mh = 0.8, 0.46, 0.24
            hand[2] = V3(1.55 + math.sin(t * 11) * 0.4, 2.35, -0.5)
        elseif name == "petted" then
            happy, cheek, mw, mh = 1, 1, 0.44, 0.2
            roll = math.sin(t * 7) * 0.14
            sink = 0.12
            hand = { V3(-0.8, 1.0, -1.15), V3(0.8, 1.0, -1.15) }
        elseif name == "dizzy" then
            roll = math.sin(t * 5) * 0.34
            lean = math.cos(t * 5) * 0.22
            head = math.sin(t * 6.5) * 0.4
            eye, mw, mh = 0.3, 0.42 + math.sin(t * 13) * 0.1, 0.14
            hand = { V3(-1.7, 1.1 + math.sin(t * 5) * 0.4, -0.2), V3(1.7, 1.1 - math.sin(t * 5) * 0.4, -0.2) }
        end
        if name == "wave" or name == "petted" or name == "dance" then
            local root = Root()
            if root then
                local d = Flat(root.Position - N.pos)
                if d.Magnitude > 0.5 then
                    local diff = (math.atan2(-d.X, -d.Z) - N.yaw + math.pi) % (math.pi * 2) - math.pi
                    N.yaw = N.yaw + diff * math.min(1, dt * 7)
                end
            end
        end

        if N.mood == "tired" and name ~= "rest" then
            eye, lean, sink = eye * 0.5, lean - 0.18, sink + 0.12
        elseif N.mood == "scared" and name == "walk" then
            eye, mw, mh = 1.35, 0.26, 0.36
            shake = math.sin(now * 40) * 0.06
            hand = { V3(-1.1, 2.3 + s * 0.3, -0.2), V3(1.1, 2.3 - s * 0.3, -0.2) }
        elseif N.mood == "angry" and name == "fetch" then
            brow, browY = 0.3, -0.06
        elseif N.mood == "curious" and name == "walk" then
            head = math.sin(now * 2) * 0.3
            eye = 1.15
        end

        if now >= N.blinkAt then
            N.blinkAt = now + 2.5 + math.random() * 3.5
            N.blinkUntil = now + 0.13
        end

        local k = math.min(1, dt * 12)
        N.lean = N.lean + (lean - N.lean) * k
        N.roll = N.roll + (roll - N.roll) * k
        N.sink = N.sink + (sink - N.sink) * k
        N.headTurn = N.headTurn + (head - N.headTurn) * math.min(1, dt * 5)
        N.eye = N.eye + (eye - N.eye) * k
        N.happy = happy
        N.brow = N.brow + (brow - N.brow) * k
        N.browY = N.browY + (browY - N.browY) * k
        N.mw = N.mw + (mw - N.mw) * math.min(1, dt * 20)
        N.mh = N.mh + (mh - N.mh) * math.min(1, dt * 20)
        N.cheek = N.cheek + (cheek - N.cheek) * k
        N.squashV = N.squashV + (-N.squash * 190 - N.squashV * 11) * dt
        N.squash = math.clamp(N.squash + N.squashV * dt, -0.45, 0.45)
        return bob, shake, hand, foot
    end

    local function DrawCarrot(tip, dir, k)
        local cut = car.eaten * SEG_LEN
        local helper = math.abs(dir.Y) > 0.95 and V3(1, 0, 0) or V3(0, 1, 0)
        local side = helper:Cross(dir).Unit
        local rot = CFrame.fromMatrix(V3(0, 0, 0), side, dir)
        local function At(dist) return CF(tip + dir * (dist * k)) * rot end
        for i = 1, SEGS do
            local seg = car.seg[i]
            if i > car.eaten then
                local dist = (i - 1) * SEG_LEN - cut + SEG_LEN * 0.75
                Put(seg.o, At(dist), k)
                if car.ring[i] then Put(car.ring[i], At(dist + 0.03), k) end
            else
                Hide(seg.o)
                if car.ring[i] then Hide(car.ring[i]) end
            end
        end
        if car.eaten > 0 then
            local d = car.seg[math.min(SEGS, car.eaten + 1)].d
            Put(car.flesh, At(0.06), k, d * 0.9, 0.14, d * 0.9)
        else
            Hide(car.flesh)
        end
        local top = SEGS * SEG_LEN - cut
        for _, l in ipairs(car.leaf) do
            local a = l.a + math.sin(os.clock() * 4 + l.a * 5) * 0.1
            local base = At(top) * ANG(a * 0.35, l.a, a)
            Put(l.stem, base * CF(0, 0.2 * k, 0), k)
            Put(l.blade, base * CF(0, 0.55 * k, 0), k)
        end
    end

    local function HideCarrot()
        for i = 1, SEGS do
            Hide(car.seg[i].o)
            if car.ring[i] then Hide(car.ring[i]) end
        end
        Hide(car.flesh)
        for _, l in ipairs(car.leaf) do Hide(l.stem); Hide(l.blade) end
    end

    local function HideBody()
        for _, o in ipairs({ body, belly, gloss, mouth, tongue, tuft[1], tuft[2], tuft[3] }) do Hide(o) end
        for i = 1, 2 do
            Hide(eyes[i]); Hide(pupils[i]); Hide(glints[i]); Hide(brows[i]); Hide(blush[i])
            local a, l = arms[i], legs[i]
            Hide(a.palm); Hide(l.foot); Hide(l.seg[1]); Hide(l.seg[2])
            for _, o in ipairs(a.seg) do Hide(o) end
            for _, o in ipairs(a.toe) do Hide(o) end
        end
        HideCarrot()
        HideWear()
        for i = 1, 3 do Hide(stars[i]); Hide(hearts[i]) end
    end

    local function Draw(dt, now)
        local bob, shake, hand, foot = Animate(dt, now)
        local k, born = 1, 1
        if act.name == "morph" then
            DrawMorph(act.t, now)
            local p = math.clamp((act.t - 3.0) / 0.9, 0, 1)
            if p <= 0 then HideBody() return end
            local u = p - 1
            k = math.max(0.05, 1 + 2.7 * u * u * u + 1.7 * u * u)
            born = Smooth((act.t - 3.6) / 0.4)
        end
        outline.OutlineTransparency = 0.55

        local sq = N.squash
        local sy, sx = 1 + sq, 1 - sq * 0.6
        local root = CF(N.pos + V3(shake, 0, 0)) * ANG(0, N.yaw, 0)
        local function Local(v) return root * CF(v.X * k, v.Y * k, v.Z * k) end
        local torso = root * CF(0, (1.42 * sy + bob - N.sink) * k, 0) * ANG(N.lean, 0, N.roll)
        local face = torso * ANG(0, N.headTurn, 0)
        local function On(cf, x, y, z) return cf * CF(x * sx * k, y * sy * k, z * sx * k) end

        Put(body, face, k, 2.3 * sx, 2.1 * sy, 2.1 * sx)
        Put(belly, On(torso, 0, -0.52, -0.73), k, 1.55 * sx, 0.9 * sy, 0.45)
        Put(gloss, On(face, -0.55, 0.77, -0.6) * ANG(0.5, 0, 0.55), k, nil, nil, nil, 0.55)
        local wag = math.sin(now * 3 + N.phase) * 0.22 - N.roll
        local outfit = born >= 1 and Wardrobe.current or nil
        if outfit ~= worn then
            HideWear()
            if outfit then
                wears[outfit] = wears[outfit] or WearList(outfit)
                worn = outfit
            end
        end
        if worn then
            for _, w in ipairs(wears[worn]) do
                local base = w.anchor == "torso" and torso or face
                Put(w.o, On(base, w.x, w.y, w.z) * ANG(0, 0, w.rz or 0), k, nil, nil, nil, w.alpha)
            end
        end
        if worn == "santa" or worn == "party" or worn == "crown" then
            for i = 1, 3 do Hide(tuft[i]) end
        else
            Put(tuft[1], On(face, 0, 1.12, 0.05) * ANG(0.25, 0, wag), k)
            Put(tuft[2], On(face, wag * 0.4 + 0.12, 1.42, 0.14) * ANG(0.4, 0, wag * 2 - 0.5), k)
            Put(tuft[3], On(face, wag * 0.8 + 0.32, 1.62, 0.24), k)
        end
        for i = 1, 3 do
            local a = now * 6 + i * math.pi * 2 / 3
            if act.name == "dizzy" then
                Put(stars[i], On(face, math.cos(a) * 1.1, 1.65 + math.sin(a * 2) * 0.1, math.sin(a) * 1.1), k)
            else
                Hide(stars[i])
            end
            if act.name == "petted" then
                local rise = (act.t * 0.9 + i / 3) % 1
                Put(hearts[i], On(face, (i - 2) * 0.8 + math.sin(a) * 0.15, 1.2 + rise * 1.4, 0), k, nil, nil, nil, rise)
            else
                Hide(hearts[i])
            end
        end

        local open = math.max(0.06, N.eye * born * (now < N.blinkUntil and 0.08 or 1))
        for i = 1, 2 do
            local side = i == 1 and -1 or 1
            if N.happy > 0.5 then
                Put(eyes[i], On(face, side * 0.43, 0.3, -0.98) * ANG(0, 0, side * -0.42), k, 0.3, 0.11, 0.2)
                Put(pupils[i], On(face, side * 0.43 + side * -0.19, 0.3, -0.98) * ANG(0, 0, side * 0.42), k, 0.3, 0.11, 0.2, 1)
                Put(glints[i], On(face, side * 0.6, 0.22, -0.98) * ANG(0, 0, side * -0.9), k, 0.24, 0.1, 0.18)
                glints[i].p.Color = eyes[i].p.Color
            else
                glints[i].p.Color = Color3.fromRGB(255, 255, 255)
                local h = 0.68 * open
                Put(eyes[i], On(face, side * 0.43, 0.27, -0.94), k, 0.5 * math.min(1.15, math.max(1, N.eye)), h, 0.26)
                if open > 0.3 then
                    Put(pupils[i], On(face, side * 0.41, 0.25, -1.08), k, 0.2, 0.3 * math.min(1, open), 0.08)
                    Put(glints[i], On(face, side * 0.37, 0.33, -1.13), k)
                else
                    Hide(pupils[i]); Hide(glints[i])
                end
            end
            if math.abs(N.brow) > 0.08 then
                Put(brows[i], On(face, side * 0.43, 0.72 + N.browY, -0.86) * ANG(0, 0, side * N.brow), k)
            else
                Hide(brows[i])
            end
            if N.cheek > 0.1 then
                Put(blush[i], On(face, side * 0.72, -0.1, -0.83) * ANG(0, -side * 0.65, 0), k, nil, nil, nil, 1 - N.cheek * 0.6)
            else
                Hide(blush[i])
            end
        end
        Put(mouth, On(face, 0, -0.27, -1.02), k, N.mw, N.mh, 0.1)
        if N.mh > 0.22 then
            Put(tongue, On(face, 0, -0.27 - N.mh * 0.2, -1.07), k, N.mw * 0.65, N.mh * 0.4, 0.06)
        else
            Hide(tongue)
        end

        local handWorld = {}
        for i = 1, 2 do
            local a = arms[i]
            local side = i == 1 and -1 or 1
            local stiff = (act.name == "eat" or act.name == "pickup" or act.name == "play") and 320 or 150
            a.vel = a.vel + ((hand[i] - a.pos) * stiff - a.vel * (stiff > 200 and 30 or 16)) * dt
            a.pos = a.pos + a.vel * dt
            local from = On(torso, side * 1.0, -0.15, 0).Position
            local to = Local(a.pos + V3(0, bob - N.sink, 0)).Position
            handWorld[i] = to
            local mid = from:Lerp(to, 0.5) + root:VectorToWorldSpace(V3(side * 0.3, -0.25, 0.1) * k)
            for n = 1, 5 do
                local u = n / 6
                local p = from:Lerp(mid, u):Lerp(mid:Lerp(to, u), u)
                if showLimbs then Put(a.seg[n], CF(p), k) else Hide(a.seg[n]) end
            end
            local dir = Unit(to - mid)
            local basis = CFrame.lookAt(to, to + dir)
            Put(a.palm, CF(to), k)
            for n = 1, 3 do
                Put(a.toe[n], basis * CF((n - 2) * 0.19 * k, 0, -0.22 * k), k)
            end

            local leg = legs[i]
            local foothold = Local(foot[i]).Position
            local hip = On(torso, side * 0.5, -0.82, 0).Position
            Put(leg.seg[1], CF(hip:Lerp(foothold, 0.33)), k)
            Put(leg.seg[2], CF(hip:Lerp(foothold, 0.68)), k)
            Put(leg.foot, CF(foothold) * ANG(0, N.yaw + side * -0.16, 0), k)
        end

        if car.state == "dropped" then
            local dir = car.rest and V3(1, 0.08, 0).Unit or V3(math.cos(car.spin), math.sin(car.spin), 0)
            DrawCarrot(car.pos - dir * ((SEGS * SEG_LEN - car.eaten * SEG_LEN) * 0.5), dir, 1)
        elseif car.state == "none" or born < 0.5 then
            HideCarrot()
        else
            local grip = handWorld[2]
            local forward = root:VectorToWorldSpace(V3(0, 0, -1))
            local upward = V3(0, 1, 0)
            local dir, at = Unit(upward + forward * 0.25), 0.55
            if act.name == "eat" then
                local lips = On(face, 0, -0.27, -1.12).Position
                dir = Unit(grip - lips, forward)
                DrawCarrot(lips:Lerp(grip - dir * 0.35, math.clamp((grip - lips).Magnitude - 0.8, 0, 1)), dir, k)
                return
            elseif act.name == "play" then
                local u = math.clamp(((act.t % 1.5) / 1.5 - 0.25) / 0.6, 0, 1)
                if car.state == "air" then
                    grip = grip + V3(0, math.sin(u * math.pi) * 3.4, 0)
                    dir = root:VectorToWorldSpace((ANG(u * math.pi * 4, 0, 0)):VectorToWorldSpace(V3(0, 1, 0)))
                end
            elseif act.name == "inspect" then
                dir = root:VectorToWorldSpace(ANG(0, 0, act.t * 3.4):VectorToWorldSpace(V3(0, 1, 0)))
                at = 0.85
            end
            DrawCarrot(grip - dir * at, dir, k)
        end
    end

    local function Pet()
        if act.name == "morph" or act.name == "dizzy" then return end
        local now = os.clock()
        N.pets = now - N.petAt < 1.2 and N.pets + 1 or 1
        N.petAt = now
        StopMove()
        N.squash = -0.18
        if N.pets >= 5 then
            N.pets = 0
            Start("dizzy", 3.2)
            Say("Chóng mặt quá… @_@", "So dizzy… @_@")
        else
            SetMood("happy", 4)
            Start("petted", 2.4)
            if N.pets == 1 then
                local lines = { { "Hehe, xoa nữa đi~", "Hehe, more~" }, { "Nhột quá!", "That tickles!" }, { "Thích ghê á", "I like that" } }
                local line = lines[math.random(1, #lines)]
                Say(line[1], line[2])
            end
        end
    end

    local inputs = game:GetService("UserInputService")
    local taps, conns = {}, {}
    local function IsTap(input)
        return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
    end
    conns[1] = inputs.InputBegan:Connect(function(input, processed)
        if not processed and IsTap(input) then taps[input] = { p = input.Position, at = os.clock() } end
    end)
    conns[2] = inputs.InputEnded:Connect(function(input)
        local tap = taps[input]
        if not tap then return end
        taps[input] = nil
        local camera = workspace.CurrentCamera
        if not camera or os.clock() - tap.at > 0.35 or (input.Position - tap.p).Magnitude > 14 then return end
        local screen, visible = camera:WorldToScreenPoint(N.pos + V3(0, 1.5, 0))
        if not visible then return end
        local radius = math.max(34, 900 / math.max(1, screen.Z))
        if Vector2.new(input.Position.X - screen.X, input.Position.Y - screen.Y).Magnitude <= radius then Pet() end
    end)

    local CHATTER = {
        { "Hôm nay vui ghê~", "What a nice day~" }, { "Ông chủ đang làm gì đó?", "Whatcha doing?" },
        { "Đói bụng quá à…", "I'm hungry…" }, { "Chạm vào tui đi!", "Tap me!" },
        { "La la la~", "La la la~" }, { "Code xong chưa đó?", "Done coding yet?" },
    }

    local lastWarp = 0
    local self = {}

    function self.Cheer(id)
        if act.name ~= "morph" then
            SetMood("happy", 4)
            StopMove()
            if id == "dance" or id == "wave" or id == "dizzy" then
                Start(id, 3.2)
            else
                Start("happy", 2.4)
            end
        end
    end

    function self.Step(dt, now)
        if not alive then return end
        showLimbs = env.limbs()
        if not model.Parent then
            model.Parent = workspace.CurrentCamera or workspace
        end
        RefreshFilter(now)
        if N.mood ~= "normal" and now >= N.moodUntil then N.mood = "normal" end
        local root = Root()
        if act.name ~= "morph" then
            local lost = N.pos.Y < (workspace.FallenPartsDestroyHeight + 20) or (root and (root.Position - N.pos).Magnitude > 130)
            if lost and root and now - lastWarp > 5 then
                lastWarp = now
                BeginMorph(SpawnPoint())
            else
                Interact(now)
                Locomote(dt, now)
                N.stamina = math.clamp(N.stamina + dt * (N.speed > 10 and -2.2 or (N.speed > 1 and -0.45 or 1.2)), 0, 100)
            end
        end
        UpdateCarrot(dt)
        Think(dt, now)
        Wardrobe.Step(now, env.outfit())
        if Wardrobe.fresh and act.name ~= "morph" then
            local line = Wardrobe.lines[Wardrobe.fresh]
            Wardrobe.fresh = nil
            Say(line[1], line[2])
        end
        if now >= N.chatAt then
            N.chatAt = now + 12 + math.random() * 16
            if talk.t >= talk.dur and (act.name == "idle" or act.name == "walk") then
                local line = CHATTER[math.random(1, #CHATTER)]
                Say(line[1], line[2])
            end
        end
        Draw(dt, now)
        Flush()
        StepBubble(dt, act.name ~= "morph" or act.t > 3.6)
    end

    function self.Destroy()
        if not alive then return end
        alive = false
        move.token = move.token + 1
        for _, c in ipairs(conns) do c:Disconnect() end
        bubbleGui:Destroy()
        ClearMorph()
        model:Destroy()
        table.clear(parts)
        table.clear(cframes)
    end

    RefreshFilter(os.clock())
    BeginMorph(SpawnPoint())
    return self
end
Assistant.CreatePetFX = function(c)
    local env, A, pill, rig = c.env, c.A, c.pill, c.rig
    local Box, At, Face, Say, T, P = c.Box, c.At, c.Face, c.Say, c.T, c.P
    local V2 = Vector2.new
    local WHITE = Color3.new(1, 1, 1)
    local PINK, GOLD, RED = Color3.fromRGB(255, 130, 165), Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 80, 80)
    local SKY, CYAN, SOFT = Color3.fromRGB(150, 205, 255), Color3.fromRGB(70, 235, 255), Color3.fromRGB(196, 204, 224)
    local X = {}

    local cur, curT = nil, 0
    local tgt = { x = 0, y = 0, rot = 0, sx = 1, sy = 1 }
    local pose = { x = 0, y = 0, rot = 0, sx = 1, sy = 1 }
    local drag = V2(0, 0)
    local dragVel = V2(0, 0)
    local press, token, queue, lookAt, lookAtTime = nil, nil, {}, nil, 0
    local lastBase, lastSet, rest, cand, candAt, sized = nil, nil, nil, nil, 0, false
    local dirty, tilted, eyesTurned = false, false, false
    local joy, drowsy, shake, glitch = 60, 0, 0, 0
    local emitAt, rareAt, catchAt, blockTap = 0, os.clock() + 90, 0, 0
    local boops, boopAt, pats, patAt, ignored, seenInteract = 0, 0, 0, 0, false, A.lastInteract

    local shadow = Box(rig, 44, 8, Color3.new(0, 0, 0), 1)
    local glow = Box(rig, 10, 10, Color3.new(0, 0, 0), 2)
    glow.BackgroundTransparency = 1
    local glowLine = Instance.new("UIStroke")
    glowLine.Thickness = 3
    glowLine.Parent = glow

    local ghosts = {}
    for i = 1, 5 do ghosts[i] = Box(rig, 10, 10, SOFT, 2) end
    local trail = {}
    for i = 1, 12 do trail[i] = V2(0, 0) end
    local head, lastCenter = 1, nil

    local parts = {}
    for i = 1, 20 do
        local f = Instance.new("TextLabel")
        f.AnchorPoint = V2(0.5, 0.5)
        f.Size = UDim2.new(0, 16, 0, 16)
        f.BackgroundTransparency = 1
        f.Font = Enum.Font.GothamBold
        f.ZIndex = 24
        f.Visible = false
        f.Parent = rig
        parts[i] = { f = f, life = 0, p = V2(0, 0), v = V2(0, 0) }
    end
    local nextPart = 1
    local center = V2(0, 0)

    local function Emit(symbol, color, count, up)
        for _ = 1, count do
            local q = parts[nextPart]
            nextPart = nextPart % #parts + 1
            q.life = 0.8 + math.random() * 0.4
            q.p = center + V2(math.random(-26, 26), math.random(-6, 10))
            q.v = V2(math.random(-28, 28), up and -math.random(20, 46) or math.random(-40, 40))
            q.f.Text = symbol
            q.f.TextColor3 = color
            q.f.TextSize = math.random(10, 14)
            q.f.Visible = true
        end
    end

    local function Every(now, gap, symbol, color)
        if now < emitAt then return end
        emitAt = now + gap
        Emit(symbol, color, 1, true)
    end

    local function Feel(j)
        joy = math.clamp(joy + j, 0, 100)
        drowsy = math.max(0, drowsy - 25)
    end

    local function Ease(k)
        k = math.clamp(k, 0, 1)
        return k * k * (3 - 2 * k)
    end

    local function Tilt(a)
        eyesTurned = true
        A.leftEye.Rotation = a
        A.rightEye.Rotation = -a
    end

    local function Rest(w, h, t)
        local b = math.sin(t * 2.2) * 1.2
        return V2(8, h + 8 + b), V2(52, h + 8 - b)
    end

    local function Add(id, vi, en, dur, weight, run)
        table.insert(c.BEHAVIORS, {
            id = id, vi = vi, en = en, dur = dur, custom = id ~= "feed",
            weight = function() return weight end, run = run,
        })
    end

    Add("sleep", "Ngủ", "Sleep", 9, 0.25, function(t, w, h, dt)
        local b = math.sin(t * 2)
        local k = Ease(t / 1.2) * Ease((9 - t) / 0.6)
        tgt.rot, tgt.y = 7 * k, 3 * k
        tgt.sx, tgt.sy = 1 + (0.04 + b * 0.02) * k, 1 - (0.06 + b * 0.025) * k
        Face({ closed = 1, eyeW = 9, eyeH = 8, mouthW = 5, mouthH = 2 + math.max(0, b) * 2 }, dt)
        Every(os.clock(), 0.8, "Z", SKY)
        drowsy = math.max(0, drowsy - dt * 12)
        local l, r = Rest(w, h, t * 0.4)
        return l, r, 3, 3
    end)

    Add("shy", "Ngại ngùng", "Shy", 3, 0.2, function(t, w, h, dt)
        tgt.rot = math.sin(t * 4) * 6
        tgt.y = 3
        tgt.sx, tgt.sy = 0.95, 0.95
        Face({ closed = (t % 1.5 > 0.9) and 1 or 0, eyeW = 5, eyeH = 7, mouthW = 5, mouthH = 2, cheek = 1 }, dt)
        Every(os.clock(), 0.6, "♥", PINK)
        return V2(22, h + 6 + math.sin(t * 10)), V2(38, h + 6 - math.sin(t * 10)), 14, 14
    end)

    Add("angry", "Giận dỗi", "Angry", 2.6, 0.1, function(t, w, h, dt)
        local k = Ease((2.6 - t) / 0.5)
        tgt.x = math.sin(t * 40) * 2.5 * k
        tgt.sx, tgt.sy = 1 + 0.07 * k, 1 - 0.04 * k
        Face({ eyeW = 7, eyeH = 5, mouthW = 10, mouthH = 2, cheek = 0.5 }, dt)
        Tilt(20)
        Every(os.clock(), 0.35, "!", RED)
        local f = math.abs(math.sin(t * 14)) * 6
        return V2(0, h - f), V2(60, h - f), 14, 14
    end)

    Add("surprised", "Ngạc nhiên", "Surprised", 1.6, 0.15, function(t, w, h, dt)
        local k = math.sin(math.clamp(t / 0.55, 0, 1) * math.pi)
        tgt.y = -9 * k
        tgt.sx, tgt.sy = 1 - 0.1 * k, 1 + 0.16 * k
        Face({ eyeW = 9, eyeH = 13, mouthW = 7, mouthH = 9, open = 1 }, dt)
        if t < 0.2 then Every(os.clock(), 1, "!", GOLD) end
        return V2(-4, h * 0.4), V2(64, h * 0.4), 3, 3
    end)

    Add("rolling", "Lăn tròn", "Rolling", 2.8, 0.25, function(t, w, h, dt)
        local x = math.sin(Ease(t / 2.8) * math.pi * 2) * 56
        tgt.x, tgt.rot = x, math.deg(x / math.max(h / 2, 1))
        Face({ closed = 1, eyeW = 9, eyeH = 8, mouthW = 10, mouthH = 4 }, dt)
        return V2(14, h - 5), V2(46, h - 5), 3, 3
    end)

    Add("spin", "Xoay 360°", "Spin 360°", 1.4, 0.25, function(t, w, h, dt)
        local k = Ease(t / 1.2)
        tgt.rot = 360 * k
        tgt.y = math.sin(k * math.pi) * 6
        Face({ eyeW = 7, eyeH = 10, mouthW = 10, mouthH = 3 }, dt)
        Every(os.clock(), 0.15, "✦", GOLD)
        return V2(-2, h * 0.5), V2(62, h * 0.5), 3, 3
    end)

    Add("tinyjump", "Nhảy nhỏ", "Tiny jump", 1.2, 0.5, function(t, w, h, dt)
        if t < 0.25 then
            local k = math.sin(t / 0.25 * math.pi / 2)
            tgt.sx, tgt.sy, tgt.y = 1 + 0.14 * k, 1 - 0.16 * k, 2 * k
        elseif t < 0.8 then
            local k = math.sin((t - 0.25) / 0.55 * math.pi)
            tgt.y, tgt.sx, tgt.sy = -10 * k, 1 - 0.08 * k, 1 + 0.12 * k
        else
            local k = math.sin((t - 0.8) / 0.4 * math.pi)
            tgt.sx, tgt.sy = 1 + 0.12 * k, 1 - 0.14 * k
            if not X.landed then X.landed = true shake = 2 end
        end
        Face({ eyeW = 7, eyeH = 10, mouthW = 9, mouthH = 3 }, dt)
        return V2(0, h), V2(60, h), 3, 3
    end)

    Add("pet", "Vuốt ve", "Pet", 2.2, 0, function(t, w, h, dt)
        local b = math.sin(t * 7)
        tgt.rot, tgt.sx, tgt.sy = b * 5, 1.05, 0.94
        Face({ closed = 1, eyeW = 9, eyeH = 8, mouthW = 11, mouthH = 4, cheek = 1 }, dt)
        Every(os.clock(), 0.3, "♥", PINK)
        return V2(16, h + 4 + b * 2), V2(44, h + 4 - b * 2), 14, 14
    end)

    Add("headpat", "Xoa đầu liên hoàn", "Head pat combo", 3, 0, function(t, w, h, dt)
        local b = math.abs(math.sin(t * 9))
        tgt.y, tgt.sx, tgt.sy = b * 4, 1 + b * 0.1, 1 - b * 0.12
        Face({ closed = 1, eyeW = 10, eyeH = 9, mouthW = 13, mouthH = 6, open = 1, cheek = 1 }, dt)
        Every(os.clock(), 0.15, math.random() < 0.5 and "♥" or "★", math.random() < 0.5 and PINK or GOLD)
        return V2(-4, h * 0.3 + b * 8), V2(64, h * 0.3 + b * 8), 3, 3
    end)

    Add("boop", "Chạm mặt", "Boop", 1.1, 0, function(t, w, h, dt)
        local k = math.exp(-t * 4) * math.cos(t * 22)
        tgt.sx, tgt.sy = 1 - 0.18 * k, 1 + 0.16 * k
        Face({ closed = t < 0.5 and 1 or 0, eyeW = 8, eyeH = 9, mouthW = 6, mouthH = 5, cheek = 0.6 }, dt)
        return V2(18, h + 2), V2(42, h + 2), 14, 14
    end)

    Add("tickle", "Cù lét", "Tickle", 2.4, 0, function(t, w, h, dt)
        local b = math.sin(t * 28)
        local k = Ease((2.4 - t) / 0.5)
        tgt.x, tgt.rot = b * 3 * k, math.sin(t * 17) * 12 * k
        tgt.sy = 1 + math.abs(b) * 0.08 * k
        Face({ closed = 1, eyeW = 9, eyeH = 8, mouthW = 13, mouthH = 8, open = 1, cheek = 0.8 }, dt)
        Every(os.clock(), 0.25, "♪", CYAN)
        return V2(6 + b * 6, h + 2), V2(54 - b * 6, h + 2), 14, 14
    end)

    Add("landed", "Tiếp đất", "Landing", 1.4, 0, function(t, w, h, dt)
        local k = math.exp(-t * 3) * math.sin(t * 16)
        tgt.sx, tgt.sy = 1 + 0.2 * k, 1 - 0.2 * k
        Face({ eyeW = 8, eyeH = t < 0.6 and 5 or 10, mouthW = 8, mouthH = 3 }, dt)
        local l, r = Rest(w, h, t)
        return l, r, 3, 3
    end)

    Add("catch", "Bắt con trỏ", "Catch cursor", 1.8, 0, function(t, w, h, dt)
        local aim = V2(30, h + 10)
        if lookAt then
            local d = lookAt - center
            if d.Magnitude > 55 then d = d.Unit * 55 end
            aim = V2(30, h / 2) + d
        end
        tgt.rot = math.clamp((aim.X - 30) * 0.2, -10, 10)
        Face({ eyeW = 8, eyeH = 12, mouthW = 8, mouthH = 4 }, dt)
        return aim - V2(8, 0), aim + V2(8, 0), 14, 14
    end)

    Add("ignored", "Bị bơ", "Ignored", 4, 0, function(t, w, h, dt)
        local away = t > 1.2
        tgt.rot = away and -6 or 0
        tgt.y, tgt.sy = 2, 0.96
        A.leftEye.Rotation = 0
        Face({ eyeW = 6, eyeH = away and 4 or 10, mouthW = 7, mouthH = 2, cheek = away and 0.5 or 0 }, dt)
        Every(os.clock(), 1.1, "…", SOFT)
        return V2(20, h + 2), V2(40, h + 2), 14, 14
    end)

    Add("cosmic", "Nhiễu sóng", "Glitch", 2.4, 0, function(t, w, h, dt)
        glitch = 0.15
        tgt.x = (math.random() < 0.2) and math.random(-7, 7) or 0
        Face({ eyeW = (math.random() < 0.3) and 10 or 6, eyeH = (math.random() < 0.3) and 3 or 10, mouthW = 8, mouthH = 2 }, dt)
        Every(os.clock(), 0.2, "✦", CYAN)
        local l, r = Rest(w, h, t)
        return l, r, 3, 3
    end)

    Add("feed", "Cho ăn cà rốt", "Feed a carrot", 0.1, 0, function(t, w, h)
        if not token then
            token = { off = V2(58, 34), untilAt = os.clock() + 10 }
            Say("Kéo cà rốt cho mình đi!", "Drag the carrot to me!")
        end
        local l, r = Rest(w, h, t)
        return l, r, 3, 3
    end)

    local hit = Instance.new("TextButton")
    hit.AnchorPoint = V2(0.5, 0.5)
    hit.Size = UDim2.new(0, 46, 0, 46)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.ZIndex = 27
    hit.Visible = false
    hit.Parent = rig
    c.jan:Connect(hit.InputBegan, function(input)
        local kind = input.UserInputType
        if not token or (kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1) then return end
        token.input = input
        token.from = V2(input.Position.X, input.Position.Y)
        token.base = token.off
    end)

    local function Play(id)
        A.lastInteract = os.clock()
        seenInteract = A.lastInteract
        ignored = false
        table.clear(queue)
        c.Start(id)
    end

    local function Same(input, other)
        return input == other
            or (other.UserInputType == Enum.UserInputType.MouseButton1
                and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1))
    end

    function X.Down(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
        if press then
            local state = press.input.UserInputState
            if state ~= Enum.UserInputState.End and state ~= Enum.UserInputState.Cancel then
                press = nil
                return
            end
        end
        local p = V2(input.Position.X, input.Position.Y)
        press = { input = input, start = p, last = p.X, dir = 0, turns = 0, at = os.clock(), grabbed = false, done = false }
    end

    function X.Move(input)
        local p = V2(input.Position.X, input.Position.Y)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            lookAt, lookAtTime = p, os.clock()
        end
        if token and token.input and Same(input, token.input) then
            token.off = token.base + (p - token.from)
            return
        end
        if not press or not Same(input, press.input) then return end
        local d = p - press.start
        if press.grabbed then
            drag = d
            return
        end
        local dx = p.X - press.last
        if math.abs(dx) > 5 then
            local dir = dx > 0 and 1 or -1
            if press.dir ~= 0 and dir ~= press.dir then
                press.turns = press.turns + 1
                env.CancelPress()
            end
            press.dir, press.last = dir, p.X
        end
        if press.turns >= 6 and os.clock() - press.at < 1.6 and not press.done then
            press.done = true
            Feel(8)
            Play("tickle")
            Say("Nhột quá!! Haha!", "That tickles!!")
        elseif press.turns == 0 and (math.abs(d.X) > 45 or math.abs(d.Y) > 24) then
            press.grabbed = true
            env.CancelPress()
            Play("surprised")
            Say("Oa, thả ra!", "Whoa, put me down!")
        end
    end

    function X.Up(input)
        if token and token.input and Same(input, token.input) then
            token.input = nil
            if token.off.Magnitude < 34 then
                token = nil
                Feel(18)
                Play("carrot")
            end
            return
        end
        if not press or not Same(input, press.input) then return end
        local q = press
        press = nil
        if q.grabbed then
            blockTap = os.clock() + 0.35
            dragVel = V2(0, 0)
            Play("landed")
            shake = 4
            Emit("★", GOLD, 4)
        elseif q.done then
            blockTap = os.clock() + 0.35
        elseif q.turns >= 2 then
            blockTap = os.clock() + 0.35
            local now = os.clock()
            pats = now - patAt < 5 and pats + 1 or 1
            patAt = now
            Feel(10)
            if pats >= 3 then
                pats = 0
                Play("headpat")
                Say("Thích quá đi~", "I love this~")
            elseif math.random() < T("shyness") * 0.4 then
                Play("shy")
            else
                Play("pet")
                if joy < 30 then Say("Hứ… tha cho đó.", "Hmph… fine.") end
            end
        end
    end

    function X.Tap(taps)
        local now = os.clock()
        if now < blockTap then return true end
        Feel(3)
        table.clear(queue)
        if cur and cur.id == "sleep" then
            Play("surprised")
            Say("Hả?! Ai đó?", "Huh?! Who's there?")
            return true
        end
        local mid = pill.AbsolutePosition.X + pill.AbsoluteSize.X / 2
        local p = X.tapX
        if taps == 1 and p and math.abs(p - mid) < 12 then
            boops = now - boopAt < 5 and boops + 1 or 1
            boopAt = now
            if boops >= 3 then
                boops = 0
                joy = math.max(0, joy - 35)
                Play("angry")
                Say("Đừng chọc nữa!", "Stop poking me!")
            else
                Play("boop")
                Say("Boop!", "Boop!")
            end
            return true
        end
        if taps == 2 then Emit("★", GOLD, 5) end
        return false
    end

    function X.Bias(id)
        if id == "sleep" then return drowsy > 60 and 6 or 0.2 end
        if id == "yawn" then return drowsy > 40 and 3 or 0.6 end
        if id == "angry" or id == "bored" then return joy < 35 and 3 or 0.4 end
        if id == "dance" or id == "happy" or id == "spin" or id == "tinyjump" or id == "rolling" then
            return joy > 70 and 2 or (joy < 35 and 0.3 or 1)
        end
        if id == "shy" then return 0.3 + T("shyness") * 2 end
        return 1
    end

    function X.Rare(now)
        if now < rareAt then return nil end
        rareAt = now + 45
        if math.random() > 0.2 then return nil end
        rareAt = now + 240
        for _, b in ipairs(c.BEHAVIORS) do
            if b.id == "cosmic" then return b end
        end
    end

    function X.Finished(id)
        local nextId = table.remove(queue, 1)
        if nextId then
            c.Start(nextId)
        elseif id == "tinyjump" and joy > 70 and math.random() < 0.35 then
            queue[1] = "dance"
            c.Start("spin")
        elseif id == "carrot" then
            c.Start("tinyjump")
        elseif id == "angry" then
            joy = math.min(100, joy + 15)
        elseif id == "ignored" then
            joy = math.max(0, joy - 12)
        end
    end

    function X.Stop()
        X.landed = false
        if eyesTurned then
            eyesTurned = false
            A.leftEye.Rotation, A.rightEye.Rotation = 0, 0
        end
    end

    local function HideFx()
        shadow.Visible, glow.Visible, hit.Visible = false, false, false
        for _, g in ipairs(ghosts) do g.Visible = false end
        for _, q in ipairs(parts) do q.life = 0 q.f.Visible = false end
    end

    function X.Suspend()
        if not dirty then return end
        dirty, tilted = false, false
        press, token, lastCenter = nil, nil, nil
        table.clear(queue)
        drag, dragVel = V2(0, 0), V2(0, 0)
        pose.x, pose.y, pose.rot, pose.sx, pose.sy = 0, 0, 0, 1, 1
        tgt.x, tgt.y, tgt.rot, tgt.sx, tgt.sy = 0, 0, 0, 1, 1
        shake, glitch = 0, 0
        X.Stop()
        HideFx()
        if pill.Parent then
            pill.Rotation = 0
            if not A.expanded then
                if sized and rest then pill.Size = rest end
                if lastSet and pill.Position == lastSet then pill.Position = lastBase end
            end
        end
        sized, lastSet = false, nil
    end

    function X.Turn(p)
        if math.abs(pose.rot) < 0.5 then return p end
        local a = math.rad(pose.rot)
        local d = p - center
        local cs, sn = math.cos(a), math.sin(a)
        return center + V2(d.X * cs - d.Y * sn, d.X * sn + d.Y * cs)
    end

    function X.Tilted()
        return tilted
    end

    function X.Token(origin, size)
        hit.Visible = token ~= nil
        if not token then return end
        if not token.input and os.clock() > token.untilAt then
            token = nil
            hit.Visible = false
            c.HideCarrot()
            return
        end
        local p = origin + size / 2 + token.off
        At(hit, p)
        c.DrawCarrot(p, -0.9, 0, 1)
    end

    function X.Update(dt, now, origin, size, behavior, t)
        dirty = true
        cur, curT = behavior, t
        center = origin + size / 2

        if A.lastInteract ~= seenInteract then
            seenInteract = A.lastInteract
            ignored = false
        end
        local calm = A.mood == "normal" and not A.ambientMode
        drowsy = math.clamp(drowsy + dt * (now - A.lastInteract > 30 and 0.4 + T("laziness") or -0.5), 0, 100)
        joy = joy + (40 + T("happiness") * 40 - joy) * math.min(1, dt * 0.01)

        if not cur and calm and not press and P.auto then
            if not ignored and now - A.lastInteract > 45 then
                ignored = true
                c.Start("ignored")
            elseif lookAt and now - lookAtTime < 0.3 and now >= catchAt then
                local d = (lookAt - center).Magnitude
                if d > 40 and d < 110 then
                    catchAt = now + 14
                    if math.random() < 0.2 + T("curiosity") * 0.5 then c.Start("catch") end
                end
            end
        end

        local idle = not cur and calm and not press
        if idle then
            tgt.y = math.sin(now * 2.2) * 1.2
            if lookAt and now - lookAtTime < 1.2 and (lookAt - center).Magnitude < 160 then
                tgt.x = math.clamp((lookAt.X - center.X) * 0.05, -5, 5)
                tgt.rot = math.clamp((lookAt.X - center.X) * 0.05, -6, 6)
            end
        end
        local id = cur and cur.id
        if id == "stretch" then
            local k = math.sin(math.clamp(curT / cur.dur, 0, 1) * math.pi)
            tgt.sx, tgt.sy = 1 - 0.08 * k, 1 + 0.18 * k
        elseif id == "dance" then
            tgt.rot = math.sin(curT * 4.5) * 11
            local k = math.abs(math.sin(curT * 9))
            tgt.sx, tgt.sy = 1 + 0.08 * (1 - k), 1 - 0.08 * (1 - k)
            Every(now, 0.25, "♪", CYAN)
            joy = math.min(100, joy + dt * 3)
        elseif id == "hide" then
            Every(now, 0.7, "♥", PINK)
        end

        local s = math.min(1, dt * 16)
        pose.x = pose.x + (tgt.x - pose.x) * s
        pose.y = pose.y + (tgt.y - pose.y) * s
        pose.sx = pose.sx + (tgt.sx - pose.sx) * s
        pose.sy = pose.sy + (tgt.sy - pose.sy) * s
        if id == "spin" or id == "rolling" then
            pose.rot = tgt.rot
        else
            pose.rot = (pose.rot + 180) % 360 - 180
            pose.rot = pose.rot + (tgt.rot - pose.rot) * s
        end
        tgt.x, tgt.y, tgt.rot, tgt.sx, tgt.sy = 0, 0, 0, 1, 1

        if not (press and press.grabbed) then
            dragVel = (dragVel - drag * (170 * dt)) * math.max(0, 1 - 11 * dt)
            drag = drag + dragVel * dt
            if drag.Magnitude < 0.5 and dragVel.Magnitude < 5 then drag, dragVel = V2(0, 0), V2(0, 0) end
        end
        shake = math.max(0, shake - dt * 14)
        local ox = pose.x + drag.X + (math.random() - 0.5) * shake * 2
        local oy = pose.y + drag.Y + (math.random() - 0.5) * shake * 2

        local base = (lastSet and pill.Position == lastSet) and lastBase or pill.Position
        if math.abs(ox) > 0.05 or math.abs(oy) > 0.05 then
            lastBase = base
            lastSet = UDim2.new(base.X.Scale, base.X.Offset + ox, base.Y.Scale, base.Y.Offset + oy)
            pill.Position = lastSet
        elseif lastSet then
            pill.Position = base
            lastSet = nil
        end

        pill.Rotation = math.abs(pose.rot) > 0.1 and pose.rot or 0
        tilted = math.abs(pose.rot) > 4

        if not sized then
            if pill.Size ~= cand then
                cand, candAt = pill.Size, now
            elseif now - candAt > 0.4 then
                rest = cand
            end
        end
        if rest and (math.abs(pose.sx - 1) > 0.004 or math.abs(pose.sy - 1) > 0.004) then
            if sized or pill.Size == rest then
                sized = true
                pill.Size = UDim2.new(rest.X.Scale * pose.sx, rest.X.Offset * pose.sx, rest.Y.Scale * pose.sy, rest.Y.Offset * pose.sy)
            end
        elseif sized then
            sized = false
            pill.Size = rest
        end

        local lift = math.clamp(-oy / 30, -1, 1)
        shadow.Visible = true
        shadow.Size = UDim2.new(0, size.X * (0.75 - lift * 0.3), 0, 7 - lift * 3)
        shadow.BackgroundTransparency = math.clamp(0.72 + lift * 0.2, 0.55, 0.95)
        At(shadow, V2(center.X, origin.Y - oy + size.Y + 15))

        local color = nil
        if id == "angry" then color = RED
        elseif id == "shy" or id == "pet" or id == "headpat" then color = PINK
        elseif id == "spin" or id == "dance" then color = GOLD
        elseif id == "cosmic" then color = CYAN
        elseif id == "sleep" then color = SKY end
        glow.Visible = color ~= nil
        if color then
            glow.Size = UDim2.new(0, size.X + 5, 0, size.Y + 5)
            glow.Rotation = pill.Rotation
            glowLine.Color = color
            glowLine.Transparency = 0.55 + math.sin(now * 6) * 0.2
            At(glow, center)
        end

        local speed = lastCenter and (center - lastCenter).Magnitude / math.max(dt, 0.001) or 0
        lastCenter = center
        head = head % #trail + 1
        trail[head] = center
        glitch = math.max(0, glitch - dt)
        local moving = speed > 90 or id == "spin" or id == "rolling"
        for i, g in ipairs(ghosts) do
            local back = i <= 3 and i * 3 or i - 3
            local show = i <= 3 and moving or speed > 220
            if glitch > 0 and i > 3 then
                g.Visible = math.random() < 0.6
                g.BackgroundColor3 = i == 4 and CYAN or RED
                g.BackgroundTransparency = 0.65
                g.Size = UDim2.new(0, size.X, 0, math.random(3, math.floor(math.max(4, size.Y / 2))))
                At(g, center + V2((i == 4 and -1 or 1) * math.random(3, 9), math.random(-12, 12)))
            else
                g.Visible = show
                if show then
                    g.BackgroundColor3 = SOFT
                    g.BackgroundTransparency = i <= 3 and 0.68 + i * 0.08 or 0.75
                    local shrink = i <= 3 and 1 - i * 0.1 or 0.96
                    g.Size = UDim2.new(0, size.X * shrink, 0, size.Y * shrink)
                    g.Rotation = pill.Rotation
                    At(g, trail[(head - 1 - back) % #trail + 1])
                end
            end
        end

        for _, q in ipairs(parts) do
            if q.life > 0 then
                q.life = q.life - dt
                q.p = q.p + q.v * dt
                q.f.Visible = q.life > 0
                q.f.TextTransparency = math.clamp(1 - q.life * 1.8, 0, 1)
                At(q.f, q.p)
            end
        end
    end

    c.jan:Add(function()
        dirty = true
        X.Suspend()
    end)
    return X
end
Assistant.CreatePet = function(env)
    local A, gui, pill = env.A, env.gui, env.pill
    local jan = A.jan
    local V2 = Vector2.new
    local PET_NAME = "NERO"
    local ACCENT, ACCENT_D = Color3.fromRGB(196, 204, 224), Color3.fromRGB(96, 108, 140)
    local BODY = Color3.fromRGB(7, 8, 12)

    local TRAITS = {
        { "happiness", "Vui vẻ", "Happiness" }, { "curiosity", "Tò mò", "Curiosity" },
        { "playfulness", "Tinh nghịch", "Playfulness" }, { "shyness", "Nhút nhát", "Shyness" },
        { "laziness", "Lười biếng", "Laziness" }, { "energy", "Năng lượng", "Energy" },
        { "friendliness", "Thân thiện", "Friendliness" }, { "mischief", "Láu cá", "Mischievousness" },
    }
    if type(Settings.Pet) ~= "table" then Settings.Pet = {} end
    local P = Settings.Pet
    for _, t in ipairs(TRAITS) do
        if type(P[t[1]]) ~= "number" then P[t[1]] = 50 end
    end
    for _, k in ipairs({ "auto", "limbs", "environment", "outfit" }) do
        if type(P[k]) ~= "boolean" then P[k] = true end
    end
    if type(P.nero3d) ~= "boolean" then P.nero3d = false end
    local function T(name) return math.clamp((P[name] or 50) / 100, 0, 1) end
    local function VI() return Settings.Language == "vi" end

    local function Box(parent, w, h, color, z, round)
        local f = New("Frame", {
            AnchorPoint = V2(0.5, 0.5), Size = UDim2.new(0, w, 0, h),
            BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z, Visible = false,
        }, parent)
        if round ~= false then Corner(f, UDim.new(1, 0)) end
        return f
    end
    local function At(f, p) f.Position = UDim2.new(0, p.X, 0, p.Y) end

    local function Spring(s, target, dt, k, d)
        s.v = s.v + ((target - s.p) * k - s.v * d) * dt
        s.p = s.p + s.v * dt
    end

    local ARM_FILL, ARM_LINE = Color3.fromRGB(30, 33, 43), Color3.fromRGB(88, 94, 112)
    local ARM_TIP = Color3.fromRGB(46, 50, 64)

    local function MakeLimb(parent, z, isHand)
        local L = { s = { p = V2(0, 0), v = V2(0, 0) }, ang = math.pi / 2, av = 0, spread = 1, parts = {} }
        local function Dot(color)
            local f = Box(parent, 4, 4, color, z)
            table.insert(L.parts, f)
            return f
        end
        local bone, toes = {}, {}
        for i = 1, 11 do bone[i] = { Dot(ARM_LINE), Dot(ARM_FILL) } end
        local palm = { Dot(ARM_LINE), Dot(ARM_TIP) }
        if isHand then
            for i = 1, 3 do toes[i] = { Dot(ARM_LINE), Dot(ARM_TIP) } end
        end
        local function Put(pair, p, size, zi)
            for n = 1, 2 do
                local f, d = pair[n], (n == 1) and size + 1.6 or size
                f.Visible = true
                f.Size = UDim2.new(0, d, 0, d)
                f.ZIndex = zi + n - 1
                At(f, p)
            end
        end
        function L.Draw(root, tip, visible, front, bend, dt)
            if not visible then L.Hide() return end
            local zi = front or z
            local d = tip - root
            local len = math.max(d.Magnitude, 0.01)
            local normal = V2(-d.Y, d.X) / len
            local side = (normal.Y >= 0) and 1 or -1
            local ctrl = root + d * 0.5 + normal * (side * math.max(0, 16 - len) * 0.25) + (bend or V2(0, 0))
            for i = 1, 11 do
                local k = (i - 1) / 10
                local p = root * (1 - k) ^ 2 + ctrl * (2 * k * (1 - k)) + tip * k ^ 2
                Put(bone[i], p, 5.4 - 2 * k, zi)
            end
            local out = tip - ctrl
            local want = math.atan2(out.Y, out.X)
            if dt then
                local diff = (want - L.ang + math.pi) % (2 * math.pi) - math.pi
                L.av = L.av + (diff * 150 - L.av * 13) * dt
                L.ang = L.ang + L.av * dt
            else
                L.ang = want
            end
            local dir = V2(math.cos(L.ang), math.sin(L.ang))
            if isHand then
                for i, toe in ipairs(toes) do
                    local a = L.ang + (i - 2) * 0.68 * L.spread
                    Put(toe, tip + dir * 1.2 + V2(math.cos(a), math.sin(a)) * 3.8, 3, zi)
                end
                Put(palm, tip, 6.6, zi)
            else
                Put(palm, tip, 5.5, zi)
            end
        end
        function L.Hide()
            for _, f in ipairs(L.parts) do f.Visible = false end
        end
        function L.Destroy()
            for _, f in ipairs(L.parts) do f:Destroy() end
        end
        return L
    end

    local rig = New("Frame", { Name = "NERO_Rig", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 4 }, gui)
    local armL, armR = MakeLimb(rig, 3, true), MakeLimb(rig, 3, true)

    local tissue = Box(rig, 13, 11, Color3.fromRGB(245, 248, 255), 18, false)
    Corner(tissue, UDim.new(0, 3))
    local torch = Box(rig, 14, 7, Color3.fromRGB(150, 160, 180), 17)
    local beam = Box(rig, 30, 30, Color3.fromRGB(255, 238, 150), 16)
    local props = { tissue, torch, beam }
    local function HideProps() for _, p in ipairs(props) do p.Visible = false end end

    local CAR_LEN = 24
    local CAR_LINE = Color3.fromRGB(150, 66, 18)
    local carrotSegs, carrotMarks, leaves = {}, {}, {}
    local function CarBox(color, z, w, h) return Box(rig, w or 4, h or 4, color, z) end
    for i = 1, 17 do
        local k = (i - 1) / 16
        carrotSegs[i] = {
            s = k * CAR_LEN,
            d = 2.4 + 8.6 * math.sin(math.min(k / 0.82, 1) * math.pi / 2) - math.max(0, k - 0.82) * 9,
            line = CarBox(CAR_LINE, 16),
            body = CarBox(Color3.fromRGB(232, 108, 28):Lerp(Color3.fromRGB(255, 152, 46), k), 17),
            light = CarBox(Color3.fromRGB(255, 190, 100), 18),
        }
    end
    for i, s in ipairs({ 8, 13, 18 }) do carrotMarks[i] = { s = s, f = CarBox(Color3.fromRGB(196, 82, 22), 19, 5, 1.4) } end
    local LEAF_SHAPE = { { 1.5, 2.4 }, { 3.4, 4.2 }, { 5.6, 5.2 }, { 7.8, 4 }, { 9.6, 2.2 } }
    for i, a in ipairs({ -0.62, 0.05, 0.66 }) do
        local l = { a = a, blade = {}, vein = CarBox(Color3.fromRGB(170, 226, 140), 19, 7, 1) }
        local col = (i == 2) and Color3.fromRGB(104, 196, 98) or Color3.fromRGB(64, 156, 82)
        for n = 1, #LEAF_SHAPE do l.blade[n] = CarBox(col, 18) end
        leaves[i] = l
    end
    local flesh = CarBox(Color3.fromRGB(255, 205, 128), 19)
    local lipA, lipB = CarBox(Color3.fromRGB(255, 146, 44), 20), CarBox(Color3.fromRGB(240, 122, 34), 20)
    local grip = CarBox(ARM_TIP, 22, 6, 5)
    Stroke(grip, ARM_LINE, 0.8, 0)

    local function HideCarrot()
        for _, g in ipairs(carrotSegs) do g.line.Visible = false; g.body.Visible = false; g.light.Visible = false end
        for _, m in ipairs(carrotMarks) do m.f.Visible = false end
        for _, l in ipairs(leaves) do
            for _, f in ipairs(l.blade) do f.Visible = false end
            l.vein.Visible = false
        end
        flesh.Visible = false; lipA.Visible = false; lipB.Visible = false; grip.Visible = false
    end

    local function Disc(f, p, d)
        f.Visible = true
        f.Size = UDim2.new(0, d, 0, d)
        At(f, p)
    end

    local function DrawCarrot(hold, ang, cut, scale)
        HideCarrot()
        local dir = V2(math.cos(ang), math.sin(ang))
        local n = V2(dir.Y, -dir.X)
        if n.Y > 0 then n = n * -1 end
        local tail = hold - dir * (19 * scale)
        local first = nil
        if cut < CAR_LEN then
            for _, g in ipairs(carrotSegs) do
                if g.s >= cut then
                    first = first or g
                    local p, d = tail + dir * (g.s * scale), g.d * scale
                    Disc(g.line, p, d + 1.6)
                    Disc(g.body, p, d)
                    if g.d > 4.5 then Disc(g.light, p + n * (d * 0.22), d * 0.28) end
                end
            end
            for _, m in ipairs(carrotMarks) do
                if m.s > cut + 2 then
                    m.f.Visible = true
                    m.f.Rotation = math.deg(ang) + 90
                    At(m.f, tail + dir * (m.s * scale) - n * (2 * scale))
                end
            end
            if cut > 0 and first then
                local p, d = tail + dir * (first.s * scale), first.d * scale
                Disc(flesh, p, d * 0.85)
                Disc(lipA, p - dir * 1.5 + n * (d * 0.34), d * 0.42)
                Disc(lipB, p - dir * 1.5 - n * (d * 0.34), d * 0.42)
            end
        end
        local top = tail + dir * (CAR_LEN * scale)
        for _, l in ipairs(leaves) do
            local a = ang + l.a + math.sin(os.clock() * 5 + l.a * 4) * 0.08
            local v = V2(math.cos(a), math.sin(a))
            for n, shape in ipairs(LEAF_SHAPE) do
                Disc(l.blade[n], top + v * (shape[1] * scale), shape[2] * scale)
            end
            l.vein.Visible = true
            l.vein.Rotation = math.deg(a)
            At(l.vein, top + v * (5 * scale))
        end
        if cut < CAR_LEN then
            grip.Visible = true
            At(grip, hold + V2(0, 1))
        end
    end

    local inner = Box(A.mouth, 1, 1, Color3.fromRGB(34, 16, 20), 9)
    inner.Position = UDim2.new(0.5, 0, 0.5, 0)
    local tongue = Box(inner, 4, 2, Color3.fromRGB(188, 104, 108), 10)
    tongue.Position = UDim2.new(0.5, 0, 1, -1)
    local cres = {}
    for i, eye in ipairs({ A.leftEye, A.rightEye }) do
        cres[i] = Box(eye, 10, 9, BODY, 9)
    end
    local faceUsed = false
    local face = { eyeW = 6, eyeH = 10, mouthW = 8, mouthH = 2, closed = 0, open = 0 }

    local function Face(want, dt)
        faceUsed = true
        local k = math.min(1, dt * 18)
        for key, v in pairs(face) do face[key] = v + ((want[key] or 0) - v) * k end
        local shut = face.closed > 0.5
        for i, eye in ipairs({ A.leftEye, A.rightEye }) do
            eye.Size = UDim2.new(0, shut and 9 or face.eyeW, 0, shut and 8 or face.eyeH)
            eye.Position = UDim2.new(0, i == 1 and 14 or 32, 0.5, 0)
            eye.Rotation = 0
            eye.BackgroundColor3 = WHITE
            eye.BackgroundTransparency = 0.05
            cres[i].Visible = shut
            cres[i].Position = UDim2.new(0.5, 0, 0.5, 3)
        end
        A.leftLid.Size = UDim2.new(1, 2, 0, 0)
        A.rightLid.Size = UDim2.new(1, 2, 0, 0)
        local chew = want.chew or 0
        A.mouth.Size = UDim2.new(0, face.mouthW, 0, face.mouthH)
        A.mouth.Position = UDim2.new(0, 22 + chew * 1.4, 0.5, 8 + math.abs(chew) * 0.6)
        A.mouth.Rotation = chew * 9
        A.mouth.BackgroundTransparency = 0.05
        A.mouth.BackgroundColor3 = WHITE
        inner.Visible = face.open > 0.35
        inner.Size = UDim2.new(1, -3, 1, -3)
        local cheek = want.cheek or 0
        for i, b in ipairs({ A.blushL, A.blushR }) do
            local puff = 1 + math.max(0, (i == 1 and chew or -chew)) * 0.45
            b.Visible = cheek > 0
            b.BackgroundTransparency = 1 - cheek * 0.45
            b.Size = UDim2.new(0, 7 * puff, 0, 4 * puff)
            b.Position = UDim2.new(0, i == 1 and 5 or 34, 0.5, 3)
        end
    end

    local function ResetFace()
        if not faceUsed then return end
        faceUsed = false
        for i = 1, 2 do cres[i].Visible = false end
        inner.Visible = false
        A.blushL.Visible = false; A.blushR.Visible = false
        A.blushL.BackgroundTransparency = 0.35; A.blushR.BackgroundTransparency = 0.35
        A.blushL.Size = UDim2.new(0, 7, 0, 4); A.blushR.Size = UDim2.new(0, 7, 0, 4)
        A.blushL.Position = UDim2.new(0, 6, 0.5, 3); A.blushR.Position = UDim2.new(0, 34, 0.5, 3)
        if not A.expanded then
            env.Expr((A.mood ~= "normal" and A.mood) or A.ambientMode or "normal")
        end
    end

    local crumbs = {}
    for i = 1, 8 do crumbs[i] = { f = Box(rig, 3, 3, Color3.fromRGB(255, 156, 60), 23), life = 0 } end
    local heart = New("TextLabel", {
        Size = UDim2.new(0, 14, 0, 14), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1,
        Text = "♥", TextColor3 = Color3.fromRGB(215, 220, 232), Font = Enum.Font.GothamBold,
        TextSize = 12, Visible = false, ZIndex = 23,
    }, rig)
    local function Burst(p)
        for _, c in ipairs(crumbs) do
            c.life, c.p = 0.45 + math.random() * 0.2, p
            c.v = V2(math.random(-45, 45), math.random(-55, 5))
        end
    end
    local function StepCrumbs(dt)
        for _, c in ipairs(crumbs) do
            if c.life > 0 then
                c.life = c.life - dt
                c.v = c.v + V2(0, 220 * dt)
                c.p = c.p + c.v * dt
                c.f.Visible = c.life > 0
                c.f.BackgroundTransparency = math.clamp(1 - c.life * 3, 0, 1)
                At(c.f, c.p)
            end
        end
    end

    local function Origin()
        return pill.AbsolutePosition - gui.AbsolutePosition, pill.AbsoluteSize
    end

    local origin0, frameDt = V2(0, 0), 1 / 60
    local eyeShift, lookAt, lookUntil = V2(0, 0), nil, 0
    local cur, curT, curData = nil, 0, {}
    local nextAt, history = os.clock() + 6, {}
    local envState, envPending, envSince, envCheckAt, envT = "normal", "normal", 0, 0, 0
    local split, fingers = nil, {}

    local function Say(vi, en) env.Say(VI() and vi or en) end
    local function CanExpr() return not A.ambientMode and A.mood == "normal" end

    local function Rest(w, h, t)
        local b = math.sin(t * 2.2) * 1.2
        return V2(8, h + 8 + b), V2(52, h + 8 - b)
    end
    local BEHAVIORS = {
        { id = "wave", vi = "Vẫy tay", en = "Wave", dur = 2.6, expr = "happy",
          weight = function() return 0.3 + T("friendliness") * 2 end,
          run = function(t, w, h)
              local l = Rest(w, h, t)
              return l, V2(66 + math.sin(t * 11) * 5, h - 1 + math.cos(t * 22) * 1.5), 3, 14
          end },
        { id = "scratch", vi = "Gãi mông", en = "Butt scratch", dur = 2.8, expr = "relaxed",
          weight = function() return 0.4 + T("mischief") end,
          run = function(t, w, h)
              local l = Rest(w, h, t)
              return l, V2(68 + math.sin(t * 24) * 3, h - 3), 3, 3
          end },
        { id = "sneeze", vi = "Hắt xì", en = "Sneeze", dur = 4.2,
          weight = function() return 0.6 end,
          run = function(t, w, h)
              local l, r = Rest(w, h, t)
              if t < 0.9 then
                  env.Scale(1 + t * 0.07)
              elseif t < 1.2 then
                  env.Scale(0.9)
                  if not curData.said then curData.said = true; Say("Hắt xì!", "Achoo!") end
              else
                  env.Scale(1)
                  if t < 3.5 then
                      local wipe = (t > 1.8 and t < 3) and math.sin(t * 13) * 7 or 0
                      r = (t < 1.6) and V2(62, h + 4) or V2(36 + wipe * 0.6, h - 4)
                      tissue.Visible = true
                      curData.tissueAt = "r"
                  else
                      tissue.Visible = false
                  end
              end
              return l, r, 3, (t > 1.6 and t < 3.5) and 14 or 3
          end },
        { id = "carrot", vi = "Ăn cà rốt", en = "Eat a carrot", dur = 10, custom = true,
          weight = function() return 0.7 end,
          run = function(t, w, h, dt)
              local l, r = Rest(w, h, t)
              local rz = 14
              local want = { eyeW = 6, eyeH = 10, mouthW = 9, mouthH = 2 }
              local mouth = V2(33, h / 2 + 10)
              local ang, cutLen, scale, show, hold = 0.62, 0, 1, false, nil
              local function Ease(k) k = math.clamp(k, 0, 1); return k * k * (3 - 2 * k) end
              if t < 1.2 then
                  if t < 0.8 then
                      eyeShift = V2(math.sin(t * 8) * 4, 0)
                  else
                      want.eyeW, want.eyeH, want.mouthW, want.mouthH = 8, 11, 11, 4
                      env.Scale(1 + math.sin((t - 0.8) / 0.4 * math.pi) * 0.07)
                  end
              elseif t < 2.4 then
                  local k = Ease((t - 1.2) / 0.45)
                  r = r:Lerp(V2(60 + math.sin(t * 17) * 3 * k, h * 0.5 + math.cos(t * 13) * 2), k)
                  rz = 3
                  eyeShift = V2(3, 1)
                  want.mouthW, want.mouthH = 5, 4
              elseif t < 3.0 then
                  local k = Ease((t - 2.4) / 0.6)
                  r = V2(60, h * 0.5):Lerp(V2(56, h + 8), k)
                  show, ang, scale = true, -1.35 + 2.75 * (1 - k), 0.35 + 0.65 * k
                  rz = k < 0.35 and 3 or 14
                  eyeShift = V2(3, 2)
                  want.eyeW, want.eyeH, want.mouthH = 8, 11, 3
              elseif t < 3.8 then
                  r = V2(56, h + 8 + math.sin(t * 9) * 1.5)
                  show, ang = true, -1.35 + math.sin(t * 7) * 0.08
                  eyeShift = V2(3, 2)
                  want = { eyeW = 9, eyeH = 11, mouthW = 12, mouthH = 4, cheek = 0.6 }
              elseif t < 7.9 then
                  local n = math.min(math.floor((t - 3.8) / 1.366) + 1, 3)
                  local u = ((t - 3.8) % 1.366) / 1.366
                  local before = ({ 0, 6, 12 })[n]
                  local after = ({ 6, 12, CAR_LEN })[n]
                  cutLen = (u < 0.34) and before or after
                  show = true
                  local dir = V2(math.cos(ang), math.sin(ang))
                  local atMouth = mouth + dir * math.max(2, 19 - before)
                  local back = V2(52, h + 9)
                  local k = (u < 0.3) and Ease(u / 0.3) or ((u < 0.42) and 1 or 1 - Ease((u - 0.42) / 0.2))
                  hold = back:Lerp(atMouth, k)
                  if n == 1 and u < 0.3 then ang = -1.35 + (0.62 + 1.35) * Ease(u / 0.3) end
                  r = hold
                  eyeShift = V2(2 * (1 - k), 2)
                  if u < 0.34 then
                      local o = Ease(u / 0.22)
                      want = { eyeW = 8, eyeH = 10, mouthW = 9 + o * 2, mouthH = 2 + o * 8, open = o, cheek = 0.4 }
                  else
                      if curData.bite ~= n then
                          curData.bite = n
                          Burst(origin0 + mouth + V2(3, 2))
                      end
                      local chew = (u > 0.46) and math.sin((u - 0.46) * 34) or 0
                      want = { eyeW = 8, eyeH = 4, mouthW = 8 + math.abs(chew) * 2, mouthH = 2.5 + math.abs(chew) * 2,
                          chew = chew, cheek = 0.85, closed = (n >= 2 and u > 0.55) and 1 or 0 }
                      env.Scale(1 + (u < 0.45 and -0.04 or math.abs(chew) * 0.018))
                  end
              else
                  local k = Ease((t - 7.9) / 0.4)
                  local pat = math.sin(t * 9) * 2.5
                  l = l:Lerp(V2(20 - pat, h + 3), k)
                  r = r:Lerp(V2(42 + pat, h + 3), k)
                  want = { closed = 1, eyeW = 9, eyeH = 8, mouthW = 11, mouthH = 4, cheek = 1 }
                  env.Scale(1 + math.sin(math.clamp((t - 7.9) / 1.2, 0, 1) * math.pi) * 0.06)
                  local rise = math.clamp((t - 8.3) / 1.5, 0, 1)
                  heart.Visible = t > 8.3
                  heart.TextTransparency = rise * rise
                  At(heart, origin0 + V2(56 + math.sin(t * 5) * 3, h + 6 - rise * 12))
                  if not curData.said then curData.said = true; Say("Ngon quá~", "Yummy~") end
              end
              Face(want, dt)
              curData.carrot = show and { hold = hold, ang = ang, cut = cutLen, scale = scale } or nil
              return l, r, 3, rz
          end },
        { id = "look", vi = "Ngó quanh", en = "Look around", dur = 3.2,
          weight = function() return 0.2 + T("curiosity") * 3 end,
          run = function(t, w, h)
              eyeShift = V2(math.sin(t * 2.6) * 5, math.sin(t * 1.3) * 2)
              local l, r = Rest(w, h, t)
              return l, r, 3, 3
          end },
        { id = "yawn", vi = "Ngáp", en = "Yawn", dur = 3.4, expr = "sleepy",
          weight = function() return 0.1 + T("laziness") * 3 end,
          run = function(t, w, h)
              local l = Rest(w, h, t)
              env.Scale(1 + math.sin(math.min(t / 3.4, 1) * math.pi) * 0.05)
              return l, V2(40 + math.sin(t * 6) * 2, h - 2), 3, 14
          end },
        { id = "stretch", vi = "Vươn vai", en = "Stretch", dur = 2.8, expr = "relaxed",
          weight = function() return 0.3 + T("energy") + T("laziness") end,
          run = function(t, w, h)
              local k = math.sin(math.min(t / 2.8, 1) * math.pi)
              env.Scale(1 + k * 0.08)
              return V2(8 - k * 18, h + 8 - k * 14), V2(52 + k * 22, h + 8 - k * 6), 3, 3
          end },
        { id = "hands", vi = "Nghịch tay", en = "Play with hands", dur = 3.6,
          weight = function() return 0.3 + T("playfulness") * 2 end,
          run = function(t, w, h)
              local c = V2(30, h + 10)
              local o = V2(math.cos(t * 7) * 8, math.sin(t * 7) * 5)
              eyeShift = V2(3, 2)
              return c + o, c - o, 14, 14
          end },
        { id = "bored", vi = "Buồn chán", en = "Bored", dur = 3.8, expr = "relaxed",
          weight = function()
              return (os.clock() - A.lastInteract > 40) and (0.5 + T("laziness") * 2) or 0
          end,
          run = function(t, w, h)
              local l = Rest(w, h, t)
              if not curData.said then curData.said = true; Say("Chán quá à…", "So bored…") end
              eyeShift = V2(math.sin(t) * 3, 2)
              return l, V2(44, h + (math.sin(t * 9) > 0.6 and 3 or 0)), 3, 14
          end },
        { id = "happy", vi = "Mừng rỡ", en = "Happy clap", dur = 2, expr = "happy",
          weight = function() return T("happiness") * 1.5 end,
          run = function(t, w, h)
              local gap = math.abs(math.sin(t * 12)) * 12
              env.Scale(1 + math.abs(math.sin(t * 8)) * 0.05)
              return V2(27 - gap, h + 10), V2(33 + gap, h + 10), 14, 14
          end },
        { id = "hide", vi = "Che mặt mắc cỡ", en = "Hide shyly", dur = 2.8,
          weight = function() return T("shyness") * 2.5 end,
          run = function(t, w, h)
              local peek = (t > 1.5 and t < 2.3) and 7 or 0
              return V2(20 - peek, h - 2), V2(40 + peek, h - 2), 14, 14
          end },
        { id = "tease", vi = "Trêu chọc", en = "Tease", dur = 2.8, expr = "clumsy",
          weight = function() return T("mischief") * 2.5 end,
          run = function(t, w, h)
              local f = math.sin(t * 14) * 5
              if not curData.said then curData.said = true; Say("Lêu lêu!", "Nyeh nyeh!") end
              return V2(-4, h * 0.7 + f), V2(66, h * 0.7 - f), 3, 3
          end },
        { id = "dance", vi = "Nhảy múa", en = "Dance", dur = 3.6, expr = "happy",
          weight = function() return 0.3 + T("playfulness") * 1.5 end,
          run = function(t, w, h)
              local beat = math.sin(t * 9)
              pill.Position = UDim2.new(0.5, math.sin(t * 4.5) * 14, 0, 10 + math.abs(beat) * 6)
              env.Scale(1 + math.abs(beat) * 0.05)
              return V2(-4, h * 0.6 + beat * 12), V2(64, h * 0.6 - beat * 12), 3, 3
          end },
        { id = "jelly", vi = "Nhún như thạch", en = "Jelly bounce", dur = 2.4,
          weight = function() return 0.3 + T("energy") end,
          run = function(t, w, h)
              local fade = 1 - t / 2.4
              local wave = math.sin(t * 15) * fade
              env.Scale(1 + wave * 0.16)
              pill.Position = UDim2.new(0.5, 0, 0, 10 + math.abs(wave) * 10)
              local l, r = Rest(w, h, t)
              return l - V2(wave * 10, 0), r + V2(wave * 10, 0), 3, 3
          end },
        { id = "dizzy", vi = "Chóng mặt", en = "Dizzy", dur = 3,
          weight = function() return 0 end,
          run = function(t, w, h)
              if not curData.said then curData.said = true; Say("Chóng mặt quá… @_@", "So dizzy… @_@") end
              eyeShift = V2(math.cos(t * 12) * 5, math.sin(t * 12) * 3)
              pill.Position = UDim2.new(0.5, math.sin(t * 7) * 9 * (1 - t / 3), 0, 10)
              local l, r = Rest(w, h, t)
              return l + V2(math.sin(t * 7) * 8, -8), r + V2(math.sin(t * 7) * 8, -8), 3, 3
          end },
    }

    local X

    local function StopBehavior()
        if not cur then return end
        X.Stop()
        local hadExpr = cur.expr
        cur, curData = nil, {}
        HideProps()
        HideCarrot()
        ResetFace()
        heart.Visible = false
        env.Scale(1)
        pill.Position = UDim2.new(0.5, 0, 0, 10)
        eyeShift = V2(0, 0)
        if hadExpr and CanExpr() and not A.expanded then env.Expr("normal") end
        local gap = 12 - T("playfulness") * 6 - T("energy") * 3 + T("laziness") * 2
        nextAt = os.clock() + gap * (0.6 + math.random() * 0.9)
    end

    local function StartBehavior(b)
        StopBehavior()
        cur, curT, curData = b, 0, {}
        if b.custom then
            env.ClearAmbient()
            face = { eyeW = 6, eyeH = 10, mouthW = 8, mouthH = 2, closed = 0, open = 0 }
        end
        table.insert(history, b.id)
        if #history > 3 then table.remove(history, 1) end
        if b.expr and CanExpr() then env.Expr(b.expr) end
    end

    local function PickBehavior()
        local list, total = {}, 0
        for _, b in ipairs(BEHAVIORS) do
            if not table.find(history, b.id) then
                local w = b.weight() * X.Bias(b.id)
                if w > 0 then total = total + w; table.insert(list, { b, total }) end
            end
        end
        local roll = math.random() * total
        for _, e in ipairs(list) do
            if roll <= e[2] then return e[1] end
        end
    end

    local function FindBehavior(id)
        for _, b in ipairs(BEHAVIORS) do
            if b.id == id then return b end
        end
    end

    X = Assistant.CreatePetFX({
        env = env, A = A, pill = pill, rig = rig, jan = jan, P = P, T = T,
        Box = Box, At = At, Face = Face, Say = Say, BEHAVIORS = BEHAVIORS,
        DrawCarrot = DrawCarrot, HideCarrot = HideCarrot,
        Start = function(id)
            local b = FindBehavior(id)
            if b and pill.Parent and not A.expanded and not split and not A.nero3d then StartBehavior(b) end
        end,
    })

    local Lighting = game:GetService("Lighting")
    local function Lum(c) return c.R * 0.3 + c.G * 0.59 + c.B * 0.11 end
    local function LightScore()
        local amb = math.max(Lum(Lighting.Ambient), Lum(Lighting.OutdoorAmbient))
        local clock = Lighting.ClockTime
        local day = math.clamp(math.min(clock - 5.5, 18.5 - clock), 0, 1)
        return amb * 0.5 + day * math.clamp(Lighting.Brightness, 0, 3) / 3 * 0.7 + Lighting.ExposureCompensation * 0.15
    end

    local function UpdateEnvironment(now)
        if now < envCheckAt then return end
        envCheckAt = now + 0.5
        local want = "normal"
        if P.environment then
            local s = LightScore()
            if s < 0.3 or (envState == "dark" and s < 0.36) then want = "dark" end
        end
        if want ~= envPending then envPending, envSince = want, now end
        if envPending ~= envState and now - envSince >= 1.5 then
            envState, envT = envPending, 0
            pill.Position = UDim2.new(0.5, 0, 0, 10)
            StopBehavior()
            HideProps()
            if envState == "dark" then Say("Tối quá… sợ!", "So dark… eek!") end
        end
    end

    local function FloorY(h) return gui.AbsoluteSize.Y - h - 16 end
    local function EaseOutCubic(k) k = math.clamp(k, 0, 1); local inv = 1 - k; return 1 - inv * inv * inv end
    local function EaseOutBack(k)
        k = math.clamp(k, 0, 1)
        local c1 = 1.70158
        local c3 = c1 + 1
        return 1 + c3 * ((k - 1) ^ 3) + c1 * ((k - 1) ^ 2)
    end
    local function ClampV2(v, maxLen)
        if v.Magnitude > maxLen then return v.Unit * maxLen end
        return v
    end
    local function BodyPoint(H, center, lx, ly)
        local sx, sy = H.scaleX or 1, H.scaleY or 1
        local px, py = lx * sx, ly * sy
        local r = math.rad(H.rot or 0)
        local cr, sr = math.cos(r), math.sin(r)
        return center + V2(px * cr - py * sr, px * sr + py * cr)
    end

    local PAIN_COL = Color3.fromRGB(255, 86, 102)
    local TEAR_COL = Color3.fromRGB(115, 210, 255)
    local STAR_COL = Color3.fromRGB(255, 232, 128)

    local fxDots = {}
    for i = 1, 14 do
        fxDots[i] = {
            f = Box(rig, 4, 4, PAIN_COL, 29),
            life = 0, maxLife = 0.4, p = V2(0, 0), v = V2(0, 0), grav = 280,
        }
    end
    local function SpawnFx(pos, count, color, speed, grav)
        local spawned = 0
        for _, d in ipairs(fxDots) do
            if d.life <= 0 then
                spawned = spawned + 1
                local ang = math.random() * math.pi * 2
                local spd = speed * (0.45 + math.random() * 0.75)
                d.life = 0.28 + math.random() * 0.28
                d.maxLife = d.life
                d.p = pos
                d.v = V2(math.cos(ang) * spd, math.sin(ang) * spd - 35)
                d.grav = grav or 280
                d.f.BackgroundColor3 = color
                local sz = 2.5 + math.random() * 2.5
                d.f.Size = UDim2.new(0, sz, 0, sz)
                d.f.Visible = true
                if spawned >= count then break end
            end
        end
    end
    local function StepFx(dt)
        for _, d in ipairs(fxDots) do
            if d.life > 0 then
                d.life = d.life - dt
                if d.life <= 0 then
                    d.f.Visible = false
                else
                    d.v = d.v + V2(0, d.grav * dt)
                    d.p = d.p + d.v * dt
                    local a = math.clamp(d.life / d.maxLife, 0, 1)
                    d.f.BackgroundTransparency = 1 - a
                    At(d.f, d.p)
                end
            end
        end
    end

    local Goo = {}
    do
        local FILL = BODY
        local LINE = WHITE:Lerp(BODY, 0.65)
        local function Strand(count)
            local S = { n = count, line = {}, fill = {} }
            for i = 1, count do
                S.line[i] = Box(rig, 4, 4, LINE, 18)
                S.fill[i] = Box(rig, 4, 4, FILL, 22)
            end
            function S.Hide()
                for i = 1, S.n do S.line[i].Visible = false; S.fill[i].Visible = false end
            end
            function S.Draw(a, b, ra, rm, rb, sag, wob)
                local prev = a
                for i = 1, S.n do
                    local u = i / S.n
                    local d = b - a
                    local normal = d.Magnitude > 0.1 and V2(-d.Y, d.X).Unit or V2(0, 1)
                    local wave = math.sin(u * math.pi)
                    local p = a:Lerp(b, u) + V2(0, sag * wave) + normal * (math.sin(u * 9 + os.clock() * 14) * wob * wave)
                    local mu = (i - 0.5) / S.n
                    local edge = math.abs(2 * mu - 1) ^ 2.4
                    local r = rm + ((mu < 0.5 and ra or rb) - rm) * edge
                    local seg = p - prev
                    local mid = (p + prev) * 0.5
                    local rot = math.deg(math.atan2(seg.Y, seg.X))
                    for n, f in ipairs({ S.line[i], S.fill[i] }) do
                        local th = r * 2 + (n == 1 and 2.4 or 0)
                        f.Visible = true
                        f.Size = UDim2.new(0, seg.Magnitude + th, 0, th)
                        f.Rotation = rot
                        At(f, mid)
                    end
                    prev = p
                end
            end
            return S
        end
        Goo.main = Strand(22)
        Goo.threads = { Strand(14), Strand(14) }
        Goo.tails = { Strand(12), Strand(12) }
        function Goo.Hide()
            Goo.main.Hide()
            for i = 1, 2 do Goo.threads[i].Hide(); Goo.tails[i].Hide() end
        end
        function Goo.Center(H) return H.pos + V2(H.w / 2, H.h / 2) end
        function Goo.Link(a, b, s, cheese)
            local ca, cb = Goo.Center(a), Goo.Center(b)
            local d = cb - ca
            if d.Magnitude < 24 then
                Goo.main.Hide(); Goo.threads[1].Hide(); Goo.threads[2].Hide()
                return
            end
            local dir = d.Unit
            local pa, pb = ca + dir * (a.w * 0.24), cb - dir * (b.w * 0.24)
            local re = a.h * 0.4
            local rm = 1.1 + (re - 1.1) * (1 - s) ^ 1.7
            Goo.main.Draw(pa, pb, re, rm, re, 30 * s * s, 1.5 * s)
            for i, th in ipairs(Goo.threads) do
                local limit = i == 1 and 0.62 or 0.86
                if cheese and s > 0.18 and s < limit then
                    local off = V2(0, (i == 1 and -1 or 1) * a.h * 0.24)
                    th.Draw(pa + off, pb + off, 5, 0.5 + 2 * (1 - s / limit), 5, (i == 1 and 22 or 46) * s, 2.5 * s)
                else
                    th.Hide()
                end
            end
        end
    end

    local GrabHalf, ReleaseHalf, SetPhase, CheckSplit
    local zones = {}
    local strainAmt, strainSaid, strainDir = 0, false, 0

    local function MakeEyePair(parent)
        local eyes, slashesA, slashesB, blushes = {}, {}, {}, {}
        for i = 1, 2 do
            local e = Box(parent, 5.5, 9.5, WHITE, 24)
            e.Visible = true
            e.BackgroundTransparency = 0.04
            eyes[i] = e

            local sA = New("Frame", {
                AnchorPoint = V2(0.5, 0.5), Size = UDim2.new(0, 6.5, 0, 1.8),
                BackgroundColor3 = WHITE, BorderSizePixel = 0, Visible = false, ZIndex = 25,
            }, parent)
            Corner(sA, UDim.new(1, 0))
            slashesA[i] = sA

            local sB = New("Frame", {
                AnchorPoint = V2(0.5, 0.5), Size = UDim2.new(0, 6.5, 0, 1.8),
                BackgroundColor3 = WHITE, BorderSizePixel = 0, Visible = false, ZIndex = 25,
            }, parent)
            Corner(sB, UDim.new(1, 0))
            slashesB[i] = sB

            local b = Box(parent, 6.5, 3.5, Color3.fromRGB(255, 110, 130), 22)
            b.Visible = false
            b.BackgroundTransparency = 0.58
            blushes[i] = b
        end
        return eyes, slashesA, slashesB, blushes
    end

    local function MakeHalf(side, origin, size)
        local hw = math.max(54, math.floor(size.X * 0.54))
        local h = size.Y
        local root = New("Frame", {
            Name = side < 0 and "NERO_Left" or "NERO_Right",
            Size = UDim2.new(0, hw, 0, h),
            BackgroundTransparency = 1, ZIndex = 20,
        }, rig)

        local body = New("Frame", {
            Name = "Body", AnchorPoint = V2(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = BODY, BorderSizePixel = 0, ZIndex = 21,
        }, root)
        local bodyCorner = Corner(body, UDim.new(0.18, 0))
        local bodyStroke = Stroke(body, WHITE, 1.15, 0.55)

        local eyes, slashesA, slashesB, blushes = MakeEyePair(body)

        local mouth = Box(body, 7, 2.5, WHITE, 24)
        mouth.Visible = true
        mouth.BackgroundTransparency = 0.12

        local tears = {}
        for i = 1, 6 do
            tears[i] = {
                f = Box(rig, 3.5, 4.5, TEAR_COL, 27),
                life = 0, maxLife = 0.6, p = V2(0, 0), v = V2(0, 0),
            }
        end
        local stars = {}
        for i = 1, 2 do
            stars[i] = Box(rig, 4, 4, STAR_COL, 28)
            stars[i].Visible = false
        end

        local hit = New("TextButton", {
            Name = "GrabHit", AnchorPoint = V2(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1, 22, 1, 22),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
            Active = true, ZIndex = 28,
        }, root)

        local H = {
            side = side, root = root, body = body, bodyCorner = bodyCorner, bodyStroke = bodyStroke,
            eyes = eyes, slashesA = slashesA, slashesB = slashesB, blushes = blushes, mouth = mouth,
            tears = tears, stars = stars, hit = hit,
            w = hw, h = h, baseW = hw, baseH = h,
            home = origin + V2(side < 0 and 0 or (size.X - hw), 0),
            state = "held", t = 0, grow = 0, morph = 0, faceGrow = 0,
            vel = V2(0, 0), rot = 0, rotV = 0, scaleX = 1, scaleY = 1,
            painT = 1.0, flashT = 0.45, stunT = 0,
            panicDur = 2.2, cryDur = 2.6, hitCount = 0, calmUntil = 0, noPanic = false,
            dir = side, panicFlipAt = 0.35, tearAt = 0, saidCry = false,
            arms = { MakeLimb(rig, 18, true), MakeLimb(rig, 18, true) },
            legs = { MakeLimb(rig, 18, false), MakeLimb(rig, 18, false) },
        }
        H.pos = H.home
        jan:Connect(hit.InputBegan, function(input)
            if GrabHalf then GrabHalf(H, input) end
        end)
        return H
    end

    local function EmitTear(H, eyeIdx, sideDir, speed)
        for _, tr in ipairs(H.tears) do
            if tr.life <= 0 then
                tr.life = 0.5 + math.random() * 0.28
                tr.maxLife = tr.life
                local c = H.pos + V2(H.w / 2, H.h / 2)
                local ex = (eyeIdx == 1) and -9 or 9
                tr.p = BodyPoint(H, c, ex, -1)
                tr.v = V2(sideDir * (speed + math.random() * 18), -32 - math.random() * 22)
                tr.f.Visible = true
                return
            end
        end
    end

    local function StepTears(H, dt)
        for _, tr in ipairs(H.tears) do
            if tr.life > 0 then
                tr.life = tr.life - dt
                if tr.life <= 0 then
                    tr.f.Visible = false
                else
                    tr.v = tr.v + V2(0, 260 * dt)
                    tr.p = tr.p + tr.v * dt
                    local a = math.clamp(tr.life / tr.maxLife, 0, 1)
                    tr.f.BackgroundTransparency = 1 - a * 0.95
                    tr.f.Rotation = math.deg(math.atan2(tr.v.Y, tr.v.X))
                    At(tr.f, tr.p)
                end
            end
        end
    end

    local function UpdateHalfVisual(H, now)
        local dt = frameDt
        H.painT = math.max(0, H.painT - dt)
        H.flashT = math.max(0, H.flashT - dt)
        H.stunT = math.max(0, H.stunT - dt)

        if H.morph < 1 then
            H.morph = math.min(1, H.morph + dt * 4.2)
            local e = EaseOutBack(H.morph)
            local r = math.clamp(0.14 + 0.36 * e, 0.08, 0.5)
            H.bodyCorner.CornerRadius = UDim.new(r, 0)
        else
            H.bodyCorner.CornerRadius = UDim.new(0.5, 0)
        end

        if H.faceGrow < 1 then
            H.faceGrow = math.min(1, H.faceGrow + dt * 3.4)
        end
        local fg = EaseOutBack(H.faceGrow)
        local newEyeScale = math.clamp(fg, 0, 1.15)
        local newEyeIdx = (H.side < 0) and 2 or 1

        if H.flashT > 0 or H.state == "wall_hit" or H.painT > 0.35 then
            local k = math.clamp(math.max(H.flashT / 0.45, H.painT / 1.0), 0, 1)
            H.bodyStroke.Color = WHITE:Lerp(PAIN_COL, k * 0.85)
            H.bodyStroke.Transparency = 0.65 - k * 0.45
        else
            H.bodyStroke.Color = WHITE
            H.bodyStroke.Transparency = 0.65
        end

        if H.state ~= "cry" then
            local ks = math.min(1, dt * 15)
            H.scaleX = H.scaleX + (1 - H.scaleX) * ks
            H.scaleY = H.scaleY + (1 - H.scaleY) * ks
        end
        H.body.Size = UDim2.new(H.scaleX, 0, H.scaleY, 0)

        local shakeX, shakeY = 0, 0
        if H.painT > 0 then
            local amp = 1.4 * math.clamp(H.painT, 0, 1)
            shakeX = math.sin(now * 68 + H.side) * amp
            shakeY = math.cos(now * 57) * amp * 0.65
        elseif H.state == "panic" then
            shakeX = math.sin(now * 46) * 0.9
            shakeY = math.cos(now * 52) * 0.7
        elseif H.state == "cry" then
            shakeX = math.sin(now * 22) * 0.8
            shakeY = math.abs(math.sin(now * 12)) * -0.9
        end

        local c = H.pos + V2(H.w / 2 + shakeX, H.h / 2 + shakeY)
        H.root.Position = UDim2.new(0, H.pos.X + shakeX, 0, H.pos.Y + shakeY)
        H.body.Rotation = H.rot

        local inPain = H.painT > 0.15 or H.state == "wall_hit" or H.state == "cry"
        local isPanic = H.state == "panic" or H.state == "fall"
        local eyeLook = isPanic and (H.dir or 0) * 2.2 or 0
        local eyeSep = 9.5

        for i = 1, 2 do
            local sideX = (i == 1) and -eyeSep or eyeSep
            local growK = (i == newEyeIdx) and math.max(0.05, newEyeScale) or 1
            local eye = H.eyes[i]
            local sA, sB = H.slashesA[i], H.slashesB[i]
            local bl = H.blushes[i]

            if inPain then
                eye.Visible = false
                sA.Visible = true
                sB.Visible = true
                local sDir = (i == 1) and 1 or -1
                local sw = 6.5 * growK
                sA.Size = UDim2.new(0, sw, 0, 1.8)
                sB.Size = UDim2.new(0, sw, 0, 1.8)
                sA.Position = UDim2.new(0.5, sideX, 0.5, -4)
                sB.Position = UDim2.new(0.5, sideX, 0.5, 0)
                sA.Rotation = sDir * 24
                sB.Rotation = -sDir * 24
                bl.Visible = true
                bl.Position = UDim2.new(0.5, sideX + (i == 1 and -4 or 4), 0.5, 4)
                bl.BackgroundTransparency = H.state == "cry" and 0.38 or 0.55
            elseif isPanic then
                eye.Visible = true
                sA.Visible = false
                sB.Visible = false
                bl.Visible = false
                local wob = math.sin(now * 32 + i) * 0.6
                eye.Size = UDim2.new(0, 6.5 * growK, 0, 11 * growK)
                eye.Position = UDim2.new(0.5, sideX + wob + eyeLook, 0.5, -2)
                eye.Rotation = 0
            elseif H.state == "meet" then
                eye.Visible = true
                sA.Visible = false
                sB.Visible = false
                bl.Visible = true
                bl.Position = UDim2.new(0.5, sideX + (i == 1 and -4 or 4), 0.5, 4)
                bl.BackgroundTransparency = 0.48
                eye.Size = UDim2.new(0, 6.2 * growK, 0, 8 * growK)
                eye.Position = UDim2.new(0.5, sideX, 0.5, -1)
                eye.Rotation = 0
            else
                eye.Visible = true
                sA.Visible = false
                sB.Visible = false
                bl.Visible = false
                eye.Size = UDim2.new(0, 5.5 * growK, 0, 9.5 * growK)
                eye.Position = UDim2.new(0.5, sideX, 0.5, -1)
                eye.Rotation = 0
            end
        end

        local mGrow = math.clamp(0.45 + fg * 0.55, 0.4, 1.1)
        if H.state == "cry" then
            local sob = math.abs(math.sin(now * 12 + H.side))
            H.mouth.Size = UDim2.new(0, (8 + sob * 2.5) * mGrow, 0, (4 + sob * 3) * mGrow)
            H.mouth.Position = UDim2.new(0.5, 0, 0.5, 7)
            H.mouth.Rotation = math.sin(now * 18) * 5
        elseif inPain then
            H.mouth.Size = UDim2.new(0, 8.5 * mGrow, 0, 5.2 * mGrow)
            H.mouth.Position = UDim2.new(0.5, 0, 0.5, 7)
            H.mouth.Rotation = math.sin(now * 36) * 4
        elseif isPanic then
            H.mouth.Size = UDim2.new(0, 7.5 * mGrow, 0, 5.5 * mGrow)
            H.mouth.Position = UDim2.new(0.5, eyeLook * 0.7, 0.5, 7)
            H.mouth.Rotation = math.sin(now * 26) * 3
        elseif H.state == "meet" then
            H.mouth.Size = UDim2.new(0, 9 * mGrow, 0, 3 * mGrow)
            H.mouth.Position = UDim2.new(0.5, 0, 0.5, 7)
            H.mouth.Rotation = 0
        else
            H.mouth.Size = UDim2.new(0, 7.5 * mGrow, 0, 2.2 * mGrow)
            H.mouth.Position = UDim2.new(0.5, 0, 0.5, 7)
            H.mouth.Rotation = 0
        end

        for i, st in ipairs(H.stars) do
            if H.stunT > 0 then
                st.Visible = true
                local a = now * 9 + i * math.pi
                At(st, c + V2(math.cos(a) * 14, -H.h / 2 - 8 + math.sin(a) * 4))
                st.BackgroundTransparency = math.clamp(1 - H.stunT * 1.4, 0, 1)
            else
                st.Visible = false
            end
        end

        if (H.state == "cry" or H.painT > 0.45) and now >= H.tearAt then
            H.tearAt = now + (H.state == "cry" and 0.16 or 0.24)
            EmitTear(H, 1, -1, H.state == "cry" and 24 or 38)
            EmitTear(H, 2, 1, H.state == "cry" and 24 or 38)
        end
        StepTears(H, dt)

        local running = H.state == "panic"
        local walking = H.state == "walk"
        local moving = running or walking
        local freq = running and 23 or 11
        local legLen = (running and 10 or 8.5) * H.grow
        local armFrontZ = (H.state == "cry") and 26 or 18

        for i, s in ipairs({ -1, 1 }) do
            local swing = moving and math.sin(now * freq + i * math.pi) or 0
            local hip = BodyPoint(H, c, s * (H.w * 0.22), H.h * 0.42)
            local foot = hip + V2(swing * (running and 7.5 or 4.5), legLen - math.max(0, swing) * (running and 5 or 3))
            if H.state == "cry" then
                foot = hip + V2(s * 6 + math.sin(now * 14 + i) * 2.5, 4)
            end
            H.legs[i].Draw(hip, foot, H.grow > 0.05 or running or H.state == "cry")

            local shoulder = BodyPoint(H, c, s * (H.w * 0.42), H.h * 0.1)
            local hand
            if H.state == "fall" or H.state == "held" then
                hand = shoulder + V2(s * 10, -7 + math.sin(now * 18 + i) * 4)
            elseif H.state == "panic" then
                hand = shoulder + V2(s * 10, -8 + math.sin(now * 24 + i * math.pi) * 6)
            elseif H.state == "wall_hit" then
                hand = shoulder + V2(s * 11, -3 + math.sin(now * 30 + i) * 2.5)
            elseif H.state == "cry" then
                local wipe = math.sin(now * 13 + i * math.pi) * 2
                hand = BodyPoint(H, c, s * (H.w * 0.2) + wipe, -2 + math.cos(now * 12) * 1.5)
            elseif H.state == "meet" then
                hand = shoulder + V2(s * 8, -11)
            else
                hand = shoulder + V2(s * 7.5, 7 - swing * 4.5)
            end

            local arm = H.arms[i]
            local relTarget = hand - shoulder
            if not arm.ready then arm.ready, arm.s.p = true, relTarget end
            Spring(arm.s, relTarget, dt, 290, 22)
            local clampedRel = ClampV2(arm.s.p, 20)
            arm.s.p = clampedRel
            arm.Draw(shoulder, shoulder + clampedRel, true, armFrontZ, ClampV2(arm.s.v * -0.012, 4), dt)
        end
    end

    local function DestroyHalf(H)
        H.root:Destroy()
        for _, list in ipairs({ H.arms, H.legs }) do
            for _, L in ipairs(list) do L.Destroy() end
        end
        for _, tr in ipairs(H.tears) do tr.f:Destroy() end
        for _, st in ipairs(H.stars) do st:Destroy() end
    end

    local function ResetPillStrainVisual()
        if pill.Parent then
            pill.Position = UDim2.new(0.5, 0, 0, 10)
            if A.pillScale then A.pillScale.Scale = 1 end
            if A.pillStroke then
                A.pillStroke.Color = WHITE
                A.pillStroke.Transparency = 0.8
            end
        end
        strainAmt, strainSaid, strainDir = 0, false, 0
    end

    local function EndSplit(celebrate)
        if not split then return end
        DestroyHalf(split[-1]); DestroyHalf(split[1])
        split = nil
        Goo.Hide()
        table.clear(fingers)
        ResetPillStrainVisual()
        if pill.Parent then pill.Visible = true end
        if celebrate then
            env.Scale(0.82)
            jan:Delay(0.05, function()
                if pill.Parent and A.pillScale then
                    Tween(A.pillScale, TweenInfo.new(0.45, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Scale = 1 })
                end
            end)
            env.Expr("happy")
            A.mood, A.moodUntil = "happy", os.clock() + 2
            Say(PET_NAME .. " liền lại rồi!", PET_NAME .. " is back together!")
            StartBehavior(FindBehavior("happy"))
        end
    end

    SetPhase = function(name)
        if not split then return end
        split.phase, split.t = name, 0
        for _, s in ipairs({ -1, 1 }) do split[s].from = split[s].pos end
    end

    local function BeginSplit()
        local origin, size = Origin()
        local now = os.clock()
        StopBehavior()
        HideProps()
        ResetFace()
        ResetPillStrainVisual()
        split = {
            [-1] = MakeHalf(-1, origin, size),
            [1] = MakeHalf(1, origin, size),
            phase = "free", t = 0,
            link = { idle = 0, drip = 0, cut1 = false, cut2 = false },
            snapAt = now,
            noMergeUntil = now + 2.4,
        }
        Say("Ưmmm… " .. PET_NAME .. " dãn ra nè!!", "Mmm… " .. PET_NAME .. " is stretching!!")

        pill.Visible = false
        for _, z in pairs(zones) do z.Visible = false end
        armL.Hide(); armR.Hide()

        for _, s in ipairs({ -1, 1 }) do
            local H = split[s]
            H.pos = H.home + V2(s * 12, 0)
            H.morph = 1
            H.faceGrow = 0.4
            H.painT = 0
            H.flashT = 0
        end

        for _, f in pairs(fingers) do
            if f.side and split[f.side] then
                local H = split[f.side]
                H.finger = f
                f.half = H
                f.grabOffset = H.pos - f.pos
                H.state = "held"
            end
        end
    end

    GrabHalf = function(H, input)
        if not split or A.expanded then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if H.finger and H.finger.input == input then return end
        local now = os.clock()
        if split.phase ~= "free" then
            split.phase = "free"
            split.t = 0
            local other = split[-H.side]
            if other and not other.finger and other.state == "meet" then
                other.state = "fall"
                other.vel = V2(-H.side * 85, -120)
                other.rot = 0
            end
        end
        if H.finger then
            fingers[H.finger.input] = nil
            H.finger = nil
        end
        local p = V2(input.Position.X, input.Position.Y)
        local f = {
            input = input, side = H.side, half = H,
            start = p, pos = p, lastPos = p, vel = V2(0, 0),
            grabOffset = H.pos - p,
        }
        fingers[input] = f
        H.finger = f
        H.state = "held"
        H.t = 0
        H.rot = 0
        H.rotV = 0
        H.stunT = 0
        H.scaleX, H.scaleY = 1.12, 0.89
        split.noMergeUntil = math.max(split.noMergeUntil or 0, now + 1.8)
    end

    ReleaseHalf = function(H, f)
        if split and split.link then
            H.finger = nil
            return
        end
        local now = os.clock()
        local throwV = f and ClampV2(f.vel or V2(0, 0), 860) or V2(0, 0)
        H.finger = nil
        H.state = "fall"
        H.t = 0
        H.vel = throwV
        H.rotV = math.clamp(throwV.X * 0.2, -160, 160)
        H.saidCry = false
        if split then
            split.noMergeUntil = math.max(split.noMergeUntil or 0, now + 1.8)
        end
    end

    local function TriggerWallHit(H, sideDir, now)
        if now < (H.calmUntil or 0) or (H.hitCount or 0) >= 2 then
            H.flashT = 0.3
            H.scaleX, H.scaleY = 0.78, 1.2
            H.vel = V2(-sideDir * 95, -90)
            H.rot = 0
            H.rotV = 0
            H.noPanic = true
            if H.state == "panic" then
                H.state = "walk"
                H.t = 0
                H.dir = -sideDir
            end
            return
        end
        H.hitCount = (H.hitCount or 0) + 1
        H.state = "wall_hit"
        H.t = 0
        H.flashT = 0.5
        H.painT = 0.95
        H.stunT = 1.35
        H.scaleX, H.scaleY = 0.68, 1.32
        H.vel = V2(-sideDir * 125, -165)
        H.rot = 0
        H.rotV = 0
        local impactPos = H.pos + V2(sideDir > 0 and H.w or 0, H.h / 2)
        SpawnFx(impactPos, 8, PAIN_COL, 125, 290)
        SpawnFx(impactPos, 4, STAR_COL, 90, 175)
        EmitTear(H, 1, -sideDir, 42)
        EmitTear(H, 2, -sideDir * 0.6, 36)
    end

    local function BreakLength()
        return math.clamp(gui.AbsoluteSize.X * 0.48, 140, 230)
    end

    local function Snap(a, b, now)
        local ca, cb = Goo.Center(a), Goo.Center(b)
        local mid = (ca + cb) * 0.5 + V2(0, 26)
        local dir = (cb - ca).Magnitude > 0.1 and (cb - ca).Unit or V2(1, 0)
        split.link = nil
        split.snapAt = now
        split.noMergeUntil = now + 2.4
        split.tails = { { H = a, tip = mid, v = V2(0, 0), dir = dir }, { H = b, tip = mid, v = V2(0, 0), dir = dir * -1 }, t = 0 }
        Goo.main.Hide(); Goo.threads[1].Hide(); Goo.threads[2].Hide()
        SpawnFx(mid, 9, ARM_LINE, 100, 420)
        SpawnFx(mid, 4, WHITE, 75, 300)
        for _, H in ipairs({ a, b }) do
            H.scaleX, H.scaleY = 0.8, 1.22
            H.painT = 0.8
            H.flashT = 0.4
            if not H.finger then
                H.state = "fall"
                H.vel = V2(H.side * 150, -140)
            end
            EmitTear(H, 1, -1, 35)
            EmitTear(H, 2, 1, 35)
        end
        Say("Póc! " .. PET_NAME .. " đứt làm đôi rồi!!", "Pop! " .. PET_NAME .. " split in two!!")
    end

    local function StepTails(dt)
        local tails = split.tails
        if not tails then return end
        tails.t = tails.t + dt
        local k = tails.t / 0.7
        for i, tl in ipairs(tails) do
            if k >= 1 then
                Goo.tails[i].Hide()
            else
                local H = tl.H
                local anchor = Goo.Center(H) + tl.dir * (H.w * 0.24)
                tl.v = tl.v + ((anchor - tl.tip) * 230 - tl.v * 11) * dt
                tl.tip = tl.tip + tl.v * dt
                local re = H.h * 0.34 * (1 - k * k)
                Goo.tails[i].Draw(anchor, tl.tip, re, 1 + 2 * (1 - k), 4.5 * (1 - k), 10 * (1 - k), 2)
            end
        end
        if k >= 1 then split.tails = nil end
    end

    local function UpdateLink(dt, now)
        local a, b, link = split[-1], split[1], split.link
        local maxX = gui.AbsoluteSize.X
        local reach = BreakLength()
        local s = math.clamp(((Goo.Center(b) - Goo.Center(a)).Magnitude - 10) / reach, 0, 1)
        for _, H in ipairs({ a, b }) do
            local f = H.finger
            if f and (f.input.UserInputState == Enum.UserInputState.Cancel or f.input.UserInputState == Enum.UserInputState.End) then
                fingers[f.input] = nil
                H.finger = nil
            end
        end
        for _, H in ipairs({ a, b }) do
            local other = split[-H.side]
            local target, stiff, damp = H.home, 240, 17
            if H.finger then
                target = H.finger.pos + H.finger.grabOffset + (other.pos - H.pos) * (0.08 * s * s)
                stiff, damp = 360, 27
            elseif other.finger then
                target = other.pos + V2(H.side * 22, 30)
                stiff, damp = 85, 9
            end
            target = V2(math.clamp(target.X, 0, math.max(0, maxX - H.w)), math.clamp(target.Y, 0, FloorY(H.h)))
            H.vel = H.vel + ((target - H.pos) * stiff - H.vel * damp) * dt
            H.pos = H.pos + H.vel * dt
            H.state = "held"
            H.scaleX = 1 + s * 0.2 + math.clamp(math.abs(H.vel.X) / 3000, 0, 0.1)
            H.scaleY = 1 - s * 0.13
            H.rot = math.clamp(H.vel.X * 0.02, -10, 10)
            UpdateHalfVisual(H, now)
        end
        Goo.Link(a, b, s, true)
        local mid = (Goo.Center(a) + Goo.Center(b)) * 0.5 + V2(0, 30 * s * s)
        if s > 0.4 and now >= link.drip then
            link.drip = now + 0.3 - s * 0.16
            SpawnFx(mid, 1, ARM_LINE, 14, 420)
        end
        if s > 0.62 and not link.cut1 then link.cut1 = true; SpawnFx(mid - V2(0, 8), 2, ARM_LINE, 45, 400) end
        if s > 0.86 and not link.cut2 then link.cut2 = true; SpawnFx(mid + V2(0, 8), 2, ARM_LINE, 45, 400) end
        if s >= 1 and (a.finger or b.finger) then
            Snap(a, b, now)
        elseif not a.finger and not b.finger then
            link.idle = link.idle + dt
            if link.idle > 0.6 or ((a.pos - a.home).Magnitude < 4 and (b.pos - b.home).Magnitude < 4 and link.idle > 0.2) then
                EndSplit(true)
            end
        else
            link.idle = 0
        end
    end

    local function UpdateSplit(dt, now)
        local maxX = gui.AbsoluteSize.X
        split.t = split.t + dt
        StepFx(dt)
        local a, b = split[-1], split[1]

        if split.link then
            UpdateLink(dt, now)
            return
        end
        StepTails(dt)

        if split.phase == "meet" or split.phase == "return" then
            local dist = (Goo.Center(b) - Goo.Center(a)).Magnitude
            if dist < 110 then
                Goo.Link(a, b, dist / 130, false)
            else
                Goo.main.Hide()
            end
        end

        if (split.phase == "free") and (a.finger or b.finger) and now >= split.snapAt + 1
            and (Goo.Center(b) - Goo.Center(a)).Magnitude < 40 then
            SetPhase("return")
        end

        if split.phase == "return" then
            local k = math.min(split.t / 0.52, 1)
            local e = EaseOutCubic(k)
            for _, H in ipairs({ a, b }) do
                H.state = "meet"
                H.grow = H.grow * (1 - e)
                H.rot = H.rot * (1 - e)
                H.pos = H.from:Lerp(H.home, e) - V2(0, math.sin(k * math.pi) * 42)
                UpdateHalfVisual(H, now)
            end
            if k >= 1 then EndSplit(true) end
            return
        elseif split.phase == "meet" then
            local hop = math.abs(math.sin(split.t * 9)) * 16
            local mid = (a.from.X + b.from.X) / 2
            local k = math.min(split.t / 0.35, 1)
            for _, H in ipairs({ a, b }) do
                local tx = mid + (H.side < 0 and -H.w / 2 or H.w / 2)
                H.rot = 0
                H.pos = V2(H.from.X + (tx - H.from.X) * k, FloorY(H.h) - hop)
                UpdateHalfVisual(H, now)
            end
            if split.t > 0.95 then SetPhase("return") end
            return
        end

        for _, H in ipairs({ a, b }) do
            local floor = FloorY(H.h)
            H.t = H.t + dt
            local f = H.finger
            if f and (f.input.UserInputState == Enum.UserInputState.Cancel or f.input.UserInputState == Enum.UserInputState.End) then
                fingers[f.input] = nil
                ReleaseHalf(H, f)
                f = nil
            end

            if f then
                local offset = f.grabOffset or V2(-H.w / 2, -H.h / 2)
                local target = f.pos + offset
                target = V2(math.clamp(target.X, 0, math.max(0, maxX - H.w)), math.clamp(target.Y, 0, floor))
                local s = { p = H.pos, v = H.vel }
                Spring(s, target, dt, 380, 25)
                H.pos, H.vel = s.p, s.v
                local stretch = math.clamp(H.vel.Magnitude / 2400, 0, 0.18)
                H.scaleX = 1 + stretch
                H.scaleY = 1 - stretch * 0.5
                H.rot = H.rot + (math.clamp(H.vel.X * 0.018, -12, 12) - H.rot) * math.min(1, dt * 12)
                split.noMergeUntil = math.max(split.noMergeUntil or 0, now + 1.8)
            elseif H.state == "fall" then
                H.vel = V2(H.vel.X * 0.992, H.vel.Y + 1550 * dt)
                H.rot = H.rot + (0 - H.rot) * math.min(1, dt * 4) + H.rotV * dt * 0.35
                local p = H.pos + H.vel * dt

                if p.X <= 0 and H.vel.X < -210 then
                    H.pos = V2(0, math.clamp(p.Y, 0, floor))
                    TriggerWallHit(H, -1, now)
                elseif p.X >= maxX - H.w and H.vel.X > 210 then
                    H.pos = V2(math.max(0, maxX - H.w), math.clamp(p.Y, 0, floor))
                    TriggerWallHit(H, 1, now)
                else
                    if p.X < 0 or p.X > maxX - H.w then
                        H.vel = V2(-H.vel.X * 0.48, H.vel.Y)
                    end
                    if p.Y >= floor then
                        p = V2(p.X, floor)
                        if H.vel.Y > 170 then
                            H.vel = V2(H.vel.X * 0.7, -H.vel.Y * 0.34)
                            H.scaleX, H.scaleY = 1.2, 0.82
                        else
                            H.rot = 0
                            H.rotV = 0
                            H.grow = math.max(H.grow, 0.35)
                            if H.noPanic or now < (H.calmUntil or 0) or (H.hitCount or 0) >= 2 then
                                H.noPanic = false
                                H.state = "walk"
                                H.t = 0
                                H.dir = -H.side
                            else
                                H.state = "panic"
                                H.t = 0
                                H.panicDur = 2.0 + math.random() * 0.6
                                H.dir = math.abs(H.vel.X) > 40 and (H.vel.X >= 0 and 1 or -1) or (math.random() < 0.5 and -1 or 1)
                                H.panicFlipAt = now + 0.55 + math.random() * 0.7
                                H.vel = V2(H.dir * 180, 0)
                                H.painT = math.max(H.painT, 0.45)
                                Say("Áaa chạy loạn xạ!!", "Aaah run away!!")
                            end
                        end
                    end
                    H.pos = V2(math.clamp(p.X, 0, math.max(0, maxX - H.w)), p.Y)
                end
            elseif H.state == "panic" then
                H.grow = math.min(1, H.grow + dt * 4.5)
                if H.t >= (H.panicDur or 2.2) then
                    H.state = "walk"
                    H.t = 0
                    H.rot = 0
                    H.dir = -H.side
                    H.calmUntil = now + 1.8
                else
                    if now >= H.panicFlipAt and H.pos.X > 36 and H.pos.X < maxX - H.w - 36 then
                        H.dir = -H.dir
                        H.panicFlipAt = now + 0.5 + math.random() * 0.8
                        H.scaleX, H.scaleY = 0.88, 1.15
                    end
                    local speed = 168 + math.sin(now * 9 + H.side * 2) * 38
                    local nx = H.pos.X + H.dir * speed * dt
                    local hop = math.abs(math.sin(now * 19 + H.side)) * 6
                    H.rot = H.dir * (6 + math.sin(now * 22) * 3)

                    if nx <= 0 then
                        H.pos = V2(0, floor - hop)
                        TriggerWallHit(H, -1, now)
                    elseif nx >= maxX - H.w then
                        H.pos = V2(math.max(0, maxX - H.w), floor - hop)
                        TriggerWallHit(H, 1, now)
                    else
                        H.pos = V2(nx, floor - hop)
                    end
                end
            elseif H.state == "wall_hit" then
                H.vel = V2(H.vel.X * 0.98, H.vel.Y + 1450 * dt)
                H.rot = H.rot + (0 - H.rot) * math.min(1, dt * 10)
                local p = H.pos + H.vel * dt
                if p.X < 0 or p.X > maxX - H.w then
                    H.vel = V2(-H.vel.X * 0.42, H.vel.Y)
                end
                if p.Y >= floor then
                    p = V2(p.X, floor + 5)
                    H.state = "cry"
                    H.t = 0
                    H.rot = 0
                    H.rotV = 0
                    H.vel = V2(0, 0)
                    H.cryDur = (H.hitCount <= 1) and 2.8 or 2.0
                    H.scaleX, H.scaleY = 1.16, 0.72
                    if not H.saidCry then
                        H.saidCry = true
                        Say("Hu hu… đập mặt đau quá 😭", "Wahhh… my face 😭")
                    end
                end
                H.pos = V2(math.clamp(p.X, 0, math.max(0, maxX - H.w)), p.Y)
            elseif H.state == "cry" then
                H.grow = math.min(1, H.grow + dt * 2.5)
                H.rot = H.rot + (0 - H.rot) * math.min(1, dt * 14)
                local sob = math.abs(math.sin(now * 11 + H.side))
                H.scaleX = 1.12 + sob * 0.06
                H.scaleY = 0.72 - sob * 0.05
                local sinkY = (H.h * (1 - H.scaleY)) * 0.5
                H.pos = V2(H.pos.X, floor + sinkY)
                if H.t >= (H.cryDur or 2.4) then
                    H.state = "walk"
                    H.t = 0
                    H.dir = -H.side
                    H.saidCry = false
                    H.calmUntil = now + 2.2
                end
            elseif H.state == "walk" then
                H.grow = math.min(1, H.grow + dt * 2.5)
                H.rot = H.rot + (0 - H.rot) * math.min(1, dt * 12)
                local other = split[-H.side]
                local vx = 0
                local canApproach = (not other.finger) and other.state == "walk" and (now >= (split.noMergeUntil or 0))
                if canApproach then
                    vx = (other.pos.X > H.pos.X) and 88 or -88
                else
                    if H.pos.X <= 12 then H.dir = 1 elseif H.pos.X >= maxX - H.w - 12 then H.dir = -1 end
                    vx = H.dir * 38
                end
                H.pos = V2(math.clamp(H.pos.X + vx * dt, 0, math.max(0, maxX - H.w)), floor - math.abs(math.sin(now * 11)) * 2)
            end

            UpdateHalfVisual(H, now)
        end

        if split.phase == "free"
            and not a.finger and not b.finger
            and a.state == "walk" and b.state == "walk"
            and a.grow >= 1 and b.grow >= 1
            and now >= (split.noMergeUntil or 0)
            and math.abs(b.pos.X - a.pos.X) <= a.w + 10 then
            SetPhase("meet")
        end
    end

    local function SideOf(input)
        local center = pill.AbsolutePosition.X + pill.AbsoluteSize.X / 2
        return input.Position.X < center and -1 or 1
    end

    local function FindHalfAt(p)
        if not split then return nil end
        local best, bestDist = nil, 48
        for _, s in ipairs({ -1, 1 }) do
            local H = split[s]
            local c = H.pos + V2(H.w / 2, H.h / 2)
            local d = (p - c).Magnitude
            if d < bestDist then
                best, bestDist = H, d
            end
        end
        return best
    end

    local function OnDown(input, fromPill)
        if A.expanded then return end
        if A.nero3d then
            if fromPill then env.Begin(input) end
            return
        end
        if split then
            local H = FindHalfAt(V2(input.Position.X, input.Position.Y))
            if H then GrabHalf(H, input) end
            return
        end
        if fromPill then
            X.tapX = input.Position.X
            X.Down(input)
        end
        if input.UserInputType ~= Enum.UserInputType.Touch then
            if fromPill then env.Begin(input) end
            return
        end
        if fingers[input] then return end
        local side, count, opposite = SideOf(input), 0, false
        for key, f in pairs(fingers) do
            local st = key.UserInputState
            if st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then fingers[key] = nil end
        end
        for _, f in pairs(fingers) do
            count = count + 1
            if f.side ~= side then opposite = true end
        end
        if count >= 2 or (count == 1 and not opposite) then return end
        local p = V2(input.Position.X, input.Position.Y)
        fingers[input] = { input = input, side = side, start = p, pos = p, lastPos = p, vel = V2(0, 0) }
        if count == 0 then
            if fromPill then env.Begin(input) end
        else
            env.CancelPress()
        end
    end

    CheckSplit = function()
        local l, r
        for _, f in pairs(fingers) do
            if f.side < 0 then l = f else r = f end
        end
        if l and r then
            local dl, dr = l.pos.X - l.start.X, r.pos.X - r.start.X
            local pull = math.max(0, dr - dl)
            if dl < -2 and dr > 2 and pull > 4 then
                strainAmt = math.clamp(pull / 22, 0, 1)
                strainDir = (dr + dl) * 0.25
                if dl < -6 and dr > 6 and pull >= 20 then
                    BeginSplit()
                end
            else
                strainAmt = 0
                strainSaid = false
            end
        else
            strainAmt = 0
            strainSaid = false
        end
    end

    local drag = nil
    jan:Connect(UserInputService.InputChanged, function(input)
        if drag and (input == drag.input or input.UserInputType == Enum.UserInputType.MouseMovement) then
            drag.move(input.Position.X)
            return
        end
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
            lookAt, lookUntil = V2(input.Position.X, input.Position.Y), os.clock() + 1.2
        end
        if not split and not A.nero3d and not A.expanded then X.Move(input) end
        local f = fingers[input]
        if f then
            local np = V2(input.Position.X, input.Position.Y)
            local dt = math.max(frameDt, 1 / 120)
            local rawV = (np - (f.lastPos or np)) / dt
            f.vel = (f.vel or V2(0, 0)):Lerp(rawV, 0.45)
            f.lastPos = np
            f.pos = np
            if not split then CheckSplit() end
        end
    end)
    jan:Connect(UserInputService.InputEnded, function(input)
        if drag and (input == drag.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
            drag.done()
            drag = nil
        end
        X.Up(input)
        local f = fingers[input]
        if not f then return end
        fingers[input] = nil
        if split and f.half and f.half.finger == f then
            ReleaseHalf(f.half, f)
        elseif not split then
            strainAmt = 0
            strainSaid = false
        end
    end)

    for _, side in ipairs({ -1, 1 }) do
        local z = New("TextButton", {
            AnchorPoint = V2(0.5, 0.5), Size = UDim2.new(0, 44, 0, 52),
            BackgroundTransparency = 1, Text = "", ZIndex = 2,
        }, rig)
        zones[side] = z
        jan:Connect(z.InputBegan, function(i) OnDown(i, false) end)
    end

    local header = env.searchBox.Parent
    header.Size = UDim2.new(1, -96, 0, 34)
    local petBtn = New("TextButton", {
        Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(1, -82, 0, 12),
        BackgroundColor3 = Color3.fromRGB(30, 34, 46), Text = "♥", TextColor3 = ACCENT,
        Font = Enum.Font.GothamBold, TextSize = 16, AutoButtonColor = false, ZIndex = 14,
    }, env.expandLayer)
    Corner(petBtn, UDim.new(1, 0))
    local panel = New("ScrollingFrame", {
        Position = UDim2.new(0, 12, 0, 54), Size = UDim2.new(1, -24, 1, -72),
        BackgroundColor3 = BODY, BorderSizePixel = 0, ScrollBarThickness = 2,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Active = true, ZIndex = 30,
    }, env.expandLayer)
    New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, panel)

    local rows, order = {}, 0
    local function Row(vi, en, height)
        order = order + 1
        local r = New("Frame", {
            Size = UDim2.new(1, -6, 0, height), BackgroundColor3 = Color3.fromRGB(20, 24, 34),
            LayoutOrder = order, ZIndex = 31,
        }, panel)
        Corner(r, UDim.new(0, 10))
        local label = New("TextLabel", {
            Size = UDim2.new(1, -60, 0, 20), Position = UDim2.new(0, 10, 0, 3), BackgroundTransparency = 1,
            Text = VI() and vi or en, TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32,
        }, r)
        table.insert(rows, { frame = r, key = string.lower(vi .. " " .. en), label = label, vi = vi, en = en })
        return r
    end

    for _, t in ipairs(TRAITS) do
        local r = Row(t[2], t[3], 42)
        local value = New("TextLabel", {
            Size = UDim2.new(0, 36, 0, 20), Position = UDim2.new(1, -44, 0, 3), BackgroundTransparency = 1,
            TextColor3 = ACCENT, Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 32,
        }, r)
        local bar = New("TextButton", {
            Size = UDim2.new(1, -20, 0, 18), Position = UDim2.new(0, 10, 0, 22),
            BackgroundTransparency = 1, Text = "", ZIndex = 33,
        }, r)
        local track = New("Frame", {
            Size = UDim2.new(1, 0, 0, 5), Position = UDim2.new(0, 0, 0.5, -3),
            BackgroundColor3 = Color3.fromRGB(45, 52, 70), ZIndex = 32,
        }, bar)
        Corner(track, UDim.new(1, 0))
        local fill = New("Frame", { BackgroundColor3 = ACCENT, ZIndex = 33 }, track)
        Corner(fill, UDim.new(1, 0))
        local function Show()
            fill.Size = UDim2.new(P[t[1]] / 100, 0, 1, 0)
            value.Text = tostring(P[t[1]])
        end
        Show()
        jan:Connect(bar.InputBegan, function(input)
            if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local function Move(x)
                local k = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
                P[t[1]] = math.floor(k * 100 + 0.5)
                Show()
                A.lastInteract = os.clock()
            end
            panel.ScrollingEnabled = false
            drag = { input = input, move = Move, done = function()
                panel.ScrollingEnabled = true
                SaveSettings()
                history = {}
                nextAt = os.clock() + 2
            end }
            Move(input.Position.X)
        end)
    end

    local function Button(r, text)
        return New("TextButton", {
            Size = UDim2.new(0, 46, 0, 20), Position = UDim2.new(1, -54, 0, 3),
            BackgroundColor3 = Color3.fromRGB(45, 52, 70), Text = text, TextColor3 = WHITE,
            Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 33,
        }, r)
    end
    local function Stop3D()
        if not A.nero3d then return end
        pcall(A.nero3d.Destroy)
        A.nero3d = nil
        if env.eyesHost.Parent then env.eyesHost.Visible = true end
    end

    local function Fail3D(err)
        Stop3D()
        Library:Notify({ Title = "Nero 3D", Content = tostring(err), Type = "error", Duration = 8 })
    end

    local function Start3D()
        if A.nero3d then return true end
        EndSplit(false)
        env.ClearAmbient()
        StopBehavior()
        HideProps()
        HideCarrot()
        ResetFace()
        armL.Hide()
        armR.Hide()
        table.clear(fingers)
        for _, z in pairs(zones) do z.Visible = false end
        local ok, result = pcall(Assistant.CreateNero3D, {
            T = T, VI = VI, host = gui.Parent,
            outfit = function() return P.outfit end,
            auto = function() return P.auto end,
            limbs = function() return P.limbs end,
        })
        if not ok then
            Fail3D(result)
            return false
        end
        A.nero3d = result
        env.eyesHost.Visible = false
        return true
    end
    jan:Add(Stop3D)

    do
        local r = Row("Nero 3D", "Nero 3D", 26)
        r.LayoutOrder = 0
        local btn = Button(r, "")
        Corner(btn, UDim.new(1, 0))
        local function Show()
            btn.Text = A.nero3d and "ON" or "OFF"
            btn.BackgroundColor3 = A.nero3d and ACCENT_D or Color3.fromRGB(45, 52, 70)
        end
        Show()
        jan:Connect(btn.MouseButton1Click, function()
            if A.nero3d then
                Stop3D()
                P.nero3d = false
            else
                P.nero3d = Start3D()
            end
            Show()
            SaveSettings()
        end)
        if P.nero3d then
            jan:Delay(0.6, function()
                if pill.Parent then
                    Start3D()
                    Show()
                end
            end)
        end
    end

    for _, o in ipairs({
        { "auto", "Tự hành động", "Autonomous actions" },
        { "limbs", "Hiện tay", "Show arms" },
        { "environment", "Phản ứng ánh sáng", "Light reactions" },
        { "outfit", "Thỉnh thoảng mặc đồ", "Random outfits" },
    }) do
        local btn = Button(Row(o[2], o[3], 26), "")
        Corner(btn, UDim.new(1, 0))
        local function Show()
            btn.Text = P[o[1]] and "ON" or "OFF"
            btn.BackgroundColor3 = P[o[1]] and ACCENT_D or Color3.fromRGB(45, 52, 70)
        end
        Show()
        jan:Connect(btn.MouseButton1Click, function()
            P[o[1]] = not P[o[1]]
            Show()
            SaveSettings()
        end)
    end
    do
        local btn = Button(Row("Đổi trang phục", "Change outfit", 26), "▶")
        Corner(btn, UDim.new(1, 0))
        jan:Connect(btn.MouseButton1Click, function()
            env.Close()
            Wardrobe.Next()
        end)
    end
    for _, b in ipairs(BEHAVIORS) do
        local btn = Button(Row(b.vi, b.en, 26), "▶")
        Corner(btn, UDim.new(1, 0))
        jan:Connect(btn.MouseButton1Click, function()
            env.Close()
            jan:Delay(0.45, function()
                if A.nero3d then
                    A.nero3d.Cheer(b.id)
                elseif pill.Parent and not A.expanded then
                    StartBehavior(b)
                end
            end)
        end)
    end

    local function Filter()
        local q = string.lower(env.searchBox.Text or "")
        for _, r in ipairs(rows) do
            r.label.Text = VI() and r.vi or r.en
            r.frame.Visible = q == "" or string.find(r.key, q, 1, true) ~= nil
        end
    end
    jan:Connect(env.searchBox:GetPropertyChangedSignal("Text"), Filter)

    local panelOpen = false
    jan:Connect(petBtn.MouseButton1Click, function()
        panelOpen = not panelOpen
        A.lastInteract = os.clock()
        if panelOpen then
            Filter()
            panel.Visible = true
            panel.Position = UDim2.new(0, 12, 0, 80)
            Tween(panel, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0, 12, 0, 54) })
        else
            Tween(panel, TweenInfo.new(0.16), { Position = UDim2.new(0, 12, 1, 0) })
            jan:Delay(0.17, function()
                if not panelOpen then panel.Visible = false end
            end)
        end
    end)

    local Players = game:GetService("Players")
    local motion = { vel = Vector3.new(0, 0, 0), origin = nil, originV = V2(0, 0), phase = 0,
        idle = { V2(0, 0), V2(0, 0) }, idleAt = 0, spread = { 1, 1 } }

    local function ClampMag(v, m)
        if v.Magnitude > m then return v.Unit * m end
        return v
    end

    local function Inertia(dt, origin, now)
        local player = Players.LocalPlayer
        local char = player and player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        local vel = root and root.AssemblyLinearVelocity or Vector3.new(0, 0, 0)
        local smooth = motion.vel:Lerp(vel, math.min(1, dt * 16))
        local dv, speed, screenX = smooth - motion.vel, 0, 0
        motion.vel = smooth
        local kick = V2(0, 0)
        if cam then
            local d = cam.CFrame:VectorToObjectSpace(dv)
            kick = V2(-d.X - d.Z * 0.35, d.Y * 0.6) * 7
            local lv = cam.CFrame:VectorToObjectSpace(smooth)
            screenX = lv.X
            speed = Vector3.new(smooth.X, 0, smooth.Z).Magnitude
        end
        local ov = motion.origin and (origin - motion.origin) / dt or V2(0, 0)
        motion.origin = origin
        local ovs = motion.originV:Lerp(ov, math.min(1, dt * 14))
        kick = ClampMag(kick - (ovs - motion.originV) * 0.6, 70)
        motion.originV = ovs

        if now >= motion.idleAt then
            motion.idleAt = now + 1.6 + math.random() * 2.4
            for i = 1, 2 do
                motion.idle[i] = V2(math.random(-3, 3), math.random(-2, 3))
                motion.spread[i] = 0.75 + math.random() * 0.55
            end
        end
        local walk = math.clamp(speed / 16, 0, 1.4)
        motion.phase = motion.phase + dt * (4 + walk * 6)
        local offs = {}
        for i = 1, 2 do
            local sign = (i == 1) and 1 or -1
            local sway = V2(math.sin(motion.phase) * sign * 3.5 * walk, -math.abs(math.cos(motion.phase)) * 2 * walk)
            local breathe = V2(math.sin(now * 1.3 + i * 2) * 0.8, math.sin(now * 2.1 + i) * 1.1)
            offs[i] = sway + V2(math.clamp(-screenX * 0.22, -5, 5), 0) + (motion.idle[i] + breathe) * (1 - math.min(walk, 1))
        end
        return kick, offs
    end

    local Dress, HideOutfit
    do
        local sets, worn = {}, nil
        local function Build(name)
            local list = {}
            local red, white, gold, dark = Color3.fromRGB(214, 40, 52), Color3.fromRGB(246, 246, 250), Color3.fromRGB(255, 204, 64), Color3.fromRGB(8, 8, 12)
            local function Add(anchor, x, y, w, h, color, rot, stroke, alpha)
                local f = Box(rig, w, h, color, 26)
                f.Rotation = rot or 0
                f.BackgroundTransparency = alpha or 0
                if stroke then Stroke(f, stroke, 1.4, 0) end
                table.insert(list, { f = f, anchor = anchor, o = V2(x, y) })
            end
            local function Hat(x, y, w, h, color)
                local c, s = math.cos(0.32), math.sin(0.32)
                Add("top", 16 + x * c - y * s, 2 + x * s + y * c, w, h, color, 18)
            end
            if name == "santa" then
                Hat(0, -4, 17, 7, red); Hat(1, -8, 12, 7, red); Hat(3, -11, 8, 6, red)
                Hat(0, 0, 23, 6, white); Hat(8, -11, 7, 7, white)
            elseif name == "party" then
                Hat(0, -1, 18, 5, gold); Hat(0, -5, 13, 5, Color3.fromRGB(80, 150, 255)); Hat(0, -9, 8, 5, gold); Hat(0, -13, 6, 6, Color3.fromRGB(255, 90, 160))
            elseif name == "crown" then
                Hat(0, 0, 22, 6, gold); Hat(-8, -5, 5, 9, gold); Hat(0, -6, 5, 11, gold); Hat(8, -5, 5, 9, gold); Hat(0, 0, 4, 4, red)
            elseif name == "glasses" then
                Add("left", 0, 0, 14, 14, white, 0, gold, 1)
                Add("right", 0, 0, 14, 14, white, 0, gold, 1)
                Add("mid", 0, -2, 6, 2, gold)
            elseif name == "shades" then
                Add("left", 0, 0, 15, 11, dark, 0, Color3.fromRGB(150, 160, 190))
                Add("right", 0, 0, 15, 11, dark, 0, Color3.fromRGB(150, 160, 190))
                Add("mid", 0, -2, 6, 2, Color3.fromRGB(150, 160, 190))
                Add("left", -2, -2, 5, 2, white, -30)
                Add("right", -2, -2, 5, 2, white, -30)
            elseif name == "scarf" then
                Add("bottom", 0, -1, 36, 7, red)
                Add("bottom", 10, 6, 7, 15, red, -8)
                Add("bottom", 11, 13, 7, 4, white, -8)
                Add("bottom", -7, -1, 5, 7, white)
            end
            return list
        end
        local function Hide()
            if worn then
                for _, p in ipairs(sets[worn]) do p.f.Visible = false end
                worn = nil
            end
        end
        Dress = function(now)
            local name = Wardrobe.Step(now, P.outfit)
            if A.expanded or envState == "dark" then Hide() return end
            if name ~= worn then
                Hide()
                if name then
                    sets[name] = sets[name] or Build(name)
                    worn = name
                end
            end
            if Wardrobe.fresh and not split and not cur and A.mood == "normal" then
                local line = Wardrobe.lines[Wardrobe.fresh]
                Wardrobe.fresh = nil
                Say(line[1], line[2])
            end
            if not worn then return end
            local at = {}
            if split then
                local H = split[1]
                local c = Goo.Center(H)
                at.top, at.bottom = c - V2(0, H.h / 2), c + V2(0, H.h / 2)
                at.left, at.right = c + V2(-9.5, -1), c + V2(9.5, -1)
            else
                local origin, size = Origin()
                at.top, at.bottom = origin + V2(size.X / 2, 0), origin + V2(size.X / 2, size.Y)
                at.left = A.leftEye.AbsolutePosition + A.leftEye.AbsoluteSize / 2 - gui.AbsolutePosition
                at.right = A.rightEye.AbsolutePosition + A.rightEye.AbsoluteSize / 2 - gui.AbsolutePosition
            end
            at.mid = (at.left + at.right) * 0.5
            for _, p in ipairs(sets[worn]) do
                p.f.Visible = true
                At(p.f, at[p.anchor] + p.o)
            end
        end
        HideOutfit = Hide
        jan:Add(Hide)
    end

    local function Step(dt, now)
        dt = math.min(dt, 1 / 30)
        frameDt = dt
        if A.nero3d then
            X.Suspend()
            HideOutfit()
            local ok, err = pcall(A.nero3d.Step, dt, now)
            if not ok then Fail3D(err) end
            return
        end
        if split then X.Suspend() UpdateSplit(dt, now) Dress(now) return end

        local origin, size = Origin()
        local w, h = size.X, size.Y
        for side, z in pairs(zones) do
            z.Visible = not A.expanded
            At(z, origin + V2(side < 0 and -14 or w + 14, h / 2))
        end
        if A.expanded then
            X.Suspend()
            StopBehavior()
            HideProps()
            armL.Hide(); armR.Hide()
                table.clear(fingers)
            Dress(now)
            return
        end

        origin0 = origin
        StepCrumbs(dt)
        StepFx(dt)

        if strainAmt > 0.01 then
            local jit = math.sin(now * 68) * (1 + strainAmt * 3.8)
            pill.Position = UDim2.new(0.5, strainDir + jit, 0, 10 + math.cos(now * 55) * strainAmt * 1.4)
            if A.pillScale then
                A.pillScale.Scale = 1 + strainAmt * 0.16
            end
            if A.pillStroke then
                A.pillStroke.Color = WHITE:Lerp(PAIN_COL, strainAmt * 0.92)
                A.pillStroke.Transparency = 0.72 - strainAmt * 0.5
            end
            Face({
                eyeW = 4.5, eyeH = 2.5,
                mouthW = 8 + strainAmt * 5, mouthH = 3 + strainAmt * 5,
                open = strainAmt, cheek = strainAmt * 0.8,
                chew = math.sin(now * 44) * strainAmt * 0.6,
            }, dt)
        elseif faceUsed and not (cur and cur.custom) then
            ResetFace()
            ResetPillStrainVisual()
        end
        if A.mood == "annoyed" or A.mood == "shy" then StopBehavior() end
        UpdateEnvironment(now)
        local busyAmbient = A.ambientMode == "freezing" or A.ambientMode == "sleepy" or A.ambientMode == "clumsy"
        local lt, rt = Rest(w, h, now)
        local lz, rz = 3, 3
        eyeShift = V2(0, 0)

        if envState == "dark" then
            envT = envT + dt
            local behind = (envT % 5) > 3.8
            eyeShift = V2(behind and 7 or math.sin(envT * 5) * 3, 0)
            pill.Position = UDim2.new(0.5, math.sin(now * 45) * 1.2, 0, 10)
            if envT > 1.4 then
                rt, rz = V2(behind and 74 or 60, h + 7), 14
                torch.Visible = true
                beam.Visible = not behind
                local grow = 26 + math.sin(now * 7) * 3
                beam.Size = UDim2.new(0, grow, 0, grow)
                beam.BackgroundTransparency = 0.6
            end
        elseif cur then
            curT = curT + dt
            if curT >= cur.dur then
                local doneId = cur.id
                StopBehavior()
                X.Finished(doneId)
            else
                lt, rt, lz, rz = cur.run(curT, w, h, dt)
            end
        elseif P.auto and now >= nextAt and A.mood == "normal" and not busyAmbient then
            local b = X.Rare(now) or PickBehavior()
            if b then StartBehavior(b) else history = {} end
        end

        if envState == "dark" then
            X.Suspend()
        else
            X.Update(dt, now, origin, size, cur, curT)
        end

        if lookAt and now < lookUntil and envState ~= "dark" and not (cur and cur.custom) then
            local d = lookAt - (origin + V2(30, h / 2))
            if d.Magnitude > 1 then eyeShift = d.Unit * math.min(3, d.Magnitude / 40) end
        end
        local host = env.eyesHost
        local cx, cy = host.Position.X.Offset, host.Position.Y.Offset
        local k = math.min(1, dt * 10)
        host.Position = UDim2.new(0, cx + (8 + eyeShift.X - cx) * k, 0, cy + (eyeShift.Y - cy) * k)

        local kick, offs = Inertia(dt, origin, now)
        local shoulderL, shoulderR = V2(14, h - 5), V2(46, h - 5)
        local active = cur ~= nil or envState ~= "normal"
        local stiff = (active and 210 or 100) + T("energy") * 60
        local damp = active and 21 or 9.5
        if cur and cur.custom then stiff, damp = 420, 36 end
        local hands = {}
        for i, arm in ipairs({ armL, armR }) do
            local shoulder = (i == 1) and shoulderL or shoulderR
            local target = ((i == 1) and lt or rt) - shoulder
            if not active then target = target + offs[i] end
            if not arm.ready then arm.ready, arm.s.p = true, target end
            arm.s.v = arm.s.v + kick * (active and 0.35 or 1)
            Spring(arm.s, target, dt, stiff, damp)
            local rest = arm.s.p - target
            if rest.Magnitude > 18 and not active then arm.s.p = target + rest.Unit * 18 end
            arm.spread = arm.spread + (motion.spread[i] - arm.spread) * math.min(1, dt * 4)
            hands[i] = origin + shoulder + arm.s.p
        end
        local handL, handR = hands[1], hands[2]
        handL, handR = X.Turn(handL), X.Turn(handR)
        armL.Draw(X.Turn(origin + shoulderL), handL, P.limbs, lz, ClampMag(armL.s.v * -0.025, 6), dt)
        armR.Draw(X.Turn(origin + shoulderR), handR, P.limbs, rz, ClampMag(armR.s.v * -0.025, 6), dt)

        local car = curData.carrot
        if car then
            DrawCarrot(handR + V2(0, -1), car.ang, car.cut, car.scale)
            if rz == 3 then HideCarrot() end
        else
            HideCarrot()
        end

        At(tissue, handR + V2(-3, -4))
        At(torch, handR + V2(-5, -2))
        At(beam, handR + V2(-18, -2))
        if X.Tilted() then HideOutfit() else Dress(now) end
        X.Token(origin, size)
    end

    return {
        Step = Step,
        OnDown = OnDown,
        IsBusy = function() return A.nero3d ~= nil or cur ~= nil or split ~= nil or envState == "dark" end,
        OnClick = function()
            if A.nero3d then A.nero3d.Cheer() return end
            if strainAmt > 0.05 or split then return end
            if cur and cur.id == "carrot" then return end
            local now = os.clock()
            motion.taps = now - (motion.tapAt or 0) < 0.7 and (motion.taps or 0) + 1 or 1
            motion.tapAt = now
            if X.Tap(motion.taps) then return end
            if motion.taps >= 5 then
                motion.taps = 0
                StartBehavior(FindBehavior("dizzy"))
            elseif motion.taps >= 3 then
                StartBehavior(FindBehavior("jelly"))
            elseif motion.taps == 2 then
                StartBehavior(FindBehavior("dance"))
            elseif math.random() < T("shyness") * 0.5 then
                StartBehavior(FindBehavior("hide"))
            elseif math.random() < 0.3 + T("happiness") * 0.6 then
                StartBehavior(FindBehavior(math.random() < 0.5 and "happy" or "wave"))
            end
        end,
    }
end
end
