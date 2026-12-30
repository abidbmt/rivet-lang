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
file holds), which `rivet test --roblox --next` turns on. And compiler/roblox/others.txt:
what a class has that a game may not use, old names such as `Velocity` and what only a
plugin or Roblox itself may, so that the stand-in server never says that Roblox lacks it.
And compiler/roblox/takes.txt: what each method takes, in the dump's own words, because Roblox
says them when a script hands over another kind of value: "Unable to cast string to float".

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
OTHERS = os.path.join(os.path.dirname(OUT), "others.txt")
# Events that a script can listen to and that the dump doesn't name (tests/standin/reasons.luau, r53).
NOT_IN_THE_DUMP = {
    "ParticleEmitter": ["OnClearRequested", "OnEmitRequested"],
    "PhysicsService": ["CollisionGroupCollidableChanged"],
    "Workspace": ["CollisionGroupCollidableChanged"],
}
TAKES = os.path.join(os.path.dirname(OUT), "takes.txt")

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
    "thread": "thread",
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
        "UpdateAsync(key: string, transformFunction: fn(any, DataStoreKeyInfo?) -> (any, [int], [string: any])?)"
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
        "IncrementAsync(key: string, delta: int = default, userIds: [int] = default,"
        " options: DataStoreIncrementOptions = default) -> (int, DataStoreKeyInfo?)",
    ],
    # Returns "The version identifier of the newly created version";
    # OrderedDataStores "do not support versioning", and give none.
    ("GlobalDataStore", "SetAsync"): [
        "SetAsync(key: string, value: any, userIds: [int] = default,"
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
    # "An array of UserIds associated with the object"; a UserId is an int
    # (Player.UserId).
    ("DataStoreKeyInfo", "GetUserIds"): [
        "GetUserIds() -> [int]",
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
    # Text the chat shows as rich text is a `Rich`. A system message: the
    # chat window reads its tags, and Roblox doesn't escape it, unlike
    # SendAsync's (DevForum "TextChannel:DisplaySystemMessage() does not
    # escape RichText characters", 2024-03-13, a Roblox engineer replying;
    # escaping it on 2025-01-29 was "a change" Roblox reverted the same day,
    # "Rich text is currently non-functional in TextChatService"). A bubble:
    # it shows a message's `Text`, which is rich text (RICH_PROPS), and the
    # docs give it one (chat/chat-window.md, "NPC/object").
    ("TextChannel", "DisplaySystemMessage"): [
        "DisplaySystemMessage(systemMessage: Rich, metadata: string = default) -> TextChatMessage?",
    ],
    ("TextChatService", "DisplayBubble"): [
        "DisplayBubble(partOrCharacter: Instance, message: Rich) -> ()",
    ],
    # Calls that give two values or more, which the dump calls a `Tuple` and
    # leaves untyped. What each gives is in the docs' "Returns", and was asked
    # of Roblox 0.751.0.7511598 on 2026-12-24. Those left `any` are a
    # RemoteFunction's and a BindableFunction's, which give what the other side
    # returns, a callback's, and those of services few games call.
    #
    # "A Vector3 whose X and Y components represent the offset of the
    # worldPoint from the top left corner of the screen"; "a boolean indicating
    # if the worldPoint is within the bounds of the screen".
    ("Camera", "WorldToScreenPoint"): [
        "WorldToScreenPoint(worldPoint: Vector3) -> (Vector3, bool)",
    ],
    ("Camera", "WorldToViewportPoint"): [
        "WorldToViewportPoint(worldPoint: Vector3) -> (Vector3, bool)",
    ],
    # Each gives one value for each it is given (`-> ...T`): the docs call what
    # they take and give a `Tuple`, "One or more CFrame objects" (or Vector3s).
    # Asked of Roblox on 2026-12-24 with one value and with two.
    ("CFrame", "ToWorldSpace"): [
        "ToWorldSpace(...: CFrame) -> ...CFrame",
    ],
    ("CFrame", "ToObjectSpace"): [
        "ToObjectSpace(...: CFrame) -> ...CFrame",
    ],
    ("CFrame", "PointToWorldSpace"): [
        "PointToWorldSpace(...: Vector3) -> ...Vector3",
    ],
    ("CFrame", "PointToObjectSpace"): [
        "PointToObjectSpace(...: Vector3) -> ...Vector3",
    ],
    ("CFrame", "VectorToWorldSpace"): [
        "VectorToWorldSpace(...: Vector3) -> ...Vector3",
    ],
    ("CFrame", "VectorToObjectSpace"): [
        "VectorToObjectSpace(...: Vector3) -> ...Vector3",
    ],
    # "A tuple of two Vector2 values describing the current specified GUI inset."
    ("GuiService", "GetGuiInset"): [
        "GetGuiInset() -> (Vector2, Vector2)",
    ],
    # "Whether you can modify or read the network ownership and the reason": no
    # reason when you can.
    ("BasePart", "CanSetNetworkOwnership"): [
        "CanSetNetworkOwnership() -> (bool, string?)",
    ],
    # "The content URL of a user thumbnail", "and a bool describing if the image
    # is ready to be used or not". Roblox gives a third, `false`, which the docs
    # don't name.
    ("Players", "GetUserThumbnailAsync"): [
        "GetUserThumbnailAsync(userId: User, thumbnailType: Enum.ThumbnailType, thumbnailSize: Enum.ThumbnailSize) -> (string, bool)",
    ],
    # "An array of item values read from the queue"; "a string identifier that
    # should be passed to RemoveAsync". An empty queue gives neither.
    ("MemoryStoreQueue", "ReadAsync"): [
        "ReadAsync(count: int, allOrNothing: bool = default, waitTimeout: number = default) -> ([any]?, string?)",
    ],
    # "Key value, or `nil` if there's no item with the specified key"; "sort key,
    # or `nil`". An update gives "the last value and sort key returned by the
    # transform function".
    ("MemoryStoreSortedMap", "GetAsync"): [
        "GetAsync(key: string) -> (any, any)",
    ],
    ("MemoryStoreSortedMap", "UpdateAsync"): [
        "UpdateAsync(key: string, transformFunction: any, expiration: int) -> (any, any)",
    ],
    # "The first result is the listener's ListenerType and the second result is
    # dependent on that type": nothing, a CFrame or a BasePart.
    ("SoundService", "GetListener"): [
        "GetListener() -> (Enum.ListenerType, any)",
    ],
    # "The delta describing the amount of rotation that last happened, and the
    # CFrame of the device's current rotation".
    ("UserInputService", "GetDeviceRotation"): [
        "GetDeviceRotation() -> (any, CFrame)",
    ],
    # "Raw voxel data as two 3D arrays", each with a `Size` beside its places,
    # which no Rivet type says. A slot's Material, MaterialVariant name and
    # Color3; "`nil` if the slot has not been configured".
    ("Terrain", "ReadVoxels"): [
        "ReadVoxels(region: Region3, resolution: number) -> (any, any)",
    ],
    ("Terrain", "GetMaterialSlot"): [
        "GetMaterialSlot(slotIndex: int) -> (Enum.Material?, string?, Color3?)",
    ],
    # "Force, Torque and CenterOfPressure".
    ("FluidForceSensor", "EvaluateAsync"): [
        "EvaluateAsync(linearVelocity: Vector3, angularVelocity: Vector3, cframe: CFrame) -> (Vector3, Vector3, Vector3)",
    ],
    # "The face ID, point on the mesh in local object space, the barycentric
    # coordinate of the position within the face, and the 3 vertex IDs that the
    # barycentric coordinate weights". A ray that meets nothing gives none.
    ("EditableMesh", "FindClosestPointOnSurface"): [
        "FindClosestPointOnSurface(point: Vector3) -> (int?, Vector3?, Vector3?, int?, int?, int?)",
    ],
    ("EditableMesh", "RaycastLocal"): [
        "RaycastLocal(origin: Vector3, direction: Vector3) -> (int?, Vector3?, Vector3?, int?, int?, int?)",
    ],
    # "A bool indicating if the user was found in the current instance"; "an
    # error message in the event of the lookup failing"; the PlaceId and the
    # JobId "of the server the user is in".
    ("TeleportService", "GetPlayerPlaceInstanceAsync"): [
        "GetPlayerPlaceInstanceAsync(userId: User) -> (bool, string?, int, string)",
    ],
    # "TextSource and `true` if a new TextSource is created", "or `nil` and
    # `false` if the user has chat off or is not in this server".
    ("TextChannel", "AddUserAsync"): [
        "AddUserAsync(userId: User) -> (TextSource?, bool)",
    ],
    # "The CreateAssetResult and asset ID pair if successful"; the docs' sample
    # reads the second as an error's text when it isn't. A version's number the
    # same. "A CreateContentResult", "and the resulting" Content.
    ("AssetService", "CreateAssetAsync"): [
        "CreateAssetAsync(object: Object, assetType: Enum.AssetType, requestParameters: any = default) -> (Enum.CreateAssetResult, any)",
    ],
    ("AssetService", "CreateAssetVersionAsync"): [
        "CreateAssetVersionAsync(object: Object, assetType: Enum.AssetType, assetId: int, requestParameters: any = default) -> (Enum.CreateAssetResult, any)",
    ],
    ("AssetService", "CreateDataModelContentAsync"): [
        "CreateDataModelContentAsync(content: Content, options: any) -> (Enum.CreateContentResult, Content?)",
    ],
    # The docs name a font's family by the type `Content`, a text's old name,
    # and `Enum.Font` as `Font`. On a server `Family` is a string, and `new`
    # says "string expected, got Content" (Roblox 0.751.0.7511605, 2026-12-25).
    ("Font", "new"): [
        "new(family: string, weight: Enum.FontWeight = default, style: Enum.FontStyle = default)",
    ],
    ("Font", "fromEnum"): ["fromEnum(font: Enum.Font)"],
    ("Font", "Family"): ["Family: string"],
}

# Properties whose text Roblox shows as rich text, typed `Rich`, from the
# docs: `TextChatMessage.PrefixText` "supports Rich Text"; the chat window
# gives a message's `Text` a font tag (TextChatService.yaml, RBXSystem), and
# a player's `<` comes in it as `&lt;` (DevForum "TextChatService.
# MessageReceived and TextChatService.SendingMessage replacing '<' and '>'",
# 2024); TextChatMessageProperties are "useful for customizing the
# appearance of a message with rich text tags".
RICH_PROPS = {
    ("TextChatMessage", "Text"),
    ("TextChatMessage", "PrefixText"),
    ("TextChatMessageProperties", "Text"),
    ("TextChatMessageProperties", "PrefixText"),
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


def load_docs(root):
    def folder(name):
        out = {}
        for f in sorted(os.listdir(os.path.join(root, name))):
            if f.endswith(".yaml"):
                d = yaml.safe_load(open(os.path.join(root, name, f), encoding="utf-8"))
                out[d["name"]] = d
        return out

    return folder("classes"), folder("datatypes"), folder("libraries"), folder("globals")


def write_takes(dump, version):
    """What each method takes, for the stand-in server's own words about a wrong one."""
    # The words Roblox's own messages use for a type, where the dump has another.
    words = {"CFrame": "CoordinateFrame", "Rect": "Rect2D"}
    takes = []
    for c in sorted(dump["Classes"], key=lambda c: c["Name"]):
        for m in sorted(c["Members"], key=lambda m: m["Name"]):
            safe = m.get("Security") in (None, "None", "PluginSecurity")
            if m["MemberType"] != "Function" or not safe or not m["Parameters"]:
                continue
            kinds = []
            for p in m["Parameters"]:
                kind = p["Type"]["Name"].rstrip("?")
                if p["Type"]["Category"] == "Class":
                    kind = "Object"
                elif p["Type"]["Category"] == "Enum":
                    kind = "Enum." + kind
                may_miss = "Default" in p or p["Type"]["Name"].endswith("?")
                if (m["Name"], p["Name"]) == ("WaitForChild", "timeOut") or m["Name"] in ("WriteVoxels", "WriteVoxelChannels") and p["Name"] != "region":
                    # It may be left out, though the dump has no default, and one that is no number counts for nothing.
                    kind, may_miss = "Variant", True
                kinds.append(words.get(kind, kind) + ("?" if may_miss else ""))
            takes.append(f"{c['Name']}.{m['Name']} {','.join(kinds)}")
    with open(TAKES, "w", encoding="utf-8") as f:
        f.write(f"-- Roblox {version}: what each method takes, in the words of Roblox's messages; `?` may be left\n")
        f.write("-- out. Written by tools/roblox-api.py; do not edit.\n")
        f.write("\n".join(takes) + "\n")


# What no script of a game has the right to, by the names the dump gives such rights since 0.750. It still says "None" as the
# security of such a member. Open Cloud has the first of them, so `rivet test --roblox` can't show that a game is refused.
WITHHELD = {"PluginOrOpenCloud": "PluginSecurity", "InternalTest": "RobloxSecurity"}


def withhold(dump):
    """Writes the rights that a member asks for into its security, which is what the rest of this tool reads."""
    for c in dump["Classes"]:
        for m in c["Members"]:
            rights, open_to = m.get("Capabilities") or {}, ("None", None)
            if isinstance(rights, dict):
                for way, asked in rights.items():
                    for right in asked:
                        if right in WITHHELD and m["Security"][way] in open_to:
                            m["Security"][way] = WITHHELD[right]
            else:
                for right in rights:
                    if right in WITHHELD and m.get("Security") in open_to:
                        m["Security"] = WITHHELD[right]


def main():
    dump_path, docs_root = sys.argv[1], sys.argv[2]
    dump = json.load(open(dump_path, encoding="utf-8"))
    withhold(dump)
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

    def params(ps, docs=None):
        out = []
        for i, p in enumerate(ps):
            t = dump_type(p["Type"])
            if docs is not None and i < len(docs.get("parameters") or []):
                dt = docs_type(docs["parameters"][i]["type"] or "")
                if dt is not None and dt.rstrip("?") == t.rstrip("?") or (dt or "").startswith("["):
                    t = dt
            name = p["Name"]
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
        return t

    # Services the dump lets any script use, and a game never has: each is
    # Studio's own, and on a server `GetService` gave nil for it or stopped
    # with "is not a valid Service name" (Roblox 0.751.0.7511604, 2026-12-24).
    # `StudioTestService` is left out, since the scripts of a test that a
    # plugin runs in Studio call it.
    NOT_A_GAMES = {
        "BranchService",
        "DebuggerManager",
        "DraggerService",
        "ExplorerServiceVisibilityService",
        "InstanceFileSyncService",
        "LanguageService",
        "LiveSyncService",
        "PlaceSettings",
        "PluginDebugService",
        "PluginService",
        "RomarkService",
        "Studio",
        "StudioDeviceSimulatorService",
        "StudioService",
    }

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
        if c["Name"] in NOT_A_GAMES:
            line += " plugin"
        w(line)
        for m in sorted(c["Members"], key=lambda m: (m["MemberType"], m["Name"])):
            who = usable(m)
            if not who:
                continue
            # A member only a Studio plugin may use ends in ` plugin`.
            only = " plugin" if who == "plugin" or c["Name"] in NOT_A_GAMES else ""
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
                if (c["Name"], name) in RICH_PROPS:
                    t = "Rich"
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
                ps = params(m["Parameters"], docs)
                # A method that may yield lets any other code run before it returns.
                yields = " yields" if {"Yields", "CanYield"} & set(m.get("Tags") or []) else ""
                if (c["Name"], name) in OVERRIDES:
                    for sig in OVERRIDES[(c["Name"], name)]:
                        w(f"  fn {sig}{yields}{only}")
                    continue
                w(f"  fn {name}{ps} -> {returns(c['Name'], name, m['ReturnType'], docs)}{yields}{only}")
            elif kind == "Event":
                w(f"  event {name}{params(m['Parameters'])}{only}")
            elif kind == "Callback":
                w(f"  callback {name}{params(m['Parameters'])} -> {dump_type(m['ReturnType'])}{only}")
    w("")

    for e in sorted(dump["Enums"], key=lambda e: e["Name"]):
        items = [i for i in e["Items"] if "Deprecated" not in (i.get("Tags") or [])]
        w(f"enum {e['Name']}")
        for i in sorted(items, key=lambda i: i["Value"]):
            w(f"  item {i['Name']} {i['Value']}")
    w("")

    def doc_params(ps):
        out = []
        for p in ps or []:
            t = docs_type(p.get("type") or "") or "any"
            name = p["name"]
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

    def doc_returns(rs):
        rs = rs or []
        if not rs:
            return "()"
        if len(rs) > 1:
            return "(" + ", ".join(docs_type(r["type"] or "") or "any" for r in rs) + ")"
        return docs_type(rs[0]["type"] or "") or "any"

    def live(m):
        return not (m.get("deprecation_message") or "").strip() and "Deprecated" not in (m.get("tags") or [])

    for name in sorted(datatypes):
        d = doc_datatypes[name]
        w(f"datatype {name}")
        for m in d.get("constructors") or []:
            short = m["name"].split(".", 1)[1]
            if (name, short) in OVERRIDES:
                for sig in OVERRIDES[(name, short)]:
                    w(f"  new {sig} -> {name}")
            elif live(m):
                w(f"  new {short}{doc_params(m.get('parameters'))} -> {name}")
        for m in d.get("constants") or []:
            if live(m):
                w(f"  const {m['name'].split('.', 1)[1]}: {docs_type(m.get('type') or '') or 'any'}")
        for m in d.get("properties") or []:
            short = m["name"].split(".", 1)[1]
            if (name, short) in OVERRIDES:
                w(f"  field {OVERRIDES[(name, short)][0]}")
            elif live(m):
                w(f"  field {short}: {docs_type(m.get('type') or '') or 'any'}")
        for m in d.get("methods") or []:
            short = m["name"].split(":", 1)[1]
            if (name, short) in OVERRIDES:
                for sig in OVERRIDES[(name, short)]:
                    w(f"  method {sig}")
            elif live(m):
                w(f"  method {short}{doc_params(m.get('parameters'))} -> {doc_returns(m.get('returns'))}")
        for m in d.get("functions") or []:
            if live(m):
                w(f"  static {m['name'].split('.', 1)[1]}{doc_params(m.get('parameters'))} -> {doc_returns(m.get('returns'))}")
        for m in d.get("math_operations") or []:
            if live(m):
                a = docs_type(m["type_a"]) or "any"
                b = docs_type(m["type_b"]) or "any"
                r = docs_type(m["return_type"]) or "any"
                w(f"  op {a} {m['operation']} {b} -> {r}")
    w("datatype thread")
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
                w(f"  static {short}{doc_params(m.get('parameters'))} -> {whole(doc_returns(m.get('returns')))}")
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
                w(f"global fn {m['name']}{doc_params(m.get('parameters'))} -> {doc_returns(m.get('returns'))}")

    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    print(f"wrote {os.path.normpath(OUT)}: {len(out)} lines")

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
    others = []
    for c in sorted(dump["Classes"], key=lambda c: c["Name"]):
        names = sorted(
            m["Name"]
            for m in c["Members"]
            if (usable(m) != "game" or c["Name"] in NOT_A_GAMES)
            # Of what isn't scriptable, Roblox tells a script that there is none.
            and "NotScriptable" not in (m.get("Tags") or [])
            and re.fullmatch(r"\w+", m["Name"])
        )
        names += [n for n in NOT_IN_THE_DUMP.get(c["Name"], ()) if n not in names]
        if names:
            others.append(f"{c['Name']}: {' '.join(sorted(names))}")
    for e in sorted(dump["Enums"], key=lambda e: e["Name"]):
        old = [f"{i['Name']}={i['Value']}" for i in e["Items"] if "Deprecated" in (i.get("Tags") or [])]
        # An item's older names, `Blacklist>Exclude`: Roblox still knows them, and says the new one.
        old += [f"{was.replace(' ', '%20')}>{i['Name']}" for i in e["Items"] for was in i.get("LegacyNames") or []]
        if old:
            others.append(f"Enum.{e['Name']}: {' '.join(old)}")
    with open(OTHERS, "w", encoding="utf-8") as f:
        f.write(f"-- Roblox {version}: what each class has that a game may not use: old names, and what only\n")
        f.write("-- a Studio plugin or Roblox itself may; and the old names of enums' items. Written by tools/roblox-api.py; do not edit.\n")
        f.write("\n".join(others) + "\n")

    write_takes(dump, version)

    with open(SAVED, "w", encoding="utf-8") as f:
        f.write(f"-- Roblox {version}: each property a place file holds, as `Class Property type`, the type\n")
        f.write("-- it is saved as. Written by tools/roblox-api.py; do not edit.\n")
        f.write("\n".join(sorted(saved)) + "\n")
    print(f"wrote {os.path.normpath(SAVED)}: {len(saved)} properties")


if __name__ == "__main__":
    main()
