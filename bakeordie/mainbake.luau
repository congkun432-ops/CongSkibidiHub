if not game:IsLoaded() then game.Loaded:Wait() end

local Genv = (getgenv and getgenv()) or _G
if Genv.MonsterHubUnload then pcall(Genv.MonsterHubUnload) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local LIBRARY_URL = "https://raw.githubusercontent.com/congkun432-ops/CongSkibidiHub/refs/heads/main/menu_raw"
local BASE_URL = "https://raw.githubusercontent.com/congkun432-ops/CongSkibidiHub/refs/heads/main/bakeordie/"
local LANG_FILE = "MonsterHub_lang.txt"

local Library = loadstring(game:HttpGet(LIBRARY_URL))()

local Vault = {
    ConfigName = "MonsterHub",
    Debounce = 2,
    MaxWait = 10,
    Available = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function",
    Armed = false,
    Loading = false,
    Dirty = false,
    Stopped = false,
    Worker = false,
    SaveFailed = false,
    AutoSave = true,
    LastChange = 0,
    FirstChange = 0,
    Window = nil,
    Emit = nil,
    GetLang = nil,
}

do
    local function Notice(Type, Key)
        if Vault.Emit then Vault.Emit(Type, Key) end
    end

    function Vault.Apply()
        local Window = Vault.Window
        if not (Vault.Available and Window) then return end
        Vault.Loading = true
        local Ok, Err = pcall(function() return Window:LoadConfig(Vault.ConfigName) end)
        if not Ok then warn("[Monster Hub] không tải được config: " .. tostring(Err)) end
        task.delay(1.5, function() Vault.Loading = false end)
    end

    local function Flush()
        local Window = Vault.Window
        if not (Vault.Available and Window) then return false end
        local Ok, Saved = pcall(function() return Window:SaveConfig(Vault.ConfigName) end)
        if not (Ok and Saved) then return false end
        local Current = Vault.GetLang and Vault.GetLang()
        if Current then pcall(writefile, LANG_FILE, Current) end
        return true
    end

    local function SafeFlush()
        local Ok, Result = pcall(Flush)
        if Ok and Result then return true end
        if not Ok then warn("[Monster Hub] lỗi lưu settings: " .. tostring(Result)) end
        if not Vault.SaveFailed then
            Vault.SaveFailed = true
            Notice("error", "vault.save_fail")
        end
        return false
    end

    function Vault.MarkDirty()
        if not Vault.Armed or Vault.Loading or Vault.Stopped or not Vault.Available then return end
        if not Vault.AutoSave then return end
        local Now = os.clock()
        if not Vault.Dirty then Vault.FirstChange = Now end
        Vault.Dirty = true
        Vault.LastChange = Now
        if Vault.Worker then return end
        Vault.Worker = true
        task.spawn(function()
            while Vault.Dirty and not Vault.Stopped do
                task.wait(0.5)
                local Clock = os.clock()
                if Clock - Vault.LastChange >= Vault.Debounce or Clock - Vault.FirstChange >= Vault.MaxWait then
                    Vault.Dirty = false
                    SafeFlush()
                end
            end
            Vault.Worker = false
        end)
    end

    function Vault.SaveNow()
        if not Vault.Available then
            Notice("warning", "vault.no_fs")
            return false
        end
        Vault.Dirty = false
        local Ok = SafeFlush()
        if Ok then Notice("success", "vault.saved") end
        return Ok
    end

    function Vault.FlushSilent()
        if not Vault.Armed or Vault.Loading or Vault.Stopped or not Vault.Available then return end
        Vault.Dirty = false
        SafeFlush()
    end

    function Vault.FlushNow()
        if Vault.Dirty and Vault.Available then
            Vault.Dirty = false
            SafeFlush()
        end
    end
end

local function Fetch(Name, Quiet)
    local Ok, Result = pcall(function()
        local Chunk, CompileError = loadstring(game:HttpGet(BASE_URL .. Name), "=" .. Name)
        assert(Chunk, CompileError)
        return Chunk()
    end)
    if not Ok and not Quiet then warn("[Monster Hub] không tải được " .. Name .. ": " .. tostring(Result)) end
    return Ok and Result or nil
end

local LangData = Fetch("lang.luau")
if type(LangData) ~= "table" or type(LangData.Text) ~= "table" then
    LangData = { Text = {}, Langs = { "vi", "en", "pt" }, Names = { vi = "Tiếng Việt", en = "English", pt = "Português" } }
end
local Text, LANGS, LANG_NAMES = LangData.Text, LangData.Langs, LangData.Names

local EXTRA_TEXT = {
    ["cat.Pie"] = { "Bánh", "Pie", "Torta" },
    ["tab.lang"] = { "Ngôn ngữ", "Language", "Idioma" },
    ["player.section.move"] = { "Di chuyển", "Movement", "Movimento" },
    ["player.section.camera"] = { "Camera", "Camera", "Câmera" },
    ["player.section.system"] = { "Hệ thống", "System", "Sistema" },
    ["farm.pickup"] = { "Nhặt & gom đồ", "Pickup & bring", "Coletar e trazer" },
    ["farm.auto"] = { "Tự động", "Automation", "Automático" },
    ["chest.section"] = { "Rương", "Chests", "Baús" },
    ["misc.tools"] = { "Tiện ích", "Utilities", "Utilitários" },
    ["skip.day"] = { "Tự động qua ngày", "Auto skip day", "Pular dia automático" },
    ["rescue.auto"] = { "Tự động cứu người dân (Beta)", "Auto rescue civilians (Beta)", "Resgate automático de civis (Beta)" },
    ["afk.enable"] = { "Chống AFK (không bị kick)", "Anti-AFK (no kick)", "Anti-AFK (sem kick)" },
    ["fake.money.section"] = { "Fake tiền", "Fake money", "Dinheiro falso" },
    ["fake.money.enable"] = { "Bật fake tiền", "Enable fake money", "Ativar dinheiro falso" },
    ["fake.money.amount"] = { "Số tiền hiển thị (nghìn)", "Displayed amount (thousands)", "Valor exibido (milhares)" },
    ["fake.title"] = { "Fake", "Fake", "Falso" },
    ["fake.nolabel"] = { "Không tìm thấy nhãn trong giao diện game", "Label not found in the game UI", "Rótulo não encontrado na interface do jogo" },
    ["fake.nodigit"] = { "Nhãn không chứa số để thay", "The label has no number to replace", "O rótulo não tem número para substituir" },
    ["clear.title"] = { "Xóa vật cản", "Remove obstacles", "Remover obstáculos" },
    ["clear.restored"] = { "Đã hoàn lại %d phần vật cản", "Restored %d obstacle parts", "%d partes de obstáculos restauradas" },
    ["vault.title"] = { "Cài đặt", "Settings", "Configurações" },
    ["vault.save_fail"] = {
        "Không lưu được cài đặt (lỗi ghi file)",
        "Could not save settings (file write error)",
        "Não foi possível salvar as configurações (erro de gravação)",
    },
    ["vault.no_fs"] = {
        "Executor không hỗ trợ ghi file: cài đặt sẽ không được lưu",
        "The executor cannot write files: settings will not be saved",
        "O executor não pode gravar arquivos: as configurações não serão salvas",
    },
    ["vault.save"] = { "Lưu cài đặt", "Save settings", "Salvar configurações" },
    ["vault.save_btn"] = { "Lưu", "Save", "Salvar" },
    ["vault.saved"] = { "Đã lưu cài đặt", "Settings saved", "Configurações salvas" },
    ["vault.auto"] = { "Tự động lưu khi thay đổi", "Auto-save on change", "Salvar automaticamente ao alterar" },
    ["visual.section"] = { "Hình ảnh", "Visuals", "Visual" },
    ["visual.nofog"] = { "Xóa sương mù", "No fog", "Sem neblina" },
    ["visual.night"] = { "Nhìn đêm", "Night vision", "Visão noturna" },
    ["clear.done"] = { "Đã xóa %d phần vật cản", "Removed %d obstacle parts", "%d partes de obstáculos removidas" },
    ["clear.none"] = { "Không tìm thấy vật cản nào", "No obstacles found", "Nenhum obstáculo encontrado" },
}
for Key, Entry in pairs(EXTRA_TEXT) do
    if Text[Key] == nil then Text[Key] = Entry end
end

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
Vault.GetLang = function() return Lang end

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

local function Labels(Prefix, Ids)
    local List = {}
    for Index, Id in ipairs(Ids) do List[Index] = T(Prefix .. Id) end
    return List
end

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

local DEFAULTS = {
    KillAura = false, AuraDelay = 0.01, AuraRange = 30, AuraSlot = 1,
    Noclip = false, SpeedBoost = false, SpeedValue = 30, InstantInteract = false,
    CollectRange = 100, InstantReload = false,
    GunAura = false, GunSlot = 1, RapidGun = false, RapidGunDelay = 0,
    RapidMelee = false, RapidMeleeDelay = 0,
    ArmHide = false, SkipCutscene = false, AcornFarm = false, InfiniteJump = false,
    GrindBusy = false, AuraSeen = -10,
    Fly = false, FlySpeed = 60, ThirdPerson = false, MaxZoom = 128,
}
local State = {}
local function ResetState()
    for Key, Value in pairs(DEFAULTS) do State[Key] = Value end
end
ResetState()

local Window
-- Cầu nối giữa logic và giao diện (ui.luau):
--   Actions  = hàm callback cho nút      Choices  = danh sách lựa chọn cho dropdown
--   Defaults = giá trị mặc định           Controls = nút do ui.luau tạo mà logic cần dùng lại
local Actions, Choices, Defaults, Controls = {}, {}, {}, {}
local Remotes
local SafeRemote

local Generation = 0
local Loops = {}
local Connections = {}
local Unloaders = {}
local AutoLock = { Busy = false }
local ModuleList = {}

local function Track(Connection)
    table.insert(Connections, Connection)
    return Connection
end

local function OnUnload(Fn)
    table.insert(Unloaders, Fn)
end

local function Module(Name, Fn)
    table.insert(ModuleList, { Name = Name, Fn = Fn })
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

local function HubNotify(Type, Title, Content, Duration)
    pcall(function()
        Window:Notify({ Type = Type, Title = Title, Content = Content, Duration = Duration or 5 })
    end)
end

local PromptSet, PromptReady = {}, false

local function GetPrompts()
    if not PromptReady then
        PromptReady = true
        for _, Object in ipairs(workspace:GetDescendants()) do
            if Object:IsA("ProximityPrompt") then PromptSet[Object] = true end
        end
        Track(workspace.DescendantAdded:Connect(function(Object)
            if Object:IsA("ProximityPrompt") then PromptSet[Object] = true end
        end))
        Track(workspace.DescendantRemoving:Connect(function(Object)
            PromptSet[Object] = nil
        end))
    end
    return PromptSet
end

local ItemData = {}
local TagCache = {}

task.spawn(function()
    local Success, Result = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Client", 30):WaitForChild("ClientRemotes", 30))
    end)
    if Success and type(Result) == "table" then Remotes = Result end
end)

task.spawn(function()
    local Success, Result = pcall(function()
        return ReplicatedStorage:WaitForChild("ZAP", 30):WaitForChild("ZAP_RELIABLE", 30)
    end)
    if Success and Result then SafeRemote = Result end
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
            Prompt:InputHoldBegin()
            task.wait(0.1)
            Prompt:InputHoldEnd()
        end)
    end
    task.wait(0.15)
    if Prompt.Parent then
        Prompt.HoldDuration = HoldDuration
        Prompt.RequiresLineOfSight = LineOfSight
    end
    return Fired
end

local WEAPON_WORDS = {
    Gun = { "gun", "handgun", "rifle", "pistol", "shotgun", "revolver", "smg", "uzi", "firearm", "sniper",
        "musket", "carbine", "blaster", "raygun", "minigun", "magnum", "launcher" },
    Sword = { "sword", "katana", "machete", "blade", "melee", "axe", "bat", "knife", "hammer", "club", "scythe",
        "saber", "cleaver", "crowbar", "shovel", "spear", "mace", "sledgehammer", "dagger", "rapier" },
}
local WEAPON_ORDER = { "Gun", "Sword" }
local WeaponCache = {}

local function WordSet(Content)
    local Set = {}
    local Lower = string.lower(Content)
    Set[Lower] = true
    for Word in string.gmatch(Content, "%u%l*") do Set[string.lower(Word)] = true end
    for Word in string.gmatch(Lower, "%a+") do Set[Word] = true end
    return Set
end

local function CollectLabels(Value, Depth, Out)
    if type(Value) == "string" then
        if #Value <= 24 then table.insert(Out, Value) end
        return
    end
    if type(Value) ~= "table" or Depth <= 0 then return end
    for Key, Item in pairs(Value) do
        if type(Key) == "string" and #Key <= 24 and Item == true then table.insert(Out, Key) end
        CollectLabels(Item, Depth - 1, Out)
    end
end

local function WeaponKind(Name)
    if type(Name) ~= "string" then return nil end
    local Cached = WeaponCache[Name]
    if Cached ~= nil then return Cached or nil end
    local Kind = false
    if not (HasTag(Name, "Ingredient") or HasTag(Name, "CraftingPart") or HasTag(Name, "Corpse") or HasTag(Name, "Pie")) then
        local Found = {}
        local Collected = { Name }
        CollectLabels(ItemData[Name], 2, Collected)
        for _, Label in ipairs(Collected) do
            for Word in pairs(WordSet(Label)) do Found[Word] = true end
        end
        for _, Candidate in ipairs(WEAPON_ORDER) do
            for _, Word in ipairs(WEAPON_WORDS[Candidate]) do
                if Found[Word] then
                    Kind = Candidate
                    break
                end
            end
            if Kind then break end
        end
    end
    WeaponCache[Name] = Kind
    return Kind or nil
end

local HOTBAR_KINDS = {
    gun = "Gun",
    melee = "Melee",
    craftingpart = "CraftingPart",
    corpse = "Corpse",
    revivekit = "Medical",
    healing = "Medical",
}
local SlotCache = { Time = -10, Sword = nil, Gun = nil, Hotbar = {} }
local HotbarSlots

local function FindHotbarSlots()
    if HotbarSlots and HotbarSlots.Parent then return HotbarSlots end
    local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local Hotbar = PlayerGui and PlayerGui:FindFirstChild("Hotbar", true)
    HotbarSlots = Hotbar and Hotbar:FindFirstChild("Slots")
    return HotbarSlots
end

local function ReadHotbar()
    local Kinds = {}
    local Slots = FindHotbarSlots()
    if not Slots then return Kinds end
    for _, Button in ipairs(Slots:GetDescendants()) do
        if Button:IsA("ImageButton") then
            local TypeLabel = Button:FindFirstChild("SlotType")
            local NumberLabel = Button:FindFirstChild("SlotNumber")
            if TypeLabel and NumberLabel then
                local Slot = tonumber(string.match(NumberLabel.Text, "%d+"))
                local Raw = string.lower((string.gsub(TypeLabel.Text, "[^%a]", "")))
                if Slot and Raw ~= "" then
                    Kinds[Slot] = HOTBAR_KINDS[Raw] or "Other"
                end
            end
        end
    end
    return Kinds
end

local function RescanWeaponSlots()
    SlotCache.Time = os.clock()
    SlotCache.Sword, SlotCache.Gun = nil, nil
    local Hotbar = ReadHotbar()
    SlotCache.Hotbar = Hotbar
    local Order = {}
    for Slot in pairs(Hotbar) do table.insert(Order, Slot) end
    table.sort(Order)
    for _, Slot in ipairs(Order) do
        local Kind = Hotbar[Slot]
        if Kind == "Melee" and not SlotCache.Sword then
            SlotCache.Sword = Slot
        elseif Kind == "Gun" and not SlotCache.Gun then
            SlotCache.Gun = Slot
        end
    end
    if SlotCache.Sword and SlotCache.Gun then return end

    local Inventory = GetInventory()
    local Ok, Slots = pcall(function() return Inventory and Inventory.getState() end)
    if not (Ok and type(Slots) == "table") then return end
    local Indexes = {}
    for Slot, Entry in pairs(Slots) do
        if type(Slot) == "number" and type(Entry) == "table" then table.insert(Indexes, Slot) end
    end
    table.sort(Indexes)
    for _, Slot in ipairs(Indexes) do
        local Known = Hotbar[Slot]
        if not (Known and Known ~= "Melee" and Known ~= "Gun") then
            local Stored = Slots[Slot].storedObjects
            local Object = type(Stored) == "table" and Stored[1]
            local Name = type(Object) == "table" and Object.objectName
            local Kind = WeaponKind(Name)
            if Kind and not SlotCache[Kind] then SlotCache[Kind] = Slot end
        end
    end
end

local function RefreshSlots()
    if os.clock() - SlotCache.Time > 0.5 then pcall(RescanWeaponSlots) end
end

local function SmartSlot(Kind, Fallback)
    RefreshSlots()
    return SlotCache[Kind] or Fallback
end

local function HotbarKind(Slot)
    RefreshSlots()
    return SlotCache.Hotbar[Slot]
end

local function GetHeldSlot()
    local Inventory = GetInventory()
    local Ok, Value = pcall(function() return Inventory and Inventory.getActiveSlot() end)
    if Ok and type(Value) == "number" then return Value end
    local Controller = GetController()
    if Controller and type(Controller.activeSlot) == "number" then return Controller.activeSlot end
    return nil
end

local function AuraSlotNow() return SmartSlot("Sword", State.AuraSlot) end
local function GunSlotNow() return SmartSlot("Gun", State.GunSlot) end

local LangConnection
local MenuGuis = {}
local HookedGuis = {}
local Lookup = {}

for Key, Entry in pairs(Text) do
    for _, Content in ipairs(Entry) do
        if Lookup[Content] == nil then Lookup[Content] = Key end
    end
end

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
    Vault.MarkDirty()
    TranslateMenus()
    HubNotify("success", T("lang.notify"), T("lang.changed", LANG_NAMES[Lang]), 4)
end

local function OnLanguageChanged(Code)
    if Code == Lang then return end
    for _, Name in ipairs(LANGS) do
        if Name == Code then
            ApplyLanguage(Code)
            return
        end
    end
end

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
            for Prompt in pairs(GetPrompts()) do
                MakePromptInstant(Prompt)
            end
            PromptConnection = workspace.DescendantAdded:Connect(function(Descendant)
                if Descendant:IsA("ProximityPrompt") then
                    task.defer(MakePromptInstant, Descendant)
                end
            end)
            return
        end
        for Prompt in pairs(GetPrompts()) do
            local OldDuration = Prompt:GetAttribute("HoldDuration_Old")
            if OldDuration ~= nil then Prompt.HoldDuration = OldDuration end
        end
    end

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

    local function CameraDistance()
        local Camera = workspace.CurrentCamera
        local Character = LocalPlayer.Character
        local Head = Character and Character:FindFirstChild("Head")
        if Camera and Head then
            return (Camera.CFrame.Position - Head.Position).Magnitude
        end
    end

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

    local function SetArmHide(Enabled)
        State.ArmHide = Enabled
        SetLoop("arm_hide", Enabled, 0.1, UpdateArm)
        if not Enabled then
            RestoreArm()
            WatchArm(nil)
            ArmState.ShouldHide = false
        end
    end

    local SavedCamera
    local PinningZoom = false
    local DesiredZoom = 12
    local ThirdPersonConnections = {}
    local CheckQueued = false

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

    OnUnload(function()
        SetNoclip(false)
        SetFly(false)
        SetInstantInteract(false)
        SetThirdPerson(false)
    end)

    Actions.SetSpeedBoost = function(Enabled) State.SpeedBoost = Enabled end
    Actions.SetSpeedValue = function(Value) State.SpeedValue = math.clamp(Value, 1, 200) end
    Actions.SetFly = SetFly
    Actions.SetFlySpeed = function(Value) State.FlySpeed = math.clamp(Value, 10, 300) end
    Actions.SetNoclip = SetNoclip
    Actions.SetInfiniteJump = function(Enabled) State.InfiniteJump = Enabled end

    Actions.SetThirdPerson = SetThirdPerson
    Actions.SetMaxZoom = function(Value) State.MaxZoom = math.clamp(Value, 20, 500) end

    Actions.SetInstantInteract = SetInstantInteract
    Actions.SetAutoSave = function(Enabled)
        Vault.AutoSave = Enabled
        if not Enabled then task.defer(Vault.FlushSilent) end
    end
    Actions.SaveSettings = function()
        pcall(Vault.SaveNow)
    end
end)

Module("antiafk", function()
    local VirtualUser = game:GetService("VirtualUser")
    local AntiAfk = { Enabled = false, Interval = 45 }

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
            local Camera = workspace.CurrentCamera
            local Frame = Camera and Camera.CFrame or CFrame.new()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.zero, Frame)
            task.wait(0.05)
            VirtualUser:Button2Up(Vector2.zero, Frame)
        end)
    end

    Track(LocalPlayer.Idled:Connect(function()
        if AntiAfk.Enabled then Ping() end
    end))

    local function SetAntiAfk(Enabled)
        AntiAfk.Enabled = Enabled
        if Enabled then DisableIdledConnections() end
        SetLoop("anti_afk", Enabled, AntiAfk.Interval, Ping)
    end

    OnUnload(function() SetAntiAfk(false) end)

    Actions.SetAntiAfk = SetAntiAfk
    SetAntiAfk(true)
end)

Module("combat", function()
    local ATTACK_PAUSE = 0.03
    local DEFAULT_SHOT = "\000\a\216\131u\191/\180@\189\218\003\143\190\001\230\2546\196\016\149MB\191~\232B\1606\238>@\163[?\131\a_\190"
    local GUN_MAX_SHOTS_PER_TICK = 40
    local GUN_FALLBACK_MAG = 12
    local AMMO_KEYS = { "ammo", "clip", "magazine", "bullets", "rounds" }
    local AMMO_SKIP = { "max", "reserve", "total", "capacity", "size", "spare" }
    local GUN_FIELDS = { "fireRate", "burstCooldown", "windupDuration", "visualKickBack" }
    local MELEE_FIELDS = { "attackDebounce" }

    local GunCursor = 0
    local GunShots = 0
    local LastReloadSent = 0
    local LastGunReload = 0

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

        State.AuraSeen = os.clock()
        if State.GrindBusy then return end

        local AuraSlot = AuraSlotNow()
        local Held = GetHeldSlot()
        if Held and Held ~= AuraSlot then
            pcall(function() Remotes.switchSlot.fire(AuraSlot) end)
            task.wait(0.1)
        end

        pcall(function() Remotes.heldObjectReplication.useTool.fire() end)
        task.wait(State.AuraDelay)
        pcall(function()
            Remotes.meleeAttack.fire({
                monsters = Targets,
                activeSlot = AuraSlotNow(),
                civilians = {},
            })
        end)
        task.wait(State.AuraDelay)
    end

    Every(ATTACK_PAUSE, function() return State.KillAura and Remotes end, RunKillAura)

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

    local function AutoReloadGun()
        local Ammo = GetGunAmmo(GunSlotNow())
        local NeedReload
        if Ammo ~= nil then
            NeedReload = Ammo <= 0
        else
            NeedReload = GunShots >= GUN_FALLBACK_MAG
        end
        if NeedReload and os.clock() - LastGunReload > 0.5 then
            LastGunReload = os.clock()
            GunShots = 0
            ReloadSlot(GunSlotNow())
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

        State.AuraSeen = os.clock()
        if State.GrindBusy then return end

        if not State.KillAura then
            local GunSlot = GunSlotNow()
            local Held = GetHeldSlot()
            if Held and Held ~= GunSlot then
                pcall(function() Remotes.switchSlot.fire(GunSlot) end)
                task.wait(0.1)
            end
        end

        local Controller = GetController()
        if Controller and Controller.reloading then return end
        AutoReloadGun()

        for _ = 1, math.min(Count, GUN_MAX_SHOTS_PER_TICK) do
            GunCursor = GunCursor % Count + 1
            local Target = Targets[GunCursor]
            local Direction = Target.Position - Origin
            if Direction.Magnitude > 0.001 then
                Remote:FireServer(BuildShot(GunSlotNow(), Direction.Unit, Target.Position), { Target.Humanoid })
                GunShots += 1
                if GetGunAmmo(GunSlotNow()) == nil and GunShots >= GUN_FALLBACK_MAG then break end
            end
        end
        AutoReloadGun()
    end

    local function SetGunAura(Enabled)
        State.GunAura = Enabled
        if Enabled then
            GunShots = 0
            if Remotes then
                pcall(function() Remotes.switchSlot.fire(GunSlotNow()) end)
            end
        end
        SetLoop("gun_aura", Enabled, function() return math.max(0.01, State.AuraDelay) end, RunGunAura)
    end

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

    Actions.SetKillAura = function(Enabled)
        State.KillAura = Enabled
        if Enabled and Remotes then
            pcall(function() Remotes.switchSlot.fire(AuraSlotNow()) end)
        end
    end
    Actions.SetGunAura = SetGunAura
    Actions.SetAuraDelay = function(Value) State.AuraDelay = math.clamp(Value, 0, 0.01) end
    Actions.SetAuraRange = function(Value) State.AuraRange = math.clamp(Value, 1, 1000) end

    Actions.SetRapidGun = SetRapidGun
    Actions.SetRapidGunDelay = function(Value) State.RapidGunDelay = math.clamp(Value, 0, 0.3) end
    Actions.SetInstantReload = SetInstantReload
    Actions.SetRapidMelee = SetRapidMelee
    Actions.SetRapidMeleeDelay = function(Value) State.RapidMeleeDelay = math.clamp(Value, 0, 0.3) end
end)

Module("collect", function()
    local COLLECT_CATEGORIES = { "Ingredient", "Item", "Material", "Corpse", "Medical", "Pie" }
    local GRIND_CATEGORIES = { "Material", "Corpse", "Pie" }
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
    local PieExtra = ToSet({})
    local CollectBlacklist = { Skull = true }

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

    Actions.SetCollectEnabled = function(Enabled)
        Collect.Enabled = Enabled
        Collect.Refresh()
    end
    Choices.Collect = function() return Labels("cat.", COLLECT_CATEGORIES) end
    Actions.SetCollectTypes = function(List)
        Collect.Selected = LabelsToSet("cat.", COLLECT_CATEGORIES, List)
        Collect.Refresh()
    end
    Actions.SetCollectRange = function(Value) State.CollectRange = math.clamp(Value, 1, 2000) end

    local GRIND_BUFFER = "0\001"
    local GrindStations = { Material = "BlueprintsTable", Corpse = "Grinder" }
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

    local SELL_CAPACITY = 18
    local SELL_FULL_RETRY = 20
    local SELL_FAILS_TO_FULL = 2
    local SellStands = {}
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

    local function SlotItemName(Slots, Slot)
        local Entry = Slots and Slot and Slots[Slot]
        if type(Entry) ~= "table" or type(Entry.storedObjects) ~= "table" then return nil end
        return StoredObjectName(Entry.storedObjects[1])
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
        local AuraSlot, GunSlot = AuraSlotNow(), GunSlotNow()
        for _, Slot in ipairs(Indexes) do
            if Slot ~= AuraSlot and Slot ~= GunSlot then
                local Kind = HotbarKind(Slot)
                local Category, Trusted
                if Kind == "CraftingPart" then
                    Category, Trusted = "Material", true
                elseif Kind == "Corpse" then
                    Category, Trusted = "Corpse", true
                elseif Kind == nil or Kind == "Other" then
                    local Name = StoredObjectName(Slots[Slot].storedObjects[1])
                    if Name and not WeaponKind(Name) then Category = Collect.Classify(Name) end
                end
                if Category == "Pie" then
                    local Deposit = Grind.Selected.Pie and PickSellDeposit()
                    if Deposit then return Slot, Deposit, Category, Trusted end
                elseif Category then
                    local StationName = Grind.Selected[Category] and GrindStations[Category]
                    local Deposit = StationName and GetDepositPart(StationName)
                    if Deposit then return Slot, Deposit, Category, Trusted end
                end
            end
        end
        return nil
    end

    local function RunGrind()
        ResolvePending()
        if os.clock() - State.AuraSeen < 1.5 then return end
        local Slots = GetInventorySlots()
        local Slot, Deposit, Category, Trusted = FindGrindJob()
        local _, _, Root = GetCharacter()
        if not (Slot and Root) then return end
        local Remote = GetZapRemote("ZAP_RELIABLE")
        if not Remote then return end

        State.GrindBusy = true
        pcall(function()
            local Target = SlotItemName(Slots, Slot)
            if Remotes and Remotes.switchSlot then
                pcall(function() Remotes.switchSlot.fire(Slot) end)
                task.wait(0.1)
            end

            local After = GetInventorySlots()
            local Name = SlotItemName(After, Slot)
            if Name ~= Target then return end
            if not Trusted and (not Name or WeaponKind(Name)) then return end
            local Active = GetHeldSlot()
            if Active and Active ~= Slot then return end

            if Category == "Pie" then
                PendingDeposit = { Slot = Slot, Deposit = Deposit, Before = SlotAmount(After, Slot) }
            end
            pcall(function()
                Remote:FireServer(buffer.fromstring(GRIND_BUFFER), { Deposit })
            end)
        end)
        State.GrindBusy = false
    end

    local function SetGrind(Enabled)
        SetLoop("grind", Enabled, function() return math.max(0.05, Grind.Delay) end, RunGrind)
    end

    OnUnload(function() SetGrind(false) end)

    Actions.SetGrind = SetGrind
    Choices.Grind = function() return Labels("cat.", GRIND_CATEGORIES) end
    Actions.SetGrindTypes = function(List)
        Grind.Selected = LabelsToSet("cat.", GRIND_CATEGORIES, List)
    end
    Defaults.GrindDelay = Grind.Delay
    Actions.SetGrindDelay = function(Value) Grind.Delay = math.clamp(Value, 0.05, 2) end
end)

Module("bring", function()
    local BRING_MODES = { "All", "Item", "Body" }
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

    Actions.SetBringEnabled = function(Enabled) Bring.Enabled = Enabled end
    Choices.Bring = function() return Labels("bring.", BRING_MODES) end
    Actions.SetBringMode = function(Choice)
        Bring.Mode = IdFromLabel("bring.", BRING_MODES, Choice) or "All"
    end
    Defaults.BringDelay = Bring.Delay
    Actions.SetBringDelay = function(Value) Bring.Delay = math.clamp(Value, 0, 0.2) end
end)

Module("acorn", function()
    -- Sự kiện hạt dẻ nằm ở file riêng (bakeordie/hat_de). Xóa file đó là tự tắt tính năng này.
    local Extension = Fetch("hat_de", true)
    if type(Extension) ~= "function" then return end
    Extension({
        State = State, Text = Text, Actions = Actions,
        HubNotify = HubNotify, OnUnload = OnUnload,
        GetCharacter = GetCharacter, GetObjectPosition = GetObjectPosition,
        GetMonsterPosition = GetMonsterPosition, GetPrompts = GetPrompts,
        GetZapRemote = GetZapRemote, PressPrompt = PressPrompt,
        RunService = RunService, HttpService = HttpService,
        LocalPlayer = LocalPlayer, Genv = Genv,
    })
end)

Module("skipday", function()
    local HEIGHT = 100000
    local SkipDay = { Enabled = false, Hanging = false, HoverPos = nil, LastPress = 0, Cooldown = 6, Origin = nil }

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

    local function RespawnPosition()
        local Spawn = LocalPlayer.RespawnLocation or workspace:FindFirstChildWhichIsA("SpawnLocation", true)
        if Spawn then return Spawn.Position + Vector3.new(0, 4, 0) end
        return SkipDay.Origin
    end

    local function StepInner()
        if AutoLock.Busy or os.clock() - SkipDay.LastPress < SkipDay.Cooldown then return end
        local _, _, Root = GetCharacter()
        if not Root then return end

        if SkipDay.Hanging and not Root.Anchored then Hover(Root) end

        local Prompt = FindPrompt()
        if not (Prompt and Prompt.Enabled) then return end
        local Target = PromptPosition(Prompt)
        if not Target then return end
        SkipDay.HoverPos = SkipDay.HoverPos or (Target + Vector3.new(0, HEIGHT, 0))

        AutoLock.Busy = true
        local Fired = PressPrompt(Prompt)
        task.wait(0.6)
        Prompt = FindPrompt()
        if Prompt and Prompt.Enabled then
            Release(Root)
            Root.AssemblyLinearVelocity = Vector3.zero
            Root.CFrame = CFrame.new(Target + Vector3.new(0, 3, 0))
            task.wait(0.3)
            Fired = PressPrompt(Prompt)
            task.wait(0.3)
        end
        SkipDay.LastPress = os.clock()

        local _, _, NewRoot = GetCharacter()
        if NewRoot then Hover(NewRoot) end
        AutoLock.Busy = false
        HubNotify(Fired and "success" or "error", "Skip Day",
            Fired and "Đã bấm qua ngày, đang treo trên cao" or "Không bấm được nút Skip Day", 4)
    end

    local function Step()
        if not pcall(StepInner) then AutoLock.Busy = false end
    end

    local function SetSkipDay(Enabled)
        SkipDay.Enabled = Enabled
        if Enabled then
            local _, _, Root = GetCharacter()
            SkipDay.Origin = Root and Root.Position or SkipDay.Origin
            SetLoop("skip_day", true, 0.5, Step)
            return
        end
        SetLoop("skip_day", false)
        AutoLock.Busy = false
        local _, _, Root = GetCharacter()
        if Root then
            Release(Root)
            local Position = RespawnPosition()
            if Position then
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.CFrame = CFrame.new(Position)
            end
        end
        SkipDay.HoverPos = nil
    end

    OnUnload(function() SetSkipDay(false) end)

    Actions.SetSkipDay = SetSkipDay
end)

Module("civilians", function()
    local PROMPT_NAME = "RescuedCivilianEscortPrompt"
    local HOME_POSITION = Vector3.new(-28, 52, 106)
    local FOLLOW_HEIGHT = 8
    local HOVER_HEIGHT = 10
    local CLEAR_RADIUS = 50
    local CLEAR_TIMEOUT = 120
    local FIND_RADIUS = 150
    local PROMPT_WAIT = 10
    local Rescue = {
        Enabled = false, Done = {}, Retry = {}, Radius = 50, Timeout = 240, Notified = false,
        -- bảng ghi nhớ boss: đã từng thấy / đã bị giết (giữ nguyên khi tắt bật lại nút)
        Boss = { Seen = false, Killed = false },
    }

    local BOSS_NAME = "DoomberryZombie"
    local BOSS_WAIT_POSITION = Vector3.new(-431, -8, 64)
    local BOSS_APPEAR_TIMEOUT = 90
    local BOSS_ASSUME_KILLED = 20
    local BOSS_FIGHT_TIMEOUT = 600
    local BOSS_HOVER = 10
    local ELEVATOR_PATH = {
        "World", "ScienceLab", "Environment", "BossDoor",
        "CardScanner", "CardScannerBase", "ProximityPrompt",
    }

    local SPOTS = {
        { Name = "Bác sĩ", Position = Vector3.new(431, 82, -39), NeedCode = true, NeedBoss = true, Object = "Hospital Civilian" },
        { Name = "Xạ thủ", Position = Vector3.new(122, 95, -176) },
        { Name = "Khách VIP", Position = Vector3.new(255, 69, -20) },
        { Name = "Điểm 4", Position = Vector3.new(651, 80, 237) },
        { Name = "Điểm 5", Position = Vector3.new(657, 79, -167) },
        { Name = "Ngân hàng", Position = Vector3.new(1017, 81, -133), OpenSafe = true, Object = "Bank Civilian" },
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

    local function NearestCivilian(Position, Object)
        local Folder = workspace:FindFirstChild("Civilians")
        if not Folder then return end
        if Object then
            for _, Model in ipairs(Folder:GetChildren()) do
                local Prompt = Model:IsA("Model") and FindPrompt(Model)
                local Part = Prompt and CivilianPart(Model)
                if Part and Prompt.ObjectText == Object then
                    return { Model = Model, Part = Part }
                end
            end
        end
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

    local function HoldAt(Position)
        local _, _, Root = GetCharacter()
        if not Root then return false end
        Root.AssemblyLinearVelocity = Vector3.zero
        Root.CFrame = CFrame.new(Position)
        Root.Anchored = true
        return true
    end

    local function PromptPosition(Prompt)
        local Parent = Prompt.Parent
        if Parent and Parent:IsA("Attachment") then return Parent.WorldPosition end
        if Parent and Parent:IsA("BasePart") then return Parent.Position end
        return Parent and GetObjectPosition(Parent) or nil
    end

    local function FindBoss()
        local Folder = workspace:FindFirstChild("Monsters")
        local Boss = Folder and Folder:FindFirstChild(BOSS_NAME)
        return Boss and Boss:IsA("Model") and Boss or nil
    end

    local function BossAlive(Boss)
        if not (Boss and Boss.Parent) then return false end
        local Humanoid = Boss:FindFirstChildOfClass("Humanoid")
        return not Humanoid or Humanoid.Health > 0
    end

    -- Cập nhật bảng boss: thấy boss còn sống => Seen; từng thấy mà giờ mất/hết máu => Killed
    local function UpdateBossTable()
        local Record = Rescue.Boss
        if Record.Killed then return end
        local Boss = FindBoss()
        if BossAlive(Boss) then
            Record.Seen = true
        elseif Record.Seen or Boss then
            Record.Killed = true
        end
    end

    local function FindElevatorPrompt()
        local Node = workspace
        for _, Name in ipairs(ELEVATOR_PATH) do
            Node = Node and Node:FindFirstChild(Name)
        end
        if Node and Node:IsA("ProximityPrompt") then return Node end
        for Prompt in pairs(GetPrompts()) do
            if Prompt.ObjectText == "Use Elevator" then return Prompt end
        end
        return nil
    end

    local function HoverAboveBoss(Boss)
        local Ok, Box, Size = pcall(function() return Boss:GetBoundingBox() end)
        if Ok and Box and Size then
            return Box.Position + Vector3.new(0, Size.Y / 2 + BOSS_HOVER, 0), Size.Y
        end
        local Position = GetMonsterPosition(Boss)
        if Position then return Position + Vector3.new(0, BOSS_HOVER + 5, 0), 10 end
        return nil
    end

    local function InCutscene()
        return LocalPlayer:GetAttribute("IsInCutscene") == true
    end

    -- Trả về true khi boss đã chết (hoặc đã được ghi trong bảng là đã giết)
    local function DefeatBoss()
        UpdateBossTable()
        if Rescue.Boss.Killed then return true end

        -- Chờ boss xuất hiện ở tọa độ kích hoạt; trong lúc chờ kill aura vẫn đánh liên tục
        local Start, SawCutscene, Boss = os.clock(), false, nil
        while Rescue.Enabled and os.clock() - Start < BOSS_APPEAR_TIMEOUT do
            local _, _, Root = GetCharacter()
            if not Root then return false end
            if not Root.Anchored or (Root.Position - BOSS_WAIT_POSITION).Magnitude > 3 then
                HoldAt(BOSS_WAIT_POSITION)
            end
            if InCutscene() then SawCutscene = true end
            Boss = FindBoss()
            if BossAlive(Boss) then break end
            UpdateBossTable()
            if Rescue.Boss.Killed then return true end
            -- không có phim, không thấy boss mà nút thang máy đã mở => boss đã chết từ trước
            if not SawCutscene and os.clock() - Start >= BOSS_ASSUME_KILLED then
                local Prompt = FindElevatorPrompt()
                if Prompt and Prompt.Enabled then
                    Rescue.Boss.Killed = true
                    return true
                end
            end
            task.wait(0.3)
        end
        if not BossAlive(Boss) then return false end
        Rescue.Boss.Seen = true

        -- Bay trên đầu boss, kill aura liên tục xả sát thương
        local FightStart = os.clock()
        while Rescue.Enabled and BossAlive(Boss) and os.clock() - FightStart < BOSS_FIGHT_TIMEOUT do
            local Hover, Height = HoverAboveBoss(Boss)
            if Hover then
                State.AuraRange = math.max(State.AuraRange, Height / 2 + BOSS_HOVER + 25)
                if not HoldAt(Hover) then return false end
            end
            task.wait(0.1)
        end
        if not Rescue.Enabled or BossAlive(Boss) then return false end
        Rescue.Boss.Killed = true

        -- Chờ hết phim sau khi boss chết (nếu có)
        local CutStart = os.clock()
        while Rescue.Enabled and not InCutscene() and os.clock() - CutStart < 5 do task.wait(0.1) end
        local CutBegin = os.clock()
        while Rescue.Enabled and InCutscene() and os.clock() - CutBegin < 90 do task.wait(0.2) end
        return true
    end

    local function UseElevator()
        local Prompt
        for _ = 1, 6 do
            Prompt = FindElevatorPrompt()
            if Prompt or not Rescue.Enabled then break end
            task.wait(1)
        end
        local Position = Prompt and PromptPosition(Prompt)
        if not Position then
            HubNotify("error", "Bác sĩ", "Không tìm thấy nút thang máy", 5)
            return false
        end
        MoveTo(Position + Vector3.new(0, 3, 0), false)
        task.wait(0.5)
        local Start = os.clock()
        while Rescue.Enabled and Prompt.Parent and not Prompt.Enabled and os.clock() - Start < 10 do
            task.wait(0.5)
        end
        if not (Rescue.Enabled and Prompt.Parent and Prompt.Enabled) then return false end
        PressPrompt(Prompt)
        task.wait(2)
        return true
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

        -- Bác sĩ: hạ boss (nếu chưa giết) rồi bấm nút thang máy, xong mới bay tới chỗ bác sĩ
        if Spot.NeedBoss then
            if not DefeatBoss() then
                Rescue.Retry[Index] = os.clock() + 60
                HubNotify("error", Spot.Name, "Chưa hạ được boss", 5)
                return false
            end
            if not UseElevator() then
                Rescue.Retry[Index] = os.clock() + 60
                return false
            end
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

        local Target = NearestCivilian(Spot.Position, Spot.Object)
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

        PressPrompt(Prompt)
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
        pcall(UpdateBossTable)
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
            return
        end
        SetLoop("auto_rescue", false)
        AutoLock.Busy = false
        table.clear(Rescue.Done)
        table.clear(Rescue.Retry)
        local _, _, Root = GetCharacter()
        if Root then Root.Anchored = false end
    end

    OnUnload(function() SetRescue(false) end)

    Actions.SetRescue = SetRescue
end)

Module("chest", function()
    local CHEST_TYPES = { "Chest", "Fridge", "Cactus" }
    local ChestFilter = { Chest = true, Fridge = true }
    local ChestState = {
        Opened = setmetatable({}, { __mode = "k" }),
        Origin = nil,
        Idle = false,
    }

    local function OpenSafe()
        if not SafeRemote then return end
        pcall(function()
            SafeRemote:FireServer(buffer.fromstring("G"), {})
        end)
    end

    local function PromptPosition(Prompt, Fallback)
        local Parent = Prompt.Parent
        if Parent and Parent:IsA("BasePart") then return Parent.Position end
        if Parent and Parent:IsA("Attachment") then return Parent.WorldPosition end
        return Fallback
    end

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
            if Prompt and Prompt.Enabled and not ChestState.Opened[Container] and ChestFilter[ChestCategory(Container)] then
                local Position = PromptPosition(Prompt, GetObjectPosition(Container))
                if Position then
                    local Distance = (Position - Root.Position).Magnitude
                    if not BestDistance or Distance < BestDistance then
                        Best, BestPrompt, BestDistance = Container, Prompt, Distance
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

    Actions.SetAutoChest = SetAutoChest
    Choices.Chest = function() return Labels("chest.", CHEST_TYPES) end
    Defaults.ChestTypes = function() return { T("chest.Chest"), T("chest.Fridge") } end
    Actions.SetChestTypes = function(List)
        ChestFilter = LabelsToSet("chest.", CHEST_TYPES, List)
    end
    Actions.OpenSafe = function()
        pcall(OpenSafe)
    end
end)

Module("misc", function()
    local Cutscene = { Connection = nil, Busy = false }
    local CutsceneBackup = { Connections = {} }
    local CutsceneHook = { Installed = false, Original = nil }
    local CutsceneNames = {}
    local CUTSCENE_SUFFIX = "_MHoff"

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

    local function SetSkipCutscene(Enabled)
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

    OnUnload(function() SetSkipCutscene(false) end)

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

    local NameCodeCache = {}
    local function NameLooksLikeCode(Name)
        local Cached = NameCodeCache[Name]
        if Cached ~= nil then return Cached end
        local Lower = string.lower(Name)
        local Result = false
        for _, Word in ipairs(CODE_WORDS) do
            if string.find(Lower, Word, 1, true) then
                Result = true
                break
            end
        end
        NameCodeCache[Name] = Result
        return Result
    end

    local function ScanByName(Results, Seen)
        local Roots = {}
        for _, Descendant in ipairs(workspace:GetDescendants()) do
            if NameLooksLikeCode(Descendant.Name)
                and (Descendant:IsA("Model") or Descendant:IsA("BasePart") or Descendant:IsA("Folder")) then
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

    local function ForceCutsceneOff()
        SetSkipCutscene(false)
        if Controls.Cutscene then
            pcall(function() Controls.Cutscene:Set(false) end)
        end
    end
    State.CutsceneOff = ForceCutsceneOff
    Actions.SetSkipCutscene = function(Enabled)
        if Enabled and State.AcornFarm then
            ForceCutsceneOff()
            return
        end
        SetSkipCutscene(Enabled)
    end
    Actions.ShowBankCode = ShowBankCode
    Actions.ShowAllCodes = function()
        task.spawn(pcall, ShowAllCodes)
    end
end)

Module("obstacles", function()
    -- FogWall và FogBeam chỉ nằm trong workspace.World; hai loại còn lại có thể nằm ngoài
    local OTHER_NAMES = { BlockPlayersParts = true, MonsterPathfindingBlocks = true }
    local OBSTACLE_NAMES = { BlockPlayersParts = true, MonsterPathfindingBlocks = true, FogWall = true, FogBeam = true }
    local Removed = {}
    local Watcher

    local function CountParts(Root)
        local Total = Root:IsA("BasePart") and 1 or 0
        for _, Child in ipairs(Root:GetDescendants()) do
            if Child:IsA("BasePart") then Total += 1 end
        end
        return Total
    end

    local function Remove(Object)
        if Removed[Object] or not Object:IsDescendantOf(workspace) then return 0 end
        local Parts = math.max(CountParts(Object), 1)
        local Parent = Object.Parent
        if pcall(function() Object.Parent = nil end) then
            Removed[Object] = { Parent = Parent, Parts = Parts }
            return Parts
        end
        return 0
    end

    local function RemoveAll()
        local Targets = {}
        local World = workspace:FindFirstChild("World")
        if World then
            for _, Object in ipairs(World:GetDescendants()) do
                if OBSTACLE_NAMES[Object.Name] then table.insert(Targets, Object) end
            end
            for _, Child in ipairs(workspace:GetChildren()) do
                if Child ~= World then
                    if OTHER_NAMES[Child.Name] then table.insert(Targets, Child) end
                    for _, Object in ipairs(Child:GetDescendants()) do
                        if OTHER_NAMES[Object.Name] then table.insert(Targets, Object) end
                    end
                end
            end
        else
            for _, Object in ipairs(workspace:GetDescendants()) do
                if OBSTACLE_NAMES[Object.Name] then table.insert(Targets, Object) end
            end
        end
        local Count = 0
        for _, Object in ipairs(Targets) do Count += Remove(Object) end
        return Count
    end

    local function RestoreAll()
        local Count = 0
        for Object, Info in pairs(Removed) do
            local Parent = Info.Parent
            if Parent and (Parent == workspace or Parent:IsDescendantOf(workspace) or Removed[Parent]) then
                if pcall(function() Object.Parent = Parent end) then Count += Info.Parts end
            end
            Removed[Object] = nil
        end
        return Count
    end

    local function Unwatch()
        if Watcher then
            Watcher:Disconnect()
            Watcher = nil
        end
    end

    local function SetObstacles(Enabled)
        Unwatch()
        if Enabled then
            local Count = RemoveAll()
            Watcher = workspace.DescendantAdded:Connect(function(Object)
                if OBSTACLE_NAMES[Object.Name] then task.defer(Remove, Object) end
            end)
            if Count > 0 then
                HubNotify("success", T("clear.title"), T("clear.done", Count), 6)
            else
                HubNotify("warning", T("clear.title"), T("clear.none"), 6)
            end
            return
        end
        local Count = RestoreAll()
        if Count > 0 then
            HubNotify("success", T("clear.title"), T("clear.restored", Count), 6)
        end
    end

    OnUnload(function()
        Unwatch()
        RestoreAll()
    end)

    Actions.SetObstacles = SetObstacles
end)

Module("fake", function()
    local SUFFIXES = { "", "K", "M", "B", "T" }

    local function WithCommas(Value)
        local Digits = string.format("%d", Value)
        local Spaced = string.gsub(string.reverse(Digits), "(%d%d%d)", "%1,")
        local Result = string.reverse(Spaced)
        return (string.gsub(Result, "^,", ""))
    end

    local function Abbreviate(Value)
        local Index, Scaled = 1, Value
        while Scaled >= 1000 and Index < #SUFFIXES do
            Scaled = Scaled / 1000
            Index += 1
        end
        local Formatted = string.format("%.1f", Scaled)
        Formatted = string.gsub(Formatted, "%.0$", "")
        return Formatted .. SUFFIXES[Index]
    end

    local function Render(Original, Value)
        local Start, Stop = string.find(Original, "%d[%d,%.]*")
        if not Start then return nil end
        local Digits = string.sub(Original, Start, Stop)
        local Number
        if string.find(string.sub(Original, Stop + 1, Stop + 1), "^[KkMmBbTt]$") then
            Stop += 1
            Number = Abbreviate(Value)
        elseif string.find(Digits, ",", 1, true) then
            Number = WithCommas(Value)
        else
            Number = string.format("%d", Value)
        end
        return string.sub(Original, 1, Start - 1) .. Number .. string.sub(Original, Stop + 1)
    end

    local function NewSpoof(Name, FindLabel, InitialValue)
        local Spoof = {
            Enabled = false,
            Value = InitialValue,
            Label = nil,
            Real = nil,
            Written = nil,
            Connection = nil,
            Warned = false,
        }

        local function Push()
            local Label = Spoof.Label
            if not (Spoof.Enabled and Label and Label.Parent) then return end
            local Rendered = Render(Spoof.Real or Label.Text, Spoof.Value)
            if not Rendered then
                if not Spoof.Warned then
                    Spoof.Warned = true
                    HubNotify("warning", T("fake.title"), T("fake.nodigit"), 6)
                end
                return
            end
            if Rendered ~= Label.Text then
                Spoof.Written = Rendered
                Label.Text = Rendered
            end
        end

        local function OnText()
            local Label = Spoof.Label
            if not Label or Label.Text == Spoof.Written then return end
            Spoof.Real = Label.Text
            Push()
        end

        local function Unbind()
            if Spoof.Connection then
                Spoof.Connection:Disconnect()
                Spoof.Connection = nil
            end
            local Label = Spoof.Label
            if Label and Label.Parent and Spoof.Real and Label.Text == Spoof.Written then
                Label.Text = Spoof.Real
            end
            Spoof.Label, Spoof.Real, Spoof.Written = nil, nil, nil
        end

        local function Bind(Label)
            Unbind()
            Spoof.Label = Label
            Spoof.Real = Label.Text
            Spoof.Connection = Label:GetPropertyChangedSignal("Text"):Connect(OnText)
            Push()
        end

        local function Scan()
            local Label = Spoof.Label
            if Label and Label.Parent then return end
            local Found = FindLabel()
            if Found then
                Spoof.Warned = false
                Bind(Found)
            elseif not Spoof.Warned then
                Spoof.Warned = true
                HubNotify("warning", T("fake.title"), T("fake.nolabel"), 6)
            end
        end

        function Spoof.SetEnabled(Enabled)
            Spoof.Enabled = Enabled
            if Enabled then
                Spoof.Warned = false
                SetLoop(Name, true, 1, Scan)
                task.spawn(Scan)
            else
                SetLoop(Name, false)
                Unbind()
            end
        end

        function Spoof.SetValue(Value)
            Spoof.Value = Value
            Push()
        end

        OnUnload(function() Spoof.SetEnabled(false) end)
        return Spoof
    end

    local function FindMoneyLabel()
        local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local Gui = PlayerGui and PlayerGui:FindFirstChild("Money", true)
        if not Gui then return nil end
        local Direct = Gui:FindFirstChild("TextLabel")
        if Direct and Direct:IsA("TextLabel") then return Direct end
        local Container = Gui:FindFirstChild("Frame")
        for _, Object in ipairs(Gui:GetDescendants()) do
            if Object:IsA("TextLabel") and not (Container and Object:IsDescendantOf(Container)) then
                return Object
            end
        end
        return nil
    end

    local Money = NewSpoof("fake_money", FindMoneyLabel, 1000000)

    Actions.SetFakeMoney = Money.SetEnabled
    Actions.SetFakeMoneyAmount = function(Value)
        Money.SetValue(math.floor(math.clamp(Value, 0, 1000000)) * 1000)
    end
end)

Module("visuals", function()
    local Lighting = game:GetService("Lighting")
    local Features = {
        fog = { Entries = {} },
        night = { Entries = {} },
    }

    local function Hold(Name, Object, Prop, Value)
        local Feature = Features[Name]
        for _, Entry in ipairs(Feature.Entries) do
            if Entry.Object == Object and Entry.Prop == Prop then return end
        end
        local Ok, Original = pcall(function() return Object[Prop] end)
        if not Ok then return end
        local Entry = { Object = Object, Prop = Prop, Original = Original, Value = Value }
        Entry.Connection = Object:GetPropertyChangedSignal(Prop):Connect(function()
            local Current = Object[Prop]
            if Current ~= Entry.Value then
                Entry.Original = Current
                pcall(function() Object[Prop] = Entry.Value end)
            end
        end)
        table.insert(Feature.Entries, Entry)
        pcall(function() Object[Prop] = Value end)
    end

    local function Release(Name)
        local Feature = Features[Name]
        if Feature.Watch then
            Feature.Watch:Disconnect()
            Feature.Watch = nil
        end
        for _, Entry in ipairs(Feature.Entries) do
            Entry.Connection:Disconnect()
            pcall(function() Entry.Object[Entry.Prop] = Entry.Original end)
        end
        Feature.Entries = {}
    end

    local function HoldAtmosphere(Object)
        if not Object:IsA("Atmosphere") then return end
        Hold("fog", Object, "Density", 0)
        Hold("fog", Object, "Haze", 0)
    end

    local function SetFog(Enabled)
        Release("fog")
        if not Enabled then return end
        Hold("fog", Lighting, "FogEnd", 1000000)
        for _, Child in ipairs(Lighting:GetChildren()) do HoldAtmosphere(Child) end
        Features.fog.Watch = Lighting.ChildAdded:Connect(HoldAtmosphere)
    end

    local function SetNight(Enabled)
        Release("night")
        if not Enabled then return end
        local Bright = Color3.fromRGB(170, 170, 170)
        Hold("night", Lighting, "Ambient", Bright)
        Hold("night", Lighting, "OutdoorAmbient", Bright)
        Hold("night", Lighting, "Brightness", math.max(Lighting.Brightness, 2))
        Hold("night", Lighting, "ExposureCompensation", math.max(Lighting.ExposureCompensation, 0.5))
    end

    OnUnload(function()
        Release("fog")
        Release("night")
    end)

    Actions.SetFog = SetFog
    Actions.SetNight = SetNight
end)

Module("teleport", function()
    local TeleportMap = {}
    local RefreshQueued = false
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
        if Controls.Teleport then Controls.Teleport:Refresh(Names, true) end
    end

    local function QueueRefresh()
        if RefreshQueued then return end
        RefreshQueued = true
        task.delay(0.3, function()
            RefreshQueued = false
            if Gen == Generation then RefreshTeleportList() end
        end)
    end

    local function TeleportToSelected()
        local Choice = Controls.Teleport and Controls.Teleport:Get()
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

    Actions.TeleportNames = function()
        local Names, Map = BuildTeleportList()
        TeleportMap = Map
        if #Names == 0 then Names = { T("tp.empty") } end
        return Names
    end
    Actions.TeleportToSelected = TeleportToSelected

    local Folder = workspace:FindFirstChild("TeleportPoints")
    if Folder then
        Track(Folder.ChildAdded:Connect(QueueRefresh))
        Track(Folder.ChildRemoved:Connect(QueueRefresh))
    end
end)

Module("lang", function()
    Actions.LanguageNames = function()
        local Names = {}
        for Index, Code in ipairs(LANGS) do Names[Index] = LANG_NAMES[Code] or Code end
        return Names
    end
    Actions.CurrentLanguage = function() return LANG_NAMES[Lang] or Lang end
    Actions.ChooseLanguage = function(Choice)
        for _, Code in ipairs(LANGS) do
            if (LANG_NAMES[Code] or Code) == Choice then
                if Code ~= Lang then ApplyLanguage(Code) end
                return
            end
        end
    end
end)

local function Instrument(Container)
    local Layout = {
        AddSwitch = { 3, 4 },
        AddSlider = { 5, 7 },
        AddDropdown = { 3, 4 },
        AddMultiDropdown = { 3, 4 },
    }
    for Method, Index in pairs(Layout) do
        local Original = Container[Method]
        local CallbackIndex, FlagIndex = Index[1], Index[2]
        if type(Original) == "function" then
            pcall(function()
                Container[Method] = function(Self, ...)
                    local Args = table.pack(...)
                    if Args[FlagIndex] ~= nil then
                        local Callback = Args[CallbackIndex]
                        Args[CallbackIndex] = function(...)
                            local Result
                            if type(Callback) == "function" then Result = Callback(...) end
                            Vault.MarkDirty()
                            return Result
                        end
                    end
                    return Original(Self, table.unpack(Args, 1, Args.n))
                end
            end)
        end
    end
end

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
    pcall(Vault.FlushNow)
    Vault.Stopped = true
    if LangConnection then pcall(function() LangConnection:Disconnect() end) end
    Teardown()
    if Window then pcall(function() Window:Destroy() end) end
    for _, Gui in ipairs(MenuGuis) do pcall(function() Gui:Destroy() end) end
    table.clear(MenuGuis)
end

do
    local Ok, Connection = pcall(function()
        if type(Library.OnLanguageChanged) == "function" then
            return Library:OnLanguageChanged(OnLanguageChanged)
        end
    end)
    if Ok then LangConnection = Connection end
end

for _, Mod in ipairs(ModuleList) do
    local Ok, Err = xpcall(Mod.Fn, debug.traceback)
    if not Ok then
        warn("[Monster Hub] module " .. Mod.Name .. ": " .. tostring(Err))
        HubNotify("error", Mod.Name, T("sys.module_error"), 8)
    end
end

-- Giao diện (ui.luau) nhận Hub này để tạo cửa sổ và các nút
local Hub = {
    Library = Library, T = T, State = State,
    Actions = Actions, Choices = Choices, Defaults = Defaults, Controls = Controls,
    Instrument = Instrument,
}

function Hub.Prepare()
    return SnapshotGuis()
end

function Hub.Finish(NewWindow, Before)
    Window = NewWindow
    CollectMenuGuis(Before)
    TranslateMenus()

    Vault.Window = Window
    Vault.Emit = function(Type, Key)
        HubNotify(Type, T("vault.title"), T(Key), 8)
    end
    if not Vault.Available then Vault.Emit("warning", "vault.no_fs") end
    Vault.Apply()
    task.delay(2, function()
        Vault.Armed = true
    end)
end

local BuildUI = Fetch("ui.luau")
if type(BuildUI) == "function" then
    local Ok, Err = xpcall(BuildUI, debug.traceback, Hub)
    if not Ok then warn("[Monster Hub] ui.luau: " .. tostring(Err)) end
else
    warn("[Monster Hub] không có giao diện (ui.luau)")
end

return Hub
