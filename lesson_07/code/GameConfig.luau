--!strict
local nastroyki = {}

nastroyki.TSENA_PODBORA = 10
nastroyki.ZADERZHKA_SMENY_TSVETA = 0.25
nastroyki.MAKS_MONET = 9999

nastroyki.TSENA_RYVKA = 50
nastroyki.SKOROST_RYVKA = 32
nastroyki.DLITELNOST_RYVKA = 5
nastroyki.PAUZA_POKUPKI = 1

function nastroyki.formatCoins(kolichestvo: number): string
    return "Монеты: " .. tostring(kolichestvo)
end

function nastroyki.isValidColor(tsvet: Color3): boolean
    return tsvet.R >= 0 and tsvet.R <= 1
end

return nastroyki
