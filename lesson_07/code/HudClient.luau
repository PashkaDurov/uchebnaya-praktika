--!nonstrict
local igroki = game:GetService("Players")
local obshcheeKhranilishche = game:GetService("ReplicatedStorage")

local igrok = igroki.LocalPlayer
local interfeys = igrok:WaitForChild("PlayerGui")
local panel = interfeys:WaitForChild("HUD") :: ScreenGui

local otstup = Instance.new("UIPadding")
local function obnovitOtstup()
    otstup.PaddingTop = UDim.new(0, math.min(124, 72 + 44 * (#igroki:GetPlayers() - 1)))
end
igroki.PlayerAdded:Connect(obnovitOtstup)
igroki.PlayerRemoving:Connect(function() task.defer(obnovitOtstup) end)
obnovitOtstup()
otstup.Parent = panel

local verkhnyayaPanel = panel:WaitForChild("TopBar") :: Frame
local nadpisMonet = verkhnyayaPanel:WaitForChild("CoinsLabel") :: TextLabel
local nadpisScheta = verkhnyayaPanel:WaitForChild("ScoreLabel") :: TextLabel
local nadpisVremeni = verkhnyayaPanel:WaitForChild("TimeLabel") :: TextLabel

local podskazka = panel:WaitForChild("Toast") :: TextLabel
local knopkaPokupki = panel:WaitForChild("BuySpeed") :: TextButton

local nastroyki = require(obshcheeKhranilishche:WaitForChild("GameConfig")) :: any
local kupitRyvok = obshcheeKhranilishche:WaitForChild("BuySpeed") :: RemoteEvent
local uvedomlenie = obshcheeKhranilishche:WaitForChild("Notify") :: RemoteEvent

local statistika = igrok:WaitForChild("leaderstats")
local balans = statistika:WaitForChild("Coins") :: IntValue
local ochki = statistika:WaitForChild("Score") :: IntValue
local sekundy = statistika:WaitForChild("Time") :: IntValue

local TEKST_POKUPKI = "Купить рывок (" .. tostring(nastroyki.TSENA_RYVKA) .. ")"

local function obnovitMonety()
    nadpisMonet.Text = "Монеты: " .. tostring(balans.Value)
end

local function obnovitSchet()
    nadpisScheta.Text = "Счёт: " .. tostring(ochki.Value)
end

local function obnovitVremya()
    nadpisVremeni.Text = "Время: " .. tostring(sekundy.Value)
end

balans.Changed:Connect(obnovitMonety)
ochki.Changed:Connect(obnovitSchet)
sekundy.Changed:Connect(obnovitVremya)

obnovitMonety()
obnovitSchet()
obnovitVremya()

local nomerSoobshcheniya = 0
local function pokazat(soobshchenie: string)
    nomerSoobshcheniya += 1
    local nomer = nomerSoobshcheniya
    podskazka.Text = soobshchenie
    podskazka.Visible = true

    task.delay(2.5, function()
        if nomer == nomerSoobshcheniya then
            podskazka.Visible = false
        end
    end)
end

local zanyato = false
knopkaPokupki.Text = TEKST_POKUPKI

knopkaPokupki.Activated:Connect(function()
    if zanyato then
        return
    end

    zanyato = true
    knopkaPokupki.Active = false
    knopkaPokupki.Text = "Покупка..."

    kupitRyvok:FireServer()

    task.wait(0.5)
    knopkaPokupki.Text = TEKST_POKUPKI
    knopkaPokupki.Active = true
    zanyato = false
end)

uvedomlenie.OnClientEvent:Connect(function(soobshchenie: string)
    pokazat(soobshchenie)
end)
