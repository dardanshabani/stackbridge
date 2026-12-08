param([switch]$WithAI, [switch]$KeyFromClipboard, [ValidateRange(1024,65535)][int]$Port = 4000)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$localToolchain = Join-Path $projectRoot '../../work/env.ps1'
if (-not (Get-Command mix.bat -ErrorAction SilentlyContinue) -and (Test-Path $localToolchain)) {
    . $localToolchain
}
if (-not (Get-Command mix.bat -ErrorAction SilentlyContinue)) {
    throw 'Install Elixir 1.18+ and Erlang/OTP 27+, then open a new terminal. See README.md.'
}
if ($KeyFromClipboard) { $WithAI = $true }
if ($WithAI) {
    if ($KeyFromClipboard) {
        $env:OPENAI_API_KEY = (Get-Clipboard -Raw) -replace '\s+', ''
    } else {
        $secureKey = Read-Host 'OpenAI API key (hidden; kept in this process only)' -AsSecureString
        $keyPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
        try { $env:OPENAI_API_KEY = ([Runtime.InteropServices.Marshal]::PtrToStringBSTR($keyPointer) -replace '\s+', '') }
        finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($keyPointer) }
    }
    if ($env:OPENAI_API_KEY -notmatch '^[A-Za-z0-9_-]+$') {
        Remove-Item Env:OPENAI_API_KEY -ErrorAction SilentlyContinue
        throw 'The key contains invalid characters. Copy only the complete secret key. If Ctrl+V entered a single masked character, use -KeyFromClipboard instead of the hidden prompt.'
    }
}
Push-Location $projectRoot
try {
    $env:PORT = "$Port"
    & mix.bat setup
    if ($LASTEXITCODE -ne 0) { throw 'Dependency setup failed.' }
    Write-Host "Open http://127.0.0.1:$Port. Press Ctrl+C to stop."
    & mix.bat phx.server
} finally {
    Pop-Location
    if ($WithAI) { Remove-Item Env:OPENAI_API_KEY -ErrorAction SilentlyContinue }
}
