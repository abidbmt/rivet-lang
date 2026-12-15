# Install and update with no sign-in

**Choice:** rivet-lang is public, so its releases download with no sign-in. `install.sh` and `install.ps1` download with `curl` and `Invoke-WebRequest` alone, `rivet update` signs in only when a login is at hand, and the workflow `rivet new` writes uses the job's own token when the repository has no `RIVET_TOKEN`.

Before, the one line needed the GitHub CLI signed in:

```sh
gh api -H "Accept: application/vnd.github.raw" repos/abidbmt/rivet-lang/contents/install.sh | sh
```

After:

```sh
curl -fsSL https://raw.githubusercontent.com/abidbmt/rivet-lang/main/install.sh | sh
```

The workflow, before:

```yaml
GH_TOKEN: ${{ secrets.RIVET_TOKEN }}
```

After:

```yaml
GH_TOKEN: ${{ secrets.RIVET_TOKEN || github.token }}
```

**Why:** a starter's checks stopped on a secret nobody needs, and a `gh` installed but not signed in made the one line fail. The secret still wins when set, so a private Rivet again needs only `RIVET_TOKEN` and the old line.

**Undo:** easy: the scripts' `gh release download` branch and `rivet update`'s required login come back from git.
