"""Blender smoke test for background selection and reusable exterior set builders.
Run: blender -b --factory-startup -P tools/background_set_test.py
"""
import json
import os
import sys
import tempfile

import bpy

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
from rbx import core, town


def test_resolution():
    original_root = town.ROOT
    with tempfile.TemporaryDirectory() as root:
        town.ROOT = root
        with open(os.path.join(root, "config.json"), "w", encoding="utf-8") as f:
            json.dump({"background_set": "village"}, f)
        episode_dir = os.path.join(root, "videos", "city_episode")
        os.makedirs(episode_dir)
        with open(os.path.join(episode_dir, "story.json"), "w", encoding="utf-8") as f:
            json.dump({"background_set": "city"}, f)
        assert town.resolve_background_set() == "village"
        assert town.resolve_background_set(slug="city_episode") == "city"
        assert town.resolve_background_set("desa") == "village"
        try:
            town.resolve_background_set("forest")
        except ValueError:
            pass
        else:
            raise AssertionError("invalid background_set must raise ValueError")
    town.ROOT = original_root


def test_builders():
    for selected, expected in (("city", "city_background"), ("village", "village_background")):
        core.reset()
        location = town.background_set(selected)
        assert location["name"] == expected
        assert "wide" in location["cams"]
        assert location["origin"] is not None
        assert len(core.D.objects) > 100, f"{selected} set did not build its scene assets"

    core.reset()
    town.background_set("city", night=True)
    world = bpy.context.scene.world
    assert world is not None, "night city background did not set a world"
    assert world.node_tree is not None
    background = next(node for node in world.node_tree.nodes if node.type == "BACKGROUND")
    assert background.inputs["Strength"].default_value > 0
    assert any(link.to_node == background and link.to_socket == background.inputs["Color"]
               for link in world.node_tree.links), "night city background has no sky connected"


if __name__ == "__main__":
    test_resolution()
    test_builders()
    print("BACKGROUND_SET_TEST_PASS")
