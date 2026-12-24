"""Writes the valley's materials into place/MaterialService/, with the ids `rivet assets` put in assets.lock.   python3 art/valley/src/materials.py"""
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
# The numbers of Roblox's own materials that are shown until the pictures are there.
STONE, SLATE, WOOD, IRON, CLOTH, GRASS = 880, 800, 528, 1040, 1312, 1280
METRE = 1 / 0.28

# A material's name, its pictures, the material it is one of, and how many metres a picture covers.
MATERIALS = [
    ("ValleyWall", "wall", STONE, 4),
    ("ValleyLime", "lime", STONE, 4),
    ("ValleyRubble", "rubble", STONE, 2.4),
    ("ValleySlate", "slate", SLATE, 5),
    ("ValleyPlanks", "planks", WOOD, 2),
    ("ValleyBark", "bark", WOOD, 1.2),
    ("ValleyStraw", "stubble", CLOTH, 1.4),
    ("ValleyEarth", "turf", GRASS, 5),
    ("ValleyIron", "iron", IRON, 1.6),
    ("ValleyCloth", "cloth", CLOTH, 0.6),
]

lock = open(os.path.join(GAME, "assets.lock")).read()
ids = dict(re.findall(r'file = "([^"]+)"\nhash = "[^"]+"\nid = (\d+)', lock))
folder = os.path.join(GAME, "place", "MaterialService")
os.makedirs(folder, exist_ok=True)

for name, picture, base, metres in MATERIALS:
    maps = "".join(
        f'\n      <Content name="{map}"><url>rbxassetid://{ids[f"art/valley/grain/{picture}-{kind}.jpg"]}</url></Content>'
        for map, kind in (("ColorMap", "color"), ("NormalMap", "normal"), ("RoughnessMap", "rough"))
    )
    open(os.path.join(folder, f"{name}.rbxmx"), "w").write(f"""<roblox version="4">
  <Item class="MaterialVariant" referent="RBX0">
    <Properties>
      <string name="Name">{name}</string>
      <token name="BaseMaterial">{base}</token>
      <float name="StudsPerTile">{metres * METRE:.3f}</float>
      <token name="MaterialPattern">0</token>{maps}
    </Properties>
  </Item>
</roblox>
""")
