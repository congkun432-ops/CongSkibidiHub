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

local Crypto = {}

do
    local band, bor, bxor, bnot = bit32.band, bit32.bor, bit32.bxor, bit32.bnot
    local rshift, lshift = bit32.rshift, bit32.lshift
    local lrotate, rrotate = bit32.lrotate, bit32.rrotate
    local MOD = 4294967296
    local sbyte, schar, ssub, srep = string.byte, string.char, string.sub, string.rep
    local concat, floor = table.concat, math.floor

    local K = {
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
        0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
        0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
        0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
        0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
        0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    }
    local INIT = {
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    }

    local Schedule = {}

    local function Compress(H, W)
        for i = 1, 16 do Schedule[i] = W[i] end
        for i = 17, 64 do
            local a = Schedule[i - 15]
            local b = Schedule[i - 2]
            local s0 = bxor(rrotate(a, 7), rrotate(a, 18), rshift(a, 3))
            local s1 = bxor(rrotate(b, 17), rrotate(b, 19), rshift(b, 10))
            Schedule[i] = (Schedule[i - 16] + s0 + Schedule[i - 7] + s1) % MOD
        end
        local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
        for i = 1, 64 do
            local S1 = bxor(rrotate(e, 6), rrotate(e, 11), rrotate(e, 25))
            local ch = bxor(band(e, f), band(bnot(e), g))
            local t1 = (h + S1 + ch + K[i] + Schedule[i]) % MOD
            local S0 = bxor(rrotate(a, 2), rrotate(a, 13), rrotate(a, 22))
            local maj = bxor(band(a, b), band(a, c), band(b, c))
            local t2 = (S0 + maj) % MOD
            h = g
            g = f
            f = e
            e = (d + t1) % MOD
            d = c
            c = b
            b = a
            a = (t1 + t2) % MOD
        end
        H[1] = (H[1] + a) % MOD
        H[2] = (H[2] + b) % MOD
        H[3] = (H[3] + c) % MOD
        H[4] = (H[4] + d) % MOD
        H[5] = (H[5] + e) % MOD
        H[6] = (H[6] + f) % MOD
        H[7] = (H[7] + g) % MOD
        H[8] = (H[8] + h) % MOD
    end

    local function BlockWords(Str, Offset)
        local W = {}
        for i = 0, 15 do
            local p = Offset + i * 4
            local b1, b2, b3, b4 = sbyte(Str, p, p + 3)
            W[i + 1] = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
        end
        return W
    end

    local function WordsToBytes(H)
        local Out = {}
        for i = 1, 8 do
            local v = H[i]
            Out[i] = schar(floor(v / 16777216) % 256, floor(v / 65536) % 256, floor(v / 256) % 256, v % 256)
        end
        return concat(Out)
    end

    local function CopyState(State)
        return { State[1], State[2], State[3], State[4], State[5], State[6], State[7], State[8] }
    end

    local function Finish(H, Message, PrefixLength)
        local Length = #Message
        local Full = floor(Length / 64) * 64
        for Offset = 1, Full, 64 do
            Compress(H, BlockWords(Message, Offset))
        end
        local Tail = ssub(Message, Full + 1)
        local BitLength = (PrefixLength + Length) * 8
        local High = floor(BitLength / MOD)
        local Low = BitLength % MOD
        local Padding = srep("\0", (55 - #Tail) % 64)
        local Final = Tail .. "\128" .. Padding ..
            schar(floor(High / 16777216) % 256, floor(High / 65536) % 256, floor(High / 256) % 256, High % 256,
                floor(Low / 16777216) % 256, floor(Low / 65536) % 256, floor(Low / 256) % 256, Low % 256)
        for Offset = 1, #Final, 64 do
            Compress(H, BlockWords(Final, Offset))
        end
        return H
    end

    function Crypto.sha256(Message)
        return WordsToBytes(Finish(CopyState(INIT), Message, 0))
    end

    local function PreparePads(Key)
        if #Key > 64 then Key = Crypto.sha256(Key) end
        Key = Key .. srep("\0", 64 - #Key)
        local Inner, Outer = {}, {}
        for i = 1, 64 do
            local b = sbyte(Key, i)
            Inner[i] = schar(bxor(b, 0x36))
            Outer[i] = schar(bxor(b, 0x5c))
        end
        local InnerState = CopyState(INIT)
        Compress(InnerState, BlockWords(concat(Inner), 1))
        local OuterState = CopyState(INIT)
        Compress(OuterState, BlockWords(concat(Outer), 1))
        return InnerState, OuterState
    end

    local function HmacWith(InnerState, OuterState, Message)
        local Inner = WordsToBytes(Finish(CopyState(InnerState), Message, 64))
        return WordsToBytes(Finish(CopyState(OuterState), Inner, 64))
    end

    function Crypto.hmac(Key, Message)
        local InnerState, OuterState = PreparePads(Key)
        return HmacWith(InnerState, OuterState, Message)
    end

    local function BytesToWords(Bytes)
        local W = {}
        for i = 0, 7 do
            local b1, b2, b3, b4 = sbyte(Bytes, i * 4 + 1, i * 4 + 4)
            W[i + 1] = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
        end
        return W
    end

    local function HmacWords(InnerState, OuterState, U, InnerBuffer, OuterBuffer, WBuffer)
        for i = 1, 8 do WBuffer[i] = U[i] end
        WBuffer[9] = 0x80000000
        for i = 10, 15 do WBuffer[i] = 0 end
        WBuffer[16] = 768
        for i = 1, 8 do InnerBuffer[i] = InnerState[i] end
        Compress(InnerBuffer, WBuffer)
        for i = 1, 8 do WBuffer[i] = InnerBuffer[i] end
        for i = 1, 8 do OuterBuffer[i] = OuterState[i] end
        Compress(OuterBuffer, WBuffer)
        return OuterBuffer
    end

    function Crypto.pbkdf2(Password, Salt, Iterations, Length, Yield, YieldEvery)
        local InnerState, OuterState = PreparePads(Password)
        local Blocks = floor((Length + 31) / 32)
        local Out = {}
        local InnerBuffer, OuterBuffer, WBuffer = {}, {}, {}
        YieldEvery = YieldEvery or 400
        for Index = 1, Blocks do
            local Counter = schar(floor(Index / 16777216) % 256, floor(Index / 65536) % 256, floor(Index / 256) % 256, Index % 256)
            local First = BytesToWords(HmacWith(InnerState, OuterState, Salt .. Counter))
            local U = { First[1], First[2], First[3], First[4], First[5], First[6], First[7], First[8] }
            local T = { First[1], First[2], First[3], First[4], First[5], First[6], First[7], First[8] }
            for Round = 2, Iterations do
                local Result = HmacWords(InnerState, OuterState, U, InnerBuffer, OuterBuffer, WBuffer)
                for k = 1, 8 do
                    local v = Result[k]
                    U[k] = v
                    T[k] = bxor(T[k], v)
                end
                if Yield and Round % YieldEvery == 0 then Yield() end
            end
            Out[Index] = WordsToBytes(T)
        end
        return ssub(concat(Out), 1, Length)
    end

    local function LittleEndianWords(Str, Count)
        local W = {}
        for i = 0, Count - 1 do
            local b1, b2, b3, b4 = sbyte(Str, i * 4 + 1, i * 4 + 4)
            W[i + 1] = b1 + b2 * 256 + b3 * 65536 + b4 * 16777216
        end
        return W
    end

    local function QuarterRound(x, a, b, c, d)
        x[a] = (x[a] + x[b]) % MOD
        x[d] = lrotate(bxor(x[d], x[a]), 16)
        x[c] = (x[c] + x[d]) % MOD
        x[b] = lrotate(bxor(x[b], x[c]), 12)
        x[a] = (x[a] + x[b]) % MOD
        x[d] = lrotate(bxor(x[d], x[a]), 8)
        x[c] = (x[c] + x[d]) % MOD
        x[b] = lrotate(bxor(x[b], x[c]), 7)
    end

    local function ChaChaBlock(Base, Out)
        local x = {}
        for i = 1, 16 do x[i] = Base[i] end
        for _ = 1, 10 do
            QuarterRound(x, 1, 5, 9, 13)
            QuarterRound(x, 2, 6, 10, 14)
            QuarterRound(x, 3, 7, 11, 15)
            QuarterRound(x, 4, 8, 12, 16)
            QuarterRound(x, 1, 6, 11, 16)
            QuarterRound(x, 2, 7, 12, 13)
            QuarterRound(x, 3, 8, 9, 14)
            QuarterRound(x, 4, 5, 10, 15)
        end
        for i = 1, 16 do
            local v = (x[i] + Base[i]) % MOD
            local p = (i - 1) * 4
            Out[p + 1] = v % 256
            Out[p + 2] = floor(v / 256) % 256
            Out[p + 3] = floor(v / 65536) % 256
            Out[p + 4] = floor(v / 16777216) % 256
        end
    end

    function Crypto.chacha20(Key, Nonce, Data, Counter)
        assert(#Key == 32 and #Nonce == 12, "chacha20: sai độ dài key/nonce")
        local Base = { 0x61707865, 0x3320646e, 0x79622d32, 0x6b206574 }
        local KeyWords = LittleEndianWords(Key, 8)
        for i = 1, 8 do Base[4 + i] = KeyWords[i] end
        Base[13] = (Counter or 1) % MOD
        local NonceWords = LittleEndianWords(Nonce, 3)
        Base[14], Base[15], Base[16] = NonceWords[1], NonceWords[2], NonceWords[3]

        local Stream = {}
        local Out = {}
        local Length = #Data
        local Position = 1
        while Position <= Length do
            ChaChaBlock(Base, Stream)
            Base[13] = (Base[13] + 1) % MOD
            local Last = math.min(Position + 63, Length)
            local Chunk = { sbyte(Data, Position, Last) }
            for i = 1, #Chunk do
                Chunk[i] = schar(bxor(Chunk[i], Stream[i]))
            end
            Out[#Out + 1] = concat(Chunk)
            Position = Position + 64
        end
        return concat(Out)
    end

    function Crypto.tohex(Str)
        local Out = {}
        for i = 1, #Str do
            Out[i] = string.format("%02x", sbyte(Str, i))
        end
        return concat(Out)
    end

    function Crypto.fromhex(Hex)
        if type(Hex) ~= "string" or #Hex % 2 ~= 0 or string.find(Hex, "[^%x]") then return nil end
        return (string.gsub(Hex, "%x%x", function(Pair) return schar(tonumber(Pair, 16)) end))
    end

    function Crypto.equals(A, B)
        if #A ~= #B then return false end
        local Diff = 0
        for i = 1, #A do
            Diff = bor(Diff, bxor(sbyte(A, i), sbyte(B, i)))
        end
        return Diff == 0
    end

    local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local B64Index = {}
    for i = 1, #B64 do B64Index[sbyte(B64, i)] = i - 1 end

    local function Base64Decode(Str)
        Str = string.gsub(Str, "[%s=]", "")
        local Out = {}
        local Bits, Count = 0, 0
        for i = 1, #Str do
            local v = B64Index[sbyte(Str, i)]
            if v == nil then return nil end
            Bits = Bits * 64 + v
            Count = Count + 6
            if Count >= 8 then
                Count = Count - 8
                local Divisor = 2 ^ Count
                Out[#Out + 1] = schar(floor(Bits / Divisor) % 256)
                Bits = Bits % Divisor
            end
        end
        return concat(Out)
    end

    Crypto.base64decode = Base64Decode

    local function FromExecutor(Count, Env)
        local Sources = {}
        local Lib = Env.crypt
        if type(Lib) == "table" then
            table.insert(Sources, function() return Lib.generatebytes(Count) end)
            table.insert(Sources, function() return Lib.random(Count) end)
        end
        local Syn = Env.syn
        if type(Syn) == "table" and type(Syn.crypt) == "table" then
            table.insert(Sources, function() return Syn.crypt.random(Count) end)
        end
        for _, Source in ipairs(Sources) do
            local Ok, Result = pcall(Source)
            if Ok and type(Result) == "string" then
                local Bytes
                if #Result == Count then
                    Bytes = Result
                else
                    Bytes = Base64Decode(Result)
                end
                if Bytes and #Bytes == Count and not (Count >= 8 and Bytes == srep(ssub(Bytes, 1, 1), Count)) then
                    return Bytes
                end
            end
        end
        return nil
    end

    local PoolCounter = 0

    local function FromPool(Count, Gather)
        local Parts = { Gather() }
        local Pool = concat(Parts, "|")
        local Out = {}
        local Have = 0
        while Have < Count do
            PoolCounter = PoolCounter + 1
            local Block = Crypto.sha256(Pool .. "|" .. PoolCounter .. "|" .. tostring(os.clock()) .. "|" .. Gather())
            Out[#Out + 1] = Block
            Have = Have + #Block
        end
        return ssub(concat(Out), 1, Count)
    end

    function Crypto.random(Count, Env, Gather)
        local Bytes = FromExecutor(Count, Env or {})
        if Bytes then return Bytes, true end
        return FromPool(Count, Gather), false
    end
end

local Vault = {
    Magic = "MHSET1",
    ScriptId = "MonsterHub::Settings::v1",
    DataFile = "MonsterHub_settings.dat",
    KeyFile = "MonsterHub_master.key",
    TempConfig = "MonsterHub_tmp",
    ConfigDir = "CyberVibe",
    LegacyConfig = "MonsterHub",
    LegacyLangFile = LANG_FILE,
    Iterations = 5000,
    Debounce = 2,
    MaxWait = 10,
    Available = false,
    Armed = false,
    Loading = false,
    Dirty = false,
    Stopped = false,
    Worker = false,
    Migrated = false,
    KeyRegenerated = false,
    SaveFailed = false,
    AutoSave = true,
    RngWarned = false,
    RngSecure = false,
    LastChange = 0,
    FirstChange = 0,
    Data = nil,
    Cache = nil,
    Master = nil,
    Window = nil,
    Emit = nil,
    GetLang = nil,
    LegacyFiles = nil,
    Notices = {},
}

do
    local function Yield()
        task.wait()
    end

    local function ReadFile(Path)
        local Ok, Result = pcall(function()
            if isfile(Path) then return readfile(Path) end
        end)
        if Ok and type(Result) == "string" then return Result end
        return nil
    end

    local function WriteFile(Path, Content)
        local Ok = pcall(writefile, Path, Content)
        return Ok
    end

    local function DeleteFile(Path)
        if type(delfile) ~= "function" then return false end
        return (pcall(delfile, Path))
    end

    local function Notice(Type, Key)
        if Vault.Emit then
            Vault.Emit(Type, Key)
        else
            table.insert(Vault.Notices, { Type, Key })
        end
    end

    local function Gather()
        local Parts = {}
        for _ = 1, 3 do
            local Ok, Guid = pcall(function() return HttpService:GenerateGUID(false) end)
            table.insert(Parts, Ok and Guid or "")
        end
        local Ok, Rng = pcall(Random.new)
        if Ok then
            for _ = 1, 4 do table.insert(Parts, tostring(Rng:NextNumber())) end
        end
        table.insert(Parts, tostring(os.time()) .. tostring(os.clock()) .. tostring(tick()) .. tostring({}) ..
            tostring(game.JobId) .. tostring(LocalPlayer.UserId))
        return table.concat(Parts, "|")
    end

    local function RandomBytes(Count)
        local Bytes, Secure = Crypto.random(Count, Genv, Gather)
        Vault.RngSecure = Secure
        if not Secure and not Vault.RngWarned then
            Vault.RngWarned = true
            warn("[Monster Hub] executor không có nguồn ngẫu nhiên mật mã, dùng nguồn dự phòng")
        end
        return Bytes
    end

    local function KeyCheck(Key)
        return Crypto.tohex(string.sub(Crypto.sha256("MHKEYCHK1" .. Key), 1, 4))
    end

    local function ReadKey()
        local Raw = ReadFile(Vault.KeyFile)
        if not Raw then return nil, "missing" end
        Raw = string.gsub(Raw, "%s+", "")
        local Hex, Check = string.match(Raw, "^MHKEY1:(%x+):(%x+)$")
        if not Hex or #Hex ~= 64 then return nil, "invalid" end
        local Key = Crypto.fromhex(Hex)
        if not Key or string.lower(Check) ~= KeyCheck(Key) then return nil, "invalid" end
        return Key
    end

    local function EnsureKey()
        if Vault.Master then return Vault.Master end
        local Key, Reason = ReadKey()
        if Key then
            Vault.Master = Key
            return Key
        end
        if Reason == "invalid" then
            local Raw = ReadFile(Vault.KeyFile)
            if Raw then WriteFile(Vault.KeyFile .. "." .. os.time() .. ".bad", Raw) end
        end
        local NewKey = RandomBytes(32)
        local Content = "MHKEY1:" .. Crypto.tohex(NewKey) .. ":" .. KeyCheck(NewKey)
        if not WriteFile(Vault.KeyFile, Content) or ReadFile(Vault.KeyFile) ~= Content then return nil end
        Vault.KeyRegenerated = true
        Vault.Master = NewKey
        return NewKey
    end

    local function Derive(Salt)
        local Cache = Vault.Cache
        if Cache and Cache.Salt == Salt then return Cache end
        local Master = EnsureKey()
        if not Master then return nil end
        local Password = Master .. "\0" .. tostring(LocalPlayer.UserId) .. "\0" .. Vault.ScriptId
        local Derived = Crypto.pbkdf2(Password, Salt, Vault.Iterations, 64, Yield, 250)
        Cache = { Salt = Salt, Enc = string.sub(Derived, 1, 32), Mac = string.sub(Derived, 33, 64) }
        Vault.Cache = Cache
        return Cache
    end

    local function Encrypt(Plain)
        local Salt = Vault.Cache and Vault.Cache.Salt or RandomBytes(16)
        local Keys = Derive(Salt)
        if not Keys then return nil end
        local Nonce = RandomBytes(12)
        local Cipher = Crypto.chacha20(Keys.Enc, Nonce, Plain, 1)
        local Body = Vault.Magic .. Salt .. Nonce .. Cipher
        return Crypto.tohex(Body .. Crypto.hmac(Keys.Mac, Body))
    end

    local function Decrypt(Hex)
        local Raw = Crypto.fromhex((string.gsub(Hex, "%s+", "")))
        if not Raw or #Raw < 66 or string.sub(Raw, 1, #Vault.Magic) ~= Vault.Magic then return nil, "format" end
        local Salt = string.sub(Raw, 7, 22)
        local Nonce = string.sub(Raw, 23, 34)
        local Tag = string.sub(Raw, #Raw - 31)
        local Cipher = string.sub(Raw, 35, #Raw - 32)
        local Keys = Derive(Salt)
        if not Keys then return nil, "nokey" end
        local Expected = Crypto.hmac(Keys.Mac, string.sub(Raw, 1, #Raw - 32))
        if not Crypto.equals(Expected, Tag) then return nil, "tamper" end
        return Crypto.chacha20(Keys.Enc, Nonce, Cipher, 1)
    end

    local function BackupBadFile(Raw)
        WriteFile(Vault.DataFile .. "." .. os.time() .. ".bak", Raw)
        DeleteFile(Vault.DataFile)
    end

    local function ConfigPath()
        return Vault.ConfigDir .. "/" .. Vault.TempConfig .. ".json"
    end

    local function EnsureConfigDir()
        pcall(function()
            if makefolder and isfolder and not isfolder(Vault.ConfigDir) then makefolder(Vault.ConfigDir) end
        end)
    end

    local function WipeTemp()
        local Path = ConfigPath()
        if ReadFile(Path) == nil then return end
        if not DeleteFile(Path) then WriteFile(Path, "{}") end
    end

    local function Migrate()
        local Data = { v = 1 }
        local Found = {}
        local LegacyLang = ReadFile(Vault.LegacyLangFile)
        local Code = LegacyLang and string.match(LegacyLang, "^%s*(%a+)")
        if Code then
            Data.lang = Code
            table.insert(Found, Vault.LegacyLangFile)
        end
        local ConfigFile = Vault.ConfigDir .. "/" .. Vault.LegacyConfig .. ".json"
        local LegacyConfig = ReadFile(ConfigFile)
        if LegacyConfig and LegacyConfig ~= "" then
            local Ok, Decoded = pcall(HttpService.JSONDecode, HttpService, LegacyConfig)
            if Ok and type(Decoded) == "table" then
                Data.cfg = LegacyConfig
                table.insert(Found, ConfigFile)
            end
        end
        if #Found == 0 then return nil end
        Vault.LegacyFiles = Found
        Vault.Migrated = true
        return Data
    end

    function Vault.FsOk()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end

    function Vault.Load()
        if not Vault.FsOk() then return nil end
        Vault.Available = true
        local Raw = ReadFile(Vault.DataFile)
        if Raw and string.find(Raw, "%S") then
            local Plain, Reason = Decrypt(Raw)
            if Plain then
                local Ok, Data = pcall(HttpService.JSONDecode, HttpService, Plain)
                if Ok and type(Data) == "table" and Data.v == 1 then
                    Vault.Data = Data
                    return Data
                end
                Reason = "format"
            end
            if Reason == "nokey" then
                Vault.Available = false
                return nil
            end
            BackupBadFile(Raw)
            Notice("error", Vault.KeyRegenerated and "vault.key_lost" or "vault.tampered")
        end
        Vault.Data = Migrate()
        return Vault.Data
    end

    function Vault.Apply()
        local Window, Data = Vault.Window, Vault.Data
        if not (Window and Data and type(Data.cfg) == "string" and Data.cfg ~= "") then return end
        Vault.Loading = true
        EnsureConfigDir()
        if WriteFile(ConfigPath(), Data.cfg) then
            local Ok, Result, Err = pcall(function() return Window:LoadConfig(Vault.TempConfig) end)
            if not Ok or Result == false then
                warn("[Monster Hub] không tải được config: " .. tostring(Ok and Err or Result))
            end
        end
        WipeTemp()
        task.delay(1.5, function() Vault.Loading = false end)
    end

    local function Flush()
        if not Vault.Available then return false end
        local Data = Vault.Data or { v = 1 }
        if Vault.GetLang then
            local Current = Vault.GetLang()
            if Current then Data.lang = Current end
        end
        local Window = Vault.Window
        if Window then
            EnsureConfigDir()
            local Ok, Saved = pcall(function() return Window:SaveConfig(Vault.TempConfig) end)
            if Ok and Saved then
                local Text = ReadFile(ConfigPath())
                if Text and Text ~= "" then
                    Data.cfg = Text
                elseif not Vault.PathWarned then
                    Vault.PathWarned = true
                    warn("[Monster Hub] SaveConfig không tạo file tại " .. ConfigPath())
                end
            end
            WipeTemp()
        end
        Data.v = 1
        Vault.Data = Data
        local Ok, Plain = pcall(HttpService.JSONEncode, HttpService, Data)
        if not Ok then return false end
        local Hex = Encrypt(Plain)
        if not Hex or not WriteFile(Vault.DataFile, Hex) or ReadFile(Vault.DataFile) ~= Hex then return false end
        if Decrypt(Hex) ~= Plain then return false end
        if Vault.LegacyFiles then
            for _, Path in ipairs(Vault.LegacyFiles) do DeleteFile(Path) end
            Vault.LegacyFiles = nil
            Notice("success", "vault.migrated")
        end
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

pcall(Vault.Load)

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
    ["vault.key_lost"] = {
        "Không đọc được cài đặt cũ vì file khóa bị mất hoặc hỏng. Đã sao lưu file cũ (.bak) và dùng cài đặt mặc định.",
        "Could not read the old settings because the key file was lost or damaged. The old file was backed up (.bak) and defaults are used.",
        "Não foi possível ler as configurações antigas porque o arquivo de chave foi perdido ou danificado. O arquivo antigo foi salvo (.bak) e os padrões serão usados.",
    },
    ["vault.tampered"] = {
        "File cài đặt không hợp lệ hoặc đã bị chỉnh sửa. Đã bỏ qua, sao lưu (.bak) và dùng cài đặt mặc định.",
        "The settings file is invalid or was modified. It was ignored, backed up (.bak) and defaults are used.",
        "O arquivo de configurações é inválido ou foi modificado. Ele foi ignorado, salvo (.bak) e os padrões serão usados.",
    },
    ["vault.migrated"] = {
        "Đã chuyển cài đặt cũ sang định dạng mã hóa mới",
        "Old settings were migrated to the new encrypted format",
        "As configurações antigas foram migradas para o novo formato criptografado",
    },
    ["vault.save_fail"] = {
        "Không lưu được cài đặt (lỗi ghi file hoặc mã hóa)",
        "Could not save settings (file write or encryption error)",
        "Não foi possível salvar as configurações (erro de gravação ou criptografia)",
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
    local Stored = Vault.Data and Vault.Data.lang
    if type(Stored) == "string" then
        for _, Code in ipairs(LANGS) do
            if Code == Stored then Lang = Code end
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
    KillAura = false, AuraDelay = 0.1, AuraRange = 30, AuraSlot = 1,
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

local Window, PlayerTab, FarmTab, TeleTab, MiscTab, LangTab
local UI = {}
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

    UI.Move:AddSwitch(T("player.speed"), false, function(Enabled) State.SpeedBoost = Enabled end, "speed")
    UI.Move:AddSlider(T("player.speed_value"), 1, 200, State.SpeedValue, function(Value)
        State.SpeedValue = math.clamp(Value, 1, 200)
    end, 0, "speed_value")
    UI.Move:AddSwitch(T("player.fly"), false, SetFly, "fly")
    UI.Move:AddSlider(T("player.fly_speed"), 10, 300, State.FlySpeed, function(Value)
        State.FlySpeed = math.clamp(Value, 10, 300)
    end, 0, "fly_speed")
    UI.Move:AddSwitch(T("player.noclip"), false, SetNoclip, "noclip")
    UI.Move:AddSwitch(T("player.infjump"), false, function(Enabled) State.InfiniteJump = Enabled end, "infinite_jump")

    UI.Camera:AddSwitch(T("player.third"), false, SetThirdPerson, "third_person")
    UI.Camera:AddSlider(T("player.zoom"), 20, 500, State.MaxZoom, function(Value)
        State.MaxZoom = math.clamp(Value, 20, 500)
    end, 0, "max_zoom")

    UI.System:AddSwitch(T("player.instant"), false, SetInstantInteract, "instant_interact")
    UI.System:AddSwitch(T("vault.auto"), true, function(Enabled)
        Vault.AutoSave = Enabled
        if not Enabled then task.defer(Vault.FlushSilent) end
    end, "auto_save")
    UI.System:AddButton(T("vault.save"), T("vault.save_btn"), function()
        pcall(Vault.SaveNow)
    end)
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

    UI.System:AddSwitch(T("afk.enable"), true, SetAntiAfk, "anti_afk")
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

    UI.Aura:AddSwitch(T("combat.aura"), false, function(Enabled)
        State.KillAura = Enabled
        if Enabled and Remotes then
            pcall(function() Remotes.switchSlot.fire(AuraSlotNow()) end)
        end
    end, "aura_enabled")
    UI.Aura:AddSwitch(T("combat.gun_aura"), false, SetGunAura, "gun_aura")
    UI.Aura:AddSlider(T("combat.aura_speed"), 0.01, 0.1, State.AuraDelay, function(Value)
        State.AuraDelay = math.clamp(Value, 0.01, 0.1)
    end, 2, "aura_speed")
    UI.Aura:AddSlider(T("combat.range"), 1, 1000, State.AuraRange, function(Value)
        State.AuraRange = math.clamp(Value, 1, 1000)
    end, 0, "aura_range")

    UI.Rapid:AddSwitch(T("combat.rapid_gun"), false, SetRapidGun, "rapid_gun")
    UI.Rapid:AddSlider(T("combat.fire_rate"), 0, 0.3, State.RapidGunDelay, function(Value)
        State.RapidGunDelay = math.clamp(Value, 0, 0.3)
    end, 2, "rapid_gun_delay")
    UI.Rapid:AddSwitch(T("combat.reload"), false, SetInstantReload, "instant_reload")
    UI.Rapid:AddSwitch(T("combat.rapid_melee"), false, SetRapidMelee, "rapid_melee")
    UI.Rapid:AddSlider(T("combat.melee_speed"), 0, 0.3, State.RapidMeleeDelay, function(Value)
        State.RapidMeleeDelay = math.clamp(Value, 0, 0.3)
    end, 2, "rapid_melee_delay")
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

    UI.Pickup:AddSwitch(T("collect.enable"), false, function(Enabled)
        Collect.Enabled = Enabled
        Collect.Refresh()
    end, "collect_enabled")
    UI.Pickup:AddMultiDropdown(T("collect.types"), Labels("cat.", COLLECT_CATEGORIES), function(List)
        Collect.Selected = LabelsToSet("cat.", COLLECT_CATEGORIES, List)
        Collect.Refresh()
    end, "collect_types", {})
    UI.Pickup:AddSlider(T("collect.range"), 1, 2000, State.CollectRange, function(Value)
        State.CollectRange = math.clamp(Value, 1, 2000)
    end, 0, "collect_range")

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

    UI.Grind:AddSwitch(T("grind.enable"), false, SetGrind, "grind_enabled")
    UI.Grind:AddMultiDropdown(T("grind.types"), Labels("cat.", GRIND_CATEGORIES), function(List)
        Grind.Selected = LabelsToSet("cat.", GRIND_CATEGORIES, List)
    end, "grind_types", {})
    UI.Grind:AddSlider(T("grind.speed"), 0.05, 2, Grind.Delay, function(Value)
        Grind.Delay = math.clamp(Value, 0.05, 2)
    end, 2, "grind_delay")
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

    UI.Pickup:AddSwitch(T("bring.enable"), false, function(Enabled) Bring.Enabled = Enabled end, "bring_enabled")
    UI.Pickup:AddDropdown(T("bring.type"), Labels("bring.", BRING_MODES), function(Choice)
        Bring.Mode = IdFromLabel("bring.", BRING_MODES, Choice) or "All"
    end, "bring_mode")
    UI.Pickup:AddSlider(T("bring.delay"), 0, 0.2, Bring.Delay, function(Value)
        Bring.Delay = math.clamp(Value, 0, 0.2)
    end, 2, "bring_delay")
end)

Module("acorn", function()
    local FLY_SPEED = 130
    local MAX_TRIES = 3
    local BOSS_POSITION = Vector3.new(-224, 51, -568)
    local PROMPT_RADIUS = 30
    local HOVER_OFFSET = 10
    local BOSS_NAME = "TurkeyShaman"

    -- Lobby: để 0 để tự lấy rootPlaceId từ GameId (universe) của game đang chơi.
    -- Nếu tự lấy không được, điền thẳng PlaceId của lobby vào đây.
    local LOBBY_PLACE_ID = 0
    -- Link raw của script này (loadstring) để tự chạy lại sau khi teleport. Có thể đặt Genv.MonsterHubSource ở loader.
    local RELOAD_SOURCE_URL = "https://raw.githubusercontent.com/congkun432-ops/CongSkibidiHub/refs/heads/main/bakeordie/mainbake.luau"

    local TeleportService = game:GetService("TeleportService")

    local LOBBY_SCRIPT = [==[
if not game:IsLoaded() then game.Loaded:Wait() end
local Remote = game:GetService("ReplicatedStorage"):WaitForChild("ZAP"):WaitForChild("ZAP_RELIABLE")
%s
local StartPlace = game.PlaceId
for _ = 1, 6 do
    if game.PlaceId ~= StartPlace then break end
    task.wait(3)
    -- chọn ô để vào game chính
    pcall(function() Remote:FireServer(buffer.fromstring("\015"), {}) end)
    task.wait(1.5)
    -- số người chơi = 1
    pcall(function() Remote:FireServer(buffer.fromstring("\r\001"), {}) end)
    task.wait(6)
end
]==]

    local Acorn = {
        LobbyId = nil,
        Farm = false,
        Token = nil,
        Origin = nil,
        Busy = false,
        AuraBackup = nil,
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

    local function PendingCount(Folder)
        local Count = 0
        for _, Child in ipairs(Folder:GetChildren()) do
            if (Acorn.Tries[Child] or 0) < MAX_TRIES then Count += 1 end
        end
        return Count
    end

    local function RunAcornCollect()
        local Folder = GetAcornFolder()
        local _, _, Root = GetCharacter()
        if not (Folder and Root) then return end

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
    end

    local function RunAcornOnce()
        if Acorn.Busy then return end
        Acorn.Busy = true
        pcall(RunAcornCollect)
        Acorn.Busy = false
    end

    local function EnableAura(Range)
        if not Acorn.AuraBackup then
            Acorn.AuraBackup = { Was = State.KillAura, Range = State.AuraRange }
        end
        State.KillAura = true
        State.AuraRange = math.max(State.AuraRange, Range)
    end

    local function RestoreAura()
        local Backup = Acorn.AuraBackup
        if not Backup then return end
        Acorn.AuraBackup = nil
        State.KillAura = Backup.Was
        State.AuraRange = Backup.Range
    end

    local function IsAlive(Monster)
        if not Monster.Parent then return false end
        local Humanoid = Monster:FindFirstChildOfClass("Humanoid")
        return not Humanoid or Humanoid.Health > 0
    end

    -- Tìm boss theo đúng tên trong workspace.Monsters
    local function FindBoss()
        local Folder = workspace:FindFirstChild("Monsters")
        local Boss = Folder and Folder:FindFirstChild(BOSS_NAME)
        if not Boss then
            Boss = workspace:FindFirstChild(BOSS_NAME, true)
        end
        if Boss and Boss:IsA("Model") and IsAlive(Boss) then return Boss end
        return nil
    end

    local function HttpGetJson(Url)
        local Req = (syn and syn.request) or request or http_request or (http and http.request)
        if not Req then return nil end
        local Ok, Res = pcall(Req, { Url = Url, Method = "GET" })
        if not (Ok and Res and Res.StatusCode == 200 and Res.Body) then return nil end
        local Ok2, Data = pcall(function() return HttpService:JSONDecode(Res.Body) end)
        return Ok2 and Data or nil
    end

    -- Lấy PlaceId của lobby (rootPlaceId của universe hiện tại)
    local function ResolveLobby()
        if Acorn.LobbyId then return Acorn.LobbyId end
        if LOBBY_PLACE_ID ~= 0 then
            Acorn.LobbyId = LOBBY_PLACE_ID
            return Acorn.LobbyId
        end
        for _, Host in ipairs({ "games.roblox.com", "games.roproxy.com" }) do
            local Data = HttpGetJson("https://" .. Host .. "/v1/games?universeIds=" .. tostring(game.GameId))
            local Root = Data and Data.data and Data.data[1] and Data.data[1].rootPlaceId
            if type(Root) == "number" then
                Acorn.LobbyId = Root
                return Root
            end
        end
        return nil
    end

    local function IsLobby()
        return Acorn.LobbyId ~= nil and game.PlaceId == Acorn.LobbyId
    end

    local function QueueScript(Source)
        local Queue = queue_on_teleport or (syn and syn.queue_on_teleport) or queueonteleport
        if Queue then pcall(Queue, Source) end
        return Queue ~= nil
    end

    local function ReloadCode()
        local Url = Genv.MonsterHubSource or RELOAD_SOURCE_URL
        if type(Url) ~= "string" then return "" end
        -- chấp nhận cả khi dán nguyên câu loadstring(...)() vào đây: chỉ lấy phần link
        Url = string.match(Url, "https?://[^\"'%s%)]+")
        if not Url then return "" end
        return string.format("local Ok, Err = pcall(function() loadstring(game:HttpGet(%q))() end)\nif not Ok then warn('[Monster Hub] reload loi: ' .. tostring(Err)) end", Url)
    end

    -- Script chạy trong lobby: gửi lệnh chọn ô + số người, rồi nạp lại hub khi sang game chính
    local function LobbySource()
        local Reload = ReloadCode()
        local Hook = Reload ~= "" and string.format(
            "local Q = queue_on_teleport or (syn and syn.queue_on_teleport) or queueonteleport\nif Q then pcall(Q, %q) end", Reload
        ) or ""
        return string.format(LOBBY_SCRIPT, Hook)
    end

    local function RunLobby(Alive)
        local Remote = GetZapRemote("ZAP_RELIABLE")
        if not Remote then return end
        local Start = game.PlaceId
        for _ = 1, 6 do
            if not Alive() or game.PlaceId ~= Start then return end
            task.wait(3)
            pcall(function() Remote:FireServer(buffer.fromstring("\015"), {}) end)
            task.wait(1.5)
            pcall(function() Remote:FireServer(buffer.fromstring("\r\001"), {}) end)
            task.wait(6)
        end
    end

    -- Sau khi chết: gửi nhân vật về lobby, lobby sẽ tự chọn ô và vào lại game chính
    local function GoLobby(Alive)
        local LobbyId
        for _ = 1, 5 do
            LobbyId = ResolveLobby()
            if LobbyId or not Alive() then break end
            task.wait(2)
        end
        if not LobbyId then
            HubNotify("error", "Hạt dẻ", "Không lấy được ID lobby, hãy điền LOBBY_PLACE_ID", 6)
            return false
        end
        if game.PlaceId == LobbyId then return true end
        local Queued = QueueScript(LobbySource())
        if not Queued then
            HubNotify("error", "Hạt dẻ", "Executor không hỗ trợ queue_on_teleport", 6)
        end
        HubNotify("info", "Hạt dẻ", "Đang về lobby...", 4)
        for _ = 1, 5 do
            if not Alive() then return false end
            pcall(function() TeleportService:Teleport(LobbyId, LocalPlayer) end)
            task.wait(10)
        end
        return false
    end

    local function HoverPosition(Boss)
        local Ok, Box, Size = pcall(function() return Boss:GetBoundingBox() end)
        if Ok and Box and Size then
            return Box.Position + Vector3.new(0, Size.Y / 2 + HOVER_OFFSET, 0), Size.Y
        end
        local Position = GetMonsterPosition(Boss)
        if Position then
            return Position + Vector3.new(0, HOVER_OFFSET + 5, 0), 10
        end
    end

    local function FindBossPrompt()
        local Best, BestDistance
        for _, Object in ipairs(workspace:GetDescendants()) do
            if Object:IsA("ProximityPrompt") and Object.Enabled then
                local Parent = Object.Parent
                local Position
                if Parent and Parent:IsA("Attachment") then
                    Position = Parent.WorldPosition
                elseif Parent and Parent:IsA("BasePart") then
                    Position = Parent.Position
                elseif Parent then
                    Position = GetObjectPosition(Parent)
                end
                if Position then
                    local Distance = (Position - BOSS_POSITION).Magnitude
                    if Distance <= PROMPT_RADIUS and (not BestDistance or Distance < BestDistance) then
                        Best, BestDistance = Object, Distance
                    end
                end
            end
        end
        return Best
    end

    local function WaitCutscene(Alive, StartWait)
        local Start = os.clock()
        while Alive() and LocalPlayer:GetAttribute("IsInCutscene") ~= true and os.clock() - Start < StartWait do
            task.wait(0.1)
        end
        if LocalPlayer:GetAttribute("IsInCutscene") ~= true then return false end
        local Begin = os.clock()
        while Alive() and LocalPlayer:GetAttribute("IsInCutscene") == true and os.clock() - Begin < 90 do
            task.wait(0.2)
        end
        task.wait(0.5)
        return true
    end

    local function RunBossCycle(Token)
        local function Alive() return Acorn.Farm and Acorn.Token == Token end

        if not FlyToPosition(BOSS_POSITION + Vector3.new(0, 3, 0), function() return not Alive() end, 40) then
            return false
        end

        local Boss
        local Activated = false
        for _ = 1, 12 do
            if not Alive() then return false end
            local Prompt = FindBossPrompt()
            if Prompt then
                PressPrompt(Prompt)
                if WaitCutscene(Alive, 3) then Activated = true break end
                Boss = FindBoss()
                if Boss then Activated = true break end
            else
                task.wait(1)
            end
        end
        if not Activated then
            HubNotify("error", "Hạt dẻ", "Không kích hoạt được boss", 5)
            return false
        end

        local Deadline = os.clock() + 20
        while Alive() and not Boss and os.clock() < Deadline do
            Boss = FindBoss()
            if not Boss then task.wait(0.5) end
        end
        if not Boss then
            HubNotify("error", "Hạt dẻ", "Không tìm thấy boss", 5)
            return false
        end

        local FightStart = os.clock()
        while Alive() and IsAlive(Boss) and os.clock() - FightStart < 600 do
            local _, _, Root = GetCharacter()
            if not Root then break end
            local Hover, Height = HoverPosition(Boss)
            if Hover then
                EnableAura(Height / 2 + HOVER_OFFSET + 25)
                Root.AssemblyLinearVelocity = Vector3.zero
                Root.CFrame = CFrame.new(Hover) * (Root.CFrame - Root.Position)
            end
            RunService.Heartbeat:Wait()
        end
        RestoreAura()
        if not Alive() or IsAlive(Boss) then return false end

        WaitCutscene(Alive, 8)

        Acorn.Tries = setmetatable({}, { __mode = "k" })
        local Started = os.clock()
        local Idle = 0
        local Collected = false
        while Alive() do
            local Folder = GetAcornFolder()
            if Folder and PendingCount(Folder) > 0 then
                Idle = 0
                Collected = true
                pcall(RunAcornCollect)
            else
                Idle += 0.5
                task.wait(0.5)
            end
            if Idle >= 3 and (Collected or os.clock() - Started >= 10) then break end
        end
        if not Alive() then return false end

        Acorn.Origin = nil
        local _, Humanoid = GetCharacter()
        if Humanoid then Humanoid.Health = 0 end
        task.wait(1)
        return GoLobby(Alive)
    end

    local function SetAcorn(Enabled)
        Acorn.Farm = Enabled
        State.AcornFarm = Enabled
        if not Enabled then
            Acorn.Token = nil
            RestoreAura()
            local Back = Acorn.Origin
            Acorn.Origin = nil
            if Back then
                task.spawn(function()
                    FlyToPosition(Back.Position, function() return Acorn.Farm end)
                end)
            end
            return
        end
        if State.CutsceneOff then pcall(State.CutsceneOff) end
        Acorn.Tries = setmetatable({}, { __mode = "k" })
        if Acorn.Token then return end
        local Token = {}
        Acorn.Token = Token
        task.spawn(ResolveLobby)
        task.spawn(function()
            local function Alive() return Acorn.Farm and Acorn.Token == Token end
            while Acorn.Token == Token do
                if IsLobby() then
                    pcall(RunLobby, Alive)
                    task.wait(2)
                else
                    RunAcornOnce()
                    local Folder = GetAcornFolder()
                    if Folder and PendingCount(Folder) > 0 then
                        task.wait(0.2)
                    else
                        local Ok, Done = pcall(RunBossCycle, Token)
                        RestoreAura()
                        if not (Ok and Done) then
                            -- chết giữa chừng (bị boss giết...) cũng về lobby
                            if Alive() and not GetCharacter() then
                                pcall(GoLobby, Alive)
                            end
                            task.wait(5)
                        end
                    end
                end
            end
        end)
    end

    OnUnload(function()
        SetAcorn(false)
    end)

    UI.Auto:AddSwitch(T("acorn.farm"), false, SetAcorn, "auto_acorn")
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

    UI.Auto:AddSwitch(T("skip.day"), false, SetSkipDay, "auto_skip_day")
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
    local Rescue = { Enabled = false, Done = {}, Retry = {}, Radius = 50, Timeout = 240, Notified = false }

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

    UI.Auto:AddSwitch(T("rescue.auto"), false, SetRescue, "auto_rescue")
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

    UI.Chest:AddSwitch(T("chest.auto"), false, SetAutoChest, "auto_chest")
    UI.Chest:AddMultiDropdown(T("chest.types"), Labels("chest.", CHEST_TYPES), function(List)
        ChestFilter = LabelsToSet("chest.", CHEST_TYPES, List)
    end, "chest_types", { T("chest.Chest"), T("chest.Fridge") })
    UI.Chest:AddButton(T("chest.safe"), T("chest.safe_btn"), function()
        pcall(OpenSafe)
    end)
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

    local CutsceneSwitch
    local function ForceCutsceneOff()
        SetSkipCutscene(false)
        if CutsceneSwitch then
            pcall(function() CutsceneSwitch:Set(false) end)
        end
    end
    State.CutsceneOff = ForceCutsceneOff
    CutsceneSwitch = UI.Tools:AddSwitch(T("misc.cutscene"), false, function(Enabled)
        if Enabled and State.AcornFarm then
            ForceCutsceneOff()
            return
        end
        SetSkipCutscene(Enabled)
    end, "skip_cutscene")
    UI.Tools:AddButton(T("misc.safe_code"), T("misc.code_btn"), ShowBankCode)
    UI.Tools:AddButton(T("misc.all_codes"), T("misc.scan"), function()
        task.spawn(pcall, ShowAllCodes)
    end)
end)

Module("obstacles", function()
    local OBSTACLE_NAMES = { BlockPlayersParts = true, MonsterPathfindingBlocks = true, FogWall = true }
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
        local Parts = CountParts(Object)
        local Parent = Object.Parent
        if pcall(function() Object.Parent = nil end) then
            Removed[Object] = { Parent = Parent, Parts = Parts }
            return Parts
        end
        return 0
    end

    local function RemoveAll()
        local Targets = {}
        for _, Object in ipairs(workspace:GetDescendants()) do
            if OBSTACLE_NAMES[Object.Name] then table.insert(Targets, Object) end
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

    UI.Tools:AddSwitch(T("clear.title"), false, SetObstacles, "remove_obstacles")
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

    UI.Money:AddSwitch(T("fake.money.enable"), false, Money.SetEnabled, "fake_money_enabled")
    UI.Money:AddSlider(T("fake.money.amount"), 0, 1000000, 1000, function(Value)
        Money.SetValue(math.floor(math.clamp(Value, 0, 1000000)) * 1000)
    end, 0, "fake_money_amount")
end)

Module("teleport", function()
    local TeleportMap = {}
    local TeleportDropdown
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
        if TeleportDropdown then TeleportDropdown:Refresh(Names, true) end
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

    local InitialNames
    InitialNames, TeleportMap = BuildTeleportList()
    if #InitialNames == 0 then InitialNames = { T("tp.empty") } end
    TeleportDropdown = TeleTab:AddDropdown(T("tp.location"), InitialNames, function() end, "teleport_point")
    TeleTab:AddButton(T("tp.button"), T("tp.go"), TeleportToSelected)

    local Folder = workspace:FindFirstChild("TeleportPoints")
    if Folder then
        Track(Folder.ChildAdded:Connect(QueueRefresh))
        Track(Folder.ChildRemoved:Connect(QueueRefresh))
    end
end)

Module("lang", function()
    local Names = {}
    for Index, Code in ipairs(LANGS) do Names[Index] = LANG_NAMES[Code] or Code end
    local LanguageDropdown = LangTab:AddDropdown("Ngôn ngữ / Language / Idioma", Names, function(Choice)
        for _, Code in ipairs(LANGS) do
            if (LANG_NAMES[Code] or Code) == Choice then
                if Code ~= Lang then ApplyLanguage(Code) end
                return
            end
        end
    end)
    pcall(function() LanguageDropdown:Set(LANG_NAMES[Lang] or Lang) end)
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

do
    local Before = SnapshotGuis()
    Window = Library:CreateWindow({
        HubName = "Monster Hub",
        AuthorName = "Courier cat",
        ToggleKey = Enum.KeyCode.RightShift,
    })

    PlayerTab = Window:CreateTab(T("tab.player"))
    FarmTab = Window:CreateTab(T("tab.farm"))
    TeleTab = Window:CreateTab(T("tab.teleport"))
    MiscTab = Window:CreateTab(T("tab.misc"))
    LangTab = Window:CreateTab(T("tab.lang"))

    UI.Move = PlayerTab:AddSection(T("player.section.move"), true)
    UI.Camera = PlayerTab:AddSection(T("player.section.camera"), true)
    UI.System = PlayerTab:AddSection(T("player.section.system"), true)

    UI.Aura = FarmTab:AddSection(T("combat.aura_section"), true)
    UI.Rapid = FarmTab:AddSection(T("combat.rapid_section"), true)
    UI.Pickup = FarmTab:AddSection(T("farm.pickup"), false)
    UI.Grind = FarmTab:AddSection(T("grind.section"), false)
    UI.Chest = FarmTab:AddSection(T("chest.section"), false)
    UI.Auto = FarmTab:AddSection(T("farm.auto"), true)

    UI.Money = MiscTab:AddSection(T("fake.money.section"), true)
    UI.Tools = MiscTab:AddSection(T("misc.tools"), true)

    for _, Container in ipairs({ PlayerTab, FarmTab, TeleTab, MiscTab, LangTab }) do Instrument(Container) end
    for _, Section in pairs(UI) do Instrument(Section) end

    for _, Mod in ipairs(ModuleList) do
        local Ok, Err = xpcall(Mod.Fn, debug.traceback)
        if not Ok then
            warn("[Monster Hub] module " .. Mod.Name .. ": " .. tostring(Err))
            HubNotify("error", Mod.Name, T("sys.module_error"), 8)
        end
    end

    CollectMenuGuis(Before)
    TranslateMenus()

    Vault.Window = Window
    Vault.Emit = function(Type, Key)
        HubNotify(Type, T("vault.title"), T(Key), 8)
    end
    for _, Entry in ipairs(Vault.Notices) do Vault.Emit(Entry[1], Entry[2]) end
    Vault.Notices = {}
    if not Vault.Available then Vault.Emit("warning", "vault.no_fs") end
    Vault.Apply()
    task.delay(2, function()
        Vault.Armed = true
        if Vault.Migrated then Vault.MarkDirty() end
    end)
end
