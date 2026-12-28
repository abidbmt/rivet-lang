"""Writes the kit's materials into its place/, and the farm's own leaves and light into examples/farm/place/, with the ids `rivet assets` put in assets.lock.   python3 kits/war/art/place/src/materials.py"""
import os
import tomllib

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
FARM = os.path.join(KIT, "..", "..", "examples", "farm")
METRE = 1 / 0.28

# The numbers of Roblox's own materials that are shown until the pictures are there.
STONE, WOOD, PLASTER, GRASS, LEAFY, GROUND, MUD = 880, 512, 2310, 1280, 1284, 1360, 1344

# A material's name, its pictures, the material it is one of, how many studs a picture covers, and whether it is laid
# so that nobody sees it repeat.
MATERIALS = [
    ("Stone", "stone", STONE, 7, False),
    ("StoneFine", "stone", STONE, 2.6, False),
    ("Wood", "wood", WOOD, 5, False),
    ("Bark", "bark", WOOD, 5, False),
    ("Paint", "paint", WOOD, 5, False),
    ("PaintUp", "paintup", WOOD, 5, False),
    ("Plaster", "plaster", PLASTER, 8, False),
    ("Straw", "straw", LEAFY, 3, False),
    ("Turf", "grass", LEAFY, 8, True),
    ("Track", "track", GROUND, 9, True),
    ("Mud", "mud", MUD, 9, True),

    # Leaves are matt: smooth plastic mirrors a low sun.
    ("weeds", None, GRASS, 8, False),
    ("leaves", None, GRASS, 8, False),
    ("Climber", None, GRASS, 8, False),
]

# The evening has these from kits/valley.
THE_FARMS = ("weeds", "leaves")

# The sun in the south-west, 38 degrees up. Lower, everything that lies flat mirrors it, and grass goes white against it.
# No lamp lights the rooms: what falls in at their windows is painted on their walls, and `Ambient` does the rest.
LIGHT = {
    "Ambient": (0.30, 0.295, 0.285),
    "OutdoorAmbient": (0.46, 0.49, 0.55),
    "ColorShift_Top": (0.07, 0.04, 0),
    "Brightness": 2.9,
    "EnvironmentDiffuseScale": 1.0,
    "EnvironmentSpecularScale": 0.5,
    "ShadowSoftness": 0.12,
    "ExposureCompensation": 0.0,
    "GeographicLatitude": 52.0,
    "GlobalShadows": True,
    "PrioritizeLightingQuality": True,
}
AIR = {"Density": 0.27, "Offset": 0.1, "Color": (0.76, 0.78, 0.80), "Decay": (0.50, 0.53, 0.56), "Glare": 0.05, "Haze": 0.9}
BLOOM = {"Intensity": 0.25, "Size": 20.0, "Threshold": 1.8}
COLOR = {"Contrast": 0.06, "Saturation": -0.12, "TintColor": (1, 0.985, 0.955)}
RAYS = {"Intensity": 0.03, "Spread": 0.6}

with open(os.path.join(KIT, "assets.lock"), "rb") as lock:
    ids = {a["file"]: f'{a["id"]}&amp;version={a["version"]}' if "version" in a else a["id"] for a in tomllib.load(lock)["asset"]}
made = [0]


def url(file):
    return f"<url>rbxassetid://{ids['art/place/' + file]}</url>"


def value(name, x):
    if isinstance(x, bool):
        return f'<bool name="{name}">{str(x).lower()}</bool>'
    if isinstance(x, tuple):
        r, g, b = x
        return f'<Color3 name="{name}"><R>{r}</R><G>{g}</G><B>{b}</B></Color3>'
    return f'<float name="{name}">{x}</float>'


def item(kind, name, lines, inside=""):
    made[0] += 1
    body = "".join(f"\n      {line}" for line in [f'<string name="Name">{name}</string>', *lines])
    return f'  <Item class="{kind}" referent="RBX{made[0]}">\n    <Properties>{body}\n    </Properties>\n{inside}  </Item>\n'


def write(path, text, to=KIT):
    path = os.path.join(to, "place", path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "w").write(f'<roblox version="4">\n{text}</roblox>\n')


for name, picture, base, studs, blended in MATERIALS:
    lines = [f'<token name="BaseMaterial">{base}</token>', value("StudsPerTile", studs), f'<token name="MaterialPattern">{int(blended)}</token>']
    if picture:
        for map, kind in (("ColorMap", "color"), ("NormalMap", "normal"), ("RoughnessMap", "rough")):
            lines.append(f'<Content name="{map}">{url(f"grain/{picture}-{kind}.jpg")}</Content>')
    write(f"MaterialService/{name}.rbxmx", item("MaterialVariant", name, lines), FARM if name in THE_FARMS else KIT)

sky = [f'<Content name="Skybox{side}">{url(f"sky/{side.lower()}.jpg")}</Content>' for side in ("Bk", "Dn", "Ft", "Lf", "Rt", "Up")]
inside = (
    item("Sky", "Sky", [*sky, value("CelestialBodiesShown", False), '<int name="StarCount">0</int>'])
    + item("Atmosphere", "Atmosphere", [value(*x) for x in AIR.items()])
    + item("BloomEffect", "Bloom", [value(*x) for x in BLOOM.items()])
    + item("ColorCorrectionEffect", "Color", [value(*x) for x in COLOR.items()])
    + item("SunRaysEffect", "SunRays", [value(*x) for x in RAYS.items()])
)
lines = [value(*x) for x in LIGHT.items()] + ['<string name="TimeOfDay">15:00:00</string>', '<token name="Technology">4</token>']
write("Lighting.rbxmx", item("Lighting", "Lighting", lines, inside), FARM)
print(len(MATERIALS), "materials and the light")
