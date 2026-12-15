2026-12-15  Rivet installs and updates with no sign-in, since rivet-lang is public
  before:  gh api -H "Accept: application/vnd.github.raw" repos/abidbmt/rivet-lang/contents/install.sh | sh

           # the workflow `rivet new` writes
           GH_TOKEN: ${{ secrets.RIVET_TOKEN }}
  after:   curl -fsSL https://raw.githubusercontent.com/abidbmt/rivet-lang/main/install.sh | sh

           # the workflow `rivet new` writes
           GH_TOKEN: ${{ secrets.RIVET_TOKEN || github.token }}
  why:     a starter's checks stopped on a secret nobody needs, and a `gh` installed but not signed
           in made the one line fail. install.sh and install.ps1 download with curl and
           Invoke-WebRequest alone; `rivet update` sends a login only when one is at hand
           ($GITHUB_TOKEN, $GH_TOKEN, the GitHub CLI's), which GitHub limits less. The secret still
           wins when set, so a private Rivet again needs only `RIVET_TOKEN` and the old line.
           Checked: a starter's workflow passes in `tools/run-workflow.py` with its real install step
           and no `RIVET_TOKEN`; `sh install.sh` installs with no sign-in.
  undo:    easy: the scripts' `gh release download` branch and update.rs's required login, from git
