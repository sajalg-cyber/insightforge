param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet("debug", "build", "docs")]
    [string]$Command,

    [Parameter(Position = 1)]
    [string]$Subcommand
)

$ErrorActionPreference = "Stop"
$repositoryRoot = Split-Path -Parent $PSScriptRoot
$projectDirectory = Join-Path $repositoryRoot "dbt_project"
$envFile = Join-Path $repositoryRoot ".env"

if (Test-Path -LiteralPath $envFile -PathType Leaf) {
    $lineNumber = 0
    foreach ($line in Get-Content -LiteralPath $envFile -Encoding UTF8) {
        $lineNumber++
        $entry = $line.Trim()
        if ([string]::IsNullOrWhiteSpace($entry) -or $entry.StartsWith("#")) {
            continue
        }
        if ($entry.StartsWith("export ")) {
            $entry = $entry.Substring(7).TrimStart()
        }

        $match = [regex]::Match(
            $entry,
            "^(?<name>[A-Za-z_][A-Za-z0-9_]*)\s*=\s*(?<value>.*)$"
        )
        if (-not $match.Success) {
            throw "Invalid .env entry on line $lineNumber."
        }

        $name = $match.Groups["name"].Value
        $value = $match.Groups["value"].Value.Trim()
        if ($value.StartsWith('"')) {
            $quotedValue = [regex]::Match($value, '^"(?<value>(?:\\.|[^"])*)"(?:\s+#.*)?$')
            if (-not $quotedValue.Success) {
                throw "Invalid quoted value for $name on line $lineNumber."
            }
            $value = ConvertFrom-Json ('"' + $quotedValue.Groups["value"].Value + '"')
        }
        elseif ($value.StartsWith("'")) {
            $quotedValue = [regex]::Match($value, "^'(?<value>[^']*)'(?:\s+#.*)?$")
            if (-not $quotedValue.Success) {
                throw "Invalid quoted value for $name on line $lineNumber."
            }
            $value = $quotedValue.Groups["value"].Value
        }
        else {
            $value = [regex]::Replace($value, "\s+#.*$", "").Trim()
        }

        $currentValue = [Environment]::GetEnvironmentVariable(
            $name,
            [EnvironmentVariableTarget]::Process
        )
        if ([string]::IsNullOrEmpty($currentValue)) {
            [Environment]::SetEnvironmentVariable(
                $name,
                $value,
                [EnvironmentVariableTarget]::Process
            )
        }
    }
}

$password = [Environment]::GetEnvironmentVariable(
    "POSTGRES_PASSWORD",
    [EnvironmentVariableTarget]::Process
)
if ([string]::IsNullOrEmpty($password)) {
    $password = [Environment]::GetEnvironmentVariable(
        "DBT_ENV_SECRET_POSTGRES_PASSWORD",
        [EnvironmentVariableTarget]::Process
    )
}
if ([string]::IsNullOrEmpty($password)) {
    throw "Set POSTGRES_PASSWORD in .env or the process environment."
}
[Environment]::SetEnvironmentVariable(
    "DBT_ENV_SECRET_POSTGRES_PASSWORD",
    $password,
    [EnvironmentVariableTarget]::Process
)

if ($Command -eq "docs") {
    if ($Subcommand -ne "generate") {
        throw "The docs command requires the generate subcommand."
    }
    $dbtArguments = @("docs", "generate")
}
else {
    if (-not [string]::IsNullOrEmpty($Subcommand)) {
        throw "Only the docs command accepts a subcommand."
    }
    $dbtArguments = @($Command)
}

$dbtRelativePath = if ($env:OS -eq "Windows_NT") {
    Join-Path ".venv" "Scripts\dbt.exe"
}
else {
    Join-Path ".venv" "bin/dbt"
}
$dbtExecutable = Join-Path $repositoryRoot $dbtRelativePath
if (-not (Test-Path -LiteralPath $dbtExecutable -PathType Leaf)) {
    $dbtCommand = Get-Command dbt -CommandType Application -ErrorAction SilentlyContinue
    if ($null -eq $dbtCommand) {
        throw "dbt was not found in the project virtual environment or PATH."
    }
    $dbtExecutable = $dbtCommand.Source
}

if (-not (Test-Path -LiteralPath $projectDirectory -PathType Container)) {
    throw "dbt project directory does not exist: $projectDirectory"
}

$dbtExitCode = 1
Push-Location $projectDirectory
try {
    & $dbtExecutable @dbtArguments --profiles-dir .
    $dbtExitCode = $LASTEXITCODE
}
finally {
    Pop-Location
}
exit $dbtExitCode
