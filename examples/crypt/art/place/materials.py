"""Writes the crypt's materials into place/MaterialService/, with the ids `rivet assets` put in assets.lock.   python3 art/place/materials.py"""
import os
import tomllib

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.path.dirname(os.path.dirname(HERE))
STONE = 880     # the number of Roblox's own material that is shown until the pictures are there
GROUND = 1360

# A material's name, its pictures, the material it is one of, how many studs a picture covers, and whether its pattern is broken up.
MATERIALS = [
    ("CryptStone", ("stone-color", "stone-normal", "stone-rough"), STONE, 6.5, False),
    ("CryptFloor", ("stone-color", "floor-normal", "floor-rough"), STONE, 5, False),
    ("CryptEarth", ("earth-color", "earth-normal", "earth-rough"), GROUND, 6.5, True),
    ("CryptBone", ("bone-color", "bone-normal", "bone-rough"), STONE, 2, False),
]

with open(os.path.join(GAME, "assets.lock"), "rb") as lock:
    ids = {a["file"]: f'{a["id"]}&amp;version={a["version"]}' if "version" in a else a["id"] for a in tomllib.load(lock)["asset"]}
folder = os.path.join(GAME, "place", "MaterialService")
os.makedirs(folder, exist_ok=True)

for name, pictures, base, studs, broken in MATERIALS:
    maps = "".join(
        f'\n      <Content name="{map}"><url>rbxassetid://{ids[f"art/place/grain/{picture}.jpg"]}</url></Content>'
        for map, picture in zip(("ColorMap", "NormalMap", "RoughnessMap"), pictures)
    )
    open(os.path.join(folder, f"{name}.rbxmx"), "w").write(f"""<roblox version="4">
  <Item class="MaterialVariant" referent="RBX0">
    <Properties>
      <string name="Name">{name}</string>
      <token name="BaseMaterial">{base}</token>
      <float name="StudsPerTile">{studs}</float>
      <token name="MaterialPattern">{int(broken)}</token>{maps}
    </Properties>
  </Item>
</roblox>
""")
