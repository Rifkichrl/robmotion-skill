param(
    [string]$WorkspacePath = $(if ($env:RBX_HOME) { $env:RBX_HOME } else { Join-Path $HOME "RobloxStories" }),
    [switch]$SkipPythonSetup
)

$ErrorActionPreference = "Stop"
$WorkspacePath = [System.IO.Path]::GetFullPath($WorkspacePath)

function Invoke-ProcessCaptured {
    param(
        [string]$FilePath,
        [string[]]$ArgumentList
    )

    $token = [guid]::NewGuid().ToString("N")
    $stdoutPath = Join-Path $env:TEMP "robmotion-$token.stdout"
    $stderrPath = Join-Path $env:TEMP "robmotion-$token.stderr"
    $quotedArguments = foreach ($argument in $ArgumentList) {
        $value = [string]$argument
        if ($value -match '[\s"]') {
            '"' + $value.Replace('"', '\"') + '"'
        } else {
            $value
        }
    }

    try {
        $process = Start-Process -FilePath $FilePath -ArgumentList ($quotedArguments -join " ") `
            -NoNewWindow -Wait -PassThru -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
        $stdout = if (Test-Path -LiteralPath $stdoutPath) { Get-Content -LiteralPath $stdoutPath -Raw } else { "" }
        $stderr = if (Test-Path -LiteralPath $stderrPath) { Get-Content -LiteralPath $stderrPath -Raw } else { "" }
        return [PSCustomObject]@{
            ExitCode = $process.ExitCode
            Output = (($stdout, $stderr | Where-Object { $_ }) -join [Environment]::NewLine).Trim()
        }
    } finally {
        Remove-Item -LiteralPath $stdoutPath, $stderrPath -Force -ErrorAction SilentlyContinue
    }
}

function Refresh-ProcessPath {
    $machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machinePath;$userPath"
}

function Install-WinGetPackage {
    param([string]$PackageId)

    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "Cannot install missing prerequisite '$PackageId': winget is unavailable. Install App Installer/winget, then rerun this check."
    }

    Write-Host "Installing missing prerequisite with winget: $PackageId"
    $result = Invoke-ProcessCaptured -FilePath $winget.Source -ArgumentList @(
        "install", "--id", $PackageId, "--exact", "--accept-package-agreements", "--accept-source-agreements"
    )
    $exitCode = $result.ExitCode
    $output = $result.Output
    $output | ForEach-Object { Write-Host $_ }
    if ($exitCode -ne 0) {
        throw "winget failed to install '$PackageId' (exit code $exitCode)."
    }
    Refresh-ProcessPath
}

function Get-PythonRuntime {
    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($python) {
        $result = Invoke-ProcessCaptured -FilePath $python.Source -ArgumentList @("--version")
        if ($result.ExitCode -eq 0 -and $result.Output -match "Python 3\.(10|11|12|13)(\.|$)") {
            return [PSCustomObject]@{ Path = $python.Source; Prefix = @(); Version = $result.Output }
        }
    }

    $launcher = Get-Command py -ErrorAction SilentlyContinue
    if ($launcher) {
        foreach ($minor in @(13, 12, 11, 10)) {
            $prefix = "-3.$minor"
            $result = Invoke-ProcessCaptured -FilePath $launcher.Source -ArgumentList @($prefix, "--version")
            if ($result.ExitCode -eq 0 -and $result.Output -match "Python 3\.$minor(\.|$)") {
                return [PSCustomObject]@{ Path = $launcher.Source; Prefix = @($prefix); Version = $result.Output }
            }
        }
    }
    return $null
}

function Find-Blender {
    if ($env:BLENDER -and (Test-Path -LiteralPath $env:BLENDER -PathType Leaf)) {
        return $env:BLENDER
    }

    $command = Get-Command blender -ErrorAction SilentlyContinue
    if ($command) {
        return $command.Source
    }

    $roots = @(
        (Join-Path $env:ProgramFiles "Blender Foundation"),
        (Join-Path $env:LOCALAPPDATA "Programs\Blender Foundation")
    )
    $candidates = foreach ($root in $roots) {
        if (Test-Path -LiteralPath $root -PathType Container) {
            Get-ChildItem -LiteralPath $root -Directory |
                ForEach-Object { Join-Path $_.FullName "blender.exe" } |
                Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }
        }
    }
    return ($candidates | Sort-Object -Descending | Select-Object -First 1)
}

function Find-FFmpeg {
    $command = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($command) {
        return $command.Source
    }

    $packages = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages"
    if (Test-Path -LiteralPath $packages -PathType Container) {
        $dirs = Get-ChildItem -LiteralPath $packages -Directory |
            Where-Object { $_.Name -like "Gyan.FFmpeg_*" }
        foreach ($dir in $dirs) {
            $candidate = Get-ChildItem -LiteralPath $dir.FullName -Filter "ffmpeg.exe" -File -Recurse |
                Select-Object -First 1
            if ($candidate) {
                return $candidate.FullName
            }
        }
    }
    return $null
}

function Ensure-SystemTools {
    $python = Get-PythonRuntime
    if (-not $python) {
        Install-WinGetPackage -PackageId "Python.Python.3.12"
        $python = Get-PythonRuntime
        if (-not $python) {
            throw "Python was installed, but Python 3.10-3.13 is not available in this PowerShell session. Restart PowerShell and rerun the skill preflight."
        }
    }

    $blender = Find-Blender
    if (-not $blender) {
        Install-WinGetPackage -PackageId "BlenderFoundation.Blender"
        $blender = Find-Blender
        if (-not $blender) {
            throw "Blender was installed but could not be located. Set BLENDER to the full path of blender.exe and rerun the skill preflight."
        }
    }
    $env:BLENDER = $blender

    $ffmpeg = Find-FFmpeg
    $ffprobe = Get-Command ffprobe -ErrorAction SilentlyContinue
    if (-not $ffmpeg -or -not $ffprobe) {
        Install-WinGetPackage -PackageId "Gyan.FFmpeg"
        $ffmpeg = Find-FFmpeg
        $ffprobe = Get-Command ffprobe -ErrorAction SilentlyContinue
        if (-not $ffprobe -and $ffmpeg) {
            $probePath = Join-Path (Split-Path -Parent $ffmpeg) "ffprobe.exe"
            if (Test-Path -LiteralPath $probePath -PathType Leaf) {
                $ffprobe = [PSCustomObject]@{ Source = $probePath }
            }
        }
        if (-not $ffmpeg -or -not $ffprobe) {
            throw "FFmpeg/ffprobe was installed but could not be located. Add their bin folder to PATH and rerun the skill preflight."
        }
    }
    $ffmpegDirectory = Split-Path -Parent $ffmpeg
    if ($env:Path -notlike "*$ffmpegDirectory*") {
        $env:Path = "$ffmpegDirectory;$env:Path"
    }

    return [PSCustomObject]@{ Python = $python; Blender = $blender; FFmpeg = $ffmpeg; FFprobe = $ffprobe.Source }
}

$tools = Ensure-SystemTools
Write-Output "Python: $($tools.Python.Version)"
Write-Output "Blender: $($tools.Blender)"
Write-Output "FFmpeg: $($tools.FFmpeg)"
Write-Output "FFprobe: $($tools.FFprobe)"
$nvidiaSmi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if ($nvidiaSmi) {
    $gpuResult = Invoke-ProcessCaptured -FilePath $nvidiaSmi.Source -ArgumentList @(
        "--query-gpu=name,memory.total", "--format=csv,noheader"
    )
    if ($gpuResult.ExitCode -eq 0 -and $gpuResult.Output) {
        Write-Output "NVIDIA GPU: $($gpuResult.Output)"
    } else {
        Write-Output "NVIDIA GPU status could not be queried; confirm the target GPU and driver manually."
    }
} else {
    Write-Output "NVIDIA GPU status not detected; verify the RTX 2050 driver before GPU-targeted rendering."
}

if (-not $SkipPythonSetup) {
    $requirements = Join-Path $WorkspacePath "requirements.txt"
    if (-not (Test-Path -LiteralPath $requirements -PathType Leaf)) {
        throw "RobMotion requirements file not found at $requirements. Run scripts\install.ps1 from the repository first."
    }

    $venvPath = Join-Path $WorkspacePath ".venv"
    $venvPython = Join-Path $venvPath "Scripts\python.exe"
    if (-not (Test-Path -LiteralPath $venvPython -PathType Leaf)) {
        New-Item -ItemType Directory -Force -Path $WorkspacePath | Out-Null
        $pythonArguments = @()
        $pythonArguments += $tools.Python.Prefix
        $pythonArguments += @("-m", "venv", $venvPath)
        & $tools.Python.Path @pythonArguments
        if ($LASTEXITCODE -ne 0) {
            throw "Could not create the virtual environment at $venvPath."
        }
    }

    $requirementsHash = (Get-FileHash -LiteralPath $requirements -Algorithm SHA256).Hash
    $hashFile = Join-Path $venvPath ".robmotion-requirements.sha256"
    $installedHash = if (Test-Path -LiteralPath $hashFile) { (Get-Content -LiteralPath $hashFile -Raw).Trim() } else { "" }
    $importCheck = Invoke-ProcessCaptured -FilePath $venvPython -ArgumentList @(
        "-c", "import importlib.util,sys; sys.exit(0 if all(importlib.util.find_spec(name) for name in ('numpy','PIL','yaml')) else 1)"
    )
    $importsMissing = $importCheck.ExitCode -ne 0
    if ($importsMissing -or $installedHash -ne $requirementsHash) {
        Write-Output "Installing/updating Python requirements in the RobMotion virtual environment."
        $pipResult = Invoke-ProcessCaptured -FilePath $venvPython -ArgumentList @(
            "-m", "pip", "install", "-r", $requirements
        )
        $pipExitCode = $pipResult.ExitCode
        if ($pipExitCode -ne 0) {
            Write-Output $pipResult.Output
            throw "Python dependency installation failed (exit code $pipExitCode)."
        }
        Set-Content -LiteralPath $hashFile -Value $requirementsHash -Encoding ASCII
    } else {
        Write-Output "Python requirements are already installed."
    }
}

$envFile = Join-Path $WorkspacePath ".env"
$keyConfigured = Test-Path -LiteralPath $envFile -PathType Leaf
if ($keyConfigured) {
    $keyConfigured = Select-String -LiteralPath $envFile -Pattern '^\s*ELEVENLABS_API_KEY\s*=\s*\S+' -Quiet
}
if ($keyConfigured) {
    Write-Output "ElevenLabs API key: configured (value hidden)."
} else {
    Write-Output "ElevenLabs API key: not configured; add it to $envFile before generating speech or SFX."
}
