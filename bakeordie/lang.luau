
local Text = {
    -- Tabs
    ["tab.player"]   = { "Người chơi", "Player", "Jogador" },
    ["tab.farm"]     = { "Cày", "Farm", "Farm" },
    ["tab.esp"]      = { "ESP", "ESP", "ESP" },
    ["tab.items"]    = { "Vật phẩm", "Items", "Itens" },
    ["tab.teleport"] = { "Dịch chuyển", "Teleport", "Teletransporte" },
    ["tab.misc"]     = { "Khác", "Misc", "Diversos" },
    ["tab.settings"] = { "Cài đặt", "Settings", "Configurações" },
    ["tab.extras"]   = { "Linh tinh", "Extras", "Extras" },

    -- Player
    ["player.speed"]       = { "Tăng tốc", "Speed boost", "Aumentar velocidade" },
    ["player.speed_value"] = { "Tốc độ chạy", "Run speed", "Velocidade de corrida" },
    ["player.fly"]         = { "Bay", "Fly", "Voar" },
    ["player.fly_speed"]   = { "Tốc độ bay", "Fly speed", "Velocidade de voo" },
    ["player.noclip"]      = { "Xuyên tường", "Noclip", "Atravessar paredes" },
    ["player.infjump"]     = { "Nhảy vô hạn", "Infinite jump", "Pulo infinito" },
    ["player.instant"]     = { "Tương tác tức thì", "Instant interact", "Interação instantânea" },
    ["player.third"]       = { "Góc nhìn thứ 3", "Third person", "Terceira pessoa" },
    ["player.zoom"]        = { "Zoom xa tối đa", "Max zoom", "Zoom máximo" },

    -- Combat
    ["combat.aura_section"]  = { "Kill Aura", "Kill Aura", "Kill Aura" },
    ["combat.aura"]          = { "Kill Aura", "Kill Aura", "Kill Aura" },
    ["combat.gun_aura"]      = { "Kill Aura Gun", "Kill Aura Gun", "Kill Aura Arma" },
    ["combat.aura_speed"]    = { "Tốc độ đánh", "Attack speed", "Velocidade de ataque" },
    ["combat.range"]         = { "Phạm vi", "Range", "Alcance" },
    ["combat.weapon_slot"]   = { "Ô vũ khí", "Weapon slot", "Slot da arma" },
    ["combat.gun_slot"]      = { "Ô súng", "Gun slot", "Slot da arma de fogo" },
    ["combat.rapid_section"] = { "Không hồi chiêu", "No cooldown", "Sem recarga" },
    ["combat.rapid_gun"]     = { "Súng không hồi chiêu", "No-cooldown gun", "Arma sem recarga" },
    ["combat.fire_rate"]     = { "Tốc độ bắn", "Fire rate", "Cadência de tiro" },
    ["combat.reload"]        = { "Nạp đạn nhanh", "Fast reload", "Recarga rápida" },
    ["combat.rapid_melee"]   = { "Cận chiến không hồi chiêu", "No-cooldown melee", "Corpo a corpo sem recarga" },
    ["combat.melee_speed"]   = { "Tốc độ đánh", "Attack speed", "Velocidade de ataque" },

    -- Collect categories
    ["cat.Ingredient"] = { "Nguyên liệu", "Ingredients", "Ingredientes" },
    ["cat.Item"]       = { "Vật phẩm khác", "Other items", "Outros itens" },
    ["cat.Material"]   = { "Vật liệu", "Materials", "Materiais" },
    ["cat.Corpse"]     = { "Xác Zombie", "Zombie corpses", "Corpos de zumbi" },
    ["cat.Medical"]    = { "Đồ y tế", "Medical", "Itens médicos" },

    -- Collect / Grind
    ["collect.section"] = { "Tự động nhặt", "Auto pickup", "Coleta automática" },
    ["collect.range"]   = { "Phạm vi", "Range", "Alcance" },
    ["collect.enable"]  = { "Bật tự nhặt", "Enable auto pickup", "Ativar coleta automática" },
    ["collect.types"]   = { "Loại nhặt", "Pickup types", "Tipos de coleta" },
    ["grind.section"]   = { "Tự động nghiền", "Auto grind", "Moagem automática" },
    ["grind.enable"]    = { "Bật tự nghiền", "Enable auto grind", "Ativar moagem automática" },
    ["grind.types"]     = { "Loại nghiền", "Grind types", "Tipos de moagem" },
    ["grind.speed"]     = { "Tốc độ nghiền", "Grind speed", "Velocidade de moagem" },

    -- Acorn
    ["acorn.farm"] = { "Farm hạt dẻ", "Farm acorns", "Farm de bolotas" },

    -- Chest
    ["chest.auto"]    = { "Tự mở rương", "Auto open chests", "Abrir baús automaticamente" },
    ["chest.types"]   = { "Loại mở", "Chest types", "Tipos a abrir" },
    ["chest.Chest"]   = { "Rương", "Chests", "Baús" },
    ["chest.Fridge"]  = { "Tủ lạnh", "Fridges", "Geladeiras" },
    ["chest.Cactus"]  = { "Xương rồng", "Cacti", "Cactos" },
    ["chest.safe"]    = { "Mở két sắt", "Open safe", "Abrir cofre" },
    ["chest.safe_btn"] = { "Mở", "Open", "Abrir" },

    -- ESP
    ["esp.player"]   = { "ESP người chơi", "Player ESP", "ESP de jogadores" },
    ["esp.zombie"]   = { "ESP zombie", "Zombie ESP", "ESP de zumbis" },
    ["esp.item"]     = { "ESP vật phẩm", "Item ESP", "ESP de itens" },
    ["esp.body"]     = { "ESP xác", "Body ESP", "ESP de corpos" },
    ["esp.chest"]    = { "ESP rương", "Chest ESP", "ESP de baús" },
    ["esp.settings"] = { "Cài đặt ESP", "ESP settings", "Configurações do ESP" },
    ["esp.names"]    = { "Hiện tên", "Show names", "Mostrar nomes" },
    ["esp.distance"] = { "Hiện khoảng cách", "Show distance", "Mostrar distância" },
    ["esp.highlight"] = { "Viền sáng", "Glow outline", "Contorno brilhante" },
    ["esp.range"]    = { "Tầm tối đa", "Max range", "Alcance máximo" },
    ["esp.tag.Player"] = { "Người chơi: %s", "Player: %s", "Jogador: %s" },
    ["esp.tag.Zombie"] = { "Zombie: %s", "Zombie: %s", "Zumbi: %s" },
    ["esp.tag.Body"]   = { "Xác: %s", "Body: %s", "Corpo: %s" },
    ["esp.tag.Item"]   = { "Vật phẩm: %s", "Item: %s", "Item: %s" },
    ["esp.tag.Chest"]  = { "Rương: %s", "Chest: %s", "Baú: %s" },
    ["esp.studs"]      = { "%d studs", "%d studs", "%d studs" },

    -- Items / Bring
    ["bring.section"] = { "Kéo vật phẩm", "Bring items", "Puxar itens" },
    ["bring.enable"]  = { "Bật kéo", "Enable bring", "Ativar puxar" },
    ["bring.type"]    = { "Loại", "Type", "Tipo" },
    ["bring.delay"]   = { "Độ trễ", "Delay", "Atraso" },
    ["bring.All"]     = { "Tất cả", "All", "Todos" },
    ["bring.Item"]    = { "Vật phẩm", "Items", "Itens" },
    ["bring.Body"]    = { "Xác", "Bodies", "Corpos" },

    -- Teleport
    ["tp.location"] = { "Địa điểm", "Location", "Local" },
    ["tp.button"]   = { "Dịch chuyển", "Teleport", "Teletransportar" },
    ["tp.go"]       = { "Đi", "Go", "Ir" },
    ["tp.empty"]    = { "(chưa có điểm dịch chuyển)", "(no teleport points)", "(sem pontos de teletransporte)" },

    -- Misc
    ["misc.cutscene"]  = { "Bỏ qua cảnh phim", "Skip cutscenes", "Pular cenas" },
    ["misc.safe_code"] = { "Mã két", "Safe code", "Código do cofre" },
    ["misc.code_btn"]  = { "Code", "Code", "Código" },
    ["misc.all_codes"] = { "Tất cả code", "All codes", "Todos os códigos" },
    ["misc.scan"]      = { "Quét", "Scan", "Escanear" },
    ["code.title"]     = { "Code", "Code", "Código" },
    ["code.no_clipboard"] = { "Không thấy BankClipboard.", "BankClipboard not found.", "BankClipboard não encontrado." },
    ["code.empty_clipboard"] = { "Không có mã trong BankClipboard.", "No code in BankClipboard.", "Nenhum código no BankClipboard." },
    ["code.none"]      = { "Không tìm thấy code nào trong map.", "No codes found on the map.", "Nenhum código encontrado no mapa." },
    ["code.Safe"]      = { "Mã két", "Safe code", "Código do cofre" },
    ["code.Raygun"]    = { "Mã Raygun", "Raygun code", "Código da Raygun" },
    ["code.Keypad"]    = { "Mã Keypad", "Keypad code", "Código do Keypad" },
    ["code.Sewer"]     = { "Mã cống", "Sewer code", "Código do esgoto" },
    ["code.Gate"]      = { "Mã cổng cơ sở", "Facility gate code", "Código do portão da instalação" },
    ["code.Notes"]     = { "Bảng ghi chú", "Notes board", "Quadro de notas" },
    ["code.Display"]   = { "Màn hình", "Screen", "Tela" },
    ["code.KeyItems"]  = { "Vật phẩm chính", "Key items", "Itens-chave" },

    -- Extras
    ["spin.section"]  = { "Quay người", "Spin", "Girar" },
    ["spin.enable"]   = { "Bật quay người", "Enable spin", "Ativar giro" },
    ["spin.speed"]    = { "Tốc độ quay (độ/giây)", "Spin speed (deg/s)", "Velocidade de giro (graus/s)" },
    ["giant.section"] = { "Nhân vật to (chỉ mình thấy)", "Giant character (only you see it)", "Personagem gigante (só você vê)" },
    ["giant.enable"]  = { "Bật nhân vật to", "Enable giant", "Ativar gigante" },
    ["giant.size"]    = { "Kích thước", "Size", "Tamanho" },
    ["orbit.section"] = { "Lãnh địa vật phẩm", "Item territory", "Território de itens" },
    ["orbit.enable"]  = { "Bật lãnh địa", "Enable territory", "Ativar território" },
    ["orbit.types"]   = { "Loại vật phẩm", "Item types", "Tipos de item" },
    ["orbit.count"]   = { "Số lượng", "Amount", "Quantidade" },
    ["orbit.radius"]  = { "Bán kính", "Radius", "Raio" },
    ["orbit.speed"]   = { "Tốc độ xoay", "Orbit speed", "Velocidade de órbita" },
    ["orbit.height"]  = { "Độ cao", "Height", "Altura" },
    ["orbit.reach"]   = { "Tầm hút", "Pull reach", "Alcance de atração" },

    -- Settings / Language
    ["lang.notify"]   = { "Ngôn ngữ", "Language", "Idioma" },
    ["lang.changed"]  = { "Đã chuyển sang %s.", "Switched to %s.", "Alterado para %s." },

    -- System
    ["sys.module_error"] = { "Lỗi khi chạy, xem console.", "Runtime error, see console.", "Erro ao executar, veja o console." },
}

return {
    Langs = { "vi", "en", "pt" },
    Names = { vi = "Tiếng Việt", en = "English", pt = "Português" },
    Text = Text,
}
