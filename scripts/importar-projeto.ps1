# Importa um projeto existente (pasta ou arquivo .html) para o workspace do time.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File C:\dev\_time\scripts\importar-projeto.ps1 -Origem "C:\caminho\do\projeto" [-Destino C:\dev\meu-app]
# O original NAO e alterado: o time trabalha na copia em <Destino>\app.
param(
    [Parameter(Mandatory = $true)][string]$Origem,
    [string]$Destino = (Get-Location).Path
)

$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding $false
function Falha($m) { Write-Host "ERRO: $m" -ForegroundColor Red; exit 1 }

if (-not (Test-Path -LiteralPath $Origem)) { Falha "origem nao encontrada: $Origem" }
$Destino = (Resolve-Path -LiteralPath $Destino).Path
if (-not (Test-Path -LiteralPath (Join-Path $Destino 'SPEC.md'))) { Falha "$Destino nao e um workspace do time (falta SPEC.md)" }
$app = Join-Path $Destino 'app'
if (-not (Test-Path -LiteralPath (Join-Path $app '.git'))) { Falha "$app nao e um repositorio Git" }
$n = [int](git -C $app rev-list --count HEAD)
if ($n -gt 1) { Falha "app/ ja tem $n commits (projeto em uso). Use 'projeto novo' e importe no projeto novo." }

$excluir = @('node_modules', '.venv', 'venv', 'env', '__pycache__', 'dist', 'build', '.next', '.nuxt', '.git', '.vercel', '.netlify', '.cache', 'coverage', '.pytest_cache', '.mypy_cache')
$item = Get-Item -LiteralPath $Origem

if ($item.PSIsContainer) {
    $base = $item.FullName.TrimEnd('\')
    $arquivos = @(Get-ChildItem -LiteralPath $base -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object {
        $rel = $_.FullName.Substring($base.Length)
        -not ($excluir | Where-Object { $rel -match ('[\\/]' + [regex]::Escape($_) + '([\\/]|$)') })
    })
    $mb = [math]::Round((($arquivos | Measure-Object Length -Sum).Sum) / 1MB, 1)
    if ($mb -gt 500) { Falha "origem tem $mb MB mesmo sem node_modules e builds. Limite: 500 MB." }
    robocopy $base $app /E /XD $excluir /XF '*.pyc' /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { Falha "robocopy falhou (codigo $LASTEXITCODE)" }
    $desc = "pasta $base ($($arquivos.Count) arquivos, $mb MB)"
} else {
    $ext = $item.Extension.ToLower()
    if ($ext -eq '.html' -or $ext -eq '.htm') {
        Copy-Item -LiteralPath $item.FullName -Destination (Join-Path $app 'index.html') -Force
        $irma = Join-Path $item.DirectoryName ($item.BaseName + '_files')
        if (Test-Path -LiteralPath $irma) { Copy-Item -LiteralPath $irma -Destination (Join-Path $app ($item.BaseName + '_files')) -Recurse -Force }
        $desc = "arquivo $($item.FullName) (virou app\index.html)"
    } else {
        Copy-Item -LiteralPath $item.FullName -Destination $app -Force
        $desc = "arquivo $($item.FullName)"
    }
}

# .gitignore: garante as regras do time (sem apagar as do projeto)
$gi = Join-Path $app '.gitignore'
$modelo = Get-Content -LiteralPath 'C:\dev\_time\modelo-app\.gitignore' -Encoding UTF8
$atual = @()
if (Test-Path -LiteralPath $gi) { $atual = @(Get-Content -LiteralPath $gi -Encoding UTF8) }
$faltam = @($modelo | Where-Object { $_ -and -not $_.StartsWith('#') -and ($atual -notcontains $_) })
if ($faltam.Count -gt 0) { [IO.File]::AppendAllText($gi, "`n# regras do time de agentes`n" + ($faltam -join "`n") + "`n", $utf8) }

# Commit na main (nunca versiona .env)
git -C $app add -A
$envs = @(git -C $app ls-files | Where-Object { $_ -match '(^|/)\.env(\..+)?$' -and $_ -notmatch '\.env\.example$' })
foreach ($e in $envs) { git -C $app rm --cached -q -- $e }
$nome = ($item.Name -replace '[^\x20-\x7E]', '_')
git -C $app commit -q -m "chore: importa projeto ($nome)"

# Sincroniza os worktrees
foreach ($wt in 'app-front', 'app-back', 'app-dados') {
    $w = Join-Path $Destino $wt
    if (Test-Path -LiteralPath (Join-Path $w '.git')) { git -C $w merge -q main 2>&1 | Out-Null }
}

# A linha do CHANGELOG fica com o Orquestrador (evita registro duplicado).

$qtd = @(git -C $app ls-files).Count
Write-Host "OK: importado $desc"
Write-Host "   $qtd arquivos versionados em $app"
Write-Host "   commit: $((git -C $app log --oneline -1) -join '')"
if ($envs.Count -gt 0) { Write-Host "   .env copiado mas fora do Git (segredos ficam so no seu PC)" }
Write-Host "   O original nao foi alterado."
