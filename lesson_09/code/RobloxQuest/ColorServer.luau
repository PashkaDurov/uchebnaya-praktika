--!nonstrict
local igroki = game:GetService("Players")
local obshcheeKhranilishche = game:GetService("ReplicatedStorage")
local mir = game:GetService("Workspace")

local smenaTsveta = obshcheeKhranilishche:WaitForChild("ChangeColor") :: RemoteEvent
local tsvetnoyBlok = mir:WaitForChild("ColorBlock") :: BasePart
local nastroyki = require(obshcheeKhranilishche:WaitForChild("GameConfig")) :: any

local tsveta: { Color3 } = {
    Color3.fromRGB(239, 68, 68),
    Color3.fromRGB(34, 197, 94),
    Color3.fromRGB(59, 130, 246),
    Color3.fromRGB(168, 85, 247),
}

local nomerTsveta = 1
local posledneeNazhatie: { [Player]: number } = {}

smenaTsveta.OnServerEvent:Connect(function(igrok: Player)
    local seychas = os.clock()
    local predydushchee = posledneeNazhatie[igrok]
    if predydushchee and seychas - predydushchee < nastroyki.ZADERZHKA_SMENY_TSVETA then
        return
    end
    posledneeNazhatie[igrok] = seychas

    nomerTsveta = nomerTsveta % #tsveta + 1
    tsvetnoyBlok.Color = tsveta[nomerTsveta]
    print(igrok.Name, "переключил цвет; индекс:", nomerTsveta)
end)

igroki.PlayerRemoving:Connect(function(igrok: Player)
    posledneeNazhatie[igrok] = nil
end)
