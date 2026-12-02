--[[ esp.luau : ESP chỉ dùng Highlight (không còn chữ tên / khoảng cách).
     mainbake.luau tải file này qua LoadExtension("esp.luau").
     File này chỉ lo logic và đăng ký Actions.SetEsp...; các nút nằm trong ui.luau. ]]

return function(Ctx)
    local SetLoop, OnUnload, GetCharacter = Ctx.SetLoop, Ctx.OnUnload, Ctx.GetCharacter
    local Actions, Text, LocalPlayer = Ctx.Actions, Ctx.Text, Ctx.LocalPlayer
    local Players = game:GetService("Players")

    -- chuỗi dịch dự phòng nếu lang.luau chưa có
    local FALLBACK_TEXT = {
        ["tab.esp"] = { "ESP", "ESP", "ESP" },
        ["esp.player"] = { "ESP người chơi", "Player ESP", "ESP de jogadores" },
        ["esp.zombie"] = { "ESP quái", "Monster ESP", "ESP de monstros" },
        ["esp.item"] = { "ESP vật phẩm", "Item ESP", "ESP de itens" },
        ["esp.body"] = { "ESP xác", "Body ESP", "ESP de corpos" },
        ["esp.chest"] = { "ESP rương", "Chest ESP", "ESP de baús" },
        ["esp.settings"] = { "Cài đặt ESP", "ESP settings", "Configurações do ESP" },
        ["esp.range"] = { "Tầm nhìn ESP (studs)", "ESP range (studs)", "Alcance do ESP (studs)" },
    }
    for Key, Entry in pairs(FALLBACK_TEXT) do
        if Text[Key] == nil then Text[Key] = Entry end
    end

    local ESP = {
        Player = false, Zombie = false, Item = false, Body = false, Chest = false,
        MaxDistance = 1000,
    }

    local ESP_INTERVAL = 0.25
    -- Roblox chỉ vẽ tối đa ~31 Highlight cùng lúc, nên chỉ highlight những mục gần nhất
    local MAX_HIGHLIGHTS = 30

    local ESPColors = {
        Player = Color3.fromRGB(80, 170, 255),
        Zombie = Color3.fromRGB(255, 50, 50),
        Item = Color3.fromRGB(50, 255, 50),
        Body = Color3.fromRGB(255, 165, 0),
        Chest = Color3.fromRGB(255, 215, 0),
    }

    local Holder
    do
        local Ok, Result = pcall(function()
            local Folder = Instance.new("Folder")
            Folder.Name = "MonsterHubESP"
            Folder.Parent = (gethui and gethui()) or game:GetService("CoreGui")
            return Folder
        end)
        if Ok then
            Holder = Result
        else
            Holder = Instance.new("Folder")
            Holder.Name = "MonsterHubESP"
            Holder.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end
    end

    local Entries = {}

    local function DestroyEntry(Object)
        local Entry = Entries[Object]
        if not Entry then return end
        Entries[Object] = nil
        Entry.Highlight:Destroy()
    end

    local function GetESPPart(Object)
        if Object:IsA("BasePart") then return Object end
        return Object:FindFirstChild("HumanoidRootPart")
            or Object.PrimaryPart
            or Object:FindFirstChild("Head")
            or Object:FindFirstChildWhichIsA("BasePart", true)
    end

    local function EnsureEntry(Object, Part, Color)
        local Adornee = Object:IsA("Model") and Object or Part
        local Entry = Entries[Object]
        if Entry and Entry.Adornee == Adornee and Entry.Highlight.Parent then return Entry end
        DestroyEntry(Object)

        local Highlight = Instance.new("Highlight")
        Highlight.Name = "ESPHighlight"
        Highlight.Adornee = Adornee
        Highlight.FillColor = Color
        Highlight.OutlineColor = Color
        Highlight.FillTransparency = 0.5
        Highlight.OutlineTransparency = 0
        Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        Highlight.Parent = Holder

        Entry = { Highlight = Highlight, Adornee = Adornee }
        Entries[Object] = Entry
        return Entry
    end

    local function CollectTargets(Root)
        local Targets = {}

        local function Add(Object, Kind)
            local Part = GetESPPart(Object)
            if not Part then return end
            local Distance = (Part.Position - Root.Position).Magnitude
            if Distance > ESP.MaxDistance then return end
            table.insert(Targets, {
                Object = Object, Part = Part, Color = ESPColors[Kind], Distance = Distance,
            })
        end

        if ESP.Player then
            for _, Other in ipairs(Players:GetPlayers()) do
                local Character = Other ~= LocalPlayer and Other.Character
                local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
                if Character and (not Humanoid or Humanoid.Health > 0) then
                    Add(Character, "Player")
                end
            end
        end

        if ESP.Zombie then
            local Folder = workspace:FindFirstChild("Monsters")
            if Folder then
                for _, Monster in ipairs(Folder:GetChildren()) do
                    if Monster:IsA("Model") then
                        local Humanoid = Monster:FindFirstChildOfClass("Humanoid")
                        if not Humanoid or Humanoid.Health > 0 then
                            Add(Monster, "Zombie")
                        end
                    end
                end
            end
        end

        if ESP.Item or ESP.Body then
            local Folder = workspace:FindFirstChild("Interactables")
            if Folder then
                for _, Object in ipairs(Folder:GetChildren()) do
                    if (Object:IsA("Model") or Object:IsA("BasePart"))
                        and not Object:FindFirstChild("ProductPriceTag") then
                        local IsBody = Object:FindFirstChild("HumanoidRootPart") ~= nil
                        if IsBody and ESP.Body then
                            Add(Object, "Body")
                        elseif not IsBody and ESP.Item then
                            Add(Object, "Item")
                        end
                    end
                end
            end
        end

        if ESP.Chest then
            local Containers = workspace:FindFirstChild("Containers")
            if Containers then
                for _, Container in ipairs(Containers:GetChildren()) do
                    if Container:IsA("Model") or Container:IsA("BasePart") then
                        Add(Container, "Chest")
                    end
                end
            end
        end

        return Targets
    end

    local function ClearAll()
        for Object in pairs(Entries) do DestroyEntry(Object) end
    end

    local function UpdateESP()
        local Anything = ESP.Player or ESP.Zombie or ESP.Item or ESP.Body or ESP.Chest
        local _, _, Root = GetCharacter()
        if not (Anything and Root) then
            ClearAll()
            return
        end

        local Targets = CollectTargets(Root)
        -- chỉ cần sắp xếp khi nhiều hơn số Highlight được phép
        if #Targets > MAX_HIGHLIGHTS then
            table.sort(Targets, function(A, B) return A.Distance < B.Distance end)
        end

        local Seen = {}
        for Index = 1, math.min(#Targets, MAX_HIGHLIGHTS) do
            local Target = Targets[Index]
            Seen[Target.Object] = true
            EnsureEntry(Target.Object, Target.Part, Target.Color)
        end

        for Object in pairs(Entries) do
            if not Seen[Object] then DestroyEntry(Object) end
        end
    end

    local function Refresh()
        local Any = ESP.Player or ESP.Zombie or ESP.Item or ESP.Body or ESP.Chest
        SetLoop("esp", Any, ESP_INTERVAL, UpdateESP)
        if not Any then ClearAll() end
    end

    OnUnload(function()
        SetLoop("esp", false)
        ClearAll()
        if Holder then Holder:Destroy() end
    end)

    local function KindSetter(Key)
        return function(Enabled)
            ESP[Key] = Enabled
            Refresh()
        end
    end

    -- Các nút nằm trong ui.luau (chỉ hiện khi file này tải được)
    Actions.SetEspPlayer = KindSetter("Player")
    Actions.SetEspZombie = KindSetter("Zombie")
    Actions.SetEspItem = KindSetter("Item")
    Actions.SetEspBody = KindSetter("Body")
    Actions.SetEspChest = KindSetter("Chest")
    Actions.SetEspRange = function(Value) ESP.MaxDistance = math.clamp(Value, 50, 3000) end
end
