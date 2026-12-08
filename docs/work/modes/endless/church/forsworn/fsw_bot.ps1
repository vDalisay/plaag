param([int[]]$Seeds = @(43), [int[]]$Rats = @(250), [string[]]$Extra = @(), [int]$Limit = 420)
# Runs the Forsworn bot fight headless and prints one line per run from its ENDLESS_SAMPLE.
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..\..\..')).Path
foreach ($s in $Seeds) {
  foreach ($n in $Rats) {
    $args2 = @('--endless-probe', "--seed=$s", '--area=countryside', '--forsworn-start', "--church-start=$n", '--church-bot', "--limit=$Limit") + $Extra
    & "$repo\tests\run_tests.ps1" -Check endless -Arguments $args2 -LockWaitSeconds 600 -TimeoutSeconds 900 2>&1 | Out-Null
    $d = Get-ChildItem "$repo\builds\test-runs" -Directory | Sort-Object LastWriteTime | Select-Object -Last 1
    $log = Join-Path $d.FullName 'endless\godot.log'
    $errs = (Select-String -Path $log -Pattern 'SCRIPT ERROR' | Select-Object -First 3 | ForEach-Object { $_.Line }) -join ' | '
    $line = Select-String -Path $log -Pattern '^ENDLESS_SAMPLE ' | Select-Object -Last 1
    if (-not $line) { "seed=$s rats=$n NO SAMPLE $errs  log=$log"; continue }
    $j = $line.Line.Substring(15) | ConvertFrom-Json
    $r = $j.forsworn
    if (-not $r) { "seed=$s rats=$n no forsworn rec; reason=$($j.reason) colony=$($j.colony) t=$([math]::Round($j.seconds,1)) $errs"; continue }
    $won = [double]$r.fell -ge 0
    $wards = ($r.wards | ForEach-Object { "$($_[0]):$($_[1])-$($_[2])" }) -join ' '
    $lulls = ($r.lulls | ForEach-Object { "$($_.eaten)/$($_.sent)($($_.colony))" }) -join ' '
    $by = ($r.lead_by.PSObject.Properties | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join ','
    "seed=$s rats=$n " + ($(if ($won) { "WON" } else { "LOST($($j.reason))" })) + " fight=$($r.fight) came=$($r.came) fell=$($r.fell) colony_at_fall=$($r.colony_at_fall) end_colony=$($j.colony) hits=$($r.lead_hits) [$by] through=$($r.wounds_through) health=$([math]::Round([double]$j.health,1)) seals=$($r.seals_out.Count) ropes=$($r.ropes_cut.Count) eye=$($r.eye_out) wards=[$wards] lulls=[$lulls] fire_kills=$($r.fire_kills) ring_kills=$($r.ring_kills) lowered=$($r.lowered | ConvertTo-Json -Compress) $errs"
  }
}
