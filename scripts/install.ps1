param(
    [string]$WorkspacePath = $(if ($env:RBX_HOME) { $env:RBX_HOME } else { Join-Path $HOME "RobloxStories" }),
    [string]$SkillPath = (Join-Path $HOME ".claude\skills\robmotion-skill"),
    [switch]$SkipSkillInstall,
    [switch]$SkipPythonSetup
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$kitSource = Join-Path $repoRoot "kit"
$skillSource = Join-Path $repoRoot "skills\robmotion-skill"
$WorkspacePath = [System.IO.Path]::GetFullPath($WorkspacePath)
$SkillPath = [System.IO.Path]::GetFullPath($SkillPath)

function Copy-RepositoryTree {
    param(
        [string]$Source,
        [string]$Destination,
        [string[]]$ExcludedDirectories = @(),
        [string[]]$ExcludedFiles = @()
    )

    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    $arguments = @($Source, $Destination, "/E", "/COPY:DAT", "/DCOPY:DAT", "/R:2", "/W:1")
    if ($ExcludedDirectories.Count -gt 0) {
        $arguments += "/XD"
        $arguments += $ExcludedDirectories
    }
    if ($ExcludedFiles.Count -gt 0) {
        $arguments += "/XF"
        $arguments += $ExcludedFiles
    }

    & robocopy @arguments | Out-Null
    if ($LASTEXITCODE -ge 8) {
        throw "robocopy failed with exit code $LASTEXITCODE while copying '$Source'."
    }
}

if (-not (Test-Path -LiteralPath $kitSource -PathType Container)) {
    throw "Toolkit folder not found: $kitSource"
}

$workspaceTemp = Join-Path $HOME "RobloxStories_tmp"
$workspaceMusic = Join-Path $WorkspacePath "assets\music"
New-Item -ItemType Directory -Force -Path $WorkspacePath, $workspaceTemp,
    (Join-Path $WorkspacePath "videos"), $workspaceMusic | Out-Null

$excludedDirectories = @(
    (Join-Path $kitSource ".venv"),
    (Join-Path $kitSource "assets\music")
)
$excludedDirectories += Get-ChildItem -LiteralPath $kitSource -Directory -Recurse -Filter "__pycache__" |
    ForEach-Object { $_.FullName }
Copy-RepositoryTree -Source $kitSource -Destination $WorkspacePath `
    -ExcludedDirectories $excludedDirectories -ExcludedFiles @(".env", "config.json", "*.pyc")

$envPath = Join-Path $WorkspacePath ".env"
if (-not (Test-Path -LiteralPath $envPath)) {
    Copy-Item -LiteralPath (Join-Path $kitSource ".env.example") -Destination $envPath
}

$configPath = Join-Path $WorkspacePath "config.json"
if (-not (Test-Path -LiteralPath $configPath)) {
    Copy-Item -LiteralPath (Join-Path $kitSource "config.example.json") -Destination $configPath
}

if (-not $SkipSkillInstall) {
    Copy-RepositoryTree -Source $skillSource -Destination $SkillPath
}

$ensureTools = Join-Path $skillSource "scripts\ensure-tools.ps1"
$ensureParameters = @{ WorkspacePath = $WorkspacePath }
if ($SkipPythonSetup) {
    $ensureParameters.SkipPythonSetup = $true
}
& $ensureTools @ensureParameters
if (-not $?) {
    throw "RobMotion prerequisite setup failed. Review the error above and rerun the installer."
}

Write-Output ""
Write-Output "RobMotion toolkit installed at: $WorkspacePath"
if (-not $SkipSkillInstall) {
    Write-Output "Claude Code skill installed at: $SkillPath"
}
Write-Output "Configure ELEVENLABS_API_KEY in $envPath before generating speech or SFX. The key is never read or displayed by this installer."
Write-Output "Open a new Claude Code session to load the installed skill."
