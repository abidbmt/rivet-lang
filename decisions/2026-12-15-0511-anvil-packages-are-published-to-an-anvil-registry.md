2026-12-15  An Anvil package is published to an Anvil registry: a git repository, or a folder, of plain files
  before:  -- an Anvil package came only from a folder or a git address
           [packages]
           shapes = "../shapes"
           dice = "https://github.com/you/dice#v0.2.0"
  after:   -- the package's anvil.toml
           [package]
           name = "you/dice"
           version = "0.2.0"

           [registry]
           anvil = "https://github.com/you/anvil-packages.git"

           $ anvil publish dice
           published you/dice 0.2.0 to https://github.com/you/anvil-packages.git

           -- a game whose anvil.toml has the same [registry]
           $ anvil add my-game anvil:you/dice
           added dice = "anvil:you/dice@0.2.0" to anvil.toml
  why:     P25, plan step 21. Four registries in the collection publish; each was read at its commit. Wally (009558b) sends a ZIP of at most 2 MiB to its server's `POST /v1/publish` with a GitHub token (src/commands/publish.rs#L55-L81), and the server refuses a version it has (wally-registry-backend/src/main.rs#L183). pesde's main (1141567) sends a Zstandard ZIP and signs an entry in its scope's log, and warns the push "will make it publicly available" (cli/ui/command/registry/publish.rs#L283). ember (da1268b) sends a .tar.gz for each target, and a language that compiles to Luau is a target of its own, `roblox-alloy`, beside the plain Luau one (README.md#L546-L551). crater (59680b8) needs no server: "A registry is a folder tree" (README.md#L1069), in a GitHub repository, on any static host, or in a local folder (#L1099), and publishing is a pull request, or a write into the folder (#L1325, #L1521). Wally, pesde and ember need a server someone runs, and publishing to theirs is public, which Anvil is not yet. crater's shape works today in a repository the owner keeps private, and `anvil add` already fetches git with the system's `git`, so an Anvil registry is that: `<scope>/<name>/index.toml` lists each version and the BLAKE3 of its files, and `<scope>/<name>/<version>/` holds them, so GitHub shows each version's code. A version never changes, as Wally and ember refuse one twice; the lock keeps its hash, a fetch is checked against it, and a build reads only `packages/`. A published package names its packages by registry, never by folder or git, as crater and pesde refuse those, so it builds anywhere; one that doesn't check is not published. A git registry pushes straight to its branch: the owner's own registry needs no review, and git's own rights say who may publish. Proof: compiler/tests/packages.rs publishes three versions to a bare git repository and one to a folder, adds two versions side by side, tests the game, builds it with the registry gone, and refuses a version whose files changed in the registry after it was published, a second publish of one version, a folder package and a package that doesn't check. Left: ember's targets, the built Luau and its types beside the Anvil so a Luau game adds an Anvil package from Wally or pesde, once Anvil is public; yanking.
  undo:    easy: packages/registry.rs, `Source::Anvil`, `anvil publish <package>`
