$ErrorActionPreference = 'Stop'
$proba = New-TemporaryFile
try {
    Get-Content "$PSScriptRoot/okruzhenie.luau", "$PSScriptRoot/../code/RobloxQuest/DashServer.luau", "$PSScriptRoot/ryvok.luau" | Set-Content $proba -Encoding utf8NoBOM
    luau $proba.FullName
    if ($LASTEXITCODE) { throw 'Проверка рывка не пройдена' }
} finally {
    Remove-Item -LiteralPath $proba.FullName
}
