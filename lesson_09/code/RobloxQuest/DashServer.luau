--!nonstrict
local sklad = game:GetService("ReplicatedStorage")
local igroki = game:GetService("Players")
local ryvok = sklad:WaitForChild("RequestDash")
local proverka = sklad:WaitForChild("DashReady")
local vremya, zaprosy, popytki = {}, {}, {}

local function dostupen(igrok)
    local telo = igrok.Character
    local gumanoid = telo and telo:FindFirstChildOfClass("Humanoid")
    local koren = telo and telo:FindFirstChild("HumanoidRootPart")
    if not gumanoid or not koren or not koren:IsA("BasePart") then return nil end
    if gumanoid.Health <= 0 or gumanoid.Sit or koren.Anchored or gumanoid.FloorMaterial == Enum.Material.Air then return nil end
    if os.clock() - (vremya[igrok.UserId] or -math.huge) < 1 then return nil end
    return koren
end

proverka.OnServerInvoke = function(igrok, ...)
    local id = igrok.UserId
    if os.clock() - (zaprosy[id] or -math.huge) < 0.15 then return false end
    zaprosy[id] = os.clock()
    return select("#", ...) == 0 and dostupen(igrok) ~= nil
end

ryvok.OnServerEvent:Connect(function(igrok, ...)
    local id = igrok.UserId
    if os.clock() - (popytki[id] or -math.huge) < 0.1 then return end
    popytki[id] = os.clock()
    local koren = dostupen(igrok)
    if select("#", ...) ~= 0 or not koren then
        print("DashServer", igrok.Name, "отказ")
        ryvok:FireClient(igrok, false)
        return
    end
    vremya[id] = os.clock()
    local napravlenie = koren.CFrame.LookVector * Vector3.new(1,0,1)
    koren:ApplyImpulse(napravlenie * koren.AssemblyMass * 48)
    ryvok:FireClient(igrok, true)
    print("DashServer", igrok.Name, "рывок")
end)
igroki.PlayerRemoving:Connect(function(igrok)
    local id = igrok.UserId
    vremya[id], zaprosy[id], popytki[id] = nil, nil, nil
end)
