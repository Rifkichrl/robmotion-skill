# DAILY PIPELINE (kit v4.0). The full version lives in the claude.ai Project RBLX ANIMATES (knowledge/DAILY_PIPELINE.md).
EP2 "The Poor Boy Who Bought the School" is the user-approved quality bar.
Run order for one episode:
**Owner override (2026-12-16):** follow `VIDEO_QA_GATES.md`. The final render step below is blocked until the owner approves
the passing contact sheet with one still for every shot and the measured pre-final audio report. Low-res motion sheets and
look-dev stills do not replace this approval gate.
1. Script, then the user approves it.
2. Lock the voice source. If the user uploaded MP3/WAV, preserve it, measure duration with `ffprobe`, and run
   `tools/voice.py --video <slug> --voice <source> --uploaded --no-trim --force`; never generate or time-edit that
   narration. For pre-final audio measurements, run `tools/finish.py <slug> --voice-as-is --audio-only` so the untouched
   source is mixed without voice processing or loudness mastering. If there is no upload, use the approved
   generated-voice workflow. Then verify `audio/words.json`.
3. Write `videos/<slug>/SHOT_LIST.md` and `shots.py` from word-level audio timings. Hold on the continuing speaker and
   cut only on named-character, new-speaker or scripted action/location triggers. Mark each trigger word/time and return
   cuts; sentence boundaries alone do not require a cut. Follow the owner-approved framing and background rules.
4. `Blender -b --factory-startup -P tools/ep_lo.py -- <slug> all`, then fix QA flags. Render one still for every shot,
   build a labelled contact sheet and complete `out/preflight_report.md`; fix failures in at most two rounds.
5. Measure aligned VO/music stems (speech and sentence gaps), attach the numeric report, and send the sheet/report to the
   owner. Wait for explicit approval; do not start final rendering yet.
6. Look-dev strip: `tools/render.py <slug> still:T <shot> 24` on 6 shots (in addition to, not instead of, per-shot QA).
7. After approval: `tools/ep_final.sh <slug> 32` (run detached; ETA: `tools/ep_eta.py <ep dir>`, about 1.4 min per second of video).
8. For generated narration, use the existing episode finisher. For uploaded narration, use
   `tools/finish.py <slug> --voice-as-is` to preserve the source and verify final duration; remeasure the encoded
   final audio and report the results.
9. Final contact sheet from frames/, inspect every tile, then deliver.
Rules: `docs/VIDEO_QA_GATES.md` and `docs/CLEAN_ANIMATION.md`. Regression test after any kit change: `~/RobloxStories_tmp/shotlib_test` (`Blender -b --factory-startup -P test.py`).
