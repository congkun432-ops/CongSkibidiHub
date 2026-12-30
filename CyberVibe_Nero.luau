--  CyberVibe_Nero.luau — NERO (pill pet + Nero 3D),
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
--  INTERACTIVE ASSISTANT (DYNAMIC ISLAND v1.0)
--  iPhone 17/18-inspired obsidian pill with:
--   • Strict Click vs Hold disambiguation (PC + Mobile Touch)
--   • Live search over REAL registered library controls (no fakes)
--   • Never auto-expands! Only dot indicator (Blue/Orange/Red)
--   • Sustained FPS monitor (multi-window, false-positive resistant)
--   • Smart feature suggestion & error isolation
--   • Expressive eyes/mouth personality (normal, happy, annoyed, shy)
--   • Pooled ambient idle animations (snow, rain, freezing, clumsy,
--     glitch, sleepy, relaxed) — zero Instance churn
--   • Occasional playful chatter inside the compact pill
--  NERO (PILL PET): Personality / Behavior / Limbs / Split / Environment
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

    local function Say(vi, en) env.Say(VI() and vi or en) end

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
        Put(tuft[1], On(face, 0, 1.12, 0.05) * ANG(0.25, 0, wag), k)
        Put(tuft[2], On(face, wag * 0.4 + 0.12, 1.42, 0.14) * ANG(0.4, 0, wag * 2 - 0.5), k)
        Put(tuft[3], On(face, wag * 0.8 + 0.32, 1.62, 0.24), k)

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

    local lastWarp = 0
    local self = {}

    function self.Cheer()
        if act.name ~= "morph" then
            SetMood("happy", 4)
            StopMove()
            Start("happy", 2.4)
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
        Draw(dt, now)
        Flush()
    end

    function self.Destroy()
        if not alive then return end
        alive = false
        move.token = move.token + 1
        ClearMorph()
        model:Destroy()
        table.clear(parts)
        table.clear(cframes)
    end

    RefreshFilter(os.clock())
    BeginMorph(SpawnPoint())
    return self
end

Assistant.CreatePet = function(env)
    local A, gui, pill = env.A, env.gui, env.pill
    local jan = A.jan
    local V2 = Vector2.new
    local PET_NAME = "NERO"
    local ACCENT, ACCENT_D = Color3.fromRGB(196, 204, 224), Color3.fromRGB(96, 108, 140)
    local BODY = Color3.fromRGB(7, 8, 12)

    -- ───────────────────────── Personality Manager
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
    for _, k in ipairs({ "auto", "limbs", "environment" }) do
        if type(P[k]) ~= "boolean" then P[k] = true end
    end
    if type(P.nero3d) ~= "boolean" then P.nero3d = false end
    local function T(name) return math.clamp((P[name] or 50) / 100, 0, 1) end
    local function VI() return Settings.Language == "vi" end

    -- ───────────────────────── Drawing helpers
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

    -- Tay mềm: viền + lõi là chuỗi chấm tròn chạy theo đường cong Bezier, thuôn dần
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
            if dt then -- quán tính góc: bàn tay xoay trễ hơn cánh tay rồi đàn hồi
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

    -- ───────────────────────── Props
    local tissue = Box(rig, 13, 11, Color3.fromRGB(245, 248, 255), 18, false)
    Corner(tissue, UDim.new(0, 3))
    local torch = Box(rig, 14, 7, Color3.fromRGB(150, 160, 180), 17)
    local beam = Box(rig, 30, 30, Color3.fromRGB(255, 238, 150), 16)
    local props = { tissue, torch, beam }
    local function HideProps() for _, p in ipairs(props) do p.Visible = false end end

    -- ───────────────────────── Củ cà rốt (vẽ theo trục: s = 0 là đuôi, s = LEN là đầu lá)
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
    local LEAF_SHAPE = { { 1.5, 2.4 }, { 3.4, 4.2 }, { 5.6, 5.2 }, { 7.8, 4 }, { 9.6, 2.2 } } -- {khoảng cách, cỡ}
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

    -- hold: điểm tay nắm; ang: hướng từ đuôi tới lá; cut: chiều dài đã ăn mất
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

    -- ───────────────────────── Mặt khi ăn (dùng lại đúng mắt/miệng hiện có)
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

    -- want: eyeW, eyeH, mouthW, mouthH, closed (mắt cười ^ ^), open, cheek, chew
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

    -- vụn cà rốt và tim nhỏ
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

    -- ───────────────────────── Behavior / AI Manager
    -- run(t, w, h) trả về: đích tay trái, đích tay phải, z tay trái, z tay phải (toạ độ trong pill)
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
              if t < 1.2 then -- ngó quanh rồi hào hứng
                  if t < 0.8 then
                      eyeShift = V2(math.sin(t * 8) * 4, 0)
                  else
                      want.eyeW, want.eyeH, want.mouthW, want.mouthH = 8, 11, 11, 4
                      env.Scale(1 + math.sin((t - 0.8) / 0.4 * math.pi) * 0.07)
                  end
              elseif t < 2.4 then -- thò tay vào trong người lục tìm
                  local k = Ease((t - 1.2) / 0.45)
                  r = r:Lerp(V2(60 + math.sin(t * 17) * 3 * k, h * 0.5 + math.cos(t * 13) * 2), k)
                  rz = 3
                  eyeShift = V2(3, 1)
                  want.mouthW, want.mouthH = 5, 4
              elseif t < 3.0 then -- rút củ cà rốt ra
                  local k = Ease((t - 2.4) / 0.6)
                  r = V2(60, h * 0.5):Lerp(V2(56, h + 8), k)
                  show, ang, scale = true, -1.35 + 2.75 * (1 - k), 0.35 + 0.65 * k
                  rz = k < 0.35 and 3 or 14
                  eyeShift = V2(3, 2)
                  want.eyeW, want.eyeH, want.mouthH = 8, 11, 3
              elseif t < 3.8 then -- ngắm nghía, thích mê
                  r = V2(56, h + 8 + math.sin(t * 9) * 1.5)
                  show, ang = true, -1.35 + math.sin(t * 7) * 0.08
                  eyeShift = V2(3, 2)
                  want = { eyeW = 9, eyeH = 11, mouthW = 12, mouthH = 4, cheek = 0.6 }
              elseif t < 7.9 then -- ba miếng cắn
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
                  if u < 0.34 then -- há miệng
                      local o = Ease(u / 0.22)
                      want = { eyeW = 8, eyeH = 10, mouthW = 9 + o * 2, mouthH = 2 + o * 8, open = o, cheek = 0.4 }
                  else -- cắn rồi nhai
                      if curData.bite ~= n then
                          curData.bite = n
                          Burst(origin0 + mouth + V2(3, 2))
                      end
                      local chew = (u > 0.46) and math.sin((u - 0.46) * 34) or 0
                      want = { eyeW = 8, eyeH = 4, mouthW = 8 + math.abs(chew) * 2, mouthH = 2.5 + math.abs(chew) * 2,
                          chew = chew, cheek = 0.85, closed = (n >= 2 and u > 0.55) and 1 or 0 }
                      env.Scale(1 + (u < 0.45 and -0.04 or math.abs(chew) * 0.018))
                  end
              else -- no nê, mãn nguyện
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
    }

    local function StopBehavior()
        if not cur then return end
        local hadExpr = cur.expr
        cur, curData = nil, {}
        HideProps()
        HideCarrot()
        ResetFace()
        heart.Visible = false
        env.Scale(1)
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
                local w = b.weight()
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

    -- ───────────────────────── Environmental Awareness (ánh sáng TRONG GAME)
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
            -- ngưỡng vào/ra khác nhau để không nhấp nháy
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

    -- ───────────────────────── NERO Physics + Pain Split + Rounded Halves (v2)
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

    -- Elastic tear bridge & spark burst shown during smooth split snap
    local bridge = New("Frame", {
        Name = "NERO_TearBridge", AnchorPoint = V2(0.5, 0.5),
        Size = UDim2.new(0, 1, 0, 1), BackgroundColor3 = BODY,
        BorderSizePixel = 0, Visible = false, ZIndex = 19,
    }, rig)
    local bridgeCorner = Corner(bridge, UDim.new(0.5, 0))
    local bridgeStroke = Stroke(bridge, PAIN_COL, 1.2, 0.2)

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

    -- Forward declarations for split drag callbacks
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
        -- Generous rounded mini-capsule so BOTH eyes + blush + mouth fit cleanly!
        local hw = math.max(54, math.floor(size.X * 0.54))
        local h = size.Y
        local root = New("Frame", {
            Name = side < 0 and "NERO_Left" or "NERO_Right",
            Size = UDim2.new(0, hw, 0, h),
            BackgroundTransparency = 1, ZIndex = 20,
        }, rig)

        -- Clean full-capsule body (NO flat rectangular seam patch!)
        local body = New("Frame", {
            Name = "Body", AnchorPoint = V2(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = BODY, BorderSizePixel = 0, ZIndex = 21,
        }, root)
        local bodyCorner = Corner(body, UDim.new(0.18, 0))
        local bodyStroke = Stroke(body, WHITE, 1.15, 0.55)

        -- Full pair of eyes (left + right), squeezed pain/cry slashes (> <), and blush pair
        local eyes, slashesA, slashesB, blushes = MakeEyePair(body)

        -- Expressive mouth centered between both eyes
        local mouth = Box(body, 7, 2.5, WHITE, 24)
        mouth.Visible = true
        mouth.BackgroundTransparency = 0.12

        -- Animated tear pool (emits from BOTH eyes)
        local tears = {}
        for i = 1, 6 do
            tears[i] = {
                f = Box(rig, 3.5, 4.5, TEAR_COL, 27),
                life = 0, maxLife = 0.6, p = V2(0, 0), v = V2(0, 0),
            }
        end
        -- Spinning dizzy stars after hitting face on wall
        local stars = {}
        for i = 1, 2 do
            stars[i] = Box(rig, 4, 4, STAR_COL, 28)
            stars[i].Visible = false
        end

        -- Generous touch/mouse hitbox so either half can ALWAYS be grabbed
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

        -- Smooth corner rounding morph from cut (0.14) to full capsule (0.5)
        if H.morph < 1 then
            H.morph = math.min(1, H.morph + dt * 4.2)
            local e = EaseOutBack(H.morph)
            local r = math.clamp(0.14 + 0.36 * e, 0.08, 0.5)
            H.bodyCorner.CornerRadius = UDim.new(r, 0)
        else
            H.bodyCorner.CornerRadius = UDim.new(0.5, 0)
        end

        -- Second eye & mouth smoothly "grow" into a full cute face right after splitting
        if H.faceGrow < 1 then
            H.faceGrow = math.min(1, H.faceGrow + dt * 3.4)
        end
        local fg = EaseOutBack(H.faceGrow)
        local newEyeScale = math.clamp(fg, 0, 1.15)
        local newEyeIdx = (H.side < 0) and 2 or 1 -- left half grows right eye; right half grows left eye

        -- Stress / pain border flash fades smoothly back to crisp white
        if H.flashT > 0 or H.state == "wall_hit" or H.painT > 0.35 then
            local k = math.clamp(math.max(H.flashT / 0.45, H.painT / 1.0), 0, 1)
            H.bodyStroke.Color = WHITE:Lerp(PAIN_COL, k * 0.85)
            H.bodyStroke.Transparency = 0.65 - k * 0.45
        else
            H.bodyStroke.Color = WHITE
            H.bodyStroke.Transparency = 0.65
        end

        -- Smooth squash & stretch recovery (skip auto-reset when lying down crying)
        if H.state ~= "cry" then
            local ks = math.min(1, dt * 15)
            H.scaleX = H.scaleX + (1 - H.scaleX) * ks
            H.scaleY = H.scaleY + (1 - H.scaleY) * ks
        end
        H.body.Size = UDim2.new(H.scaleX, 0, H.scaleY, 0)

        -- Subtle shake during pain / panic / sobbing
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

        -- Both eyes + full mouth positions inside the rounded capsule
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
                local sDir = (i == 1) and 1 or -1 -- forms ">  <"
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

        -- Mouth grows in smoothly alongside the second eye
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

        -- Dizzy stars orbit above head right after faceplant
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

        -- Tear emission from BOTH eyes during pain or crying
        if (H.state == "cry" or H.painT > 0.45) and now >= H.tearAt then
            H.tearAt = now + (H.state == "cry" and 0.16 or 0.24)
            EmitTear(H, 1, -1, H.state == "cry" and 24 or 38)
            EmitTear(H, 2, 1, H.state == "cry" and 24 or 38)
        end
        StepTears(H, dt)

        -- Arms & legs anchored precisely to scaled & rotated body contour (NEVER misaligned!)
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
                -- Lying straight down flat: both hands neatly cover/wipe eyes in front of face!
                local wipe = math.sin(now * 13 + i * math.pi) * 2
                hand = BodyPoint(H, c, s * (H.w * 0.2) + wipe, -2 + math.cos(now * 12) * 1.5)
            elseif H.state == "meet" then
                hand = shoulder + V2(s * 8, -11)
            else
                hand = shoulder + V2(s * 7.5, 7 - swing * 4.5)
            end

            local arm = H.arms[i]
            -- Track arm tip relative to the shoulder so limbs stay snug and never detach!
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
        bridge.Visible = false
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
            bridgeLife = 0.24,
            noMergeUntil = now + 2.4,
        }
        local mid = origin + V2(size.X / 2, size.Y / 2)
        SpawnFx(mid, 10, PAIN_COL, 110, 260)
        SpawnFx(mid, 4, WHITE, 85, 220)
        Say("Áaaa! " .. PET_NAME .. " bị tách rồi!", "Aaaah! " .. PET_NAME .. " split apart!")

        pill.Visible = false
        for _, z in pairs(zones) do z.Visible = false end
        armL.Hide(); armR.Hide()

        for _, s in ipairs({ -1, 1 }) do
            local H = split[s]
            H.scaleX, H.scaleY = 1.22, 0.8
            H.vel = V2(s * 115, -60)
            H.morph = 0
            H.faceGrow = 0
            H.painT = 1.05
            H.flashT = 0.5
            EmitTear(H, 1, -1, 35)
            EmitTear(H, 2, 1, 35)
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
        -- If player grabs a half during meet or return, CANCEL merge immediately!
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
        -- Keep them separated while dragging!
        split.noMergeUntil = math.max(split.noMergeUntil or 0, now + 1.8)
    end

    ReleaseHalf = function(H, f)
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
        -- Prevent infinite panic/cry loop when player slams halves repeatedly into walls!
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
        H.scaleX, H.scaleY = 0.68, 1.32 -- comic faceplant squash!
        H.vel = V2(-sideDir * 125, -165)
        H.rot = 0
        H.rotV = 0
        local impactPos = H.pos + V2(sideDir > 0 and H.w or 0, H.h / 2)
        SpawnFx(impactPos, 8, PAIN_COL, 125, 290)
        SpawnFx(impactPos, 4, STAR_COL, 90, 175)
        EmitTear(H, 1, -sideDir, 42)
        EmitTear(H, 2, -sideDir * 0.6, 36)
    end

    local function UpdateSplit(dt, now)
        local maxX = gui.AbsoluteSize.X
        split.t = split.t + dt
        StepFx(dt)
        local a, b = split[-1], split[1]

        -- Stretchable tear bridge fades out right after separation
        if split.bridgeLife and split.bridgeLife > 0 then
            split.bridgeLife = split.bridgeLife - dt
            local k = math.clamp(split.bridgeLife / 0.24, 0, 1)
            local ca = a.pos + V2(a.w / 2, a.h / 2)
            local cb = b.pos + V2(b.w / 2, b.h / 2)
            local d = cb - ca
            local dist = d.Magnitude
            if dist > 4 and k > 0 then
                bridge.Visible = true
                bridge.Size = UDim2.new(0, math.max(6, dist - a.w * 0.65), 0, math.max(2, a.h * 0.55 * k))
                bridge.Rotation = math.deg(math.atan2(d.Y, d.X))
                bridge.BackgroundTransparency = 1 - k * 0.85
                bridgeStroke.Transparency = 1 - k * 0.7
                At(bridge, (ca + cb) * 0.5)
            else
                bridge.Visible = false
            end
        else
            bridge.Visible = false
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
                            -- If tired/already hit walls repeatedly, calm straight into walk so it can reunite!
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
                -- Hard cap on panic duration so it ALWAYS calms down and never loops forever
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
                    -- Lie STRAIGHT down on floor crying (NO ugly sideways tilt!)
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
                -- Stay upright/flat (Rotation = 0), crouched low on the floor sobbing cleanly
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

        -- ONLY merge when neither half is grabbed, both calmed down to walk, AND noMerge cooldown expired
        if split.phase == "free"
            and not a.finger and not b.finger
            and a.state == "walk" and b.state == "walk"
            and a.grow >= 1 and b.grow >= 1
            and now >= (split.noMergeUntil or 0)
            and math.abs(b.pos.X - a.pos.X) <= a.w + 10 then
            SetPhase("meet")
        end
    end

    -- ───────────────────────── Multitouch Interaction Manager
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
                strainAmt = math.clamp(pull / 46, 0, 1)
                strainDir = (dr + dl) * 0.25
                if strainAmt > 0.35 and not strainSaid then
                    strainSaid = true
                    Say("Á! Đau… đừng kéo " .. PET_NAME .. "!!", "Ow! Stop pulling " .. PET_NAME .. "!!")
                end
                if dl < -10 and dr > 10 and pull >= 44 then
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

    -- ───────────────────────── Settings Interface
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
            T = T, VI = VI, Say = env.Say,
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
    for _, b in ipairs(BEHAVIORS) do
        local btn = Button(Row(b.vi, b.en, 26), "▶")
        Corner(btn, UDim.new(1, 0))
        jan:Connect(btn.MouseButton1Click, function()
            env.Close()
            jan:Delay(0.45, function()
                if A.nero3d then
                    A.nero3d.Cheer()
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

    -- ───────────────────────── Chuyển động phụ (quán tính từ nhân vật và từ pill)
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
        -- pill tự rung, giãn, nảy cũng làm tay vung theo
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

    -- ───────────────────────── Animation Controller
    local function Step(dt, now)
        dt = math.min(dt, 1 / 30)
        frameDt = dt
        if A.nero3d then
            local ok, err = pcall(A.nero3d.Step, dt, now)
            if not ok then Fail3D(err) end
            return
        end
        if split then UpdateSplit(dt, now) return end

        local origin, size = Origin()
        local w, h = size.X, size.Y
        for side, z in pairs(zones) do
            z.Visible = not A.expanded
            At(z, origin + V2(side < 0 and -14 or w + 14, h / 2))
        end
        if A.expanded then
            StopBehavior()
            HideProps()
            armL.Hide(); armR.Hide()
                table.clear(fingers)
            return
        end

        origin0 = origin
        StepCrumbs(dt)
        StepFx(dt)

        -- Pre-split two-finger pain strain animation on pill before it snaps!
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
                StopBehavior()
            else
                lt, rt, lz, rz = cur.run(curT, w, h, dt)
            end
        elseif P.auto and now >= nextAt and A.mood == "normal" and not busyAmbient then
            local b = PickBehavior()
            if b then StartBehavior(b) else history = {} end
        end

        -- mắt nhìn theo ngón tay (chỉ dịch chuyển, không đổi thiết kế mắt)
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
        armL.Draw(origin + shoulderL, handL, P.limbs, lz, ClampMag(armL.s.v * -0.025, 6), dt)
        armR.Draw(origin + shoulderR, handR, P.limbs, rz, ClampMag(armR.s.v * -0.025, 6), dt)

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

    end

    return {
        Step = Step,
        OnDown = OnDown,
        IsBusy = function() return A.nero3d ~= nil or cur ~= nil or split ~= nil or envState == "dark" end,
        OnClick = function()
            if A.nero3d then A.nero3d.Cheer() return end
            if strainAmt > 0.05 or split then return end
            if cur and cur.custom then return end
            if math.random() < T("shyness") * 0.5 then
                StartBehavior(FindBehavior("hide"))
            elseif math.random() < 0.3 + T("happiness") * 0.6 then
                StartBehavior(FindBehavior(math.random() < 0.5 and "happy" or "wave"))
            end
        end,
    }
end
end
