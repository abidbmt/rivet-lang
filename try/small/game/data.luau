-- Roblox's API for the stand-in, written by Rivet.
return {
	classes = {
		Animation = { "Instance", " AnimationContent:xContent AnimationId:xany", "", "", "", true, false, [=[

AnimationContent = None > AnimationId ~ AnimationContent AnimationId
AnimationId = "" > AnimationContent ~ AnimationContent AnimationId
]=], "" },
		AnimationController = { "Instance", " ", "", "", "", true, false, [=[

]=], "LoadAnimation" },
		AnimationTrack = { "Instance", " Animation:oAnimation! IsPlaying:xbool! Length:nnumber! Looped:xbool Priority:xEnum.AnimationPriority Speed:nnumber! TimePosition:nnumber WeightCurrent:nnumber! WeightTarget:nnumber!", "DidLoop Ended KeyframeReached Stopped", "AdjustSpeed:float? AdjustWeight:float?,float? GetMarkerReachedSignal:string GetParameter:string GetParameterDefaults: GetTargetInstance:string GetTargetNames: GetTimeOfKeyframe:string Play:float?,float?,float? SetParameter:string,Variant SetTargetInstance:string,Object Stop:float?", "", false, false, [=[

]=], "" },
		Animator = { "Instance", " EvaluationThrottled:xbool! PreferLodEnabled:xbool RootMotion:xCFrame! RootMotionWeight:nnumber!", "AnimationPlayed", "ApplyJointVelocities:Variant GetPlayingAnimationTracks: GetTrackByAnimationId:ContentId LoadAnimation:Object RegisterEvaluationParallelCallback:Function", "", true, false, [=[

EvaluationThrottled = false
PreferLodEnabled = true ~
RootMotion = 0 0 0 1 0 0 0 1 0 0 0 1
RootMotionWeight = 0 | float
]=], "" },
		Attachment = { "Instance", " Axis:xVector3 CFrame:xCFrame Orientation:xVector3 Position:xVector3 SecondaryAxis:xVector3 Visible:xbool WorldAxis:xVector3 WorldCFrame:xCFrame WorldOrientation:xVector3 WorldPosition:xVector3 WorldSecondaryAxis:xVector3", "", "GetConstraints:", "", true, false, [=[

Axis = 1 0 0 | ? > CFrame Orientation SecondaryAxis WorldAxis WorldCFrame WorldOrientation WorldSecondaryAxis ~ Axis- WorldAxis- SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- CFrame WorldCFrame-
CFrame = 0 0 0 1 0 0 0 1 0 0 0 1 > Axis Orientation Position WorldAxis WorldCFrame WorldOrientation WorldPosition ~ Axis- WorldAxis- Orientation- WorldOrientation- Position- WorldPosition- CFrame WorldCFrame-
Orientation = -0 0 0 | ? > Axis CFrame SecondaryAxis WorldAxis WorldCFrame WorldOrientation WorldSecondaryAxis ~ Axis- WorldAxis- SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- CFrame WorldCFrame-
Position = 0 0 0 > CFrame WorldCFrame WorldPosition ~ Position- WorldPosition- CFrame WorldCFrame-
SecondaryAxis = 0 1 0 | ? > CFrame Orientation WorldCFrame WorldOrientation WorldSecondaryAxis ~ SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- CFrame WorldCFrame-
Visible = false
WorldAxis = 1 0 0 | ? > Axis CFrame Orientation SecondaryAxis WorldCFrame WorldOrientation WorldSecondaryAxis ~ Axis- WorldAxis- SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- CFrame WorldCFrame-
WorldCFrame = 0 0 0 1 0 0 0 1 0 0 0 1 > Axis CFrame Orientation Position WorldAxis WorldOrientation WorldPosition ~ Axis- WorldAxis- Orientation- WorldOrientation- Position- WorldPosition- CFrame WorldCFrame-
WorldOrientation = -0 0 0 | ? > Axis CFrame Orientation SecondaryAxis WorldAxis WorldCFrame WorldSecondaryAxis ~ Axis- WorldAxis- SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- CFrame WorldCFrame- SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- CFrame WorldCFrame-
WorldPosition = 0 0 0 > CFrame Position WorldCFrame ~ Position- WorldPosition- CFrame WorldCFrame-
WorldSecondaryAxis = 0 1 0 | ? > CFrame Orientation SecondaryAxis WorldCFrame WorldOrientation ~ SecondaryAxis- WorldSecondaryAxis- Orientation- WorldOrientation- CFrame WorldCFrame-
]=], "" },
		AudioChannelMixer = { "Instance", " Layout:xEnum.AudioChannelLayout", "WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins:", "", true, false, [=[

Layout = Stereo
]=], "" },
		AudioChannelSplitter = { "Instance", " Layout:xEnum.AudioChannelLayout", "WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins:", "", true, false, [=[

Layout = Stereo
]=], "" },
		AudioDeviceOutput = { "Instance", " Player:oPlayer", "WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins:", "", true, false, [=[

Player = nil
]=], "" },
		AudioEcho = { "Instance", " Bypass:xbool DelayTime:nnumber DryLevel:nnumber Feedback:nnumber RampTime:nnumber WetLevel:nnumber", "WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins:", "", true, false, [=[

Bypass = false
DelayTime = 1 | float 0.0010000000474974513..5
DryLevel = 0 | float -80..10
Feedback = 0.5 | float 0..1
RampTime = 0 | float 0..60000
WetLevel = 0 | float -80..10
]=], "" },
		AudioEmitter = { "Instance", " AcousticSimulationEnabled:xbool AudioInteractionGroup:xstring DiffractionEnabled:xEnum.SimulationMode DistanceAttenuationBounds:xNumberRange DistanceAttenuationMode:xEnum.DistanceAttenuationMode OcclusionEnabled:xEnum.SimulationMode PositionInstance:oInstance PositionType:xEnum.EmitterPositionType ReverbEnabled:xEnum.SimulationMode", "WiringChanged", "GetAngleAttenuation: GetAudibilityFor:Object GetConnectedWires:string GetDistanceAttenuation: GetInputPins: GetInteractingListeners: GetOutputPins: GetWorldCFrame: SetAngleAttenuation:Dictionary SetDistanceAttenuation:Dictionary", "", true, false, [=[

AcousticSimulationEnabled = true ~ SimulationFidelity AcousticSimulationEnabled
AudioInteractionGroup = ""
DiffractionEnabled = Default
DistanceAttenuationBounds = 4 10000
DistanceAttenuationMode = Custom
OcclusionEnabled = Default
PositionInstance = nil
PositionType = Parent
ReverbEnabled = Default
]=], "" },
		AudioFader = { "Instance", " Bypass:xbool Volume:nnumber", "WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins:", "", true, false, [=[

Bypass = false
Volume = 1 | float 0..10
]=], "" },
		AudioFilter = { "Instance", " Bypass:xbool FilterType:xEnum.AudioFilterType Frequency:nnumber Gain:nnumber Q:nnumber", "WiringChanged", "GetConnectedWires:string GetGainAt:float GetInputPins: GetOutputPins:", "", true, false, [=[

Bypass = false
FilterType = Peak
Frequency = 2000 | float 20..22000
Gain = 0 | float -30..30
Q = 0.707 | float 0.10000000149011612..10
]=], "" },
		AudioLimiter = { "Instance", " Bypass:xbool MaxLevel:nnumber Release:nnumber", "WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins:", "", true, false, [=[

Bypass = false
MaxLevel = 0 | float -12..0 ~
Release = 0.01 | float 0.0010000000474974513..1
]=], "" },
		AudioListener = { "Instance", " AcousticSimulationEnabled:xbool AudioInteractionGroup:xstring DiffractionEnabled:xEnum.SimulationMode OcclusionEnabled:xEnum.SimulationMode PositionInstance:oInstance PositionType:xEnum.ListenerPositionType ReverbEnabled:xEnum.SimulationMode", "WiringChanged", "GetAngleAttenuation: GetAudibilityFor:Object GetConnectedWires:string GetDistanceAttenuation: GetInputPins: GetInteractingEmitters: GetOutputPins: GetWorldCFrame: SetAngleAttenuation:Dictionary SetDistanceAttenuation:Dictionary", "", true, false, [=[

AcousticSimulationEnabled = true ~ SimulationFidelity AcousticSimulationEnabled
AudioInteractionGroup = ""
DiffractionEnabled = Default
OcclusionEnabled = Default
PositionInstance = nil
PositionType = Parent
ReverbEnabled = Default
]=], "" },
		AudioPlayer = { "Instance", " Asset:xany AudioContent:xContent AutoLoad:xbool AutoPlay:xbool IsPlaying:xbool! IsReady:xbool! LoopRegion:xNumberRange Looping:xbool PlaybackRegion:xNumberRange PlaybackSpeed:nnumber TimeLength:nnumber! TimePosition:nnumber Volume:nnumber", "Ended Looped WiringChanged", "Cancel:int64? GetConnectedWires:string GetInputPins: GetOutputPins: GetWaveformAsync:NumberRange,int Play:double? Stop:double?", "", true, false, [=[

Asset = "" > AudioContent ~ IsReady TimeLength AssetId Asset AudioContent
AudioContent = None > Asset ~ IsReady TimeLength AssetId Asset AudioContent
AutoLoad = true
AutoPlay = false
IsPlaying = false
IsReady = false
LoopRegion = 0 60000
Looping = false
PlaybackRegion = 0 60000
PlaybackSpeed = 1 | double 0..20
TimeLength = 0 | float
TimePosition = 0 | double
Volume = 1 | float 0..10
]=], "" },
		AudioReverb = { "Instance", " Bypass:xbool DecayRatio:nnumber DecayTime:nnumber Density:nnumber Diffusion:nnumber DryLevel:nnumber EarlyDelayTime:nnumber HighCutFrequency:nnumber LateDelayTime:nnumber LowShelfFrequency:nnumber LowShelfGain:nnumber ReferenceFrequency:nnumber WetLevel:nnumber", "WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins:", "", true, false, [=[

Bypass = false
DecayRatio = 0.5 | float 0.10000000149011612..1
DecayTime = 1.5 | float 0.10000000149011612..20
Density = 1 | float 0.10000000149011612..1
Diffusion = 1 | float 0.10000000149011612..1
DryLevel = 0 | float -80..20
EarlyDelayTime = 0.02 | float 0..0.30000001192092896
HighCutFrequency = 20000 | float 20..20000
LateDelayTime = 0.04 | float 0..0.10000000149011612
LowShelfFrequency = 250 | float 20..20000
LowShelfGain = 0 | float -36..12
ReferenceFrequency = 5000 | float 20..20000
WetLevel = -6 | float -80..20
]=], "" },
		AudioTextToSpeech = { "Instance", " AutoLocalize:xbool IsLoaded:xbool! IsPlaying:xbool! Looping:xbool Pitch:nnumber PlaybackSpeed:nnumber Speed:nnumber Text:xstring TimeLength:nnumber! TimePosition:nnumber VoiceId:xstring Volume:nnumber", "Ended Looped WiringChanged", "GetConnectedWires:string GetInputPins: GetOutputPins: GetWaveformAsync:NumberRange,int LoadAsync: Pause: Play: Unload:", "", true, false, [=[

AutoLocalize = true ~ IsLoaded TimeLength AutoLocalize
IsLoaded = false
IsPlaying = false
Looping = false
Pitch = 0 | float -12..12 ~ IsLoaded TimeLength Pitch
PlaybackSpeed = 1 | float 0..20
Speed = 1 | float 0.5..2 ~ IsLoaded TimeLength Speed
Text = "" ~ IsLoaded TimeLength Text
TimeLength = 0 | float
TimePosition = 0 | double
VoiceId = "" ~ IsLoaded TimeLength VoiceId
Volume = 1 | float 0..3
]=], "" },
		Backpack = { "Instance", " ", "", "", "", true, false, [=[

]=], "" },
		BasePart = { "PVInstance", " Anchored:xbool AssemblyAngularVelocity:xVector3 AssemblyCenterOfMass:xVector3! AssemblyLinearVelocity:xVector3 AssemblyMass:nnumber! AssemblyRootPart:oBasePart! AudioCanCollide:xbool BackSurface:xEnum.SurfaceType BottomSurface:xEnum.SurfaceType BrickColor:xBrickColor CFrame:xCFrame CanCollide:xbool CanQuery:xbool CanTouch:xbool CastShadow:xbool CenterOfMass:xVector3! CollisionGroup:xstring Color:xColor3 CurrentPhysicalProperties:xPhysicalProperties! CustomPhysicalProperties:xPhysicalProperties EnableFluidForces:xbool ExtentsCFrame:xCFrame! ExtentsSize:xVector3! FrontSurface:xEnum.SurfaceType LeftSurface:xEnum.SurfaceType LocalTransparencyModifier:nnumber Locked:xbool Mass:nnumber! Massless:xbool Material:xEnum.Material MaterialVariant:xstring Orientation:xVector3 PivotOffset:xCFrame Position:xVector3 ReceiveAge:nnumber! Reflectance:nnumber ResizeIncrement:iint! ResizeableFaces:xFaces! RightSurface:xEnum.SurfaceType RootPriority:iint Rotation:xVector3 Size:xVector3 TopSurface:xEnum.SurfaceType Transparency:nnumber", "TouchEnded Touched", "AngularAccelerationToTorque:Vector3,Vector3? ApplyAngularImpulse:Vector3 ApplyImpulse:Vector3 ApplyImpulseAtPosition:Vector3,Vector3 BindToCollisionSummaries:Function CanCollideWith:Object CanSetNetworkOwnership: GetClosestPointOnSurface:Vector3 GetConnectedParts:bool? GetJoints: GetMass: GetNetworkOwner: GetNetworkOwnershipAuto: GetNoCollisionConstraints: GetTouchingParts: GetVelocityAtPosition:Vector3 IntersectAsync:Instances,Enum.CollisionFidelity?,Enum.RenderFidelity? IsGrounded: Resize:Enum.NormalId,int SetNetworkOwner:Object? SetNetworkOwnershipAuto: SubtractAsync:Instances,Enum.CollisionFidelity?,Enum.RenderFidelity? TorqueToAngularAcceleration:Vector3,Vector3? UnionAsync:Instances,Enum.CollisionFidelity?,Enum.RenderFidelity?", "", false, false, [=[

Anchored = false > AssemblyMass ~ Anchored AssemblyMass AssemblyCenterOfMass
AssemblyAngularVelocity = 0 0 0 ~
AssemblyCenterOfMass = 0 0 0
AssemblyLinearVelocity = 0 0 0 ~
AssemblyMass = 6.7200003 | float
AssemblyRootPart = nil
AudioCanCollide = true
BackSurface = Smooth ~ BackSurface BackSurfaceInput
BottomSurface = Inlet ~ BottomSurface BottomSurfaceInput
BrickColor = Medium stone grey > Color ~ BrickColor Color
CFrame = 0 0 0 1 0 0 0 1 0 0 0 1 > AssemblyCenterOfMass ExtentsCFrame Orientation Position Rotation ~ CFrame Position AssemblyCenterOfMass Orientation Rotation
CanCollide = true
CanQuery = true
CanTouch = true
CastShadow = true
CenterOfMass = 0 0 0
CollisionGroup = "Default"
Color = 0.6392157 0.63529414 0.64705884 | ? > BrickColor ~ BrickColor Color
CurrentPhysicalProperties = 0.7 0.3 0.5 1 1
CustomPhysicalProperties = nil > AssemblyMass CurrentPhysicalProperties Mass ~ CurrentPhysicalProperties- CustomPhysicalProperties AssemblyMass AssemblyCenterOfMass
EnableFluidForces = true
ExtentsCFrame = 0 0 0 1 0 0 0 1 0 0 0 1
ExtentsSize = 4 1.2 2
FrontSurface = Smooth ~ FrontSurface FrontSurfaceInput
LeftSurface = Smooth ~ LeftSurface LeftSurfaceInput
LocalTransparencyModifier = 0 | float
Locked = false
Mass = 6.7200003 | float
Massless = false ~ Massless AssemblyMass
Material = Plastic > CurrentPhysicalProperties ~ Material CurrentPhysicalProperties-
MaterialVariant = "" ~ MaterialVariant CurrentPhysicalProperties-
Orientation = 0 0 0 > CFrame ExtentsCFrame Rotation ~ CFrame Position AssemblyCenterOfMass Orientation Rotation
PivotOffset = 0 0 0 1 0 0 0 1 0 0 0 1
Position = 0 0 0 > AssemblyCenterOfMass CFrame ExtentsCFrame ~ CFrame Position AssemblyCenterOfMass Orientation Rotation
ReceiveAge = 0 | float
Reflectance = 0 | float
ResizeIncrement = 1 | int
RightSurface = Smooth ~ RightSurface RightSurfaceInput
RootPriority = 0 | int -127..127
Rotation = 0 0 0 > CFrame ExtentsCFrame Orientation ~ CFrame Position AssemblyCenterOfMass Orientation Rotation
Size = 4 1.2 2 | 0.001..2048 > AssemblyMass ExtentsSize Mass ~ Size AssemblyMass Mass
TopSurface = Smooth ~ TopSurface TopSurfaceInput
Transparency = 0 | float
]=], "" },
		BasePlayerGui = { "Instance", " ", "", "GetGuiObjectsAtPosition:int,int", "", false, false, [=[

]=], "" },
		BaseRemoteEvent = { "Instance", " ", "", "", "", false, false, [=[

]=], "" },
		BaseScript = { "LuaSourceContainer", " Disabled:xbool Enabled:xbool RunContext:xEnum.RunContext!", "", "", "", false, false, [=[

Disabled = false > Enabled ~ Enabled Disabled
Enabled = true > Disabled ~ Enabled Disabled
RunContext = Legacy ~
]=], "" },
		BillboardGui = { "LayerCollector", " Active:xbool Adornee:oInstance AlwaysOnTop:xbool Brightness:nnumber ClipsDescendants:xbool CurrentDistance:nnumber! DistanceStep:nnumber ExtentsOffset:xVector3 ExtentsOffsetWorldSpace:xVector3 LightInfluence:nnumber MaxDistance:nnumber PlayerToHideFrom:oInstance Size:xUDim2 SizeOffset:xVector2 StudsOffset:xVector3 StudsOffsetWorldSpace:xVector3", "", "", "", true, false, [=[

Active = false
Adornee = nil
AlwaysOnTop = false
Brightness = 1 | float 0..10000
ClipsDescendants = false
CurrentDistance = 0 | float
DistanceStep = 0 | float 0..
Enabled = true > CurrentDistance
ExtentsOffset = 0 0 0
ExtentsOffsetWorldSpace = 0 0 0
LightInfluence = 0 | float
MaxDistance = inf | float
PlayerToHideFrom = nil
Size = 0 0 0 0
SizeOffset = 0 0
StudsOffset = 0 0 0
StudsOffsetWorldSpace = 0 0 0
]=], "" },
		Camera = { "PVInstance", " CFrame:xCFrame CameraSubject:oInstance CameraType:xEnum.CameraType DiagonalFieldOfView:nnumber FieldOfView:nnumber FieldOfViewMode:xEnum.FieldOfViewMode Focus:xCFrame HeadLocked:xbool HeadScale:nnumber MaxAxisFieldOfView:nnumber NearPlaneZ:nnumber! OrthographicMode:xEnum.OrthographicMode OrthographicSize:nnumber ProjectionType:xEnum.ProjectionType VRTiltAndRollEnabled:xbool ViewStretch:nnumber ViewportSize:xVector2!", "InterpolationFinished", "GetPartsObscuringTarget:Array,Instances GetRenderCFrame: GetRoll: ScreenPointToRay:float,float,float? SetRoll:float ViewportPointToRay:float,float,float? WorldToScreenPoint:Vector3 WorldToViewportPoint:Vector3 ZoomToExtents:CoordinateFrame,Vector3", "", true, false, [=[

CFrame = 0 20 20 1 0 -0 -0 0.7071068 0.7071068 0 -0.7071068 0.7071068 ~ CFrame CoordinateFrame
CameraSubject = nil
CameraType = Fixed
DiagonalFieldOfView = 88.87651 | ? > FieldOfView MaxAxisFieldOfView ~ DiagonalFieldOfView FieldOfView MaxAxisFieldOfView
FieldOfView = 70 | ? 1..120 > DiagonalFieldOfView MaxAxisFieldOfView ~ FieldOfView DiagonalFieldOfView MaxAxisFieldOfView
FieldOfViewMode = Vertical
Focus = 0 0 -5 1 0 0 0 1 0 0 0 1
HeadLocked = true
HeadScale = 1 | float
MaxAxisFieldOfView = 70 | ? 1..4.801002502441406 > DiagonalFieldOfView FieldOfView ~ MaxAxisFieldOfView FieldOfView DiagonalFieldOfView
NearPlaneZ = -0.5 | float
OrthographicMode = Vertical ~
OrthographicSize = 35 | float 35..35 ~
ProjectionType = Perspective ~
VRTiltAndRollEnabled = false > CFrame ~ CFrame CoordinateFrame VRTiltAndRollEnabled
ViewStretch = 1 | float 1..1 ~
ViewportSize = 1 1
]=], "" },
		CanvasGroup = { "GuiObject", " GroupColor3:xColor3 GroupTransparency:nnumber", "", "", "", true, false, [=[

ClipsDescendants = true
GroupColor3 = 1 1 1 | 0..1
GroupTransparency = 0 | float 0..1
]=], "" },
		CollectionService = { "Instance", " ", "TagAdded TagRemoved", "AddTag:Object,string CreateCollection:string,Object? GetAllTags: GetCollections:Object GetInstanceAddedSignal:string GetInstanceRemovedSignal:string GetTagged:string GetTags:Object HasTag:Object,string RemoveTag:Object,string", "", false, true, [=[

]=], "" },
		DataModel = { "ServiceProvider", " CreatorId:iint! CreatorType:xEnum.CreatorType! GameId:iint! Genre:xEnum.Genre! JobId:xstring! MatchmakingType:xEnum.MatchmakingType! PlaceId:iint! PlaceVersion:iint! PrivateServerId:xstring! PrivateServerOwnerId:iint! RunService:oRunService! ServerRegion:xstring! Workspace:oWorkspace!", "ClientMemoryPressureChanged GraphicsQualityChangeRequest Loaded ServerLifecycleChanged ServerLowMemoryWarning ServerRestartScheduled", "BindToClose:Function IsLoaded:", "", false, false, [=[

]=], "Load workspace" },
		DataStore = { "GlobalDataStore", " ", "", "GetVersionAsync:string,string GetVersionAtTimeAsync:string,int64 ListKeysAsync:string?,int?,string?,bool? ListVersionsAsync:string,Enum.SortDirection?,int64?,int64?,int?", "", false, false, [=[

]=], "" },
		DataStoreKeyInfo = { "Instance", " CreatedTime:iint! UpdatedTime:iint! Version:xstring!", "", "GetMetadata: GetUserIds:", "", false, false, [=[

]=], "" },
		DataStorePages = { "Pages", " ", "", "", "", false, false, [=[

]=], "" },
		DataStoreService = { "Instance", " ", "", "GetDataStore:string,string?,Object? GetGlobalDataStore: GetOrderedDataStore:string,string? GetRequestBudgetForRequestType:Enum.DataStoreRequestType ListDataStoresAsync:string?,int?,string? SetRateLimitForRequestType:Enum.DataStoreRequestType,int,int", "", false, true, [=[

]=], "" },
		Folder = { "Instance", " ExplorerIconContent:xContent IconTint:xColor3", "", "", "", true, false, [=[

ExplorerIconContent = None
IconTint = 0 0 0 | ?
]=], "" },
		FormFactorPart = { "BasePart", " ", "", "", "", false, false, [=[

]=], "" },
		Frame = { "GuiObject", " Style:xEnum.FrameStyle", "", "", "", true, false, [=[

Style = Custom
]=], "" },
		GlobalDataStore = { "Instance", " ", "", "BatchGetAsync:Array,Dictionary? GetAsync:string,Object? IncrementAsync:string,int?,Array?,Object? RemoveAsync:string SetAsync:string,Variant,Array?,Object? UpdateAsync:string,Function", "", false, false, [=[

]=], "" },
		GuiBase = { "Instance", " ", "", "", "", false, false, [=[

]=], "" },
		GuiBase2d = { "GuiBase", " AbsolutePosition:xVector2! AbsoluteRotation:nnumber! AbsoluteSize:xVector2! AutoLocalize:xbool RootLocalizationTable:oLocalizationTable SelectionBehaviorDown:xEnum.SelectionBehavior SelectionBehaviorLeft:xEnum.SelectionBehavior SelectionBehaviorRight:xEnum.SelectionBehavior SelectionBehaviorUp:xEnum.SelectionBehavior SelectionGroup:xbool", "SelectionChanged", "", "", false, false, [=[

AbsolutePosition = 0 0
AbsoluteRotation = 0 | float
AbsoluteSize = 0 0
AutoLocalize = true
RootLocalizationTable = nil
SelectionBehaviorDown = Escape
SelectionBehaviorLeft = Escape
SelectionBehaviorRight = Escape
SelectionBehaviorUp = Escape
SelectionGroup = false
]=], "" },
		GuiButton = { "GuiObject", " AutoButtonColor:xbool HoverHapticEffect:oHapticEffect Modal:xbool PressHapticEffect:oHapticEffect Selected:xbool Style:xEnum.ButtonStyle", "Activated MouseButton1Click MouseButton1Down MouseButton1Up MouseButton2Click MouseButton2Down MouseButton2Up SecondaryActivated", "", "", false, false, [=[

AutoButtonColor = true
HoverHapticEffect = nil
Modal = false
PressHapticEffect = nil
Selected = false
Style = Custom
]=], "" },
		GuiLabel = { "GuiObject", " ", "", "", "", false, false, [=[

]=], "" },
		GuiObject = { "GuiBase2d", " Active:xbool AnchorPoint:xVector2 AutomaticSize:xEnum.AutomaticSize BackgroundColor3:xColor3 BackgroundTransparency:nnumber BorderColor3:xColor3 BorderMode:xEnum.BorderMode BorderSizePixel:iint ClipsDescendants:xbool GuiState:xEnum.GuiState! InputSink:xEnum.InputSink Interactable:xbool LayoutOrder:iint NextSelectionDown:oGuiObject NextSelectionLeft:oGuiObject NextSelectionRight:oGuiObject NextSelectionUp:oGuiObject Position:xUDim2 Rotation:nnumber Selectable:xbool SelectionImageObject:oGuiObject SelectionOrder:iint Size:xUDim2 SizeConstraint:xEnum.SizeConstraint Visible:xbool ZIndex:iint", "InputBegan InputChanged InputEnded MouseEnter MouseLeave MouseMoved MouseWheelBackward MouseWheelForward SelectionGained SelectionLost TouchLongPress TouchPan TouchPinch TouchRotate TouchSwipe TouchTap", "", "", false, false, [=[

Active = false
AnchorPoint = 0 0 | 0..1
AutomaticSize = None
BackgroundColor3 = 0.6392157 0.63529414 0.64705884 ~ BackgroundColor BackgroundColor3
BackgroundTransparency = 0 | float
BorderColor3 = 0.105882354 0.16470589 0.20784314 ~ BorderColor BorderColor3
BorderMode = Outline
BorderSizePixel = 1 | int 0..100
ClipsDescendants = false
GuiState = Idle
InputSink = None
Interactable = true > GuiState ~ GuiState Interactable
LayoutOrder = 0 | int
NextSelectionDown = nil
NextSelectionLeft = nil
NextSelectionRight = nil
NextSelectionUp = nil
Position = 0 0 0 0 > AbsolutePosition
Rotation = 0 | float > AbsoluteRotation
Selectable = false
SelectionImageObject = nil
SelectionOrder = 0 | int
Size = 0 0 0 0 > AbsoluteSize
SizeConstraint = RelativeXY
Visible = true
ZIndex = 1 | int
]=], "" },
		GuiService = { "Instance", " AutoSelectGuiEnabled:xbool CoreGuiNavigationEnabled:xbool GuiNavigationEnabled:xbool MenuIsOpen:xbool! PreferredTextSize:xEnum.PreferredTextSize! PreferredTransparency:nnumber! ReducedMotionEnabled:xbool! SelectedObject:oGuiObject TopbarInset:xRect! TouchControlsEnabled:xbool ViewportDisplaySize:xEnum.DisplaySize!", "MenuClosed MenuOpened", "CloseInspectMenu: DismissNotification:string GetEmotesMenuOpen: GetGameplayPausedNotificationEnabled: GetGuiInset: GetInsetArea:Enum.ScreenInsets GetInspectMenuEnabled: InspectPlayerFromHumanoidDescription:Object,string InspectPlayerFromUserId:User IsTenFootInterface: Select:Object SendNotification:Dictionary SetEmotesMenuOpen:bool SetGameplayPausedNotificationEnabled:bool SetInspectMenuEnabled:bool", "", false, true, [=[

PreferredTransparency = 1 | float
AutoSelectGuiEnabled = true
CoreGuiNavigationEnabled = true
GuiNavigationEnabled = true
MenuIsOpen = false
PreferredTextSize = Medium
ReducedMotionEnabled = false
TopbarInset = 0 0 0 0
TouchControlsEnabled = true
ViewportDisplaySize = Small
]=], "" },
		HttpService = { "Instance", " HttpEnabled:xbool!", "", "CreateWebStreamClient:Enum.WebStreamClientType,Dictionary GenerateGUID:bool? GetAsync:Variant,bool?,Variant GetSecret:string JSONDecode:string JSONEncode:Variant PostAsync:Variant,string,Enum.HttpContentType?,bool?,Variant RequestAsync:Dictionary UrlEncode:string", "", false, true, [=[

HttpEnabled = false
]=], "" },
		Humanoid = { "Instance", " AutoJumpEnabled:xbool AutoRotate:xbool AutomaticScalingEnabled:xbool BreakJointsOnDeath:xbool CameraOffset:xVector3 DisplayDistanceType:xEnum.HumanoidDisplayDistanceType DisplayName:xstring EvaluateStateMachine:xbool FloorMaterial:xEnum.Material! Health:nnumber HealthDisplayDistance:nnumber HealthDisplayType:xEnum.HumanoidHealthDisplayType HipHeight:nnumber Jump:xbool JumpHeight:nnumber JumpPower:nnumber MaxHealth:nnumber MaxSlopeAngle:nnumber MoveDirection:xVector3! NameDisplayDistance:nnumber NameOcclusion:xEnum.NameOcclusion PlatformStand:xbool RequiresNeck:xbool RigType:xEnum.HumanoidRigType RootPart:oBasePart! SeatPart:oBasePart! Sit:xbool TargetPoint:xVector3 UseJumpPower:xbool UsesAvatarCollider:xbool! WalkSpeed:nnumber WalkToPart:oBasePart WalkToPoint:xVector3", "ApplyDescriptionFinished Climbing Died FallingDown FreeFalling GettingUp HealthChanged Jumping MoveToFinished PlatformStanding Ragdoll Running Seated StateChanged StateEnabledChanged Strafing Swimming Touched", "AddAccessory:Object ApplyAvatarRulesAsync:Variant ApplyDescriptionAsync:Object,Enum.AssetTypeVerification? ApplyDescriptionResetAsync:Object,Enum.AssetTypeVerification? BuildRigFromAttachments: ChangeState:Enum.HumanoidStateType? EquipTool:Object GetAccessories: GetAppliedDescription: GetBodyPartR15:Object GetCanCollideOnDeath:Object,bool GetLimb:Object GetMoveVelocity: GetRelativeVelocityAtFloor: GetState: GetStateEnabled:Enum.HumanoidStateType Move:Vector3,bool? MoveTo:Vector3,Object? PlayEmoteAsync:string RemoveAccessories: ReplaceBodyPartR15:Enum.BodyPartR15,Object SetStateEnabled:Enum.HumanoidStateType,bool TakeDamage:float UnequipTools:", "", true, false, [=[

AutoJumpEnabled = true
AutoRotate = true
AutomaticScalingEnabled = true
BreakJointsOnDeath = true
CameraOffset = 0 0 0 ~
DisplayDistanceType = Viewer
DisplayName = ""
EvaluateStateMachine = true
FloorMaterial = Air
Health = 100 | ? 0..100 by MaxHealth
HealthDisplayDistance = 100 | float 0..
HealthDisplayType = DisplayWhenDamaged
HipHeight = 0 | float -2048..2048
Jump = false
JumpHeight = 7.2 | float 0..
JumpPower = 50 | float 0..1000
MaxHealth = 100 | float 0..
MaxSlopeAngle = 89 | float 0..89.9000015258789
MoveDirection = 0 0 0
NameDisplayDistance = 100 | float 0..
NameOcclusion = OccludeAll
PlatformStand = false
RequiresNeck = true
RigType = R6
RootPart = nil
SeatPart = nil
Sit = false
TargetPoint = 0 0 0 ~
UseJumpPower = true
UsesAvatarCollider = false
WalkSpeed = 16 | float 0..
WalkToPart = nil
WalkToPoint = 0 0 0
]=], "LoadAnimation" },
		ImageButton = { "GuiButton", " HoverImage:xany HoverImageContent:xContent Image:xany ImageColor3:xColor3 ImageContent:xContent ImageRectOffset:xVector2 ImageRectSize:xVector2 ImageTransparency:nnumber IsLoaded:xbool! PressedImage:xany PressedImageContent:xContent ResampleMode:xEnum.ResamplerMode ScaleType:xEnum.ScaleType SliceCenter:xRect SliceScale:nnumber TileSize:xUDim2", "", "", "", true, false, [=[

Active = true
HoverImage = "" > HoverImageContent ~ HoverImageContent HoverImage
HoverImageContent = None > HoverImage ~ HoverImageContent HoverImage
Image = "" > ImageContent ~ ImageContent Image
ImageColor3 = 1 1 1
ImageContent = None > Image ~ ImageContent Image
ImageRectOffset = 0 0
ImageRectSize = 0 0
ImageTransparency = 0 | float 0..1
InputSink = Activate
IsLoaded = false
PressedImage = "" > PressedImageContent ~ PressedImageContent PressedImage
PressedImageContent = None > PressedImage ~ PressedImageContent PressedImage
ResampleMode = Default
ScaleType = Stretch
Selectable = true
SliceCenter = 0 0 0 0
SliceScale = 1 | float
TileSize = 1 0 1 0
]=], "" },
		ImageLabel = { "GuiLabel", " Image:xany ImageColor3:xColor3 ImageContent:xContent ImageRectOffset:xVector2 ImageRectSize:xVector2 ImageTransparency:nnumber IsLoaded:xbool! ResampleMode:xEnum.ResamplerMode ScaleType:xEnum.ScaleType SliceCenter:xRect SliceScale:nnumber TileSize:xUDim2", "", "", "", true, false, [=[

Image = "" > ImageContent ~ ImageContent Image
ImageColor3 = 1 1 1
ImageContent = None > Image ~ ImageContent Image
ImageRectOffset = 0 0
ImageRectSize = 0 0
ImageTransparency = 0 | float 0..1
IsLoaded = false
ResampleMode = Default
ScaleType = Stretch
SliceCenter = 0 0 0 0
SliceScale = 1 | float
TileSize = 1 0 1 0
]=], "" },
		InputAction = { "Instance", " DisplayName:xstring Enabled:xbool PreferredBinding:oInputBinding! Type:xEnum.InputActionType", "Pressed Released StateChanged", "GetState:", "", true, false, [=[

DisplayName = ""
Enabled = true
PreferredBinding = nil
Type = Bool
]=], "" },
		InputActionLabel = { "GuiObject", " FontFace:xFont ImageColor3:xColor3 ImageTransparency:nnumber InputAction:oInputAction ResolvedImageContent:xContent! ResolvedText:xstring! TextColor3:xColor3 TextSize:nnumber TextTransparency:nnumber TextWrapped:xbool TextXAlignment:xEnum.TextXAlignment TextYAlignment:xEnum.TextYAlignment", "", "", "", true, false, [=[

FontFace = Regular Normal rbxasset://fonts/families/LegacyArial.json
ImageColor3 = 1 1 1
ImageTransparency = 0 | float 0..1
InputAction = nil
ResolvedImageContent = None
ResolvedText = ""
TextColor3 = 0.10588236 0.16470589 0.20784315
TextSize = 8 | float 1..200
TextTransparency = 0 | float 0..1
TextWrapped = false
TextXAlignment = Center
TextYAlignment = Center
]=], "" },
		InputBinding = { "Instance", " Backward:xEnum.KeyCode ClampMagnitudeToOne:xbool Deadzone:xNumberRange DisplayImage:xContent DisplayName:xstring Down:xEnum.KeyCode Forward:xEnum.KeyCode KeyCode:xEnum.KeyCode Left:xEnum.KeyCode PointerIndex:iint PressedThreshold:nnumber PrimaryModifier:xEnum.KeyCode ReleasedThreshold:nnumber ResponseCurve:nnumber Right:xEnum.KeyCode Scale:nnumber SecondaryModifier:xEnum.KeyCode Type:xEnum.InputBindingType UIButton:oGuiButton UIModifier:oGuiButton Up:xEnum.KeyCode Vector2Scale:xVector2 Vector3Scale:xVector3", "", "Fire:Variant Recalibrate:", "", true, false, [=[

Backward = None
ClampMagnitudeToOne = true
Deadzone = 0.1 1 | 0..1
DisplayImage = None
DisplayName = ""
Down = None
Forward = None
KeyCode = None
Left = None
PointerIndex = 0 | int 0..10
PressedThreshold = 0.5 | float 0..1
PrimaryModifier = None
ReleasedThreshold = 0.2 | ? 0..0.5 by PressedThreshold
ResponseCurve = 1 | float 1..10 ~
Right = None
Scale = 1 | float
SecondaryModifier = None
Type = Automatic
UIButton = nil
UIModifier = nil
Up = None
Vector2Scale = 1 1
Vector3Scale = 1 1 1
]=], "" },
		InputContext = { "Instance", " Enabled:xbool Priority:iint Sink:xbool", "", "", "", true, false, [=[

Enabled = true
Priority = 1000 | int
Sink = false
]=], "" },
		Instance = { "Object", " Archivable:xbool Capabilities:xSecurityCapabilities Name:xstring Parent:oInstance Sandboxed:xbool", "AncestryChanged AttributeChanged ChildAdded ChildRemoved DescendantAdded DescendantRemoving Destroying StyledPropertiesChanged", "AddTag:string ClearAllChildren: Clone: Destroy: FindFirstAncestor:string FindFirstAncestorOfClass:string FindFirstAncestorWhichIsA:string FindFirstChild:string,bool? FindFirstChildOfClass:string FindFirstChildWhichIsA:string,bool? FindFirstDescendant:string GetActor: GetAttribute:string GetAttributeChangedSignal:string GetAttributes: GetChildren: GetDescendants: GetFullName: GetStyled:string,string? GetStyledPropertyChangedSignal:string GetTags: HasTag:string IsAncestorOf:Object IsDescendantOf:Object IsPropertyModified:string QueryDescendants:string RemoveTag:string ResetPropertyToDefault:string SetAttribute:string,Variant WaitForChild:string,Variant?", "", false, false, [=[

]=], "Remove clone remove" },
		LayerCollector = { "GuiBase2d", " Enabled:xbool ResetOnSpawn:xbool ZIndexBehavior:xEnum.ZIndexBehavior", "", "GetGuiObjectsAtPosition:int,int", "", false, false, [=[

Enabled = true
InputSinkEnabled = Default
ResetOnSpawn = true
ZIndexBehavior = Global
]=], "" },
		Light = { "Instance", " Brightness:nnumber Color:xColor3 Enabled:xbool Shadows:xbool", "", "", "", false, false, [=[

Brightness = 1 | float 0..
Color = 1 1 1
Enabled = true
Shadows = false
]=], "" },
		Lighting = { "Instance", " Ambient:xColor3 AmbientOcclusionIntensity:nnumber Brightness:nnumber ClockTime:nnumber ColorShift_Bottom:xColor3 ColorShift_Top:xColor3 EnvironmentDiffuseScale:nnumber EnvironmentSpecularScale:nnumber ExposureCompensation:nnumber FogColor:xColor3 FogEnd:nnumber FogStart:nnumber GeographicLatitude:nnumber GlobalShadows:xbool LightAttenuationMode:xEnum.LightAttenuationMode! LightingStyle:xEnum.LightingStyle! OutdoorAmbient:xColor3 PrioritizeLightingQuality:xbool! ShadowSoftness:nnumber TimeOfDay:xstring", "LightingChanged", "GetMinutesAfterMidnight: GetMoonDirection: GetMoonPhase: GetSunDirection: SetMinutesAfterMidnight:double", "", false, true, [=[

AmbientOcclusionIntensity = 1 | float 0..1
Brightness = 4 | float
ClockTime = 14.5 | ? 0..0
EnvironmentDiffuseScale = 1 | float 0..1
EnvironmentSpecularScale = 1 | float 0..1
ExposureCompensation = 0 | float
FogEnd = 100000 | float
FogStart = 0 | float
GeographicLatitude = 0 | float
ShadowSoftness = 0.2 | float 0..1
Ambient = 0.27450982 0.27450982 0.27450982
ColorShift_Bottom = 0 0 0
ColorShift_Top = 0 0 0
FogColor = 0.7529412 0.7529412 0.7529412
GlobalShadows = true
LightAttenuationMode = Legacy
LightingStyle = Soft
OutdoorAmbient = 0.27450982 0.27450982 0.27450982
PrioritizeLightingQuality = true
TimeOfDay = "14:30:00"
]=], "" },
		LocalScript = { "Script", " ", "", "", "", true, false, [=[

RunContext = Legacy ~
]=], "" },
		LogService = { "Instance", " ", "MessageOut", "ClearOutput: Error:string,Dictionary? GetLogHistory: GetLogHistoryAsync:User GetLogger:string Info:string,Dictionary? Log:Enum.MessageType,string,Dictionary? Output:string,Dictionary? Warn:string,Dictionary?", "", false, true, [=[

]=], "" },
		LuaSourceContainer = { "Instance", " ", "", "", "", false, false, [=[

]=], "" },
		MessagingService = { "Instance", " ", "", "PublishAsync:string,Variant SubscribeAsync:string,Function", "", false, true, [=[

]=], "" },
		Model = { "PVInstance", " ExplorerIconContent:xContent ModelStreamingMode:xEnum.ModelStreamingMode PrimaryPart:oBasePart WorldPivot:xCFrame", "", "AddPersistentPlayer:Object? GetBoundingBox: GetExtentsSize: GetPersistentPlayers: GetScale: MoveTo:Vector3 RemovePersistentPlayer:Object? ScaleTo:float TranslateBy:Vector3", "", true, false, [=[

ExplorerIconContent = None
LevelOfDetail = Automatic
ModelStreamingMode = Default
PrimaryPart = nil
WorldPivot = 0 0 0 1 0 0 0 1 0 0 0 1
]=], "" },
		Object = { "", " ClassName:xstring!", "Changed", "GetPropertyChangedSignal:string IsA:string", "", false, false, [=[

]=], "" },
		OrderedDataStore = { "GlobalDataStore", " ", "", "GetSortedAsync:bool,int,Variant,Variant", "", false, false, [=[

]=], "" },
		PVInstance = { "Instance", " ", "", "GetPivot: PivotTo:CoordinateFrame", "", false, false, [=[

]=], "" },
		Pages = { "Instance", " IsFinished:xbool!", "", "AdvanceToNextPageAsync: GetCurrentPage:", "", false, false, [=[

]=], "" },
		Part = { "FormFactorPart", " Shape:xEnum.PartType", "", "", "", true, false, [=[

Shape = Block > AssemblyMass ExtentsSize Mass ~ AssemblyMass AssemblyCenterOfMass Shape AssemblyMass AssemblyCenterOfMass
TopSurface = Studs ~ TopSurface TopSurfaceInput
]=], "" },
		ParticleEmitter = { "Instance", " Acceleration:xVector3 AlphaErosion:xNumberSequence BaseWarpStrength:xNumberSequence Brightness:nnumber Color:xColorSequence DetailContent:xContent DetailEnabled:xbool DetailRotSpeed:xNumberRange DetailRotation:xNumberRange DetailScrollSpeedX:xNumberSequence DetailScrollSpeedY:xNumberSequence DetailSize:xNumberSequence DetailSquash:xNumberSequence DetailWarpStrength:xNumberSequence Drag:nnumber EmissionDirection:xEnum.NormalId Enabled:xbool FlipbookBlendFrames:xbool FlipbookFramerate:xNumberRange FlipbookIncompatible:xstring FlipbookLayout:xEnum.ParticleFlipbookLayout FlipbookMode:xEnum.ParticleFlipbookMode FlipbookSizeX:iint FlipbookSizeY:iint FlipbookStartRandom:xbool Lifetime:xNumberRange LightEmission:nnumber LightInfluence:nnumber LocalTransparencyModifier:nnumber LockedToPart:xbool Orientation:xEnum.ParticleOrientation Rate:nnumber RotSpeed:xNumberRange Rotation:xNumberRange Shape:xEnum.ParticleEmitterShape ShapeInOut:xEnum.ParticleEmitterShapeInOut ShapePartial:nnumber ShapeStyle:xEnum.ParticleEmitterShapeStyle Size:xNumberSequence Speed:xNumberRange SpreadAngle:xVector2 Squash:xNumberSequence Texture:xany TextureContent:xContent TimeScale:nnumber Transparency:xNumberSequence VelocityInheritance:nnumber WarpContent:xContent WarpEnabled:xbool WarpRotSpeed:xNumberRange WarpRotation:xNumberRange WarpScrollSpeedX:xNumberSequence WarpScrollSpeedY:xNumberSequence WarpSize:xNumberSequence WarpSquash:xNumberSequence WindAffectsDrag:xbool ZOffset:nnumber", "", "Clear: Emit:int?", "", true, false, [=[

Acceleration = 0 0 0
AlphaErosion = 0 0 0, 1 0 0
BaseWarpStrength = 0 1 0, 1 1 0
Brightness = 1 | float 0..10000
Color = 0 1 1 1, 1 1 1 1
DetailContent = "rbxassetid://114817445425875"
DetailEnabled = false
DetailRotSpeed = 0 0
DetailRotation = 0 0
DetailScrollSpeedX = 0 0 0, 1 0 0
DetailScrollSpeedY = 0 0 0, 1 0 0
DetailSize = 0 1 0, 1 1 0
DetailSquash = 0 0 0, 1 0 0
DetailWarpStrength = 0 1 0, 1 1 0
Drag = 0 | float
EmissionDirection = Top
Enabled = true
FlipbookBlendFrames = true
FlipbookFramerate = 1 1
FlipbookIncompatible = "Particle texture must be 1024 by 1024 to use flipbooks." ~
FlipbookLayout = None
FlipbookMode = Loop
FlipbookSizeX = 1 | int 1..64
FlipbookSizeY = 1 | int 1..64
FlipbookStartRandom = false
Lifetime = 5 10
LightEmission = 0 | float
LightInfluence = 0 | float
LocalTransparencyModifier = 0 | float 0..1
LockedToPart = false
Orientation = FacingCamera
Rate = 20 | float
RotSpeed = 0 0
Rotation = 0 0
Shape = Box
ShapeInOut = Outward
ShapePartial = 1 | float
ShapeStyle = Volume
Size = 0 1 0, 1 1 0
Speed = 5 5
SpreadAngle = 0 0
Squash = 0 0 0, 1 0 0
Texture = "rbxasset://textures/particles/sparkles_main.dds" > TextureContent ~ TextureContent Texture
TextureContent = "rbxasset://textures/particles/sparkles_main.dds" > Texture ~ TextureContent Texture
TimeScale = 1 | float 0..1
Transparency = 0 0 0, 1 0 0
VelocityInheritance = 0 | float
WarpContent = "rbxassetid://136564188360271"
WarpEnabled = false
WarpRotSpeed = 0 0
WarpRotation = 0 0
WarpScrollSpeedX = 0 0 0, 1 0 0
WarpScrollSpeedY = 0 0 0, 1 0 0
WarpSize = 0 1 0, 1 1 0
WarpSquash = 0 0 0, 1 0 0
WindAffectsDrag = false
ZOffset = 0 | float
]=], "" },
		Player = { "Instance", " AccountAge:iint! AgeChecked:xEnum.AgeCheckStatus! AutoJumpEnabled:xbool CameraMaxZoomDistance:nnumber CameraMinZoomDistance:nnumber CameraMode:xEnum.CameraMode CanLoadCharacterAppearance:xbool Character:oModel CharacterAppearanceId:iint DevCameraOcclusionMode:xEnum.DevCameraOcclusionMode DevComputerCameraMode:xEnum.DevComputerCameraMovementMode DevComputerMovementMode:xEnum.DevComputerMovementMode DevEnableMouseLock:xbool DevTouchCameraMode:xEnum.DevTouchCameraMovementMode DevTouchMovementMode:xEnum.DevTouchMovementMode DeviceTrustLevel:xEnum.PlayerDeviceTrustLevel! DisplayName:xstring FollowUserId:iint! FrustumStreaming:xEnum.FrustumStreamingMode GameplayPaused:xbool! HasRobloxSubscription:xbool! HasVerifiedBadge:xbool HealthDisplayDistance:nnumber LocaleId:xstring! MembershipType:xEnum.MembershipType! NameDisplayDistance:nnumber Neutral:xbool PartyId:xstring! Presence:xEnum.PlayerPresence! ReplicationFocus:oInstance RespawnLocation:oSpawnLocation Team:oTeam TeamColor:xBrickColor User:xUser! UserId:iint", "CharacterAdded CharacterAppearanceLoaded CharacterRemoving Chatted EmotesLoaded Idled OnTeleport", "AddReplicationFocus:Object ClearCachedAvatarAppearance: ClearCharacterAppearance: DistanceFromCharacter:Vector3 GetCameraState: GetFriendsInServerAsync: GetFriendsInUniverseAsync: GetFriendsOnlineAsync:int? GetFriendsWhoPlayedAsync: GetJoinData: GetMouse: GetNetworkPing: HasAppearanceLoaded: IsFriendsWithAsync:User IsInGroupAsync:int64 IsVerified:Enum.VerifiedLevel? Kick:string? LoadCharacterAsync: LoadCharacterWithAvatarRulesAsync:Variant LoadCharacterWithHumanoidDescriptionAsync:Object,Enum.AssetTypeVerification? Move:Vector3,bool? PromptAgeCheck: RemoveReplicationFocus:Object RequestStreamAroundAsync:Vector3,double?", "", true, false, [=[

]=], "" },
		PlayerGui = { "BasePlayerGui", " CurrentScreenOrientation:xEnum.ScreenOrientation! ScreenOrientation:xEnum.ScreenOrientation SelectionImageObject:oGuiObject", "", "", "", false, false, [=[

]=], "" },
		PlayerScripts = { "Instance", " ", "", "ClearComputerCameraMovementModes: ClearComputerMovementModes: ClearTouchCameraMovementModes: ClearTouchMovementModes: RegisterComputerCameraMovementMode:Enum.ComputerCameraMovementMode RegisterComputerMovementMode:Enum.ComputerMovementMode RegisterTouchCameraMovementMode:Enum.TouchCameraMovementMode RegisterTouchMovementMode:Enum.TouchMovementMode", "", false, false, [=[

]=], "" },
		Players = { "Instance", " BubbleChat:xbool! CharacterAutoLoads:xbool ClassicChat:xbool! LocalPlayer:oPlayer! MaxPlayers:iint! PreferredPlayers:iint! RespawnTime:nnumber", "PlayerAdded PlayerMembershipChanged PlayerRemoving UserSubscriptionStatusChanged", "BanAsync:Dictionary CreateHumanoidModelFromDescriptionAsync:Object,Enum.HumanoidRigType,Enum.AssetTypeVerification? CreateHumanoidModelFromUserIdAsync:User GetBanHistoryAsync:User GetCharacterAppearanceInfoAsync:User GetFriendsAsync:User GetHumanoidDescriptionFromOutfitIdAsync:int64 GetHumanoidDescriptionFromUserIdAsync:User GetNameFromUserIdAsync:User GetPlayerByUserId:User GetPlayerFromCharacter:Object GetPlayers: GetProfileConfigurationFromUserIdAsync:User GetUserIdFromNameAsync:string GetUserThumbnailAsync:User,Enum.ThumbnailType,Enum.ThumbnailSize UnbanAsync:Dictionary", "", false, true, [=[

MaxPlayers | int
PreferredPlayers | int
RespawnTime = 3 | float
BubbleChat = false
CharacterAutoLoads = true
ClassicChat = true
]=], "" },
		PointLight = { "Light", " Range:nnumber", "", "", "", true, false, [=[

Range = 8 | float 0..120
]=], "" },
		RemoteEvent = { "BaseRemoteEvent", " ", "OnClientEvent OnServerEvent", "FireAllClients:Tuple FireClient:Object,Tuple FireServer:Tuple", "", true, false, [=[

]=], "" },
		ReplicatedFirst = { "Instance", " ", "", "RemoveDefaultLoadingScreen:", "", false, true, [=[

]=], "" },
		ReplicatedStorage = { "Instance", " ", "", "", "", false, true, [=[

]=], "" },
		RunService = { "Instance", " ", "Heartbeat PostSimulation PreAnimation PreRender PreSimulation RenderStepped Rollback Stepped", "BindToAnimation:Function,Enum.StepFrequency?,int? BindToAnimationParallel:Function,Enum.StepFrequency?,int? BindToRenderStep:string,int,Function BindToSimulation:Function,Enum.StepFrequency?,int? BindToSimulationParallel:Function,Enum.StepFrequency?,int? GetPredictionStatus:Object IsClient: IsResimulating: IsRunMode: IsRunning: IsServer: IsStudio: SetPredictionMode:Object,Enum.PredictionMode UnbindFromRenderStep:string", "", false, true, [=[

]=], "Run Stop" },
		ScreenGui = { "LayerCollector", " ClipToDeviceSafeArea:xbool DisplayOrder:iint IgnoreGuiInset:xbool SafeAreaCompatibility:xEnum.SafeAreaCompatibility ScreenInsets:xEnum.ScreenInsets", "", "", "", true, false, [=[

AbsoluteSize = 800 600
ClipToDeviceSafeArea = true
DisplayOrder = 0 | int
IgnoreGuiInset = false > ScreenInsets ~ IgnoreGuiInset ScreenInsets
SafeAreaCompatibility = FullscreenExtension
ScreenInsets = CoreUISafeInsets > IgnoreGuiInset ~ IgnoreGuiInset ScreenInsets
]=], "" },
		ScreenshotHud = { "Instance", " CameraButtonIcon:xany CameraButtonIconContent:xContent CameraButtonPosition:xUDim2 CloseButtonPosition:xUDim2 CloseWhenScreenshotTaken:xbool HideCoreGuiForCaptures:xbool HidePlayerGuiForCaptures:xbool Visible:xbool", "", "", "", false, false, [=[

]=], "" },
		Script = { "BaseScript", " ", "", "", "", true, false, [=[

RunContext = Legacy ~ Source RunContext
Source = ""
]=], "Source" },
		ScriptContext = { "Instance", " ", "Error", "", "", false, true, [=[

]=], "" },
		ScrollingFrame = { "GuiObject", " AbsoluteCanvasSize:xVector2! AbsoluteWindowSize:xVector2! AutomaticCanvasSize:xEnum.AutomaticSize BottomImage:xany BottomImageContent:xContent CanvasPosition:xVector2 CanvasSize:xUDim2 ElasticBehavior:xEnum.ElasticBehavior HorizontalScrollBarInset:xEnum.ScrollBarInset MidImage:xany MidImageContent:xContent ScrollBarImageColor3:xColor3 ScrollBarImageTransparency:nnumber ScrollBarThickness:iint ScrollingDirection:xEnum.ScrollingDirection ScrollingEnabled:xbool TopImage:xany TopImageContent:xContent VerticalScrollBarInset:xEnum.ScrollBarInset VerticalScrollBarPosition:xEnum.VerticalScrollBarPosition", "", "GetScrollVelocity: ResetScrollVelocity:", "", true, false, [=[

AbsoluteCanvasSize = 0 0
AbsoluteWindowSize = 0 0
AutomaticCanvasSize = None
BorderSizePixel = 1 | int 0..100 > AbsoluteWindowSize
BottomImage = "rbxasset://textures/ui/Scroll/scroll-bottom.png" > BottomImageContent ~ BottomImageContent BottomImage
BottomImageContent = "rbxasset://textures/ui/Scroll/scroll-bottom.png" > BottomImage ~ BottomImageContent BottomImage
CanvasPosition = 0 0 | ? ~
CanvasSize = 0 0 2 0 > AbsoluteCanvasSize AbsoluteWindowSize
ClipsDescendants = true
ElasticBehavior = WhenScrollable
HorizontalScrollBarInset = None
MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png" > MidImageContent ~ MidImageContent MidImage
MidImageContent = "rbxasset://textures/ui/Scroll/scroll-middle.png" > MidImage ~ MidImageContent MidImage
ScrollBarImageColor3 = 1 1 1
ScrollBarImageTransparency = 0 | float 0..1
ScrollBarThickness = 12 | int 0.. > AbsoluteWindowSize
ScrollingDirection = XY
ScrollingEnabled = true
Selectable = true
SelectionGroup = true ~
Size = 0 0 0 0 > AbsoluteCanvasSize AbsoluteSize AbsoluteWindowSize
TopImage = "rbxasset://textures/ui/Scroll/scroll-top.png" > TopImageContent ~ TopImageContent TopImage
TopImageContent = "rbxasset://textures/ui/Scroll/scroll-top.png" > TopImage ~ TopImageContent TopImage
VerticalScrollBarInset = None
VerticalScrollBarPosition = Right
]=], "" },
		ServerScriptService = { "Instance", " ", "", "", "", false, true, [=[

]=], "" },
		ServerStorage = { "Instance", " ", "", "", "", false, true, [=[

]=], "" },
		ServiceProvider = { "Instance", " ", "Close ServiceAdded ServiceRemoving", "FindService:string GetService:string", "", false, false, [=[

]=], "service" },
		Sound = { "Instance", " AcousticSimulationEnabled:xbool AudioContent:xContent IsLoaded:xbool! IsPaused:xbool! IsPlaying:xbool! LoopRegion:xNumberRange Looped:xbool PlayOnRemove:xbool PlaybackLoudness:nnumber! PlaybackRegion:xNumberRange PlaybackRegionsEnabled:xbool PlaybackSpeed:nnumber Playing:xbool RollOffMaxDistance:nnumber RollOffMinDistance:nnumber RollOffMode:xEnum.RollOffMode SoundGroup:oSoundGroup SoundId:xany TimeLength:nnumber! TimePosition:nnumber Volume:nnumber", "DidLoop Ended Loaded Paused Played Resumed Stopped", "Pause: Play: Resume: Stop:", "", true, false, [=[

AcousticSimulationEnabled = true
AudioContent = None > SoundId ~ SoundId AudioContent
IsLoaded = false
IsPaused = true
IsPlaying = false
LoopRegion = 0 60000
Looped = false
PlayOnRemove = false
PlaybackLoudness = 0 | float
PlaybackRegion = 0 60000
PlaybackRegionsEnabled = false ~ PlaybackRegionsEnabled LoopRegion- PlaybackRegion-
PlaybackSpeed = 1 | float 0..20 ~ PlaybackSpeed Pitch
Playing = false > IsPaused IsPlaying
RollOffMaxDistance = 10000 | float 0..3.4028234663852886e38 ~ RollOffMaxDistance MaxDistance
RollOffMinDistance = 10 | float 0..3.4028234663852886e38 ~ RollOffMinDistance MinDistance
RollOffMode = Inverse
SoundGroup = nil
SoundId = "" > AudioContent ~ SoundId AudioContent
TimeLength = 0 | float
TimePosition = 0 | double
Volume = 0.5 | float 0..10
]=], "play stop" },
		SoundService = { "Instance", " AcousticSimulationEnabled:xbool AmbientReverb:xEnum.ReverbType CharacterSoundsUseNewApi:xEnum.RolloutState! DiffractionEnabled:xbool DistanceFactor:nnumber DopplerScale:nnumber ListenerCFrame:xCFrame ListenerObject:oInstance ListenerType:xEnum.ListenerType OcclusionEnabled:xbool RespectFilteringEnabled:xbool ReverbEnabled:xbool RolloffScale:nnumber", "", "GetListener: GetMixerTime: PlayLocalSound:Object SetListener:Enum.ListenerType,Tuple", "", false, true, [=[

DistanceFactor = 3.33 | float 0..
DopplerScale = 1 | float 0.0010000000474974513..
RolloffScale = 1 | float 0.0010000000474974513..
AcousticSimulationEnabled = false
AmbientReverb = NoReverb
CharacterSoundsUseNewApi = Default
DiffractionEnabled = true
ListenerCFrame = 0 0 0 1 0 0 0 1 0 0 0 1
ListenerType = Camera
OcclusionEnabled = true
RespectFilteringEnabled = true
ReverbEnabled = true
]=], "" },
		StarterCharacterScripts = { "StarterPlayerScripts", " ", "", "", "", false, false, [=[

]=], "" },
		StarterGear = { "Instance", " Loaded:xbool!", "", "", "", true, false, [=[

Loaded = false
]=], "" },
		StarterGui = { "BasePlayerGui", " ScreenOrientation:xEnum.ScreenOrientation ShowDevelopmentGui:xbool", "", "GetCore:string GetCoreGuiEnabled:Enum.CoreGuiType SetCore:string,Variant SetCoreGuiEnabled:Enum.CoreGuiType,bool", "", false, true, [=[

ScreenOrientation = Sensor
ShowDevelopmentGui = true
]=], "" },
		StarterPack = { "Instance", " ", "", "", "", false, true, [=[

]=], "" },
		StarterPlayer = { "Instance", " AllowCustomAnimations:xbool! AutoJumpEnabled:xbool CameraMaxZoomDistance:nnumber CameraMinZoomDistance:nnumber CameraMode:xEnum.CameraMode CharacterBreakJointsOnDeath:xbool CharacterJumpHeight:nnumber CharacterJumpPower:nnumber CharacterMaxSlopeAngle:nnumber CharacterUseJumpPower:xbool CharacterWalkSpeed:nnumber ClassicDeath:xbool DevCameraOcclusionMode:xEnum.DevCameraOcclusionMode DevComputerCameraMovementMode:xEnum.DevComputerCameraMovementMode DevComputerMovementMode:xEnum.DevComputerMovementMode DevTouchCameraMovementMode:xEnum.DevTouchCameraMovementMode DevTouchMovementMode:xEnum.DevTouchMovementMode EnableMouseLockOption:xbool HealthDisplayDistance:nnumber LoadCharacterAppearance:xbool LuaCharacterController:xEnum.CharacterControlMode NameDisplayDistance:nnumber PlaceAvatarRules:oInstance UserEmotesEnabled:xbool", "", "", "", false, true, [=[

CameraMaxZoomDistance = 128 | float 0.5..100000
CameraMinZoomDistance = 0.5 | float 0.5..128
CharacterJumpHeight = 7.2 | float
CharacterJumpPower = 50 | float
CharacterMaxSlopeAngle = 89 | float
CharacterWalkSpeed = 16 | float
HealthDisplayDistance = 100 | float 0..
NameDisplayDistance = 100 | float 0..
AllowCustomAnimations = true
AutoJumpEnabled = true
CameraMode = Classic
CharacterBreakJointsOnDeath = false
CharacterUseJumpPower = false
ClassicDeath = true
DevCameraOcclusionMode = Zoom
DevComputerCameraMovementMode = UserChoice
DevComputerMovementMode = UserChoice
DevTouchCameraMovementMode = UserChoice
DevTouchMovementMode = UserChoice
EnableMouseLockOption = true
LoadCharacterAppearance = true
LuaCharacterController = Default
UserEmotesEnabled = true
]=], "" },
		StarterPlayerScripts = { "Instance", " ", "", "", "", false, false, [=[

]=], "" },
		Teams = { "Instance", " ", "", "GetTeams:", "", false, true, [=[

]=], "" },
		Terrain = { "BasePart", " Decoration:xbool! GrassLength:nnumber! MaxExtents:xRegion3int16! WaterColor:xColor3 WaterReflectance:nnumber WaterTransparency:nnumber WaterWaveSize:nnumber WaterWaveSpeed:nnumber", "", "CellCenterToWorld:int,int,int CellCornerToWorld:int,int,int Clear: ClearVoxelsAsync_beta:Region3,Array CopyRegion:Region3int16 CountCells: FillBall:Vector3,float,Enum.Material FillBlock:CoordinateFrame,Vector3,Enum.Material FillCylinder:CoordinateFrame,float,float,Enum.Material FillRegion:Region3,float,Enum.Material FillWedge:CoordinateFrame,Vector3,Enum.Material GetMaterialColor:Enum.Material GetMaterialSlot:int IterateVoxelsAsync_beta:Region3,int,Array ModifyVoxelsAsync_beta:Region3,int,Array PasteRegion:Object,Vector3int16,bool ReadVoxelChannels:Region3,float,Array ReadVoxels:Region3,float ReadVoxelsAsync_beta:Region3,int,Array ReplaceMaterial:Region3,float,Enum.Material,Enum.Material ResetMaterialSlot:int SetMaterialColor:Enum.Material,Color3 SetMaterialSlot:int,Enum.Material,string,Color3 WorldToCell:Vector3 WorldToCellPreferEmpty:Vector3 WorldToCellPreferSolid:Vector3 WriteVoxelChannels:Region3,Variant?,Variant? WriteVoxels:Region3,Variant?,Variant?,Variant? WriteVoxelsAsync_beta:Region3,int,Array", "", false, false, [=[

Anchored = true
AssemblyAngularVelocity = 0 0 0
AssemblyLinearVelocity = 0 0 0
AssemblyMass = inf | float
BackSurface = Smooth
BottomSurface = Inlet
BrickColor = Medium stone grey
CFrame = 0 0 0 1 0 0 0 1 0 0 0 1
Color = 0.6392157 0.63529414 0.64705884
CustomPhysicalProperties = nil
Decoration = true
ExtentsSize = 2044 252 2044
FrontSurface = Smooth
GrassLength = 0.7 | float 0.10000000149011612..1
LeftSurface = Smooth
Locked = true
Mass = 736987900 | float
Massless = false
Material = Plastic
MaterialVariant = ""
Orientation = 0 0 0
Position = 0 0 0
Reflectance = 0 | float 0..0
RightSurface = Smooth
Rotation = 0 0 0
Size = 2044 252 2044
TopSurface = Studs
Transparency = 0 | float 0..0
WaterColor = 0.04705883 0.32941177 0.36078432
WaterReflectance = 1 | float 0..1
WaterTransparency = 0.3 | float 0..1
WaterWaveSize = 0.15 | float 0..1
WaterWaveSpeed = 10 | float 0..100
]=], "" },
		TextBox = { "GuiObject", " ClearTextOnFocus:xbool ContentText:xstring! CursorPosition:iint Font:xEnum.Font FontFace:xFont LineHeight:nnumber MaxVisibleGraphemes:iint MultiLine:xbool OpenTypeFeatures:xstring OpenTypeFeaturesError:xstring! PlaceholderColor3:xColor3 PlaceholderText:xstring RichText:xbool SelectionStart:iint ShowNativeInput:xbool Text:xstring TextBounds:xVector2! TextColor3:xColor3 TextDirection:xEnum.TextDirection TextEditable:xbool TextFits:xbool! TextScaled:xbool TextSize:nnumber TextStrokeColor3:xColor3 TextStrokeTransparency:nnumber TextTransparency:nnumber TextTruncate:xEnum.TextTruncate TextWrapped:xbool TextXAlignment:xEnum.TextXAlignment TextYAlignment:xEnum.TextYAlignment", "FocusLost Focused ReturnPressedFromOnScreenKeyboard", "CaptureFocus: IsFocused: ReleaseFocus:bool?", "", true, false, [=[

Active = true
AutomaticSize = None > AbsoluteSize
ClearTextOnFocus = true
ContentText = "TextBox"
CursorPosition = 1 | int 1..8
Font = Legacy > FontFace TextBounds ~ FontFace Font
FontFace = Regular Normal rbxasset://fonts/families/LegacyArial.json > Font TextBounds ~ FontFace Font
InputSink = Activate
LineHeight = 1 | float 0..3
MaxVisibleGraphemes = -1 | int -1..
MultiLine = false
OpenTypeFeatures = ""
OpenTypeFeaturesError = ""
PlaceholderColor3 = 0.5 0.5 0.5
PlaceholderText = ""
RichText = false
Selectable = true
SelectionStart = -1 | int 1..8
ShowNativeInput = true
Size = 0 0 0 0 > AbsoluteSize TextFits
Text = "TextBox" > ContentText TextBounds ~ Text ContentText
TextBounds = 0 0
TextColor3 = 0.10588236 0.16470589 0.20784315 ~ TextColor TextColor3
TextDirection = Auto
TextEditable = true
TextFits = false
TextScaled = false > TextBounds TextWrapped ~ TextScaled TextWrapped
TextSize = 8 | int 1..100 > TextBounds ~ TextSize FontSize
TextStrokeColor3 = 0 0 0
TextStrokeTransparency = 1 | float
TextTransparency = 0 | float
TextTruncate = None > TextBounds
TextWrapped = false > TextBounds
TextXAlignment = Center
TextYAlignment = Center
]=], "" },
		TextButton = { "GuiButton", " ContentText:xstring! Font:xEnum.Font FontFace:xFont LineHeight:nnumber LocalizedText:xstring! MaxVisibleGraphemes:iint OpenTypeFeatures:xstring OpenTypeFeaturesError:xstring! RichText:xbool Text:xstring TextBounds:xVector2! TextColor3:xColor3 TextDirection:xEnum.TextDirection TextFits:xbool! TextScaled:xbool TextSize:nnumber TextStrokeColor3:xColor3 TextStrokeTransparency:nnumber TextTransparency:nnumber TextTruncate:xEnum.TextTruncate TextWrapped:xbool TextXAlignment:xEnum.TextXAlignment TextYAlignment:xEnum.TextYAlignment", "", "", "", true, false, [=[

Active = true
AutoLocalize = true > LocalizedText
AutomaticSize = None > AbsoluteSize
ContentText = "Button"
Font = Legacy > FontFace TextBounds ~ FontFace Font
FontFace = Regular Normal rbxasset://fonts/families/LegacyArial.json > Font TextBounds ~ FontFace Font
InputSink = Activate
LineHeight = 1 | float 0..3
LocalizedText = ""
MaxVisibleGraphemes = -1 | int -1..
OpenTypeFeatures = ""
OpenTypeFeaturesError = ""
RichText = false > LocalizedText
RootLocalizationTable = nil > LocalizedText
Selectable = true
Size = 0 0 0 0 > AbsoluteSize TextFits
Text = "Button" > ContentText LocalizedText TextBounds ~ Text ContentText
TextBounds = 0 0
TextColor3 = 0.10588236 0.16470589 0.20784315 ~ TextColor TextColor3
TextDirection = Auto
TextFits = false
TextScaled = false > TextBounds TextWrapped ~ TextScaled TextWrapped
TextSize = 8 | int 1..100 > TextBounds ~ TextSize FontSize
TextStrokeColor3 = 0 0 0
TextStrokeTransparency = 1 | float
TextTransparency = 0 | float
TextTruncate = None > TextBounds
TextWrapped = false > TextBounds
TextXAlignment = Center
TextYAlignment = Center
]=], "" },
		TextLabel = { "GuiLabel", " ContentText:xstring! Font:xEnum.Font FontFace:xFont LineHeight:nnumber LocalizedText:xstring! MaxVisibleGraphemes:iint OpenTypeFeatures:xstring OpenTypeFeaturesError:xstring! RichText:xbool Text:xstring TextBounds:xVector2! TextColor3:xColor3 TextDirection:xEnum.TextDirection TextFits:xbool! TextScaled:xbool TextSize:nnumber TextStrokeColor3:xColor3 TextStrokeTransparency:nnumber TextTransparency:nnumber TextTruncate:xEnum.TextTruncate TextWrapped:xbool TextXAlignment:xEnum.TextXAlignment TextYAlignment:xEnum.TextYAlignment", "", "", "", true, false, [=[

AutoLocalize = true > LocalizedText
AutomaticSize = None > AbsoluteSize
ContentText = "Label"
Font = Legacy > FontFace TextBounds ~ FontFace Font
FontFace = Regular Normal rbxasset://fonts/families/LegacyArial.json > Font TextBounds ~ FontFace Font
LineHeight = 1 | float 0..3
LocalizedText = ""
MaxVisibleGraphemes = -1 | int -1..
OpenTypeFeatures = ""
OpenTypeFeaturesError = ""
RichText = false > LocalizedText
RootLocalizationTable = nil > LocalizedText
Size = 0 0 0 0 > AbsoluteSize TextFits
Text = "Label" > ContentText LocalizedText TextBounds ~ Text ContentText
TextBounds = 0 0
TextColor3 = 0.10588236 0.16470589 0.20784315 ~ TextColor TextColor3
TextDirection = Auto
TextFits = false
TextScaled = false > TextBounds TextWrapped ~ TextScaled TextWrapped
TextSize = 8 | int 1..100 > TextBounds ~ TextSize FontSize
TextStrokeColor3 = 0 0 0
TextStrokeTransparency = 1 | float
TextTransparency = 0 | float
TextTruncate = None > TextBounds
TextWrapped = false > TextBounds
TextXAlignment = Center
TextYAlignment = Center
]=], "" },
		TouchTransmitter = { "Instance", " ", "", "", "", false, false, [=[

]=], "" },
		UIAspectRatioConstraint = { "UIConstraint", " AspectRatio:nnumber AspectType:xEnum.AspectType DominantAxis:xEnum.DominantAxis", "", "", "", true, false, [=[

AspectRatio = 1 | ?
AspectType = FitWithinMaxSize
DominantAxis = Width
]=], "" },
		UIBase = { "Instance", " ", "", "", "", false, false, [=[

]=], "" },
		UIComponent = { "UIBase", " ", "", "", "", false, false, [=[

]=], "" },
		UIConstraint = { "UIComponent", " ", "", "", "", false, false, [=[

]=], "" },
		UICorner = { "UIComponent", " BottomLeftRadius:xUDim BottomRightRadius:xUDim CornerRadius:xUDim TopLeftRadius:xUDim TopRightRadius:xUDim", "", "", "", true, false, [=[

BottomLeftRadius = 0 8
BottomRightRadius = 0 8
CornerRadius = 0 8 > BottomLeftRadius BottomRightRadius TopLeftRadius TopRightRadius ~ BottomLeftRadius BottomRightRadius TopRightRadius TopLeftRadius CornerRadius
TopLeftRadius = 0 8 > CornerRadius ~ TopLeftRadius CornerRadius
TopRightRadius = 0 8
]=], "" },
		UIFlexItem = { "UIComponent", " FlexMode:xEnum.UIFlexMode GrowRatio:nnumber ItemLineAlignment:xEnum.ItemLineAlignment ShrinkRatio:nnumber", "", "", "", true, false, [=[

FlexMode = None
GrowRatio = 0 | float
ItemLineAlignment = Automatic
ShrinkRatio = 0 | float
]=], "" },
		UIGradient = { "UIComponent", " Color:xColorSequence Enabled:xbool Offset:xVector2 Rotation:nnumber Scale:nnumber TileMode:xEnum.GradientTileMode Transparency:xNumberSequence Type:xEnum.GradientType", "", "", "", true, false, [=[

Color = 0 1 1 1, 1 1 1 1
Enabled = true
Offset = 0 0
Rotation = 0 | float
Scale = 1 | float
TileMode = Clamp
Transparency = 0 0 0, 1 0 0
Type = Linear
]=], "" },
		UIGridLayout = { "UIGridStyleLayout", " AbsoluteCellCount:xVector2! AbsoluteCellSize:xVector2! CellPadding:xUDim2 CellSize:xUDim2 FillDirectionMaxCells:iint StartCorner:xEnum.StartCorner", "", "", "", true, false, [=[

AbsoluteCellCount = 0 0
AbsoluteCellSize = 100 100
CellPadding = 0 5 0 5
CellSize = 0 100 0 100 > AbsoluteCellSize
FillDirectionMaxCells = 0 | ?
StartCorner = TopLeft
]=], "" },
		UIGridStyleLayout = { "UILayout", " AbsoluteContentSize:xVector2! FillDirection:xEnum.FillDirection HorizontalAlignment:xEnum.HorizontalAlignment SortOrder:xEnum.SortOrder VerticalAlignment:xEnum.VerticalAlignment", "", "", "", false, false, [=[

AbsoluteContentSize = 0 0
FillDirection = Horizontal
HorizontalAlignment = Left
SortOrder = Name
VerticalAlignment = Top
]=], "" },
		UILayout = { "UIComponent", " ", "", "", "", false, false, [=[

]=], "" },
		UIListLayout = { "UIGridStyleLayout", " HorizontalFlex:xEnum.UIFlexAlignment ItemLineAlignment:xEnum.ItemLineAlignment Padding:xUDim VerticalFlex:xEnum.UIFlexAlignment Wraps:xbool", "", "", "", true, false, [=[

FillDirection = Vertical
HorizontalFlex = None
ItemLineAlignment = Automatic
Padding = 0 0
VerticalFlex = None
Wraps = false
]=], "" },
		UIPadding = { "UIComponent", " PaddingBottom:xUDim PaddingLeft:xUDim PaddingRight:xUDim PaddingTop:xUDim", "", "", "", true, false, [=[

PaddingBottom = 0 0
PaddingLeft = 0 0
PaddingRight = 0 0
PaddingTop = 0 0
]=], "" },
		UIPageLayout = { "UIGridStyleLayout", " Animated:xbool Circular:xbool CurrentPage:oGuiObject! EasingDirection:xEnum.EasingDirection EasingStyle:xEnum.EasingStyle GamepadInputEnabled:xbool Padding:xUDim ScrollWheelInputEnabled:xbool TouchInputEnabled:xbool TweenTime:nnumber", "PageEnter PageLeave Stopped", "JumpTo:Object JumpToIndex:int Next: Previous:", "", true, false, [=[

Animated = true
Circular = false
CurrentPage = nil
EasingDirection = Out
EasingStyle = Back
GamepadInputEnabled = true
Padding = 0 0
ScrollWheelInputEnabled = true
TouchInputEnabled = true
TweenTime = 1 | float 0.009999999776482582..
]=], "" },
		UIScale = { "UIComponent", " Scale:nnumber", "", "", "", true, false, [=[

Scale = 1 | float 1.0000000116860974e-07..1000
]=], "" },
		UISizeConstraint = { "UIConstraint", " MaxSize:xVector2 MinSize:xVector2", "", "", "", true, false, [=[

MaxSize = inf inf
MinSize = 0 0
]=], "" },
		UIStroke = { "UIComponent", " ApplyStrokeMode:xEnum.ApplyStrokeMode BorderOffset:xUDim BorderStrokePosition:xEnum.BorderStrokePosition Color:xColor3 Enabled:xbool LineJoinMode:xEnum.LineJoinMode StrokeSizingMode:xEnum.StrokeSizingMode Thickness:nnumber Transparency:nnumber ZIndex:iint", "", "", "", true, false, [=[

ApplyStrokeMode = Contextual
BorderOffset = 0 0
BorderStrokePosition = Outer
Color = 0 0 0
Enabled = true
LineJoinMode = Round
StrokeSizingMode = FixedSize
Thickness = 1 | float
Transparency = 0 | float
ZIndex = 1 | int 0..
]=], "" },
		UITableLayout = { "UIGridStyleLayout", " FillEmptySpaceColumns:xbool FillEmptySpaceRows:xbool MajorAxis:xEnum.TableMajorAxis Padding:xUDim2", "", "", "", true, false, [=[

FillDirection = Vertical
FillEmptySpaceColumns = false
FillEmptySpaceRows = false
MajorAxis = RowMajor
Padding = 0 0 0 0
]=], "" },
		UITextSizeConstraint = { "UIConstraint", " MaxTextSize:iint MinTextSize:iint", "", "", "", true, false, [=[

MaxTextSize = 100 | int 1..100
MinTextSize = 1 | int 1..100
]=], "" },
		UnreliableRemoteEvent = { "BaseRemoteEvent", " ", "OnClientEvent OnServerEvent", "FireAllClients:Tuple FireClient:Object,Tuple FireServer:Tuple", "", true, false, [=[

]=], "" },
		UserInputService = { "Instance", " AccelerometerEnabled:xbool! GamepadEnabled:xbool! GyroscopeEnabled:xbool! KeyboardEnabled:xbool! MouseBehavior:xEnum.MouseBehavior MouseDeltaSensitivity:nnumber MouseEnabled:xbool! MouseIcon:xany MouseIconContent:xContent MouseIconEnabled:xbool OnScreenKeyboardPosition:xVector2! OnScreenKeyboardSize:xVector2! OnScreenKeyboardVisible:xbool! PreferredInput:xEnum.PreferredInput! TouchEnabled:xbool! VREnabled:xbool!", "DeviceAccelerationChanged DeviceGravityChanged DeviceRotationChanged GamepadConnected GamepadDisconnected InputBegan InputChanged InputEnded JumpRequest LastInputTypeChanged PointerAction TextBoxFocusReleased TextBoxFocused TouchDrag TouchEnded TouchLongPress TouchMoved TouchPan TouchPinch TouchRotate TouchStarted TouchSwipe TouchTap TouchTapInWorld WindowFocusReleased WindowFocused", "CreateVirtualInput:Object? GamepadSupports:Enum.UserInputType,Enum.KeyCode GetConnectedGamepads: GetDeviceAcceleration: GetDeviceGravity: GetDeviceRotation: GetFocusedTextBox: GetGamepadConnected:Enum.UserInputType GetGamepadState:Enum.UserInputType GetImageForKeyCode:Enum.KeyCode GetKeysPressed: GetLastInputType: GetMouseButtonsPressed: GetMouseDelta: GetMouseLocation: GetNavigationGamepads: GetStringForKeyCode:Enum.KeyCode,Enum.KeyCodeStringFormat? GetSupportedGamepadKeyCodes:Enum.UserInputType IsGamepadButtonDown:Enum.UserInputType,Enum.KeyCode IsKeyDown:Enum.KeyCode IsMouseButtonPressed:Enum.UserInputType IsNavigationGamepad:Enum.UserInputType RecenterUserHeadCFrame: SetNavigationGamepad:Enum.UserInputType,bool", "", false, true, [=[

MouseDeltaSensitivity = 1 | float -10..10
AccelerometerEnabled = false
GamepadEnabled = false
GyroscopeEnabled = false
KeyboardEnabled = true
MouseBehavior = Default
MouseEnabled = true
MouseIcon = ""
MouseIconContent = None
MouseIconEnabled = true
OnScreenKeyboardPosition = 0 0
OnScreenKeyboardSize = 0 0
OnScreenKeyboardVisible = false
PreferredInput = KeyboardAndMouse
TouchEnabled = false
VREnabled = false
]=], "" },
		VRService = { "Instance", " AutomaticScaling:xEnum.VRScaling AvatarGestures:xbool ControllerModels:xEnum.VRControllerModelMode FadeOutViewOnCollision:xbool GuiInputUserCFrame:xEnum.UserCFrame LaserPointer:xEnum.VRLaserPointerMode ThirdPersonFollowCamEnabled:xbool! VREnabled:xbool!", "NavigationRequested TouchpadModeChanged UserCFrameChanged UserCFrameEnabled", "GetTouchpadMode:Enum.VRTouchpad GetUserCFrame:Enum.UserCFrame GetUserCFrameEnabled:Enum.UserCFrame RecenterUserHeadCFrame: RequestNavigation:CoordinateFrame,Enum.UserCFrame SetTouchpadMode:Enum.VRTouchpad,Enum.VRTouchpadMode", "", false, true, [=[

AutomaticScaling = World
AvatarGestures = false
ControllerModels = Transparent
FadeOutViewOnCollision = true
GuiInputUserCFrame = Head
LaserPointer = Pointer
ThirdPersonFollowCamEnabled = true
VREnabled = false
]=], "" },
		Wire = { "Instance", " Connected:xbool! SourceInstance:oInstance SourceName:xstring TargetInstance:oInstance TargetName:xstring", "", "", "", true, false, [=[

Connected = false
SourceInstance = nil ~
SourceName = "Output" ~ SourceName Connected
TargetInstance = nil ~
TargetName = "Input" ~ TargetName Connected
]=], "" },
		Workspace = { "WorldRoot", " AirDensity:nnumber AirTurbulenceIntensity:nnumber AllowThirdPartySales:xbool AuthorityMode:xEnum.AuthorityMode! ClientAnimatorThrottling:xEnum.ClientAnimatorThrottlingMode CurrentCamera:oCamera DistributedGameTime:nnumber FallHeightEnabled:xbool! FallenPartsDestroyHeight:nnumber! GlobalWind:xVector3 Gravity:nnumber InsertPoint:xVector3 Retargeting:xEnum.AnimatorRetargetingMode StreamingEnabled:xbool! Terrain:oTerrain!", "PersistentLoaded", "GetNumAwakeParts: GetPhysicsThrottling: GetRealPhysicsFPS: GetServerTimeNow: JoinToOutsiders:Instances,Enum.JointCreationMode PGSIsEnabled: UnjoinFromOutsiders:Instances", "", false, true, [=[

AirDensity = 0.0012 | float 0..10
AirTurbulenceIntensity = 0 | float 0..1
DistributedGameTime | double
FallenPartsDestroyHeight = -500 | float -50000..50000
Gravity = 196.2 | float 0..1000
StreamingMinRadius | float 64..2097088
StreamingTargetRadius | float 64..2097088
AllowThirdPartySales = false
AuthorityMode = Automatic
ClientAnimatorThrottling = Default
ExplorerIconContent = None
FallHeightEnabled = true
GlobalWind = 0 0 0
InsertPoint = 0 0 0
ModelStreamingMode = Default
Retargeting = Default
StreamingEnabled = false
WorldPivot = 0 0 0 1 0 0 0 1 0 0 0 1
]=], "" },
		WorldRoot = { "Model", " ", "", "ArePartsTouchingOthers:Instances,float? Blockcast:CoordinateFrame,Vector3,Vector3,RaycastParams? BulkMoveTo:Instances,Array,Enum.BulkMoveMode? CollisionGroupSetCollidable:string,string,bool CollisionGroupsAreCollidable:string,string GetMaxCollisionGroups: GetPartBoundsInBox:CoordinateFrame,Vector3,OverlapParams? GetPartBoundsInRadius:Vector3,float,OverlapParams? GetPartsInPart:Object,OverlapParams? GetRegisteredCollisionGroups: IsCollisionGroupRegistered:string Raycast:Vector3,Vector3,RaycastParams? RegisterCollisionGroup:string RenameCollisionGroup:string,string Shapecast:Object,Vector3,RaycastParams?,CoordinateFrame?,Vector3? Spherecast:Vector3,float,Vector3,RaycastParams? UnregisterCollisionGroup:string", "", false, false, [=[

]=], "" },
	},
	scales = {
		Attachment = "CFrame 1",
		BillboardGui = "DistanceStep 1 MaxDistance 1 StudsOffset 1 StudsOffsetWorldSpace 1 Size 1",
		Humanoid = "HipHeight 1 WalkSpeed 1 JumpPower 0.5 JumpHeight 1 NameDisplayDistance 1 HealthDisplayDistance 1 CameraOffset 1",
		Part = "Size 1 PivotOffset 1 AssemblyLinearVelocity 1",
		ParticleEmitter = "Speed 1 Acceleration 1 Size 1",
		Sound = "RollOffMinDistance 1 RollOffMaxDistance 1",
	},
	others = " Accessory AccessoryDescription AccountService Accoutrement AchievementService ActivityHistoryEventService Actor AdGui AdPlacement AdPortal AdService AdvancedDragger AirController AlignOrientation AlignPosition AnalyticsService AngularVelocity AnimatedImageService AnimationBinding AnimationClipProvider AnimationConstraint AnimationFromVideoCreatorService AnimationFromVideoCreatorStudioService AnimationGraphDefinition AnimationNodeDefinition AnimationPlayer AnimationRigData AnimationValueNodeDefinition AnimationValueOutputDefinition Annotation AnnotationsService AppAgeSignalsService AppLifecycleObserverService AppRatingPromptService AppStorageService AppUpdateService ArcHandles AssetCounterService AssetDeliveryProxy AssetImportService AssetManagerService AssetQualityService AssetService Atmosphere AtmosphereSensor AudioAnalyzer AudioChorus AudioCompressor AudioDeviceInput AudioDistortion AudioEqualizer AudioFlanger AudioFocusService AudioGate AudioPitchShifter AudioRecorder AudioSearchParams AudioSpeechToText AudioStreamReader AudioStreamWriter AudioTremolo AudioWindSynthesizer AuthService AvatarAbilityRules AvatarAccessoryRules AvatarAnimationRules AvatarBodyRules AvatarChatService AvatarClothingRules AvatarCollisionRules AvatarCreationService AvatarEditorService AvatarEffectDescription AvatarImportService AvatarRules AvatarSettings BackendReplicatedStorage BackendServerScriptService BackendServerStorage BadgeService BallSocketConstraint Beam BinaryStringValue BindableEvent BindableFunction BlockMesh BloomEffect BlurEffect BodyAngularVelocity BodyColors BodyForce BodyGyro BodyPartDescription BodyPosition BodyThrust BodyVelocity Bone BoolValue BoxHandleAdornment Breakpoint BrickColorValue BrowserService BubbleChatMessageProperties BugReporterService BuoyancySensor CFrameValue CSGDictionaryService CacheableContentProvider CallingService CalloutService CaptureService ChangeHistoryService ChangeHistoryStreamingService CharacterMesh Chat ChorusSoundEffect ClickDetector ClientStorageService ClimbController CloudCRUDService CloudClientService CloudExecutionService Clouds ClusterPacketCache CollaboratorsService Color3Value ColorCorrectionEffect ColorGradingEffect CommerceService CompositeValueCurve CompressorSoundEffect ComputeFunctionEditingService ComputeFunctionService ConeHandleAdornment ConfigService Configuration ConfigureServerService ConnectivityService ContentProvider ContextActionService ControlState ControllerManager ControllerPartSensor ControllerService CookiesService CoreGui CoreGuiConfiguration CorePackages CoreScriptDebuggingManagerHelper CoreScriptSyncService CornerWedgePart CreationDBService CreatorStoreService CrossDMCommandService CrossDMScriptChangeListener CurveAnimation CustomEvent CustomEventReceiver CustomFaceControls CustomLog CylinderHandleAdornment CylinderMesh CylindricalConstraint DataModelChangeLogService DataStoreGetOptions DataStoreIncrementOptions DataStoreOptions DataStoreSetOptions Debris DebugSettings DebuggablePluginWatcher DebuggerConnectionManager DebuggerUIService DebuggerWatch Decal DeferredAssetManagerService DepthOfFieldEffect DesignFoundationsService DeviceDisplayService DeviceIdService Dialog DialogChoice DigitsRigDescription DistortionSoundEffect DoubleConstrainedValue DraftsService DragDetector Dragger EchoSoundEffect EditableService EditorSourceService EncodingService EqualizerSoundEffect EulerRotationCurve EventIngestService ExampleV2Service ExperienceAuthService ExperienceInviteOptions ExperienceNotificationService ExperienceService ExperienceStateCaptureService ExperienceStateRecordingService ExplorerFilter Explosion ExternalIdentityService FaceAnimatorService FaceControls FacialAgeEstimationService FacialAnimationRecordingService FacialAnimationStreamingServiceV2 FeatureMatchingService FeatureMatchingTable FeatureRestrictionManager FileManagerService FileMesh FilePickerService FileSyncReplicationService Fire Flag FlagStand FlagStandService FlangeSoundEffect FloatCurve FloorWire FluidForceSensor FlyweightService FollowRotationBoneBehavior FollowTwistBoneBehavior ForceField FriendService FriendsCallingService FunctionalTest GameDownloaderService GamePassService GameSettings GamepadService GeneratedFolder GenerationService GenericChallengeService Geometry GeometryService GetTextBoundsParams Glue GongService GroundController GroupService GuiMain GuidRegistryService HSRDataContentProvider Handles HapticEffect HapticService HarmonyService Hat HeapProfilerService HeatmapQueryService HeatmapService HeightmapImporterService HiddenPlayerService HiddenSurfaceRemovalAsset Highlight HingeConstraint Hint Hole Hopper HopperBin HttpRbxApiService HumanoidController HumanoidDescription HumanoidRigDescription IKControl ILegacyStudioBridge IXPService ImageHandleAdornment ImageScreenCaptureService IncrementalPatchBuilder InputDebugService InputReplayService InsertService InstanceExtensionsService InstanceRegistryService IntConstrainedValue IntValue IntegrityService IntentService InternalMessagingService InternalMessagingServiceVerifier IntersectOperation JointsService KeyboardService Keyframe KeyframeMarker KeyframeSequence KeyframeSequenceProvider LegacyStudioBridge LineForce LineHandleAdornment LinearVelocity LinkedInstanceService LinkingService LiveScriptingService LoadedFileService LocalStorageService LocalizationService LocalizationTable LodDataService LogReporterService LoginService LuaSettings LuaWebService LuauExpressionService LuauScriptAnalyzerService MLModelDeliveryService MLService MakeupDescription ManualGlue ManualWeld MarkerCurve MarketplaceService MatchmakingService MaterialGenerationService MaterialService MaterialVariant MemStorageService MemoryStoreService MeshContentProvider MeshPart Message MessageBusService MetaBreakpointManager MicroProfilerService ModelInfoService ModerationService ModuleScript MomentsService Motor Motor6D MotorFeature MouseService NavigationGenerator NavigationLink NavigationMeshConfiguration NavigationModifier NavigationService NegateOperation NetworkClient NetworkServer NetworkSettings NoCollisionConstraint Noise NonReplicatedCSGDictionaryService NotificationService NumberPose NumberValue ObjectValue OmniRecommendationsService OpenCloudService OperationGraph PackageService PackageUIService Packages Pants ParabolaAdornment PartOperation PartOperationAsset ParticleEmitter2D PartyEmulatorService PatchBundlerFileWatch Path2D Path3D PathfindingLink PathfindingModifier PathfindingService PerformanceControlService PermissionsService PhysicsActivitySensor PhysicsService PhysicsSettings PinShortcutService PitchShiftSoundEffect PlaceAssetIdsService PlaceStatsService PlacesService Plane PlaneConstraint PlatformCloudStorageService PlatformFriendsService PlatformLibraries PlayerDataService PlayerEmulatorService PlayerHydrationService PlayerRole PlayerViewService PluginAction PluginCapabilities PluginConnectionService PluginGuiService PluginManagementService PluginPolicyService PointsService PolicyService PopLatencyService Pose Preloaded PrismaticConstraint ProceduralBehaviorSchedulerService ProceduralModel ProcessInstancePhysicsService ProjectService ProximityPrompt ProximityPromptService PublishService PyramidHandleAdornment QueueService RTAnimationTracker RayValue RbxAnalyticsService RealtimeMedia RecommendationService ReflectionMetadata ReflectionMetadataCallbacks ReflectionMetadataClass ReflectionMetadataClasses ReflectionMetadataEnum ReflectionMetadataEnumItem ReflectionMetadataEnums ReflectionMetadataEvents ReflectionMetadataFunctions ReflectionMetadataMember ReflectionMetadataProperties ReflectionMetadataYieldFunctions ReflectionService RelativeGui RemoteCommandService RemoteCursorService RemoteDebuggerServer RemoteFunction RenderSettings RenderingTest RequestOrchestratorService ReverbSoundEffect RibbonNotificationService RigidConstraint RobloxPluginGuiService RobloxReplicatedStorage RobloxServerStorage RocketPropulsion RodConstraint RolloutValidationService RomarkRbxAnalyticsService RopeConstraint Rotate RotateP RotateV RotationCurve RtMessagingService RuntimeContentService RuntimeScriptService SafetyService SceneAnalysisService ScriptChangeService ScriptCloneWatcher ScriptCloneWatcherHelper ScriptCommitService ScriptDebuggerService ScriptDiagnosticsService ScriptEditorService ScriptProfilerService ScriptRegistrationService ScriptScannerService ScriptService Seat Selection SelectionBox SelectionHighlightManager SelectionPartLasso SelectionPointLasso SelectionSphere SerializationService ServiceVisibilityService SessionCheckService SessionService SessionStorage SharedTableRegistry Shirt ShirtGraphic SkateboardController SkateboardPlatform Skin Sky SlimAnimationReplicationService SlimContentProvider SlimDebugSettings SlimReplicationService SlimService Smoke SmoothVoxelsUpgraderService Snap SocialService SolidModelContentProvider SoundGroup SoundShimService Sparkles SpawnLocation SpawnerService SpecialMesh SphereHandleAdornment SpotLight SpringConstraint StandalonePluginScripts StartPageService StartupMessageService StateMachineDefinition StateMachineTransitionDefinition Stats StopWatchReporter StringValue StudioAssetService StudioAttachment StudioCallout StudioCameraService StudioCaptureService StudioData StudioDeviceEmulatorService StudioPublishService StudioScriptDebugEventListener StudioSdkService StudioTestService StudioUserService StudioWidgetsService StyleDerive StyleLink StyleQuery StyleRule StyleSheet StylingService SunRaysEffect SurfaceAppearance SurfaceGui SurfaceLight SurfaceSelection SwimController SystemThemeService TaskScheduler Team TeamCreateData TeamCreatePublishService TeamCreateService TelemetryService TeleportOptions TeleportService TemporaryCageMeshProvider TemporaryScriptService TerrainDetail TerrainRegion TestCoordinatorService TestService TextBoxService TextChannel TextChannelWindow TextChatCommand TextChatMessageProperties TextChatService TextDocument TextGenerator TextService Texture TextureGenerationService ThirdPartyUserService TimerService ToastNotificationService Tool Torque TorsionSpringConstraint TouchInputService TraceRouteService TracerService TrackerStreamAnimation Trail TremoloSoundEffect TrussPart TutorialService Tween TweenService UGCAvatarService UGCValidationService UIBlur UIDragDetector UIDragDetectorService UIShadow UnionOperation UniqueIdLookupService UniversalConstraint UnvalidatedAssetService UserGameSettings UserService UserStorageService VRStatusService ValueCurve Vector3Curve Vector3Value VectorForce VehicleController VehicleSeat VelocityMotor VersionControlService VideoCaptureService VideoDeviceInput VideoDisplay VideoFrame VideoPlayer VideoScreenCaptureService VideoService ViewportCamera ViewportFrame VirtualFileSystem VirtualInputManager VirtualUser VisibilityCheckDispatcher Visit VisualizationMode VisualizationModeCategory VisualizationModeService VoiceChatInternal VoiceChatService WebSocketService WebViewService WedgePart Weld WeldConstraint WindowProtocolService WireframeHandleAdornment WorkspaceAnnotation WorldModel WrapContentProvider WrapDeformer WrapLayer WrapTarget WrapTextureTransfer ",
	types = {
		AdReward = "  ",
		Axes = " Back Bottom Front Left Right Top X Y Z ",
		BrickColor = " Color Name Number b g r ",
		CFrame = " AngleBetween FuzzyEq GetComponents Inverse Lerp LookVector Orthonormalize PointToObjectSpace PointToWorldSpace Position RightVector Rotation ToAxisAngle ToEulerAngles ToEulerAnglesXYZ ToEulerAnglesYXZ ToObjectSpace ToOrientation ToWorldSpace UpVector VectorToObjectSpace VectorToWorldSpace X XVector Y YVector Z ZVector components ",
		CatalogSearchParams = " AssetTypes BundleTypes CategoryFilter CreatorId CreatorName CreatorType IncludeOffSale Limit MaxPrice MinPrice SalesTypeFilter SearchKeyword SortAggregation SortType ",
		Collection = " Destroy Enabled ForEach GetCount Query Root ",
		Color3 = " B G GetContrastRatio GetContrastingColor GetLuminance Lerp R ToHSV ToHex ",
		ColorSequence = " Keypoints ",
		ColorSequenceKeypoint = " Time Value ",
		Content = " Object SourceType Uri ",
		DateTime = " FormatLocalTime FormatUniversalTime ToIsoDate ToLocalTime ToUniversalTime UnixTimestamp UnixTimestampMillis ",
		DockWidgetPluginGuiInfo = " FloatingXSize FloatingYSize InitialEnabled InitialEnabledShouldOverrideRestore MinHeight MinWidth ",
		Faces = " Back Bottom Front Left Right Top ",
		FloatCurveKey = " Interpolation LeftTangent RightTangent Time Value ",
		Font = " Bold Family Style Weight ",
		InstanceHandle = " Get Wait ",
		NumberRange = " Max Min ",
		NumberSequence = " Keypoints ",
		NumberSequenceKeypoint = " Envelope Time Value ",
		OverlapParams = " AddToFilter BruteForceAllSlow CollisionGroup ExcludeInstances FilterDescendantsInstances FilterType IncludeInstances MaxParts RespectCanCollide Tolerance ",
		Path2DControlPoint = " LeftTangent Position RightTangent ",
		PathWaypoint = " Action Label Position ",
		PhysicalProperties = " AcousticAbsorption Density Elasticity ElasticityWeight Friction FrictionWeight ",
		RBXScriptConnection = " Connected Disconnect ",
		RBXScriptSignal = " Connect ConnectParallel Once Wait ",
		Random = " Clone NextInteger NextNumber NextUnitVector Shuffle ",
		Ray = " ClosestPoint Direction Distance Origin Unit ",
		RaycastParams = " AddToFilter BruteForceAllSlow CollisionGroup ExcludeInstances FilterDescendantsInstances FilterType IgnoreWater IncludeInstances Margin RespectCanCollide SizeGradient ",
		RaycastResult = " Distance Instance Material Normal Position ",
		Rect = " Height Max Min Width ",
		Region3 = " CFrame ExpandToGrid Size ",
		Region3int16 = " Max Min ",
		RotationCurveKey = " Interpolation LeftTangent RightTangent Time Value ",
		Secret = " AddPrefix AddSuffix ",
		SecurityCapabilities = " Add Contains Remove ",
		SharedTable = "  ",
		TweenInfo = " DelayTime EasingDirection EasingStyle RepeatCount Reverses Time ",
		UDim = " Offset Scale ",
		UDim2 = " Height Lerp Width X Y ",
		User = " DomainId DomainType Id ToString ",
		ValueCurveKey = " Interpolation LeftTangent RightTangent Time Value ",
		Vector2 = " Abs Angle Ceil Cross Dot Floor FuzzyEq Lerp Magnitude Max Min Sign Unit X Y ",
		Vector2int16 = " X Y ",
		Vector3 = " Abs Angle Ceil Cross Dot Floor FuzzyEq Lerp Magnitude Max Min Sign Unit X Y Z ",
		Vector3int16 = " X Y Z ",
		thread = "  ",
	},
	enums = {
		AgeCheckStatus = "Unchecked=0 Checked=1",
		AnimationPriority = "Idle=0 Movement=1 Action=2 Action2=3 Action3=4 Action4=5 Core=1000",
		AnimatorRetargetingMode = "Default=0 Disabled=1 Enabled=2",
		ApplyStrokeMode = "Contextual=0 Border=1",
		AspectType = "FitWithinMaxSize=0 ScaleWithParentSize=1",
		AssetFetchStatus = "Success=0 Failure=1 None=2 Loading=3 TimedOut=4",
		AudioChannelLayout = "Mono=0 Stereo=1 Quad=2 Surround_5=3 Surround_5_1=4 Surround_7_1=5 Surround_7_1_4=6",
		AudioFilterType = "Peak=0 LowShelf=1 HighShelf=2 Lowpass12dB=3 Lowpass24dB=4 Lowpass48dB=5 Highpass12dB=6 Highpass24dB=7 Highpass48dB=8 Bandpass=9 Notch=10 Lowpass6dB=11",
		AuthorityMode = "Server=0 Automatic=1",
		AutomaticSize = "None=0 X=1 Y=2 XY=3",
		Axis = "X=0 Y=1 Z=2 Left>X Right>X Bottom>Y Top>Y Back>Z Front>Z",
		BorderMode = "Outline=0 Middle=1 Inset=2",
		BorderStrokePosition = "Outer=0 Center=1 Inner=2",
		ButtonStyle = "Custom=0 RobloxButtonDefault=1 RobloxButton=2 RobloxRoundButton=3 RobloxRoundDefaultButton=4 RobloxRoundDropdownButton=5",
		CameraMode = "Classic=0 LockFirstPerson=1",
		CameraType = "Fixed=0 Attach=1 Watch=2 Track=3 Follow=4 Custom=5 Scriptable=6 Orbital=7",
		CharacterControlMode = "Default=0 Legacy=1 NoCharacterController=2 LuaCharacterController=3",
		ClientAnimatorThrottlingMode = "Default=0 Disabled=1 Enabled=2",
		ContentSourceType = "None=0 Uri=1 Object=2 Opaque=3",
		CreateContentResult = "Success=1 PermissionDenied=2 UploadFailed=3 StorageLimitExceeded=4 Unknown=5",
		CreatorType = "User=0 Group=1",
		DevCameraOcclusionMode = "Zoom=0 Invisicam=1",
		DevComputerCameraMovementMode = "UserChoice=0 Classic=1 Follow=2 Orbital=3 CameraToggle=4",
		DevComputerMovementMode = "UserChoice=0 KeyboardMouse=1 ClickToMove=2 Scriptable=3",
		DevTouchCameraMovementMode = "UserChoice=0 Classic=1 Follow=2 Orbital=3",
		DevTouchMovementMode = "UserChoice=0 Thumbstick=1 DPad=2 Thumbpad=3 ClickToMove=4 Scriptable=5 DynamicThumbstick=6",
		DisplaySize = "Small=0 Medium=1 Large=2",
		DistanceAttenuationMode = "Custom=0 InverseTapered=1 Linear=2 LinearSquared=3 Inverse=4",
		DominantAxis = "Width=0 Height=1",
		EasingDirection = "In=0 Out=1 InOut=2",
		EasingStyle = "Linear=0 Sine=1 Back=2 Quad=3 Quart=4 Quint=5 Bounce=6 Elastic=7 Exponential=8 Circular=9 Cubic=10 Bezier=11 Spring=12",
		ElasticBehavior = "WhenScrollable=0 Always=1 Never=2",
		EmitterPositionType = "Parent=0 Instance=1",
		FieldOfViewMode = "Vertical=0 Diagonal=1 MaxAxis=2",
		FillDirection = "Horizontal=0 Vertical=1",
		Font = "Legacy=0 Arial=1 ArialBold=2 SourceSans=3 SourceSansBold=4 SourceSansLight=5 SourceSansItalic=6 Bodoni=7 Garamond=8 Cartoon=9 Code=10 Highway=11 SciFi=12 Arcade=13 Fantasy=14 Antique=15 SourceSansSemibold=16 Gotham=17 GothamMedium=18 GothamBold=19 GothamBlack=20 AmaticSC=21 Bangers=22 Creepster=23 DenkOne=24 Fondamento=25 FredokaOne=26 GrenzeGotisch=27 IndieFlower=28 JosefinSans=29 Jura=30 Kalam=31 LuckiestGuy=32 Merriweather=33 Michroma=34 Nunito=35 Oswald=36 PatrickHand=37 PermanentMarker=38 Roboto=39 RobotoCondensed=40 RobotoMono=41 Sarpanch=42 SpecialElite=43 TitilliumWeb=44 Ubuntu=45 BuilderSans=46 BuilderSansMedium=47 BuilderSansBold=48 BuilderSansExtraBold=49 Arimo=50 ArimoBold=51 Unknown=100 Montserrat>Gotham GothamSemibold>GothamMedium MontserratMedium>GothamMedium MontserratBold>GothamBold MontserratBlack>GothamBlack",
		FontStyle = "Normal=0 Italic=1",
		FontWeight = "Thin=100 ExtraLight=200 Light=300 Regular=400 Medium=500 SemiBold=600 Bold=700 ExtraBold=800 Heavy=900",
		FrameStyle = "Custom=0 ChatBlue=1 RobloxSquare=2 RobloxRound=3 ChatGreen=4 ChatRed=5 DropShadow=6",
		FrustumStreamingMode = "Default=0 Enabled=1 Disabled=2 Automatic=3",
		Genre = "All=0 TownAndCity=1 Fantasy=2 SciFi=3 Ninja=4 Scary=5 Pirate=6 Adventure=7 Sports=8 Funny=9 WildWest=10 War=11 SkatePark=12 Tutorial=13",
		GradientTileMode = "Clamp=0 Repeat=1 Mirror=2",
		GradientType = "Linear=0 Radial=1 Conical=2 Elliptical=3",
		GuiState = "Idle=0 Hover=1 Press=2 NonInteractable=3",
		HorizontalAlignment = "Center=0 Left=1 Right=2",
		HumanoidDisplayDistanceType = "Viewer=0 Subject=1 None=2",
		HumanoidHealthDisplayType = "DisplayWhenDamaged=0 AlwaysOn=1 AlwaysOff=2",
		HumanoidRigType = "R6=0 R15=1",
		HumanoidStateType = "FallingDown=0 Ragdoll=1 GettingUp=2 Jumping=3 Swimming=4 Freefall=5 Flying=6 Landed=7 Running=8 RunningNoPhysics=10 StrafingNoPhysics=11 Climbing=12 Seated=13 PlatformStanding=14 Dead=15 Physics=16 None=18",
		InputActionType = "Bool=0 Direction1D=1 Direction2D=2 Direction3D=3 ViewportPosition=4 CFrame=5",
		InputBindingType = "Automatic=0 Scriptable=1",
		InputSink = "None=0 Activate=1 All=100",
		ItemLineAlignment = "Automatic=0 Start=1 Center=2 End=3 Stretch=4",
		KeyCode = "None=0 Backspace=8 Tab=9 Clear=12 Return=13 Pause=19 Escape=27 Space=32 QuotedDouble=34 Hash=35 Dollar=36 Percent=37 Ampersand=38 Quote=39 LeftParenthesis=40 RightParenthesis=41 Asterisk=42 Plus=43 Comma=44 Minus=45 Period=46 Slash=47 Zero=48 One=49 Two=50 Three=51 Four=52 Five=53 Six=54 Seven=55 Eight=56 Nine=57 Colon=58 Semicolon=59 LessThan=60 Equals=61 GreaterThan=62 Question=63 At=64 LeftBracket=91 BackSlash=92 RightBracket=93 Caret=94 Underscore=95 Backquote=96 A=97 B=98 C=99 D=100 E=101 F=102 G=103 H=104 I=105 J=106 K=107 L=108 M=109 N=110 O=111 P=112 Q=113 R=114 S=115 T=116 U=117 V=118 W=119 X=120 Y=121 Z=122 LeftCurly=123 Pipe=124 RightCurly=125 Tilde=126 Delete=127 KeypadZero=256 KeypadOne=257 KeypadTwo=258 KeypadThree=259 KeypadFour=260 KeypadFive=261 KeypadSix=262 KeypadSeven=263 KeypadEight=264 KeypadNine=265 KeypadPeriod=266 KeypadDivide=267 KeypadMultiply=268 KeypadMinus=269 KeypadPlus=270 KeypadEnter=271 KeypadEquals=272 Up=273 Down=274 Right=275 Left=276 Insert=277 Home=278 End=279 PageUp=280 PageDown=281 F1=282 F2=283 F3=284 F4=285 F5=286 F6=287 F7=288 F8=289 F9=290 F10=291 F11=292 F12=293 F13=294 F14=295 F15=296 NumLock=300 CapsLock=301 ScrollLock=302 RightShift=303 LeftShift=304 RightControl=305 LeftControl=306 RightAlt=307 LeftAlt=308 RightMeta=309 LeftMeta=310 LeftSuper=311 RightSuper=312 Mode=313 Compose=314 Help=315 Print=316 SysReq=317 Break=318 Menu=319 Power=320 Euro=321 Undo=322 ButtonX=1000 ButtonY=1001 ButtonA=1002 ButtonB=1003 ButtonR1=1004 ButtonL1=1005 ButtonR2=1006 ButtonL2=1007 ButtonR3=1008 ButtonL3=1009 ButtonStart=1010 ButtonSelect=1011 DPadLeft=1012 DPadRight=1013 DPadUp=1014 DPadDown=1015 Thumbstick1=1016 Thumbstick2=1017 Thumbstick1Up=1018 Thumbstick1Down=1019 Thumbstick1Left=1020 Thumbstick1Right=1021 Thumbstick2Up=1022 Thumbstick2Down=1023 Thumbstick2Left=1024 Thumbstick2Right=1025 MouseLeftButton=1026 MouseRightButton=1027 MouseMiddleButton=1028 MousePosition=1033 TouchPosition=1034 MouseWheel=1035 TrackpadPan=1040 TrackpadPinch=1045 MouseDelta=1048 TouchDelta=1049 TouchPinch=1050 ButtonCenter=1051 ButtonBack=1052 ButtonUp=1053 ButtonDown=1054 ButtonLeft=1055 ButtonRight=1056 RotationRate=1061 PitchRate=1062 YawRate=1063 RollRate=1064 LinearAcceleration=1070 Gravity=1075 PitchTilt=1080 RollTilt=1081 SpatialOrientation=1082 World0=160 World1=161 World2=162 World3=163 World4=164 World5=165 World6=166 World7=167 World8=168 World9=169 World10=170 World11=171 World12=172 World13=173 World14=174 World15=175 World16=176 World17=177 World18=178 World19=179 World20=180 World21=181 World22=182 World23=183 World24=184 World25=185 World26=186 World27=187 World28=188 World29=189 World30=190 World31=191 World32=192 World33=193 World34=194 World35=195 World36=196 World37=197 World38=198 World39=199 World40=200 World41=201 World42=202 World43=203 World44=204 World45=205 World46=206 World47=207 World48=208 World49=209 World50=210 World51=211 World52=212 World53=213 World54=214 World55=215 World56=216 World57=217 World58=218 World59=219 World60=220 World61=221 World62=222 World63=223 World64=224 World65=225 World66=226 World67=227 World68=228 World69=229 World70=230 World71=231 World72=232 World73=233 World74=234 World75=235 World76=236 World77=237 World78=238 World79=239 World80=240 World81=241 World82=242 World83=243 World84=244 World85=245 World86=246 World87=247 World88=248 World89=249 World90=250 World91=251 World92=252 World93=253 World94=254 World95=255 MouseBackButton=1029 MouseNoButton=1030 MouseX=1031 MouseY=1032 Unknown>None Touch>TouchPosition",
		LightAttenuationMode = "Legacy=0 Realistic=1",
		LightingStyle = "Realistic=0 Soft=1",
		LineJoinMode = "Round=0 Bevel=1 Miter=2",
		ListenerPositionType = "Parent=0 Instance=1",
		ListenerType = "Camera=0 CFrame=1 ObjectPosition=2 ObjectCFrame=3",
		MatchmakingType = "Default=1 XboxOnly=2 PlayStationOnly=3",
		Material = "Plastic=256 SmoothPlastic=272 Neon=288 Wood=512 WoodPlanks=528 Marble=784 Basalt=788 Slate=800 CrackedLava=804 Concrete=816 Limestone=820 Granite=832 Pavement=836 Brick=848 Pebble=864 Cobblestone=880 Rock=896 Sandstone=912 CorrodedMetal=1040 DiamondPlate=1056 Foil=1072 Metal=1088 Grass=1280 LeafyGrass=1284 Sand=1296 Fabric=1312 Snow=1328 Mud=1344 Ground=1360 Asphalt=1376 Salt=1392 Ice=1536 Glacier=1552 Glass=1568 ForceField=1584 Air=1792 Water=2048 Cardboard=2304 Carpet=2305 CeramicTiles=2306 ClayRoofTiles=2307 RoofShingles=2308 Leather=2309 Plaster=2310 Rubber=2311 Corroded%20Metal>CorrodedMetal Aluminum>Foil",
		MembershipType = "None=0 BuildersClub=1 TurboBuildersClub=2 OutrageousBuildersClub=3 Premium=4",
		MeshAttribute = "Vertex=0 Normal=1 Color=2 UV=3 Face=4",
		MessageType = "MessageOutput=0 MessageInfo=1 MessageWarning=2 MessageError=3",
		ModelStreamingMode = "Default=0 Atomic=1 Persistent=2 PersistentPerPlayer=3 Nonatomic=4",
		MouseBehavior = "Default=0 LockCenter=1 LockCurrentPosition=2",
		NameOcclusion = "NoOcclusion=0 EnemyOcclusion=1 OccludeAll=2",
		NormalId = "Right=0 Top=1 Back=2 Left=3 Bottom=4 Front=5",
		OrthographicMode = "Vertical=0 Horizontal=1 Diagonal=2 MaxAxis=3",
		PartType = "Ball=0 Block=1 Cylinder=2 Wedge=3 CornerWedge=4 Capsule=5",
		ParticleEmitterShape = "Box=0 Sphere=1 Cylinder=2 Disc=3",
		ParticleEmitterShapeInOut = "Outward=0 Inward=1 InAndOut=2",
		ParticleEmitterShapeStyle = "Volume=0 Surface=1",
		ParticleFlipbookLayout = "None=0 Grid2x2=1 Grid4x4=2 Grid8x8=3 Custom=4",
		ParticleFlipbookMode = "Loop=0 OneShot=1 PingPong=2 Random=3",
		ParticleOrientation = "FacingCamera=0 FacingCameraWorldUp=1 VelocityParallel=2 VelocityPerpendicular=3",
		PlaybackState = "Begin=0 Delayed=1 Playing=2 Paused=3 Completed=4 Cancelled=5",
		PlayerDeviceTrustLevel = "Pending=0 Unknown=1 None=2 Standard=3 Full=4",
		PlayerPresence = "Loading=0 Connected=1",
		PreferredInput = "KeyboardAndMouse=0 Gamepad=1 Touch=2 MicroGamepad=3",
		PreferredTextSize = "Medium=1 Large=2 Larger=3 Largest=4",
		ProjectionType = "Perspective=0 Orthographic=1",
		ProximityPromptExclusivity = "OnePerButton=0 OneGlobally=1 AlwaysShow=2",
		RaycastFilterType = "Exclude=0 Include=1 Blacklist>Exclude Whitelist>Include",
		ResamplerMode = "Default=0 Pixelated=1",
		ReverbType = "NoReverb=0 GenericReverb=1 PaddedCell=2 Room=3 Bathroom=4 LivingRoom=5 StoneRoom=6 Auditorium=7 ConcertHall=8 Cave=9 Arena=10 Hangar=11 CarpettedHallway=12 Hallway=13 StoneCorridor=14 Alley=15 Forest=16 City=17 Mountains=18 Quarry=19 Plain=20 ParkingLot=21 SewerPipe=22 UnderWater=23",
		RollOffMode = "Inverse=0 Linear=1 LinearSquare=2 InverseTapered=3",
		RolloutState = "Default=0 Disabled=1 Enabled=2",
		RunContext = "Legacy=0 Server=1 Client=2 Plugin=3",
		SafeAreaCompatibility = "None=0 FullscreenExtension=1",
		ScaleType = "Stretch=0 Slice=1 Tile=2 Fit=3 Crop=4",
		ScreenInsets = "None=0 DeviceSafeInsets=1 CoreUISafeInsets=2 TopbarSafeInsets=3",
		ScreenOrientation = "LandscapeLeft=0 LandscapeRight=1 LandscapeSensor=2 Portrait=3 Sensor=4",
		ScrollBarInset = "None=0 ScrollBar=1 Always=2",
		ScrollingDirection = "X=1 Y=2 XY=4",
		SelectionBehavior = "Escape=0 Stop=1",
		SimulationMode = "Default=0 Enabled=1 Disabled=2",
		SizeConstraint = "RelativeXY=0 RelativeXX=1 RelativeYY=2",
		SortOrder = "Name=0 LayoutOrder=2 Custom=1",
		StartCorner = "TopLeft=0 TopRight=1 BottomLeft=2 BottomRight=3",
		StrokeSizingMode = "FixedSize=0 ScaledSize=1",
		SurfaceType = "Smooth=0 Glue=1 Weld=2 Studs=3 Inlet=4 Universal=5 Hinge=6 Motor=7 SteppingMotor=8 SmoothNoOutlines=10 Spawn>Smooth Unjoinable>Smooth Bumps>Glue",
		TableMajorAxis = "RowMajor=0 ColumnMajor=1",
		TextDirection = "Auto=0 LeftToRight=1 RightToLeft=2",
		TextTruncate = "None=0 AtEnd=1 SplitWord=2",
		TextXAlignment = "Left=0 Right=1 Center=2",
		TextYAlignment = "Top=0 Center=1 Bottom=2",
		UIFlexAlignment = "None=0 Fill=1 SpaceAround=2 SpaceBetween=3 SpaceEvenly=4",
		UIFlexMode = "None=0 Grow=1 Shrink=2 Fill=3 Custom=4",
		UserCFrame = "Head=0 LeftHand=1 RightHand=2 Floor=3",
		UserInputState = "Begin=0 Change=1 End=2 Cancel=3 None=4",
		UserInputType = "MouseButton1=0 MouseButton2=1 MouseButton3=2 MouseWheel=3 MouseMovement=4 Touch=7 Keyboard=8 Focus=9 Accelerometer=10 Gyro=11 Gamepad1=12 Gamepad2=13 Gamepad3=14 Gamepad4=15 Gamepad5=16 Gamepad6=17 Gamepad7=18 Gamepad8=19 TextInput=20 InputMethod=21 None=22",
		VRControllerModelMode = "Disabled=0 Transparent=1",
		VRLaserPointerMode = "Disabled=0 Pointer=1 DualPointer=2",
		VRScaling = "World=0 Off=1",
		VerticalAlignment = "Center=0 Top=1 Bottom=2",
		VerticalScrollBarPosition = "Right=0 Left=1",
		ZIndexBehavior = "Global=0 Sibling=1",
	},
	globals = " game Instance workspace task os typeof type print warn debug tick time Vector3 Vector2 CFrame Color3 BrickColor UDim UDim2 Enum NumberRange NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint TweenInfo PhysicalProperties Rect User DateTime InstanceHandle Random require Ray RaycastParams OverlapParams Region3 Region3int16 Vector3int16 Vector2int16 Axes Faces Font Content SharedTable CatalogSearchParams Path2DControlPoint FloatCurveKey RotationCurveKey ValueCurveKey getfenv setfenv settings UserSettings stats wait delay spawn elapsedTime version PathWaypoint DockWidgetPluginGuiInfo SecurityCapabilities PluginDrag CellId AdReward printidentity PluginManager ypcall ElapsedTime Stats Version Wait Delay Spawn Game Workspace utf8 _G shared ",
	services = { Enum = "none", },
	words = "  0 1 10 1030 11 16 2 200 204 212 213 214 215 216 222 223 224 225 226 230 3 4 5 6 7 8 9 A AcousticSimulationEnabled Activated AnchorPoint Anchored Animation AnimationController AnimationId Animator ApplyStrokeMode AspectType Asset AssetFetchStatus At Attachment AudioChannelLayout AudioChannelMixer AudioChannelSplitter AudioDeviceOutput AudioEcho AudioEmitter AudioFader AudioFilter AudioFilterType AudioInteractionGroup AudioLimiter AudioListener AudioPlayer AudioReverb AudioTextToSpeech AutomaticSize Back BackgroundColor3 BackgroundTransparency BillboardGui Bool Bottom BottomRight ButtonB ButtonX ButtonY CFrame Camera CameraMode CameraType CanvasGroup CaptureFocus CellPadding CellSize Center Clone Color3 Connection Console CornerRadius CurrentCamera DecayTime DelayTime DescendantAdded Destroy Destroying Disconnect DisplaySize Distance DominantAxis DryLevel E Edit Enabled Ended Enum Error EventInstance Fabric Feedback FillDirection FillDirectionMaxCells FilterType FindFirstChild FindFirstChildOfClass FireServer Floor FocusLost Font FontFace FontStyle FontWeight Frame Frequency Gain GetChildren GetFullName GetMixerTime GetPropertyChangedSignal GetService GetState Glass GothamBold GuiService HighCutFrequency HighShelf HorizontalAlignment Humanoid ImageButton ImageLabel Input InputAction InputActionLabel InputActionType InputBinding InputContext Instance IsA IsClient IsLoaded IsPlaying IsReady ItemLineAlignment KeyCode Layout LayoutOrder LeafyGrass Left LoadAnimation LoadAsync Loaded LocalPlayer LogService LoopRegion Looped Looping Luau Material MaxLevel MaxSize Model MouseBehavior Name NextInteger NextNumber NumberRange Off Ok On Output PaddingLeft PaddingRight Parent Part ParticleEmitter Peak Plaster Play PlaybackRegion PlaybackSpeed PlayerAdded PlayerGui PlayerScripts Players PointLight Position PreRender PreferredInput PreferredTextSize Pressed ProximityPromptExclusivity Q R RampTime Random Raycast RaycastParams RaycastResult Recording RelativeYY Release Released RemoteEvent ReplicatedStorage Report ResetOnSpawn RespectCanCollide Right Roblox RunService S ScaleType ScreenGui ScreenInsets ScrollBarInset ScrollingDirection ScrollingFrame SetAttribute SetDistanceAttenuation Size SizeConstraint Small SortOrder Sound SoundId SoundService Sounds SourceInstance SourceName Speed StartCorner StateChanged Stereo Stop Success Surround_7_1_4 T TargetInstance TargetName Terrain Text TextBox TextButton TextColor3 TextLabel TextScaled TextTruncate TimeLength TimePosition Top Touch Type UDim UDim2 UIAspectRatioConstraint UIButton UICorner UIFlexAlignment UIFlexItem UIFlexMode UIGradient UIGridLayout UIListLayout UIPadding UIPageLayout UIScale UISizeConstraint UIStroke UITableLayout UITextSizeConstraint UnreliableRemoteEvent UserInputService UserInputState UserInputType VRService Vector2 Vector3 Version Vertical VerticalAlignment Visible VoiceId Volume Wait WaitForChild Warn WetLevel Wire Wood WoodPlanks WorldCFrame WorldPosition X Y Z ZIndexBehavior action actions animation asset b block button category child class clone context count dt emitter error finish format frame from function gravity gui hit id index info input instance int into item keys layers left level line listener magnitude match max message mid min mode model module name names new next nil number ok old on once pad part parts pin pins play player power r recording remove right scope seconds service show side size sound source speed start status stop stopped string t table test text time to touch trace type value values volume weight wire workspace x y ",
	authority = { ["Workspace.AuthorityMode"] = "Server", ["Workspace.StreamingEnabled"] = "true", },
}
