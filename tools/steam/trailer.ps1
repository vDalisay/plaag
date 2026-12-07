#requires -Version 7.2
<#
Cuts the Steam trailer from the real game.
  ./tools/steam/trailer.ps1                # film every shot, then cut
  ./tools/steam/trailer.ps1 -Only swarm    # film only these shots again, then cut
  ./tools/steam/trailer.ps1 -CutOnly       # cut again from the shots already filmed
Each shot is a rendered Endless run on the hidden desktop through tests/run_tests.ps1 -FixedFps, the probe
saving every frame of a fixed 30 fps step (--film-every), so a slow frame never shows. The cards and the score are made here
with ffmpeg (FFMPEG or -Ffmpeg names it). Everything lands in builds/trailer/, which git ignores:
shots/<name>.mp4 are the filmed shots, trailer.mp4 is the cut (1920x1080, 30 fps, H.264 and AAC).
#>
[CmdletBinding()]
param(
    [string]$Ffmpeg = $env:FFMPEG,
    [string[]]$Only,
    [switch]$CutOnly
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$out = Join-Path $repo 'builds/trailer'
$shotsDir = Join-Path $out 'shots'
[IO.Directory]::CreateDirectory($shotsDir) | Out-Null

if (-not $Ffmpeg) { $Ffmpeg = (Get-Command ffmpeg -CommandType Application -ErrorAction SilentlyContinue).Source }
if (-not $Ffmpeg) {
    $found = Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Microsoft/WinGet/Packages') -Filter ffmpeg.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { $Ffmpeg = $found.FullName }
}
if (-not $Ffmpeg) { throw 'Install ffmpeg (winget install Gyan.FFmpeg.Essentials) or pass -Ffmpeg <ffmpeg.exe>.' }

# ---------------------------------------------------------------- the cut
# Shots are Endless runs, each filmed whole into shots/<name>.mp4; the cut keeps `for` seconds from `from` seconds in.
# --perf-adults=<n> sets the Colony's Adults (--start-colony does not reach Endless). --limit and the --town- times count from the Round's start, so they include --start-at. Early in a Round the
# street holds one threat at a time; by ten minutes the town's marks bury the picture, so no shot starts late.
# Cards are plain type on the page's ink.
$fps = 30
$shots = [ordered]@{
    alone  = @{ args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=43', '--limit=12'); from = 4.0; for = 5.0 }
    colony = @{ args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=7', '--perf-adults=180', '--full-crowd', '--start-at=90', '--limit=108'); from = 0.8; for = 6.0 }
    town   = @{ args = @('--endless-probe', '--town-probe', '--bot', '--god', '--no-hud', '--seed=19', '--start-at=120', '--town-send=archers:1@121', '--limit=144'); from = 6.0; for = 6.0 }
    ship   = @{ args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=43', '--preview-build=ship', '--hold-stage=1', '--limit=22'); from = 2.0; for = 7.0 }
}
# Steam's own advice: a store trailer reaches gameplay at once, so it opens on the street.
$cut = @(
    @{ shot = 'alone' }
    @{ card = 'One rat ate the Starstone.'; for = 2.2 }
    @{ shot = 'colony' }
    @{ card = 'The town fights back.'; for = 1.8 }
    @{ shot = 'town' }
    @{ card = 'It will not be enough.'; for = 1.8 }
    @{ shot = 'ship' }
    @{ end = $true; for = 5.0 }
)
$ink = '0x191512'; $bone = '0xfff1cf'; $red = '0x98291f'; $grey = '0x6b6157'
$font = 'C\:/Windows/Fonts/georgia.ttf'

function Invoke-Ffmpeg([string[]]$Arguments) {
    & $Ffmpeg -hide_banner -loglevel error -y @Arguments
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed: $($Arguments -join ' ')" }
}

# ---------------------------------------------------------------- filming
if (-not $CutOnly) {
    $runner = Join-Path $repo 'tests/run_tests.ps1'
    foreach ($name in $shots.Keys) {
        if ($Only -and $name -notin $Only) { continue }
        Write-Host "== filming $name"
        $shot = $shots[$name]
        # A fixed step and a picture every step: every frame is kept however slowly it renders.
        # A rendered run takes the machine alone; other checkouts' runs may hold it for a while.
        for ($try = 1; $try -le 12; $try++) {
            $log = & $runner -Check endless -Rendered -Resolution 1920x1080 -FixedFps -TimeoutSeconds 1800 -LockWaitSeconds 600 -Arguments (@($shot.args) + '--film-every=0.0333') *>&1 | Out-String
            if ($log -notmatch 'Timed out waiting for \d+ Godot slot') { break }
            Write-Host "   the Godot slots are busy; waiting again ($try)"
        }
        $runFolder = if ($log -match 'Logs and isolated user data: (\S+)') { Join-Path $Matches[1] 'endless' }
        $frames = @(if ($runFolder) {
            Get-ChildItem -LiteralPath $runFolder -Filter 't*.jpg' | ForEach-Object { [pscustomobject]@{ File = $_; At = [double]$_.BaseName.Substring(1) } } | Sort-Object At })
        if (-not $frames) { Write-Host $log; throw "Shot $name was not filmed." }
        if ($log -notmatch 'PASS endless') { Write-Warning "The run of $name did not pass; its frames are used anyway. Logs: $runFolder" }
        $sequence = Join-Path $out "frames-$name"
        if (Test-Path -LiteralPath $sequence) { Remove-Item -LiteralPath $sequence -Recurse -Force }
        [IO.Directory]::CreateDirectory($sequence) | Out-Null
        for ($i = 0; $i -lt $frames.Count; $i++) { Move-Item -LiteralPath $frames[$i].File.FullName -Destination (Join-Path $sequence ('f{0:d5}.jpg' -f $i)) }
        Invoke-Ffmpeg @('-framerate', "$fps", '-i', (Join-Path $sequence 'f%05d.jpg'), '-vf', 'scale=1920:1080:flags=lanczos,setsar=1',
            '-c:v', 'libx264', '-preset', 'slow', '-crf', '12', '-pix_fmt', 'yuv420p', (Join-Path $shotsDir "$name.mp4"))
        # The pictures are large; the encoded shot and the run's logs stay.
        Remove-Item -LiteralPath $sequence -Recurse -Force
        Get-ChildItem -LiteralPath $runFolder -Filter 't*.jpg' | Remove-Item -Force
    }
}

# ---------------------------------------------------------------- cutting
$parts = @()
$t = 0.0
$bells = @()
foreach ($step in $cut) {
    $file = Join-Path $out ('part{0:d2}.mp4' -f $parts.Count)
    if ($step.shot) {
        $shot = $shots[$step.shot]
        $length = $shot.for
        $source = Join-Path $shotsDir "$($step.shot).mp4"
        if (-not (Test-Path -LiteralPath $source)) { throw "Shot $($step.shot) has not been filmed yet." }
        $fadeOut = $length - 0.35
        $have = [double](& ($Ffmpeg -replace 'ffmpeg(\.exe)?$', 'ffprobe$1') -v error -show_entries format=duration -of csv=p=0 $source)
        if ($have -lt $shot.from + $length) { throw "Shot $($step.shot) is $have s long; it needs $($shot.from + $length) s (raise its --limit)." }
        Invoke-Ffmpeg @('-ss', "$($shot.from)", '-t', "$length", '-i', $source,
            '-vf', "fps=$fps,scale=1920:1080:flags=lanczos,setsar=1,fade=t=in:st=0:d=0.35:color=$ink,fade=t=out:st=$($fadeOut):d=0.35:color=$ink",
            '-an', '-c:v', 'libx264', '-preset', 'slow', '-crf', '16', '-maxrate', '24M', '-bufsize', '48M', '-pix_fmt', 'yuv420p', $file)
    } else {
        $length = $step.for
        if ($step.end) {
            $draw = "drawtext=fontfile='$font':text='Black Death':fontsize=150:fontcolor=$($bone):x=(w-tw)/2:y=(h-th)/2-60," +
                "drawtext=fontfile='$font':text='2027':fontsize=64:fontcolor=$($red):x=(w-tw)/2:y=h/2+70," +
                "drawtext=fontfile='$font':text='Wishlist on Steam':fontsize=40:fontcolor=$($grey):x=(w-tw)/2:y=h/2+170"
            $fades = "fade=t=in:st=0:d=1.2:color=$ink,fade=t=out:st=$($length - 1.0):d=1.0:color=$ink"
        } else {
            $draw = "drawtext=fontfile='$font':text='$($step.card)':fontsize=84:fontcolor=$($bone):x=(w-tw)/2:y=(h-th)/2"
            $fades = "fade=t=in:st=0.15:d=0.6:color=$ink,fade=t=out:st=$($length - 0.6):d=0.55:color=$ink"
        }
        $bells += [math]::Round($t * 1000)
        Invoke-Ffmpeg @('-f', 'lavfi', '-i', "color=c=$($ink):s=1920x1080:r=$($fps):d=$length", '-vf', "$draw,$fades,setsar=1",
            '-c:v', 'libx264', '-preset', 'slow', '-crf', '14', '-pix_fmt', 'yuv420p', $file)
    }
    $parts += $file
    $t += $length
}
$total = $t
$list = Join-Path $out 'parts.txt'
[IO.File]::WriteAllLines($list, @($parts | ForEach-Object { "file '$($_ -replace '\\', '/')'" }))
$silent = Join-Path $out 'picture.mp4'
Invoke-Ffmpeg @('-f', 'concat', '-safe', '0', '-i', $list, '-c', 'copy', $silent)

# The score: a low drone, a rumble that swells as the Colony grows, and a bell on every card.
$bell = Join-Path $out 'bell.wav'
Invoke-Ffmpeg @('-f', 'lavfi', '-i',
    "aevalsrc='0.30*sin(2*PI*49*t)*exp(-t/5)+0.42*sin(2*PI*98*t)*exp(-t/3.6)+0.30*sin(2*PI*117.6*t)*exp(-t/2.8)+0.22*sin(2*PI*147.3*t)*exp(-t/2.2)+0.30*sin(2*PI*196.4*t)*exp(-t/1.9)+0.14*sin(2*PI*251*t)*exp(-t/1.2)+0.10*sin(2*PI*322*t)*exp(-t/0.8)+0.07*sin(2*PI*411*t)*exp(-t/0.5)+0.25*(random(0)*2-1)*exp(-t/0.012)':s=48000:d=7",
    '-af', 'lowpass=f=3000', '-ac', '2', $bell)
$score = Join-Path $out 'score.wav'
$inputs = @('-f', 'lavfi', '-i', "aevalsrc='0.20*sin(2*PI*55*t)*(0.7+0.3*sin(2*PI*0.13*t))+0.13*sin(2*PI*82.4*t)*(0.6+0.4*sin(2*PI*0.21*t+1))+0.06*sin(2*PI*110.3*t)':s=48000:d=$($total)",
    '-f', 'lavfi', '-i', "anoisesrc=color=brown:amplitude=0.9:sample_rate=48000:duration=$($total)")
$graph = "[0:a]aformat=channel_layouts=stereo,volume=0.8[drone];[1:a]aformat=channel_layouts=stereo,lowpass=f=320,volume='0.05+1.3*pow(t/$($total),1.5)':eval=frame[rumble]"
$mix = '[drone][rumble]'
for ($i = 0; $i -lt $bells.Count; $i++) {
    $inputs += @('-i', $bell)
    $gain = if ($i -eq $bells.Count - 1) { 1.0 } else { 0.7 }
    $graph += ";[$($i + 2):a]adelay=$($bells[$i])|$($bells[$i]),volume=$gain[b$i]"
    $mix += "[b$i]"
}
$graph += ";$($mix)amix=inputs=$($bells.Count + 2):normalize=0:duration=first,afade=t=in:st=0:d=0.8,afade=t=out:st=$($total - 2.0):d=2.0,alimiter=limit=0.8,volume=0.95[score]"
Invoke-Ffmpeg (@($inputs) + @('-filter_complex', $graph, '-map', '[score]', '-t', "$total", $score))

$final = Join-Path $out 'trailer.mp4'
Invoke-Ffmpeg @('-i', $silent, '-i', $score, '-map', '0:v', '-map', '1:a', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', '-shortest', $final)
Get-ChildItem -LiteralPath $out -Filter 'part*.mp4' | Remove-Item -Force
Remove-Item -LiteralPath $list, $silent -Force
Write-Host ("Trailer: {0} ({1:n1} s)" -f $final, $total)
