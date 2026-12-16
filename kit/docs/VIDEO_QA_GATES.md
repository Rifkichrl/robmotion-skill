# Owner-mandated video QA gates

**Effective 2026-12-16. Applies to every future video made with this kit.** This is the highest-priority visual, camera,
shot-planning and audio policy. It overrides conflicting defaults or older advice in this kit, `skills/robmotion-skill`,
camera, animation, format, music and audio references. Do not waive these gates because of autopilot or an older workflow;
only a specific, explicit instruction from the owner can change them.

## 1. Background and readable locations

- Every shot must show a readable set that matches the place stated in the script. Never use a pure-black/empty background,
  a plain gradient, or a context-free void. A town shot must visibly read as a town (buildings, road, sidewalk, streetlights,
  shop signs and/or parked vehicles); a school, home or village must show its corresponding recognizable set dressing.
- Build three depth layers in every set: foreground near the frame edge, the character's midground/action area, and a
  distant background. Avoid props that obscure the subject.
- Open every new scene/location with a 1.5-2.5 second wide establishing shot that shows the place before character coverage.
  Keep the establishing shot within the same sentence-per-shot timing rule below.
- Match sky, exposure and practical lights to the script's time of day. Keep lighting consistent across shots in the same
  scene. A night scene must be explicitly stated in the script and remain readable through practical sources such as
  streetlights, lit windows or moonlight; never make the set disappear into darkness.
- **Near-black measurement:** on each QA still, count pixels whose maximum RGB channel is below 18. They must cover no more
  than 40% of the frame. The only exception is a script-specified night scene whose set is still clearly readable from its
  practical lights. Record the measured percentage and, for an exception, why the location remains readable.
- A caption-only frame over black is always a failure, even for a few frames.

## 2. Character count, scale and continuity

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

- Voiceover is the primary sound: target **-14 LUFS integrated** and **true peak < -1 dBTP**. It must remain clear and in
  front.
- During speech, background music must sit at **-32 to -36 LUFS**, at least **18-22 dB below the voice**. Duck music
  automatically when speech begins. During sentence gaps, music may rise slightly but must never exceed **-24 LUFS**.
- Meme SFX may briefly rise for a punchline, but must not overlap important spoken words.
- **Pre-final audio gate:** measure the aligned VO and ducked-music stems, not just the combined master. Record:
  VO integrated LUFS and true peak; music LUFS during speech; the voice/music LUFS difference during speech; and music LUFS
  during sentence gaps. Include measurement tool/output and the speech/gap windows used in
  `videos/<slug>/out/preflight_report.md`. If the speech-bed gap is less than 18 dB, correct the mix and measure again.
  Do not render the final until the measurements pass.
- **Post-final verification:** measure the encoded final as well, including integrated LUFS and true peak, and report the
  final VO/music speech and gap measurements. Keep the final true peak below -1 dBTP. Do not claim a number that was not
  measured.

## 4. Shot list and camera grammar

- One complete script sentence equals one shot. Cut with a hard cut at the sentence boundary, never mid-sentence. Keep each
  shot **1.2-3.5 seconds**; if a sentence will not fit, revise the sentence rather than splitting it into shots. A new
  location's establishing shot is 1.5-2.5 seconds.
- Before rendering, write `videos/<slug>/SHOT_LIST.md`, one row per shot, containing: shot number; exact script sentence;
  one primary character; shot type (establishing, medium, close-up or over-the-shoulder); named background/set; duration;
  camera movement and its story reason. For two-character dialogue, record the A/B screen sides and confirm the 180-degree
  axis.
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
3. Inspect and report every shot's still: (a) background matches the scripted place and is readable, including the three
   depth layers; (b) near-black pixel percentage is <=40% or has the allowed readable-night exception; (c) only one primary
   character is speaking/acting and characters do not crowd/overlap; (d) dialogue character scale is 50-70% of frame height
   or the establishing exception applies; (e) face is complete, unobstructed and has 8-12% headroom; (f) caption does not
   cover the face; (g) lighting matches the time of day and is consistent within the scene.
4. Fix failures and re-render the contact sheet, up to **two correction rounds**. If a failure remains after round two, stop
   and report it; do not hide the failure or proceed to final.
5. Send the passing labelled contact sheet and per-shot report to the owner. **Stop and wait for explicit approval. Do not
   render the final before the owner approves the contact sheet and the pre-final audio measurements.**
6. Only after approval and passing audio measurements may the final render start. Re-run the final audio measurements after
   encoding and report the numbers.

Use `videos/<slug>/SHOT_LIST.md` with columns `Shot | Exact sentence | Primary character | Shot type | Set | Duration |
Camera move + reason | Screen sides/axis` (when applicable).

Use `videos/<slug>/out/preflight_report.md` for the still checklist, near-black percentages, correction-round history and
audio measurements. Include columns `Shot | Set/3 layers | Near-black % | Primary character | Character scale | Face +
headroom/occlusion | Caption overlap | Lighting | Result`. Include a separate audio table with `VO LUFS integrated |
VO true peak | speech-window music LUFS | VO-minus-music difference | gap-window music LUFS | measurement tool + time
windows`. The contact sheet is evidence for approval, not a substitute for the per-shot report.
