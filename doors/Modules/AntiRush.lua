local Module = { Name = "AntiRush", ApiVersion = 1 }
local Initialized = false

function Module.Init(ctx)
    assert(type(ctx) == "table", "AntiRush.Init: thiếu ctx")
    if Initialized then return Module end
    for _, Key in ipairs({ "State", "Functions", "Connections", "Globals", "Workspace", "LocalPlayer", "GetFloor", "GetRefs" }) do
        assert(ctx[Key] ~= nil, "AntiRush.Init: ctx thiếu " .. Key)
    end
    Initialized = true

    local State, Functions, Connections, Globals = ctx.State, ctx.Functions, ctx.Connections, ctx.Globals
    local Workspace, LocalPlayer = ctx.Workspace, ctx.LocalPlayer
    local GetFloor, GetRefs = ctx.GetFloor, ctx.GetRefs

    local Cfg = {
        SinkHip = 0.0001,
        RefHip = 2.775,
        AttachShift = 1.726,
        SinkRate = 22,
        RiseRate = 9,
        CloneMinThickness = 0.4,
        Sizes = {
            Collision = Vector3.new(1, 0.001, 5),
            CollisionPart = Vector3.new(1, 0.001, 5),
            CollisionCrouch = Vector3.new(1, 1, 3),
        },
        Entities = {
            RushMoving = "Rush", GlitchRush = "Rush", BackdoorRush = "Rush", A60 = "Rush",
            AmbushMoving = "Ambush", GlitchAmbush = "Ambush", A120 = "Ambush",
        },
        RangeMul = 3,
        Ranges = { RushMoving = 85, AmbushMoving = 150, GlitchRush = 90, GlitchAmbush = 175, BackdoorRush = 85, A60 = 85, A120 = 150 },
        StepBlockRange = 150,
        StepConfirm = 4,
        StepHold = 0.6,
        StepMinHeight = 0.7,
        StepMaxHeight = 2.5,
        SlopeNormal = 0.95,
        PopVelocity = 18,
        ThreatHold = 0.6,
    }
    Module.Cfg = Cfg

    local RushActive = {}
    local RushTrack = setmetatable({}, { __mode = "k" })

    local function InWorkspace(E)
        local P = E.Parent
        return P ~= nil and P.ClassName == "Workspace"
    end

    local function RegisterRushEntity(E)
        local Kind = Cfg.Entities[E.Name]
        if Kind and InWorkspace(E) then RushActive[E] = Kind end
    end

    for _, E in Workspace:GetChildren() do RegisterRushEntity(E) end
    Connections.RushAdded = Workspace.ChildAdded:Connect(RegisterRushEntity)
    Connections.RushRemoved = Workspace.ChildRemoved:Connect(function(E) RushActive[E] = nil; RushTrack[E] = nil end)

    local function NewState()
        return { Drop = 0, OldHip = nil, Wants = false, Hold = 0, Progress = 0, StepHits = 0, Sunk = false }
    end
    Globals.AntiRush = NewState()

    function Module.ResetForCharacter()
        table.clear(RushTrack)
        Globals.AntiRush = NewState()
    end

    local function ApplyProgress(AR, Humanoid)
        local Saved = AR.Saved
        if not Saved then return end
        local Range = Saved.Hip - Cfg.SinkHip
        local P = Range > 0.001 and math.clamp((Saved.Hip - Humanoid.HipHeight) / Range, 0, 1) or 0
        AR.Progress = P
        if Saved.Att and Saved.Att.Parent then
            Saved.Att.Position = Saved.AttPos - Vector3.new(0, Cfg.AttachShift * Saved.Scale * P, 0)
        end
    end

    local function RestoreSizes(Saved)
        for P, Size in Saved.Sizes do
            if P.Parent then P.Size = Size end
        end
        table.clear(Saved.Sizes)
    end

    function Functions.SetAntiRushSink(On)
        local AR = Globals.AntiRush
        local Character, Humanoid, _, Collision, CollisionPart, CollisionClone, CollisionPartClone = GetRefs()
        if not AR or not Humanoid or not Character then return end
        On = On and true or false
        if On == (AR.Sunk == true) then return end
        AR.Sunk = On
        local Saved = AR.Saved
        if On then
            if not Saved then
                Saved = { Sizes = {}, Hip = Humanoid.HipHeight }
                Saved.Scale = Saved.Hip > 0 and (Saved.Hip / Cfg.RefHip) or 1
                local Torso = Character:FindFirstChild("LowerTorso")
                local Att = Torso and Torso:FindFirstChild("RootRigAttachment")
                if Att then Saved.Att, Saved.AttPos = Att, Att.Position end
                AR.Saved = Saved
            end
            AR.OldHip = Saved.Hip
            local Targets = { Collision, CollisionPart, CollisionClone, CollisionPartClone }
            for _, P in { Collision, CollisionClone } do
                local Crouch = P and P:FindFirstChild("CollisionCrouch")
                if Crouch then table.insert(Targets, Crouch) end
            end
            for _, P in Targets do
                if P and P.Parent and Saved.Sizes[P] == nil then
                    local Base = P.Name:gsub("Clone$", "")
                    local New = Cfg.Sizes[Base]
                    if New then
                        local IsClone = P == CollisionClone or P == CollisionPartClone or (CollisionClone ~= nil and P.Parent == CollisionClone)
                        if IsClone then New = Vector3.new(New.X, math.max(New.Y, Cfg.CloneMinThickness), New.Z) end
                        Saved.Sizes[P] = P.Size
                        P.Size = New
                    end
                end
            end
        elseif Saved then
            RestoreSizes(Saved)
        end
    end

    local function EaseHip(AR, Humanoid, Dt)
        local Saved = AR.Saved
        if not Saved then return end
        local Target = AR.Sunk and Cfg.SinkHip or Saved.Hip
        local Cur = Humanoid.HipHeight
        if math.abs(Cur - Target) < 0.01 then
            if Cur ~= Target then Humanoid.HipHeight = Target end
        else
            local Rate = AR.Sunk and Cfg.SinkRate or Cfg.RiseRate
            Humanoid.HipHeight = Target + (Cur - Target) * math.exp(-Rate * Dt)
        end
        ApplyProgress(AR, Humanoid)
        if not AR.Sunk and Humanoid.HipHeight >= Saved.Hip - 0.005 then
            Humanoid.HipHeight = Saved.Hip
            if Saved.Att and Saved.Att.Parent then Saved.Att.Position = Saved.AttPos end
            AR.Saved = nil
            AR.OldHip = nil
            AR.Progress = 0
        end
    end

    function Functions.GetActiveRushEntity()
        for Name in Cfg.Entities do
            local E = Workspace:FindFirstChild(Name)
            if E then RegisterRushEntity(E) end
        end
        local Found, FoundKind, FoundDist = nil, nil, nil
        for Entity, Kind in RushActive do
            if not InWorkspace(Entity) then
                RushActive[Entity] = nil
            else
                local Enabled = (Kind == "Rush" and State.AntiRush) or (Kind == "Ambush" and State.AntiAmbush)
                local Range = Enabled and (Cfg.Ranges[Entity.Name] or 0) * Cfg.RangeMul or 0
                local Part = Entity:IsA("BasePart") and Entity or Entity:IsA("Model") and (Entity.PrimaryPart or Entity:FindFirstChildWhichIsA("BasePart", true)) or nil
                if Part then
                    local Dist = LocalPlayer:DistanceFromCharacter(Part.Position)
                    local T = RushTrack[Entity]
                    if not T then T = { Dist = Dist, Away = 0 }; RushTrack[Entity] = T end
                    if Dist > T.Dist + 0.02 then T.Away += 1
                    elseif Dist < T.Dist - 0.02 then T.Away = 0 end
                    T.Dist = Dist

                    local Passed = Kind ~= "Ambush" and T.Away >= 8 and Dist > 8
                    if Dist < Range and not Passed and (not Found or Kind == "Ambush") then
                        Found, FoundKind, FoundDist = Entity, Kind, Dist
                    end
                end
            end
        end
        return Found, FoundKind, FoundDist
    end

    function Functions.DetectStepAhead()
        local AR = Globals.AntiRush
        local Character, Humanoid, RootPart = GetRefs()
        if not AR or not Humanoid or not RootPart or not Character then return false end
        local M = Humanoid.MoveDirection
        local Dir = Vector3.new(M.X, 0, M.Z)
        if Dir.Magnitude < 0.1 then return false end
        Dir = Dir.Unit
        local P = AR.RayParams
        if not P then
            P = RaycastParams.new()
            P.FilterType = Enum.RaycastFilterType.Exclude
            P.RespectCanCollide = true
            AR.RayParams = P
        end
        P.FilterDescendantsInstances = { Character }
        local Org = RootPart.Position
        local Down = Workspace:Raycast(Org + Vector3.new(0, 4, 0), Vector3.new(0, -16, 0), P)
        if not Down then return false end

        local NY = Down.Normal.Y
        if NY < Cfg.SlopeNormal and NY > 0.45 then return true end
        local FeetY = Down.Position.Y
        local Low = Workspace:Raycast(Vector3.new(Org.X, FeetY + 0.2, Org.Z), Dir * 3.5, P)
        if not Low then return false end

        if Low.Normal.Y > 0.35 and Low.Normal.Y < Cfg.SlopeNormal then return true end
        local Top = Workspace:Raycast(Low.Position + Dir * 0.3 + Vector3.new(0, 5.5, 0), Vector3.new(0, -7, 0), P)
        if not Top or Top.Normal.Y < 0.7 then return false end
        local H = Top.Position.Y - FeetY
        return H >= Cfg.StepMinHeight and H <= Cfg.StepMaxHeight
    end

    function Functions.IsCrouchForced()
        local AR = Globals.AntiRush
        return AR ~= nil and (AR.Drop > 0.1 or AR.Wants == true)
    end

    function Functions.AntiRushStep(Dt)
        local Character, Humanoid, RootPart = GetRefs()
        local AR = Globals.AntiRush
        if not AR or not Character or not Humanoid or not RootPart then return 0 end
        local Floor = GetFloor()
        local IsFools = Floor == "Fools" or Floor == "OldHotel"
        local InMinecart = Functions.GetMinecart()
        local Safe = Humanoid.Health > 0 and not RootPart.Anchored
            and Character:GetAttribute("Hiding") ~= true and not InMinecart
        local Now = tick()

        local Found = false
        if (State.AntiRush or State.AntiAmbush) and Safe then
            local Entity, Kind, Dist = Functions.GetActiveRushEntity()
            if Entity then
                Found = true
                AR.Kind, AR.Dist = Kind, Dist
                AR.ThreatUntil = Now + Cfg.ThreatHold
            elseif AR.ThreatUntil and Now < AR.ThreatUntil then
                Found = true
            else
                AR.Kind, AR.Dist = nil, nil
            end
        else
            AR.Kind, AR.Dist = nil, nil
            AR.ThreatUntil = nil
        end
        AR.Wants = Found and Safe

        local Danger = AR.Kind == "Ambush" or (AR.Kind ~= nil and AR.Dist ~= nil and AR.Dist < Cfg.StepBlockRange)
        if AR.Wants and not IsFools and not Danger then
            if Functions.DetectStepAhead() then
                AR.StepHits = (AR.StepHits or 0) + 1
                if AR.StepHits >= Cfg.StepConfirm then AR.StepHold = Now + Cfg.StepHold end
            else
                AR.StepHits = 0
            end
        else
            AR.StepHits = 0
            if Danger or not AR.Wants then AR.StepHold = nil end
        end
        local StepUp = AR.StepHold ~= nil and Now < AR.StepHold

        Functions.SetAntiRushSink(AR.Wants and not IsFools and not StepUp)
        EaseHip(AR, Humanoid, Dt)
        AR.Drop = AR.Saved and math.max(0, AR.Saved.Hip - Humanoid.HipHeight) or 0

        if (AR.Wants or AR.Drop > 0.05) and not StepUp then
            if AR.OldAutoJump == nil then AR.OldAutoJump = Humanoid.AutoJumpEnabled end
            if Humanoid.AutoJumpEnabled then Humanoid.AutoJumpEnabled = false end
            if not AR.JumpLocked then
                AR.JumpLocked = true
                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
            end
            if Humanoid.Jump then Humanoid.Jump = false end
        elseif AR.JumpLocked or AR.OldAutoJump ~= nil then
            if AR.OldAutoJump ~= nil then Humanoid.AutoJumpEnabled = AR.OldAutoJump; AR.OldAutoJump = nil end
            if AR.JumpLocked then
                AR.JumpLocked = false
                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            end
        end

        if AR.Sunk and (AR.Progress or 0) > 0.8 and not StepUp then
            local V = RootPart.AssemblyLinearVelocity
            if V.Y > Cfg.PopVelocity then
                RootPart.AssemblyLinearVelocity = Vector3.new(V.X, 0, V.Z)
            end
        end

        return AR.Drop
    end

    function Module.Cleanup()
        State.AntiRush = false
        State.AntiAmbush = false
        local AR = Globals.AntiRush
        local _, Humanoid = GetRefs()
        if AR then
            AR.Sunk = false
            local Saved = AR.Saved
            if Saved then
                RestoreSizes(Saved)
                if Humanoid and Humanoid.Parent then Humanoid.HipHeight = Saved.Hip end
                if Saved.Att and Saved.Att.Parent then Saved.Att.Position = Saved.AttPos end
                AR.Saved = nil
            end
            AR.OldHip = nil
            AR.Drop = 0
            AR.Wants = false
            if Humanoid and Humanoid.Parent then
                if AR.OldAutoJump ~= nil then Humanoid.AutoJumpEnabled = AR.OldAutoJump; AR.OldAutoJump = nil end
                if AR.JumpLocked then AR.JumpLocked = false; Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
            end
        end
        for _, Name in ipairs({ "RushAdded", "RushRemoved" }) do
            local C = Connections[Name]
            if C then pcall(function() C:Disconnect() end); Connections[Name] = nil end
        end
    end

    return Module
end

return Module
