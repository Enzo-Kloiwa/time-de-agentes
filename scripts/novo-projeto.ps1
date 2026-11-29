# Cria um projeto novo completo em C:\dev\<nome> a partir do modelo do time.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\dev\_time\scripts\novo-projeto.ps1 -Nome loja-doces
# Depois, no Maestri (o Orquestrador faz isso sozinho):
#   maestri workspace create "Loja Doces" --dir C:\dev\loja-doces --from "Time de Agentes"
param([Parameter(Mandatory = $true)][string]$Nome)

$ErrorActionPreference = 'Stop'
$time = 'C:\dev\_time'; $cofre = 'C:\dev\cofre'
$utf8 = New-Object System.Text.UTF8Encoding $false
$slug = ($Nome.ToLower() -replace '[^a-z0-9-]', '-' -replace '-+', '-').Trim('-')
if (-not $slug) { Write-Error 'Nome invalido'; exit 1 }
$raiz = "C:\dev\$slug"
if (Test-Path -LiteralPath $raiz) { Write-Error "$raiz ja existe"; exit 1 }

# Cerebro do projeto (raiz do workspace, fora do Git)
New-Item -ItemType Directory -Force -Path $raiz | Out-Null
Get-ChildItem -LiteralPath (Join-Path $time 'modelo') -Force | Copy-Item -Destination $raiz -Recurse -Force
New-Item -ItemType Directory -Force -Path (Join-Path $raiz '.claude') | Out-Null
Move-Item -LiteralPath (Join-Path $raiz 'claude-settings.json') -Destination (Join-Path $raiz '.claude\settings.json') -Force
foreach ($f in Get-ChildItem -LiteralPath $raiz -Filter *.md -File) {
    $t = (Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8) -replace '\{\{PROJETO\}\}', $slug
    [IO.File]::WriteAllText($f.FullName, $t, $utf8)
}

# Repositorio + worktrees
$app = Join-Path $raiz 'app'
New-Item -ItemType Directory -Force -Path $app | Out-Null
git -C $app init -q -b main
Copy-Item -LiteralPath (Join-Path $time 'modelo-app\.gitignore') -Destination (Join-Path $app '.gitignore')
[IO.File]::WriteAllText((Join-Path $app 'README.md'), "# $slug`n`nEm construcao pelo time de agentes.`n", $utf8)
git -C $app add -A
git -C $app commit -q -m 'chore: inicio do projeto'
git -C $app worktree add -q ../app-front -b front
git -C $app worktree add -q ../app-back -b back
git -C $app worktree add -q ../app-dados -b dados

# Nota no cofre
$nota = Join-Path $cofre "Projetos\$slug.md"
if (-not (Test-Path -LiteralPath $nota)) {
    $t = (Get-Content -LiteralPath (Join-Path $cofre 'Projetos\_modelo.md') -Raw -Encoding UTF8) -replace '\{\{PROJETO\}\}', $slug -replace '\{\{DATA\}\}', (Get-Date -Format 'yyyy-MM-dd')
    [IO.File]::WriteAllText($nota, $t, $utf8)
}

Write-Host "OK: $raiz criado (cerebro, app/ main, app-front/ front, app-back/ back, app-dados/ dados, nota no cofre)."
Write-Host "Proximo: maestri workspace create `"$slug`" --dir $raiz --from `"Time de Agentes`""
