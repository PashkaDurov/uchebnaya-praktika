--!nonstrict
local sklad = game:GetService("ReplicatedStorage")
local igrok = game:GetService("Players").LocalPlayer
local vvod = game:GetService("UserInputService")
local ryvok = sklad:WaitForChild("RequestDash")
local proverka = sklad:WaitForChild("DashReady")
local panel = igrok:WaitForChild("PlayerGui"):WaitForChild("HUD")
local knopka = Instance.new("TextButton")
knopka.Name = "Dash"
knopka.BackgroundColor3 = Color3.fromRGB(41, 58, 103)
knopka.TextColor3 = Color3.new(1,1,1)
knopka.TextSize = 17
knopka.Size = UDim2.fromOffset(168,42)
knopka.AnchorPoint = Vector2.new(0,1)
knopka.Position = UDim2.new(0,20,1,-24)
knopka.Parent = panel
local nazvanie = "Шаг вперёд [Q]"
knopka.Text = nazvanie
local nomer = 0
local zanyato = false

local function otvet(tekst)
    nomer += 1
    local metka = nomer
    knopka.Text = tekst
    knopka.BackgroundColor3 = Color3.fromRGB(41, 58, 103)
    task.delay(0.65, function()
        if metka == nomer then
            zanyato = false
            knopka.Text = nazvanie
        end
    end)
end

local function zapros()
    if zanyato then return end
    zanyato = true
    nomer += 1
    local metka = nomer
    knopka.Text = "Проверка..."
    task.delay(2, function()
        if nomer == metka then otvet("Нет ответа") end
    end)
    local uspeh, gotovo = pcall(function() return proverka:InvokeServer() end)
    if nomer ~= metka then return end
    if not uspeh then otvet("Ошибка связи") return end
    if gotovo ~= true then otvet("Пока нельзя") return end
    ryvok:FireServer()
end

ryvok.OnClientEvent:Connect(function(prinyato)
    print("DashClient", igrok.Name, prinyato)
    otvet(prinyato and "Вперёд!" or "Пока нельзя")
    if prinyato then
        knopka.BackgroundColor3 = Color3.fromRGB(24,160,119)
        task.delay(0.2,function() knopka.BackgroundColor3 = Color3.fromRGB(41,58,103) end)
    end
end)
knopka.Activated:Connect(zapros)
vvod.InputBegan:Connect(function(sobytie, obrabotano)
    if not obrabotano and sobytie.KeyCode == Enum.KeyCode.Q then zapros() end
end)
