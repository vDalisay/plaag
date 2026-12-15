param([string[]]$Jobs)
$notes='docs/work/gods/perf/audit3/astra_notes'; $exe='builds/test-runs/20261215-143156-35832-e9249d21/release_pack/Plaag.exe'
foreach($job in $jobs){
 $required=10GB + 96MB
 if($job -in @('trace','cuts')){$required=10GB + 200MB}
 $until=(Get-Date).AddSeconds(300)
 while((Get-PSDrive C).Free -lt $required -and (Get-Date) -lt $until){Start-Sleep -Seconds 10}
 if((Get-PSDrive C).Free -lt $required){"PAUSE $job";break}
 $myRun=$null
 $timeLimit=200
 $packed="-PackedEndless -Godot (Resolve-Path '$exe').Path"
 $arglist="'--endless-probe','--god','--seed=43','--profile-1080','--profile-from=8','--limit=26'"
 switch ($job) {
 {$_ -in @('numbersOff','shadowsOff','control','streetCtl','hudOff','streetHud','trace')} {
 $packed+=' -FixedFps -FixedFpsRate 144';$arglist="'--endless-check','--rites-check','--street-laps','--seed=43','--fixed-laps'"
 if($job -notin @('streetCtl','streetHud')){$arglist+=",'--late-build'"}
 if($job -eq 'numbersOff'){$arglist+=",'--no-numbers'"}
 if($job -eq 'shadowsOff'){$arglist+=",'--no-shadows'"}
 if($job -in @('hudOff','streetHud')){$arglist+=",'--no-hud'"}
 if($job -eq 'trace'){$arglist+=",'--lap-street-trace'"}
 }
 'grave' {$packed='';$arglist+=",'--playground=gravedigger_captain','--rats=80','--playground-moves=barrage,ward'"}
 'angel' {$packed='';$arglist+=",'--playground=archangel','--rats=80'"}
 'gate' {$arglist+=",'--first-night=7','--walk','--measure-from=8'"}
 'cuts' {$timeLimit=480;$arglist="'--endless-probe','--seed=43','--journeymen-film'"}
 'farm' {$arglist+=",'--first-night=6','--walk','--measure-from=8'"}
 'water' {$arglist+=",'--area=harbour','--walk','--full-crowd','--measure-from=8','--perf-adults=100'"}
 'grave0' {$packed='';$arglist="'--endless-probe','--god','--seed=43','--profile-1080','--profile-from=0','--limit=12','--playground=gravedigger_captain','--rats=80','--playground-no-intro','--playground-moves=dig'"}
 default {throw 'unknown'}
 }
 "START $job $(Get-Date) PID $PID"
 pwsh -NoProfile -Command "./tests/run_tests.ps1 -Check endless $packed -Rendered -Resolution 1920x1080 -TimeoutSeconds $timeLimit -LockWaitSeconds 600 -Arguments @($arglist)" 2>&1 | ForEach-Object { if("$_" -match '^Logs and isolated user data: (.+)$'){ $myRun=$matches[1]; "$job $myRun" | Tee-Object -FilePath "$notes/runs.txt" -Append }else{"$_"} }
 if ($myRun -and (Test-Path -LiteralPath "$myRun/summary.txt") -and (Get-PSDrive C).Free -lt 13GB) {
   $id=Split-Path $myRun -Leaf
   $root=(Resolve-Path builds/test-runs).Path
   $cache=Join-Path $myRun 'endless/appdata/Godot/app_userdata/Plaag/vulkan/pipelines.forward_plus.nvidia_geforce_rtx_3070.cache'
   if ($id -match '^20261215-\d{6}-\d+-[0-9a-f]{8}$' -and (Test-Path -LiteralPath $cache -PathType Leaf)) {
     $actual=(Resolve-Path -LiteralPath $cache).Path
     if ($actual -ne "$root\$id\endless\appdata\Godot\app_userdata\Plaag\vulkan\pipelines.forward_plus.nvidia_geforce_rtx_3070.cache"){throw "Wrong path"}
     Remove-Item -LiteralPath $actual -ErrorAction Stop
   }
 }
}
