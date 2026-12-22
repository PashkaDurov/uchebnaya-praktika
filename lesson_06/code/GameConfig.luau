--!strict
local nastroyki = {}

nastroyki.TSENA_PODBORA = 10
nastroyki.ZADERZHKA_SMENY_TSVETA = 0.25
nastroyki.MAKS_MONET = 9999

function nastroyki.formatCoins(kolichestvo: number): string
    return "Монеты: " .. tostring(kolichestvo)
end

function nastroyki.isValidColor(tsvet: Color3): boolean
    return tsvet.R >= 0 and tsvet.R <= 1
end

return nastroyki
