param([Parameter(Mandatory = $true)][string]$Preset)
# Fixed measuring runs for the performance lanes, in the worktree this file sits in (docs/work/gods/perf/).
$ErrorActionPreference = 'Stop'
$W = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
Set-Location -LiteralPath $W
$runner = Join-Path $W 'tests\run_tests.ps1'

function Get-PackedExe {
    $exe = Get-ChildItem -LiteralPath (Join-Path $W 'builds\test-runs') -Recurse -Filter Plaag.exe -ErrorAction SilentlyContinue |
        Where-Object { $_.Directory.Name -eq 'release_pack' -and (Test-Path -LiteralPath (Join-Path $_.DirectoryName 'Plaag.pck')) } |
        Sort-Object { $_.Directory.Parent.Name } -Descending | Select-Object -First 1
    if (-not $exe) { throw "No packed Plaag.exe yet: run the 'pack' preset first." }
    return $exe.FullName
}

$lap = @('--endless-check', '--rites-check', '--street-laps', '--seed=43')
$bossKinds = @('executioner', 'catcher', 'doctor', 'piper', 'quarantine_master', 'net_caster', 'fumigator', 'gravedigger_captain', 'bone_burner', 'field_burner', 'mother_of_cats', 'rat_knotter')
$started = Get-Date

switch -Regex ($Preset) {
    '^pack$' { & $runner -Check release_pack -TimeoutSeconds 300 -LockWaitSeconds 600 }
    '^laps_(late|street)_fixed$' {
        $fixed = $lap + '--fixed-laps'
        if ($Matches[1] -eq 'late') { $fixed += '--late-build' }
        & $runner -Check endless -PackedEndless -Godot (Get-PackedExe) -Rendered -FixedFps -FixedFpsRate 144 -Resolution 1920x1080 -TimeoutSeconds 200 -LockWaitSeconds 600 -Arguments $fixed
    }
    '^laps_late$' { & $runner -Check endless -PackedEndless -Godot (Get-PackedExe) -Rendered -Resolution 1920x1080 -TimeoutSeconds 200 -LockWaitSeconds 600 -Arguments ($lap + '--late-build') }
    '^laps_late_live$' { & $runner -Check endless -PackedEndless -Godot (Get-PackedExe) -Rendered -Resolution 1920x1080 -TimeoutSeconds 200 -LockWaitSeconds 600 -Arguments ($lap + '--late-build' + '--live-stream') }
    '^laps_street$' { & $runner -Check endless -PackedEndless -Godot (Get-PackedExe) -Rendered -Resolution 1920x1080 -TimeoutSeconds 200 -LockWaitSeconds 600 -Arguments $lap }
    '^probe_street$' { & $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 420 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--god', '--profile-1080', '--profile-from=60', '--seed=43') }
    '^first_night$' { & $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 420 -LockWaitSeconds 600 -Arguments @('--endless-check', '--first-night=0', '--first-night-check', '--seed=43') }
    '^boss_(.+)$' {
        $kind = $Matches[1]
        if ($bossKinds -notcontains $kind) { throw "Unknown boss kind '$kind'. Known: $($bossKinds -join ', ')" }
        & $runner -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 360 -LockWaitSeconds 600 -Arguments @('--endless-probe', '--god', "--playground=$kind", '--playground-moves=barrage,ward', '--profile-1080', '--profile-from=8')
    }
    default { throw "Unknown preset '$Preset'." }
}
$code = $LASTEXITCODE
"EXIT $code"
# The run's own logs: timing lines and the tail.
$runs = Get-ChildItem -LiteralPath (Join-Path $W 'builds\test-runs') -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.CreationTime -ge $started.AddSeconds(-5) } | Sort-Object CreationTime
foreach ($r in $runs) {
    "RUN $($r.FullName)"
    Get-ChildItem -LiteralPath $r.FullName -Recurse -Filter *.log -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch 'shader_cache' } | ForEach-Object {
        "LOG $($_.FullName)"
        Select-String -LiteralPath $_.FullName -Pattern 'p95|p99|LAP_COST|LAP_PHASE|RITES_STREET|STREET_PROFILE|STREET_WORK|fps=|_ms=|PASS|FAIL|ERROR|SCRIPT ERROR' | Select-Object -First 80 | ForEach-Object { $_.Line }
    }
}
