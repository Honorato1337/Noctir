param(
    [Parameter(Mandatory=$true)][string]$GodotConsole,
    [string]$Version = ''
)
$ErrorActionPreference = 'Stop'
$projectRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
if ([string]::IsNullOrEmpty($Version)) {
    $config = [IO.File]::ReadAllText((Join-Path $projectRoot 'project.godot'))
    $Version = [regex]::Match($config,'(?m)^config/version="([^"]+)"').Groups[1].Value
}
if ($Version -notmatch '^[0-9][A-Za-z0-9._-]*$') { throw 'Invalid playtest version' }
$template = Join-Path $projectRoot '.godot/export-tools/templates/windows_release_x86_64.exe'
if (-not (Test-Path -LiteralPath $template)) { throw 'Run tools/fetch_windows_template.ps1 first.' }
$presetsPath = Join-Path $projectRoot 'export_presets.cfg'
$originalPresets = [IO.File]::ReadAllText($presetsPath)
$exportDirectory = Join-Path $projectRoot "builds/playtest-$Version"
[void][IO.Directory]::CreateDirectory($exportDirectory)
[void][IO.Directory]::CreateDirectory((Join-Path $projectRoot 'tmp/windows-export/appdata'))
[void][IO.Directory]::CreateDirectory((Join-Path $projectRoot 'tmp/windows-export/localdata'))
$previousAppData = $env:APPDATA
$previousLocalData = $env:LOCALAPPDATA
try {
    # A temporary preset override keeps machine-specific paths out of the repo.
    $replacement = 'custom_template/release="'+$template.Replace('\','/')+'"'
    $patched = [regex]::Replace($originalPresets,'(?s)(\[preset\.1\.options\].*?)custom_template/release="[^"]*"', { param($match) $match.Groups[1].Value+$replacement })
    [IO.File]::WriteAllText($presetsPath,$patched,[Text.UTF8Encoding]::new($false))
    $env:APPDATA = Join-Path $projectRoot 'tmp/windows-export/appdata'
    $env:LOCALAPPDATA = Join-Path $projectRoot 'tmp/windows-export/localdata'
    & $GodotConsole --headless --path $projectRoot --export-release 'Windows Desktop' (Join-Path $exportDirectory 'OneMoreOrbit.exe') --log-file (Join-Path $exportDirectory 'export.log')
    if ($LASTEXITCODE -ne 0) { throw "Godot export failed: $LASTEXITCODE" }
    if (-not (Test-Path -LiteralPath (Join-Path $exportDirectory 'OneMoreOrbit.exe'))) { throw 'Export did not produce an executable' }
    Write-Output "Windows playtest: $exportDirectory"
} finally {
    [IO.File]::WriteAllText($presetsPath,$originalPresets,[Text.UTF8Encoding]::new($false))
    $env:APPDATA = $previousAppData
    $env:LOCALAPPDATA = $previousLocalData
}
