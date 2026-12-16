# RobMotion

**RobMotion** (`robmotion-skill`) is a Claude Code skill and Blender toolkit for making original, Roblox-style 3D story
videos. It supports a story supplied by the user or a topic that Claude Code develops into a draft, then covers voice and
sound, procedural sets and characters, animation, captions, quality checks, rendering, and delivery. Target runtime is
1-3 minutes. The included production rules use approval gates; the skill never publishes a video.

## What it includes

- An end-to-end video workflow with script, voice, audio, shot-planning, still-review, and render gates.
- A procedural Blender kit for characters, props, cameras, lighting, animation, captions, sound, and finishing.
- Ten reusable character profiles: the eight approved cast members plus existing Eddie and Teacher presets.
- ElevenLabs speech and sound-effect generation; the API key remains local.
- Reusable **city** and **village** establishing sets. City is the default; choose a different set globally or per episode.
- Examples and references for story formats, animation, audio, visual quality, and delivery.

## Repository layout

| Path | Purpose |
|---|---|
| `skills/robmotion-skill/SKILL.md` | Main RobMotion assistant skill and production workflow |
| `skills/robmotion-skill/references/` | Detailed format, audio, animation, and QA guidance |
| `skills/robmotion-skill/examples/` | Example episodes and QA artifacts |
| `kit/` | Blender toolkit, assets, configuration, docs, and production tools |
| `scripts/install.ps1` | Installs the toolkit and Claude Code skill on Windows |
| `scripts/install.sh` | Installs the toolkit on macOS/Linux |

## Requirements

- Blender 5.3+, Python 3.10-3.13, and `ffmpeg`.
- Windows PowerShell for the Windows installer and local workflow. The production target is an NVIDIA RTX 2050 Laptop GPU
  with 4 GB VRAM; render settings should be benchmarked on the target machine.
- An ElevenLabs API key for the voice-generation workflow.
- Claude Code installed and available from PowerShell.

## Install on Windows

Run these commands in PowerShell from the repository folder:

```powershell
git clone https://github.com/Rifkichrl/robmotion-skill.git
Set-Location .\robmotion-skill
.\scripts\install.ps1
```

If PowerShell blocks local scripts, enable script execution for this PowerShell process only, then rerun the installer:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\install.ps1
```

The installer copies the toolkit to `$HOME\RobloxStories`, installs the skill to
`$HOME\.claude\skills\robmotion-skill`, prepares its Python environment, and retains existing `.env`, configuration,
videos, and music on repeat runs. It checks Python, Blender, FFmpeg/ffprobe, and Python packages; missing system tools
are installed with `winget`, and missing Python dependencies are installed into the toolkit virtual environment.
Optional parameters include `-WorkspacePath` and `-SkipPythonSetup`. Add `ELEVENLABS_API_KEY` to
`$HOME\RobloxStories\.env` before generating voice audio. At the start of each production task, the skill reruns its
prerequisite preflight. Start a new Claude Code session from PowerShell to load the skill.

In Claude Code, either provide your own story or ask it to propose a topic and draft an original story. The script must
be approved before ElevenLabs credits are used or final rendering begins.

## Install on macOS/Linux

```bash
./scripts/install.sh
```

The shell installer copies the toolkit to `~/RobloxStories`. To install the assistant skill separately, use the repository
plugin:

```text
/plugin marketplace add Rifkichrl/robmotion-skill
/plugin install robmotion-skill
```

Alternatively, copy `skills/robmotion-skill/` into `~/.claude/skills/robmotion-skill/`.

## Choose a background set

The global default is `"city"` in `~/RobloxStories/config.json`. A per-episode `"background_set"` value in
`videos/<slug>/story.json` overrides that default; the skill also accepts an explicit choice when building a scene.
Supported choices are `"city"` and `"village"` (aliases include `"town"`, `"urban"`, `"kampung"`, and `"desa"`).

```python
L = T.background_set(slug=slug)              # episode choice, then config, then city
L = T.background_set("village", night=True)  # explicit override
```

Render stills for the selected set from PowerShell:

```powershell
Set-Location (Join-Path $HOME "RobloxStories")
$blender = (Get-Command blender -ErrorAction Stop).Source
& $blender -b --factory-startup -P .\tools\world_stills.py -- selected 8
```

See [`kit/docs/WORLD.md`](kit/docs/WORLD.md) for set details and validation options. The skill's blocking still and audio
quality gates are documented in [`kit/docs/VIDEO_QA_GATES.md`](kit/docs/VIDEO_QA_GATES.md).

## Licensing

The project is distributed under the MIT license. Bundled and optional third-party assets retain their own licenses; see
[`ASSET_LICENSES.md`](ASSET_LICENSES.md).
