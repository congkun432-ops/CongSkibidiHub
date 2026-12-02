-- Giao diện Monster Hub: CHỈ chứa cửa sổ, tab, section và các nút.
-- Muốn đổi vị trí nút: di chuyển nguyên dòng của nút đó (thứ tự dòng = thứ tự hiển thị).
-- Muốn đổi chuyển nút sang section khác: đổi tên biến section ở đầu dòng.
-- Logic của từng nút nằm ở mainbake.luau, được gọi qua A.<TênHàm>.
return function(Hub)
    local T, State = Hub.T, Hub.State
    local A, Choices, Defaults, Controls = Hub.Actions, Hub.Choices, Hub.Defaults, Hub.Controls

    local Before = Hub.Prepare()
    local Window = Hub.Library:CreateWindow({
        HubName = "Monster Hub",
        AuthorName = "Courier cat",
        ToggleKey = Enum.KeyCode.RightShift,
    })

    local function NewTab(Key)
        local Tab = Window:CreateTab(T(Key))
        Hub.Instrument(Tab)
        return Tab
    end

    local function NewSection(Tab, Key, Open)
        local Section = Tab:AddSection(T(Key), Open)
        Hub.Instrument(Section)
        return Section
    end

    -- Thứ tự tab = thứ tự dòng NewTab bên dưới
    local PlayerTab = NewTab("tab.player")
    local FarmTab = NewTab("tab.farm")
    -- Tab ESP chỉ có khi file esp.luau tải được
    local EspTab = A.SetEspPlayer and NewTab("tab.esp") or nil
    local TeleTab = NewTab("tab.teleport")
    local MiscTab = NewTab("tab.misc")
    local LangTab = NewTab("tab.lang")

    ------------------------------------------------------------------
    -- TAB: PLAYER
    ------------------------------------------------------------------
    local Move = NewSection(PlayerTab, "player.section.move", true)
    Move:AddSwitch(T("player.speed"), false, A.SetSpeedBoost, "speed")
    Move:AddSlider(T("player.speed_value"), 1, 200, State.SpeedValue, A.SetSpeedValue, 0, "speed_value")
    Move:AddSwitch(T("player.fly"), false, A.SetFly, "fly")
    Move:AddSlider(T("player.fly_speed"), 10, 300, State.FlySpeed, A.SetFlySpeed, 0, "fly_speed")
    Move:AddSwitch(T("player.noclip"), false, A.SetNoclip, "noclip")
    Move:AddSwitch(T("player.infjump"), false, A.SetInfiniteJump, "infinite_jump")

    local Camera = NewSection(PlayerTab, "player.section.camera", true)
    Camera:AddSwitch(T("player.third"), false, A.SetThirdPerson, "third_person")
    Camera:AddSlider(T("player.zoom"), 20, 500, State.MaxZoom, A.SetMaxZoom, 0, "max_zoom")

    local System = NewSection(PlayerTab, "player.section.system", true)
    System:AddSwitch(T("player.instant"), false, A.SetInstantInteract, "instant_interact")
    System:AddSwitch(T("vault.auto"), true, A.SetAutoSave, "auto_save")
    System:AddButton(T("vault.save"), T("vault.save_btn"), A.SaveSettings)
    System:AddSwitch(T("afk.enable"), true, A.SetAntiAfk, "anti_afk")

    ------------------------------------------------------------------
    -- TAB: FARM
    ------------------------------------------------------------------
    local Aura = NewSection(FarmTab, "combat.aura_section", true)
    Aura:AddSwitch(T("combat.aura"), false, A.SetKillAura, "aura_enabled")
    Aura:AddSwitch(T("combat.gun_aura"), false, A.SetGunAura, "gun_aura")
    Aura:AddSlider(T("combat.aura_speed"), 0, 0.01, State.AuraDelay, A.SetAuraDelay, 3, "aura_speed")
    Aura:AddSlider(T("combat.range"), 1, 1000, State.AuraRange, A.SetAuraRange, 0, "aura_range")

    local Rapid = NewSection(FarmTab, "combat.rapid_section", true)
    Rapid:AddSwitch(T("combat.rapid_gun"), false, A.SetRapidGun, "rapid_gun")
    Rapid:AddSlider(T("combat.fire_rate"), 0, 0.3, State.RapidGunDelay, A.SetRapidGunDelay, 2, "rapid_gun_delay")
    Rapid:AddSwitch(T("combat.reload"), false, A.SetInstantReload, "instant_reload")
    Rapid:AddSwitch(T("combat.rapid_melee"), false, A.SetRapidMelee, "rapid_melee")
    Rapid:AddSlider(T("combat.melee_speed"), 0, 0.3, State.RapidMeleeDelay, A.SetRapidMeleeDelay, 2, "rapid_melee_delay")

    local Pickup = NewSection(FarmTab, "farm.pickup", false)
    Pickup:AddSwitch(T("collect.enable"), false, A.SetCollectEnabled, "collect_enabled")
    Pickup:AddMultiDropdown(T("collect.types"), Choices.Collect(), A.SetCollectTypes, "collect_types", {})
    Pickup:AddSlider(T("collect.range"), 1, 2000, State.CollectRange, A.SetCollectRange, 0, "collect_range")
    Pickup:AddSwitch(T("bring.enable"), false, A.SetBringEnabled, "bring_enabled")
    Pickup:AddDropdown(T("bring.type"), Choices.Bring(), A.SetBringMode, "bring_mode")
    Pickup:AddSlider(T("bring.delay"), 0, 0.2, Defaults.BringDelay, A.SetBringDelay, 2, "bring_delay")

    local Grind = NewSection(FarmTab, "grind.section", false)
    Grind:AddSwitch(T("grind.enable"), false, A.SetGrind, "grind_enabled")
    Grind:AddMultiDropdown(T("grind.types"), Choices.Grind(), A.SetGrindTypes, "grind_types", {})
    Grind:AddSlider(T("grind.speed"), 0.05, 2, Defaults.GrindDelay, A.SetGrindDelay, 2, "grind_delay")

    local Chest = NewSection(FarmTab, "chest.section", false)
    Chest:AddSwitch(T("chest.auto"), false, A.SetAutoChest, "auto_chest")
    Chest:AddMultiDropdown(T("chest.types"), Choices.Chest(), A.SetChestTypes, "chest_types", Defaults.ChestTypes())
    Chest:AddButton(T("chest.safe"), T("chest.safe_btn"), A.OpenSafe)

    local Auto = NewSection(FarmTab, "farm.auto", true)
    -- Sự kiện hạt dẻ: chỉ có nút khi file hat_de còn tồn tại trên GitHub
    if A.SetAcorn then
        Auto:AddSwitch(T("acorn.farm"), false, A.SetAcorn, "auto_acorn")
    end
    Auto:AddSwitch(T("skip.day"), false, A.SetSkipDay, "auto_skip_day")
    if A.SetRescue then
        Auto:AddSwitch(T("rescue.auto"), false, A.SetRescue, "auto_rescue")
    end

    ------------------------------------------------------------------
    -- TAB: ESP (Highlight)
    ------------------------------------------------------------------
    if EspTab then
        EspTab:AddSwitch(T("esp.player"), false, A.SetEspPlayer, "esp_player")
        EspTab:AddSwitch(T("esp.zombie"), false, A.SetEspZombie, "esp_zombie")
        EspTab:AddSwitch(T("esp.item"), false, A.SetEspItem, "esp_item")
        EspTab:AddSwitch(T("esp.body"), false, A.SetEspBody, "esp_body")
        EspTab:AddSwitch(T("esp.chest"), false, A.SetEspChest, "esp_chest")

        local EspSettings = NewSection(EspTab, "esp.settings", false)
        EspSettings:AddSlider(T("esp.range"), 50, 3000, 1000, A.SetEspRange, 0, "esp_range")
    end

    ------------------------------------------------------------------
    -- TAB: TELEPORT
    ------------------------------------------------------------------
    Controls.Teleport = TeleTab:AddDropdown(T("tp.location"), A.TeleportNames(), function() end, "teleport_point")
    TeleTab:AddButton(T("tp.button"), T("tp.go"), A.TeleportToSelected)

    ------------------------------------------------------------------
    -- TAB: MISC
    ------------------------------------------------------------------
    local Money = NewSection(MiscTab, "fake.money.section", true)
    Money:AddSwitch(T("fake.money.enable"), false, A.SetFakeMoney, "fake_money_enabled")
    Money:AddSlider(T("fake.money.amount"), 0, 1000000, 1000, A.SetFakeMoneyAmount, 0, "fake_money_amount")

    local Tools = NewSection(MiscTab, "misc.tools", true)
    Controls.Cutscene = Tools:AddSwitch(T("misc.cutscene"), false, A.SetSkipCutscene, "skip_cutscene")
    Tools:AddButton(T("misc.safe_code"), T("misc.code_btn"), A.ShowBankCode)
    Tools:AddButton(T("misc.all_codes"), T("misc.scan"), A.ShowAllCodes)
    Tools:AddSwitch(T("clear.title"), false, A.SetObstacles, "remove_obstacles")

    local Visual = NewSection(MiscTab, "visual.section", true)
    Visual:AddSwitch(T("visual.nofog"), false, A.SetFog, "no_fog")
    Visual:AddSwitch(T("visual.night"), false, A.SetNight, "night_vision")

    ------------------------------------------------------------------
    -- TAB: LANGUAGE
    ------------------------------------------------------------------
    local LanguageDropdown = LangTab:AddDropdown("Ngôn ngữ / Language / Idioma", A.LanguageNames(), A.ChooseLanguage)
    pcall(function() LanguageDropdown:Set(A.CurrentLanguage()) end)

    ------------------------------------------------------------------
    -- Hoàn tất: dịch menu, nạp config đã lưu
    ------------------------------------------------------------------
    Hub.Finish(Window, Before)
end
