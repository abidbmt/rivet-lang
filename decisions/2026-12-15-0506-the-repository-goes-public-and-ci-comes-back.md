2026-12-15  The repository goes public, and CI comes back on every pull request
  before:  private: tests and release by hand only, after 90% of the month's minutes went in a day
  after:   public: tests and release on every pull request and merge, Windows, macOS and Linux, free
           sh tools/check.sh still first, in the thread's container; merge on green
  why:     the owner, 2026-12-15: no money for CI minutes, and CI kept in the loop; GitHub's hosted runners are free for public repositories. Checked first across every commit, branch and pull request: no secret, nothing of the owner's, every copied file licensed. tools/release-build.sh (MinGW and zig on Linux, 1 min 42 s for all three zips) stays for a private repository again, or zips without a workflow.
  undo:    easy: make the repository private and the workflows `on: workflow_dispatch`
