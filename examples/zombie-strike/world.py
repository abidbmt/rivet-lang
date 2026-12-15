#!/usr/bin/env python3
"""STAND-IN: the world Zombie Strike's places were built with in Studio.

The original's maps, zombie models and the rest are in its Roblox places,
which aren't open: only its code is MPL-2.0. This writes a stand-in for each
thing the code reads from a place, with the names, children and tags it reads,
as Roblox's XML models in mission/place/. The original's Luau and the port
run on the same stand-in.

    python3 examples/zombie-strike/world.py
"""
import base64, math, pathlib

HERE = pathlib.Path(__file__).resolve().parent
CAMPAIGNS = 6

# What each campaign's floor looks like.
FLOORS = [
    (253, 166, 255),  # The Retro City
    (206, 206, 206),  # The Factory
    (255, 121, 32),   # The Firelands
    (240, 248, 255),  # The Frostlands
    (255, 194, 96),   # The Wild Wild West
    (155, 89, 182),   # The Magic Tower
]

# Each zombie's model, by the name the original's zombie module gives it,
# with its colour.
ZOMBIES = {
    "Zombie": (75, 151, 75),
    "Fast": (120, 200, 90),
    "Strong": (60, 110, 60),
    "Bomber": (200, 80, 60),
    "Shielder": (90, 120, 160),
    "Splitter": (140, 170, 60),
    "SplitterBaby": (160, 200, 70),
    "AoE": (200, 160, 60),
    "Projectile": (110, 170, 200),
    "Turret": (130, 130, 130),
    "Ultra": (180, 40, 40),
    "Enchanter": (170, 90, 200),
    "Shotgun": (150, 110, 70),
    "Blizzard": (200, 230, 255),
    "DarkMagic": (60, 30, 90),
    "Flamecaster": (230, 90, 30),
    "Gravity": (90, 90, 200),
    "Gunslinger": (170, 120, 60),
    "Lasso": (190, 150, 90),
    "MegaSnowball": (230, 240, 255),
    "Meteor": (160, 60, 20),
    "Sniper": (80, 100, 60),
    "Taser": (240, 220, 60),
    "Boss": (40, 90, 40),
}

NAMES = {
    "Zombie": "Zombie",
    "SplitterBaby": "Splitter Baby",
    "AoE": "Radioactive Zombie",
    "MegaSnowball": "Mega Snowball Zombie",
    "DarkMagic": "Dark Magic Zombie",
    "Boss": "Boss Zombie",
}


class Writer:
    def __init__(self):
        self.next = 0

    def ref(self):
        self.next += 1
        return f"RBX{self.next}"


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def cframe(name, pos, rot=None):
    r = rot or (1, 0, 0, 0, 1, 0, 0, 0, 1)
    keys = ["R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
    inner = f"<X>{pos[0]}</X><Y>{pos[1]}</Y><Z>{pos[2]}</Z>" + "".join(
        f"<{k}>{v}</{k}>" for k, v in zip(keys, r)
    )
    return f'<CoordinateFrame name="{name}">{inner}</CoordinateFrame>'


def vec(name, v):
    return f'<Vector3 name="{name}"><X>{v[0]}</X><Y>{v[1]}</Y><Z>{v[2]}</Z></Vector3>'


def color(name, c):
    return f'<Color3uint8 name="{name}">{(0xFF << 24) | (c[0] << 16) | (c[1] << 8) | c[2]}</Color3uint8>'


def tags(names):
    data = "\0".join(names).encode()
    return f'<BinaryString name="Tags">{base64.b64encode(data).decode()}</BinaryString>'


class Item:
    def __init__(self, cls, name, props=None, children=None, tagged=None):
        self.cls, self.name = cls, name
        self.props = props or []
        self.children = children or []
        self.tagged = tagged or []
        self.referent = None

    def add(self, *items):
        self.children.extend(items)
        return self

    def xml(self, w, depth=0):
        pad = "  " * depth
        props = [f'<string name="Name">{esc(self.name)}</string>'] + [
            p(w) if callable(p) else p for p in self.props
        ]
        if self.tagged:
            props.append(tags(self.tagged))
        out = [f'{pad}<Item class="{self.cls}" referent="{self.referent}">', f"{pad}  <Properties>"]
        out += [f"{pad}    {p}" for p in props]
        out.append(f"{pad}  </Properties>")
        for c in self.children:
            out.append(c.xml(w, depth + 1))
        out.append(f"{pad}</Item>")
        return "\n".join(out)


def part(name, pos, size, rgb, anchored=True, collide=True, transparency=0, shape=None, tagged=None, query=True):
    props = [
        cframe("CFrame", pos),
        vec("size", size),
        color("Color3uint8", rgb),
        f'<bool name="Anchored">{"true" if anchored else "false"}</bool>',
        f'<bool name="CanCollide">{"true" if collide else "false"}</bool>',
        f'<bool name="CanQuery">{"true" if query else "false"}</bool>',
        f'<float name="Transparency">{transparency}</float>',
    ]
    if shape is not None:
        props.append(f'<token name="shape">{shape}</token>')
    return Item("Part", name, props, tagged=tagged)


def attachment(name, pos, tagged=None):
    return Item("Attachment", name, [cframe("CFrame", pos)], tagged=tagged)


def value(cls, name, v):
    kind = {"StringValue": "string", "IntValue": "int64", "NumberValue": "double", "BoolValue": "bool"}[cls]
    return Item(cls, name, [f'<{kind} name="Value">{esc(str(v))}</{kind}>'])


def model(name, primary, children):
    m = Item("Model", name, children=[primary] + children)
    m.props.append(lambda w: f'<Ref name="PrimaryPart">{primary.referent}</Ref>')
    return m


WIDTH = 60
LENGTH = 80
WALL = 20


def room(name, obby_type, rgb, length=LENGTH, spawns=12, extra=()):
    """A room along -Z: entered at its back (+Z), left at its front (-Z),
    where its gate stands until the room is cleared."""
    floor = part("Floor", (0, 0, 0), (WIDTH, 1, length), rgb)
    floor.add(
        attachment("Back", (0, 0.5, length / 2)),
        attachment("Front", (0, 0.5, -length / 2)),
        attachment("RespawnPoint", (0, 3.5, length / 2 - 6)),
    )
    for i in range(spawns):
        x = -WIDTH / 2 + 8 + (i % 4) * (WIDTH - 16) / 3
        z = -length / 2 + 12 + (i // 4) * (length - 30) / 3
        floor.add(attachment("ZombieSpawn", (round(x, 2), 3.5, round(z, 2)), tagged=["ZombieSpawn"]))
    dark = tuple(max(0, c - 60) for c in rgb)
    walls = [
        part("WallLeft", (-WIDTH / 2 - 0.5, WALL / 2, 0), (1, WALL, length), dark),
        part("WallRight", (WIDTH / 2 + 0.5, WALL / 2, 0), (1, WALL, length), dark),
        part("Gate", (0, WALL / 2, -length / 2), (WIDTH, WALL, 1), (90, 60, 40)),
    ]
    decor = [
        part("Crate", (-WIDTH / 2 + 4 + i * 13, 2, -length / 4 + (i % 2) * 20), (4, 4, 4), (120, 90, 50), tagged=["Decor"])
        for i in range(4)
    ]
    return model(name, floor, walls + decor + [value("StringValue", "ObbyType", obby_type)] + list(extra))


def start_section(rgb):
    floor = part("Floor", (0, 0, 0), (WIDTH, 1, 40), rgb)
    floor.add(attachment("Front", (0, 0.5, -20)))
    spawn = Item("SpawnLocation", "SpawnLocation", [
        cframe("CFrame", (0, 1, 8)),
        vec("size", (12, 1, 12)),
        color("Color3uint8", (240, 240, 240)),
        '<bool name="Anchored">true</bool>',
        '<bool name="Neutral">true</bool>',
        '<int name="Duration">0</int>',
    ])
    back = part("WallBack", (0, WALL / 2, 20.5), (WIDTH, WALL, 1), tuple(max(0, c - 60) for c in rgb))
    return model("StartSection", floor, [spawn, back])


def chest(name, rgb, at):
    lid = part("Lid", at, (5, 3, 3), rgb)
    return model(name, lid, [])


def perches(rgb):
    """The West's rooftops a Sniper zombie stands on: two at the room's front corners, each
    with its spot on top."""
    found = []
    for side in (-1, 1):
        perch = part("SniperPerch", (side * (WIDTH / 2 - 5), 6, -LENGTH / 2 + 8), (8, 12, 8), tuple(max(0, c - 30) for c in rgb))
        perch.add(attachment("SniperSpot", (0, 9, 0), tagged=["SniperSpot"]))
        found.append(perch)
    return found


def rooms_of(index):
    rgb = FLOORS[index - 1]
    folder = Item("Folder", str(index))
    folder.add(start_section(rgb))
    for n in range(1, 4):
        folder.add(room(f"Enemy{n}", "enemy", rgb, extra=perches(rgb) if index == 5 else ()))
    folder.add(room("Treasure", "treasure", rgb, spawns=0, extra=[
        chest("ChestEpic", (162, 155, 254), (-8, 2, 0)),
        chest("ChestLegendary", (253, 150, 68), (8, 2, 0)),
    ]))
    # A wave room shuts behind its players: a wall at its back, which the code takes away
    # until everyone is in, and the space inside it.
    folder.add(room("Wave", "wave", rgb, spawns=12, extra=[
        part("ArenaBlocker", (0, WALL / 2, LENGTH / 2), (WIDTH, WALL, 1), (90, 60, 40)),
        part("Inside", (0, WALL / 2, 0), (WIDTH, WALL, LENGTH - 2), rgb, collide=False, transparency=1, query=False),
    ]))
    folder.add(room("BossBefore", "bossBefore", rgb, length=30, spawns=0))
    # The boss's room: where it stands, where its rings start, and the floor its goons come
    # up on.
    boss = room("Boss", "boss", rgb, length=140, spawns=8, extra=[
        part("ZombieSummon", (0, 3, -20), (WIDTH - 20, 1, 60), rgb, collide=False, transparency=1, query=False),
    ])
    boss.children[0].add(attachment("BossSpawn", (0, 6, -50)))
    boss.children[0].add(attachment("RingSpawn", (0, 0.6, -50)))
    folder.add(boss)
    return folder


# An R6 body: where each part sits, its size, and the joint that holds it.
R6 = [
    ("Torso", (0, 3, 0), (2, 2, 1)),
    ("Head", (0, 4.5, 0), (2, 1, 1)),
    ("Left Arm", (-1.5, 3, 0), (1, 2, 1)),
    ("Right Arm", (1.5, 3, 0), (1, 2, 1)),
    ("Left Leg", (-0.5, 1, 0), (1, 2, 1)),
    ("Right Leg", (0.5, 1, 0), (1, 2, 1)),
]
JOINTS = [
    ("Neck", "Torso", "Head", (0, 1, 0), (0, -0.5, 0)),
    ("Left Shoulder", "Torso", "Left Arm", (-1, 0.5, 0), (0.5, 0.5, 0)),
    ("Right Shoulder", "Torso", "Right Arm", (1, 0.5, 0), (-0.5, 0.5, 0)),
    ("Left Hip", "Torso", "Left Leg", (-1, -1, 0), (-0.5, 1, 0)),
    ("Right Hip", "Torso", "Right Leg", (1, -1, 0), (0.5, 1, 0)),
]


def zombie(name, rgb):
    root = part("HumanoidRootPart", (0, 3, 0), (2, 2, 1), rgb, anchored=False, transparency=1, collide=False)
    parts = {"HumanoidRootPart": root}
    body = []
    for pname, pos, size in R6:
        p = part(pname, pos, size, rgb if pname != "Torso" else tuple(max(0, c - 30) for c in rgb), anchored=False)
        parts[pname] = p
        body.append(p)
    joints = []

    def joint(jname, p0, p1, c0, c1, parent):
        j = Item("Motor6D", jname, [cframe("C0", c0), cframe("C1", c1)])
        j.props.append(lambda w, a=parts[p0], b=parts[p1]: f'<Ref name="Part0">{a.referent}</Ref>')
        j.props.append(lambda w, a=parts[p0], b=parts[p1]: f'<Ref name="Part1">{b.referent}</Ref>')
        parent.add(j)

    joint("RootJoint", "HumanoidRootPart", "Torso", (0, 0, 0), (0, 0, 0), root)
    for jname, p0, p1, c0, c1 in JOINTS:
        joint(jname, p0, p1, c0, c1, parts["Torso"])
    humanoid = Item("Humanoid", "Humanoid", [
        '<token name="RigType">0</token>',
        '<float name="MaxHealth">100</float>',
        '<float name="Health">100</float>',
        '<float name="WalkSpeed">13</float>',
        '<token name="DisplayDistanceType">2</token>',
    ])
    zname = value("StringValue", "ZombieName", NAMES.get(name, f"{name} Zombie"))
    extra = [shield()] if name == "Shielder" else []
    return model(name, root, body + joints + [humanoid, zname] + extra)


def shield():
    """The Shielder's shield: a slab with a health of its own, held in front of the left
    arm, where the original's ShieldGrip meets the elbow."""
    hitbox = part("Hitbox", (-1.5, 3, -1), (2.6, 4, 0.4), (110, 110, 120), anchored=False, collide=False)
    hitbox.add(attachment("ShieldGrip", (0, 0, 0.5)))
    humanoid = Item("Humanoid", "Humanoid", [
        '<float name="MaxHealth">100</float>',
        '<float name="Health">100</float>',
        '<token name="DisplayDistanceType">2</token>',
    ])
    return model("Shield", hitbox, [humanoid])


# Each gun's models, by the highest number any campaign drops (campaigns.rivet), and how
# long and thick each kind is.
GUNS = {
    "Pistol": (15, (0.4, 0.9, 1.6)),
    "Rifle": (10, (0.4, 0.8, 3.6)),
    "SMG": (10, (0.4, 0.9, 2.4)),
    "Shotgun": (10, (0.5, 0.8, 3.4)),
    "Sniper": (10, (0.4, 0.8, 4.4)),
    "Crystal": (5, (0.6, 0.6, 2.2)),
}


def gun(name, size):
    """A gun: its handle, the point its shots leave from at the front, and where the hand
    holds it."""
    handle = part("Handle", (0, 0, 0), size, (60, 60, 66), anchored=False, collide=False)
    handle.add(
        attachment("Muzzle", (0, 0.1, -size[2] / 2)),
        attachment("Grip", (0, -0.2, size[2] / 4)),
    )
    return model(name, handle, [])


def write(path, item):
    w = Writer()
    # Give every Item its referent first, so a Ref can name one written later.
    def give(i):
        i.referent = w.ref()
        for c in i.children:
            give(c)
    give(item)
    text = '<roblox version="4">\n' + item.xml(w, 1) + "\n</roblox>\n"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


# The zombies each campaign spawns: its kinds, its special ones and its boss.
CAMPAIGN_ZOMBIES = [
    ["Zombie", "Fast", "Strong", "Bomber", "Shielder", "Splitter", "SplitterBaby", "Boss"],
    ["Zombie", "Fast", "AoE", "Gravity", "Taser", "Boss"],
    ["Zombie", "Fast", "AoE", "Flamecaster", "Meteor", "Boss"],
    ["Zombie", "Fast", "Strong", "AoE", "Projectile", "Blizzard", "MegaSnowball", "Boss"],
    ["Zombie", "Gunslinger", "Shotgun", "Lasso", "Sniper", "Boss"],
    ["Zombie", "Fast", "Projectile", "Strong", "DarkMagic", "Enchanter", "Boss"],
]


def main():
    place = HERE / "mission/place/ServerStorage"
    rooms = Item("Folder", "Rooms", children=[rooms_of(i) for i in range(1, CAMPAIGNS + 1)])
    write(place / "Rooms.rbxmx", rooms)
    zombies = Item("Folder", "Zombies", children=[
        Item("Folder", str(i + 1), children=[zombie(n, ZOMBIES[n]) for n in names])
        for i, names in enumerate(CAMPAIGN_ZOMBIES)
    ])
    write(place / "Zombies.rbxmx", zombies)
    items = Item("Folder", "Items", children=[
        gun(f"{kind}{n}", size) for kind, (count, size) in GUNS.items() for n in range(1, count + 1)
    ])
    write(HERE / "mission/place/ReplicatedStorage/Items.rbxmx", items)


main()
