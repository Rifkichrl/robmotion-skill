"""Focused checks for uploaded voice preservation, music targets and exact caption text."""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mix
from captions2 import events_for
import voice


def test_nonvoice_headroom():
    voice = np.full((1000, 2), 0.9)
    other = np.full((1000, 2), 0.2)
    combined, gain, _ = mix.preserve_voice_headroom(voice, voice + other)
    assert np.max(np.abs(combined)) <= 1.0
    assert np.array_equal(combined - other * gain, voice)
    assert gain < 1.0


def test_uploaded_music_targets():
    n = 48000 * 4
    t = np.arange(n) / 48000
    talk = ((t >= 0.5) & (t < 3.5)).astype(float)
    voice = np.repeat((0.25 * np.sin(2 * np.pi * 220 * t) * talk)[:, None], 2, axis=1)
    music = np.repeat((0.04 * np.sin(2 * np.pi * 880 * t))[:, None], 2, axis=1)
    music, _ = mix.calibrate_uploaded_music(music, voice, talk)
    speech = talk > 0.5
    gaps = talk < 0.05
    difference = mix.measure_lufs(voice[speech]) - mix.measure_lufs(music[speech])
    gap_lufs = mix.measure_lufs(music[gaps])
    assert 18 <= difference <= 22, difference
    assert gap_lufs <= -24.0, gap_lufs


def test_exact_caption_text_and_cut():
    words = [
        {"word": "Meet", "start": 0.1, "end": 0.35},
        {"word": "my", "start": 0.4, "end": 0.55},
        {"word": "Mother.", "start": 0.8, "end": 1.2},
    ]
    events = events_for(words, set(), {"group": 3}, preserve_text=True, cuts=[0.8])
    assert [event[2] for event in events] == [["Meet", "my"], ["Mother."]]
    assert events[0][0] == 0.1
    assert events[1][0] == 0.8
    captions = voice.captions(["I", "go"], [[0.02, 0.05], [0.04, 0.08]], 30, uploaded=True)
    assert captions == [["I", 1], ["go", 1]]


if __name__ == "__main__":
    test_nonvoice_headroom()
    test_uploaded_music_targets()
    test_exact_caption_text_and_cut()
    print("AUDIO_UPLOAD_TEST_PASS")
