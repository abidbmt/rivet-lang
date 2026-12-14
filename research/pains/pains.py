# The 40 pains of plan.md, each as patterns that find it in real code and in bug-fix commits.
#
# For each pain:
#   kind  "workaround": code that exists only because of the pain (a nil guard, a Maid, a retry loop)
#         "exposure":   code that carries the pain's risk (every FindFirstChild, every task.spawn)
#         "config":     lines of tool config files the pain makes every project write
#         None:         the pain leaves no code of its own; only its fixes are counted
#   luau  line patterns over Luau with comments removed (directives such as --!native are kept); "a!!b" counts a
#         line that matches a and not b; "@mark@a" counts only in a file with that mark (MARKS, below)
#   ts    the same over roblox-ts TypeScript, where the pain exists there too; [] where TypeScript answers it
#   path  if set, only files whose path matches count for luau and ts
#   not_repos  repositories whose own code is not a workaround for the pain (pain 31: the runtimes themselves)
#   raw   if set, the patterns run over the lines with their comments (pain 25: comments that say they work around
#         a circular require)
#   files path patterns: every non-blank line of a matching file counts (config, tests, scripts); a file over
#         2,000 lines is generated (definitions, lock files) and is left out
#   msg   pattern over a bug-fix commit's message (case is ignored)
#   diff  which evidence in a small fix's diff counts: "added" (an added line matches luau/ts),
#         "pairs:<name>" (a removed line and an added line differ in one telling way, see fixes.py),
#         "files" (the fix touches a matching file)
import re

# Names that appear in a game's UI code and nowhere else.
_GUI = (r'ScreenGui|Frame|TextLabel|TextButton|ImageLabel|ImageButton|TextBox|ScrollingFrame|UIListLayout|'
        r'UIGridLayout|UIPadding|UICorner|UIStroke|UIGradient|UIAspectRatioConstraint|UISizeConstraint|'
        r'UITextSizeConstraint|UIScale|ViewportFrame|CanvasGroup|BillboardGui|SurfaceGui|UIFlexItem|UIPageLayout')
_GUI_PROPS = (r'BackgroundColor3|BackgroundTransparency|TextColor3|TextSize|TextScaled|FontFace|AnchorPoint|'
              r'ImageColor3|ImageTransparency|LayoutOrder|BorderSizePixel|AutomaticSize|TextXAlignment|'
              r'TextYAlignment|TextWrapped|CornerRadius|TextStrokeTransparency|ScrollingDirection|CanvasSize')
_BUILTIN_LIB = r'math|table|string|bit32|buffer|vector|Vector3|Vector2|CFrame|Color3|UDim2|UDim|os|coroutine|debug|utf8|task'
_BUILTIN_FN = (r'pairs|ipairs|next|select|type|typeof|tostring|tonumber|setmetatable|getmetatable|rawget|rawset|'
               r'rawequal|rawlen|unpack|assert|error|pcall|xpcall')

PAINS = {
 1: dict(group='Writing code', short='Unexpected nil', kind='workaround',
    luau=[r'[=~]=\s*nil\b', r'\bnil\s*[=~]=',
          r'\bif\s+not\s+[\w.:\[\]"\']+\s+then\s+(return|continue|break|error)\b',
          r'\b([A-Za-z_]\w*)\s+and\s+\1\s*[.:\[]',                      # a and a.b
          r'^\s*(local\s+)?[\w.\[\]"\']+\s*=\s*[\w.\[\]"\':]+\s+or\s+',  # x = y or default
          r'\bassert\(\s*[\w.\[\]"\']+\s*[,)]'],                        # assert(x)
    ts=[r'[!=]==?\s*(undefined|null)\b', r'\b(undefined|null)\s*[!=]==?', r'\?\.', r'\?\?', r'\w!\.', r'\w!\)',
        r'\bif\s*\(\s*!\s*[\w.]+\s*\)\s*(return|continue|break|throw)\b'],
    msg=r'\b(nil|null|undefined|attempt to index|index(ing)? nil|nil (check|error|value)|is nil|was nil|not exist\w*|doesn\'?t exist|does not exist|missing (value|field))\b',
    diff='added'),
 2: dict(group='Writing code', short='Typo reads nil or makes a global', kind=None,
    luau=[], ts=[],
    msg=r'\b(typos?|misspel\w*|spelling|mis-?typed|undefined variable|unknown global|accidental(ly)? global|wrong variable( name)?|wrong (field|property|key) name|global variable)\b',
    diff='pairs:typo'),
 3: dict(group='Writing code', short='Types optional and unchecked at run time', kind='workaround',
    luau=[r'::\s*any\b', r'^\s*--!(nocheck|nonstrict)', r'::\s*never\b',
          r'\b(typeof|type)\(\s*[\w.\[\]"\']+\s*\)\s*[=~]=\s*["\']',
          r'\bassert\(\s*(typeof|type)\('],
    ts=[r'\bas\s+any\b', r'\bas\s+unknown\s+as\b', r'@ts-(ignore|expect-error|nocheck)', r'\btypeIs\(', r'\btypeOf\(', r'\bclassIs\('],
    msg=r'\b(types|typings?|typecheck\w*|type[- ]check\w*|type errors?|type annotations?|annotations|type solver|new solver|old solver|strict mode|--!strict|nocheck|nonstrict|casts?|typed)\b',
    diff='added'),
 4: dict(group='Writing code', short='No real enums or cases with data', kind='workaround',
    luau=[r'[=~]=\s*"[A-Za-z_][\w ]{0,40}"!!\b(typeof|type)\(|\.(Name|ClassName)\s*[=~]=|:IsA\(|\.KeyCode|\.UserInputType|\.Status|\.Changed',
          r'\btype\s+\w+\s*=\s*"[^"]*"\s*\|',
          r'^\s*\|\s*"[^"]*"\s*$',
          r'^\s*([A-Za-z_]\w*)\s*=\s*"\1"\s*,?\s*$'],
    ts=[r'[!=]==\s*"[A-Za-z_][\w ]{0,40}"!!\b(typeOf|typeIs|typeof)\b|\.(Name|ClassName)\s*[!=]==|\.IsA\(', r'\btype\s+\w+\s*=\s*"[^"]*"\s*\|', r'^\s*\|\s*"[^"]*"\s*;?\s*$'],
    msg=r'\b(missing case|unhandled (case|state|variant|kind)|exhaustive\w*|wrong state|invalid state|unknown (state|kind|variant)|state machine|string enums?|enum strings?|(misspelled|wrong|invalid) (state|mode|kind) (name|string))\b',
    diff='added'),
 5: dict(group='Writing code', short='Objects are metatable boilerplate; : versus .', kind='workaround',
    luau=[r'\bsetmetatable\(', r'\b__index\s*=', r'^\s*local\s+self\s*=', r'\bfunction\s+[\w.]+\.new\s*\(',
          r'\btypeof\(\s*setmetatable'],
    ts=[],
    msg=r'\b(metatables?|__index|called with (a )?(dot|period|colon)|(dot|period|colon) instead of (a )?(dot|period|colon)|self (is|was) nil|missing self|nil self|wrong self)\b|\. instead of :|: instead of \.',
    diff='pairs:dotcolon'),
 6: dict(group='Writing code', short='One table type; #t lies with holes', kind='workaround',
    luau=[r'\bnext\(\s*[\w.\[\]"\']+\s*\)\s*[=~]=\s*nil', r'\bnil\s*[=~]=\s*next\(',
          r'\bfor\s+_\w*\s*(,\s*_\w*)?\s+in\s+(pairs\()?[\w.\[\]"\']+\)?\s+do\s+[\w.]+\s*(\+=\s*1|=\s*[\w.]+\s*\+\s*1)',
          r'\btable\.find\(', r'\[[\w."\']+\]\s*=\s*true\b',
          r'\[\s*#\s*[\w.]+\s*\+\s*1\s*\]\s*='],
    ts=[],
    msg=r'\b((with|has|have|having|leaves?|leaving) holes|holes in (an |the )?(arrays?|lists?|tables?)|sparse( arrays?)?|ipairs|length of (a |the )?(table|array|list)|(table|array|list) length|nils? in (an |the )?(array|list|table)|mixed tables?)\b',
    diff='pairs:pairs'),
 7: dict(group='Writing code', short='One number type; whole numbers are floats', kind='workaround',
    luau=[r'\bmath\.(floor|round|ceil|modf)\(', r'//\s*1\b', r'%\s*1\b(?!\d)', r'\bbit32\.'],
    ts=[r'\bmath\.(floor|round|ceil|modf)\(', r'\bbit32\.', r'%\s*1\b(?!\d)'],
    msg=r'\b(rounding|round(ed|s)? (down|up|to)|math\.(floor|round|ceil)|floating[- ]point|float (error|precision|math|issue)s?|precision|integers?|integer overflow|nan|infinity|decimals?|division by zero|divide by zero)\b',
    diff='added'),
 8: dict(group='Writing code', short='Errors are plain text; pcall loses what went wrong', kind='workaround',
    luau=[r'\bx?pcall\(', r'\bif\s+not\s+(ok|success|succ|s|status|worked|suc|succeeded|passed)\s+then\b',
          r'(?<![.:\w])error\(', r'\bdebug\.traceback\(',
          r'\bwarn\(.*\b(err|error|e|msg|message|result|reason)\b'],
    ts=[r'\btry\s*\{', r'\bcatch\s*\(', r'\bthrow\s', r'\bo?pcall\(', r'\berror\('],
    msg=r'\b(error handling|handl(e|ing) (the )?errors?|pcall|xpcall|swallow\w*|silently|traceback|stack ?trace|unhandled (error|rejection|exception|promise)|errors? (are|were|was|is|being|get|got) (lost|ignored|hidden|swallowed|eaten|suppressed)|suppress\w* errors?)\b',
    diff='added'),
 9: dict(group='Writing code', short='About 200 locals and 255 registers per function', kind=None,
    luau=[], ts=[],
    msg=r'(too many local|out of (local )?registers|register limit|200 local|upvalue limit|too many upvalues|function (is )?too (big|large)|too many constants|constant limit|limit of 200)',
    diff=None),
 10: dict(group='Writing code', short='Generic code is awkward', kind='exposure',
    luau=[r'\bfunction\s*[\w.:]*\s*<\s*[A-Za-z_]', r'\btype\s+\w+\s*<', r'<<'],
    ts=[],
    msg=r'\bgenerics?\b',
    diff='added'),
 11: dict(group='Server, client and remotes', short='Remote handlers check what the client sends by hand', kind='workaround',
    luau=[r'@server_remote@(typeof|type)\(\s*[\w.\[\]"\']+\s*\)\s*[=~]=',
          r'@server_remote@\bif\s+not\s+[\w.]+\s+or\s+(typeof|type)\(',
          r'@t_lib@\bt\.(strict[iI]nterface|interface|number|string|boolean|table|instance|instanceIsA|instanceOf|integer|numberPositive|numberMin|numberMax|numberConstrained|optional|literal|union|array|map|keys|values|Vector3|CFrame|callback|tuple|strictArray|intersection|enum)\b'],
    ts=[r'@server_remote@\btypeIs\(', r'@server_remote@\btypeOf\(', r'@server_remote@\bclassIs\(',
        r'@t_lib@\bt\.(strictInterface|interface|number|string|boolean|table|instanceIsA|instanceOf|integer|optional|literal|union|array|map|Vector3|CFrame)\b'],
    msg=r'(\b(validat\w*|sanitiz\w*|sanity check\w*|type ?check\w*|type ?guards?|invalid|bad|malformed|unchecked)\b.*\b(remotes?|client|packets?|payloads?|network\w*|requests?|args? from)\b|\b(remotes?|client|packets?|payloads?|network\w*|requests?)\b.*\b(validat\w*|sanitiz\w*|sanity check\w*|type ?check\w*|type ?guards?|unchecked)\b|\bmalicious\b|client (can|could) send)',
    diff='added'),
 12: dict(group='Server, client and remotes', short='Remote names are strings', kind='workaround',
    luau=[r':(WaitForChild|FindFirstChild)\(\s*"[^"]*(Remote|Event|Function|RE|RF|Signal|Network|Packet)s?"',
          r'\b[Rr]emotes?\s*[.:]\s*(WaitForChild|FindFirstChild)\(\s*"',
          r'Instance\.new\(\s*"(Unreliable)?Remote(Event|Function)"',
          r':(FireServer|FireAllClients|InvokeServer)\(\s*"', r':(FireClient|InvokeClient)\(\s*[\w.]+\s*,\s*"',
          r'\bKnit\.(GetService|GetController)\(\s*"'],
    ts=[r'\.(WaitForChild|FindFirstChild)\(\s*"[^"]*(Remote|Event|Function|RE|RF|Signal|Network|Packet)s?"',
        r'new\s+Instance\(\s*"(Unreliable)?Remote(Event|Function)"',
        r'\.(FireServer|FireAllClients|InvokeServer)\(\s*"', r'\.(FireClient|InvokeClient)\(\s*[\w.]+\s*,\s*"'],
    msg=r'(\bremotes?\b|remote ?events?|remote ?functions?).*\b(names?|renam\w*|missing|not found|wrong|typo)\b|\b(renam\w*|wrong|missing)\b.*(\bremotes?\b|remote ?events?|remote ?functions?)',
    diff='pairs:string_remote'),
 13: dict(group='Server, client and remotes', short='Packing data into buffers by hand', kind='workaround',
    luau=[r'@net_file@\bbuffer\.(create|write\w*|read\w*|len|copy|fill|fromstring|tostring)\(', r'@net_file@\bstring\.(pack|unpack|packsize)\('],
    ts=[r'@net_file@\bbuffer\.(create|write\w*|read\w*|len|copy|fill|fromstring|tostring)\(', r'@net_file@\bstring\.(pack|unpack)\('],
    msg=r'\b(buffers?|packets?|bandwidth|bytes?|bit ?pack\w*|endian\w*|readu\d+|writeu\d+|readf\d+|writef\d+|serdes)\b',
    diff='added'),
 14: dict(group='Server, client and remotes', short='Server and client code mix', kind='workaround',
    luau=[r'\bIsServer\(\)', r'\bIsClient\(\)'],
    ts=[r'\bIsServer\(\)', r'\bIsClient\(\)'],
    msg=r'\b(called on the (client|server)|(client|server)[- ]only|only (runs|works|available|callable|exists) on the (client|server)|wrong side|isserver|isclient|(on|from) the (client|server) instead|running on the (client|server))\b',
    diff='added'),
 15: dict(group='Server, client and remotes', short='Shared code is duplicated or split', kind='workaround',
    luau=[], ts=[],   # counted by code.py as lines of files copied between a server and a client folder
    msg=r'\b(duplicat\w* (code|module|logic|function)|copy[- ]?past\w*|shared (code|module|folder)|both (the )?(client and server|server and client)|mov(e|ed|ing) (it |\w+ )?to shared|common module)\b',
    diff=None),
 16: dict(group='Server, client and remotes', short='Rate limits and anti-exploit checks again in every game', kind='workaround',
    luau=[r'\b([Cc]ooldown\w*|COOLDOWN\w*|[Dd]ebounce\w*|DEBOUNCE\w*|[Rr]ate_?[Ll]imit\w*|RATE_LIMIT\w*|[Aa]nti_?[Ee]xploit\w*|[Aa]nti_?[Cc]heat\w*|[Ee]xploit\w*|[Ss]anity\w*)'],
    ts=[r'\b([Cc]ooldown\w*|COOLDOWN\w*|[Dd]ebounce\w*|DEBOUNCE\w*|[Rr]ate_?[Ll]imit\w*|RATE_LIMIT\w*|[Aa]nti_?[Ee]xploit\w*|[Aa]nti_?[Cc]heat\w*|[Ee]xploit\w*|[Ss]anity\w*)'],
    msg=r'\b(exploit\w*|cheat\w*|hackers?|spam\w* (the )?(remotes?|requests?|clicks?|jumps?|buttons?|inputs?|events?)|(remote|request|click|jump|input|event) spam\w*|rate[- ]?limit\w*|debounce|cool ?downs?|anti[- ]?(cheat|exploit)|abus\w*|dup(e|ing|lication glitch))\b',
    diff='added'),
 17: dict(group='Waiting and lifetime', short='A call waits and the world changes', kind='workaround',
    luau=[r'\bIsDescendantOf\(\s*(game|workspace|Workspace|Players|players)\b', r'\.Parent\s*[=~]=\s*nil',
          r'\bnot\s+[\w.]+\.Parent\b', r'\bif\s+[\w.]+\.Parent\s+then', r'\brepeat\s+(task\.)?wait\(',
          r'\bwhile\s+not\s+.+\s+do\s+(task\.)?wait\('],
    ts=[r'\bIsDescendantOf\(\s*(game|Workspace|Players)\b', r'\.Parent\s*[!=]==?\s*undefined', r'!\s*[\w.]+\.Parent\b',
        r'\bwhile\s*\(\s*!.+\)\s*(task\.)?wait\('],
    msg=r'\b(race|races|race condition\w*|yield\w*|player (left|leav\w*|remov\w*|quit\w*)|left the game|leav(es|ing) (the game|early|before)|after (a |the )?wait\w*|timing|playerremoving|character (removed|died|respawn\w*|reset\w*)|respawn\w*|died|despawn\w*|destroyed (while|before|during)|not loaded|before (it |they |the \w+ )?load\w*|loaded yet)\b',
    diff='added'),
 18: dict(group='Waiting and lifetime', short='Connections, threads and parts leak', kind='workaround',
    luau=[r':Disconnect\(\)',
          r'\b([Mm]aid|[Jj]anitor|[Tt]rove|[Cc]leaner|_maid|_janitor|_trove|[Bb]in)\s*[.:]\s*(Add|GiveTask|Clean|Cleanup|Destroy|DoCleaning|Connect|Construct|AddPromise|LinkToInstance|Remove|Extend|add|giveTask|clean|destroy|connect|construct)\b',
          r'\b(Maid|Janitor|Trove)\.new\(', r'\btask\.cancel\(', r'\bcoroutine\.close\(',
          r'[cC]onnections?\s*\[[^\]]*\]\s*=', r'\btable\.insert\(\s*[\w.]*[cC]onnections\b', r'\bdoCleanup\('],
    ts=[r'\.Disconnect\(\)', r'\b(maid|janitor|trove|bin|cleaner)\s*\.\s*(Add|GiveTask|Cleanup|Destroy|add|clean|destroy|connect|construct)\b',
        r'new\s+(Maid|Janitor|Trove|Bin)\(', r'\btask\.cancel\('],
    msg=r'\b(leak\w*|disconnect\w*|not (being |getting )?(destroyed|cleaned( up)?|disconnected|garbage collected)|clean ?up (function|task|method|connections?|threads?)|maid|janitor|trove|dangling|lingering)\b',
    diff='added'),
 19: dict(group='Waiting and lifetime', short='WaitForChild waits forever; FindFirstChild chains', kind='exposure',
    luau=[r':(WaitForChild|FindFirstChild|FindFirstChildOfClass|FindFirstChildWhichIsA|FindFirstAncestor\w*|FindFirstDescendant)\('],
    ts=[r'\.(WaitForChild|FindFirstChild|FindFirstChildOfClass|FindFirstChildWhichIsA|FindFirstAncestor\w*|FindFirstDescendant)\('],
    msg=r'\b(waitforchild|findfirstchild\w*|infinite yield|wait(ing)? for (a )?child|not a valid member|could not find|couldn\'?t find|child not found|missing child)\b',
    diff='added'),
 20: dict(group='Waiting and lifetime', short='An error in a spawned thread is lost', kind='exposure',
    luau=[r'\btask\.(spawn|defer|delay)\(', r'\bcoroutine\.(wrap|create|resume)\(', r'(?<![.\w:])(spawn\(\s*function\b|delay\(\s*[\d.]+\s*,)'],
    ts=[r'\btask\.(spawn|defer|delay)\(', r'\bcoroutine\.(wrap|create|resume)\('],
    msg=r'\b(errors?|error handling|exceptions?|fail\w*|crash\w*)\b.*\b(threads?|coroutines?|task\.spawn|task\.defer|spawned|deferred)\b|\b(threads?|coroutines?|task\.spawn|task\.defer|spawned|deferred)\b.*\b(errors?|fail\w*|silent\w*|swallow\w*|lost|crash\w*)\b|\bsilently (fail\w*|error\w*)\b|\berrors? (was |were |being )?(lost|swallowed|hidden|ignored)\b|\bunhandled (promise|rejection)\b',
    diff='pairs:spawn_error'),
 21: dict(group='Saving data', short='Data stores need retries, budgets and session locks', kind='workaround',
    luau=[r'\b(DataStoreService|GetDataStore|GetOrderedDataStore|GetRequestBudgetForRequestType|DataStoreRequestType|ProfileService|ProfileStore|DataStore2|MemoryStoreService|LoadProfileAsync|StartSessionAsync)\b',
          r':(UpdateAsync|SetAsync|GetAsync|RemoveAsync|IncrementAsync|GetSortedAsync|ListKeysAsync)\(',
          r'@datastore_file@\b([Rr]etr(y|ies)\w*|RETR(Y|IES)\w*|[Aa]ttempts?|MAX_ATTEMPTS|[Bb]udget\w*|[Ss]ession_?[Ll]ock\w*|SESSION_LOCK\w*)\b'],
    ts=[r'\b(DataStoreService|GetDataStore|GetOrderedDataStore|GetRequestBudgetForRequestType|ProfileService|ProfileStore|LoadProfileAsync|StartSessionAsync)\b',
        r'\.(UpdateAsync|SetAsync|GetAsync|RemoveAsync|IncrementAsync)\(',
        r'@datastore_file@\b([Rr]etr(y|ies)\w*|RETR(Y|IES)\w*|[Aa]ttempts?|[Bb]udget\w*|[Ss]essionLock\w*)\b'],
    msg=r'\b(data ?stores?|datastore\w*|data loss|lost data|los(e|ing|t) (player )?(data|progress|saves?)|profileservice|profilestore|profiles? (not )?(load\w*|sav\w*|releas\w*|lock\w*)|session ?lock\w*|request budget|updateasync|setasync|getasync|player ?data|(data|save) wip(e|ed|ing)|sav(e|es|ing|ed) (the )?(player|data|progress|stats|inventory|leaderstats|coins|currency)|(not|wasn\'?t|isn\'?t) saving|failed to save|save fail\w*)\b',
    diff='added'),
 22: dict(group='Saving data', short="Changing a save's shape breaks old saves", kind='workaround',
    luau=[r'\b[mM]igrat\w*', r'@datastore_file@\b[Rr]econcile\w*', r'\b(DataVersion|dataVersion|DATA_VERSION|SchemaVersion|schemaVersion|SCHEMA_VERSION|formatVersion|FormatVersion|saveVersion|SaveVersion)\b'],
    ts=[r'\b[mM]igrat\w*', r'@datastore_file@\b[Rr]econcile\w*', r'\b(dataVersion|DATA_VERSION|schemaVersion|SCHEMA_VERSION|formatVersion)\b'],
    msg=r'\b(migrat\w* (of |for )?(the )?(old )?(data|saves?|profiles?|schema|player|keys?)|data migrations?|old (data|saves?|profiles?)|reconcil\w* (data|profiles?|templates?)|data version|save version|schema version|backwards?[- ]compat\w* (with )?(old )?(data|saves?)|legacy (data|saves?)|corrupt\w* (data|saves?|profiles?))\b',
    diff='added'),
 23: dict(group='Saving data', short="Vector3, CFrame and Instances can't be saved as they are", kind='workaround',
    luau=[r':GetComponents\(\)', r'@datastore_file@\b([sS]eriali[sz]\w*|[dD]eseriali[sz]\w*)', r'@datastore_file@:(JSONEncode|JSONDecode)\(',
          r'\b(Vector3|Vector2|CFrame)\.new\(\s*[\w.]+(\.x\b|\.X\s*,\s*[\w.]+\.Y\s*,\s*[\w.]+\.Z\s*\)|\[1\])',
          r'\bCFrame\.new\(\s*(table\.)?unpack\(', r'\bColor3\.(new|fromRGB)\(\s*[\w.]+(\.r\b|\.R\s*,|\[1\])',
          r'\{\s*[xX]\s*=\s*[\w.]+\.X\s*,\s*[yY]\s*=\s*[\w.]+\.Y'],
    ts=[r'\.GetComponents\(\)', r'@datastore_file@\b([sS]eriali[sz]\w*|[dD]eseriali[sz]\w*)', r'@datastore_file@\.(JSONEncode|JSONDecode)\(',
        r'\bnew\s+(Vector3|CFrame)\(\s*[\w.]+(\.x\b|\[0\])'],
    msg=r'\b(serializ\w*|deserializ\w*|json\w*|encod\w*|decod\w*)\b.*\b(sav\w*|stor(e|ed|ing)|data ?stores?|profiles?|persist\w*)\b|\b(sav\w*|stor(e|ed|ing)|data ?stores?|profiles?|persist\w*)\b.*\b(serializ\w*|deserializ\w*|json\w*|encod\w*|decod\w*)\b|\b(can\'?t|cannot|unable to) (be )?(stored?|saved?)\b|\bnot (be )?(saved|stored) (correctly|properly)\b',
    diff='added'),
 24: dict(group='Structure and scale', short='require paths and load order by hand; frameworks', kind='exposure',
    luau=[r'\brequire\(',
          r'\bKnit\.(CreateService|CreateController|Start|AddServices\w*|AddControllers\w*|OnStart)\b',
          r'\bfunction\s+[\w.]+[:.](KnitInit|KnitStart|Init|Start|OnStart|OnInit|init|start)\s*\(',
          r'^\s*for\s+.*:Get(Children|Descendants)\(\).*\bdo\b.*\brequire\('],
    ts=[r'@(Service|Controller|Component)\b', r'\b(OnStart|OnInit)\b', r'\bFlamework\.(addPaths|ignite|_addPaths)\b',
        r'\bDependency<', r'\bKnit\.(CreateService|CreateController|Start)\b'],
    msg=r'\b(require (path|order|error|call)s?|fix(ed|es)? (the )?requires?|requir(e|ing) (the |a )?modules?|module (paths?|load(ing)?|not found)|load(ing)? order|init(ialization)? order|start(up)? order|loader|bootstrap\w*|knitinit|knitstart|onstart|oninit|lifecycle|dependency injection)\b',
    diff='pairs:require'),
 25: dict(group='Structure and scale', short='Circular requires', kind='workaround',
    luau=[r'--.*\b([Cc]ircular|[Cc]yclic\w*|CIRCULAR|CYCLIC)\b', r'--.*\b(require|dependency|import|module) cycles?\b',
          r'\b[lL]azy_?[rR]equire\w*|\b[rR]equire_?[lL]azy\w*'],
    ts=[r'//.*\b([Cc]ircular|[Cc]yclic\w*)\b', r'//.*\b(import|dependency|module) cycles?\b'], raw=True,
    msg=r'\b(circular|cyclic\w*|cycles?|recursive require|require loop|cyclical)\b',
    diff=None),
 26: dict(group='Structure and scale', short='Attributes, names and tags are untyped strings', kind='workaround',
    luau=[r':(GetAttribute|SetAttribute|GetAttributeChangedSignal)\(\s*["\']',
          r':(GetTagged|HasTag|AddTag|RemoveTag|GetInstanceAddedSignal|GetInstanceRemovedSignal)\(\s*["\']',
          r'\bCollectionService:\w+\(\s*[\w.]+\s*,\s*["\']', r'\.Name\s*[=~]=\s*["\']'],
    ts=[r'\.(GetAttribute|SetAttribute|GetAttributeChangedSignal)\(\s*["\']',
        r'\.(GetTagged|HasTag|AddTag|RemoveTag|GetInstanceAddedSignal|GetInstanceRemovedSignal)\(\s*["\']',
        r'\bCollectionService\.\w+\(\s*[\w.]+\s*,\s*["\']', r'\.Name\s*[!=]==\s*["\']'],
    msg=r'\b(attributes?|collectionservice|tagged|(instance|part|model|object|child) names?|wrong name|named wrong)\b',
    diff='pairs:string_name'),
 27: dict(group='Structure and scale', short='Renaming in a big codebase is risky', kind=None,
    luau=[], ts=[],
    msg=r'\b(after (the |a )?(refactor\w*|renam\w*|restructur\w*|mov(e|ing))|broke(n)? (by|in|during|after) (the |a )?(refactor\w*|renam\w*)|renamed (field|property|function|method|variable|module|remote|event|key)s?|missed (a |some |the )?(renam\w*|refactor\w*|references?|uses?)|forgot (to )?(update|rename|change)|stale references?|old names?|leftover (references?|names?|uses?))\b',
    diff='pairs:rename'),
 28: dict(group='Testing and tooling', short='Testing means opening Studio; stand-ins are hard', kind='workaround',
    luau=[r'\b([Mm]ock|[Ff]ake|[Ss]tub)\w*', r'\b(TestEZ|TestBootstrap|runCLI|Jest\w*|jest\w*)\b'],
    ts=[r'\b([Mm]ock|[Ff]ake|[Ss]tub)\w*', r'\b(TestEZ|TestBootstrap|runCLI|[Jj]est)\b'],
    msg=r'\b(tests?|specs?|testing|testez|jest|flaky|mocks?|unit tests?|test cases?)\b',
    diff='files'),
 29: dict(group='Testing and tooling', short='Multiplayer bugs are hard to reproduce', kind=None,
    luau=[], ts=[],
    msg=r'\b(desync\w*|replicat\w*|multiplayer|other players?|all players|latency|ping|jitter\w*|network ?owner\w*|prediction|mispredict\w*|rollback|interpolat\w*|extrapolat\w*|rubber ?band\w*|out of sync|not in sync)\b',
    diff=None),
 30: dict(group='Testing and tooling', short='Tooling is a kit put together by hand', kind='config',
    luau=[], ts=[],
    files=r'(^|/)(selene\.toml|\.?stylua\.toml|\.styluaignore|aftman\.toml|foreman\.toml|rokit\.toml|\.luaurc|\.darklua\.json\w*|darklua\.json\w*|selene\.yml|[\w-]+\.selene\.ya?ml|\.vscode/settings\.json|\.eslintrc\w*|\.prettierrc\w*|eslint\.config\.\w+|biome\.json|\.lune/[\w./-]*lint[\w./-]*)$',
    msg=r'\b(selene|stylua|lint\w*|formatting|formatter|aftman|foreman|rokit|darklua|toolchain|luaurc|tooling|eslint|prettier)\b',
    diff='files'),
 31: dict(group='Testing and tooling', short='No good runtime off Roblox', kind='workaround',
    luau=[r'@lune_file@.', r'\brun-in-roblox\b'],
    ts=[], path=r'^(\.lune|lune|\.lute|lute|scripts?|tools?|ci|tasks)/',
    not_repos=('luau-lang_lute', 'filiptibell_lune', 'seal-runtime_seal', 'Scythe-Technology_zune'),
    msg=r'\b(lune|lute|zune|run-in-roblox|outside (of )?roblox|off roblox)\b',
    diff='files'),
 32: dict(group='Testing and tooling', short='No official language server', kind='config',
    luau=[], ts=[],
    files=r'(\.d\.luau|\.d\.lua|(^|/)\.vscode/settings\.json)$',
    msg=r'\b(luau-lsp|lsp|language server|intellisense|autocomplet\w*|sourcemaps?|definition files?|type definitions)\b',
    diff='files'),
 33: dict(group='Testing and tooling', short='No official sync tool that fits', kind='config',
    luau=[], ts=[],
    files=r'(^|/)[\w.-]*project\.json$',
    msg=r'\b(rojo|project\.json|argon|azul|studio sync|script sync|sync\w* (to|with|into) studio)\b',
    diff='files'),
 34: dict(group='Testing and tooling', short='No official package manager', kind='config',
    luau=[], ts=[],
    files=r'(^|/)(wally\.toml|pesde\.toml)$',
    msg=r'\b(wally|pesde|dependenc(y|ies)|deps|_index|lock ?file|npm|package\.json|packages? (path|index|require\w*|folder))\b',
    diff='files'),
 35: dict(group='Testing and tooling', short='No official build, test or CI command', kind='config',
    luau=[], ts=[],
    files=r'(^|/)(\.github/workflows/[\w.-]+\.ya?ml|Makefile|makefile|justfile|Justfile|build\.(sh|ps1|py|luau)|scripts?/[\w.-]+\.(sh|ps1|bat|py)|\.lune/[\w./-]*(build|release|publish|deploy|ci)[\w./-]*)$',
    msg=r'(\bci\b|\bworkflows?\b|github actions?|\bpipeline\b|\bbuild (fail\w*|errors?|scripts?|steps?|process)|\bfix(es|ed)? (the )?build\b|broken build|\bdeploy\w*|\bpublish\w* (script|workflow|step))',
    diff='files'),
 36: dict(group='Speed', short='Fast code means awkward rewrites', kind='workaround',
    luau=[r'^local\s+\w+\s*=\s*(' + _BUILTIN_LIB + r')\.\w+\s*$!!\.(zero|one|xAxis|yAxis|zAxis|identity|pi|huge)\s*$',
          r'^local\s+\w+\s*,\s*\w+.*=\s*(' + _BUILTIN_LIB + r')\.\w+\s*,',
          r'^local\s+\w+\s*=\s*(' + _BUILTIN_FN + r')\s*$'],
    ts=[],
    msg=r'\b(perf\b|performance|optimi[sz]\w*|faster|slow\w*|speed ?ups?|lag\w*|fps|frame ?rates?|frame ?drops?|stutter\w*|expensive|efficien\w*|cpu|hot ?path)\b',
    diff='added'),
 37: dict(group='Speed', short='Native code is opted into by hand', kind='workaround',
    luau=[r'^\s*--!native\b', r'@native\b'],
    ts=[],
    msg=r'\bnative (code(gen)?|luau|mode|attribute|codegen)\b|--!native|@native|\bcodegen\b.*\bnative\b',
    diff='added'),
 38: dict(group='Speed', short='Many small tables mean collector pauses', kind='workaround',
    luau=[r'\btable\.(clear|create)\(', r'[pP]ool\s*[:.]\s*(Get|Return|Release|Acquire|Take|Put|get|release|acquire|take|put|return)\w*\(',
          r'\b(Object|Part|Instance|Table|Thread|Bullet|Projectile|Effect)Pool\b|\bPartCache\b|\b(get|take|return|release)(From|To)?Pool\b',
          r'\b[rR]ecycl\w*', r'\b[fF]ree_?[lL]ist\b'],
    ts=[r'\btable\.(clear|create)\(', r'[pP]ool\s*\.\s*(get|release|acquire|take|put|return|Get|Release|Acquire)\w*\(',
        r'\b(Object|Part|Instance|Table|Thread|Bullet|Projectile|Effect)Pool\b|\bPartCache\b', r'\b[rR]ecycl\w*'],
    msg=r'\b(gc|garbage( collect\w*)?|collector|allocations? (per|each|every) (frame|step|tick|call)|(table|object|instance|part) pool\w*|pool(ed|ing)? (tables?|objects?|instances?|parts?)|recycl\w*|churn|gc (pause|spike|pressure)\w*)\b',
    diff='added'),
 39: dict(group='Speed', short='Slow code is invisible until profiled', kind='workaround',
    luau=[r'\bdebug\.(profilebegin|profileend|setmemorycategory|resetmemorycategory)\(', r'\b[bB]enchmark\w*',
          r'\bos\.clock\(\)\s*-\s*(start\w*|t0|t1|begin\w*|began|before|s|st|clock\w*|time\w*|now)\b', r'\(\s*os\.clock\(\)\s*-\s*\w+\s*\)\s*\*\s*1000'],
    ts=[r'\bdebug\.(profilebegin|profileend|setmemorycategory)\(', r'\b[bB]enchmark\w*',
        r'\bos\.clock\(\)\s*-\s*(start\w*|t0|t1|begin\w*|before|s|now)\b'],
    msg=r'\b(profil(er|ing|ed)|microprofil\w*|benchmark\w*|bottlenecks?|spikes?|hitch\w*)\b',
    diff='added'),
 40: dict(group='Screens', short='Interface code by hand; screen kept in step by hand', kind='workaround',
    luau=[r'Instance\.new\(\s*"(' + _GUI + r')"', r'\bUDim2\.(new|fromScale|fromOffset)\(', r'\bUDim\.new\(',
          r'\.(' + _GUI_PROPS + r')\s*=', r'\.(Text|Visible)\s*=',
          r'\b(Roact|React|e)\.createElement\(', r'\bcreateElement\(', r'\bNew\s*"', r'\bNew\s*\(\s*"', r'\bFusion\.New\b',
          r'\bcreate\s*"[A-Z]', r'\b[Vv]ide\.create\b', r'\bIris\.\w+\(', r'\[(Children|OnEvent|OnChange|Out|Ref)\b',
          r'\bscope:(Value|Computed|New|Spring|Tween|ForPairs|ForValues|ForKeys|Hydrate|Observer)\(',
          r'\b(useState|useEffect|useBinding|useMemo|useSelector|useCallback|useRef|joinBindings)\b'],
    ts=[r'<(' + _GUI.lower() + r')\b', r'\bnew\s+UDim2\(|\bUDim2\.(fromScale|fromOffset)\(', r'\.(' + _GUI_PROPS + r')\s*=',
        r'\b(useState|useEffect|useBinding|useMemo|useSelector|useCallback|useRef|useMotion|useEventListener)\b',
        r'\b(Roact|React)\.createElement\(', r'new\s+Instance\(\s*"(' + _GUI + r')"'],
    msg=r'\b(ui|uis|gui|guis|hud|buttons?|menus?|layouts?|labels?|screens?|scrollingframe|viewport\w*|roact|react|fusion|vide|iris|interface|tooltips?|text ?(size|labels?|buttons?|box(es)?)|leaderboards?|notifications?|popups?)\b',
    diff='added'),
}

# A bug-fix commit: its first line says it fixes something. "prefix", "suffix" and "fixture" are not fixes.
FIX = re.compile(r'\b(fix(es|ed|ing)?|bug ?fix(es)?|bugs?|hot ?fix(es)?|patch(es|ed)?|crash(es|ed|ing)?|resolve[sd]? (#\d+|issues?|bugs?|errors?|crash\w*)|broken|regression)\b', re.I)
BOT = re.compile(r'\[bot\]|dependabot|renovate|github-actions|semantic-release|greenkeeper|snyk-bot|allcontributors', re.I)

# Files that hold code, tests, and the server or client side of a game.
TEST_PATH = re.compile(r'(^|[/._-])([Tt]ests?|TESTS?|[Tt]esting|[Tt]est[eE][zZ]|__tests__|[Ss]pecs?|[Bb]ench(es|marks?)?|e2e)(?![a-z])')
SERVER_PATH = re.compile(r'(^|/)(server\w*|serverscriptservice|serverstorage)(/|\.)', re.I)
CLIENT_PATH = re.compile(r'(^|/)(client\w*|starterplayer\w*|startergui|startercharacter\w*|replicatedfirst|starterpack|player)(/|\.)', re.I)
SKIP_DIRS = {'.git', 'node_modules', '_Index', 'vendor', 'vendors', 'Vendor', '.pesde', 'roblox_packages', 'luau_packages',
             'lune_packages', 'dist', 'out', 'build', 'include', 'Packages', 'DevPackages', 'ServerPackages'}


def compiled():
    """Each pain's patterns, compiled. A pattern that starts with @name@ counts only in a file with that mark."""
    out = {}
    for n, p in PAINS.items():
        c = {}
        for lang in ('luau', 'ts'):
            lst = []
            for pat in p[lang]:
                m = re.match(r'@(\w+)@', pat)
                mark, body = (m.group(1), pat[m.end():]) if m else (None, pat)
                body, _, excl = body.partition('!!')
                lst.append((mark, re.compile(body, re.M), re.compile(excl) if excl else None))
            c[lang] = lst
        c['msg'] = re.compile(p['msg'], re.I)
        c['files'] = re.compile(p['files']) if p.get('files') else None
        out[n] = c
    return out


# File marks: which patterns a file allows.
MARKS = {
    'server_remote': (re.compile(r'OnServerEvent|OnServerInvoke|\.connect\(\s*\(\s*player|\.OnServerEvent'), 'any'),
    'datastore_file': (re.compile(r'DataStoreService|GetDataStore|UpdateAsync|SetAsync|ProfileStore|ProfileService'), 'any'),
    'lune_file': (re.compile(r'require\(\s*["\']@(lune|lute|std|zune)/|from\s+["\']@lune/'), 'any'),
    't_lib': (re.compile(r'\blocal\s+t\s*=\s*(require\(|\{\s*\}|\{\s*$)|\bt\s*=\s*require\(|import\s*\{[^}]*\bt\b[^}]*\}\s*from\s*["\']@rbxts/t["\']', re.M), 'any'),
    'net_file': (re.compile(r'RemoteEvent|RemoteFunction|FireServer|FireClient|FireAllClients|OnServerEvent|OnClientEvent|InvokeServer|Unreliable|[Pp]acket|[Ss]er[Dd]es|[Ss]eriali[sz]|[Rr]eplicat|DataStore|MessagingService|MemoryStore'), 'any'),
}


def marks_of(text):
    return {name for name, (rx, _) in MARKS.items() if rx.search(text)}
