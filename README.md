# RobMotion

**RobMotion** (`robmotion-skill`) is a reusable assistant skill and Blender toolkit for making original, Roblox-style 3D
story videos. It covers story development, voice and sound, procedural sets and characters, animation, captions, quality
checks, rendering, and delivery. The included production rules use approval gates; the skill never publishes a video.

## What it includes

- An end-to-end video workflow with script, voice, audio, shot-planning, still-review, and render gates.
- A procedural Blender kit for characters, props, cameras, lighting, animation, captions, sound, and finishing.
- Reusable **city** and **village** establishing sets. City is the default; choose a different set globally or per episode.
- Examples and references for story formats, animation, audio, visual quality, and delivery.

## Repository layout

| Path | Purpose |
|---|---|
| `skills/robmotion-skill/SKILL.md` | Main RobMotion assistant skill and production workflow |
| `skills/robmotion-skill/references/` | Detailed format, audio, animation, and QA guidance |
| `skills/robmotion-skill/examples/` | Example episodes and QA artifacts |
| `kit/` | Blender toolkit, assets, configuration, docs, and production tools |
| `scripts/install.sh` | Installs the toolkit into `~/RobloxStories` |

## Requirements

- Blender 5.3+ recommended for the full production pipeline. The city/village set builders and still-render path have also
  been smoke-tested with Blender 4.0.2.
- Python 3.11+, `ffmpeg`, and a shell environment for the installer.
- An ElevenLabs API key for the voice-generation workflow.
- Claude Code or another assistant that can load skill files; optional audio-review tools are documented in the skill.

## Install

```bash
git clone https://github.com/Rifkichrl/robmotion-skill.git
cd robmotion-skill
./scripts/install.sh
```

The installer copies the toolkit to `~/RobloxStories`, prepares its Python environment, and retains existing local
configuration, videos, and music on repeat runs. Set `BLENDER=/path/to/blender` if Blender is not at the default path.
Add `ELEVENLABS_API_KEY` to `~/RobloxStories/.env` before generating voice audio.

To install the assistant skill in Claude Code, use the repository plugin:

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

Render stills for the selected set from the installed toolkit:

```bash
cd ~/RobloxStories
blender -b --factory-startup -P tools/world_stills.py -- selected 8
```

See [`kit/docs/WORLD.md`](kit/docs/WORLD.md) for set details and validation options. The skill's blocking still and audio
quality gates are documented in [`kit/docs/VIDEO_QA_GATES.md`](kit/docs/VIDEO_QA_GATES.md).

## Licensing

The project is distributed under the MIT license. Bundled and optional third-party assets retain their own licenses; see
[`ASSET_LICENSES.md`](ASSET_LICENSES.md).
