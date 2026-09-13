$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = Split-Path -Parent $ScriptDir
$TunnelDir = Join-Path $Root "tunnel"
$TunnelExe = Join-Path $TunnelDir "tunnel-client.exe"
$RuntimeDir = Join-Path $Root "runtime"
$LogsDir = Join-Path $RuntimeDir "logs"
$PidsDir = Join-Path $RuntimeDir "pids"
$TunnelPidFile = Join-Path $PidsDir "tunnel.pid"
$StdoutLog = Join-Path $LogsDir "tunnel.stdout.log"
$StderrLog = Join-Path $LogsDir "tunnel.stderr.log"
$HostLog = Join-Path $LogsDir "tunnel-host.log"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$TunnelEnvFile = Join-Path $TunnelDir ".env"

function Ensure-Dir([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { New-Item -ItemType Directory -Path $Path -Force | Out-Null }
}

function Append-LineShared([string]$Path, [string]$Text) {
    $parent = Split-Path -Parent $Path
    if ($parent) { Ensure-Dir $parent }
    $line = if ($null -eq $Text) { "" } else { [string]$Text }
    $bytes = $Utf8NoBom.GetBytes($line + [Environment]::NewLine)
    $attempt = 0
    while ($true) {
        try {
            $fs = New-Object System.IO.FileStream($Path, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
            try { $fs.Write($bytes, 0, $bytes.Length); $fs.Flush() } finally { $fs.Dispose() }
            return
        } catch [System.IO.IOException] {
            $attempt++
            if ($attempt -ge 12) { return }
            Start-Sleep -Milliseconds 25
        }
    }
}

function Write-Pid([int]$ProcessId) {
    $text = [string]$ProcessId
    [System.IO.File]::WriteAllText($TunnelPidFile, $text, $Utf8NoBom)
}

Ensure-Dir $LogsDir
Ensure-Dir $PidsDir

function Load-DotEnv([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { throw "Missing tunnel environment file: $Path" }
    foreach ($rawLine in @(Get-Content -LiteralPath $Path -ErrorAction Stop)) {
        $line = [string]$rawLine
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $line = $line.Trim()
        if ($line.StartsWith('#')) { continue }
        $eq = $line.IndexOf('=')
        if ($eq -le 0) { continue }
        $name = $line.Substring(0,$eq).Trim()
        $value = $line.Substring($eq+1).Trim()
        if ($value.Length -ge 2 -and (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'")))) {
            $value = $value.Substring(1,$value.Length-2)
        }
        if ($name -match '^[A-Za-z_][A-Za-z0-9_]*$') {
            [System.Environment]::SetEnvironmentVariable($name,$value,'Process')
        }
    }
}

$child = $null
try {
    if (-not (Test-Path -LiteralPath $TunnelExe)) { throw "Missing tunnel-client.exe: $TunnelExe" }
    Load-DotEnv $TunnelEnvFile

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $TunnelExe
    # gptwork.yaml already resolves control_plane.api_key from the
    # CONTROL_PLANE_API_KEY process environment variable. Do NOT pass
    # --control-plane.api-key file:.env here: .env is an env-file, not
    # a single API-key file, and that override makes tunnel-client reject
    # the key as malformed.
    $psi.Arguments = 'run --profile-file "gptwork.yaml"'
    $psi.WorkingDirectory = $TunnelDir
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true

    $child = New-Object System.Diagnostics.Process
    $child.StartInfo = $psi
    if (-not $child.Start()) { throw "Could not start tunnel-client.exe" }
    Write-Pid $child.Id
    Append-LineShared $HostLog ("[{0}] tunnel-host started child PID {1}" -f (Get-Date).ToString("o"), $child.Id)

    # Read both redirected streams asynchronously.  The host owns the pipes,
    # but it opens/closes the log files for every line with FileShare.ReadWrite,
    # so the TUI can inspect logs at any time without Windows file-lock errors.
    $outDone = $false
    $errDone = $false
    $outTask = $child.StandardOutput.ReadLineAsync()
    $errTask = $child.StandardError.ReadLineAsync()

    while (-not ($child.HasExited -and $outDone -and $errDone)) {
        if (-not $outDone -and $outTask.IsCompleted) {
            $line = $outTask.GetAwaiter().GetResult()
            if ($null -eq $line) { $outDone = $true } else {
                Append-LineShared $StdoutLog $line
                $outTask = $child.StandardOutput.ReadLineAsync()
            }
        }
        if (-not $errDone -and $errTask.IsCompleted) {
            $line = $errTask.GetAwaiter().GetResult()
            if ($null -eq $line) { $errDone = $true } else {
                Append-LineShared $StderrLog $line
                $errTask = $child.StandardError.ReadLineAsync()
            }
        }
        Start-Sleep -Milliseconds 15
    }

    $child.WaitForExit()
    Append-LineShared $HostLog ("[{0}] tunnel child exited with code {1}" -f (Get-Date).ToString("o"), $child.ExitCode)
    exit $child.ExitCode
} catch {
    Append-LineShared $HostLog ("[{0}] HOST ERROR: {1}" -f (Get-Date).ToString("o"), $_.Exception.Message)
    exit 1
} finally {
    if ($child) {
        try {
            if (-not $child.HasExited) { & taskkill.exe /PID $child.Id /T /F 2>$null | Out-Null }
        } catch {}
        try { $child.Dispose() } catch {}
    }
    try {
        if (Test-Path -LiteralPath $TunnelPidFile) { Remove-Item -LiteralPath $TunnelPidFile -Force -ErrorAction SilentlyContinue }
    } catch {}
}
