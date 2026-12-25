# Built-in names

Every name a game has without making it, as Rivet checks it: Rivet's own functions, lists, maps and sets, the Luau libraries and Roblox's data types. The compiler writes this page, so it is what Rivet knows today. `rivet doc <name>` shows any one of them, and the editor shows the same when you hover a name.

Roblox's classes and enums are too many for a page: `rivet doc Part`, `rivet doc Part.Touched` or `rivet doc Enum.Material` shows one, with what Rivet makes of its types.

Rivet knows 964 classes, 682 enums, 46 data types and 11 libraries, from Roblox 0.751.0.7511598 (version-f4c79f07a7ec40d0).

## Rivet's functions

### `print`

```text
print(value)

    Writes any value to the output, as Rivet writes it: `[1, 2]`, `Row(name: "Ana", points: 3)`. On Roblox a string with values keeps them apart, so `rivet logs` groups its lines and shows the values.
```

### `warn`

```text
warn(value)

    Writes any value to the output as a warning, in yellow in Studio. On Roblox a string with values keeps them apart, so the Error Report counts it once and `rivet logs` shows the values.
```

### `error`

```text
error(message: string)

    Stops here, with the message and the Rivet line, as a game stops on a mistake.
```

### `expect`

```text
expect(ok: bool)

    In a `test`, or a `test fn` that tests call: the test fails here unless `ok` is true. A comparison, `expect(a == b)`, shows both values when it fails.
```

### `assert`

```text
assert(ok: bool, why?: string)

    Stops here unless `ok` is true, with `why` if given: for what must hold while the game runs.
```

### `join`

```text
await join(name: string, at?: Vector3, loading?: number, locale?: string) -> Player

    In a `test`: a player joins, and their own client runs. `at:` is where their character stands, `loading:` the seconds they load for first, and `locale:` their Roblox's language. The same name joins again as the same player, so a save loads back.
```

### `leave`

```text
await leave(player: Player)

    In a `test`: the player leaves, and the test goes on once their saves are written.
```

### `press`

```text
press(player: Player, key: .ButtonR2 or "Swing", at?: Vector3 or BasePart)

    In a `test`: the player presses and lets go of a key or button, or what their screen shows with those words: a touch button, a button of a `ScreenGui`, or the nearest `ProximityPrompt`. A key moves each action of the game's `input struct`s bound to it, a `client input struct`'s too. `at:` is where a press of an `Aim` aims.
```

### `hold`

```text
hold(player: Player, key: .ButtonR2 or "Swing", at?: Vector3 or BasePart)

    In a `test`: as `press`, without letting go: `release` does.
```

### `release`

```text
release(player: Player, key: .ButtonR2 or "Swing")

    In a `test`: the player lets go of what they `hold`.
```

### `tilt`

```text
tilt(player: Player, stick: .Thumbstick1 or .ButtonR2, to: Vector2 or number)

    In a `test`: the player moves a stick, or a trigger with a number from 0 to 1, and it stays there.
```

### `pose`

```text
pose(player: Player, part: .Head, .LeftHand or .RightHand, to: CFrame)

    In a `test`: the player's head or hand is there in the world, as their headset would say.
```

### `last`

```text
a_client_remote.last(player: Player) -> T?

    In a `test`: the value a client remote that sends one value last sent that player, or `nil`: `say.last(ana)`.
```

### `crash`

```text
crash(after_writes?: int)

    In a `test`: the server's saves stop at once, as if Roblox lost the server, or just after its next so many writes to a data store.
```

### `outage`

```text
outage(seconds: number)

    In a `test`: the data stores fail every request of a saved struct for that long, from now.
```

### `time`

```text
time() -> number

    The seconds since the game started: the game's clock.
```

### `int.parse`

```text
int.parse(text: string) -> int?

    The whole number the text writes, or nil.
```

### `number.parse`

```text
number.parse(text: string) -> number?

    The number the text writes, or nil.
```

## Rivet's types

### `Aim`

```text
struct Aim {
    at: Vector3
    part: BasePart?
}

    Where a player aims, as the press of an `input struct`'s `Aim` says it: `on Throwing.throw.Pressed |player, aim|`. `at` is the point, and `part` what is there, or nil.
```

## Names every file has

```text
_G: any
_VERSION: string
game: DataModel
script: LuaSourceContainer
shared: any
workspace: Workspace
```

## Lists, maps and sets

### `list`

```text
list
    list.len() -> int
    list.push(value)
    list.pop() -> value?, the last one taken out, or nil
    list.first() -> value?, or nil when there is none
    list.last() -> value?, or nil when there is none
    list.contains(value) -> bool
    list.any(|value| wanted) -> bool, whether it says yes to one
    list.all(|value| wanted) -> bool, whether it says yes to each; yes for an empty list
    list.count(|value| wanted) -> int, how many it says yes to
    list.find(|value| wanted) -> value?, the first one, or nil
    list.least(|value| number) -> value?, the one with the least number, or nil; one given nil doesn't count
    list.filter(|value| keep) -> list, a new list of those kept
    list.map(|value| made) -> list, a new list of what each made
    list.clear()
    list.retain(|value| keep)
    list.sort(|a, b| a before b), keeping the order of values neither is before
    list.remove(i) -> value
    list.join(sep) -> string
    list.copy() -> list, a new list of the same items
    list[a..b] -> list, a new list of the items at a to b; stops past either end
    for (i, value) in list.enumerate(), each value with its place, from 1; only after `for`
```

### `map`

```text
map
    map.len() -> int
    map.remove(key)
    map.clear()
    map.copy() -> map, a new map of the same entries
```

### `set`

```text
set
    set.add(value)
    set.remove(value)
    set.has(value) -> bool
    set.len() -> int
    set.clear()
    set.copy() -> set, a new set of the same values
```

## Libraries

### `bit32`

```text
library bit32
    bit32.arshift(x: number, disp: number) -> int
    bit32.band(...: number) -> int
    bit32.bnot(x: number) -> int
    bit32.bor(...: number) -> int
    bit32.btest(...: number) -> bool
    bit32.bxor(...: number) -> int
    bit32.byteswap(x: number) -> int
    bit32.countlz(n: number) -> int
    bit32.countrz(n: number) -> int
    bit32.extract(n: number, field: number, width?: number) -> int
    bit32.lrotate(x: number, disp: number) -> int
    bit32.lshift(x: number, disp: number) -> int
    bit32.replace(n: number, v: number, field: number, width?: number) -> int
    bit32.rrotate(x: number, disp: number) -> int
    bit32.rshift(x: number, disp: number) -> int
```

### `buffer`

```text
library buffer
    buffer.copy(target: buffer, targetOffset: number, source: buffer, sourceOffset?: number?, count?: number?)
    buffer.create(size: number) -> buffer
    buffer.fill(b: buffer, offset: number, value: number, count?: number?)
    buffer.fromstring(str: string) -> buffer
    buffer.len(b: buffer) -> int
    buffer.readbits(b: buffer, bitOffset: number, bitCount: number) -> int
    buffer.readf32(b: buffer, offset: number) -> number
    buffer.readf64(b: buffer, offset: number) -> number
    buffer.readi16(b: buffer, offset: number) -> int
    buffer.readi32(b: buffer, offset: number) -> int
    buffer.readi8(b: buffer, offset: number) -> int
    buffer.readstring(b: buffer, offset: number, count: number) -> string
    buffer.readu16(b: buffer, offset: number) -> int
    buffer.readu32(b: buffer, offset: number) -> int
    buffer.readu8(b: buffer, offset: number) -> int
    buffer.readvectorf32x2(b: buffer, offset: number) -> any
    buffer.readvectorf32x3(b: buffer, offset: number) -> any
    buffer.tostring(b: buffer) -> string
    buffer.writebits(b: buffer, bitOffset: number, bitCount: number, value: number)
    buffer.writef32(b: buffer, offset: number, value: number)
    buffer.writef64(b: buffer, offset: number, value: number)
    buffer.writei16(b: buffer, offset: number, value: number)
    buffer.writei32(b: buffer, offset: number, value: number)
    buffer.writei8(b: buffer, offset: number, value: number)
    buffer.writestring(b: buffer, offset: number, value: string, count?: number?)
    buffer.writeu16(b: buffer, offset: number, value: number)
    buffer.writeu32(b: buffer, offset: number, value: number)
    buffer.writeu8(b: buffer, offset: number, value: number)
    buffer.writevectorf32x2(b: buffer, offset: number, value: any)
    buffer.writevectorf32x3(b: buffer, offset: number, value: any)
```

### `coroutine`

```text
library coroutine
    coroutine.close(co: thread) -> (bool, any)
    coroutine.create(f: any) -> thread
    coroutine.finally(co: thread, callback: any)
    coroutine.isyieldable() -> bool
    coroutine.resume(co: thread, ...: any) -> (bool, any)
    coroutine.running() -> thread
    coroutine.status(co: thread) -> string
    coroutine.wrap(f: any) -> any
    coroutine.yield(...: any) -> any
```

### `debug`

```text
library debug
    debug.dumpcodesize()
    debug.getmemorycategory() -> string
    debug.info(level: number, options: string) -> any
    debug.profilebegin(label: string)
    debug.profileend()
    debug.resetmemorycategory()
    debug.setmemorycategory(tag: string) -> string
    debug.traceback(message?: string, level?: number) -> string
```

### `math`

```text
library math
    math.abs(x: number) -> number
    math.acos(x: number) -> number
    math.asin(x: number) -> number
    math.atan(x: number) -> number
    math.atan2(y: number, x: number) -> number
    math.ceil(x: number) -> int
    math.clamp(x: number, min: number, max: number) -> number
    math.cos(x: number) -> number
    math.cosh(x: number) -> number
    math.deg(x: number) -> number
    math.e: number
    math.exp(x: number) -> number
    math.floor(x: number) -> int
    math.fmod(x: number, y: number) -> number
    math.frexp(x: number) -> (number, int)
    math.huge: number
    math.isfinite(x: number) -> bool
    math.isinf(x: number) -> bool
    math.isnan(x: number) -> bool
    math.ldexp(x: number, e: int) -> number
    math.lerp(a: number, b: number, t: number) -> number
    math.log(x: number, base?: number) -> number
    math.log10(x: number) -> number
    math.map(x: number, inmin: number, inmax: number, outmin: number, outmax: number) -> number
    math.max(x: number, ...: any) -> number
    math.min(x: number, ...: any) -> number
    math.modf(x: number) -> (number, number)
    math.nan: number
    math.noise(x: number, y?: number, z?: number) -> number
    math.phi: number
    math.pi: number
    math.pow(x: number, y: number) -> number
    math.rad(x: number) -> number
    math.random() -> number
    math.randomseed(x: number)
    math.round(x: number) -> number
    math.sign(x: number) -> int
    math.sin(x: number) -> number
    math.sinh(x: number) -> number
    math.sqrt(x: number) -> number
    math.sqrt2: number
    math.tan(x: number) -> number
    math.tanh(x: number) -> number
    math.tau: number
```

### `os`

```text
library os
    os.clock() -> number
    os.date(formatString: string, time: int) -> any
    os.difftime(t2: int, t1: int) -> int
    os.time(time?: any) -> int
```

### `string`

```text
library string
    string.byte(s: string, i?: number, j?: number) -> int
    string.char(...: any) -> string
    string.find(s: string, pattern: string, init?: int, plain?: bool) -> (int, int)?
    string.format(formatstring: string, ...: any) -> string
    string.gmatch(s: string, pattern: string) -> any
    string.gsub(s: string, pattern: string, replacement: any, n?: int) -> (string, int)
    string.len(s: string) -> int
    string.lower(s: string) -> string
    string.match(s: string, pattern: string, init?: int) -> string?
    string.pack(format: string, ...: any) -> string
    string.packsize(format: string) -> number
    string.rep(s: string, n: int) -> string
    string.reverse(s: string) -> string
    string.split(s: string, separator?: string) -> [string]
    string.sub(s: string, i?: int, j?: int) -> string
    string.unpack(format: string, data: string, readStart?: number) -> any
    string.upper(s: string) -> string
```

### `table`

```text
library table
    table.clear(table: any)
    table.clone[V](t: [V]) -> [V]
    table.concat[V](t: [V], sep?: string, i?: int, j?: int) -> string
    table.create[V](count: int, value?: V) -> [V]
    table.find[V](haystack: [V], needle: V, init?: int) -> int?
    table.freeze(t: any) -> any
    table.insert[V](t: [V], value: V)
    table.isfrozen(t: any) -> bool
    table.maxn[V](t: [V]) -> number
    table.move[V](src: [V], a: int, b: int, t: int, dst?: [V]) -> [V]
    table.pack(values...: any) -> any
    table.remove[V](t: [V], pos?: int) -> V?
    table.sort[V](t: [V], comp?: (fn(V, V) -> bool)?)
    table.unpack(list: any, i?: number, j?: number) -> any
```

### `task`

```text
library task
    task.cancel(thread: thread)
    task.defer(functionOrThread: any, ...: any) -> thread
    task.delay(duration: number, functionOrThread: any, ...: any) -> thread
    task.desynchronize()
    task.spawn(functionOrThread: any, ...: any) -> thread
    task.synchronize()
    task.wait(duration?: number) -> number (waits)
```

### `utf8`

```text
library utf8
    utf8.char(codepoints: any) -> string
    utf8.charpattern: string
    utf8.codepoint(str: string, i?: int, j?: int) -> any
    utf8.codes(str: string) -> (any, string, int)
    utf8.graphemes(str: string, i: number, j: number) -> any
    utf8.len(s: string, i?: int, j?: int) -> int
    utf8.nfcnormalize(str: string) -> string
    utf8.nfdnormalize(str: string) -> string
    utf8.offset(s: string, n: int, i?: int) -> int?
```

### `vector`

```text
library vector
    vector.abs(vec: any) -> any
    vector.angle(vec1: any, vec2: any, axis: any) -> number
    vector.ceil(vec: any) -> any
    vector.clamp(vec: any, min: any, max: any) -> any
    vector.create(x: number, y: number, z: number) -> any
    vector.cross(vec1: any, vec2: any) -> any
    vector.dot(vec1: any, vec2: any) -> number
    vector.floor(vec: any) -> any
    vector.lerp(vec1: any, vec2: any, alpha: number) -> any
    vector.magnitude(vec: any) -> number
    vector.max(...: any) -> any
    vector.min(...: any) -> any
    vector.normalize(vec: any) -> any
    vector.one: any
    vector.sign(vec: any) -> any
    vector.zero: any
```

## Data types

### `AdReward`

```text
data type AdReward
```

### `Axes`

```text
data type Axes
    Axes.Back: bool
    Axes.Bottom: bool
    Axes.Front: bool
    Axes.Left: bool
    Axes.Right: bool
    Axes.Top: bool
    Axes.X: bool
    Axes.Y: bool
    Axes.Z: bool
    Axes.new(axes: any) -> Axes
```

### `BrickColor`

```text
data type BrickColor
    BrickColor.Black() -> BrickColor
    BrickColor.Blue() -> BrickColor
    BrickColor.Color: Color3
    BrickColor.DarkGray() -> BrickColor
    BrickColor.Gray() -> BrickColor
    BrickColor.Green() -> BrickColor
    BrickColor.Name: string
    BrickColor.Number: number
    BrickColor.Red() -> BrickColor
    BrickColor.White() -> BrickColor
    BrickColor.Yellow() -> BrickColor
    BrickColor.b: number
    BrickColor.g: number
    BrickColor.new(val: number) -> BrickColor
    BrickColor.palette(paletteValue: number) -> BrickColor
    BrickColor.r: number
    BrickColor.random() -> BrickColor
```

### `CFrame`

```text
data type CFrame
    CFrame.AngleBetween(other: CFrame) -> number
    CFrame.Angles(rx: number, ry: number, rz: number) -> CFrame
    CFrame.FuzzyEq(other: CFrame, epsilon?: number) -> bool
    CFrame.GetComponents() -> any
    CFrame.Inverse() -> CFrame
    CFrame.Lerp(goal: CFrame, alpha: number) -> CFrame
    CFrame.LookVector: Vector3
    CFrame.Orthonormalize() -> CFrame
    CFrame.PointToObjectSpace(...: Vector3) -> ...Vector3
    CFrame.PointToWorldSpace(...: Vector3) -> ...Vector3
    CFrame.Position: Vector3
    CFrame.RightVector: Vector3
    CFrame.Rotation: CFrame
    CFrame.ToAxisAngle() -> (Vector3, number)
    CFrame.ToEulerAngles(order?: Enum.RotationOrder) -> (number, number, number)
    CFrame.ToEulerAnglesXYZ() -> (number, number, number)
    CFrame.ToEulerAnglesYXZ() -> (number, number, number)
    CFrame.ToObjectSpace(...: CFrame) -> ...CFrame
    CFrame.ToOrientation() -> (number, number, number)
    CFrame.ToWorldSpace(...: CFrame) -> ...CFrame
    CFrame.UpVector: Vector3
    CFrame.VectorToObjectSpace(...: Vector3) -> ...Vector3
    CFrame.VectorToWorldSpace(...: Vector3) -> ...Vector3
    CFrame.X: number
    CFrame.XVector: Vector3
    CFrame.Y: number
    CFrame.YVector: Vector3
    CFrame.Z: number
    CFrame.ZVector: Vector3
    CFrame.components() -> any
    CFrame.fromAxisAngle(v: Vector3, r: number) -> CFrame
    CFrame.fromEulerAngles(rx: number, ry: number, rz: number, order?: Enum.RotationOrder) -> CFrame
    CFrame.fromEulerAnglesXYZ(rx: number, ry: number, rz: number) -> CFrame
    CFrame.fromEulerAnglesYXZ(rx: number, ry: number, rz: number) -> CFrame
    CFrame.fromMatrix(pos: Vector3, vX: Vector3, vY: Vector3, vZ?: Vector3) -> CFrame
    CFrame.fromOrientation(rx: number, ry: number, rz: number) -> CFrame
    CFrame.fromRotationBetweenVectors(from: Vector3, to: Vector3) -> CFrame
    CFrame.identity: CFrame
    CFrame.lookAlong(at: Vector3, direction: Vector3, up?: Vector3) -> CFrame
    CFrame.lookAt(at: Vector3, lookAt: Vector3, up?: Vector3) -> CFrame
    CFrame.new() -> CFrame
```

### `CatalogSearchParams`

```text
data type CatalogSearchParams
    CatalogSearchParams.AssetTypes: [Enum.AvatarAssetType]
    CatalogSearchParams.BundleTypes: [Enum.BundleType]
    CatalogSearchParams.CategoryFilter: Enum.CatalogCategoryFilter
    CatalogSearchParams.CreatorId: number
    CatalogSearchParams.CreatorName: string
    CatalogSearchParams.CreatorType: Enum.CreatorTypeFilter
    CatalogSearchParams.IncludeOffSale: bool
    CatalogSearchParams.Limit: number
    CatalogSearchParams.MaxPrice: number
    CatalogSearchParams.MinPrice: number
    CatalogSearchParams.SalesTypeFilter: Enum.SalesTypeFilter
    CatalogSearchParams.SearchKeyword: string
    CatalogSearchParams.SortAggregation: Enum.CatalogSortAggregation
    CatalogSearchParams.SortType: Enum.CatalogSortType
    CatalogSearchParams.new() -> CatalogSearchParams
```

### `Collection`

```text
data type Collection
    Collection.Destroy()
    Collection.Enabled: bool
    Collection.ForEach(callback: any)
    Collection.GetCount() -> number
    Collection.Query: string
    Collection.Root: Instance
```

### `Color3`

```text
data type Color3
    Color3.B: number
    Color3.G: number
    Color3.GetContrastRatio(other: Color3) -> number
    Color3.GetContrastingColor(...: any) -> Color3
    Color3.GetLuminance() -> number
    Color3.Lerp(color: Color3, alpha: number) -> Color3
    Color3.R: number
    Color3.ToHSV() -> (number, number, number)
    Color3.ToHex() -> string
    Color3.fromHSV(hue: number, saturation: number, value: number) -> Color3
    Color3.fromHex(hex: string) -> Color3
    Color3.fromRGB(red?: number, green?: number, blue?: number) -> Color3
    Color3.new(red?: number, green?: number, blue?: number) -> Color3
```

### `ColorSequence`

```text
data type ColorSequence
    ColorSequence.Keypoints: any
    ColorSequence.new(c: Color3) -> ColorSequence
```

### `ColorSequenceKeypoint`

```text
data type ColorSequenceKeypoint
    ColorSequenceKeypoint.Time: number
    ColorSequenceKeypoint.Value: Color3
    ColorSequenceKeypoint.new(time: number, color: Color3) -> ColorSequenceKeypoint
```

### `Content`

```text
data type Content
    Content.Object: Object?
    Content.SourceType: Enum.ContentSourceType
    Content.Uri: string?
    Content.fromAssetId(assetId: number) -> Content
    Content.fromObject(object: Object) -> Content
    Content.fromUri(uri: string) -> Content
    Content.none: Content
```

### `DateTime`

```text
data type DateTime
    DateTime.FormatLocalTime(format: string, locale: string) -> string
    DateTime.FormatUniversalTime(format: string, locale: string) -> string
    DateTime.ToIsoDate() -> string
    DateTime.ToLocalTime() -> any
    DateTime.ToUniversalTime() -> any
    DateTime.UnixTimestamp: number
    DateTime.UnixTimestampMillis: number
    DateTime.fromIsoDate(isoDate?: string) -> DateTime
    DateTime.fromLocalTime(year?: number, month?: number, day?: number, hour?: number, minute?: number, second?: number, millisecond?: number) -> DateTime
    DateTime.fromUniversalTime(year?: number, month?: number, day?: number, hour?: number, minute?: number, second?: number, millisecond?: number) -> DateTime
    DateTime.fromUnixTimestamp(unixTimestamp?: number) -> DateTime
    DateTime.fromUnixTimestampMillis(unixTimestampMillis?: number) -> DateTime
    DateTime.now() -> DateTime
```

### `DockWidgetPluginGuiInfo`

```text
data type DockWidgetPluginGuiInfo
    DockWidgetPluginGuiInfo.FloatingXSize: number
    DockWidgetPluginGuiInfo.FloatingYSize: number
    DockWidgetPluginGuiInfo.InitialEnabled: bool
    DockWidgetPluginGuiInfo.InitialEnabledShouldOverrideRestore: bool
    DockWidgetPluginGuiInfo.MinHeight: number
    DockWidgetPluginGuiInfo.MinWidth: number
    DockWidgetPluginGuiInfo.new(InitialDockState?: Enum.InitialDockState, InitialEnabled?: bool, InitialEnabledShouldOverrideRestore?: bool, FloatingXSize?: number, FloatingYSize?: number, MinWidth?: number, MinHeight?: number) -> DockWidgetPluginGuiInfo
```

### `Faces`

```text
data type Faces
    Faces.Back: bool
    Faces.Bottom: bool
    Faces.Front: bool
    Faces.Left: bool
    Faces.Right: bool
    Faces.Top: bool
    Faces.new(normalIds...: any) -> Faces
```

### `FloatCurveKey`

```text
data type FloatCurveKey
    FloatCurveKey.Interpolation: Enum.KeyInterpolationMode
    FloatCurveKey.LeftTangent: number
    FloatCurveKey.RightTangent: number
    FloatCurveKey.Time: number
    FloatCurveKey.Value: number
    FloatCurveKey.new(time: number, value: number, Interpolation?: Enum.KeyInterpolationMode) -> FloatCurveKey
```

### `Font`

```text
data type Font
    Font.Bold: bool
    Font.Family: string
    Font.Style: Enum.FontStyle
    Font.Weight: Enum.FontWeight
    Font.fromEnum(font: Enum.Font) -> Font
    Font.fromId(id: number, weight?: Enum.FontWeight, style?: Enum.FontStyle) -> Font
    Font.fromName(name: string, weight?: Enum.FontWeight, style?: Enum.FontStyle) -> Font
    Font.new(family: string, weight?: Enum.FontWeight, style?: Enum.FontStyle) -> Font
```

### `InstanceHandle`

```text
data type InstanceHandle
    InstanceHandle.Get() -> Instance?
    InstanceHandle.Wait(timeout?: number?) -> Instance?
    InstanceHandle.new(instance?: Instance?) -> InstanceHandle
```

### `NumberRange`

```text
data type NumberRange
    NumberRange.Max: number
    NumberRange.Min: number
    NumberRange.new(value: number) -> NumberRange
```

### `NumberSequence`

```text
data type NumberSequence
    NumberSequence.Keypoints: any
    NumberSequence.new(n: number) -> NumberSequence
```

### `NumberSequenceKeypoint`

```text
data type NumberSequenceKeypoint
    NumberSequenceKeypoint.Envelope: number
    NumberSequenceKeypoint.Time: number
    NumberSequenceKeypoint.Value: number
    NumberSequenceKeypoint.new(time: number, value: number) -> NumberSequenceKeypoint
```

### `OverlapParams`

```text
data type OverlapParams
    OverlapParams.AddToFilter(instances: any)
    OverlapParams.BruteForceAllSlow: bool
    OverlapParams.CollisionGroup: string
    OverlapParams.ExcludeInstances: [Instance]?
    OverlapParams.FilterDescendantsInstances: any
    OverlapParams.FilterType: Enum.RaycastFilterType
    OverlapParams.IncludeInstances: [Instance]?
    OverlapParams.MaxParts: number
    OverlapParams.RespectCanCollide: bool
    OverlapParams.Tolerance: number
    OverlapParams.new() -> OverlapParams
```

### `Path2DControlPoint`

```text
data type Path2DControlPoint
    Path2DControlPoint.LeftTangent: UDim2
    Path2DControlPoint.Position: UDim2
    Path2DControlPoint.RightTangent: UDim2
    Path2DControlPoint.new() -> Path2DControlPoint
```

### `PathWaypoint`

```text
data type PathWaypoint
    PathWaypoint.Action: Enum.PathWaypointAction
    PathWaypoint.Label: string
    PathWaypoint.Position: Vector3
    PathWaypoint.new(position?: Vector3, action?: Enum.PathWaypointAction, label?: string) -> PathWaypoint
```

### `PhysicalProperties`

```text
data type PhysicalProperties
    PhysicalProperties.AcousticAbsorption: number
    PhysicalProperties.Density: number
    PhysicalProperties.Elasticity: number
    PhysicalProperties.ElasticityWeight: number
    PhysicalProperties.Friction: number
    PhysicalProperties.FrictionWeight: number
    PhysicalProperties.new(material: Enum.Material) -> PhysicalProperties
```

### `RBXScriptConnection`

```text
data type RBXScriptConnection
    RBXScriptConnection.Connected: bool
    RBXScriptConnection.Disconnect()
```

### `RBXScriptSignal`

```text
data type RBXScriptSignal
    RBXScriptSignal.Connect(func: any) -> RBXScriptConnection
    RBXScriptSignal.ConnectParallel(func: any) -> RBXScriptConnection
    RBXScriptSignal.Once(func: any) -> RBXScriptConnection
    RBXScriptSignal.Wait() -> any
```

### `Random`

```text
data type Random
    Random.Clone() -> Random
    Random.NextInteger(min: number, max: number) -> int
    Random.NextNumber() -> number
    Random.NextUnitVector() -> Vector3
    Random.Shuffle(tb: any)
    Random.new(seed?: number) -> Random
```

### `Ray`

```text
data type Ray
    Ray.ClosestPoint(point: Vector3) -> Vector3
    Ray.Direction: Vector3
    Ray.Distance(point: Vector3) -> number
    Ray.Origin: Vector3
    Ray.Unit: Ray
    Ray.new(Origin?: Vector3, Direction?: Vector3) -> Ray
```

### `RaycastParams`

```text
data type RaycastParams
    RaycastParams.AddToFilter(instances: any)
    RaycastParams.BruteForceAllSlow: bool
    RaycastParams.CollisionGroup: string
    RaycastParams.ExcludeInstances: [Instance]?
    RaycastParams.FilterDescendantsInstances: any
    RaycastParams.FilterType: Enum.RaycastFilterType
    RaycastParams.IgnoreWater: bool
    RaycastParams.IncludeInstances: [Instance]?
    RaycastParams.Margin: number
    RaycastParams.RespectCanCollide: bool
    RaycastParams.SizeGradient: number
    RaycastParams.new() -> RaycastParams
```

### `RaycastResult`

```text
data type RaycastResult
    RaycastResult.Distance: number
    RaycastResult.Instance: BasePart
    RaycastResult.Material: Enum.Material
    RaycastResult.Normal: Vector3
    RaycastResult.Position: Vector3
```

### `Rect`

```text
data type Rect
    Rect.Height: number
    Rect.Max: Vector2
    Rect.Min: Vector2
    Rect.Width: number
    Rect.new() -> Rect
```

### `Region3`

```text
data type Region3
    Region3.CFrame: CFrame
    Region3.ExpandToGrid(resolution: number) -> Region3
    Region3.Size: Vector3
    Region3.new(min?: Vector3, max?: Vector3) -> Region3
```

### `Region3int16`

```text
data type Region3int16
    Region3int16.Max: Vector3int16
    Region3int16.Min: Vector3int16
    Region3int16.new(min?: Vector3int16, max?: Vector3int16) -> Region3int16
```

### `RotationCurveKey`

```text
data type RotationCurveKey
    RotationCurveKey.Interpolation: Enum.KeyInterpolationMode
    RotationCurveKey.LeftTangent: number
    RotationCurveKey.RightTangent: number
    RotationCurveKey.Time: number
    RotationCurveKey.Value: CFrame
    RotationCurveKey.new(time: number, cframe: CFrame, Interpolation?: Enum.KeyInterpolationMode) -> RotationCurveKey
```

### `Secret`

```text
data type Secret
    Secret.AddPrefix(prefix: string) -> Secret
    Secret.AddSuffix(suffix: string) -> Secret
```

### `SecurityCapabilities`

```text
data type SecurityCapabilities
    SecurityCapabilities.Add(...: any) -> SecurityCapabilities
    SecurityCapabilities.Contains(...: any) -> bool
    SecurityCapabilities.Remove(...: any) -> SecurityCapabilities
    SecurityCapabilities.fromCurrent() -> SecurityCapabilities
    SecurityCapabilities.new(...: any) -> SecurityCapabilities
```

### `SharedTable`

```text
data type SharedTable
    SharedTable.clear(st: SharedTable)
    SharedTable.clone(st: SharedTable, deep?: bool?) -> SharedTable
    SharedTable.cloneAndFreeze(st: SharedTable, deep?: bool?) -> SharedTable
    SharedTable.increment(st: SharedTable, key: any, delta: number) -> number
    SharedTable.isFrozen(st: SharedTable) -> bool
    SharedTable.new() -> SharedTable
    SharedTable.size(st: SharedTable) -> number
    SharedTable.update(st: SharedTable, key: any, f: any)
```

### `TweenInfo`

```text
data type TweenInfo
    TweenInfo.DelayTime: number
    TweenInfo.EasingDirection: Enum.EasingDirection
    TweenInfo.EasingStyle: Enum.EasingStyle
    TweenInfo.RepeatCount: number
    TweenInfo.Reverses: bool
    TweenInfo.Time: number
    TweenInfo.new(time?: number, easingStyle?: Enum.EasingStyle, easingDirection?: Enum.EasingDirection, repeatCount?: number, reverses?: bool, delayTime?: number) -> TweenInfo
```

### `UDim`

```text
data type UDim
    UDim.Offset: number
    UDim.Scale: number
    UDim.new(Scale?: number, Offset?: number) -> UDim
```

### `UDim2`

```text
data type UDim2
    UDim2.Height: UDim
    UDim2.Lerp(goal: UDim2, alpha: number) -> UDim2
    UDim2.Width: UDim
    UDim2.X: UDim
    UDim2.Y: UDim
    UDim2.fromOffset(xOffset?: number, yOffset?: number) -> UDim2
    UDim2.fromScale(xScale?: number, yScale?: number) -> UDim2
    UDim2.new() -> UDim2
```

### `User`

```text
data type User
    User.DomainId: int
    User.DomainType: Enum.DomainType
    User.Id: int
    User.ToString() -> string
    User.fromId(domainUserId: int) -> User
    User.fromString(userString: string) -> User
```

### `ValueCurveKey`

```text
data type ValueCurveKey
    ValueCurveKey.Interpolation: Enum.KeyInterpolationMode
    ValueCurveKey.LeftTangent: number
    ValueCurveKey.RightTangent: number
    ValueCurveKey.Time: number
    ValueCurveKey.Value: any
    ValueCurveKey.new(time: number, value: any, Interpolation?: Enum.KeyInterpolationMode) -> ValueCurveKey
```

### `Vector2`

```text
data type Vector2
    Vector2.Abs() -> Vector2
    Vector2.Angle(other: Vector2, isSigned?: bool) -> number
    Vector2.Ceil() -> Vector2
    Vector2.Cross(other: Vector2) -> number
    Vector2.Dot(v: Vector2) -> number
    Vector2.Floor() -> Vector2
    Vector2.FuzzyEq(other: Vector2, epsilon?: number) -> bool
    Vector2.Lerp(v: Vector2, alpha: number) -> Vector2
    Vector2.Magnitude: number
    Vector2.Max(others...: any) -> Vector2
    Vector2.Min(others...: any) -> Vector2
    Vector2.Sign() -> Vector2
    Vector2.Unit: Vector2
    Vector2.X: number
    Vector2.Y: number
    Vector2.new(x?: number, y?: number) -> Vector2
    Vector2.one: Vector2
    Vector2.xAxis: Vector2
    Vector2.yAxis: Vector2
    Vector2.zero: Vector2
```

### `Vector2int16`

```text
data type Vector2int16
    Vector2int16.X: number
    Vector2int16.Y: number
    Vector2int16.new(x?: number, y?: number) -> Vector2int16
```

### `Vector3`

```text
data type Vector3
    Vector3.Abs() -> Vector3
    Vector3.Angle(other: Vector3, axis?: Vector3) -> number
    Vector3.Ceil() -> Vector3
    Vector3.Cross(other: Vector3) -> Vector3
    Vector3.Dot(other: Vector3) -> number
    Vector3.Floor() -> Vector3
    Vector3.FromAxis(axis: Enum.Axis) -> Vector3
    Vector3.FromNormalId(normal: Enum.NormalId) -> Vector3
    Vector3.FuzzyEq(other: Vector3, epsilon?: number) -> bool
    Vector3.Lerp(goal: Vector3, alpha: number) -> Vector3
    Vector3.Magnitude: number
    Vector3.Max(others...: any) -> Vector3
    Vector3.Min(others...: any) -> Vector3
    Vector3.Sign() -> Vector3
    Vector3.Unit: Vector3
    Vector3.X: number
    Vector3.Y: number
    Vector3.Z: number
    Vector3.new(x?: number, y?: number, z?: number) -> Vector3
    Vector3.one: Vector3
    Vector3.xAxis: Vector3
    Vector3.yAxis: Vector3
    Vector3.zAxis: Vector3
    Vector3.zero: Vector3
```

### `Vector3int16`

```text
data type Vector3int16
    Vector3int16.X: number
    Vector3int16.Y: number
    Vector3int16.Z: number
    Vector3int16.new(x?: number, y?: number, z?: number) -> Vector3int16
```

### `thread`

```text
data type thread
```
