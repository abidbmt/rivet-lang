#!/usr/bin/env python3
"""Write compiler/roblox/api.txt: Roblox's API as Rivet's compiler reads it.

    python3 tools/roblox-api.py <API-Dump.json> <creator-docs> [<version>]

Two sources (compiler/roblox/README.md says which and how to fetch them):

- Roblox's API dump: classes, their members with exact types, and enums.
- Roblox's Creator Documentation (github.com/Roblox/creator-docs, CC BY 4.0),
  its reference YAML under content/en-us/reference/engine: the data types
  (Vector3, Color3, ...), the libraries (math, task, ...) and the globals, which
  the dump lacks, and the element types of lists the dump calls `Objects`.

The dump is of the build the docs name in STUDIO_VERSION, unless <version>
names another: the server's, from the Roblox-Client-Tracker, when Roblox's own
sources do not name it yet. The docs may then be a build behind.

It also writes compiler/roblox/saved.txt, each property a place file holds with
the type it is saved as, and compiler/roblox/rollouts.txt: Roblox's switches for a change it
rolls out (properties of type Enum.RolloutState on a service, which a place
file holds), which `rivet test --roblox --next` turns on.

What a game script may use is written, and what only a Studio plugin may
(PluginSecurity), its line ending in ` plugin`; a property a plugin may set
and a game only read ends in ` plugin-set`. No member that needs Roblox's own
security, nothing deprecated, nothing not scriptable. A type Rivet cannot
say yet is written `any`.

Needs PyYAML.
"""
import json
import os
import re
import sys

import yaml

OUT = os.path.join(os.path.dirname(__file__), "..", "compiler", "roblox", "api.txt")
ROLLOUTS = os.path.join(os.path.dirname(OUT), "rollouts.txt")
SAVED = os.path.join(os.path.dirname(OUT), "saved.txt")

PRIMITIVES = {
    "bool": "bool",
    "boolean": "bool",
    "int": "int",
    "int64": "int",
    "float": "number",
    "double": "number",
    "number": "number",
    "string": "string",
    "buffer": "buffer",
    "null": "()",
    "()": "()",
    "void": "()",
}

# Library functions whose number is always whole, from the docs' prose: bit32
# "treats numbers as unsigned 32-bit integers" (bit32's description), and the
# buffer reads each read "an 8-bit signed integer" ... "a 32-bit unsigned
# integer", readbits "into an unsigned integer", and `len` "the size of the
# buffer in bytes". Rivet gives an `int` where the docs say `number`.
WHOLE_RESULTS = {
    ("bit32", f) for f in ("arshift", "band", "bnot", "bor", "bxor", "byteswap", "countlz", "countrz",
                           "extract", "replace", "lrotate", "lshift", "rrotate", "rshift")
} | {
    ("buffer", f) for f in ("len", "readbits", "readi8", "readu8", "readi16", "readu16", "readi32", "readu32")
}

# Where the docs' prose says more than their types, the signatures Rivet uses,
# each from the function's description in the docs: a library's function, a
# class's method or a data type's method, by its owner's name. A name listed
# more than once has a form for each count of arguments.
OVERRIDES = {
    # Luau's own library, as Luau types it: Luau 0.750's
    # Analysis/src/EmbeddedBuiltinDefinitions.cpp (`declare table`) and
    # Analysis/src/BuiltinDefinitions.cpp (the string library). The docs type
    # a table `any`, and some of their parameters as needed that Luau's `T?`
    # lets a call leave out. A table of values is a list here, `{V}` `[V]`,
    # and a place in it, which Luau types `number`, is an `int`.
    #
    # find: <V>(haystack: {V}, needle: V, init: number?) -> number?
    ("table", "find"): [
        "find[V](haystack: [V], needle: V, init: int = default) -> int?",
    ],
    # remove: <V>(t: {V}, number?) -> V?
    ("table", "remove"): [
        "remove[V](t: [V], pos: int = default) -> V?",
    ],
    # insert: (<V>(t: {V}, value: V) -> ()) & (<V>(t: {V}, pos: number, value: V) -> ())
    ("table", "insert"): [
        "insert[V](t: [V], value: V) -> ()",
        "insert[V](t: [V], pos: int, value: V) -> ()",
    ],
    # concat: <V>(t: {V}, sep: string?, i: number?, j: number?) -> string
    ("table", "concat"): [
        "concat[V](t: [V], sep: string = default, i: int = default, j: int = default) -> string",
    ],
    # sort: <V>(t: {V}, comp: ((V, V) -> boolean)?) -> ()
    ("table", "sort"): [
        "sort[V](t: [V], comp: (fn(V, V) -> bool)? = default) -> ()",
    ],
    # create: <V>(count: number, value: V?) -> {V}
    ("table", "create"): [
        "create[V](count: int, value: V = default) -> [V]",
    ],
    # move: <V>(src: {V}, a: number, b: number, t: number, dst: {V}?) -> {V}
    ("table", "move"): [
        "move[V](src: [V], a: int, b: int, t: int, dst: [V] = default) -> [V]",
    ],
    # maxn: <V>(t: {V}) -> number
    ("table", "maxn"): [
        "maxn[V](t: [V]) -> number",
    ],
    # clone: <T>(T) -> T in BuiltinDefinitions.cpp, "which act ... like
    # generics that are constrained to the top table type": here a list's
    # and a map's.
    ("table", "clone"): [
        "clone[V](t: [V]) -> [V]",
        "clone[K, V](t: [K: V]) -> [K: V]",
    ],
    # split: (string, string?) -> {string}, a table of strings indexed by
    # number (`TableIndexer{numberType, stringType}`).
    ("string", "split"): [
        "split(s: string, separator: string = default) -> [string]",
    ],
    # "If no match is found, the function returns `nil`" (string.match);
    # "If no match is found, it returns `nil`" (string.find). The checker
    # reads a written pattern and gives each capture (check.rs
    # pattern_result); these are what any other pattern gives first.
    ("string", "match"): [
        "match(s: string, pattern: string, init: int = default) -> string?",
    ],
    ("string", "find"): [
        "find(s: string, pattern: string, init: int = default, plain: bool = default) -> (int, int)?",
    ],
    # "The numbers to combine with bitwise AND" (OR, XOR; btest: "Returns
    # whether the bitwise AND of its operands is different from zero"): the
    # docs type the one parameter `Tuple`, any count of numbers.
    ("bit32", "band"): ["band(...: number) -> number"],
    ("bit32", "bor"): ["bor(...: number) -> number"],
    ("bit32", "bxor"): ["bxor(...: number) -> number"],
    ("bit32", "btest"): ["btest(...: number) -> bool"],
    # "all (or the first `n`, if given) occurrences": `n` may be left out.
    ("string", "gsub"): [
        "gsub(s: string, pattern: string, replacement: any, n: int = default) -> (string, int)",
    ],
    ("math", "random"): [
        # "When called without arguments, returns ... real number in the range
        # of 0 to 1"; "with an integer number m, returns ... integer in the
        # range of 1 to m"; "with two integer numbers m and n, returns ...
        # integer in the range of m to n".
        "random() -> number",
        "random(m: int) -> int",
        "random(m: int, n: int) -> int",
    ],
    # "Yields the current thread until the given duration (in seconds) has
    # elapsed": the docs give it no Yields tag, which methods have.
    ("task", "wait"): [
        "wait(duration: number = default) -> number yields",
    ],
    # "Returns a pseudorandom integer uniformly distributed over `[min, max]`
    # ... Both arguments are truncated toward zero to whole numbers".
    ("Random", "NextInteger"): [
        "NextInteger(min: number, max: number) -> int",
    ],
    # "creates a copy of an instance ... The copy of the root instance is
    # returned"; "if the instance itself has Archivable set to false, this
    # method will return nil". `Self` is the class it is called on.
    ("Instance", "Clone"): [
        "Clone() -> Self?",
    ],
    # "If the child does not exist, it will yield the current thread until it
    # does. If the `timeOut` parameter is specified, this method will time out
    # after the specified number of seconds and return `nil`"; `timeOut` is
    # "An optional time out parameter". So with the name alone it gives the
    # child, never `nil`.
    ("Instance", "WaitForChild"): [
        "WaitForChild(childName: string) -> Instance",
        "WaitForChild(childName: string, timeOut: number) -> Instance?",
    ],
    # "returns an event that behaves exactly like the Changed event, except
    # that it only fires when the given property changes"; "this event will
    # not pass any arguments to a connected function".
    ("Object", "GetPropertyChangedSignal"): [
        "GetPropertyChangedSignal(property: string) -> event()",
    ],
    # "This method returns an event that behaves exactly like the Changed
    # event, except that it only fires when the specific given attribute
    # changes; effectively it is similar to GetPropertyChangedSignal() but for
    # attributes."
    ("Instance", "GetAttributeChangedSignal"): [
        "GetAttributeChangedSignal(attribute: string) -> event()",
    ],
    # "Returns a signal that fires when a given tag is added to an instance"
    # (and "... removed from an instance"); the docs' sample, "Deadly Bricks
    # using CollectionService", connects `onInstanceAdded(object)` and
    # `onInstanceRemoved(object)`, each given the Instance, which Rivet's
    # tag structs read on Roblox too (runtime.rs, `rivet_tags`).
    ("CollectionService", "GetInstanceAddedSignal"): [
        "GetInstanceAddedSignal(tag: string) -> event(Instance)",
    ],
    ("CollectionService", "GetInstanceRemovedSignal"): [
        "GetInstanceRemovedSignal(tag: string) -> event(Instance)",
    ],
    # Data stores. A key's value is whatever was saved, `any`; its info is a
    # DataStoreKeyInfo, nil for a key that isn't there and always nil in an
    # OrderedDataStore: "Ordered data stores don't support versioning and
    # metadata, so DataStoreKeyInfo is always nil for keys in an
    # OrderedDataStore" (cloud-services/data-stores/index.md, "Metadata").
    #
    # "This function returns the latest value of the provided key and a
    # DataStoreKeyInfo instance. If the key does not exist or if the latest
    # version has been marked as deleted, both return values will be nil."
    ("GlobalDataStore", "GetAsync"): [
        "GetAsync(key: string, options: DataStoreGetOptions = default) -> (any, DataStoreKeyInfo?)",
    ],
    # "The callback function accepts two arguments: Current value of the key
    # prior to the update. DataStoreKeyInfo instance that contains the latest
    # version information"; "In turn, the callback function returns up to
    # three values: The new value to set for the key. An array of UserIds to
    # associate with the key. DataStoreKeyInfo:GetUserIds() should be
    # returned unless the existing IDs are being changed; otherwise all
    # existing IDs will be cleared. A Luau table containing metadata ...
    # DataStoreKeyInfo:GetMetadata() should be returned unless the existing
    # metadata is being changed; otherwise all existing metadata will be
    # cleared. If the callback returns nil instead, the current server will
    # stop attempting to update the key." Rivet asks for all three, as the
    # guide says: "you must always update metadata definitions with a value,
    # even when there are no changes to the current value. If you don't, you
    # lose the current value" (index.md, "Metadata"). It returns "The updated
    # value of the entry in the data store with the given key and a
    # DataStoreKeyInfo instance".
    # "Optional parameter. If set, data pages with a value less than
    # minValue will be excluded", and the same of maxValue (the docs' own
    # words; the dump marks neither optional). An ordered store holds whole
    # numbers.
    ("OrderedDataStore", "GetSortedAsync"): [
        "GetSortedAsync(ascending: bool, pagesize: int, minValue: int = default, maxValue: int = default)"
        " -> DataStorePages?",
    ],
    ("GlobalDataStore", "UpdateAsync"): [
        "UpdateAsync(key: string, transformFunction: fn(any, DataStoreKeyInfo?) -> (any, [UserId], [string: any])?)"
        " -> (any, DataStoreKeyInfo?)",
    ],
    # "The value of the data store prior to deletion and a DataStoreKeyInfo
    # instance"; "If the previous values were already deleted ... the
    # function will return nil, nil for value and DataStoreKeyInfo
    # respectively."
    ("GlobalDataStore", "RemoveAsync"): [
        "RemoveAsync(key: string) -> (any, DataStoreKeyInfo?)",
    ],
    # "Increments the value of a key by the provided amount (both must be
    # integers)", returning "The updated value of the entry"; "GetAsync(),
    # IncrementAsync(), and RemoveAsync() return a second value in the
    # DataStoreKeyInfo object" (index.md, "Metadata"). userIds: "A table of
    # UserIds" (the same, for SetAsync).
    ("GlobalDataStore", "IncrementAsync"): [
        "IncrementAsync(key: string, delta: int = default, userIds: [UserId] = default,"
        " options: DataStoreIncrementOptions = default) -> (int, DataStoreKeyInfo?)",
    ],
    # Returns "The version identifier of the newly created version";
    # OrderedDataStores "do not support versioning", and give none.
    ("GlobalDataStore", "SetAsync"): [
        "SetAsync(key: string, value: any, userIds: [UserId] = default,"
        " options: DataStoreSetOptions = default) -> string?",
    ],
    # "The value of the key at the specified version and a DataStoreKeyInfo
    # instance"; "nil if no available version was current at the requested
    # time".
    ("DataStore", "GetVersionAsync"): [
        "GetVersionAsync(key: string, version: string) -> (any, DataStoreKeyInfo?)",
    ],
    ("DataStore", "GetVersionAtTimeAsync"): [
        "GetVersionAtTimeAsync(key: string, timestamp: int) -> (any, DataStoreKeyInfo?)",
    ],
    # "An array of UserIds associated with the object": `Player.UserId`.
    ("DataStoreKeyInfo", "GetUserIds"): [
        "GetUserIds() -> [UserId]",
    ],
    # Metadata is a "Dictionary": "Metadata should be in key-value pair form",
    # with a "Key name" of at most 50 characters (error-codes-and-limits.md,
    # "Metadata limits").
    ("DataStoreKeyInfo", "GetMetadata"): [
        "GetMetadata() -> [string: any]",
    ],
    ("DataStoreSetOptions", "GetMetadata"): [
        "GetMetadata() -> [string: any]",
    ],
    ("DataStoreSetOptions", "SetMetadata"): [
        "SetMetadata(attributes: [string: any]) -> ()",
    ],
    ("DataStoreIncrementOptions", "GetMetadata"): [
        "GetMetadata() -> [string: any]",
    ],
    ("DataStoreIncrementOptions", "SetMetadata"): [
        "SetMetadata(attributes: [string: any]) -> ()",
    ],
    # "Contains the results of a raycast operation, or `nil` if no eligible
    # `Class.BasePart` or `Class.Terrain` cell was hit" (Raycast; the three
    # shapecasts say the same): the docs type each `RaycastResult?`, which the
    # dump calls a Variant.
    ("WorldRoot", "Raycast"): [
        "Raycast(origin: Vector3, direction: Vector3, raycastParams: RaycastParams = default) -> RaycastResult?",
    ],
    ("WorldRoot", "Blockcast"): [
        "Blockcast(cframe: CFrame, size: Vector3, direction: Vector3, params: RaycastParams = default) -> RaycastResult?",
    ],
    ("WorldRoot", "Spherecast"): [
        "Spherecast(position: Vector3, radius: number, direction: Vector3, params: RaycastParams = default) -> RaycastResult?",
    ],
    ("WorldRoot", "Shapecast"): [
        "Shapecast(part: BasePart, direction: Vector3, params: RaycastParams = default, cframeOverride: any = default, sizeOverride: any = default) -> RaycastResult?",
    ],
}

# The `Methods` that never give nil, though their type is a class. Everything
# else of a class type that a function gives back is optional.
NEVER_NIL = {
    ("ServiceProvider", "GetService"),
    # "loads the given Animation onto this Animator, returning a playable
    # AnimationTrack"; it returns "A new AnimationTrack", and where it can't,
    # outside the Workspace, it throws an error.
    ("Animator", "LoadAnimation"),
}

# The ids Roblox hands out, each a type of its own built into Rivet
# (BUILT_IN_KINDS in compiler/src/types.rs), so one never passes for another:
# a whole number, or a list of them, whose name ends in one of these words
# (`placeId`, `templatePlaceID`, `receiverUserId`, `userIds`). A number of any
# other name stays `int`.
ID_WORDS = [
    ("placeid", "PlaceId"),
    ("universeid", "UniverseId"),
    ("userid", "UserId"),
    ("productid", "ProductId"),
    ("gamepassid", "GamePassId"),
    ("badgeid", "BadgeId"),
    ("groupid", "GroupId"),
    ("assetid", "AssetId"),
]

# Where the name says nothing, or not which id: the kind by owner and member,
# and for a parameter by its name too. None keeps the number plain.
ID_MEMBERS = {
    # "This property describes the ID of the experience (universe) that the
    # place running on the server belongs to" (DataModel.yaml, GameId).
    ("DataModel", "GameId"): "UniverseId",
    # "the UserId of the Player that owns the private server".
    ("DataModel", "PrivateServerOwnerId"): "UserId",
    # A `User`'s id in its domain, Roblox's for a player: `Player.User.Id`.
    ("User", "Id"): "UserId",
    # What these give back: "the UserId of the user", "the PlaceId of the
    # new place", "The asset ID of the selected asset", "the list of user IDs".
    ("Players", "GetUserIdFromNameAsync"): "UserId",
    ("StudioService", "GetUserId"): "UserId",
    ("AudioDeviceInput", "GetUserIdAccessList"): "UserId",
    ("AssetService", "CreatePlaceAsync"): "PlaceId",
    ("AssetService", "CreatePlaceInPlayerInventoryAsync"): "PlaceId",
    ("CaptureService", "InternalGetStartPlaceIdAsync"): "PlaceId",
    ("Plugin", "PromptForExistingAssetId"): "AssetId",
    ("Plugin", "PromptForExistingAssetIdAsync"): "AssetId",
    # The id of the kind `infoType` names: an asset's, a developer
    # product's, a game pass's, a bundle's or a subscription's.
    ("MarketplaceService", "GetProductInfoAsync", "assetId"): None,
}


def kind_of(owner, member, name, t):
    """`t`, a whole number or a list of them, as the id it holds. `name` is
    a parameter's name, a property's or field's own, or None for what a
    function gives back."""
    if (owner, member, name) in ID_MEMBERS:
        kind = ID_MEMBERS[(owner, member, name)]
    elif (owner, member) in ID_MEMBERS and name in (None, member):
        kind = ID_MEMBERS[(owner, member)]
    else:
        lower = (name or "").lower()
        kind = next((k for w, k in ID_WORDS if lower.endswith(w) or lower.endswith(w + "s")), None)
    if kind is None:
        return t
    base = t.rstrip("?")
    if base in ("int", "number"):
        return kind + t[len(base):]
    if base in ("[int]", "[number]"):
        return "[" + kind + "]" + t[len(base):]
    return t


# Roblox's angles, each in the unit Roblox keeps it in: Rivet's `Radians` or
# `Degrees` in place of `number`, so degrees never pass for radians. Keyed by
# owner and member; a property is "prop", a parameter its name, and what a
# function gives "->", a list for a tuple with None where a value is no angle.
# Each comes from the docs' words (creator-docs at the commit README.md
# names), quoted; where the docs give no unit, from a guide's words or from
# what a server of 0.751.0.7511587 kept on 2026-12-15 (`compiler/roblox/angles.luau`):
# a value of 1000 read back clamped to 180 or 360 is in degrees, and a hinge
# whose attachments are turned 90 degrees apart reads `CurrentAngle` 90.
# A speed in radians or degrees a second is no angle and stays a number.
R, D = "Radians", "Degrees"
ANGLES = {
    # "Rotation angle around the X axis in radians." (and Y, Z)
    **{("CFrame", f): {"rx": R, "ry": R, "rz": R}
       for f in ("Angles", "fromEulerAngles", "fromEulerAnglesXYZ", "fromEulerAnglesYXZ", "fromOrientation")},
    # "The rotation angle in radians."
    ("CFrame", "fromAxisAngle"): {"r": R},
    # "The X-axis rotation angle in radians." (and Y, Z)
    **{("CFrame", f): {"->": [R, R, R]}
       for f in ("ToEulerAngles", "ToEulerAnglesXYZ", "ToEulerAnglesYXZ", "ToOrientation")},
    # "The rotation angle in radians."
    ("CFrame", "ToAxisAngle"): {"->": [None, R]},
    # "The angle in radians between the two orientations"
    ("CFrame", "AngleBetween"): {"->": R},
    # "The angle in radians between the two vectors"
    ("Vector2", "Angle"): {"->": R},
    ("Vector3", "Angle"): {"->": R},
    ("vector", "angle"): {"->": R},
    # math.sin, cos, tan: "The angle in radians"; asin, acos, atan, atan2:
    # "The angle in radians whose sine is x", "The arc tangent of x in radians".
    ("math", "sin"): {"x": R},
    ("math", "cos"): {"x": R},
    ("math", "tan"): {"x": R},
    ("math", "asin"): {"->": R},
    ("math", "acos"): {"->": R},
    ("math", "atan"): {"->": R},
    ("math", "atan2"): {"->": R},
    # rad: "The angle in degrees to convert", "The angle x converted to
    # radians"; deg the other way.
    ("math", "rad"): {"x": D, "->": R},
    ("math", "deg"): {"x": R, "->": D},
    # "Displays the current rotation of the motor in radians", "The desired
    # angle to turn the motor to in radians", "The target angle, in radians"
    ("Motor", "CurrentAngle"): {"prop": R},
    ("Motor", "DesiredAngle"): {"prop": R},
    ("Motor", "SetDesiredAngle"): {"value": R},
    # "Displays the angle that the motor is at in radians"
    ("VelocityMotor", "CurrentAngle"): {"prop": R},
    # "The base angle of the DynamicRotate object, in radians"
    ("DynamicRotate", "BaseAngle"): {"prop": R},
    # "The angle, in radians, that the handle has rotated around its axis"
    ("ArcHandles", "MouseDrag"): {"relativeAngle": R},
    # "sets how many degrees in the vertical direction", "along the longest",
    # "in the diagonal direction"
    ("Camera", "FieldOfView"): {"prop": D},
    ("Camera", "MaxAxisFieldOfView"): {"prop": D},
    ("Camera", "DiagonalFieldOfView"): {"prop": D},
    # "Measured in degrees"; LowerAngle and UpperAngle "degrees". CurrentAngle:
    # attachments turned 90 degrees apart read 90.
    **{("HingeConstraint", p): {"prop": D} for p in ("LowerAngle", "UpperAngle", "TargetAngle", "CurrentAngle")},
    # "Signed angle (in degrees)", "Lower limit for the angle (in degrees)",
    # "Target angle (in degrees)", "Upper limit"; InclinationAngle "from -180
    # to 180" (physics/constraints/cylindrical.md), 1000 reads 180.
    **{("CylindricalConstraint", p): {"prop": D}
       for p in ("CurrentAngle", "LowerAngle", "TargetAngle", "UpperAngle", "InclinationAngle")},
    # UpperAngle: "80 degrees is approximately how much the wrist should be
    # able to bend" (animation/inverse-kinematics.md); the twist limits: 1000
    # reads 180.
    **{("BallSocketConstraint", p): {"prop": D} for p in ("UpperAngle", "TwistLowerAngle", "TwistUpperAngle")},
    # 1000 reads 180.
    ("RodConstraint", "LimitAngle0"): {"prop": D},
    ("RodConstraint", "LimitAngle1"): {"prop": D},
    # "The current angle, in degrees", "the maximum angle (in degrees)"
    ("TorsionSpringConstraint", "CurrentAngle"): {"prop": D},
    ("TorsionSpringConstraint", "MaxAngle"): {"prop": D},
    # "The max angle, in degrees, of the constraint's limiting cone"
    ("UniversalConstraint", "MaxAngle"): {"prop": D},
    # "A street lamp spotlight with a 30 degree angle of emission", "a 0
    # degree angle of emission" (effects/light-sources.md); 1000 reads 180.
    ("SpotLight", "Angle"): {"prop": D},
    ("SurfaceLight", "Angle"): {"prop": D},
    # "if set to 90, a quarter cylinder will render"; 1000 reads 360.
    ("CylinderHandleAdornment", "Angle"): {"prop": D},
    # 1000 reads 180, for RotateAxis.
    ("DragDetector", "MinDragAngle"): {"prop": D},
    ("DragDetector", "MaxDragAngle"): {"prop": D},
    # "Determines the number of degrees by which the GuiObject is rotated",
    # "element, in degrees", "the clockwise rotation in degrees",
    # "degrees relative to the local space"
    ("GuiObject", "Rotation"): {"prop": D},
    ("GuiBase2d", "AbsoluteRotation"): {"prop": D},
    ("UIGradient", "Rotation"): {"prop": D},
    ("UIDragDetector", "DragRotation"): {"prop": D},
    # "the rotation angle of the decal texture in degrees"
    ("Decal", "Rotation"): {"prop": D},
    # "The rotation angle in degrees"
    ("EditableImage", "DrawImageTransformed"): {"rotation": D},
    # "The number of degree the gesture has rotated"
    ("UserInputService", "TouchRotate"): {"rotation": D},
    # "constrained to values between 0° and 89°"; StarterPlayer's sets it:
    # "degrees".
    ("Humanoid", "MaxSlopeAngle"): {"prop": D},
    ("StarterPlayer", "CharacterMaxSlopeAngle"): {"prop": D},
    # "The geographic latitude, in degrees"
    ("Lighting", "GeographicLatitude"): {"prop": D},
    # "The perceived angular size of the sun ..., in degrees", "in degrees"
    ("Sky", "SunAngularSize"): {"prop": D},
    ("Sky", "MoonAngularSize"): {"prop": D},
    # "An angle in degrees which affects the smooth shading"
    ("PartOperation", "SmoothingAngle"): {"prop": D},
    # "the canvas-space angle, in degrees", "the angle, in degrees, over which"
    ("ParticleEmitter2D", "EmissionAngle"): {"prop": D},
    ("ParticleEmitter2D", "SpreadAngle"): {"prop": D},
    # "The angle, in degrees, that rotation drags snap to"; "the angle in
    # degrees by which Studio's rotation tool will rotate"
    ("DraggerService", "AngleSnapIncrement"): {"prop": D},
    ("StudioService", "RotateIncrement"): {"prop": D},
}

# Numbers whose docs say "radians" or "degree" but that are no angle: speeds
# and accelerations, and "the degree to which". The tool names any other
# number whose docs say a unit of angle and that ANGLES leaves out.
NOT_ANGLES = {
    ("CylindricalConstraint", "AngularSpeed"), ("CylindricalConstraint", "AngularVelocity"),
    ("CylindricalConstraint", "MotorMaxAngularAcceleration"),
    ("HingeConstraint", "AngularSpeed"), ("HingeConstraint", "AngularVelocity"),
    ("HingeConstraint", "MotorMaxAcceleration"), ("Motor", "MaxVelocity"),
    ("UserInputService", "TouchRotate velocity"),
    ("Beam", "LightEmission"), ("Beam", "LightInfluence"),
    ("Trail", "LightEmission"), ("Trail", "LightInfluence"),
    ("Explosion", "BlastPressure"), ("Explosion", "BlastRadius"),
    ("Humanoid", "WalkSpeed"), ("SoundService", "DopplerScale"),
    ("PhysicalProperties", "AcousticAbsorption"),
}


ANGLES_USED = set()


def angle(owner, member, key, t):
    """The angle's unit in place of the number type `t`, where ANGLES names
    one; `t` otherwise."""
    unit = ANGLES.get((owner, member), {}).get(key)
    if unit is None:
        return t
    ANGLES_USED.add((owner, member))
    assert t == "number", f"{owner}.{member} {key}: {t} is no number"
    return unit


def angles_given(owner, member, t):
    """What a function gives, `t`, with the angles ANGLES names in it."""
    unit = ANGLES.get((owner, member), {}).get("->")
    if unit is None:
        return t
    ANGLES_USED.add((owner, member))
    if isinstance(unit, list):
        parts = [p.strip() for p in t.strip("()").split(",")]
        assert len(parts) == len(unit), f"{owner}.{member} gives {t}"
        assert all(u is None or p == "number" for p, u in zip(parts, unit)), f"{owner}.{member} gives {t}"
        return "(" + ", ".join(p if u is None else u for p, u in zip(parts, unit)) + ")"
    assert t == "number", f"{owner}.{member} gives {t}, no number"
    return unit

def load_docs(root):
    def folder(name):
        out = {}
        for f in sorted(os.listdir(os.path.join(root, name))):
            if f.endswith(".yaml"):
                d = yaml.safe_load(open(os.path.join(root, name, f), encoding="utf-8"))
                out[d["name"]] = d
        return out

    return folder("classes"), folder("datatypes"), folder("libraries"), folder("globals")


def main():
    dump_path, docs_root = sys.argv[1], sys.argv[2]
    dump = json.load(open(dump_path, encoding="utf-8"))
    engine = os.path.join(docs_root, "content", "en-us", "reference", "engine")
    doc_classes, doc_datatypes, doc_libraries, doc_globals = load_docs(engine)
    studio = open(os.path.join(engine, "STUDIO_VERSION")).read().split()
    version = sys.argv[3] if len(sys.argv) > 3 else studio[0]

    classes = {c["Name"]: c for c in dump["Classes"]}
    enums = {e["Name"] for e in dump["Enums"]}
    datatypes = set(doc_datatypes) - {"Enum", "EnumItem", "Enums", "Instance"}

    def docs_type(t):
        """A type as the docs write it, in Rivet's type syntax, or None."""
        t = t.strip()
        if t.endswith("?"):
            inner = docs_type(t[:-1])
            return None if inner is None else inner + "?"
        m = re.fullmatch(r"(?:List|Array)<(.+)>", t) or re.fullmatch(r"\{\s*([\w.]+)\s*\}", t)
        if m:
            inner = docs_type(m.group(1))
            return None if inner is None else "[" + inner + "]"
        if t in PRIMITIVES:
            return PRIMITIVES[t]
        if t.startswith("Enum."):
            return t if t[5:] in enums else None
        if t.startswith("Datatype."):
            return t[9:] if t[9:] in datatypes else None
        if t.startswith("Class."):
            return t[6:] if t[6:] in classes else None
        if t in ("Instances", "Objects"):
            return "[Instance]"
        if t in classes or t in datatypes:
            return t
        if t in enums:
            return "Enum." + t
        return None

    def dump_type(vt):
        if isinstance(vt, list):
            return "(" + ", ".join(dump_type(v) for v in vt) + ")"
        cat, name = vt["Category"], vt["Name"]
        if cat == "Primitive":
            return PRIMITIVES.get(name, "any")
        if cat == "Class":
            return name if name in classes else "Instance"
        if cat == "Enum":
            return "Enum." + name if name in enums else "any"
        if cat == "DataType":
            if name == "Objects":
                return "[Instance]"
            return name if name in datatypes else "any"
        return "any"

    def doc_member(cls, kind, name):
        d = doc_classes.get(cls)
        if not d:
            return None
        sep = ":" if kind in ("methods", "callbacks") else "."
        for m in d.get(kind) or []:
            if m["name"] == cls + sep + name:
                return m
        return None

    def params(owner, member, ps, docs=None):
        out = []
        for i, p in enumerate(ps):
            t = dump_type(p["Type"])
            if docs is not None and i < len(docs.get("parameters") or []):
                dt = docs_type(docs["parameters"][i]["type"] or "")
                if dt is not None and dt.rstrip("?") == t.rstrip("?") or (dt or "").startswith("["):
                    t = dt
            name = p["Name"]
            t = kind_of(owner, member, name, t)
            t = angle(owner, member, name, t)
            # The dump's `Tuple`, always last, is any count of values, as
            # `BindableEvent:Fire(...)` takes and its `Event` gives.
            if p["Type"] == {"Category": "Group", "Name": "Tuple"} and i == len(ps) - 1:
                name, t = "...", "any"
            if name == "...":
                out.append("...: " + t)
            elif "Default" in p:
                out.append(f"{name}: {t} = default")
            else:
                out.append(f"{name}: {t}")
        return "(" + ", ".join(out) + ")"

    def returns(cls, fname, vt, docs):
        t = dump_type(vt)
        if docs is not None:
            rs = docs.get("returns") or []
            if len(rs) == 1:
                dt = docs_type(rs[0]["type"] or "")
                # The docs name list elements the dump calls `Objects`, and say
                # where a value of another type may be nil.
                if dt is not None and (dt.startswith("[") or dt.rstrip("?") == t):
                    t = dt
        if (
            isinstance(vt, dict)
            and vt["Category"] == "Class"
            and (cls, fname) not in NEVER_NIL
            and not t.endswith("?")
        ):
            t += "?"
        return angles_given(cls, fname, kind_of(cls, fname, None, t))

    # Which scripts may use a member: "game" for any script, "plugin" for a
    # Studio plugin alone (PluginSecurity), or None.
    def usable(m):
        tags = set(m.get("Tags") or [])
        if tags & {"Deprecated", "NotScriptable"}:
            return None
        sec = m.get("Security")
        if isinstance(sec, dict):
            sec = sec.get("Read")
        if sec in (None, "None"):
            return "game"
        if sec == "PluginSecurity":
            return "plugin"
        return None

    out = []
    w = out.append
    w("-- Roblox's API, as the Rivet compiler reads it. Written by tools/roblox-api.py; do not edit.")
    if version == studio[0]:
        w(f"-- Roblox {version} ({studio[1] if len(studio) > 1 else '?'}): Roblox's API dump of that build,")
        w("-- and Roblox Creator Documentation (github.com/Roblox/creator-docs), CC BY 4.0, Roblox Corporation.")
    else:
        w(f"-- Roblox {version}: Roblox's API dump of that build, from the Roblox-Client-Tracker,")
        w(f"-- and Roblox Creator Documentation (github.com/Roblox/creator-docs) of Studio {studio[0]},")
        w("-- CC BY 4.0, Roblox Corporation.")
    w("")

    for c in sorted(dump["Classes"], key=lambda c: c["Name"]):
        tags = set(c.get("Tags") or [])
        if tags & {"Deprecated", "NotBrowsable"} and c["Name"] not in ("Instance",):
            # Kept as a superclass where something usable inherits it.
            pass
        line = f"class {c['Name']} {c['Superclass'] if c['Superclass'] != '<<<ROOT>>>' else '-'}"
        if "NotCreatable" not in tags and "Service" not in tags:
            line += " creatable"
        if "Service" in tags:
            line += " service"
        if "Deprecated" in tags:
            line += " deprecated"
        w(line)
        for m in sorted(c["Members"], key=lambda m: (m["MemberType"], m["Name"])):
            who = usable(m)
            if not who:
                continue
            # A member only a Studio plugin may use ends in ` plugin`.
            only = " plugin" if who == "plugin" else ""
            kind, name = m["MemberType"], m["Name"]
            if kind == "Property":
                t = dump_type(m["ValueType"])
                docs = doc_member(c["Name"], "properties", name)
                if docs and docs.get("type"):
                    dt = docs_type(docs["type"])
                    if dt is not None and dt.rstrip("?") == t:
                        t = dt
                if m["ValueType"]["Category"] == "Class" and not t.endswith("?"):
                    t += "?"
                t = kind_of(c["Name"], name, name, t)
                t = angle(c["Name"], name, "prop", t)
                sec = m.get("Security") or {}
                fixed = "ReadOnly" in (m.get("Tags") or [])
                readonly = fixed or sec.get("Write") not in ("None", "PluginSecurity")
                # A plugin may set what a game may only read.
                plugin_set = not readonly and not only and sec.get("Write") == "PluginSecurity"
                w(
                    f"  prop {name}: {t}"
                    + (" readonly" if readonly else "")
                    + (" plugin-set" if plugin_set else "")
                    + only
                )
            elif kind == "Function":
                docs = doc_member(c["Name"], "methods", name)
                ps = params(c["Name"], name, m["Parameters"], docs)
                # A method that may yield lets any other code run before it returns.
                yields = " yields" if {"Yields", "CanYield"} & set(m.get("Tags") or []) else ""
                if (c["Name"], name) in OVERRIDES:
                    for sig in OVERRIDES[(c["Name"], name)]:
                        w(f"  fn {sig}{yields}{only}")
                    continue
                w(f"  fn {name}{ps} -> {returns(c['Name'], name, m['ReturnType'], docs)}{yields}{only}")
            elif kind == "Event":
                w(f"  event {name}{params(c['Name'], name, m['Parameters'])}{only}")
            elif kind == "Callback":
                w(f"  callback {name}{params(c['Name'], name, m['Parameters'])} -> {dump_type(m['ReturnType'])}{only}")
    w("")

    for e in sorted(dump["Enums"], key=lambda e: e["Name"]):
        items = [i for i in e["Items"] if "Deprecated" not in (i.get("Tags") or [])]
        w(f"enum {e['Name']}")
        for i in sorted(items, key=lambda i: i["Value"]):
            w(f"  item {i['Name']} {i['Value']}")
    w("")

    def doc_params(owner, member, ps):
        out = []
        for p in ps or []:
            t = docs_type(p.get("type") or "") or "any"
            name = p["name"]
            t = kind_of(owner, member, name, t)
            t = angle(owner, member, name, t)
            if name == "...":
                m = re.fullmatch(r"Tuple<(.+)>", p.get("type") or "")
                t = (docs_type(m.group(1)) if m else None) or "any"
                out.append("...: " + t)
            elif p.get("default") is not None or t.endswith("?"):
                # A value the docs type `T?` may be left out, as Luau lets a
                # call leave out a last value that may be nil.
                out.append(f"{name}: {t} = default")
            else:
                out.append(f"{name}: {t}")
        return "(" + ", ".join(out) + ")"

    def doc_returns(rs, owner=None, member=None):
        rs = rs or []
        if not rs:
            return "()"
        if len(rs) > 1:
            t = "(" + ", ".join(docs_type(r["type"] or "") or "any" for r in rs) + ")"
        else:
            t = docs_type(rs[0]["type"] or "") or "any"
        return angles_given(owner, member, t)

    def live(m):
        return not (m.get("deprecation_message") or "").strip() and "Deprecated" not in (m.get("tags") or [])

    for name in sorted(datatypes):
        d = doc_datatypes[name]
        w(f"datatype {name}")
        for m in d.get("constructors") or []:
            if live(m):
                short = m["name"].split(".", 1)[1]
                w(f"  new {short}{doc_params(name, short, m.get('parameters'))} -> {name}")
        for m in d.get("constants") or []:
            if live(m):
                w(f"  const {m['name'].split('.', 1)[1]}: {docs_type(m.get('type') or '') or 'any'}")
        for m in d.get("properties") or []:
            if live(m):
                short = m["name"].split(".", 1)[1]
                w(f"  field {short}: {kind_of(name, short, short, docs_type(m.get('type') or '') or 'any')}")
        for m in d.get("methods") or []:
            short = m["name"].split(":", 1)[1]
            if (name, short) in OVERRIDES:
                for sig in OVERRIDES[(name, short)]:
                    w(f"  method {sig}")
            elif live(m):
                w(f"  method {short}{doc_params(name, short, m.get('parameters'))} -> {doc_returns(m.get('returns'), name, short)}")
        for m in d.get("functions") or []:
            if live(m):
                short = m["name"].split(".", 1)[1]
                w(f"  static {short}{doc_params(name, short, m.get('parameters'))} -> {doc_returns(m.get('returns'), name, short)}")
        for m in d.get("math_operations") or []:
            if live(m):
                a = docs_type(m["type_a"]) or "any"
                b = docs_type(m["type_b"]) or "any"
                r = docs_type(m["return_type"]) or "any"
                w(f"  op {a} {m['operation']} {b} -> {r}")
    w("")

    for name in sorted(doc_libraries):
        d = doc_libraries[name]
        w(f"library {name}")
        for m in d.get("properties") or []:
            if live(m):
                w(f"  const {m['name'].split('.', 1)[1]}: {docs_type(m.get('type') or '') or 'any'}")
        written = set()
        for m in d.get("functions") or []:
            short = m["name"].split(".", 1)[1]
            whole = (lambda r: "int" if r == "number" else r) if (name, short) in WHOLE_RESULTS else (lambda r: r)
            if (name, short) in OVERRIDES:
                # The docs list a function once for each form; the overrides
                # name every form, written once.
                if short in written:
                    continue
                written.add(short)
                for sig in OVERRIDES[(name, short)]:
                    head, ret = sig.rsplit(" -> ", 1)
                    w(f"  static {head} -> {whole(ret)}")
            elif live(m):
                w(f"  static {short}{doc_params(name, short, m.get('parameters'))} -> {whole(doc_returns(m.get('returns'), name, short))}")
    w("")

    for name in sorted(doc_globals):
        d = doc_globals[name]
        for m in d.get("properties") or []:
            if live(m):
                t = docs_type(m.get("type") or "") or "any"
                # `plugin` is there only in a Studio plugin's script.
                only = " plugin" if m["name"] == "plugin" else ""
                w(f"global {m['name']}: {t}{only}")
        for m in d.get("functions") or []:
            if live(m):
                w(f"global fn {m['name']}{doc_params(name, m['name'], m.get('parameters'))} -> {doc_returns(m.get('returns'))}")

    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print(f"wrote {os.path.normpath(OUT)}: {len(out)} lines")

    # The angles to sort by hand: those ANGLES names that this build no
    # longer has, and each number whose docs give a unit of angle that
    # neither ANGLES nor NOT_ANGLES names, a new member most likely.
    gone = sorted(set(ANGLES) - ANGLES_USED)
    if gone:
        print("ANGLES names what this build doesn't have: " + ", ".join(f"{o}.{m}" for o, m in gone))
    unit = re.compile(r"\b(radians|degrees)\b|\bdegree\b(?! to\b)|°", re.I)
    unsorted = []
    sources = [(n, d, "properties") for n, d in doc_classes.items()]
    sources += [(n, d, k) for group in (doc_datatypes, doc_libraries) for n, d in group.items()
                for k in ("properties", "constructors", "methods", "functions")]
    sources += [(n, d, k) for n, d in doc_classes.items() for k in ("methods", "events")]
    for owner, d, kind in sources:
        for m in d.get(kind) or []:
            if not live(m):
                continue
            short = re.split(r"[.:]", m["name"], maxsplit=1)[-1]
            named = ANGLES.get((owner, short), {})
            if kind == "properties" and m.get("type") in ("float", "double", "number"):
                said = (m.get("summary") or "") + " " + (m.get("description") or "")
                if unit.search(said) and "prop" not in named and (owner, short) not in NOT_ANGLES:
                    unsorted.append(f"{owner}.{short}")
            for p in m.get("parameters") or []:
                if p.get("type") in ("float", "double", "number") and unit.search(p.get("summary") or ""):
                    if p["name"] not in named and (owner, f"{short} {p['name']}") not in NOT_ANGLES:
                        unsorted.append(f"{owner}.{short}({p['name']})")
            for r in m.get("returns") or []:
                if r.get("type") in ("float", "double", "number") and unit.search(r.get("summary") or ""):
                    if "->" not in named:
                        unsorted.append(f"{owner}.{short} ->")
    if unsorted:
        print("angles the docs give a unit for that ANGLES leaves out: " + ", ".join(sorted(set(unsorted))))

    # The switches: each a service's property of type RolloutState that a
    # place file saves, whether or not a script may read it.
    switches = []
    for c in dump["Classes"]:
        if "Service" not in (c.get("Tags") or []):
            continue
        for m in c["Members"]:
            if (
                m["MemberType"] == "Property"
                and m["ValueType"] == {"Category": "Enum", "Name": "RolloutState"}
                and (m.get("Serialization") or {}).get("CanSave")
            ):
                switches.append(f"{c['Name']} {m['Name']}")
    with open(ROLLOUTS, "w", encoding="utf-8") as f:
        f.write(f"-- Roblox {version}: each switch for a change Roblox rolls out (Enum.RolloutState)\n")
        f.write("-- that a place file holds, as `Service Property`. Written by tools/roblox-api.py; do not edit.\n")
        f.write("\n".join(sorted(switches)) + "\n")
    print(f"wrote {os.path.normpath(ROLLOUTS)}: {len(switches)} switches")

    # Each property a place file holds, with the type it is saved as: what
    # `rivet convert` needs to write a Rojo model's JSON values as Roblox
    # saves them (`compiler/src/place/rojo.rs`), since a script's `number` is
    # a file's float or double and its `int` an int or int64.
    saved = []
    for c in dump["Classes"]:
        for m in c["Members"]:
            # Studio's own settings have names with spaces, which no game sets.
            if (
                m["MemberType"] == "Property"
                and (m.get("Serialization") or {}).get("CanLoad")
                and " " not in m["Name"]
            ):
                t = m["ValueType"]
                kind = f"Enum.{t['Name']}" if t["Category"] == "Enum" else t["Name"]
                if t["Category"] == "Class":
                    kind = "Instance"
                saved.append(f"{c['Name']} {m['Name']} {kind}")
    with open(SAVED, "w", encoding="utf-8") as f:
        f.write(f"-- Roblox {version}: each property a place file holds, as `Class Property type`, the type\n")
        f.write("-- it is saved as. Written by tools/roblox-api.py; do not edit.\n")
        f.write("\n".join(sorted(saved)) + "\n")
    print(f"wrote {os.path.normpath(SAVED)}: {len(saved)} properties")


if __name__ == "__main__":
    main()
