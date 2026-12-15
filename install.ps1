# Installs the newest Rivet release on Windows: rivet, luau and the VS Code
# extension, through `rivet setup`. While Rivet is private, it downloads with
# the GitHub CLI's sign-in (`winget install GitHub.cli`, then `gh auth login`
# once), in PowerShell:
#
#   gh api -H "Accept: application/vnd.github.raw" repos/abidbmt/rivet-lang/contents/install.ps1 | Out-String | Invoke-Expression
$ErrorActionPreference = 'Stop'

$repo = 'abidbmt/rivet-lang'
$zip = 'rivet-windows.zip'
$dir = Join-Path ([IO.Path]::GetTempPath()) ("rivet-install-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $dir | Out-Null
try {
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        gh release download --repo $repo --pattern $zip --dir $dir
        if ($LASTEXITCODE -ne 0) { throw "gh could not download $zip; sign in with: gh auth login" }
    } else {
        Invoke-WebRequest -UseBasicParsing -OutFile (Join-Path $dir $zip) "https://github.com/$repo/releases/latest/download/$zip"
    }
    Expand-Archive (Join-Path $dir $zip) -DestinationPath $dir
    & (Join-Path $dir 'rivet.exe') setup
    if ($LASTEXITCODE -ne 0) { throw 'rivet setup failed' }
} finally {
    Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue
}
