param([int]$Port = 8001)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$pythonPath = Join-Path $PSScriptRoot '.venv314\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $pythonPath)) {
    throw 'Missing Python environment: create .venv314 with Python 3.12 or newer and install requirements.txt.'
}
& $pythonPath -m uvicorn app.main:app --host 0.0.0.0 --port $Port --reload
exit $LASTEXITCODE
