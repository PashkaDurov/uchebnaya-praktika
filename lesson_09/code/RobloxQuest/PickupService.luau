--!nonstrict
local igroki = game:GetService("Players")
local mir = game:GetService("Workspace")
local obshcheeKhranilishche = game:GetService("ReplicatedStorage")

local nastroyki = require(obshcheeKhranilishche:WaitForChild("GameConfig")) :: any
local papkaMonet = mir:WaitForChild("Coins")

local function podklyuchitMonetu(moneta: BasePart)
    local sobrana = false

    moneta.Touched:Connect(function(detal: BasePart)
        if sobrana then
            return
        end

        local personazh = detal.Parent
        if not personazh then
            return
        end

        local igrok = igroki:GetPlayerFromCharacter(personazh)
        if not igrok then
            return
        end

        local statistika = igrok:FindFirstChild("leaderstats")
        local monety = statistika and statistika:FindFirstChild("Coins")
        local schet = statistika and statistika:FindFirstChild("Score")
        if not monety then
            return
        end

        sobrana = true
        monety.Value = math.min(monety.Value + nastroyki.TSENA_PODBORA, nastroyki.MAKS_MONET)
        if schet then
            schet.Value += 1
        end

        moneta:Destroy()
        print(igrok.Name, "собрал монету; всего:", monety.Value)
    end)
end

for _, obekt in papkaMonet:GetChildren() do
    if obekt:IsA("BasePart") then
        podklyuchitMonetu(obekt)
    end
end
