--!nonstrict
local igroki = game:GetService("Players")
local sluzhbaDannykh = game:GetService("DataStoreService")

local khranilishche = nil
if game.GameId ~= 0 then
    local uspekh, rezultat = pcall(function()
        return sluzhbaDannykh:GetDataStore("PlayerData_v1")
    end)
    if uspekh then khranilishche = rezultat else warn(rezultat) end
end

local dannyeIgrokov: { [Player]: any } = {}
local mozhnoSokhranit: { [Player]: boolean } = {}

local function klyuchIgroka(igrok: Player): string
    return "Player_" .. igrok.UserId
end

local function nachalnyeDannye()
    return { ["coins"] = 0, ["score"] = 0 }
end

local function zagruzit(igrok: Player)
    if not khranilishche then return nachalnyeDannye(), false end
    local uspekh, rezultat = pcall(function()
        return khranilishche:GetAsync(klyuchIgroka(igrok))
    end)

    if not uspekh then
        warn("Не удалось загрузить", igrok.Name, rezultat)
        return nachalnyeDannye(), false
    end

    if type(rezultat) ~= "table" then
        return nachalnyeDannye(), true
    end

    return {
        ["coins"] = tonumber(rezultat["coins"]) or 0,
        ["score"] = tonumber(rezultat["score"]) or 0,
    }, true
end

local function sokhranit(igrok: Player, dannye)
    if not mozhnoSokhranit[igrok] then
        return
    end

    local uspekh, oshibka = pcall(function()
        khranilishche:UpdateAsync(klyuchIgroka(igrok), function(prezhnieDannye)
            return {
                ["coins"] = dannye["coins"],
                ["score"] = dannye["score"],
            }
        end)
    end)

    if not uspekh then
        warn("Не удалось сохранить", igrok.Name, oshibka)
    end
end

local function snyatPokazateli(igrok: Player, dannye)
    local statistika = igrok:FindFirstChild("leaderstats")
    local monety = statistika and statistika:FindFirstChild("Coins")
    local schet = statistika and statistika:FindFirstChild("Score")

    if monety then
        dannye["coins"] = monety.Value
    end
    if schet then
        dannye["score"] = schet.Value
    end
end

local function priVkhode(igrok: Player)
    local dannye, zagruzheno = zagruzit(igrok)
    if igrok.Parent ~= igroki then return end
    dannyeIgrokov[igrok] = dannye
    mozhnoSokhranit[igrok] = zagruzheno

    local statistika = Instance.new("Folder")
    statistika.Name = "leaderstats"

    local monety = Instance.new("IntValue")
    monety.Name = "Coins"
    monety.Value = dannye["coins"]

    local schet = Instance.new("IntValue")
    schet.Name = "Score"
    schet.Value = dannye["score"]

    local vremya = Instance.new("IntValue")
    vremya.Name = "Time"
    vremya.Value = 0

    monety.Parent = statistika
    schet.Parent = statistika
    vremya.Parent = statistika
    statistika.Parent = igrok

end

igroki.PlayerRemoving:Connect(function(igrok)
    local dannye = dannyeIgrokov[igrok]
    if not dannye then return end
    snyatPokazateli(igrok, dannye)
    sokhranit(igrok, dannye)
    dannyeIgrokov[igrok] = nil
    mozhnoSokhranit[igrok] = nil
end)

igroki.PlayerAdded:Connect(priVkhode)
for _, igrok in igroki:GetPlayers() do
    priVkhode(igrok)
end

-- Таймер сессии: Time увеличивается раз в секунду у всех игроков
task.spawn(function()
    while true do
        task.wait(1)
        for _, igrok in igroki:GetPlayers() do
            local statistika = igrok:FindFirstChild("leaderstats")
            local sekundy = statistika and statistika:FindFirstChild("Time")
            if sekundy then
                sekundy.Value += 1
            end
        end
    end
end)

-- Сохранение при остановке сервера
game:BindToClose(function()
    local ostalos = 0

    for igrok, dannye in dannyeIgrokov do
        snyatPokazateli(igrok, dannye)
        ostalos += 1
        task.spawn(function()
            sokhranit(igrok, dannye)
            ostalos -= 1
        end)
    end

    local nachalo = os.clock()
    while ostalos > 0 and os.clock() - nachalo < 25 do
        task.wait(0.1)
    end
end)
