<#
.SYNOPSIS
    Ponte automática Antigravity -> Codex (Opção 2: Git como Caixa de Correio).
    Puxa a main, descobre a próxima TASK do docs/HANDOFF_AGENTES.md, cria a branch,
    escolhe o nível de raciocínio recomendado (low/medium/high) e dispara o Codex
    (ou copia o prompt curto para a área de transferência se você usar o Codex Desktop/IDE).

.EXAMPLE
    .\tools\codex_next.ps1
    .\tools\codex_next.ps1 -TaskId TASK-002
    .\tools\codex_next.ps1 -CopyOnly
#>

param(
    [string]$TaskId = "",
    [switch]$CopyOnly
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $RepoRoot

Write-Host "==> [1/4] Sincronizando com origin/main..." -ForegroundColor Cyan
git fetch origin --prune

$dirty = git status --porcelain
if ($dirty) {
    Write-Warning "Há alterações locais não commitadas. Faça commit ou stash antes de trocar de tarefa."
    git status -sb
    exit 1
}

git checkout main | Out-Null
git pull --ff-only origin main | Out-Null

$HandoffPath = Join-Path $RepoRoot "docs\HANDOFF_AGENTES.md"
if (-not (Test-Path $HandoffPath)) {
    Write-Error "Arquivo docs/HANDOFF_AGENTES.md não encontrado."
    exit 1
}

$content = Get-Content $HandoffPath -Raw -Encoding UTF8

# Extrai a seção BACKLOG PRIORIZADO
if ($content -notmatch "(?s)## BACKLOG PRIORIZADO\r?\n(.+?)(\r?\n---\r?\n|\z)") {
    Write-Host "Nenhuma tarefa pendente encontrada em BACKLOG PRIORIZADO!" -ForegroundColor Green
    exit 0
}

$backlog = $Matches[1]

if ([string]::IsNullOrWhiteSpace($TaskId)) {
    if ($backlog -match "### `(TASK-\d+)` — ([^\r\n]+)") {
        $TaskId = $Matches[1]
        $TaskTitle = $Matches[2].Trim()
    } else {
        Write-Host "Nenhuma TASK-XXX encontrada no BACKLOG PRIORIZADO." -ForegroundColor Yellow
        exit 0
    }
} else {
    if ($backlog -match "### `($TaskId)` — ([^\r\n]+)") {
        $TaskTitle = $Matches[2].Trim()
    } else {
        Write-Error "Tarefa $TaskId não encontrada na seção BACKLOG PRIORIZADO de docs/HANDOFF_AGENTES.md."
        exit 1
    }
}

# Extrai o bloco da tarefa específica
$taskPattern = "(?s)### `$TaskId` — [^\r\n]+\r?\n(.+?)(?=\r?\n### `TASK-|\z)"
$taskBody = ""
if ($backlog -match $taskPattern) {
    $taskBody = $Matches[1].Trim()
}

# Detecta branch sugerida e nível de esforço recomendado
$Branch = "codex/$($TaskId.ToLower())"
if ($taskBody -match "Branch(?: sugerida)?:\s*`([^`]+)`") {
    $Branch = $Matches[1].Trim()
}

$Effort = "medium"
if ($taskBody -match "\b(high|medium|low)\b") {
    $Effort = $Matches[1].ToLower()
}

$ModelLabel = if ($taskBody -match "Mini") { "Mini" } else { "Principal" }

Write-Host "==> [2/4] Próxima tarefa detectada no HANDOFF_AGENTES.md:" -ForegroundColor Cyan
Write-Host "    ID     : $TaskId — $TaskTitle" -ForegroundColor White
Write-Host "    Branch : $Branch" -ForegroundColor Green
Write-Host "    Modelo : Codex $ModelLabel (reasoning: $Effort)" -ForegroundColor Yellow

Write-Host "==> [3/4] Preparando branch '$Branch' a partir de main..." -ForegroundColor Cyan
git checkout -B $Branch main | Out-Null

$AutoPrompt = @"
Leia AGENTS.md, docs/HANDOFF_AGENTES.md e docs/LORE.md.
Você já está na branch '$Branch' atualizada a partir da main.
Execute integralmente a $TaskId ($TaskTitle) especificada em docs/HANDOFF_AGENTES.md:
1. Implemente todo o escopo e critérios de aceite da $TaskId respeitando as regras imutáveis do AGENTS.md (sem inflar scripts/core/game.gd, preservando sprites e fontes).
2. Execute e aprove a suíte obrigatória no Godot 4.7.2 Standard headless (smoke.gd, station.gd, station_expansion.gd, performance_budget.gd) e todas as regressões da área alterada.
3. Mova a $TaskId para EM REVISÃO em docs/HANDOFF_AGENTES.md preenchendo o bloco [HANDOFF].
4. Faça git add, git commit descritivo em português e git push -u origin $Branch.
"@

# Copia para o clipboard do Windows por conveniência
try {
    Set-Clipboard -Value $AutoPrompt
    $copied = $true
} catch {
    $copied = $false
}

$codexCmd = Get-Command codex -ErrorAction SilentlyContinue

Write-Host "==> [4/4] Disparo do Codex..." -ForegroundColor Cyan
if (-not $CopyOnly -and $null -ne $codexCmd) {
    Write-Host "    Iniciando Codex CLI com reasoning_effort=$Effort..." -ForegroundColor Green
    & codex -c "model_reasoning_effort=`"$Effort`"" $AutoPrompt
} else {
    if ($copied) {
        Write-Host "    Prompt automático já foi COPIADO para sua área de transferência (Ctrl+V)!" -ForegroundColor Green
    }
    Write-Host ""
    Write-Host "Abra o Codex ($ModelLabel / $Effort) e dê apenas Ctrl+V (ou cole a linha curta abaixo):" -ForegroundColor Yellow
    Write-Host "--------------------------------------------------------------------------------"
    Write-Host "Execute a $TaskId de docs/HANDOFF_AGENTES.md na branch atual ($Branch), valide em godot --headless, atualize o HANDOFF para EM REVISÃO e dê git push -u origin $Branch." -ForegroundColor White
    Write-Host "--------------------------------------------------------------------------------"
}
