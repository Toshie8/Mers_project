$ErrorActionPreference = 'Stop'
$statusFile = Join-Path $PSScriptRoot 'setup_postgres_status.txt'
Remove-Item -LiteralPath $statusFile -Force -ErrorAction SilentlyContinue

try {
    $pgBin = 'C:\Program Files\PostgreSQL\18\bin'
    $psql = Join-Path $pgBin 'psql.exe'
    $createdb = Join-Path $pgBin 'createdb.exe'
    if (-not (Test-Path $psql) -or -not (Test-Path $createdb)) {
        throw "PostgreSQL command-line tools were not found in $pgBin"
    }

    $securePassword = Read-Host 'Enter the PostgreSQL password for user postgres (input is hidden)' -AsSecureString
    $passwordPtr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
    try {
        $plainPassword = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($passwordPtr)
        $env:PGPASSWORD = $plainPassword
        $env:DB_PASSWORD = $plainPassword
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($passwordPtr)
    }

    $env:DB_USER = 'postgres'
    $env:DB_HOST = 'localhost'
    $env:DB_PORT = '5432'
    $env:PGUSER = 'postgres'
    $env:PGHOST = 'localhost'
    $env:PGPORT = '5432'

    Write-Host "Checking PostgreSQL server at localhost:5432..."
    & $psql -d postgres -v ON_ERROR_STOP=1 -c 'SELECT version();'
    if ($LASTEXITCODE -ne 0) { throw 'PostgreSQL login failed. No databases were changed.' }

    foreach ($databaseName in @('student_information_db', 'teacher_information_db')) {
        $databaseExists = (& $psql -d postgres -Atqc "SELECT 1 FROM pg_database WHERE datname = '$databaseName'" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0) { throw "Could not check database $databaseName" }
        if (-not $databaseExists) {
            Write-Host "Creating $databaseName..."
            & $createdb -O postgres $databaseName
            if ($LASTEXITCODE -ne 0) { throw "Could not create database $databaseName" }
        } else {
            Write-Host "$databaseName already exists."
        }
    }

    Set-Content -LiteralPath $statusFile -Value 'Databases are ready; Django startup is beginning.'
    Set-Location (Join-Path $PSScriptRoot 'teacher_information_system')
    Write-Host 'Installing project dependencies, applying migrations, and starting Django...'
    & .\run.bat
    $runExitCode = $LASTEXITCODE
    if ($runExitCode -ne 0) { throw "run.bat failed with exit code $runExitCode" }
    Set-Content -LiteralPath $statusFile -Value 'Django server stopped normally.'
} catch {
    $errorText = "Setup failed: $($_.Exception.Message)"
    Set-Content -LiteralPath $statusFile -Value $errorText
    Write-Host $errorText -ForegroundColor Red
} finally {
    Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
    Remove-Item Env:DB_PASSWORD -ErrorAction SilentlyContinue
    $plainPassword = $null
}
Read-Host 'Press Enter to close this window'
