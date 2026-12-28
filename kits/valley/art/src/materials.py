"""Writes the valley's materials into place/MaterialService/, with the ids `rivet assets` put in assets.lock.   python3 art/src/materials.py"""
import os
import tomllib

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.dirname(os.path.dirname(HERE))
# The numbers of Roblox's own materials that are shown until the pictures are there.
STONE, SLATE, WOOD, IRON, CLOTH, GRASS, LEAFY, CONCRETE = 880, 800, 528, 1040, 1312, 1280, 1284, 816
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

    # The same for terrain: on `Grass` Roblox grows blades of its own, as high as a knee.
    ("ValleyTurf", "turf", LEAFY, 5),
    ("ValleyStubble", "stubble", LEAFY, 5),
    ("ValleySoil", "soil", LEAFY, 5),
    ("ValleyLitter", "litter", LEAFY, 5),
    ("ValleyYard", "yard", LEAFY, 5),
    ("ValleyIron", "iron", IRON, 1.6),
    ("ValleyCloth", "cloth", CLOTH, 0.6),

    # Without pictures of their own, or in the kit's. They are matt: what has no material is smooth plastic, and that
    # mirrors a low sun.
    ("ValleyStone", None, CONCRETE, 2),
    ("ValleySack", None, CLOTH, 0.6),
    ("Plain", None, CONCRETE, 2),
    ("leaves", None, GRASS, 2),
    ("weeds", None, GRASS, 2),
    ("corn", None, GRASS, 2),
    ("far", None, GRASS, 2),
]

with open(os.path.join(KIT, "assets.lock"), "rb") as lock:
    ids = {a["file"]: f'{a["id"]}&amp;version={a["version"]}' if "version" in a else a["id"] for a in tomllib.load(lock)["asset"]}
folder = os.path.join(KIT, "place", "MaterialService")
os.makedirs(folder, exist_ok=True)

for name, picture, base, metres in MATERIALS:
    maps = "".join(
        f'\n      <Content name="{map}"><url>rbxassetid://{ids[f"art/grain/{picture}-{kind}.jpg"]}</url></Content>'
        for map, kind in (("ColorMap", "color"), ("NormalMap", "normal"), ("RoughnessMap", "rough")) if picture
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
