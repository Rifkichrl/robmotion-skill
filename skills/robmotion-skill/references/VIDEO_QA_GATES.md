# Owner-mandated video QA gates

**Effective 2026-12-16. Applies to every future video made with this skill.** This is the highest-priority visual, camera,
shot-planning and audio policy. It overrides conflicting defaults or older advice in this skill, `kit/SKILL.md`, camera,
animation, format, music and audio references. Do not waive these gates because of autopilot or an older workflow; only a
specific, explicit instruction from the owner can change them.

## 1. Background and readable locations

- Before shot planning, infer the setting and atmosphere from the script and show the user a per-scene proposal: named
  location, city/village exterior set, time of day, weather, and the asset/effect to apply. Automatically infer city
  day/night from story cues; for an unstated, neutral city scene, use daytime. Ask the user to confirm or change the
  proposal, rather than making them pick day/night for every scene. If they delegate or request random choices, choose
  story-compatible conditions once per scene and record them in `story.json`; keep conditions consistent across shots in
  that scene. Do not silently guess when the script is ambiguous.
- Every shot must show a readable set that matches the place stated in the script. Never use a pure-black/empty background,
  a plain gradient, or a context-free void. A town shot must visibly read as a town (buildings, road, sidewalk, streetlights,
  shop signs and/or parked vehicles); a school, home or village must show its corresponding recognizable set dressing.
- Build three depth layers in every set: foreground near the frame edge, the character's midground/action area, and a
  distant background. Avoid props that obscure the subject.
- Open every new scene/location with a 1.5-2.5 second wide establishing shot that shows the place before character coverage.
  Time it to the audio and do not cut through speech; a place cue or appropriate pause can carry the establishing view.
- Match sky, exposure and practical lights to the time of day in the script or user-approved `environment_by_scene`.
  Keep lighting consistent across shots in the same scene. A night scene must be explicitly stated in the script or
  approved in the episode's environment choices and remain readable through practical sources such as
  streetlights, lit windows or moonlight; never make the set disappear into darkness.
- **Near-black measurement:** on each QA still, count pixels whose maximum RGB channel is below 18. They must cover no more
  than 40% of the frame. The only exception is a script-specified night scene whose set is still clearly readable from its
  practical lights. Record the measured percentage and, for an exception, why the location remains readable.
- A caption-only frame over black is always a failure, even for a few frames.

## 2. Character count, scale and continuity

- **Stay with the current speaker:** while the same character is speaking or narrating, keep the shot on that character.
  Do not cut to a random face, empty shot or another character without a clear, script/voiceover-linked trigger. A
  sentence boundary is a valid cut point, not by itself a reason to cut if the same utterance/story beat continues.
- **Cut triggers:** (a) when another character is named/called, cut to them on that name's first spoken word; if they do
  not speak, show a brief 1.5-3 s reaction/activity, then return to the narrator at the next word boundary; (b) when a
  new character starts speaking, cut to that speaker on their first word; (c) when an important action or location
  changes, cut to the acting character/place at the word that triggers the change. Every cut must point to its exact
  transcript word index and audio time. Never cut through a spoken word.
- **Dialogue:** use shot/reverse-shot by turn. Show the person speaking as the primary character. One primary character
  per dialogue shot; a listener may appear only as a partial over-the-shoulder view, at most 25% of frame width, without
  covering the speaker's face.
- **Cutaways:** place/city/village and background-activity cutaways (walking, sweeping, talking, selling) are allowed
  only during an actual sentence/phrase pause or on a script/voiceover cue naming the place/state. Keep them 1.5-3 s,
  low-distraction and subordinate to the lead; never replace an important/emotional speaker line. Return to the speaker
  at the next appropriate word/sentence boundary. New locations open with a 1.5-2.5 s establishing shot.
- One shot has one primary character speaking or acting. Do not crowd two characters together or let them overlap.
  Exceptions are a wide establishing shot or a crowd shot explicitly called for by the script; keep people visibly spaced.
- Dialogue between two people uses shot/reverse-shot. An over-the-shoulder listener may occupy at most 25% of frame width
  and must not cover the speaker's face.
- In dialogue/action coverage, the primary character occupies 50-70% of frame height. A character below 20% of frame height
  is allowed only in an establishing shot that shows a large place, and that shot lasts no longer than 2.5 seconds.
- Keep the whole face in frame, unobstructed, with 8-12% headroom. Do not crop half a face, pin the face to an edge, or
  show a large torso without enough location context.
- Keep character scale consistent across coverage. Character A stays on screen-left and character B on screen-right;
  preserve the 180-degree axis. Do not cross it between shots.

## 3. Voice, music and measured loudness

- **Uploaded voiceover is locked source audio.** For a user MP3/WAV, preserve the original file and use it as the sole
  narration source. Never regenerate, replace, rewrite, reorder, trim, time-stretch, speed up/down or apply voice FX.
  Measure its duration with `ffprobe`; use `tools/voice.py --uploaded --no-trim --force` to preserve the original and
  create `audio/words.json` from faster-whisper word timestamps. A supplied transcript must match Whisper's normalized
  words exactly or the tool stops; otherwise verify the Whisper transcript against the source. Never align a stale/
  unrelated `script.txt`. Finish using `tools/finish.py <slug> --voice-as-is`, which bypasses voice processing and mix
  loudness mastering. Keep any format conversion duration-preserving and retain the untouched original.
- For generated narration, the configured house voice may be used only when no user voiceover was supplied.
- Measure the voiceover and music on aligned stems. During speech, music must be **18-22 dB below the voice** and must
  never obscure a word; duck the music, not the uploaded voice. Report actual voice and music LUFS and their measured
  difference, with the speech windows/tool used. For user-uploaded audio, preserve its original level; do not force the
  voice to an absolute LUFS target by changing it. Keep the existing gap-music ceiling of **-24 LUFS**.
- Meme SFX may briefly rise for a punchline, but must not overlap important spoken words.
- **Pre-final audio gate:** measure the aligned VO and ducked-music stems, not just the combined master. Record:
  source VO integrated LUFS and true peak; music LUFS during speech; the voice/music LUFS difference during speech; and
  music LUFS during sentence gaps. Include measurement tool/output and the speech/gap windows used in
  `videos/<slug>/out/preflight_report.md`. If the speech-bed gap is less than 18 dB, correct the mix and measure again.
  Do not render the final until the measurements pass.
- **Post-final verification:** measure the encoded final as well, report the final VO/music speech and gap measurements,
  and compare video duration with the original uploaded VO duration. They must match within **0.5 s**. If they do not,
  fix the video timeline/frames; never trim or retime the voiceover to force a match. Do not claim a number that was not
  measured.

## 4. Shot list and camera grammar

- Use `audio/words.json` as the timeline source. Default to one sentence per shot where that preserves the speaker hold;
  mandatory name/speaker/action triggers may split a sentence at the exact triggering word. Do not make automatic cuts
  just because a sentence ended if the same character's uninterrupted narration continues. Use hard cuts on word or
  sentence boundaries only—never through a word. Normal dialogue shots are 1.2-3.5 s; non-speaking named-character
  reactions and place/activity cutaways are 1.5-3 s; establishing shots are 1.5-2.5 s.
- For every video, write `videos/<slug>/SHOT_LIST.md` before rendering, one row per actual shot/segment, containing:
  shot number; start/end time from the audio; exact transcript sentence/word range; primary visible character; the exact
  trigger word/index and reason for every cut (including return-to-narrator cuts); shot type; named background/set;
  camera movement and its story reason. Mark cutaways and pauses explicitly. For dialogue, record speaker turn, A/B screen
  sides and the 180-degree axis. Never estimate timing from script length when audio word timings are available.
- Camera height is at the character's eye level. No extreme high/low angle, dutch angle (except an explicitly scripted panic
  beat), or arbitrary zoom/pan/rotation.
- Only these camera behaviors are allowed: static (default); one slow push-in of at most 10% for emotional emphasis; or a
  pan following a walking character. Use at most one movement per shot and state its reason in the shot list. No
  unmotivated camera movement.
- Captions stay in the lower third and never cover a face. Keep the subject unobstructed.

## 5. Still QA and final-render approval gate

1. Before rendering, complete the shot list and make the low-resolution/preview pass.
2. Render **one representative still from every shot** and assemble all stills into a labelled contact sheet. Do not rely
   only on sampled 2-fps sheets, automated flags or a few look-dev frames.
3. Inspect and report every shot's still and timeline: (a) displayed character matches the speaker/name/action trigger and
   the cut occurs at the listed audio word/time; (b) background matches the scripted place and is readable, including the
   three depth layers; (c) near-black pixel percentage is <=40% or has the allowed readable-night exception; (d) only one
   primary character is speaking/acting and characters do not crowd/overlap; (e) dialogue character scale is 50-70% of
   frame height or the establishing exception applies; (f) face is complete, unobstructed and has 8-12% headroom; (g)
   captions reproduce the transcript and do not cover the face; (h) lighting matches the time of day and is consistent
   within the scene.
4. Fix failures and re-render the contact sheet, up to **two correction rounds**. If a failure remains after round two, stop
   and report it; do not hide the failure or proceed to final.
5. Send the passing labelled contact sheet and per-shot report to the owner. **Stop and wait for explicit approval. Do not
   render the final before the owner approves the contact sheet and the pre-final audio measurements.**
6. Only after approval and passing audio measurements may the final render start. Re-run the final audio measurements after
   encoding and report the numbers.

Use `videos/<slug>/SHOT_LIST.md` with columns `Shot | Start-End | Exact transcript/word range | Visible character |
Trigger word/index + cut reason | Shot type | Set | Camera move + reason | Screen sides/axis` (when applicable).

Use `videos/<slug>/out/preflight_report.md` for the still checklist, near-black percentages, correction-round history and
audio measurements. Include columns `Shot | Audio start-end | Trigger word/index | Speaker/visible character | Set/3
layers | Near-black % | Character scale | Face/headroom/occlusion | Caption exactness/overlap | Lighting | Result`.
Include a separate audio table with `Source VO duration | Final video duration | Difference | VO LUFS integrated | VO true
peak | speech-window music LUFS | VO-minus-music difference | gap-window music LUFS | measurement tool + time windows`.
The contact sheet is evidence for approval, not a substitute for the per-shot report.
