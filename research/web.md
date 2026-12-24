# Web services: every library in the collection for pain 53

Read on 2026-12-15. Pain 53: "Web services are called through `HttpService`: a budget of requests, untyped answers, and keys handled by hand" ([plan.md](../plan.md), rank 55 in [pains/ranking.md](pains/ranking.md)). Rivet has no web form yet. A game calls Roblox's `HttpService.RequestAsync` with a `[string: any]` map and reads the answer field by field with `as?`. This note reads every library in the collection that sends requests from a game server, runs each on the same scripted answers, and asks what Rivet should take.

The answer first:

- **Games hardly call web services, and when they do the key is in the code.** 3 of the 25 games send requests (8 lines), and none keeps a key in Roblox's secrets store. Zombie Strike posts to three webhook addresses that were written in its code and replaced by `"CENSORED URL"` before it was published; Vesteria writes its analytics keys out. The requests are in tools and libraries: 69 projects, 12 of them Studio plugins talking to a program on the same computer.
- **Roblox already refuses some slips before sending.** On the test place it refused a GET with a body, a header holding a number, an address the whole of which was URL-encoded, and an Open Cloud key written as text: `Header "x-api-key" must have its value be a secret for Roblox resources!`. A Secret prints as `Secret(name)`, so `"Bearer {key}"` sends that text.
- **No library does the whole job.** On the same 11 answers, only Roblox's own advice written by hand and Alloy's Net try again after a 429, a 503, a spent budget and a timeout. Trello tries again too, but stops on a header in capitals. 9 of the 12 versions that fetch give the text `"12"` where the coins should be a number; Roblox's advice by hand, requestly and Rivet's `as? int` stop it. Three versions can't fetch at all: @rbxts/fetch URL-encodes the whole address, http-queue refuses a Secret in a header, and ratplier's http never answers.
- **Checkers miss most slips.** Of the same 8 slips, Rivet stops 3 (one only because the cast isn't built), TypeScript 3, luau-lsp 2. None stops `"Bearer {key}"`, a GET with a body or a key written in the code, and Rivet doesn't stop a request from a client.
- **A request costs little beside its wait.** On Roblox, one request to an answer that comes at once costs 3.8 µs by hand and 4.1 µs in Rivet; the libraries cost 6.3 to 64 µs. Reading and checking the answer costs 1.4 to 1.9 µs by hand and in Rivet, beside 1.4 µs to decode it; requestly's check costs 3.0 µs.
- **Rivet takes four asks:** a `web` struct for each service, its answers read into structs checked all the way in; Roblox's advice built in (tries again with its waits, a budget per server); keys only from Roblox's secrets, with a Secret in text or a body an error; and a request from a client an error.

How it was measured. The counts come from [scripts/web.py](scripts/web.py), run over the collection's clones (output in `research/out/web.tsv` and `research/out/web-hosts.tsv`): code that is not a test, a fixture, a type file or a package folder, with comments taken out. The bug fixes are the 23 that [pains/fixes.py](pains/fixes.py) matched to pain 53 ([pains/out/fix-samples.json](pains/out/fix-samples.json)), each read. The slips and costs are [bench/web.sh](bench/web.sh): what Rivet's compiler, TypeScript 5.5.3 with @rbxts/types 1.0.965, and luau-lsp 1.71.0 (strict, with Roblox's types from luau-lsp af698a2, 2026-12-13) say of the same slips, then [bench/web.luau](bench/web.luau) with each version in [bench/web/](bench/web/), off Roblox and in Luau execution tasks on the test place ([bench/web.out](bench/web.out)). Every version asks a stand-in web service ([bench/web/standin.luau](bench/web/standin.luau), marked STAND-IN) for a player's coins with a key from `GetSecret`; no request leaves the machine or the task. The stand-in checks a request as Roblox does before sending (below), and its clock is virtual, so a wait of 300 s takes none. Costs are one call of each, 10,000 at a time, the middle of 5 rounds. Roblox's words are from creator-docs f1ece7c (2026-12-12): `cloud-services/http-service.md`, `cloud-services/secrets.md`, `reference/engine/classes/HttpService.yaml`, `reference/engine/datatypes/Secret.yaml`.

## What Roblox says

From creator-docs f1ece7c:

- `HttpService` sends requests "from experience servers". `RequestAsync` takes `Url`, `Method`, `Headers`, `Body`, `Compress` and `Timeout`, and gives `Success` (a 2xx), `StatusCode`, `StatusMessage`, `Headers` and `Body`. It raises on a timeout or a refused request. `User-Agent` and `Roblox-Id` can't be set: Roblox sends the place's id.
- The budget is 500 requests a minute for each server, and a separate 2,500 a minute for Open Cloud. Going past Open Cloud's "can cause request-sending methods to stall for around 30 seconds", and a call may fail with `Number of Open Cloud requests exceeded limit`.
- The advice ("Best practices"): wrap requests in `pcall`, "strictly validate and sanitize all received data from external APIs", and after a recoverable error try again with exponential backoff: "wait for two seconds, then four, eights". HTTP/2 "requires all header names to be sent in lowercase".
- Secrets (`secrets.md`): up to 500 for each game, each up to 1,024 characters and tied to a domain. `GetSecret` gives a `Secret`, which `print` shows as `Secret(name)`; `AddPrefix` and `AddSuffix` make a new one. "You can't include secrets in the HTTP request body, only the URL and headers." In a local playtest and on a client, `GetSecret` fails with `Can't find secret with given key`.
- Streams (`CreateWebStreamClient`, for server-sent events and WebSockets) are "available in Studio only", four at a time. A live server has none, which answers the WebSocket asks the ranking counted (DevForum 239808 and 20769).
- Recent changes ([platform/sweep/networking-data-services.md](../platform/sweep/networking-data-services.md)): `JSONEncode` and `JSONDecode` change how they treat inf, NaN and nulls from 10 March 2026 (announced 2026-02-17); HTTP/2 (2025-08-15); Open Cloud through `HttpService` without a proxy (2025-05-19), with its own 2,500 a minute (release notes 700); the `Secret` type (release notes 595).

What Roblox does, asked on the test place (`web.out`, "Roblox itself"). Each request below is refused before it is sent, so none reached a server:

| Asked | Roblox |
|---|---|
| `RequestAsync` or `GetAsync` to Open Cloud, no key | stops: `Header "x-api-key" must be provided for Roblox resources!` |
| `RequestAsync` to Open Cloud, the key as text | stops: `Header "x-api-key" must have its value be a secret for Roblox resources!` |
| a GET with a body | stops: `Invalid request options, Body should be empty for 'GET' or 'HEAD' method` |
| a header holding a number | stops: `Header x-api-key must have its value be a string or secret!` |
| `http://` to Roblox, or `www.roblox.com` | stops: `HttpService is not allowed to access that Roblox resource` |
| the whole address URL-encoded | stops: `URL must be http` |
| `JSONDecode` of `null`, of `12`, of `{"coins":"12"}` | `nil`, `12`, and coins that are a `string` |
| `JSONDecode` of an empty body, of HTML | stops: `Can't parse JSON` |
| `GetSecret` of a name the place has none of | stops: `Can't find secret with given key` |

So Roblox checks the shape of a request as it runs, and Open Cloud keys must be Secrets. It does not check what comes back: a field whose type changed decodes without a word.

## The collection

`web.py` over every project (games are the 25 that [pains/kinds.tsv](pains/kinds.tsv) calls games):

| Lines | All projects | Games |
|---|---|---|
| a request: `RequestAsync`, or `GetAsync`/`PostAsync` on HttpService | 162 in 69 | 8 in 3 |
| ...to this computer, `localhost` or `127.0.0.1` | 30 in 12 | 0 |
| a secret, `GetSecret` | 8 in 6 | 0 |
| a key written in the code | 4 in 2 | 3 in 1 |
| a key put in a header by hand | 66 in 19 | 4 in 2 |
| a key made text, `"Bearer " ..` | 13 in 8 | 0 |
| an answer decoded | 97 in 48 | 3 in 3 |
| an answer cast to a type, unchecked | 18 in 12 | 1 in 1 |
| a status read | 209 in 50 | 2 in 1 |
| a retry | 253 in 19 | 0 |
| a budget: 429, `Retry-After`, a rate limit | 46 in 10 | 0 |
| a web library required, outside it | 5 in 3 | 2 in 2 |

Who sends: tools (23 projects, 79 requests), libraries (38, 63), games (3, 8), frameworks (2, 4). The hosts written out: `127.0.0.1` in 8 projects, `api.github.com` in 6, `raw.githubusercontent.com` in 5, `localhost` in 3, `api.gameanalytics.com` and `api.openai.com` in 2 each, then Google's Firestore, LogSnag, Google Sheets and others in one each. No file that sends a request names a roblox.com host. The ranking's note that pain 53 is "mostly tools that call Roblox's own web API" ([pains/new-pains.md](pains/new-pains.md)) is corrected here: they call GitHub and programs on the same computer.

The games: Zombie Strike (MPL-2.0, 2020) posts feedback, error logs and cheat reports to addresses that read `"CENSORED URL"` in the published code ([SendFeedback.server.lua L6](https://github.com/Kampfkarren/zombie-strike/blob/9a3497e/src/hub/ServerScriptService/SendFeedback.server.lua#L6)): the addresses lived in the code, and were cut out by hand. Miner's Haven and Vesteria (berezaa, 2019 and 2020) each carry a copy of GameAnalytics' SDK, and Vesteria writes its GameAnalytics keys out, in two files. Vesteria also checks a code with a `GetAsync` whose address joins the player's id and the code by hand. The 6 projects that use `GetSecret` are libraries and tools (Nevermore, dgxo's Webhook, tracy-luau, rbxts-jev, Jexplorer, tree-sitter-luau); no game.

The bug fixes. [pains/fixes.py](pains/fixes.py) matched 23 fixes to pain 53 (12 by their diff, 11 by their message). Read one by one, 8 are the pain:

- rbxsync ea3593eba8 (2026-07-02), "pace extraction posts under the HttpService request limit": a token bucket written by hand, 7 a second, "~420/min, leaving headroom".
- roblox-http-queue f493f6db89 (2020-05-02): a GET sent with a body; the fix sends `nil` for GET and HEAD. The same fix makes a failure give its status message, not the response table.
- instar 05dae83b1d (2026-10-26), "accept Secret-valued HTTP request URLs": its types said `Url: string`.
- Tripwire bd96fd30a6 (2026-06-29): requests sent from a client, "client can't use HttpService"; the fix relays them through the server.
- api-dump-fetcher c2f4eb8831 (2025-03-04): GitHub's page addresses fetched HTML where JSON was meant; the fix asks `raw.githubusercontent.com`.
- rbxts-sheetvalues 30e2585ab7 (2021-04-09), "Fix critical URL typo": `%headers` for `&headers` in an address built with `string.format`.
- RBXTS-trello fc5278f1a9 (2019-01-31): `?text=` added to an address that already had a `?`, and the text not encoded.
- Roblox-Supabase a1ce2e6c7a (2026-01-26): the base address added to itself in the insert's path.

The other 15 touch a line with `HttpService` while fixing something else, or fix a CI secret or a Discord library that runs outside Roblox.

## The libraries

Every library the collection holds that sends requests for a game, including the 19 the sort put under pain 53 ([pains/new/projects.tsv](pains/new/projects.tsv)), and the @rbxts packages on npm that do it. Fifteen versions are on the bench, each written as its README writes it; the rest talk to one service in its own shape, or run outside Roblox, and are read.

| Library | What it is | The key | The answer | Tries again |
|---|---|---|---|---|
| Nevermore's HttpPromise | a promise around `RequestAsync`; `json()` decodes | a header, `string \| Secret` | `any`; a failure rejects with the response table | no |
| red-blox's Fetch | a Future around `RequestAsync`; `Json()` decodes in `pcall` | headers typed `string`, so a Secret is a type error | `any` | no |
| ratplier's http | a wrapper with its own promises | headers typed `string` | `any`, `convertJson` | no |
| requestly | requests checked against a GreenTea shape, made from a sample or a type | a header, `string \| Secret` | checked: a wrong answer warns and comes back with `success = false` | no |
| http-queue (@rbxts/http-queue) | a queue, 10 at a time, that waits on `Retry-After` | headers checked by `t` as strings: a Secret stops | `any` | on a 429, and 30 s on "Number of requests exceeded limit" |
| @rbxts/fetch | `fetch` as in a browser | a header | `json()` as `object` | no |
| @rbxts/fetch-patched | @rbxts/fetch with its address encoding taken out | a header | as @rbxts/fetch | no |
| @rbxts/tool_pack's `HttpTools` | `FetchJSONFromLink<T>`, a GET | no headers | cast to `T` | no |
| Alloy's Net (Alloy's std) | a builder: `Net.get(url):header(...):retries(3):send_json()`, a Future of a Result, typed error kinds | headers typed `string`; `bearer(token)` joins text | `any`; Alloy's `@derive(Deserialize)` copies fields unchecked | on 429, 502, 503, 504, a lost connection, a timeout, the budget: 0.5 s doubling, or `Retry-After` up to 30 s |
| PlayFab SDK (@rbxts/playfab) | generated from PlayFab's API, a type for each call | `secretKey: string` | typed, unchecked; a failure raises the response table | no |
| Roblox-Supabase | a query builder typed by the database | `anonKey`, a Secret in its npm types | typed by the database, unchecked | no |
| RBXTS-trello | a Trello wrapper; its README says "NONFUNCTIONAL WIP" | key and token in the query string | text, or decoded when the type is JSON | up to 30 times, every 0.5 s |
| dgxo's Webhook | Discord webhooks | the address from `GetSecret` | none | once on a 429, up to 10 s |
| @rbxts/discord-webhook | Discord webhooks | the address, `string` | `{ success, result, error }` | no |
| SimpleDiscord | Discord webhooks; a README with no code | | | |
| GameAnalytics SDK (@rbxts/gameanalytics) | events posted in batches | `secretKey: string`, used to sign each body | | no; on a wrong key it warns the secret key itself |
| Metrik's SDK | a logging service's client | the project id as `x-api-key` | | no; sends a JSON body on a GET |
| openai.luau | OpenAI's API | a Secret with `AddPrefix("Bearer ")` in one path, `"Bearer " .. key` in another | `any` | no |
| rofirestore (@rbxts/rofirestore) | Firestore from a game | an email and password in a body; the API key through `tostring` | `any` | no |
| @rbxts/firestore, @rbxts/firebase, @rbxts/firebase-rtdb | Firebase and Firestore | a token from the developer's own server; `?auth=` in the address | `any` | no |
| ClanLabs, Clanware's Justice, LogSnag | one service's API each | a token, `string` | `any`; `assert` on the status | no |
| simpoll | long polling through `PostAsync` | | an error text, a raw body or a decoded one | no |
| HttpStore (KashTheKing) | a key-value store over HTTP | `Bearer {token}` | `any` | no |
| roblimp | Roblox's web API, generated; runs in Lune | | typed Results, unchecked | no |
| neturl, jwt-luau (@rbxts/jwt) | addresses and query strings; signed tokens | | | |
| red-blox's Ratelimit | a fixed window that answers `false` when spent | | | |

What the designs share: the key is a string in every typed API but Nevermore's, requestly's, Supabase's, dgxo's Webhook's and openai.luau's; the answer is `any` or a cast in all but requestly's; and only http-queue, Alloy's Net, Trello and dgxo's Webhook try again. None keeps the server's budget before sending, as rbxsync's fix does by hand.

## On the same answers

Each version asked the stand-in for `/ok` and ten other answers (`web.out`, the `probe` lines). "Gives" is what came back as the coins; the 2 s waits are virtual.

| | a 200 | a 404 | a 429, then a 200 | a 503, then a 200 | HTML | coins as `"12"` | a 201, empty | a spent budget or a timeout, then a 200 |
|---|---|---|---|---|---|---|---|---|
| by hand, Roblox's sample | 12 | stops | stops | stops | stops | gives `"12"` | stops | stops |
| by hand, Roblox's advice | 12 | stops | 12 after 2 s | 12 after 2 s | stops | stops | stops | 12 after 2 s |
| Rivet today | 12 | stops | stops | stops | stops | stops | stops | stops |
| HttpPromise | 12 | stops: `table: 0x...` | stops: `table: 0x...` | stops: `table: 0x...` | stops | gives `"12"` | stops | stops |
| Fetch | 12 | stops | stops | stops | stops | gives `"12"` | stops | stops |
| http | waits forever | waits forever | waits forever | waits forever | waits forever | waits forever | waits forever | waits forever |
| requestly | 12 | stops | stops | stops | stops | stops | stops | stops |
| http-queue | stops before sending: `string expected, got Secret` | | | | | | | |
| @rbxts/fetch | stops before sending: `URL must be http` | | | | | | | |
| @rbxts/fetch-patched | 12 | stops | stops | stops | stops | gives `"12"` | stops | stops |
| tool_pack | 12 | stops | stops | stops | stops | gives `"12"` | stops | stops |
| Alloy's Net | 12 | stops | 12 after 2 s | 12 after 0.5 s | stops | gives `"12"` | stops | 12 after 0.5 s |
| PlayFab | 12 | stops: `table: 0x...` | stops: `table: 0x...` | stops: `table: 0x...` | stops | gives `"12"` | stops: `table: 0x...` | stops |
| Supabase | 12 | stops | stops | stops | stops | gives `"12"` | stops: ``invalid argument #1 to 'split'`` | stops |
| Trello | 12 | gives `nil` | 12 after 0.5 s; stops on `Retry-After` in capitals | 12 after 0.5 s | gives the HTML | gives `"12"` | stops | 12 after 0.5 s |

The 429 came twice, once as HTTP/2 writes its header (`retry-after: 2`) and once as HTTP/1.1 does (`Retry-After: 2`). Roblox's advice and Alloy's Net waited 2 s for both. Trello reads `Headers["content-type"]:sub(1, 16)`, which stops when the header comes in capitals. ratplier's http sent `GET http://svc.test/ok`, an address it rewrote from https, and its `await` never resumed: still waiting after 300 s. PlayFab's answers came in the envelope PlayFab's servers write (`{"code": 200, "data": ...}`). On a spent budget Roblox stalls about 30 s, so Alloy's 0.5 s and Trello's 0.5 s would meet the same stop; the stand-in answers at once.

Every version that sent put the Secret in the `x-api-key` header, or PlayFab's `X-SecretKey`, or Supabase's `apikey`, as asked, but two. tool_pack sends no headers at all. Trello joins its key and token into the address as text, which a Secret refuses, so its version sent none.

## What each checker says

The same slips, each beside the bench's own code (`web.out`, first part):

| Slip | On Roblox | Rivet | TypeScript | luau-lsp |
|---|---|---|---|---|
| `"Bearer " + key`, a Secret joined to text | not tried (the test place has no secret); Roblox's types give a Secret no `..` | stops: `` `+` joins two strings or adds two numbers, and these are string and Secret `` | says nothing; roblox-ts writes `tostring` | stops: `Operator '..' could not be applied to operands of types string and Secret` |
| `"Bearer {key}"`, a Secret in a string | sends `Bearer Secret(bank_key)` | says nothing | says nothing | says nothing |
| a Secret as a request's body | refused, by the docs | says nothing | stops: `Type 'Secret' is not assignable to type 'string'` | stops: `Expected this to be 'string?', but got 'Secret'` |
| a header holding a number | stops, as above | says nothing | stops: `Type 'number' is not assignable to type 'string \| Secret'` | says nothing |
| a GET with a body | stops, as above | says nothing | says nothing | says nothing |
| a field misspelt on the decoded answer | `nil`, then a stop at `+ 1` | stops: ``any has no field `coinz` `` | stops: `Object is of type 'unknown'` | says nothing |
| the answer cast to a type | runs, unchecked | stops: `` `as` between types that aren't a type of their own is planned `` | says nothing | says nothing |
| a key written in the code | sent to any host but Roblox's, and kept in every copy of the code | says nothing | says nothing | says nothing |
| a request from a client (Rivet only) | refused: requests go from servers, as Tripwire's fix found | says nothing | | |

Rivet stops the cast only because it isn't built; `as?` from `any` gives an int, a string, a list or a map, never a struct (`error[wrong-type]`), so Rivet's version reads the coins with `as? int`.

## What it costs

One request to an answer that comes at once (the call, the stand-in's checks, the decode and the read), and one answer decoded and read, in µs, from `web.out`; on Roblox in two Luau execution tasks, half the versions each, since all in one came near a task's time limit. A version that waits a frame (http) or stops before sending (http-queue, @rbxts/fetch) has no cost.

| Version | Request, -O2 | native | on Roblox | Answer read and checked, -O2 | native | on Roblox |
|---|---|---|---|---|---|---|
| decode alone | | | | 3.08 | 3.10 | 1.40 |
| by hand, Roblox's sample | 6.00 | 5.11 | 3.78 | 4.09 | 3.19 | 1.41 |
| by hand, Roblox's advice | 7.11 | 7.86 | 3.62 | 4.46 | 3.98 | 1.88 |
| Rivet | 6.95 | 8.44 | 4.05 | 4.57 | 5.46 | 1.53 |
| tool_pack | 8.82 | 10.54 | 6.26 | | | |
| PlayFab | 23.23 | 19.87 | 6.68 | | | |
| Fetch | 11.03 | 9.06 | 7.65 | | | |
| requestly | 13.67 | 10.04 | 7.97 | 7.44 | 7.54 | 3.04 |
| Trello | 11.37 | 6.51 | 10.85 | | | |
| HttpPromise | 11.72 | 11.06 | 12.28 | | | |
| Supabase | 26.60 | 20.13 | 20.53 | | | |
| Alloy's Net | 30.87 | 32.02 | 29.76 | 6.06 | 6.44 | 2.11 |
| @rbxts/fetch-patched | 62.68 | 58.57 | 64.20 | | | |

The timer is noisy here: run again on 2026-12-15, by hand's request off Roblox took 4.5 to 6.0 µs and PlayFab's 13 to 23, and on Roblox, from one task to the next, PlayFab's took 6.7 to 9.1 µs and Alloy's 23 to 30. Only gaps past that count: by hand and Rivet are level, and on Roblox every library costs more. Trello warns on every GET (`not Method == "GET"` in its code), which costs more on Roblox than off it. A real request waits for the network, many milliseconds, so none of these costs is felt; what is felt is a wrong answer read as right, and a 429 that stops the code.

## What Rivet takes

**Missing:** a web form. Today Rivet writes a request as Luau does, with maps of `any`, and reads the answer a field at a time ([bench/web.rivet](bench/web.rivet)):

```rivet
pub fn coins_at(url: string, key: Secret) -> int {
    let headers: [string: any] = ["x-api-key": key]

    let options: [string: any] = [
        "Url": url,
        "Headers": headers,
    ]

    let answer = match catch await HttpService.RequestAsync(options) {
        Ok(got) => got
        Err(message) => error(message)
    }

    let fields = answer as? [string: any] ?? error("no answer")
    let status = fields["StatusCode"] as? int ?? 0

    if status < 200 or status > 299 {
        error("HTTP {status}")
    }

    coins_in(fields["Body"] as? string ?? "") ?? error("no coins in the answer")
}

pub fn coins_in(body: string) -> int? {
    let decoded = catch HttpService.JSONDecode(body) ?? nil
    let data = decoded as? [string: any] ?? [:]
    data["coins"] as? int
}
```

It tries nothing again, keeps no budget, and lets a Secret be shown as text.

**Done:**

- A service as a struct, its answers as structs, read and checked all the way in as a remote's values are: a wrong type, a missing field or a body that isn't JSON is an `Err`, never a value. `as? Struct` from `any` works the same way, for answers read by hand.
- Roblox's advice built in: a request that meets a 429, a 5xx, a spent budget or a timeout tries again, waiting `Retry-After` in either spelling or else 2, 4 and 8 s, then gives an `Err`. Each server keeps its budget, 500 a minute and 2,500 for Open Cloud, and holds a request rather than sending one Roblox would stop.
- Keys only from Roblox's secrets: a `Secret` in `"…{key}"` is an error whose fix writes `key.AddPrefix("…")`; a Secret in a body is an error; a header holds a string or a Secret; a string written out for a field named a key, a token or a secret warns.
- A request from a `client { }` block is an error, as a GET with a body is.

A sketch, not the form; the thread that builds it settles the form on the sheet:

```rivet
struct Wallet {
    name: string
    coins: int
}

web Bank {
    base: "https://bank.example"
    key: secret("bank_key")
}

fn coins_of(player: Player) -> Result[int, string] {
    let wallet = await Bank.get("/coins/{player.UserId}") as? Wallet ?? return Err("no wallet")
    Ok(wallet.coins)
}
```

**Proof:** the slips in [bench/web.sh](bench/web.sh) that Rivet says nothing of today, `secret-shown`, `secret-in-body`, `header-number`, `get-with-body`, `key-written` and `from-a-client`, are errors or warnings; Rivet's row on the same answers is Roblox's advice's row, and stops on `"12"`; its costs stay within the timer's noise of by hand's. One of the games uses it for a service it needs, checked on real Roblox.

## Reliability

From [scripts/reliability.py](scripts/reliability.py) on the clones (2026-12-15); npm downloads from 2026-11-15 to 2026-12-14:

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| HttpPromise (`src/httppromise`) | 163 | 0 | MIT | 2026-12-08 | 39 | 4 | 14 of 142 | yes | |
| Fetch (`libs/Fetch`) | 42 | 0 | MIT | 2023-09-22 | 0 | 2 | 0 of 2 | no | |
| http (ratplier) | 231 | 0 | Apache-2.0 | 2025-02-12 | 0 | 2 | 0 of 2 | none | |
| requestly | 6,153 | 0 | MIT | 2025-11-28 | 0 | 1 | 2 of 3 | none | |
| http-queue | 434 | 50 | MIT | 2022-05-23 | 0 | 4 | 13 of 103 | none | 182 |
| Alloy's Net (`net.luau`, `net.spec.luau`) | 461 | 181 | MIT | 2026-12-07 | 2 | 1 | 0 of 2 | yes | |
| PlayFab SDK | 21,501 | 0 | Apache-2.0 | 2022-11-03 | 0 | 4 | 28 of 128 | none | 290 |
| Roblox-Supabase | 1,086 | 0 | MIT | 2026-08-08 | 163 | 2 | 10 of 163 | no | 97 |
| RBXTS-trello | 399 | 0 | MIT | 2020-03-14 | 0 | 3 | 17 of 115 | none | 185 |
| dgxo's Webhook | 571 | 0 | MIT | 2026-11-21 | 6 | 1 | 1 of 6 | no | |
| GameAnalytics SDK | 4,400 | 0 | MIT | 2026-10-07 | 3 | 30 | 21 of 183 | no | 150 |
| roblimp | 893 | 0 | MIT | 2025-09-09 | 0 | 2 | 13 of 93 | none | |
| simpoll | 1,359 | 0 | MIT | 2024-11-06 | 0 | 2 | 3 of 29 | no | |
| openai.luau | 138 | 42 | GPL | 2025-12-31 | 2 | 2 | 5 of 26 | none | |
| rofirestore | 404 | 0 | MIT | 2025-10-07 | 0 | 1 | 0 of 3 | none | 27 |
| Metrik's SDK | 801 | 8 | MIT (wally.toml) | 2024-03-18 | 0 | 2 | 2 of 35 | no | 59 |
| @rbxts/fetch | npm only | | Unlicense | 2023-04-03 (1.1.4-a) | | | | | 113 |
| @rbxts/fetch-patched | npm only | | ISC | 2025-07-21 (1.1.4-a) | | | | | 40 |
| @rbxts/tool_pack | npm only | | MIT | 2025-06-03 (2.1.10) | | | | | 447 |
| @rbxts/firebase | npm only | | ISC | 2024-12-03 (1.0.2) | | | | | 71 |
| @rbxts/firebase-rtdb | npm only | | ISC | 2022-12-24 (1.0.5) | | | | | 140 |
| @rbxts/firestore | npm only | | MIT | 2021-07-09 (2.0.1) | | | | | 102 |
| @rbxts/discord-webhook | npm only | | Unlicense | 2021-06-24 (1.1.2) | | | | | 99 |
| @rbxts/jwt | npm only | | AGPL-3.0-or-later | 2023-06-17 (0.2.1) | | | | | 88 |

Two are tested: http-queue (50 lines, run by no CI) and Alloy's Net (181 lines, run by Alloy's CI). openai.luau has 42 lines of tests. Nevermore's HttpPromise is upkept, untested, and run in Nevermore's CI with the rest. The rest have no tests; four have had no commit since 2022 or before.

## So

The pain is real but narrow. Games rarely call web services, and the three that do write their keys into the code. The libraries each cover a piece: requestly checks answers, Alloy's Net and Roblox's own advice try again, Nevermore, requestly and Supabase take a Secret. None does all three, three can't fetch, and the checkers miss a Secret shown as text and a key in the code. Rivet takes the pieces whole: services and answers as checked structs, Roblox's advice and budget built in, keys from secrets only, requests from servers only.
