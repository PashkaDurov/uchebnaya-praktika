--!nonstrict
local igroki = game:GetService("Players")
local obshcheeKhranilishche = game:GetService("ReplicatedStorage")

local kupitRyvok = obshcheeKhranilishche:WaitForChild("BuySpeed") :: RemoteEvent
local uvedomlenie = obshcheeKhranilishche:WaitForChild("Notify") :: RemoteEvent
local nastroyki = require(obshcheeKhranilishche:WaitForChild("GameConfig")) :: any

local poslednyayaPokupka: { [Player]: number } = {}
local OBYCHNAYA_SKOROST = 16

kupitRyvok.OnServerEvent:Connect(function(igrok: Player)
    local seychas = os.clock()
    local predydushchee = poslednyayaPokupka[igrok]
    if predydushchee and seychas - predydushchee < nastroyki.PAUZA_POKUPKI then
        return
    end

    local personazh = igrok.Character
    local gumanoid = personazh and personazh:FindFirstChildOfClass("Humanoid") :: Humanoid?
    if not gumanoid then
        return
    end

    local statistika = igrok:FindFirstChild("leaderstats")
    local monety = statistika and statistika:FindFirstChild("Coins") :: IntValue?
    if not monety then
        return
    end

    if monety.Value < nastroyki.TSENA_RYVKA then
        uvedomlenie:FireClient(igrok, "Не хватает монет: нужно " .. nastroyki.TSENA_RYVKA)
        return
    end

    poslednyayaPokupka[igrok] = seychas
    monety.Value -= nastroyki.TSENA_RYVKA
    gumanoid.WalkSpeed = nastroyki.SKOROST_RYVKA
    uvedomlenie:FireClient(igrok, "Рывок активирован на " .. nastroyki.DLITELNOST_RYVKA .. " с")

    task.delay(nastroyki.DLITELNOST_RYVKA, function()
        if gumanoid.Parent then
            gumanoid.WalkSpeed = OBYCHNAYA_SKOROST
        end
    end)

    print(igrok.Name, "купил рывок; осталось монет:", monety.Value)
end)

igroki.PlayerRemoving:Connect(function(igrok: Player)
    poslednyayaPokupka[igrok] = nil
end)
