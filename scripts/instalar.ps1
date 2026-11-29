# Instala ou atualiza o time de agentes COMPLETO.
# Uso (PowerShell):  powershell -NoProfile -ExecutionPolicy Bypass -File C:\dev\_time\scripts\instalar.ps1 [-Projeto meu-app]
# Pode rodar de novo quando quiser: faz backup antes de trocar qualquer arquivo.
param([string]$Projeto = 'meu-app')

$ErrorActionPreference = 'Continue'
$time  = 'C:\dev\_time'
$cofre = 'C:\dev\cofre'
$claudeDir = Join-Path $env:USERPROFILE '.claude'
$claude = Join-Path $env:APPDATA 'npm\claude.cmd'
if (-not (Test-Path $claude)) { $claude = 'claude' }
$utf8 = New-Object System.Text.UTF8Encoding $false
$bak = Join-Path $time ('backup\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force -Path $bak | Out-Null
function Ok($m) { Write-Host "  [OK] $m" -ForegroundColor Green }
function Av($m) { Write-Host "  [!!] $m" -ForegroundColor Yellow }
function Passo($m) { Write-Host "`n== $m" -ForegroundColor Cyan }

# ---------------------------------------------------------------- 1
Passo '1/7 Agentes -> %USERPROFILE%\.claude\agents'
$ag = Join-Path $claudeDir 'agents'
New-Item -ItemType Directory -Force -Path $ag | Out-Null
Get-ChildItem -LiteralPath $ag -Filter *.md | Copy-Item -Destination $bak
Copy-Item -Path (Join-Path $time 'agentes\*.md') -Destination $ag -Force
foreach ($a in (Get-ChildItem -LiteralPath (Join-Path $time 'agentes') -Filter *.md)) { Ok ('agente ' + $a.BaseName) }

# ---------------------------------------------------------------- 2
Passo '2/7 Hooks do cofre + confirmacao em git push (settings do usuario)'
$sf = Join-Path $claudeDir 'settings.json'
$s = $null
if (Test-Path -LiteralPath $sf) {
    Copy-Item -LiteralPath $sf -Destination $bak
    try { $s = Get-Content -LiteralPath $sf -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $s = $null }
}
if (-not $s) { $s = New-Object psobject }

$recall  = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:/dev/cofre/.hooks/recall.ps1'
$capture = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:/dev/cofre/.hooks/capture.ps1'
if (-not ($s.PSObject.Properties.Name -contains 'hooks')) { $s | Add-Member -NotePropertyName hooks -NotePropertyValue (New-Object psobject) }
foreach ($par in @(@('UserPromptSubmit', $recall), @('Stop', $capture))) {
    $evento = $par[0]; $cmd = $par[1]
    $velhos = @()
    if ($s.hooks.PSObject.Properties.Name -contains $evento) {
        $velhos = @($s.hooks.$evento | Where-Object { -not (($_ | ConvertTo-Json -Depth 10) -match 'cofre/\.hooks') })
        $s.hooks.PSObject.Properties.Remove($evento)
    }
    $novo = [pscustomobject]@{ hooks = [object[]]@([pscustomobject]@{ type = 'command'; command = $cmd; timeout = 20 }) }
    $s.hooks | Add-Member -NotePropertyName $evento -NotePropertyValue ([object[]](@($velhos) + @($novo)))
}
if (-not ($s.PSObject.Properties.Name -contains 'permissions')) { $s | Add-Member -NotePropertyName permissions -NotePropertyValue (New-Object psobject) }
$ask = @()
if ($s.permissions.PSObject.Properties.Name -contains 'ask') { $ask = @($s.permissions.ask); $s.permissions.PSObject.Properties.Remove('ask') }
$ask = [object[]]@(@($ask) + 'Bash(git push:*)' | Select-Object -Unique)
$s.permissions | Add-Member -NotePropertyName ask -NotePropertyValue $ask
$dirs = @()
if ($s.permissions.PSObject.Properties.Name -contains 'additionalDirectories') { $dirs = @($s.permissions.additionalDirectories); $s.permissions.PSObject.Properties.Remove('additionalDirectories') }
$dirs = [object[]]@(@($dirs) + 'C:/dev/cofre' + 'C:/dev/_time' | Select-Object -Unique)
$s.permissions | Add-Member -NotePropertyName additionalDirectories -NotePropertyValue $dirs

$json = $s | ConvertTo-Json -Depth 20
try {
    $null = $json | ConvertFrom-Json
    [IO.File]::WriteAllText($sf, $json, $utf8)
    Ok 'hooks recall/capture, confirmacao de git push e acesso ao cofre e ao _time gravados'
} catch { Av 'JSON invalido, settings.json NAO alterado' }

# ---------------------------------------------------------------- 3
Passo '3/7 Plugin frontend-design (oficial da Anthropic)'
$lista = (& $claude plugin list 2>&1 | Out-String)
if ($lista -match 'frontend-design') { Ok 'ja instalado' }
else {
    & $claude plugin install frontend-design@claude-plugins-official 2>&1 | Out-Host
    if ((& $claude plugin list 2>&1 | Out-String) -match 'frontend-design') { Ok 'frontend-design instalado' } else { Av 'nao instalou; os agentes seguem sem a skill' }
}

# ---------------------------------------------------------------- 4
Passo '4/7 MCP Context7 (documentacao atualizada, remoto, nao ocupa disco)'
$mcp = (& $claude mcp list 2>&1 | Out-String)
if ($mcp -match 'context7') { Ok 'ja configurado' }
else {
    & $claude mcp add -s user --transport http context7 https://mcp.context7.com/mcp 2>&1 | Out-Host
    if ((& $claude mcp list 2>&1 | Out-String) -match 'context7') { Ok 'context7 adicionado' } else { Av 'context7 nao entrou' }
}

# ---------------------------------------------------------------- 5
Passo '5/7 Cofre em C:\dev\cofre (Git)'
foreach ($p in 'Projetos','Padroes','Stack','Decisoes','Erros','Sessoes','00-Indice','.hooks') { New-Item -ItemType Directory -Force -Path (Join-Path $cofre $p) | Out-Null }
if (-not (Test-Path -LiteralPath (Join-Path $cofre '.git'))) {
    git -C $cofre init -b main 2>&1 | Out-Null
    if (-not (git config --global user.name)) { git -C $cofre config user.name 'Cofre' }
    if (-not (git config --global user.email)) { git -C $cofre config user.email 'cofre@local.invalid' }
}
git -C $cofre add -A 2>&1 | Out-Null
git -C $cofre commit -q -m 'cofre: instalacao do time de agentes' 2>&1 | Out-Null
Ok ('cofre versionado: ' + ((git -C $cofre log --oneline -1) -join ''))

# ---------------------------------------------------------------- 6
Passo '6/7 Prompts prontos no Maestri (digite $ no chat do terminal)'
$mp = Join-Path $env:USERPROFILE '.maestri\prompts'
if (Test-Path -LiteralPath $mp) {
    Copy-Item -Path (Join-Path $time 'prompts\*') -Destination $mp -Recurse -Force
    foreach ($d in (Get-ChildItem -LiteralPath (Join-Path $time 'prompts') -Directory)) { Ok ('prompt ' + $d.Name) }
} else { Av 'pasta de prompts do Maestri nao encontrada' }

# ---------------------------------------------------------------- 7
Passo "7/7 Projeto C:\dev\$Projeto"
$raiz = "C:\dev\$Projeto"
if (Test-Path -LiteralPath $raiz) {
    $modelo = Join-Path $time 'modelo'
    foreach ($f in 'CLAUDE.md','SPEC.md','TASKS.md','DESIGN.md','CHANGELOG.md','BRIEFING.md','ROADMAP.md','CONTEUDO.md') {
        $alvo = Join-Path $raiz $f
        $trocar = $false
        if (-not (Test-Path -LiteralPath $alvo)) { $trocar = $true }
        else {
            $txt = Get-Content -LiteralPath $alvo -Raw -Encoding UTF8
            # So troca CLAUDE.md e TASKS.md enquanto ainda sao esqueleto (sem projeto definido / sem tarefas).
            if ($f -eq 'CLAUDE.md' -and $txt -match '- Objetivo: a definir') { $trocar = $true }
            if ($f -eq 'TASKS.md' -and -not ($txt -match '\|\s*T-\d{3}\s*\|')) { $trocar = $true }
            if ($trocar) { Copy-Item -LiteralPath $alvo -Destination (Join-Path $bak ("$Projeto-" + $f)) }
        }
        if ($trocar) {
            $novo = (Get-Content -LiteralPath (Join-Path $modelo $f) -Raw -Encoding UTF8) -replace '\{\{PROJETO\}\}', $Projeto
            [IO.File]::WriteAllText($alvo, $novo, $utf8); Ok "$f (modelo novo)"
        } else { Ok "$f mantido (ja tem conteudo do projeto)" }
    }
    $appGit = Join-Path $raiz 'app\.git'
    if ((Test-Path -LiteralPath $appGit) -and -not (Test-Path -LiteralPath (Join-Path $raiz 'app-dados'))) {
        $temBranch = git -C (Join-Path $raiz 'app') branch --list dados
        if ($temBranch) { git -C (Join-Path $raiz 'app') worktree add -q ../app-dados dados 2>&1 | Out-Null }
        else { git -C (Join-Path $raiz 'app') worktree add -q ../app-dados -b dados 2>&1 | Out-Null }
        if (Test-Path -LiteralPath (Join-Path $raiz 'app-dados')) { Ok 'worktree app-dados (branch dados)' } else { Av 'nao criou app-dados' }
    }
    New-Item -ItemType Directory -Force -Path (Join-Path $raiz '.claude'), (Join-Path $raiz 'handoffs'), (Join-Path $raiz 'referencias') | Out-Null
    if (Test-Path -LiteralPath (Join-Path $raiz '.claude\settings.json')) { Copy-Item -LiteralPath (Join-Path $raiz '.claude\settings.json') -Destination (Join-Path $bak "$Projeto-settings.json") }
    Copy-Item -LiteralPath (Join-Path $modelo 'claude-settings.json') -Destination (Join-Path $raiz '.claude\settings.json') -Force
    Copy-Item -LiteralPath (Join-Path $modelo 'handoffs\LEIA.md') -Destination (Join-Path $raiz 'handoffs\LEIA.md') -Force
    Copy-Item -LiteralPath (Join-Path $modelo 'referencias\LEIA.md') -Destination (Join-Path $raiz 'referencias\LEIA.md') -Force
    Ok '.claude\settings.json (agente padrao + timeouts longos), handoffs\, referencias\'
    $nota = Join-Path $cofre "Projetos\$Projeto.md"
    if (-not (Test-Path -LiteralPath $nota)) {
        $t = (Get-Content -LiteralPath (Join-Path $cofre 'Projetos\_modelo.md') -Raw -Encoding UTF8) -replace '\{\{PROJETO\}\}', $Projeto -replace '\{\{DATA\}\}', (Get-Date -Format 'yyyy-MM-dd')
        [IO.File]::WriteAllText($nota, $t, $utf8); Ok "nota do cofre Projetos\$Projeto.md"
    }
} else { Av "C:\dev\$Projeto nao existe (use scripts\novo-projeto.ps1)" }

# Guarda arquivos de diagnostico da montagem.
$diag = Join-Path $time 'backup\diagnostico'
New-Item -ItemType Directory -Force -Path $diag | Out-Null
Get-ChildItem -LiteralPath 'C:\dev' -Filter '_*.txt' -File | Move-Item -Destination $diag -Force

$livre = [math]::Round((Get-PSDrive C).Free / 1GB, 1)
Write-Host "`n== Pronto. Backup em $bak" -ForegroundColor Cyan
if ($livre -lt 5) { Av "Disco C: com $livre GB livres. Rode C:\dev\_time\scripts\liberar-espaco.ps1 antes de projetos com npm install." } else { Ok "Disco C: $livre GB livres" }
Write-Host '   Reinicie os terminais no Maestri (botao de reiniciar em cada um) para carregarem os agentes novos.'
