# From the project root, on PowerShell 7. Uses the same two-slot hidden desktop runner as the game checks.
param(
    [ValidatePattern('^[a-zA-Z0-9_-]+$')][string]$Label='walk',
    [string]$Results='builds/pace-results.jsonl',
    [string[]]$Cases=@('n20','p20','n12','p12','n5','p5')
)
$ErrorActionPreference='Stop'
$root=(Resolve-Path .).Path
$out=Join-Path $root 'builds/pace-runs'
$folder=Join-Path $out ("$Label-" + [guid]::NewGuid().ToString('N'))
$arguments=@('--endless-probe','--repeatable','--god','--fixed-kit','--seed=43',
    '--vfx-film=2','--vfx-script=res://docs/work/modes/endless/playtest4/pace/walk.gd',
    '--vfx-scenes=street','--uncapped','--profile-1080',"--pace-cases=$($Cases -join ',')")
$watch=Start-ThreadJob -ScriptBlock {
    $prev=@{}
    $lastTime=0
    while($true){
        $time=[DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()/1000
        $snap=@{}
        $diff=@()
        foreach($p in Get-Process){
            if($p.Id -eq 0){continue}
            $cpu=$p.CPU
            if($null -eq $cpu){continue}
            $snap[$p.Id]=$cpu
            if($prev.ContainsKey($p.Id) -and $cpu -gt $prev[$p.Id]){
                $diff+=,@($p.Id,$p.ProcessName,[Math]::Round($cpu-$prev[$p.Id],3))
            }
        }
        if($lastTime -gt 0){[pscustomobject]@{at=$time;start=$lastTime;cpu=$diff}}
        $prev=$snap
        $lastTime=$time
        Start-Sleep -Seconds 2
    }
}
try {
    do{
        & ./tests/run_tests.ps1 -Check endless -Rendered -LockWaitSeconds 600 -TimeoutSeconds 1200 -OutputRoot $folder -Arguments $arguments
        $code=$LASTEXITCODE
        $run=Get-ChildItem -LiteralPath $folder -Directory | Sort-Object Name | Select-Object -Last 1
        $summary=Get-Content (Join-Path $run.FullName 'summary.txt') -Raw
    }while($code -and $summary -match 'Timed out waiting for')
    if($code){throw $summary}
    $log=Join-Path $run.FullName 'endless/godot.log'
    foreach($wait in 1..40){
        $lines=[IO.File]::ReadAllLines($log)
        if(@($lines -match '^PACE_WALK .*}').Count -ge $Cases.Count){break}
        Start-Sleep 1
    }
    $startLine=$lines -match '^PACE_START '
    if(!$startLine -or !($lines -match '^PACE_WALK ')){throw "No walk result in $folder"}
    $walks=@($lines -match '^PACE_WALK ')
    if($walks.Count -ne $Cases.Count){throw "Missing matrix rows $($walks.Count) of $($Cases.Count)"}
    $allSamples=@(Receive-Job $watch)
    for($idx=0;$idx -lt $walks.Count;$idx++){
        $startSeconds=[double]($startLine[$idx].Split(' ')[1])
        $engineId=[int]($startLine[$idx].Split('=')[-1])
        $row=$walks[$idx].Substring(10) | ConvertFrom-Json
        $samples=$allSamples | Where-Object { $_.at -ge $startSeconds -and $_.start -le $row.end }
        $cpu=@{}
        $sampleTime=0
        foreach($sample in $samples){
            $sampleTime+=$sample.at-$sample.start
            foreach($entry in $sample.cpu){
                if($entry[0] -eq $engineId){continue}
                $key=$entry[1]
                $cpu[$key]+=[double]$entry[2]
            }
        }
        $row | Add-Member label $Label
        $row | Add-Member host_seconds $sampleTime
        $row | Add-Member other_cpu_seconds $cpu
        $row | ConvertTo-Json -Compress -Depth 6 | Add-Content $Results
        Write-Host "$Label $($row.case) $($row.fps) FPS"
    }
    $shots=Join-Path (Split-Path $Results) 'pace-shots'; New-Item -ItemType Directory -Force $shots | Out-Null; Get-ChildItem -LiteralPath $folder -Recurse -Filter *.jpg | ForEach-Object { Copy-Item -LiteralPath $_.FullName (Join-Path $shots ("$Label-"+$_.Name)) }
    $resolved=(Resolve-Path -LiteralPath $folder).Path
    if([IO.Path]::GetDirectoryName($resolved) -ne $out){throw 'Unexpected output path'}
    Remove-Item -Recurse -Force -LiteralPath $resolved
} finally {Stop-Job $watch; Remove-Job $watch}
