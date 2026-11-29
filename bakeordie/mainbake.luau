if not game:IsLoaded() then game.Loaded:Wait() end

local Genv = (getgenv and getgenv()) or _G
if Genv.MonsterHubUnload then pcall(Genv.MonsterHubUnload) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local LIBRARY_URL = "https://raw.githubusercontent.com/congkun432-ops/CongSkibidiHub/refs/heads/main/menu_raw"
local BASE_URL = "https://raw.githubusercontent.com/congkun432-ops/CongSkibidiHub/refs/heads/main/bakeordie/"
local MAIN_URL = BASE_URL .. "mainbake.luau"
local RESUME_FILE = "MonsterHub_resume.txt"
local LANG_FILE = "MonsterHub_lang.txt"

local Library = loadstring(game:HttpGet(LIBRARY_URL))()
local function Fetch(Name)
    local Ok, Result = pcall(function()
        local Chunk, CompileError = loadstring(game:HttpGet(BASE_URL .. Name), "=" .. Name)
        assert(Chunk, CompileError)
        return Chunk()
    end)
    if not Ok then warn("[Monster Hub] không tải được " .. Name .. ": " .. tostring(Result)) end
    return Ok and Result or nil
end

local LangData = Fetch("lang.luau")
if type(LangData) ~= "table" or type(LangData.Text) ~= "table" then
    LangData = { Text = {}, Langs = { "vi", "en", "pt" }, Names = { vi = "Tiếng Việt", en = "English", pt = "Português" } }
end
local Text, LANGS, LANG_NAMES = LangData.Text, LangData.Langs, LangData.Names
local EspFactory = Fetch("esp.luau")

-- Ngôn ngữ dùng chung với thư viện menu (CyberVibe tự lưu lựa chọn vào CyberVibe_Settings.json)
local Lang = "vi"
do
    local Ok, Current = pcall(function() return Library:GetLanguage() end)
    for _, Code in ipairs(LANGS) do
        if Ok and Code == Current then Lang = Current end
    end
    local FileOk, Saved = pcall(function()
        if isfile and readfile and isfile(LANG_FILE) then return readfile(LANG_FILE) end
    end)
    if FileOk and type(Saved) == "string" then
        Saved = string.match(Saved, "^%s*(%a+)")
        for _, Code in ipairs(LANGS) do
            if Code == Saved then Lang = Code end
        end
    end
end

local function LangIndex()
    for Index, Code in ipairs(LANGS) do
        if Code == Lang then return Index end
    end
    return 1
end

local function T(Key, ...)
    local Entry = Text[Key]
    local Result = Entry and (Entry[LangIndex()] or Entry[2] or Entry[1]) or Key
    if select("#", ...) > 0 then
        local Ok, Formatted = pcall(string.format, Result, ...)
        if Ok then return Formatted end
    end
    return Result
end

-- Danh sách nhãn cho dropdown từ danh sách id
local function Labels(Prefix, Ids)
    local List = {}
    for Index, Id in ipairs(Ids) do List[Index] = T(Prefix .. Id) end
    return List
end

-- Nhãn -> id (nhận nhãn của MỌI ngôn ngữ, nên config cũ lưu tiếng Việt vẫn đọc được)
local function IdFromLabel(Prefix, Ids, Label)
    for _, Id in ipairs(Ids) do
        local Entry = Text[Prefix .. Id]
        if Entry then
            for _, Name in ipairs(Entry) do
                if Name == Label then return Id end
            end
        end
        if Id == Label then return Id end
    end
end

local function LabelsToSet(Prefix, Ids, List)
    local Set = {}
    for _, Label in ipairs(List) do
        local Id = IdFromLabel(Prefix, Ids, Label)
        if Id then Set[Id] = true end
    end
    return Set
end

-- ============================================================
-- 3. CORE
-- ============================================================
local DEFAULTS = {
    KillAura = false, AuraDelay = 0.1, AuraRange = 30, AuraSlot = 1,
    Noclip = false, SpeedBoost = false, SpeedValue = 30, InstantInteract = false,
    CollectRange = 100, InstantReload = false,
    GunAura = false, GunSlot = 1, RapidGun = false, RapidGunDelay = 0,
    RapidMelee = false, RapidMeleeDelay = 0,
    ArmHide = false, SkipCutscene = false, InfiniteJump = false,
    Fly = false, FlySpeed = 60, ThirdPerson = false, MaxZoom = 128,
}
local State = {}
local function ResetState()
    for Key, Value in pairs(DEFAULTS) do State[Key] = Value end
end
ResetState()

local Window, PlayerTab, FarmTab
local Remotes
local SafeRemote

local Generation = 0       -- tăng mỗi lần dọn dẹp, mọi vòng lặp cũ tự thoát
local Loops = {}
local Connections = {}
local Unloaders = {}

local function Guard(_, Fn)
    pcall(Fn)
end

local function Track(Connection)
    table.insert(Connections, Connection)
    return Connection
end

local function OnUnload(Fn)
    table.insert(Unloaders, Fn)
end

local function SetLoop(Name, Enabled, Step, Body)
    if not Enabled then
        Loops[Name] = nil
        return
    end
    if Loops[Name] then return end
    local Token = {}
    Loops[Name] = Token
    task.spawn(function()
        while Loops[Name] == Token do
            pcall(Body)
            local Wait = type(Step) == "function" and Step() or Step
            task.wait(Wait)
        end
    end)
end

-- Vòng lặp nền chạy suốt đời menu: Every(khoảng nghỉ, điều kiện, hàm)
local function Every(Interval, Condition, Fn)
    local Gen = Generation
    task.spawn(function()
        while Gen == Generation do
            task.wait(Interval)
            if Gen ~= Generation then break end
            if Condition() then pcall(Fn) end
        end
    end)
end

local ItemData = {}
local TagCache = {}

task.spawn(function()
    local Success, Result = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Client", 30):WaitForChild("ClientRemotes", 30))
    end)
    if Success and type(Result) == "table" then Remotes = Result end
end)

do
    local Success, ObjectsLibrary = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Shared", 15):WaitForChild("ObjectsLibrary", 15))
    end)
    if Success and type(ObjectsLibrary) == "table" and type(ObjectsLibrary.Objects) == "table" then
        for Name, Data in pairs(ObjectsLibrary.Objects) do
            if type(Data) == "table" then ItemData[Name] = Data end
        end
    end
end

task.spawn(function()
    local Success, Result = pcall(function()
        return ReplicatedStorage:WaitForChild("ZAP", 30):WaitForChild("ZAP_RELIABLE", 30)
    end)
    if Success and Result then SafeRemote = Result end
end)

local function GetCharacter()
    local Character = LocalPlayer.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    if Character and Humanoid and Root and Humanoid.Health > 0 then
        return Character, Humanoid, Root
    end
end

local function GetObjectPosition(Object)
    local Success, Position = pcall(function() return Object:GetPivot().Position end)
    if Success then return Position end
end

local function GetMonsterPosition(Monster)
    local Part = Monster:FindFirstChild("HumanoidRootPart")
        or Monster.PrimaryPart
        or Monster:FindFirstChildWhichIsA("BasePart", true)
    return Part and Part.Position
end

local function GetItemTags(Name)
    local Cached = TagCache[Name]
    if Cached then return Cached end
    local Data = ItemData[Name]
    if not Data then return {} end
    local Tags = {}
    if type(Data.Tags) == "table" then
        for Key, Value in pairs(Data.Tags) do
            if type(Value) == "string" then
                Tags[Value] = true
            elseif type(Key) == "string" and Value then
                Tags[Key] = true
            end
        end
    end
    if next(Tags) == nil and Data.StackGroup then
        Tags[Data.StackGroup] = true
    end
    TagCache[Name] = Tags
    return Tags
end

local function HasTag(Name, Tag)
    return GetItemTags(Name)[Tag] == true
end

local function GetZapRemote(Name)
    local Folder = ReplicatedStorage:FindFirstChild("ZAP")
    return Folder and Folder:FindFirstChild(Name)
end

local function SafeRequire(Path)
    local Node = ReplicatedStorage
    for _, Name in ipairs(Path) do
        Node = Node and Node:FindFirstChild(Name)
    end
    if not Node then return end
    local Ok, Result = pcall(require, Node)
    if Ok and type(Result) == "table" then return Result end
end

local InventoryModule
local function GetInventory()
    InventoryModule = InventoryModule or SafeRequire({ "Client", "Systems", "Inventory" })
    return InventoryModule
end

local CharacterModule
local function GetController()
    CharacterModule = CharacterModule or SafeRequire({ "Client", "Systems", "CharacterController" })
    local Fn = CharacterModule and CharacterModule.setIsFiring
    if type(Fn) ~= "function" then return end
    local Ok, A, B = pcall(debug.getupvalue, Fn, 1)
    if not Ok then return end
    if type(A) == "table" then return A end
    if type(B) == "table" then return B end
end

local function HubNotify(Type, Title, Content, Duration)
    pcall(function()
        Window:Notify({ Type = Type, Title = Title, Content = Content, Duration = Duration or 5 })
    end)
end

-- Danh sách module: Module("tên", function() ... end), chạy theo thứ tự khai báo
-- Khoá dùng chung: chỉ một tính năng tự động được dịch chuyển nhân vật tại một thời điểm
local AutoLock = { Busy = false }
local ModuleList = {}
local function Module(Name, Fn)
    table.insert(ModuleList, { Name = Name, Fn = Fn })
end

-- ============================================================
-- 4. MODULES
-- ============================================================

-- ------------------------------------------------------------
-- player
-- ------------------------------------------------------------
Module("player", function()
    Track(RunService.Heartbeat:Connect(function(DeltaTime)
        if not State.SpeedBoost then return end
        local _, Humanoid, Root = GetCharacter()
        if not Humanoid then return end
        local Direction = Humanoid.MoveDirection
        if Direction.Magnitude > 0 then
            Root.CFrame = Root.CFrame + Direction.Unit * State.SpeedValue * DeltaTime
        end
    end))

    local NoclipParts = {}

    Track(RunService.Stepped:Connect(function()
        if not State.Noclip then return end
        local Character = LocalPlayer.Character
        if not Character then return end
        for _, Part in ipairs(Character:GetDescendants()) do
            if Part:IsA("BasePart") and Part.CanCollide then
                NoclipParts[Part] = true
                Part.CanCollide = false
            end
        end
    end))

    local function SetNoclip(Enabled)
        State.Noclip = Enabled
        if Enabled then return end
        for Part in pairs(NoclipParts) do
            if Part.Parent then Part.CanCollide = true end
        end
        NoclipParts = {}
    end

    local PromptConnection

    local function MakePromptInstant(Prompt)
        if not Prompt:IsA("ProximityPrompt") then return end
        if Prompt:GetAttribute("HoldDuration_Old") == nil then
            Prompt:SetAttribute("HoldDuration_Old", Prompt.HoldDuration)
        end
        Prompt.HoldDuration = 0
    end

    local function SetInstantInteract(Enabled)
        State.InstantInteract = Enabled
        if PromptConnection then
            PromptConnection:Disconnect()
            PromptConnection = nil
        end
        if Enabled then
            for _, Descendant in ipairs(workspace:GetDescendants()) do
                MakePromptInstant(Descendant)
            end
            PromptConnection = workspace.DescendantAdded:Connect(function(Descendant)
                if Descendant:IsA("ProximityPrompt") then
                    task.defer(MakePromptInstant, Descendant)
                end
            end)
            return
        end
        for _, Descendant in ipairs(workspace:GetDescendants()) do
            if Descendant:IsA("ProximityPrompt") then
                local OldDuration = Descendant:GetAttribute("HoldDuration_Old")
                if OldDuration ~= nil then Descendant.HoldDuration = OldDuration end
            end
        end
    end

    -- Fly
    local FlyBody, FlyGyro
    local FlyUpUntil = 0
    local Controls

    task.spawn(function()
        local Success, Result = pcall(function()
            local PlayerModule = LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 15)
            return require(PlayerModule):GetControls()
        end)
        if Success then Controls = Result end
    end)

    local function StopFly()
        if FlyBody then FlyBody:Destroy() FlyBody = nil end
        if FlyGyro then FlyGyro:Destroy() FlyGyro = nil end
        local Character = LocalPlayer.Character
        local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
        if Humanoid then Humanoid.PlatformStand = false end
    end

    local function SetFly(Enabled)
        State.Fly = Enabled
        if not Enabled then StopFly() end
    end

    Track(UserInputService.JumpRequest:Connect(function()
        FlyUpUntil = os.clock() + 0.2
        if State.InfiniteJump and not State.Fly then
            local _, Humanoid = GetCharacter()
            if Humanoid then Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))

    Track(RunService.Heartbeat:Connect(function()
        if not State.Fly then return end
        local _, Humanoid, Root = GetCharacter()
        local Camera = workspace.CurrentCamera
        if not (Humanoid and Root and Camera) then return end

        if not (FlyBody and FlyBody.Parent == Root and FlyGyro and FlyGyro.Parent == Root) then
            if FlyBody then FlyBody:Destroy() end
            if FlyGyro then FlyGyro:Destroy() end
            FlyBody = Instance.new("BodyVelocity")
            FlyBody.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            FlyBody.Velocity = Vector3.zero
            FlyBody.Parent = Root
            FlyGyro = Instance.new("BodyGyro")
            FlyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
            FlyGyro.P = 90000
            FlyGyro.CFrame = Root.CFrame
            FlyGyro.Parent = Root
        end
        Humanoid.PlatformStand = true

        local Move
        if Controls then
            local Success, Result = pcall(function() return Controls:GetMoveVector() end)
            if Success then Move = Result end
        end
        if not Move then
            Move = Camera.CFrame:VectorToObjectSpace(Humanoid.MoveDirection)
        end

        local CameraCFrame = Camera.CFrame
        local Direction = Vector3.zero
        local Flat = Vector3.new(Move.X, 0, Move.Z)
        if Flat.Magnitude > 0.01 then
            Flat = Flat.Unit
            Direction = CameraCFrame.RightVector * Flat.X + CameraCFrame.LookVector * -Flat.Z
        end

        local Vertical = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) or os.clock() < FlyUpUntil then
            Vertical += 1
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
            Vertical -= 1
        end

        local Velocity = Direction + Vector3.new(0, Vertical, 0)
        if Velocity.Magnitude > 1 then Velocity = Velocity.Unit end
        FlyBody.Velocity = Velocity * State.FlySpeed

        local Look = Vector3.new(CameraCFrame.LookVector.X, 0, CameraCFrame.LookVector.Z)
        if Look.Magnitude > 0.01 then
            FlyGyro.CFrame = CFrame.lookAt(Root.Position, Root.Position + Look)
        end
    end))

    -- Third person
    local SavedCamera
    local PinningZoom = false
    local DesiredZoom = 12
    local ThirdPersonConnections = {}
    local CheckQueued = false

    local function CameraDistance()
        local Camera = workspace.CurrentCamera
        local Character = LocalPlayer.Character
        local Head = Character and Character:FindFirstChild("Head")
        if Camera and Head then
            return (Camera.CFrame.Position - Head.Position).Magnitude
        end
    end

    local function ApplyThirdPerson()
        LocalPlayer.CameraMode = Enum.CameraMode.Classic
        LocalPlayer.CameraMinZoomDistance = 0.5
        LocalPlayer.CameraMaxZoomDistance = State.MaxZoom
    end

    local function PinZoom(Distance)
        if PinningZoom then return end
        PinningZoom = true
        LocalPlayer.CameraMinZoomDistance = Distance
        LocalPlayer.CameraMaxZoomDistance = Distance
        task.delay(0.25, function()
            PinningZoom = false
            if State.ThirdPerson then ApplyThirdPerson() end
        end)
    end

    local function CheckThirdPerson(Force)
        if not State.ThirdPerson or PinningZoom then return end
        local Broken = LocalPlayer.CameraMode ~= Enum.CameraMode.Classic
            or LocalPlayer.CameraMaxZoomDistance ~= State.MaxZoom
            or LocalPlayer.CameraMinZoomDistance ~= 0.5
        if Broken then ApplyThirdPerson() end
        if Broken or Force then
            local Distance = CameraDistance()
            if Distance and Distance < 1.5 then PinZoom(DesiredZoom) end
        end
    end

    local function QueueCheck()
        if CheckQueued then return end
        CheckQueued = true
        task.defer(function()
            CheckQueued = false
            CheckThirdPerson(false)
        end)
    end

    local function SampleZoom()
        if PinningZoom then return end
        local Distance = CameraDistance()
        if Distance and Distance > 2 then
            DesiredZoom = math.min(Distance, State.MaxZoom)
        end
        CheckThirdPerson(false)
    end

    local function ClearThirdPersonConnections()
        for _, Connection in ipairs(ThirdPersonConnections) do Connection:Disconnect() end
        ThirdPersonConnections = {}
    end

    local SetArmHide

    local function SetThirdPerson(Enabled)
        State.ThirdPerson = Enabled
        SetArmHide(Enabled)
        ClearThirdPersonConnections()
        SetLoop("third_person", Enabled, 0.5, SampleZoom)
        if Enabled then
            if not SavedCamera then
                SavedCamera = {
                    Mode = LocalPlayer.CameraMode,
                    Min = LocalPlayer.CameraMinZoomDistance,
                    Max = LocalPlayer.CameraMaxZoomDistance,
                }
            end
            ApplyThirdPerson()
            for _, Property in ipairs({ "CameraMode", "CameraMinZoomDistance", "CameraMaxZoomDistance" }) do
                table.insert(ThirdPersonConnections, LocalPlayer:GetPropertyChangedSignal(Property):Connect(QueueCheck))
            end
            local Camera = workspace.CurrentCamera
            if Camera then
                table.insert(ThirdPersonConnections, Camera:GetPropertyChangedSignal("CameraType"):Connect(function()
                    task.delay(0.3, function() CheckThirdPerson(true) end)
                end))
            end
            local Distance = CameraDistance()
            if Distance and Distance < 1.5 then PinZoom(DesiredZoom) end
        elseif SavedCamera then
            LocalPlayer.CameraMode = SavedCamera.Mode
            LocalPlayer.CameraMinZoomDistance = SavedCamera.Min
            LocalPlayer.CameraMaxZoomDistance = SavedCamera.Max
            SavedCamera = nil
        end
    end

    Track(LocalPlayer.CharacterAdded:Connect(function()
        if State.ThirdPerson then
            task.delay(0.8, function() CheckThirdPerson(true) end)
        end
    end))

    -- Arm hide
    local ArmState = {
        Original = setmetatable({}, { __mode = "k" }),
        Cache = nil,
        LastSearch = 0,
        Connection = nil,
        Watching = nil,
        ShouldHide = false,
    }

    local function IsArmVisual(Object)
        return Object:IsA("BasePart") or Object:IsA("Decal") or Object:IsA("Texture")
    end

    local function HideArmPart(Part)
        if ArmState.Original[Part] == nil then ArmState.Original[Part] = Part.Transparency end
        if Part.Transparency ~= 1 then Part.Transparency = 1 end
    end

    local function FindArm()
        if ArmState.Cache and ArmState.Cache.Parent then return ArmState.Cache end
        ArmState.Cache = nil
        local Camera = workspace.CurrentCamera
        local Holder = Camera and Camera:FindFirstChild("FirstPersonArm")
        if not Holder then
            local Character = LocalPlayer.Character
            Holder = Character and Character:FindFirstChild("FirstPersonArm", true)
        end
        if not Holder and os.clock() - ArmState.LastSearch > 3 then
            ArmState.LastSearch = os.clock()
            Holder = workspace:FindFirstChild("FirstPersonArm", true)
        end
        if Holder then ArmState.Cache = Holder end
        return Holder
    end

    local function WatchArm(Holder)
        if ArmState.Watching == Holder then return end
        if ArmState.Connection then
            ArmState.Connection:Disconnect()
            ArmState.Connection = nil
        end
        ArmState.Watching = Holder
        if Holder then
            ArmState.Connection = Holder.DescendantAdded:Connect(function(Descendant)
                if State.ArmHide and ArmState.ShouldHide and IsArmVisual(Descendant) then
                    pcall(HideArmPart, Descendant)
                end
            end)
        end
    end

    local function RestoreArm()
        for Part, Original in pairs(ArmState.Original) do
            pcall(function() Part.Transparency = Original end)
        end
        table.clear(ArmState.Original)
    end

    local function IsFirstPerson()
        local Camera = workspace.CurrentCamera
        if not Camera then return false end
        local Character = LocalPlayer.Character
        local Head = Character and Character:FindFirstChild("Head")
        if Head and Head.LocalTransparencyModifier >= 0.9 then return true end
        if (Camera.CFrame.Position - Camera.Focus.Position).Magnitude < 2 then return true end
        local Distance = CameraDistance()
        return Distance ~= nil and Distance < 2
    end

    local function UpdateArm()
        local Holder = FindArm()
        if not Holder then return end
        WatchArm(Holder)
        ArmState.ShouldHide = not IsFirstPerson()

        local function Apply(Part)
            if ArmState.ShouldHide then
                HideArmPart(Part)
            else
                local Original = ArmState.Original[Part]
                if Original ~= nil then
                    Part.Transparency = Original
                    ArmState.Original[Part] = nil
                end
            end
        end
        if IsArmVisual(Holder) then Apply(Holder) end
        for _, Descendant in ipairs(Holder:GetDescendants()) do
            if IsArmVisual(Descendant) then Apply(Descendant) end
        end
    end

    SetArmHide = function(Enabled)
        State.ArmHide = Enabled
        SetLoop("arm_hide", Enabled, 0.1, UpdateArm)
        if not Enabled then
            RestoreArm()
            WatchArm(nil)
            ArmState.ShouldHide = false
        end
    end

    OnUnload(function()
        SetNoclip(false)
        SetFly(false)
        SetInstantInteract(false)
        SetThirdPerson(false)
    end)

    -- UI
    PlayerTab:AddSwitch(T("player.speed"), false, function(Enabled) State.SpeedBoost = Enabled end, "speed")
    PlayerTab:AddSlider(T("player.speed_value"), 1, 200, State.SpeedValue, function(Value)
        State.SpeedValue = math.clamp(Value, 1, 200)
    end, 0, "speed_value")
    PlayerTab:AddSwitch(T("player.fly"), false, SetFly, "fly")
    PlayerTab:AddSlider(T("player.fly_speed"), 10, 300, State.FlySpeed, function(Value)
        State.FlySpeed = math.clamp(Value, 10, 300)
    end, 0, "fly_speed")
    PlayerTab:AddSwitch(T("player.noclip"), false, SetNoclip, "noclip")
    PlayerTab:AddSwitch(T("player.infjump"), false, function(Enabled) State.InfiniteJump = Enabled end, "infinite_jump")
    PlayerTab:AddSwitch(T("player.instant"), false, SetInstantInteract, "instant_interact")
    PlayerTab:AddSwitch(T("player.third"), false, SetThirdPerson, "third_person")
    PlayerTab:AddSlider(T("player.zoom"), 20, 500, State.MaxZoom, function(Value)
        State.MaxZoom = math.clamp(Value, 20, 500)
    end, 0, "max_zoom")
end)

-- ------------------------------------------------------------
-- combat
-- ------------------------------------------------------------
Module("combat", function()
    local ATTACK_PAUSE = 0.03

    local function RunKillAura()
        local _, _, Root = GetCharacter()
        local Folder = workspace:FindFirstChild("Monsters")
        if not (Root and Folder) then return end

        local Targets = {}
        for _, Monster in ipairs(Folder:GetChildren()) do
            local Humanoid = Monster:FindFirstChildOfClass("Humanoid")
            if not Humanoid or Humanoid.Health > 0 then
                local Position = GetMonsterPosition(Monster)
                if Position and (Position - Root.Position).Magnitude <= State.AuraRange then
                    table.insert(Targets, Monster)
                end
            end
        end
        if #Targets == 0 then return end

        pcall(function() Remotes.heldObjectReplication.useTool.fire() end)
        task.wait(State.AuraDelay)
        pcall(function()
            Remotes.meleeAttack.fire({
                monsters = Targets,
                activeSlot = State.AuraSlot,
                civilians = {},
            })
        end)
        task.wait(State.AuraDelay)
    end

    Every(ATTACK_PAUSE, function() return State.KillAura and Remotes end, RunKillAura)

    local DEFAULT_SHOT = "\000\a\216\131u\191/\180@\189\218\003\143\190\001\230\2546\196\016\149MB\191~\232B\1606\238>@\163[?\131\a_\190"

    local function SendReloadFor(Uuid)
        local Remote = GetZapRemote("ZAP_RELIABLE")
        if not (Uuid and Remote) then return false end
        local Buf = buffer.create(3 + #Uuid)
        buffer.writeu8(Buf, 0, 7)
        buffer.writeu16(Buf, 1, #Uuid)
        buffer.writestring(Buf, 3, Uuid)
        Remote:FireServer(Buf, {})
        return true
    end

    local function ReloadSlot(Slot)
        local Inventory = GetInventory()
        if not (Inventory and Slot) then return end
        local Ok, Slots = pcall(Inventory.getState)
        local Entry = Ok and Slots and Slots[Slot]
        local Object = Entry and Entry.storedObjects and Entry.storedObjects[1]
        local Uuid = Object and Object.slotObjectId
        if type(Uuid) ~= "string" then return end
        local Remote = Remotes and Remotes.heldObjectReplication and Remotes.heldObjectReplication.reloadTool
        if Remote and type(Remote.fire) == "function" then
            pcall(Remote.fire, Uuid)
        else
            pcall(SendReloadFor, Uuid)
        end
    end

    local LastReloadSent = 0

    local function RunInstantReload()
        local Controller = GetController()
        if not (Controller and Controller.reloading) then return end
        if os.clock() - LastReloadSent < 0.25 then return end
        LastReloadSent = os.clock()
        ReloadSlot(Controller.activeSlot)
    end

    local function SetInstantReload(Enabled)
        State.InstantReload = Enabled
        SetLoop("instant_reload", Enabled, 0.03, RunInstantReload)
    end

    local GUN_MAX_SHOTS_PER_TICK = 40
    local GunCursor = 0
    local GunShots = 0

    local GUN_FALLBACK_MAG = 12
    local AMMO_KEYS = { "ammo", "clip", "magazine", "bullets", "rounds" }
    local AMMO_SKIP = { "max", "reserve", "total", "capacity", "size", "spare" }

    local function ReadAmmo(Container, Depth)
        if type(Container) ~= "table" or Depth > 2 then return end
        for Key, Value in pairs(Container) do
            if type(Key) == "string" and type(Value) == "number" then
                local Lower = string.lower(Key)
                local Skip = false
                for _, Word in ipairs(AMMO_SKIP) do
                    if string.find(Lower, Word, 1, true) then Skip = true break end
                end
                if not Skip then
                    for _, Word in ipairs(AMMO_KEYS) do
                        if string.find(Lower, Word, 1, true) then return Value end
                    end
                end
            end
        end
        for _, Value in pairs(Container) do
            if type(Value) == "table" then
                local Found = ReadAmmo(Value, Depth + 1)
                if Found ~= nil then return Found end
            end
        end
    end

    local function GetGunAmmo(Slot)
        local Inventory = GetInventory()
        local Ok, Slots = pcall(function() return Inventory and Inventory.getState() end)
        local Entry = Ok and Slots and Slots[Slot]
        local Object = Entry and Entry.storedObjects and Entry.storedObjects[1]
        local Ammo = ReadAmmo(Object, 0)
        if Ammo == nil then Ammo = ReadAmmo(Entry, 0) end
        if Ammo == nil then Ammo = ReadAmmo(GetController(), 1) end
        return Ammo
    end

    local LastGunReload = 0

    local function AutoReloadGun()
        local Ammo = GetGunAmmo(State.GunSlot)
        local NeedReload
        if Ammo ~= nil then
            NeedReload = Ammo <= 0
        else
            NeedReload = GunShots >= GUN_FALLBACK_MAG
        end
        if NeedReload and os.clock() - LastGunReload > 0.5 then
            LastGunReload = os.clock()
            GunShots = 0
            ReloadSlot(State.GunSlot)
        end
    end

    local function BuildShot(Slot, Direction, HitPosition, Normal)
        local Buf = buffer.fromstring(DEFAULT_SHOT)
        buffer.writeu8(Buf, 1, Slot)
        buffer.writef32(Buf, 2, Direction.X)
        buffer.writef32(Buf, 6, Direction.Y)
        buffer.writef32(Buf, 10, Direction.Z)
        buffer.writef32(Buf, 15, HitPosition.X)
        buffer.writef32(Buf, 19, HitPosition.Y)
        buffer.writef32(Buf, 23, HitPosition.Z)
        if Normal then
            buffer.writef32(Buf, 27, Normal.X)
            buffer.writef32(Buf, 31, Normal.Y)
            buffer.writef32(Buf, 35, Normal.Z)
        end
        return Buf
    end

    local function RunGunAura()
        local Character, _, Root = GetCharacter()
        local Folder = workspace:FindFirstChild("Monsters")
        local Remote = GetZapRemote("ZAP_UNRELIABLE_0")
        if not (Character and Root and Folder and Remote) then return end

        local Head = Character:FindFirstChild("Head")
        local Origin = Head and Head.Position or Root.Position
        local RangeSquared = State.AuraRange * State.AuraRange

        local Targets = {}
        for _, Monster in ipairs(Folder:GetChildren()) do
            local Humanoid = Monster:FindFirstChildOfClass("Humanoid")
            if Humanoid and Humanoid.Health > 0 then
                local Position = GetMonsterPosition(Monster)
                if Position then
                    local Offset = Position - Origin
                    if Offset:Dot(Offset) <= RangeSquared then
                        table.insert(Targets, { Humanoid = Humanoid, Position = Position })
                    end
                end
            end
        end
        local Count = #Targets
        if Count == 0 then return end

        local Controller = GetController()
        if Controller and Controller.reloading then return end
        AutoReloadGun()

        for _ = 1, math.min(Count, GUN_MAX_SHOTS_PER_TICK) do
            GunCursor = GunCursor % Count + 1
            local Target = Targets[GunCursor]
            local Direction = Target.Position - Origin
            if Direction.Magnitude > 0.001 then
                Remote:FireServer(BuildShot(State.GunSlot, Direction.Unit, Target.Position), { Target.Humanoid })
                GunShots += 1
                if GetGunAmmo(State.GunSlot) == nil and GunShots >= GUN_FALLBACK_MAG then break end
            end
        end
        AutoReloadGun()
    end

    local function SetGunAura(Enabled)
        State.GunAura = Enabled
        if Enabled then
            GunShots = 0
            if Remotes then
                pcall(function() Remotes.switchSlot.fire(State.GunSlot) end)
            end
        end
        SetLoop("gun_aura", Enabled, function() return math.max(0.01, State.AuraDelay) end, RunGunAura)
    end

    -- Rapid fire / melee
    local Firing = { Mouse = false, Touches = {} }
    local FireButton

    local function ActionButtonRoot(Input)
        local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local Mobile = PlayerGui and PlayerGui:FindFirstChild("MobileControls")
        if not Mobile then
            local Camera = workspace.CurrentCamera
            if Camera ~= nil and Input.Position.X > Camera.ViewportSize.X * 0.5 then return "any" end
            return nil
        end
        local Ok, Objects = pcall(function()
            return PlayerGui:GetGuiObjectsAtPosition(Input.Position.X, Input.Position.Y)
        end)
        if Ok then
            for _, Object in ipairs(Objects) do
                if Object:IsDescendantOf(Mobile) then
                    local Root = Object
                    while Root.Parent and Root.Parent ~= Mobile do Root = Root.Parent end
                    return Root
                end
            end
        end
        return nil
    end

    local function LearnFireButton(Input, Root)
        for _ = 1, 4 do
            RunService.RenderStepped:Wait()
            local Controller = GetController()
            if Controller and Controller.isFiring then
                FireButton = Root
                if Input.UserInputState ~= Enum.UserInputState.End then
                    Firing.Touches[Input] = true
                end
                return
            end
        end
    end

    Track(UserInputService.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            if not UserInputService:GetFocusedTextBox() then Firing.Mouse = true end
        elseif Input.UserInputType == Enum.UserInputType.Touch then
            local Root = ActionButtonRoot(Input)
            if Root == "any" then
                Firing.Touches[Input] = true
            elseif Root then
                if FireButton and not FireButton.Parent then FireButton = nil end
                if FireButton then
                    if Root == FireButton then Firing.Touches[Input] = true end
                elseif State.RapidGun then
                    task.spawn(LearnFireButton, Input, Root)
                end
            end
        end
    end))

    Track(UserInputService.InputEnded:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            Firing.Mouse = false
        elseif Input.UserInputType == Enum.UserInputType.Touch then
            Firing.Touches[Input] = nil
        end
    end))

    local function IsFiring()
        if Firing.Mouse then
            if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then return true end
            Firing.Mouse = false
        end
        return next(Firing.Touches) ~= nil
    end

    local RapidOriginal = setmetatable({}, { __mode = "k" })
    local GUN_FIELDS = { "fireRate", "burstCooldown", "windupDuration", "visualKickBack" }
    local MELEE_FIELDS = { "attackDebounce" }

    local function Override(Controller, Field, Value)
        if Controller[Field] == nil then return end
        local Saved = RapidOriginal[Controller]
        if not Saved then
            Saved = {}
            RapidOriginal[Controller] = Saved
        end
        if Saved[Field] == nil then Saved[Field] = Controller[Field] end
        Controller[Field] = Value
    end

    local function RestoreFields(Fields)
        for Controller, Saved in pairs(RapidOriginal) do
            for _, Field in ipairs(Fields) do
                if Saved[Field] ~= nil then
                    pcall(function() Controller[Field] = Saved[Field] end)
                    Saved[Field] = nil
                end
            end
        end
    end

    local function RunRapidGun()
        local Controller = GetController()
        if not (Controller and Controller.fireRate ~= nil) then return end
        Override(Controller, "fireRate", State.RapidGunDelay)
        Override(Controller, "burstCooldown", 0)
        Override(Controller, "windupDuration", 0.05)
        Override(Controller, "visualKickBack", 0)
        if IsFiring() then Controller.isFiring = true end
    end

    local function RunRapidMelee()
        local Controller = GetController()
        if not (Controller and Controller.attackDebounce ~= nil) then return end
        Override(Controller, "attackDebounce", State.RapidMeleeDelay)
    end

    local function SetRapidGun(Enabled)
        State.RapidGun = Enabled
        SetLoop("rapid_gun", Enabled, 0, RunRapidGun)
        if not Enabled then RestoreFields(GUN_FIELDS) end
    end

    local function SetRapidMelee(Enabled)
        State.RapidMelee = Enabled
        SetLoop("rapid_melee", Enabled, 0.1, RunRapidMelee)
        if not Enabled then RestoreFields(MELEE_FIELDS) end
    end

    OnUnload(function()
        SetGunAura(false)
        SetInstantReload(false)
        SetRapidGun(false)
        SetRapidMelee(false)
    end)

    -- UI
    local AuraSection = FarmTab:AddSection(T("combat.aura_section"), true)
    AuraSection:AddSwitch(T("combat.aura"), false, function(Enabled) State.KillAura = Enabled end, "aura_enabled")
    AuraSection:AddSwitch(T("combat.gun_aura"), false, SetGunAura, "gun_aura")
    AuraSection:AddSlider(T("combat.aura_speed"), 0.01, 0.1, State.AuraDelay, function(Value)
        State.AuraDelay = math.clamp(Value, 0.01, 0.1)
    end, 2, "aura_speed")
    AuraSection:AddSlider(T("combat.range"), 1, 1000, State.AuraRange, function(Value)
        State.AuraRange = math.clamp(Value, 1, 1000)
    end, 0, "aura_range")

    local SlotOptions = {}
    for Slot = 1, 9 do SlotOptions[Slot] = tostring(Slot) end
    AuraSection:AddDropdown(T("combat.weapon_slot"), SlotOptions, function(Choice)
        State.AuraSlot = tonumber(Choice) or 1
    end, "aura_slot")
    AuraSection:AddDropdown(T("combat.gun_slot"), SlotOptions, function(Choice)
        State.GunSlot = tonumber(Choice) or 1
        if State.GunAura and Remotes then
            pcall(function() Remotes.switchSlot.fire(State.GunSlot) end)
        end
    end, "gun_slot")

    local RapidSection = FarmTab:AddSection(T("combat.rapid_section"), true)
    RapidSection:AddSwitch(T("combat.rapid_gun"), false, SetRapidGun, "rapid_gun")
    RapidSection:AddSlider(T("combat.fire_rate"), 0, 0.3, State.RapidGunDelay, function(Value)
        State.RapidGunDelay = math.clamp(Value, 0, 0.3)
    end, 2, "rapid_gun_delay")
    RapidSection:AddSwitch(T("combat.reload"), false, SetInstantReload, "instant_reload")
    RapidSection:AddSwitch(T("combat.rapid_melee"), false, SetRapidMelee, "rapid_melee")
    RapidSection:AddSlider(T("combat.melee_speed"), 0, 0.3, State.RapidMeleeDelay, function(Value)
        State.RapidMeleeDelay = math.clamp(Value, 0, 0.3)
    end, 2, "rapid_melee_delay")
end)

-- ------------------------------------------------------------
-- collect (auto pickup + auto grind)
-- ------------------------------------------------------------
-- Category id: Ingredient / Item / Material / Corpse / Medical (nhãn hiển thị lấy từ Text "cat.*")
local COLLECT_CATEGORIES = { "Ingredient", "Item", "Material", "Corpse", "Medical", "Pie" }
local GRIND_CATEGORIES = { "Material", "Corpse", "Pie" }

-- Nhãn cho nhóm "Bánh" (lang.luau tải từ xa có thể chưa có khóa này)
if Text["cat.Pie"] == nil then Text["cat.Pie"] = { "Bánh", "Pie" } end

Module("collect", function()
    local COLLECT_INTERVAL = 0.25
    local PICKUP_RETRY = 1
    local PickupAttempts = {}

    local function FindPickups(Accepts)
        local Pickups = {}
        local _, _, Root = GetCharacter()
        local Folder = workspace:FindFirstChild("Interactables")
        if not (Root and Folder) then return Pickups end
        local Now = os.clock()
        for _, Object in ipairs(Folder:GetChildren()) do
            local Id = Object:GetAttribute("ObjectUUID")
            if type(Id) == "string" and Accepts(Object) then
                local Position = GetObjectPosition(Object)
                local Distance = Position and (Position - Root.Position).Magnitude
                local LastAttempt = PickupAttempts[Id]
                if not (LastAttempt and Now - LastAttempt <= PICKUP_RETRY)
                    and Distance and Distance <= State.CollectRange then
                    table.insert(Pickups, { Object = Object, Id = Id })
                end
            end
        end
        return Pickups
    end

    local function Pickup(Id)
        PickupAttempts[Id] = os.clock()
        pcall(function() Remotes.pickupObject.fire(Id) end)
    end

    local Collect = { Selected = {}, Enabled = false, Allowed = {} }

    local function ToSet(List)
        local Set = {}
        for _, Name in ipairs(List) do Set[Name] = true end
        return Set
    end

    local FallbackSets = {
        Ingredient = ToSet({
            "Apple", "Banana", "Blackberry", "Blueberry", "CactusMeat", "Carrot", "Cheese", "CherryBomb",
            "Chicken", "ChiliPepper", "ChocolateMilk", "Coconut", "Corn", "Cranberry", "DevilEgg", "Doomberry",
            "EasterEgg", "Egg", "Eggplant", "EnragedYeast", "ExplosiveMeat", "flour", "GhostPepper",
            "Gingerbread", "GoldenApple", "GoldenCarrot", "Grape", "GreenJelly", "GreenPea", "HyperYeast",
            "IceCream", "Mango", "Marshmallow", "Meat", "Milk", "Mushroom", "Onion", "Orange", "OrangeJelly",
            "Peanut", "Pickle", "PieDough", "PinkJelly", "PinkPricklyPear", "Pineapple", "Potato", "PricklyPear",
            "Pumpkin", "RadioactiveApple", "RadioactiveBanana", "RadioactiveCarrot", "RadioactiveCorn",
            "RadioactiveEgg", "RadioactiveRatMeat", "RatMeat", "RedPricklyPear", "Squash", "Strawberry",
            "SweetPotato", "Tamarind", "Tomato", "Turkey", "Watermelon", "Yeast",
        }),
        Material = ToSet({
            "BrokenLantern", "CarBattery", "CrackedBell", "CrushedCan", "Gear", "GoldFlakes", "IronScrap",
            "Lamp", "Lantern", "MetalBarrel", "MetalBucket", "MetalGear", "MetalScrap", "Nail", "Nut",
            "OldBattery", "OldCan", "Painting", "RefinedSteel", "RockingChair", "Skull", "SteelOfMars", "Teapot",
            "Toaster", "VintageTV", "Wheel", "WheelBarrow", "WoodChair", "WoodenNail", "WoodStool",
        }),
        Medical = ToSet({ "Bandage", "FirstAidKit", "ReviveKit" }),
    }

    local CategoryCache = {}

    -- Bánh: hầu hết có tên kết thúc bằng "Pie" (ApplePie...), một số ít thì không -> thêm vào PieExtra / tag "Pie"
    local PieExtra = ToSet({})
    function Collect.IsPie(Name)
        if PieExtra[Name] then return true end
        if Name:lower():sub(-3) == "pie" then return true end
        return HasTag(Name, "Pie")
    end

    function Collect.Classify(Name)
        local Cached = CategoryCache[Name]
        if Cached then return Cached end
        local Category = "Item"
        if HasTag(Name, "Corpse") then
            Category = "Corpse"
        elseif Collect.IsPie(Name) then
            Category = "Pie"
        elseif HasTag(Name, "Ingredient") or FallbackSets.Ingredient[Name] then
            Category = "Ingredient"
        elseif HasTag(Name, "CraftingPart") or FallbackSets.Material[Name] then
            Category = "Material"
        elseif FallbackSets.Medical[Name] then
            Category = "Medical"
        end
        CategoryCache[Name] = Category
        return Category
    end

    local function ClassifyPickup(Object)
        if Object:FindFirstChild("HumanoidRootPart") then return "Corpse" end
        return Collect.Classify(Object.Name)
    end

    function Collect.Refresh()
        Collect.Allowed = Collect.Enabled and Collect.Selected or {}
    end

    local CollectBlacklist = { Skull = true }

    function Collect.IsAllowed(Object)
        if CollectBlacklist[Object.Name] then return false end
        if Object:FindFirstChild("ProductPriceTag") then return false end
        return Collect.Allowed[ClassifyPickup(Object)] == true
    end

    Every(COLLECT_INTERVAL, function() return Remotes and next(Collect.Allowed) ~= nil end, function()
        for _, Pickable in ipairs(FindPickups(Collect.IsAllowed)) do
            Pickup(Pickable.Id)
        end
    end)

    local CollectSection = FarmTab:AddSection(T("collect.section"), false)
    CollectSection:AddSlider(T("collect.range"), 1, 2000, State.CollectRange, function(Value)
        State.CollectRange = math.clamp(Value, 1, 2000)
    end, 0, "collect_range")
    CollectSection:AddSwitch(T("collect.enable"), false, function(Enabled)
        Collect.Enabled = Enabled
        Collect.Refresh()
    end, "collect_enabled")
    CollectSection:AddMultiDropdown(T("collect.types"), Labels("cat.", COLLECT_CATEGORIES), function(List)
        Collect.Selected = LabelsToSet("cat.", COLLECT_CATEGORIES, List)
        Collect.Refresh()
    end, "collect_types", {})

    -- Grind
    local GRIND_BUFFER = "0\001"
    local GrindStations = { Material = "BlueprintsTable", Corpse = "Grinder" }  -- Pie chọn kệ riêng (PickSellDeposit)
    local STORED_NAME_KEYS = { "objectName", "name", "Name", "objectType", "type", "itemName", "item", "id", "objectId" }
    local Grind = { Selected = {}, Delay = 0.3 }

    local function StoredObjectName(Object)
        if type(Object) ~= "table" then return nil end
        for _, Key in ipairs(STORED_NAME_KEYS) do
            local Value = Object[Key]
            if type(Value) == "string" and ItemData[Value] then return Value end
        end
        for _, Value in pairs(Object) do
            if type(Value) == "string" and ItemData[Value] then return Value end
        end
        for _, Value in pairs(Object) do
            if type(Value) == "table" then
                for _, Inner in pairs(Value) do
                    if type(Inner) == "string" and ItemData[Inner] then return Inner end
                end
            end
        end
        for _, Key in ipairs(STORED_NAME_KEYS) do
            local Value = Object[Key]
            if type(Value) == "string" then return Value end
        end
        return nil
    end

    local function GetInventorySlots()
        local Inventory = GetInventory()
        if not Inventory then return nil end
        local Ok, Slots = pcall(Inventory.getState)
        if Ok and type(Slots) == "table" then return Slots end
        return nil
    end

    local function GetDepositPart(StationName)
        local Stations = workspace:FindFirstChild("Stations")
        local Station = Stations and Stations:FindFirstChild(StationName)
        return Station and Station:FindFirstChild("ObjectDeposit")
    end

    -- Bánh: có 4 kệ SellStand, mỗi kệ chứa 18 bánh -> đặt lần lượt từng kệ, đầy thì sang kệ kế
    local SELL_CAPACITY = 18
    local SELL_FULL_RETRY = 20      -- giây nghỉ trước khi thử lại một kệ đã đầy (kệ bán hết thì có chỗ)
    local SELL_FAILS_TO_FULL = 2    -- số lần đặt không giảm bánh trong kho liên tiếp thì coi là kệ từ chối (đầy)
    local SellStands = {}           -- [ObjectDeposit] = { Count, Fails, FullUntil }
    local PendingDeposit

    local function SellDeposits()
        local List = {}
        local Stations = workspace:FindFirstChild("Stations")
        if not Stations then return List end
        for _, Station in ipairs(Stations:GetChildren()) do
            if Station.Name == "SellStand" then
                local Deposit = Station:FindFirstChild("ObjectDeposit")
                if Deposit then table.insert(List, Deposit) end
            end
        end
        return List
    end

    local function PickSellDeposit()
        local Now = os.clock()
        for _, Deposit in ipairs(SellDeposits()) do
            local Info = SellStands[Deposit]
            if not Info then
                Info = { Count = 0, Fails = 0, FullUntil = 0 }
                SellStands[Deposit] = Info
            end
            if Info.FullUntil > 0 and Now >= Info.FullUntil then
                Info.Count, Info.Fails, Info.FullUntil = 0, 0, 0
            end
            if Info.FullUntil == 0 then return Deposit end
        end
        return nil
    end

    local function SlotAmount(Slots, Slot)
        local Entry = Slots and Slots[Slot]
        if type(Entry) ~= "table" or type(Entry.storedObjects) ~= "table" then return 0 end
        local First = Entry.storedObjects[1]
        for _, Key in ipairs({ "count", "amount", "quantity", "stackSize" }) do
            if type(Entry[Key]) == "number" then return Entry[Key] end
            if type(First) == "table" and type(First[Key]) == "number" then return First[Key] end
        end
        return #Entry.storedObjects
    end

    -- Kiểm tra lần đặt trước: bánh trong kho có giảm không?
    local function ResolvePending()
        local Pending = PendingDeposit
        if not Pending then return end
        PendingDeposit = nil
        local Info = SellStands[Pending.Deposit]
        if not Info then return end
        local After = SlotAmount(GetInventorySlots(), Pending.Slot)
        if After < Pending.Before then
            Info.Fails = 0
            Info.Count += 1
            if Info.Count >= SELL_CAPACITY then Info.FullUntil = os.clock() + SELL_FULL_RETRY end
        else
            Info.Fails += 1
            if Info.Fails >= SELL_FAILS_TO_FULL then Info.FullUntil = os.clock() + SELL_FULL_RETRY end
        end
    end

    local function FindGrindJob()
        local Slots = GetInventorySlots()
        if not Slots then return nil end
        local Indexes = {}
        for Slot, Entry in pairs(Slots) do
            if type(Slot) == "number" and type(Entry) == "table" and type(Entry.storedObjects) == "table" then
                table.insert(Indexes, Slot)
            end
        end
        table.sort(Indexes)
        for _, Slot in ipairs(Indexes) do
            -- Bỏ qua ô vũ khí của Kill Aura và ô súng của Kill Gun
            if Slot == State.AuraSlot or Slot == State.GunSlot then continue end
            local Name = StoredObjectName(Slots[Slot].storedObjects[1])
            if Name then
                local Category = Collect.Classify(Name)
                if Category == "Pie" then
                    local Deposit = Grind.Selected.Pie and PickSellDeposit()
                    if Deposit then return Slot, Deposit, Category end
                else
                    local StationName = Grind.Selected[Category] and GrindStations[Category]
                    local Deposit = StationName and GetDepositPart(StationName)
                    if Deposit then return Slot, Deposit, Category end
                end
            end
        end
        return nil
    end

    local function RunGrind()
        ResolvePending()
        local Slot, Deposit, Category = FindGrindJob()
        local _, _, Root = GetCharacter()
        if not (Slot and Root) then return end
        local Remote = GetZapRemote("ZAP_RELIABLE")
        if not Remote then return end

        if Remotes and Remotes.switchSlot then
            pcall(function() Remotes.switchSlot.fire(Slot) end)
            task.wait(0.1)
        end
        if Category == "Pie" then
            PendingDeposit = { Slot = Slot, Deposit = Deposit, Before = SlotAmount(GetInventorySlots(), Slot) }
        end
        pcall(function()
            Remote:FireServer(buffer.fromstring(GRIND_BUFFER), { Deposit })
        end)
    end

    local function SetGrind(Enabled)
        SetLoop("grind", Enabled, function() return math.max(0.05, Grind.Delay) end, RunGrind)
    end

    OnUnload(function() SetGrind(false) end)

    local GrindSection = FarmTab:AddSection(T("grind.section"), false)
    GrindSection:AddSwitch(T("grind.enable"), false, SetGrind, "grind_enabled")
    GrindSection:AddMultiDropdown(T("grind.types"), Labels("cat.", GRIND_CATEGORIES), function(List)
        Grind.Selected = LabelsToSet("cat.", GRIND_CATEGORIES, List)
    end, "grind_types", {})
    GrindSection:AddSlider(T("grind.speed"), 0.05, 2, Grind.Delay, function(Value)
        Grind.Delay = math.clamp(Value, 0.05, 2)
    end, 2, "grind_delay")
end)

-- ------------------------------------------------------------
-- acorn (farm hạt dẻ + hop server)
-- ------------------------------------------------------------
local ScriptStart = os.clock()

Module("acorn", function()
    local HOP_IDLE = 10
    local HOP_MIN_STAY = 25
    local MAX_HOPS = 40
    local FLY_SPEED = 130
    local MAX_TRIES = 3

    local Acorn = {
        Farm = false,
        Token = nil,
        Wake = nil,
        Origin = nil,
        Busy = false,
        Hopping = false,
        HopCount = 0,
        IdleSince = nil,
        Tries = setmetatable({}, { __mode = "k" }),
    }

    local function GetAcornFolder()
        return workspace:FindFirstChild("CandyAcornDrops")
    end

    local function FlyToPosition(Position, ShouldStop, Timeout)
        local Start = os.clock()
        while os.clock() - Start < (Timeout or 12) do
            if ShouldStop and ShouldStop() then return false end
            local _, _, Root = GetCharacter()
            if not Root then return false end
            local Delta = Position - Root.Position
            local Distance = Delta.Magnitude
            if Distance <= 2 then return true end
            local DeltaTime = RunService.Heartbeat:Wait()
            Root.AssemblyLinearVelocity = Vector3.zero
            Root.CFrame = Root.CFrame + Delta.Unit * math.min(Distance, FLY_SPEED * DeltaTime)
        end
        return false
    end

    local function NextAcorn(Folder, RootPosition)
        local Best, BestDistance
        for _, Child in ipairs(Folder:GetChildren()) do
            if (Acorn.Tries[Child] or 0) < MAX_TRIES then
                local Position = GetObjectPosition(Child)
                if Position then
                    local Distance = (Position - RootPosition).Magnitude
                    if not BestDistance or Distance < BestDistance then
                        Best, BestDistance = Child, Distance
                    end
                end
            end
        end
        return Best
    end

    local function RunAcornCollect()
        local Folder = GetAcornFolder()
        local _, _, Root = GetCharacter()
        if not (Folder and Root) then return 0, 0 end

        while Acorn.Farm do
            local _, _, CurrentRoot = GetCharacter()
            if not CurrentRoot then break end
            local Child = NextAcorn(Folder, CurrentRoot.Position)
            if not Child then break end
            if not Acorn.Origin then Acorn.Origin = CurrentRoot.CFrame end
            Acorn.Tries[Child] = (Acorn.Tries[Child] or 0) + 1
            local Position = GetObjectPosition(Child)
            if Position then
                local Hover = Position + Vector3.new(0, 1, 0)
                FlyToPosition(Hover, function()
                    return not Acorn.Farm or not Child.Parent
                end)
                local Until = os.clock() + 0.5
                while Acorn.Farm and Child.Parent and os.clock() < Until do
                    local _, _, Hold = GetCharacter()
                    if Hold then
                        Hold.AssemblyLinearVelocity = Vector3.zero
                        Hold.CFrame = CFrame.new(Hover) * (Hold.CFrame - Hold.Position)
                    end
                    task.wait(0.05)
                end
            end
        end

        local Pending, Total = 0, 0
        for _, Child in ipairs(Folder:GetChildren()) do
            Total += 1
            if (Acorn.Tries[Child] or 0) < MAX_TRIES then Pending += 1 end
        end

        if Pending == 0 and Acorn.Origin and Acorn.Farm then
            local Back = Acorn.Origin
            Acorn.Origin = nil
            FlyToPosition(Back.Position, function() return not Acorn.Farm end)
        end
        return Pending, Total
    end

    local function RunAcornOnce()
        if Acorn.Busy then return 1, 0 end
        Acorn.Busy = true
        local Ok, Pending, Total = pcall(RunAcornCollect)
        Acorn.Busy = false
        if not Ok then error(Pending, 0) end
        return Pending, Total
    end

    local function PickServer()
        local Ok, Result = pcall(function()
            local Url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
            return game:GetService("HttpService"):JSONDecode(game:HttpGet(Url))
        end)
        if not (Ok and type(Result) == "table" and type(Result.data) == "table") then return nil end
        local Choices = {}
        for _, Server in ipairs(Result.data) do
            if Server.id ~= game.JobId and type(Server.playing) == "number"
                and type(Server.maxPlayers) == "number" and Server.playing < Server.maxPlayers then
                table.insert(Choices, Server.id)
            end
        end
        if #Choices == 0 then return nil end
        return Choices[math.random(#Choices)]
    end

    local function HopServer()
        if Acorn.Hopping then return end
        if Acorn.HopCount >= MAX_HOPS then
            Acorn.Hopping = true
            return
        end
        Acorn.Hopping = true

        if writefile then pcall(writefile, RESUME_FILE, "acorn:" .. (Acorn.HopCount + 1)) end
        if queue_on_teleport then
            pcall(queue_on_teleport, string.format("loadstring(game:HttpGet(%q))()", MAIN_URL))
        end

        task.spawn(function()
            local TeleportService = game:GetService("TeleportService")
            for _ = 1, 6 do
                if not Acorn.Farm then break end
                local JobId = PickServer()
                pcall(function()
                    if JobId then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, JobId, LocalPlayer)
                    else
                        TeleportService:Teleport(game.PlaceId, LocalPlayer)
                    end
                end)
                task.wait(10)
            end
            Acorn.Hopping = false
        end)
    end

    local function SetAcorn(Enabled)
        Acorn.Farm = Enabled
        if not Enabled then
            Acorn.Token = nil
            if Acorn.Wake then pcall(function() Acorn.Wake:Fire() end) end
            local Back = Acorn.Origin
            Acorn.Origin = nil
            if Back then
                task.spawn(function()
                    FlyToPosition(Back.Position, function() return Acorn.Farm end)
                end)
            end
            return
        end
        Acorn.Tries = setmetatable({}, { __mode = "k" })
        Acorn.IdleSince = nil
        if Acorn.Token then return end
        local Token = {}
        Acorn.Token = Token
        task.spawn(function()
            while Acorn.Token == Token do
                Guard("acorn", function()
                    local Pending = RunAcornOnce()
                    if Pending == 0 then
                        Acorn.IdleSince = Acorn.IdleSince or os.clock()
                        if os.clock() - Acorn.IdleSince > HOP_IDLE and os.clock() - ScriptStart > HOP_MIN_STAY then
                            HopServer()
                        end
                    else
                        Acorn.IdleSince = nil
                    end
                end)
                local Folder = GetAcornFolder()
                if not Folder then
                    task.wait(3)
                elseif #Folder:GetChildren() == 0 then
                    local Event = Instance.new("BindableEvent")
                    Acorn.Wake = Event
                    local Connection = Folder.ChildAdded:Connect(function() Event:Fire() end)
                    task.delay(3, function() pcall(function() Event:Fire() end) end)
                    Event.Event:Wait()
                    Connection:Disconnect()
                    Event:Destroy()
                    Acorn.Wake = nil
                else
                    task.wait(0.2)
                end
            end
        end)
    end

    local Gen = Generation

    OnUnload(function()
        SetAcorn(false)
    end)

    local AcornSwitch = FarmTab:AddSwitch(T("acorn.farm"), false, SetAcorn, "auto_acorn")
    do
        local Ok, Content = pcall(function()
            if isfile and readfile and isfile(RESUME_FILE) then return readfile(RESUME_FILE) end
        end)
        if Ok and type(Content) == "string" then
            if delfile then pcall(delfile, RESUME_FILE) end
            local Count = tonumber(string.match(Content, "^acorn:(%d+)"))
            if Count then
                Acorn.HopCount = Count
                if Count < MAX_HOPS then
                    task.delay(4, function()
                        if Gen ~= Generation then return end
                        pcall(function() AcornSwitch:Set(true) end)
                        SetAcorn(true)
                    end)
                end
            end
        end
    end
end)

-- ------------------------------------------------------------
-- chest
-- ------------------------------------------------------------
local CHEST_TYPES = { "Chest", "Fridge", "Cactus" }

Module("chest", function()
    local function OpenSafe()
        if not SafeRemote then return end
        pcall(function()
            SafeRemote:FireServer(buffer.fromstring("G"), {})
        end)
    end

    local ChestState = {
        Opened = setmetatable({}, { __mode = "k" }),
        Origin = nil,
        Idle = false,
    }

    local function PromptPosition(Prompt, Fallback)
        local Parent = Prompt.Parent
        if Parent and Parent:IsA("BasePart") then return Parent.Position end
        if Parent and Parent:IsA("Attachment") then return Parent.WorldPosition end
        return Fallback
    end

    local function PressPrompt(Prompt)
        local HoldDuration, LineOfSight = Prompt.HoldDuration, Prompt.RequiresLineOfSight
        Prompt.HoldDuration = 0
        Prompt.RequiresLineOfSight = false
        local Fired = false
        if fireproximityprompt then
            Fired = pcall(fireproximityprompt, Prompt)
        end
        if not Fired then
            Fired = pcall(function()
                local VirtualInput = game:GetService("VirtualInputManager")
                VirtualInput:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.1)
                VirtualInput:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
        end
        task.wait(0.1)
        if Prompt.Parent then
            Prompt.HoldDuration = HoldDuration
            Prompt.RequiresLineOfSight = LineOfSight
        end
        return Fired
    end

    local ChestFilter = { Chest = true, Fridge = true }

    local function ChestCategory(Container)
        local Lower = string.lower(Container.Name)
        if string.find(Lower, "cactus", 1, true) then return "Cactus" end
        if string.find(Lower, "fridge", 1, true) then return "Fridge" end
        return "Chest"
    end

    local function RunAutoChest()
        local Folder = workspace:FindFirstChild("Containers")
        local _, _, Root = GetCharacter()
        if not (Folder and Root) then
            ChestState.Idle = true
            return
        end

        local Best, BestPrompt, BestDistance
        for _, Container in ipairs(Folder:GetChildren()) do
            local Prompt = Container:FindFirstChildWhichIsA("ProximityPrompt", true)
            if Prompt then
                if Prompt.Enabled and not ChestState.Opened[Container] and ChestFilter[ChestCategory(Container)] then
                    local Position = PromptPosition(Prompt, GetObjectPosition(Container))
                    if Position then
                        local Distance = (Position - Root.Position).Magnitude
                        if not BestDistance or Distance < BestDistance then
                            Best, BestPrompt, BestDistance = Container, Prompt, Distance
                        end
                    end
                end
            end
        end

        if not Best then
            ChestState.Idle = true
            if ChestState.Origin then
                Root.CFrame = ChestState.Origin
                ChestState.Origin = nil
            end
            return
        end

        ChestState.Idle = false
        ChestState.Opened[Best] = true
        if not ChestState.Origin then ChestState.Origin = Root.CFrame end
        local Position = PromptPosition(BestPrompt, GetObjectPosition(Best))
        Root.CFrame = CFrame.new(Position + Vector3.new(0, 3, 0))
        task.wait(0.2)
        PressPrompt(BestPrompt)
        task.wait(0.2)
    end

    local function SetAutoChest(Enabled)
        if Enabled then
            ChestState.Opened = setmetatable({}, { __mode = "k" })
            ChestState.Origin = nil
            ChestState.Idle = false
        end
        SetLoop("auto_chest", Enabled, function() return ChestState.Idle and 2 or 0.2 end, RunAutoChest)
    end

    OnUnload(function() SetAutoChest(false) end)

    FarmTab:AddSwitch(T("chest.auto"), false, SetAutoChest, "auto_chest")
    FarmTab:AddMultiDropdown(T("chest.types"), Labels("chest.", CHEST_TYPES), function(List)
        ChestFilter = LabelsToSet("chest.", CHEST_TYPES, List)
    end, "chest_types", { T("chest.Chest"), T("chest.Fridge") })
    FarmTab:AddButton(T("chest.safe"), T("chest.safe_btn"), function()
        Guard("safe", OpenSafe)
    end)
end)

-- ------------------------------------------------------------
-- esp (code nằm trong esp.luau)
-- ------------------------------------------------------------
Module("esp", function()
    if type(EspFactory) ~= "function" then
        HubNotify("error", "ESP", T("sys.module_error"), 8)
        return
    end
    EspFactory({
        Players = Players,
        LocalPlayer = LocalPlayer,
        Window = Window,
        SetLoop = SetLoop,
        OnUnload = OnUnload,
        GetCharacter = GetCharacter,
        T = T,
    })
end)

-- ------------------------------------------------------------
-- items (bring)
-- ------------------------------------------------------------
local BRING_MODES = { "All", "Item", "Body" }

Module("items", function()
    local Bring = { Enabled = false, Mode = "All", Delay = 0.05, Interval = 0.3 }

    local function RunBring()
        local _, _, Root = GetCharacter()
        local Folder = workspace:FindFirstChild("Interactables")
        if not (Root and Folder) then return end

        for _, Object in ipairs(Folder:GetChildren()) do
            if not Bring.Enabled then break end
            if Object:IsA("Model") and not Object:FindFirstChild("ProductPriceTag") then
                local IsBody = Object:FindFirstChild("HumanoidRootPart") ~= nil
                local Wanted = Bring.Mode == "All"
                    or (Bring.Mode == "Body" and IsBody)
                    or (Bring.Mode == "Item" and not IsBody)
                if Wanted then
                    local Position = GetObjectPosition(Object)
                    if Position and (Position - Root.Position).Magnitude > 4 then
                        if Object.PrimaryPart then
                            Object.PrimaryPart.CFrame = Root.CFrame
                        else
                            Object:PivotTo(Root.CFrame)
                        end
                        if Bring.Delay > 0 then task.wait(Bring.Delay) end
                    end
                end
            end
        end
    end

    Every(Bring.Interval, function() return Bring.Enabled end, RunBring)

    local ItemTab = Window:CreateTab(T("tab.items"))
    local BringSection = ItemTab:AddSection(T("bring.section"), true)
    BringSection:AddSwitch(T("bring.enable"), false, function(Enabled) Bring.Enabled = Enabled end, "bring_enabled")
    BringSection:AddDropdown(T("bring.type"), Labels("bring.", BRING_MODES), function(Choice)
        Bring.Mode = IdFromLabel("bring.", BRING_MODES, Choice) or "All"
    end, "bring_mode")
    BringSection:AddSlider(T("bring.delay"), 0, 0.2, Bring.Delay, function(Value)
        Bring.Delay = math.clamp(Value, 0, 0.2)
    end, 2, "bring_delay")
end)

-- ------------------------------------------------------------
-- misc (teleport, cutscene, codes)
-- ------------------------------------------------------------
Module("misc", function()
    -- Skip cutscene
    local SetSkipCutscene
    do
        local Cutscene = { Connection = nil, Busy = false }

        local function FinishCutsceneNow()
            local Entry = Remotes and Remotes.finishCutscene
            if not (Entry and Entry.fire) then return false end
            local Ok, Params = pcall(debug.info, Entry.fire, "a")
            if not (Ok and Params == 0) then return false end
            return pcall(Entry.fire)
        end

        local function SkipCurrentCutscene()
            if Cutscene.Busy then return end
            Cutscene.Busy = true
            task.spawn(function()
                local Attempts = 0
                while State.SkipCutscene and LocalPlayer:GetAttribute("IsInCutscene") == true and Attempts < 5 do
                    Attempts += 1
                    task.wait(Attempts == 1 and 0.3 or 1)
                    if not (State.SkipCutscene and LocalPlayer:GetAttribute("IsInCutscene") == true) then break end
                    if not FinishCutsceneNow() then break end
                end
                task.wait(0.5)
                local Camera = workspace.CurrentCamera
                local _, Humanoid = GetCharacter()
                if State.SkipCutscene and LocalPlayer:GetAttribute("IsInCutscene") == true and Camera and Humanoid then
                    Camera.CameraType = Enum.CameraType.Custom
                    Camera.CameraSubject = Humanoid
                end
                Cutscene.Busy = false
            end)
        end

        local CutsceneBackup = { Connections = {} }
        local CutsceneHook = { Installed = false, Original = nil }
        local CutsceneNames = {}
        local CUTSCENE_SUFFIX = "_MHoff"

        local function RenameCutsceneObject(Object)
            if CutsceneNames[Object] then return end
            if string.sub(Object.Name, -#CUTSCENE_SUFFIX) == CUTSCENE_SUFFIX then return end
            CutsceneNames[Object] = Object.Name
            Object.Name = Object.Name .. CUTSCENE_SUFFIX
        end

        local function RenameCutsceneFolder(Folder)
            for _, Child in ipairs(Folder:GetChildren()) do
                pcall(RenameCutsceneObject, Child)
            end
            pcall(RenameCutsceneObject, Folder)
            table.insert(CutsceneBackup.Connections, Folder.ChildAdded:Connect(function(Child)
                pcall(RenameCutsceneObject, Child)
            end))
        end

        local function RenameCutscenes()
            local Folders = {}
            local WorldFolder = workspace:FindFirstChild("Cutscenes")
            if WorldFolder then table.insert(Folders, WorldFolder) end
            local Client = ReplicatedStorage:FindFirstChild("Client")
            local Systems = Client and Client:FindFirstChild("Systems")
            local Controller = Systems and Systems:FindFirstChild("CharacterController")
            local CodeFolder = Controller and Controller:FindFirstChild("Cutscenes")
            if CodeFolder then table.insert(Folders, CodeFolder) end
            for _, Folder in ipairs(Folders) do RenameCutsceneFolder(Folder) end

            table.insert(CutsceneBackup.Connections, workspace.ChildAdded:Connect(function(Child)
                if Child.Name == "Cutscenes" then task.defer(RenameCutsceneFolder, Child) end
            end))
        end

        local function RestoreCutsceneNames()
            for Object, Name in pairs(CutsceneNames) do
                pcall(function() Object.Name = Name end)
            end
            table.clear(CutsceneNames)
        end

        local function InstallCutsceneBlock()
            if CutsceneHook.Installed then return end
            local Start = Remotes and Remotes.startCutscene
            local Finish = Remotes and Remotes.finishCutscene
            if not (Start and Start.setCallback and Finish and Finish.fire) then return end
            local Ok, Params = pcall(debug.info, Finish.fire, "a")
            if not (Ok and Params == 0) then return end

            local Callbacks
            local UpOk, Ups = pcall(debug.getupvalues, Start.setCallback)
            if UpOk and type(Ups) == "table" and type(Ups[1]) == "table" then Callbacks = Ups[1] end
            local Before = {}
            if Callbacks then
                for Key, Value in pairs(Callbacks) do Before[Key] = Value end
            end

            local function Blocker()
                task.defer(function() pcall(Finish.fire) end)
            end
            if not pcall(Start.setCallback, Blocker) then return end
            if Callbacks then
                for Key, Value in pairs(Callbacks) do
                    if Value == Blocker then CutsceneHook.Original = Before[Key] end
                end
            end
            CutsceneHook.Installed = true
        end

        local function RemoveCutsceneBlock()
            if not CutsceneHook.Installed then return end
            if CutsceneHook.Original then
                pcall(Remotes.startCutscene.setCallback, CutsceneHook.Original)
                CutsceneHook.Original = nil
                CutsceneHook.Installed = false
            end
        end

        local function ClearCutsceneConnections()
            for _, Connection in ipairs(CutsceneBackup.Connections) do Connection:Disconnect() end
            CutsceneBackup.Connections = {}
        end

        SetSkipCutscene = function(Enabled)
            State.SkipCutscene = Enabled
            if Cutscene.Connection then
                Cutscene.Connection:Disconnect()
                Cutscene.Connection = nil
            end
            ClearCutsceneConnections()
            if not Enabled then
                RemoveCutsceneBlock()
                RestoreCutsceneNames()
                return
            end

            RenameCutscenes()
            task.spawn(InstallCutsceneBlock)

            Cutscene.Connection = LocalPlayer:GetAttributeChangedSignal("IsInCutscene"):Connect(function()
                if LocalPlayer:GetAttribute("IsInCutscene") == true then SkipCurrentCutscene() end
            end)
            if LocalPlayer:GetAttribute("IsInCutscene") == true then SkipCurrentCutscene() end
        end
    end

    OnUnload(function() SetSkipCutscene(false) end)

    -- Codes
    local CODE_WORDS = { "clipboard", "keypad", "password", "passcode", "combination", "code", "note", "paper", "memo", "sticky", "safe" }

    local function FindBankClipboard()
        local World = workspace:FindFirstChild("World")
        return (World and World:FindFirstChild("BankClipboard", true)) or workspace:FindFirstChild("BankClipboard", true)
    end

    local function CollectTexts(Root)
        local Found = {}
        local function Consider(Source, Content)
            if type(Content) == "string" and Content ~= "" then
                table.insert(Found, { Source = Source, Text = Content })
            end
        end
        local function Scan(Object)
            if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                Consider(Object:GetFullName(), Object.Text)
            elseif Object:IsA("StringValue") or Object:IsA("IntValue") or Object:IsA("NumberValue") then
                Consider(Object:GetFullName(), tostring(Object.Value))
            end
            for Key, Value in pairs(Object:GetAttributes()) do
                Consider(Object:GetFullName() .. "@" .. Key, tostring(Value))
            end
        end
        Scan(Root)
        for _, Descendant in ipairs(Root:GetDescendants()) do Scan(Descendant) end
        return Found
    end

    local function PickCodeText(Found)
        for _, Entry in ipairs(Found) do
            if string.find(Entry.Text, "%d%d%d") then return Entry end
        end
    end

    local function Shorten(Content)
        Content = string.gsub(Content, "%s+", " ")
        if #Content > 120 then Content = string.sub(Content, 1, 117) .. "..." end
        return Content
    end

    local function ShowBankCode()
        local Clipboard = FindBankClipboard()
        if not Clipboard then
            HubNotify("error", T("code.Safe"), T("code.no_clipboard"), 6)
            return
        end
        local Entry = PickCodeText(CollectTexts(Clipboard))
        if not Entry then
            local Prompt = Clipboard:FindFirstChildWhichIsA("ProximityPrompt", true)
            if Prompt and fireproximityprompt then
                pcall(fireproximityprompt, Prompt)
                task.wait(0.5)
                Entry = PickCodeText(CollectTexts(Clipboard))
            end
        end
        if Entry then
            HubNotify("success", T("code.Safe"), Shorten(Entry.Text) .. "  (" .. os.date("%H:%M:%S") .. ")", 10)
        else
            HubNotify("warning", T("code.Safe"), T("code.empty_clipboard"), 6)
        end
    end

    local function NameLooksLikeCode(Name)
        local Lower = string.lower(Name)
        for _, Word in ipairs(CODE_WORDS) do
            if string.find(Lower, Word, 1, true) then return true end
        end
        return false
    end

    local function ScanByName(Results, Seen)
        local Roots = {}
        for _, Descendant in ipairs(workspace:GetDescendants()) do
            if (Descendant:IsA("Model") or Descendant:IsA("BasePart") or Descendant:IsA("Folder"))
                and NameLooksLikeCode(Descendant.Name) then
                local Nested = false
                local Node = Descendant.Parent
                while Node and Node ~= workspace do
                    if Roots[Node] then
                        Nested = true
                        break
                    end
                    Node = Node.Parent
                end
                if not Nested then
                    Roots[Descendant] = true
                    local Entry = PickCodeText(CollectTexts(Descendant))
                    if Entry then
                        local Key = Descendant.Name .. "|" .. Entry.Text
                        if not Seen[Key] then
                            Seen[Key] = true
                            table.insert(Results, { Name = Descendant.Name, Text = Shorten(Entry.Text) })
                        end
                    end
                end
            end
        end
    end

    local function GetCodeTargets()
        local Targets = {}
        local function Add(LabelKey, Object)
            if Object then table.insert(Targets, { Label = T(LabelKey), Object = Object }) end
        end
        local World = workspace:FindFirstChild("World")
        local Science = World and World:FindFirstChild("ScienceFacility")
        local Hospital = World and World:FindFirstChild("Hospital")
        local Sewer = World and World:FindFirstChild("Sewer")
        local KeyUses = workspace:FindFirstChild("KeyItemUses")
        local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        Add("code.Safe", FindBankClipboard())
        Add("code.Raygun", Science and Science:FindFirstChild("RaygunCode"))
        Add("code.Keypad", Science and Science:FindFirstChild("Keypad"))
        Add("code.Sewer", Sewer and Sewer:FindFirstChild("Part"))
        Add("code.Gate", KeyUses and KeyUses:FindFirstChild("FacilityGateCode"))
        Add("code.Notes", workspace:FindFirstChild("Clipboard"))
        Add("code.Notes", Hospital and Hospital:FindFirstChild("Clipboard"))
        Add("code.Notes", World and World:FindFirstChild("Model"))
        for _, Child in ipairs(workspace:GetChildren()) do
            if Child.Name == "Display" then Add("code.Display", Child) end
        end
        Add("code.KeyItems", PlayerGui and PlayerGui:FindFirstChild("KeyItemsHud"))
        Add("code.KeyItems", PlayerGui and PlayerGui:FindFirstChild("KeyItemDiscovered"))
        return Targets
    end

    local function ShowAllCodes()
        local Results, Seen = {}, {}
        for _, Target in ipairs(GetCodeTargets()) do
            local Entry = PickCodeText(CollectTexts(Target.Object))
            if Entry then
                local Key = Target.Label .. "|" .. Entry.Text
                if not Seen[Key] then
                    Seen[Key] = true
                    table.insert(Results, { Name = Target.Label, Text = Shorten(Entry.Text) })
                end
            end
        end
        if #Results == 0 then ScanByName(Results, Seen) end
        if #Results == 0 then
            HubNotify("warning", T("code.title"), T("code.none"), 6)
            return
        end
        for Index, Result in ipairs(Results) do
            if Index > 8 then break end
            HubNotify("success", Result.Name, Result.Text, 12)
        end
    end

    -- Teleport
    local TeleportDropdown
    local TeleportMap = {}
    local TeleportRefreshQueued = false
    local Gen = Generation

    local function BuildTeleportList()
        local Folder = workspace:FindFirstChild("TeleportPoints")
        local Names, Map, Used = {}, {}, {}
        if Folder then
            for _, Point in ipairs(Folder:GetChildren()) do
                if GetObjectPosition(Point) then
                    local Name = Point.Name
                    Used[Name] = (Used[Name] or 0) + 1
                    if Used[Name] > 1 then Name = Name .. " (" .. Used[Name] .. ")" end
                    table.insert(Names, Name)
                    Map[Name] = Point
                end
            end
        end
        table.sort(Names)
        return Names, Map
    end

    local function RefreshTeleportList()
        local Names, Map = BuildTeleportList()
        TeleportMap = Map
        if #Names == 0 then Names = { T("tp.empty") } end
        if TeleportDropdown then TeleportDropdown:Refresh(Names, true) end
        return Names
    end

    local function QueueTeleportRefresh()
        if TeleportRefreshQueued then return end
        TeleportRefreshQueued = true
        task.delay(0.3, function()
            TeleportRefreshQueued = false
            if Gen == Generation then RefreshTeleportList() end
        end)
    end

    local function TeleportToSelected()
        local Choice = TeleportDropdown and TeleportDropdown:Get()
        local Point = Choice and TeleportMap[Choice]
        local _, _, Root = GetCharacter()
        if not Root then return end
        if not (Point and Point.Parent) then
            RefreshTeleportList()
            return
        end
        local Position = GetObjectPosition(Point)
        if Position then
            Root.CFrame = CFrame.new(Position + Vector3.new(0, 4, 0))
        end
    end

    local TeleportTab = Window:CreateTab(T("tab.teleport"))
    local InitialNames
    InitialNames, TeleportMap = BuildTeleportList()
    if #InitialNames == 0 then InitialNames = { T("tp.empty") } end
    TeleportDropdown = TeleportTab:AddDropdown(T("tp.location"), InitialNames, function() end, "teleport_point")
    TeleportTab:AddButton(T("tp.button"), T("tp.go"), TeleportToSelected)

    do
        local Folder = workspace:FindFirstChild("TeleportPoints")
        if Folder then
            Track(Folder.ChildAdded:Connect(QueueTeleportRefresh))
            Track(Folder.ChildRemoved:Connect(QueueTeleportRefresh))
        end
    end

    local MiscTab = Window:CreateTab(T("tab.misc"))
    MiscTab:AddSwitch(T("misc.cutscene"), false, SetSkipCutscene, "skip_cutscene")
    MiscTab:AddButton(T("misc.safe_code"), T("misc.code_btn"), ShowBankCode)
    MiscTab:AddButton(T("misc.all_codes"), T("misc.scan"), function()
        task.spawn(Guard, "scan_codes", ShowAllCodes)
    end)
end)

-- ------------------------------------------------------------
-- extras (quay người, nhân vật to)
-- ------------------------------------------------------------
Module("extras", function()
    local ExtrasTab = Window:CreateTab(T("tab.extras"))

    -- Quay người ------------------------------------------------
    local Spin = { Enabled = false, Speed = 360 }

    Track(RunService.Heartbeat:Connect(function(DeltaTime)
        if not Spin.Enabled then return end
        local _, Humanoid, Root = GetCharacter()
        if not Root then return end
        if Humanoid and Humanoid.AutoRotate then Humanoid.AutoRotate = false end
        Root.CFrame = Root.CFrame * CFrame.Angles(0, math.rad(Spin.Speed) * DeltaTime, 0)
    end))

    local function SetSpin(Enabled)
        Spin.Enabled = Enabled
        if not Enabled then
            local _, Humanoid = GetCharacter()
            if Humanoid then Humanoid.AutoRotate = true end
        end
    end

    -- Nhân vật to (chỉ phía client: người khác vẫn thấy kích thước thường) ----
    local Giant = { Enabled = false, Scale = 3, Base = nil, Pending = false }

    local function ApplyGiant()
        local Character = LocalPlayer.Character
        if not Character then return end
        local Ok, Current = pcall(Character.GetScale, Character)
        if not Ok then return end
        if Giant.Enabled then
            Giant.Base = Giant.Base or Current
            pcall(Character.ScaleTo, Character, Giant.Base * Giant.Scale)
        elseif Giant.Base then
            pcall(Character.ScaleTo, Character, Giant.Base)
            Giant.Base = nil
        end
    end

    local function QueueGiant()
        if Giant.Pending then return end
        Giant.Pending = true
        local Gen = Generation
        task.delay(0.1, function()
            Giant.Pending = false
            if Gen == Generation then ApplyGiant() end
        end)
    end

    local function SetGiant(Enabled)
        Giant.Enabled = Enabled
        ApplyGiant()
    end

    Track(LocalPlayer.CharacterAdded:Connect(function()
        Giant.Base = nil
        if Giant.Enabled then
            local Gen = Generation
            task.delay(0.8, function()
                if Gen == Generation then ApplyGiant() end
            end)
        end
    end))

    OnUnload(function()
        SetSpin(false)
        SetGiant(false)
    end)

    -- UI
    local SpinSection = ExtrasTab:AddSection(T("spin.section"), true)
    SpinSection:AddSwitch(T("spin.enable"), false, SetSpin, "spin_enabled")
    SpinSection:AddSlider(T("spin.speed"), 30, 1440, Spin.Speed, function(Value)
        Spin.Speed = math.clamp(Value, 30, 1440)
    end, 0, "spin_speed")

    local GiantSection = ExtrasTab:AddSection(T("giant.section"), true)
    GiantSection:AddSwitch(T("giant.enable"), false, SetGiant, "giant_enabled")
    GiantSection:AddSlider(T("giant.size"), 0.5, 10, Giant.Scale, function(Value)
        Giant.Scale = math.clamp(Value, 0.5, 10)
        if Giant.Enabled then QueueGiant() end
    end, 1, "giant_size")
end)

-- ============================================================
-- Đổi ngôn ngữ: dịch chữ TẠI CHỖ (không dựng lại menu -> menu không bị lệch/mất)
-- Ngôn ngữ dùng chung với thư viện CyberVibe (tự lưu CyberVibe_Settings.json)
-- ============================================================
local LangConnection
local MenuGuis = {}
local HookedGuis = {}

local function GetGuiRoots()
    local Roots = {}
    pcall(function() if gethui then table.insert(Roots, gethui()) end end)
    pcall(function() table.insert(Roots, game:GetService("CoreGui")) end)
    local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if PlayerGui then table.insert(Roots, PlayerGui) end
    return Roots
end

local function SnapshotGuis()
    local Set = {}
    for _, Root in ipairs(GetGuiRoots()) do
        pcall(function()
            for _, Child in ipairs(Root:GetChildren()) do Set[Child] = true end
        end)
    end
    return Set
end

local function CollectMenuGuis(Before)
    for _, Root in ipairs(GetGuiRoots()) do
        pcall(function()
            for _, Child in ipairs(Root:GetChildren()) do
                if Child:IsA("ScreenGui") and not Before[Child] and not table.find(MenuGuis, Child) then
                    table.insert(MenuGuis, Child)
                end
            end
        end)
    end
end

-- Bảng tra: chuỗi (mọi ngôn ngữ) -> key
local Lookup = {}
for Key, Entry in pairs(Text) do
    for _, Content in ipairs(Entry) do
        if Lookup[Content] == nil then Lookup[Content] = Key end
    end
end

local function ConvertText(Content)
    if type(Content) ~= "string" or Content == "" then return Content end
    local Lead, Core, Trail = string.match(Content, "^(%s*)(.-)(%s*)$")
    local Key = Core ~= "" and Lookup[Core]
    local Entry = Key and Text[Key]
    local Target = Entry and Entry[LangIndex()]
    if Target and Target ~= Core then return Lead .. Target .. Trail end
    return Content
end

local function TranslateInstance(Object)
    pcall(function()
        if Object:IsA("TextLabel") or Object:IsA("TextButton") then
            local New = ConvertText(Object.Text)
            if New ~= Object.Text then Object.Text = New end
        elseif Object:IsA("TextBox") then
            local New = ConvertText(Object.PlaceholderText)
            if New ~= Object.PlaceholderText then Object.PlaceholderText = New end
        end
    end)
end

local function HookGui(Gui)
    if HookedGuis[Gui] then return end
    HookedGuis[Gui] = true
    -- Mục dropdown tạo lại sau này vẫn mang chữ ngôn ngữ cũ -> dịch ngay khi xuất hiện
    Track(Gui.DescendantAdded:Connect(function(Object)
        task.defer(TranslateInstance, Object)
    end))
end

local function TranslateMenus()
    for _, Gui in ipairs(MenuGuis) do
        if Gui.Parent then
            HookGui(Gui)
            for _, Object in ipairs(Gui:GetDescendants()) do TranslateInstance(Object) end
        end
    end
end

local function ApplyLanguage(Code)
    Lang = Code
    if Code == "vi" or Code == "en" then
        pcall(function() Library:SetLanguage(Code) end)
    end
    if writefile then pcall(writefile, LANG_FILE, Code) end
    TranslateMenus()
    HubNotify("success", T("lang.notify"), T("lang.changed", LANG_NAMES[Lang]), 4)
end

-- Được gọi khi ngôn ngữ đổi từ menu Cài đặt có sẵn của thư viện
local function OnLanguageChanged(Code)
    if Code == Lang then return end
    for _, Name in ipairs(LANGS) do
        if Name == Code then
            ApplyLanguage(Code)
            return
        end
    end
end

-- ------------------------------------------------------------
-- skipday: tự động qua ngày
-- Có nút Skip Day -> thử bấm từ xa, không được thì dịch chuyển tới bấm.
-- Xong thì bay lên cao ngay trên nút và đứng yên (anchored). Tắt tính năng -> về chỗ hồi sinh.
-- ------------------------------------------------------------
Module("skipday", function()
    local SkipDay = { Enabled = false, Hanging = false, HoverPos = nil, LastPress = 0, Cooldown = 6, Origin = nil }
    local HEIGHT = 100000       -- độ cao treo so với nút (đổi tuỳ ý)

    local function FindPrompt()
        local Stations = workspace:FindFirstChild("Stations")
        local Prompt = Stations and Stations:FindFirstChild("SkipDayPrompt", true)
        if Prompt and Prompt:IsA("ProximityPrompt") then return Prompt end
    end

    local function PromptPosition(Prompt)
        local Parent = Prompt.Parent
        if Parent and Parent:IsA("Attachment") then return Parent.WorldPosition end
        if Parent and Parent:IsA("BasePart") then return Parent.Position end
    end

    local function Press(Prompt)
        local Hold, Sight = Prompt.HoldDuration, Prompt.RequiresLineOfSight
        Prompt.HoldDuration = 0
        Prompt.RequiresLineOfSight = false
        local Fired = false
        if fireproximityprompt then Fired = pcall(fireproximityprompt, Prompt) end
        if not Fired then
            Fired = pcall(function()
                Prompt:InputHoldBegin()
                task.wait(0.1)
                Prompt:InputHoldEnd()
            end)
        end
        task.wait(0.15)
        if Prompt.Parent then Prompt.HoldDuration, Prompt.RequiresLineOfSight = Hold, Sight end
        return Fired
    end

    local function Hover(Root)
        if not SkipDay.HoverPos then return end
        Root.Anchored = false
        Root.AssemblyLinearVelocity = Vector3.zero
        Root.CFrame = CFrame.new(SkipDay.HoverPos)
        Root.Anchored = true
        SkipDay.Hanging = true
    end

    local function Release(Root)
        Root.Anchored = false
        SkipDay.Hanging = false
    end

    -- Vị trí hồi sinh: RespawnLocation -> SpawnLocation bất kỳ -> chỗ đứng lúc bật tính năng
    local function RespawnPosition()
        local Spawn = LocalPlayer.RespawnLocation or workspace:FindFirstChildWhichIsA("SpawnLocation", true)
        if Spawn then return Spawn.Position + Vector3.new(0, 4, 0) end
        return SkipDay.Origin
    end

    local function StepInner()
        if AutoLock.Busy or os.clock() - SkipDay.LastPress < SkipDay.Cooldown then return end
        local _, _, Root = GetCharacter()
        if not Root then return end

        -- Hồi sinh xong (mất trạng thái treo) thì treo lại
        if SkipDay.Hanging and not Root.Anchored then Hover(Root) end

        local Prompt = FindPrompt()
        if not (Prompt and Prompt.Enabled) then return end
        local Target = PromptPosition(Prompt)
        if not Target then return end
        SkipDay.HoverPos = SkipDay.HoverPos or (Target + Vector3.new(0, HEIGHT, 0))

        AutoLock.Busy = true
        -- 1) Thử bấm từ xa
        local Fired = Press(Prompt)
        task.wait(0.6)
        -- 2) Nút vẫn còn bật -> dịch chuyển tới sát rồi bấm lại
        Prompt = FindPrompt()
        if Prompt and Prompt.Enabled then
            Release(Root)
            Root.AssemblyLinearVelocity = Vector3.zero
            Root.CFrame = CFrame.new(Target + Vector3.new(0, 3, 0))
            task.wait(0.3)
            Fired = Press(Prompt)
            task.wait(0.3)
        end
        SkipDay.LastPress = os.clock()

        local _, _, NewRoot = GetCharacter()
        if NewRoot then Hover(NewRoot) end
        AutoLock.Busy = false
        HubNotify(Fired and "success" or "error", "Skip Day",
            Fired and "Đã bấm qua ngày, đang treo trên cao" or "Không bấm được nút Skip Day", 4)
    end

    -- Lỗi giữa chừng không được làm kẹt khoá dùng chung
    local function Step()
        if not pcall(StepInner) then AutoLock.Busy = false end
    end

    local function SetSkipDay(Enabled)
        SkipDay.Enabled = Enabled
        if Enabled then
            local _, _, Root = GetCharacter()
            SkipDay.Origin = Root and Root.Position or SkipDay.Origin
            SetLoop("skip_day", true, 0.5, Step)
        else
            SetLoop("skip_day", false)
            AutoLock.Busy = false
            local _, _, Root = GetCharacter()
            if Root then
                Release(Root)
                local Pos = RespawnPosition()
                if Pos then
                    Root.AssemblyLinearVelocity = Vector3.zero
                    Root.CFrame = CFrame.new(Pos)
                end
            end
            SkipDay.HoverPos = nil
        end
    end

    OnUnload(function() SetSkipDay(false) end)

    FarmTab:AddSwitch("Tự động qua ngày", false, SetSkipDay, "auto_skip_day")
end)

-- ------------------------------------------------------------
-- civilians: tự động cứu người dân theo danh sách toạ độ cố định
-- Mỗi điểm: dịch chuyển tới, treo trên cao để Kill Aura dọn quái, hết quái thì dịch chuyển tới người dân gần nhất,
-- bấm cứu rồi bay theo trên đầu tới khi người dân về tới điểm hồi sinh.
-- ------------------------------------------------------------
Module("civilians", function()
    local Rescue = { Enabled = false, Done = {}, Retry = {}, Radius = 50, Timeout = 240, Notified = false }
    local PROMPT_NAME = "RescuedCivilianEscortPrompt"
    local HOME_POSITION = Vector3.new(-28, 52, 106)
    local FOLLOW_HEIGHT = 8
    local HOVER_HEIGHT = 10
    local CLEAR_RADIUS = 50
    local CLEAR_TIMEOUT = 120
    local FIND_RADIUS = 150
    local PROMPT_WAIT = 10

    local SPOTS = {
        { Name = "Bác sĩ", Position = Vector3.new(431, 82, -39), NeedCode = true },
        { Name = "Xạ thủ", Position = Vector3.new(122, 95, -176) },
        { Name = "Khách VIP", Position = Vector3.new(255, 69, -20) },
        { Name = "Điểm 4", Position = Vector3.new(651, 80, 237) },
        { Name = "Điểm 5", Position = Vector3.new(657, 79, -167) },
        { Name = "Điểm 6", Position = Vector3.new(1017, 81, -133), OpenSafe = true },
    }

    local function CivilianPart(Model)
        return Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart
            or Model:FindFirstChild("Head") or Model:FindFirstChildWhichIsA("BasePart")
    end

    local function FindPrompt(Model)
        local Prompt = Model:FindFirstChild(PROMPT_NAME, true)
        return Prompt and Prompt:IsA("ProximityPrompt") and Prompt or nil
    end

    local function FlatDistance(From, To)
        return Vector3.new(To.X - From.X, 0, To.Z - From.Z).Magnitude
    end

    local function NearestCivilian(Position)
        local Folder = workspace:FindFirstChild("Civilians")
        if not Folder then return end
        local Best, BestDistance
        for _, Model in ipairs(Folder:GetChildren()) do
            if Model:IsA("Model") then
                local Part = CivilianPart(Model)
                if Part then
                    local Distance = (Part.Position - Position).Magnitude
                    if Distance <= FIND_RADIUS and (not BestDistance or Distance < BestDistance) then
                        Best, BestDistance = { Model = Model, Part = Part }, Distance
                    end
                end
            end
        end
        return Best
    end

    local function MonstersNear(Position, Radius)
        local Folder = workspace:FindFirstChild("Monsters")
        if not Folder then return 0 end
        local Count = 0
        for _, Monster in ipairs(Folder:GetChildren()) do
            local Humanoid = Monster:FindFirstChildOfClass("Humanoid")
            if not Humanoid or Humanoid.Health > 0 then
                local MonsterPosition = GetMonsterPosition(Monster)
                if MonsterPosition and (MonsterPosition - Position).Magnitude <= Radius then
                    Count += 1
                end
            end
        end
        return Count
    end

    local function Press(Prompt)
        local Hold, Sight = Prompt.HoldDuration, Prompt.RequiresLineOfSight
        Prompt.HoldDuration = 0
        Prompt.RequiresLineOfSight = false
        local Fired = false
        if fireproximityprompt then Fired = pcall(fireproximityprompt, Prompt) end
        if not Fired then
            Fired = pcall(function()
                Prompt:InputHoldBegin()
                task.wait(0.1)
                Prompt:InputHoldEnd()
            end)
        end
        task.wait(0.15)
        if Prompt.Parent then Prompt.HoldDuration, Prompt.RequiresLineOfSight = Hold, Sight end
        return Fired
    end

    local function MoveTo(Position, Anchor)
        local _, _, Root = GetCharacter()
        if not Root then return false end
        Root.Anchored = false
        Root.AssemblyLinearVelocity = Vector3.zero
        Root.CFrame = CFrame.new(Position)
        if Anchor then Root.Anchored = true end
        return true
    end

    local function FindClipboard()
        local World = workspace:FindFirstChild("World")
        local Hospital = World and World:FindFirstChild("Hospital")
        return (Hospital and Hospital:FindFirstChild("Clipboard"))
            or workspace:FindFirstChild("Clipboard")
            or (World and World:FindFirstChild("Clipboard", true))
            or workspace:FindFirstChild("Clipboard", true)
    end

    local function ScanCode(Root)
        local function Check(Object)
            local Content
            if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                Content = Object.Text
            elseif Object:IsA("StringValue") or Object:IsA("IntValue") or Object:IsA("NumberValue") then
                Content = tostring(Object.Value)
            end
            if type(Content) == "string" and string.find(Content, "%d%d%d") then return Content end
            for _, Value in pairs(Object:GetAttributes()) do
                Value = tostring(Value)
                if string.find(Value, "%d%d%d") then return Value end
            end
        end
        local Found = Check(Root)
        if Found then return Found end
        for _, Object in ipairs(Root:GetDescendants()) do
            Found = Check(Object)
            if Found then return Found end
        end
    end

    local function ReadDoctorCode()
        local Clipboard = FindClipboard()
        if not Clipboard then return nil end
        local Position = GetObjectPosition(Clipboard)
        if not Position then return nil end
        MoveTo(Position + Vector3.new(0, 3, 0), false)
        task.wait(0.4)
        for _ = 1, 3 do
            local Prompt = Clipboard:FindFirstChildWhichIsA("ProximityPrompt", true)
            if Prompt and fireproximityprompt then pcall(fireproximityprompt, Prompt) end
            local Click = Clipboard:FindFirstChildWhichIsA("ClickDetector", true)
            if Click and fireclickdetector then pcall(fireclickdetector, Click) end
            task.wait(0.6)
            local Code = ScanCode(Clipboard)
            if Code then return (string.gsub(Code, "%s+", " ")) end
        end
        return nil
    end

    local function OpenSafeNow()
        if not SafeRemote then return end
        pcall(function() SafeRemote:FireServer(buffer.fromstring("G"), {}) end)
    end

    local function Follow(Target, Home)
        local Start = os.clock()
        while Rescue.Enabled and os.clock() - Start < Rescue.Timeout do
            local _, _, Root = GetCharacter()
            if not Root then return false end
            if not (Target.Part and Target.Part.Parent) then return false end
            local Position = Target.Part.Position
            if FlatDistance(Position, Home) <= Rescue.Radius then return true end
            Root.AssemblyLinearVelocity = Vector3.zero
            Root.CFrame = CFrame.new(Position + Vector3.new(0, FOLLOW_HEIGHT, 0))
            Root.Anchored = true
            task.wait(0.1)
        end
        return false
    end

    local function ClearSpot(Spot)
        local HoverPosition = Spot.Position + Vector3.new(0, HOVER_HEIGHT, 0)
        local Start, Quiet = os.clock(), nil
        while Rescue.Enabled and os.clock() - Start < CLEAR_TIMEOUT do
            local _, _, Root = GetCharacter()
            if not Root then return false end
            if not Root.Anchored or (Root.Position - HoverPosition).Magnitude > 3 then
                MoveTo(HoverPosition, true)
            end
            if MonstersNear(Spot.Position, CLEAR_RADIUS) == 0 then
                Quiet = Quiet or os.clock()
                if os.clock() - Quiet >= 1.5 then return true end
            else
                Quiet = nil
            end
            task.wait(0.3)
        end
        return false
    end

    local function RescueSpot(Index, Spot, Home)
        if Spot.NeedCode then
            local Code = ReadDoctorCode()
            if not Code then
                Rescue.Retry[Index] = os.clock() + 60
                HubNotify("error", Spot.Name, "Chưa lấy được mã code", 5)
                return false
            end
            HubNotify("success", Spot.Name, "Mã: " .. Code, 10)
        end

        if not ClearSpot(Spot) then
            Rescue.Retry[Index] = os.clock() + 60
            return false
        end

        local _, _, Root = GetCharacter()
        if Root then Root.Anchored = false end

        if Spot.OpenSafe then
            for _ = 1, 3 do
                OpenSafeNow()
                task.wait(0.5)
            end
        end

        local Target = NearestCivilian(Spot.Position)
        if not Target then
            Rescue.Retry[Index] = os.clock() + 60
            return false
        end
        if FlatDistance(Target.Part.Position, Home) <= Rescue.Radius then
            Rescue.Done[Index] = true
            return true
        end

        MoveTo(Target.Part.Position + Vector3.new(0, 3, 0), false)
        task.wait(0.4)

        local Start = os.clock()
        local Prompt = FindPrompt(Target.Model)
        while Rescue.Enabled and os.clock() - Start < PROMPT_WAIT and not (Prompt and Prompt.Enabled) do
            if Spot.OpenSafe then OpenSafeNow() end
            task.wait(0.5)
            Prompt = FindPrompt(Target.Model)
        end
        if not (Rescue.Enabled and Prompt and Prompt.Enabled) then
            Rescue.Retry[Index] = os.clock() + 60
            return false
        end

        Press(Prompt)
        task.wait(0.4)
        local Success = Follow(Target, Home)
        if Success then
            Rescue.Done[Index] = true
        else
            Rescue.Retry[Index] = os.clock() + 60
        end
        return Success
    end

    local function NextSpot(RootPosition)
        local Best, BestIndex, BestDistance
        for Index, Spot in ipairs(SPOTS) do
            if not Rescue.Done[Index] and os.clock() >= (Rescue.Retry[Index] or 0) then
                local Distance = (Spot.Position - RootPosition).Magnitude
                if not BestDistance or Distance < BestDistance then
                    Best, BestIndex, BestDistance = Spot, Index, Distance
                end
            end
        end
        return Best, BestIndex
    end

    local function StepInner()
        if AutoLock.Busy then return end
        local _, _, Root = GetCharacter()
        if not Root then return end
        local Spot, Index = NextSpot(Root.Position)
        if not Spot then
            if not Rescue.Notified then
                local AllDone = true
                for SpotIndex in ipairs(SPOTS) do
                    if not Rescue.Done[SpotIndex] then AllDone = false end
                end
                if AllDone then
                    Rescue.Notified = true
                    HubNotify("success", "Người dân", "Đã cứu xong tất cả", 6)
                end
            end
            return
        end

        AutoLock.Busy = true
        local WasAura, OldRange = State.KillAura, State.AuraRange
        State.KillAura = true
        State.AuraRange = math.max(State.AuraRange, HOVER_HEIGHT + CLEAR_RADIUS + 5)

        local Success = RescueSpot(Index, Spot, HOME_POSITION)

        State.KillAura, State.AuraRange = WasAura, OldRange
        AutoLock.Busy = false
        local _, _, NewRoot = GetCharacter()
        if NewRoot then
            NewRoot.Anchored = false
            NewRoot.AssemblyLinearVelocity = Vector3.zero
        end
        HubNotify(Success and "success" or "error", Spot.Name,
            Success and "Đã đưa người dân về nhà" or "Chưa cứu được người dân này", 4)
    end

    local function Step()
        if not pcall(StepInner) then
            AutoLock.Busy = false
            local _, _, Root = GetCharacter()
            if Root then Root.Anchored = false end
        end
    end

    local function SetRescue(Enabled)
        Rescue.Enabled = Enabled
        if Enabled then
            Rescue.Notified = false
            SetLoop("auto_rescue", true, 1, Step)
        else
            SetLoop("auto_rescue", false)
            AutoLock.Busy = false
            table.clear(Rescue.Done)
            table.clear(Rescue.Retry)
            local _, _, Root = GetCharacter()
            if Root then Root.Anchored = false end
        end
    end

    OnUnload(function() SetRescue(false) end)

    FarmTab:AddSwitch("Beta", false, SetRescue, "auto_rescue")
end)

-- ------------------------------------------------------------
-- antiafk: chống bị kick do đứng yên lâu
-- 1) Chặn sự kiện Idled của Roblox (kick sau ~20 phút) bằng VirtualUser
-- 2) Định kỳ giả lập hoạt động (click chuột phải ảo) để qua cơ chế AFK riêng của game
-- ------------------------------------------------------------
Module("antiafk", function()
    local VirtualUser = game:GetService("VirtualUser")
    local AntiAfk = { Enabled = false, Interval = 45 }

    -- Vô hiệu các kết nối Idled có sẵn (nếu executor hỗ trợ getconnections)
    local function DisableIdledConnections()
        if type(getconnections) ~= "function" then return end
        pcall(function()
            for _, Conn in ipairs(getconnections(LocalPlayer.Idled)) do
                if Conn.Disable then Conn:Disable() end
            end
        end)
    end

    local function Ping()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.zero, workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.new())
            task.wait(0.05)
            VirtualUser:Button2Up(Vector2.zero, workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.new())
        end)
    end

    Track(LocalPlayer.Idled:Connect(function()
        if AntiAfk.Enabled then Ping() end
    end))

    local function Tick() Ping() end

    local function SetAntiAfk(Enabled)
        AntiAfk.Enabled = Enabled
        if Enabled then DisableIdledConnections() end
        SetLoop("anti_afk", Enabled, AntiAfk.Interval, Tick)
    end

    OnUnload(function() SetAntiAfk(false) end)

    PlayerTab:AddSwitch("Chống AFK (không bị kick)", true, SetAntiAfk, "anti_afk")
    SetAntiAfk(true)    -- bật sẵn ngay khi tải script
end)

Module("settings", function()
    local SettingsTab = Window:CreateTab(T("tab.settings"))
    local Names = {}
    for Index, Code in ipairs(LANGS) do Names[Index] = LANG_NAMES[Code] or Code end
    local LanguageDropdown = SettingsTab:AddDropdown("Ngôn ngữ / Language / Idioma", Names, function(Choice)
        for _, Code in ipairs(LANGS) do
            if (LANG_NAMES[Code] or Code) == Choice then
                if Code ~= Lang then ApplyLanguage(Code) end
                return
            end
        end
    end)
    pcall(function() LanguageDropdown:Set(LANG_NAMES[Lang] or Lang) end)
end)

do
    local Ok, Connection = pcall(function()
        if type(Library.OnLanguageChanged) == "function" then
            return Library:OnLanguageChanged(OnLanguageChanged)
        end
    end)
    if Ok then LangConnection = Connection end
end

-- ============================================================
-- 5. BOOT
-- ============================================================
-- Tắt mọi tính năng, ngắt kết nối, dừng vòng lặp
local function Teardown()
    Generation += 1
    for Name in pairs(Loops) do Loops[Name] = nil end
    for Index = #Unloaders, 1, -1 do pcall(Unloaders[Index]) end
    table.clear(Unloaders)
    for _, Connection in ipairs(Connections) do pcall(function() Connection:Disconnect() end) end
    table.clear(Connections)
    ResetState()
end

Genv.MonsterHubUnload = function()
    if LangConnection then pcall(function() LangConnection:Disconnect() end) end
    Teardown()
    if Window then pcall(function() Window:Destroy() end) end
    for _, Gui in ipairs(MenuGuis) do pcall(function() Gui:Destroy() end) end
    table.clear(MenuGuis)
end

do
    local Before = SnapshotGuis()
    Window = Library:CreateWindow({
        HubName = "Monster Hub",
        AuthorName = "Courier cat",
        ToggleKey = Enum.KeyCode.RightShift,
    })
    PlayerTab = Window:CreateTab(T("tab.player"))
    FarmTab = Window:CreateTab(T("tab.farm"))

    for _, Mod in ipairs(ModuleList) do
        local Ok, Err = xpcall(Mod.Fn, debug.traceback)
        if not Ok then
            warn("[Monster Hub] module " .. Mod.Name .. ": " .. tostring(Err))
            HubNotify("error", Mod.Name, T("sys.module_error"), 8)
        end
    end

    CollectMenuGuis(Before)
    TranslateMenus()   -- đồng bộ chữ nếu thư viện/ngôn ngữ lưu khác với chuỗi gốc
end
