# Libera espaco no disco C:. VOCE roda e escolhe item por item (s/n). Nada de arquivo pessoal e apagado sem voce mandar.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\dev\_time\scripts\liberar-espaco.ps1
$ErrorActionPreference = 'SilentlyContinue'
$U = $env:USERPROFILE; $L = $env:LOCALAPPDATA; $R = $env:APPDATA; $D = Join-Path $U 'Downloads'

function Tam($paths) {
    $t = 0
    foreach ($p in $paths) { if (Test-Path -LiteralPath $p) { $t += (Get-ChildItem -LiteralPath $p -Recurse -File -Force | Measure-Object Length -Sum).Sum } }
    return [math]::Round($t / 1GB, 2)
}

$itens = @(
    @{ n = 'Cache do npm (baixa de novo quando precisar)'; p = @("$L\npm-cache"); cmd = { npm cache clean --force } },
    @{ n = 'Cache de shaders da AMD (o driver recria)'; p = @("$L\AMD\DxcCache") },
    @{ n = 'Cache do Stremio (filmes/series ja vistos)'; p = @("$R\stremio\stremio-server\stremio-cache") },
    @{ n = 'Overwolf: backup de cache e despejos de erro'; p = @("$L\Overwolf\bak", "$L\Overwolf\CrashDumps") },
    @{ n = 'Instalador antigo do LM Studio'; p = @("$L\lm-studio-updater\installer.exe") },
    @{ n = 'Instaladores ja usados em Downloads (Maestri, OBS, League, CapCut, Claude, downloads incompletos)'; p = @(
            "$D\Maestri-Setup-latest.exe", "$D\OBS-Studio-33.0.1-Windows-x64-Installer.exe", "$D\Install League of Legends br.exe",
            "$D\CapCut_7698881803435655174_installer.exe", "$D\Claude Setup.exe") + @(Get-ChildItem -LiteralPath $D -Filter *.crdownload | ForEach-Object FullName) },
    @{ n = 'Arquivos temporarios do usuario'; p = @("$L\Temp") }
)

$total = 0
foreach ($i in $itens) {
    $g = Tam $i.p
    if ($g -le 0) { continue }
    $r = Read-Host ("{0} - {1} GB. Apagar? (s/n)" -f $i.n, $g)
    if ($r -eq 's') {
        if ($i.cmd) { & $i.cmd | Out-Null }
        foreach ($p in $i.p) {
            if (Test-Path -LiteralPath $p) {
                if ((Get-Item -LiteralPath $p).PSIsContainer) { Get-ChildItem -LiteralPath $p -Force | Remove-Item -Recurse -Force }
                else { Remove-Item -LiteralPath $p -Force }
            }
        }
        $total += $g; Write-Host '   apagado' -ForegroundColor Green
    }
}

Write-Host ("`nLiberado: ~{0} GB. Livre agora: {1} GB" -f [math]::Round($total, 1), [math]::Round((Get-PSDrive C).Free / 1GB, 1)) -ForegroundColor Cyan
Write-Host "`nMaiores ganhos que dependem de voce (este script NAO mexe):"
Write-Host "  - Downloads\1020.mp4 (~6 GB): mova para HD externo/nuvem ou apague."
Write-Host "  - Modelo de IA local do Chrome (~4 GB): chrome://flags -> 'Optimization Guide On Device Model' -> Disabled."
Write-Host "  - Distribuicao WSL (~6 GB): se nao usa, 'wsl --list' e 'wsl --unregister <nome>'."
Write-Host "  - Lixeira: esvazie pela area de trabalho."
