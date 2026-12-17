<#
.SYNOPSIS
  Windows counterpart of run_all.sh: runs the Task 3-9 download scripts in sequence, logging each to logs\<task>.log.

.DESCRIPTION
  The interpreter is chosen with -Python, else the CORPUS_PYTHON environment variable, else "python" on PATH.
  PYTHONUTF8=1 is set for the child processes so the scripts' status symbols and Latin/Greek titles do not fail
  under the legacy Windows code page when output is redirected.
  Use -DryRun to list what would run without starting any download.

.EXAMPLE
  .\run_all.ps1 -Python C:\Users\me\.venvs\catholiccorpus\Scripts\python.exe
  .\run_all.ps1 -DryRun
#>
param(
    [string]$Python = $(if ($env:CORPUS_PYTHON) { $env:CORPUS_PYTHON } else { 'python' }),
    [switch]$DryRun
)
$ErrorActionPreference = 'Continue'

$tasks = @(
    '03_gutenberg',
    '04_direct_downloads',
    '05_ccel',
    '07_latin_and_franciscan',
    '08_liturgical_and_hymns',
    '09_archive_and_misc'
)

# A path (not a bare command name) is made absolute now: each task runs from its own folder.
if ($Python -match '[\\/]' -and (Test-Path -LiteralPath $Python)) {
    $Python = (Resolve-Path -LiteralPath $Python).ProviderPath
}
if (-not (Get-Command $Python -ErrorAction SilentlyContinue)) {
    Write-Error "Python interpreter not found: $Python. Pass -Python <path> or set CORPUS_PYTHON."
    exit 1
}
$here = $PSScriptRoot
$logDir = Join-Path $here 'logs'
if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $logDir | Out-Null }
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$env:PYTHONUTF8 = '1'

Write-Host '=========================================================='
Write-Host 'CatholicCorpus - running all download scripts'
Write-Host "Interpreter: $Python"
Write-Host '=========================================================='

foreach ($dir in $tasks) {
    $script = Join-Path (Join-Path $here $dir) 'download_script.py'
    if (-not (Test-Path $script)) {
        Write-Host "! ${dir}: no download_script.py, skipping"
        continue
    }
    Write-Host ''
    Write-Host "> $dir"
    $logfile = Join-Path $logDir "$dir.log"
    if ($DryRun) {
        Write-Host "  (dry run) would run: $Python download_script.py in $dir, log: $logfile"
        continue
    }
    Push-Location (Join-Path $here $dir)
    try {
        [IO.File]::WriteAllText($logfile, '', $utf8NoBom)
        # Show each line and append it to the log as UTF-8 (Tee-Object writes UTF-16 in Windows PowerShell 5.1).
        & $Python download_script.py 2>&1 | ForEach-Object {
            $line = "$_"
            $line
            [IO.File]::AppendAllText($logfile, $line + "`n", $utf8NoBom)
        }
    }
    finally { Pop-Location }
    Write-Host "  -> log: $logfile"
}

Write-Host ''
Write-Host '=========================================================='
Write-Host 'Task 6 (Catholic Encyclopedia) is ~3 hours - run it separately:'
$quotedPython = "'" + $Python.Replace("'", "''") + "'"
Write-Host "  cd 06_catholic_encyclopedia; Start-Process -NoNewWindow -RedirectStandardOutput crawl.log -RedirectStandardError crawl.err -FilePath $quotedPython -ArgumentList 'download_script.py'"
Write-Host '=========================================================='
