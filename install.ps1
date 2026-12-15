# Installs the newest Rivet release on Windows: rivet, luau and the VS Code
# extension, through `rivet setup`. Rivet's releases are public, so it needs no
# sign-in. In PowerShell:
#
#   irm https://raw.githubusercontent.com/abidbmt/rivet-lang/main/install.ps1 | iex
$ErrorActionPreference = 'Stop'

$repo = 'abidbmt/rivet-lang'
$zip = 'rivet-windows.zip'
$dir = Join-Path ([IO.Path]::GetTempPath()) ("rivet-install-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $dir | Out-Null
try {
    Invoke-WebRequest -UseBasicParsing -OutFile (Join-Path $dir $zip) "https://github.com/$repo/releases/latest/download/$zip"
    Expand-Archive (Join-Path $dir $zip) -DestinationPath $dir
    & (Join-Path $dir 'rivet.exe') setup
    if ($LASTEXITCODE -ne 0) { throw 'rivet setup failed' }
} finally {
    Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue
}
