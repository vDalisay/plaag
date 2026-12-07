#requires -Version 7.2
<#
Cuts the Steam trailer from the real game.
  ./tools/steam/trailer.ps1                    # film every shot, then cut
  ./tools/steam/trailer.ps1 -Only bell,ship    # film only these shots again, then cut
  ./tools/steam/trailer.ps1 -FilmOnly -Only x  # film without cutting
  ./tools/steam/trailer.ps1 -CutOnly           # cut again from the shots already filmed
Each shot is a rendered Endless run on the hidden desktop through tests/run_tests.ps1 -FixedFps. The probe's
--frames recorder (scripts/modes/endless/frame_film.gd) saves every frame of a fixed 30 fps step, so a slow
frame never shows, and --frames-slow gives slow motion. The cut and its score are made here with ffmpeg
(FFMPEG or -Ffmpeg names it) and trailer_score.cs. Everything lands in builds/trailer/, which git ignores:
shots/<name>.mp4 are the filmed shots, trailer.mp4 is the cut (1920x1080, 30 fps, H.264 and AAC).
#>
[CmdletBinding()]
param(
    [string]$Ffmpeg = $env:FFMPEG,
    [string[]]$Only,
    [switch]$CutOnly,
    [switch]$FilmOnly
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

# ---------------------------------------------------------------- the shots
# Each shot is one Endless run filmed whole for `seconds` into shots/<name>.mp4; the cut picks moments from it.
# --perf-adults=<n> sets the Colony's Adults (--start-colony does not reach Endless); --start-at and --limit count
# Round seconds. Early in a Round the street holds one threat at a time; by ten minutes the town's marks bury the
# picture. --raid=<hunter>:<build>:<rats> stages a fight with an Exterminator or a Church boss in its square; a
# boss fight holds the view wide on its square, so --frames-zoom draws it closer (and pushes in on the first shot).
$fps = 30
$shots = [ordered]@{
    still       = @{ seconds = 9; args = @('--endless-probe', '--god', '--no-hud', '--seed=43', '--frames-zoom=0.85:0.45') }
    alone       = @{ seconds = 12; args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=43', '--frames-zoom=0.6') }
    colony      = @{ seconds = 14; args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=7', '--perf-adults=120', '--full-crowd', '--start-at=30', '--frames-zoom=0.7') }
    river       = @{ seconds = 20; args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=11', '--perf-adults=520', '--full-crowd', '--start-at=60') }
    town        = @{ seconds = 24; args = @('--endless-probe', '--town-probe', '--bot', '--god', '--no-hud', '--seed=19', '--start-at=120', '--town-send=archers:1@121', '--frames-zoom=0.75') }
    catcher     = @{ seconds = 30; args = @('--endless-probe', '--god', '--no-hud', '--seed=5', '--raid=catcher:typical:140', '--raid-endurance', '--frames-zoom=0.5') }
    executioner = @{ seconds = 30; args = @('--endless-probe', '--god', '--no-hud', '--seed=9', '--raid=executioner:strong:240', '--raid-endurance', '--frames-zoom=0.5') }
    inquisitor  = @{ seconds = 30; args = @('--endless-probe', '--god', '--no-hud', '--seed=13', '--raid=inquisitor:strong:380', '--raid-endurance', '--frames-zoom=0.5') }
    bell        = @{ seconds = 30; args = @('--endless-probe', '--god', '--no-hud', '--seed=17', '--raid=bell:strong:480', '--raid-endurance', '--frames-zoom=0.55') }
    archangel   = @{ seconds = 35; args = @('--endless-probe', '--god', '--no-hud', '--seed=23', '--raid=archangel:strong:900', '--raid-endurance', '--frames-zoom=0.6') }
    hellmouth   = @{ seconds = 20; args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=21', '--preview-build=hellmouth', '--perf-adults=350') }
    ship        = @{ seconds = 22; args = @('--endless-probe', '--bot', '--god', '--no-hud', '--seed=43', '--preview-build=ship', '--hold-stage=1') }
}

# ---------------------------------------------------------------- the cut
# No words until the end: the street tells it. One rat in the quiet; the Colony pouring through the town; the
# Church sending its hunters and its saints; the great things waking; then black, silence, and the store's capsule.
# A clip keeps `for` seconds from `from` seconds into its shot. `on` is the score's mark on the cut into it (hit or
# tick), `marks` are marks inside it (seconds from its start), `level` the dread (0..1) the score has reached by its
# end, `fade` a fade from the page's ink at its start. `riser` starts the climb into the drop; `drop` is black and
# silence; `title` is the end card: main_capsule.png (the store's main capsule) coming up out of the black.
$cut = @(
    # The quiet: one rat in the lantern light, then its first kill.
    @{ shot = 'still'; from = 4.5; for = 4.5; fade = 1.5; level = 0.08 }
    @{ shot = 'alone'; from = 1.2; for = 2.6; level = 0.2; marks = @(, @(1.1, 'sting')) }
    # The Colony grows, each cut wider than the last.
    @{ shot = 'colony'; from = 2.0; for = 3.4; on = 'hit'; level = 0.4 }
    @{ shot = 'river'; from = 1.6; for = 4.0; on = 'hit'; level = 0.55 }
    # The Church answers, faster and faster.
    @{ shot = 'catcher'; from = 24.8; for = 2.2; on = 'hit'; level = 0.62 }
    @{ shot = 'inquisitor'; from = 11.5; for = 2.2; on = 'tick'; level = 0.68 }
    @{ shot = 'executioner'; from = 27.4; for = 2.2; on = 'hit'; level = 0.74 }
    @{ shot = 'bell'; from = 11.0; for = 2.2; on = 'tick'; level = 0.8 }
    # The great things wake, and the Archangel comes down.
    @{ shot = 'hellmouth'; from = 6.0; for = 3.0; on = 'hit'; level = 0.86; riser = $true }
    @{ shot = 'ship'; from = 2.0; for = 2.6; on = 'hit'; level = 0.9 }
    @{ shot = 'archangel'; from = 9.0; for = 4.0; on = 'hit'; level = 0.95 }
    @{ shot = 'inquisitor'; from = 27.0; for = 0.45; on = 'tick'; level = 0.97 }
    @{ shot = 'executioner'; from = 28.4; for = 0.4; on = 'tick'; level = 0.98 }
    @{ shot = 'river'; from = 8.0; for = 0.4; on = 'tick'; level = 0.99 }
    @{ shot = 'archangel'; from = 24.4; for = 0.6; on = 'tick'; level = 1.0 }
    @{ drop = 0.9 }
    @{ title = 7.0 }
)
$ink = '0x191512'
# The end card is the capsule's own black and its letters' tan, so the art has no edge against the frame.
$night = '0x120e0b'; $tan = '0xeeb870'
$capsule = Join-Path $PSScriptRoot 'main_capsule.png'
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
        $frameArgs = @($shot.args) + "--frames=$([int]($shot.seconds * $fps))"
        for ($try = 1; $try -le 12; $try++) {
            $log = & $runner -Check endless -Rendered -Resolution 1920x1080 -FixedFps -TimeoutSeconds 1800 -LockWaitSeconds 600 -Arguments $frameArgs *>&1 | Out-String
            if ($log -notmatch 'Timed out waiting for \d+ Godot slot') { break }
            Write-Host "   the Godot slots are busy; waiting again ($try)"
        }
        $runFolder = if ($log -match 'Logs and isolated user data: (\S+)') { Join-Path $Matches[1] 'endless' }
        if (-not $runFolder -or -not (Test-Path -LiteralPath (Join-Path $runFolder 'f000000.jpg'))) { Write-Host $log; throw "Shot $name was not filmed." }
        $count = @(Get-ChildItem -LiteralPath $runFolder -Filter 'f*.jpg').Count
        if ($log -notmatch 'PASS endless') { Write-Warning "The run of $name did not pass ($count frames); its frames are used anyway. Logs: $runFolder" }
        Invoke-Ffmpeg @('-framerate', "$fps", '-i', (Join-Path $runFolder 'f%06d.jpg'), '-vf', 'scale=1920:1080:flags=lanczos,setsar=1',
            '-c:v', 'libx264', '-preset', 'slow', '-crf', '14', '-pix_fmt', 'yuv420p', (Join-Path $shotsDir "$name.mp4"))
        Write-Host ("   {0}: {1} frames, {2:n1} s" -f $name, $count, ($count / $fps))
        # The pictures are large; the encoded shot and the run's logs stay.
        Get-ChildItem -LiteralPath $runFolder -Filter 'f*.jpg' | Remove-Item -Force
    }
}
if ($FilmOnly) { return }

# ---------------------------------------------------------------- cutting
$ffprobe = $Ffmpeg -replace 'ffmpeg(\.exe)?$', 'ffprobe$1'
$parts = @()
$t = 0.0
$cueTimes = @(); $cueKinds = @()
$keyTimes = @(0.0); $keyValues = @(0.0)
$riserFrom = -1.0; $riserTo = -1.0
$encode = @('-an', '-c:v', 'libx264', '-preset', 'slow', '-crf', '17', '-maxrate', '16M', '-bufsize', '32M', '-pix_fmt', 'yuv420p')
foreach ($clip in $cut) {
    $file = Join-Path $out ('part{0:d2}.mp4' -f $parts.Count)
    if ($clip.shot) {
        $length = $clip.for
        $source = Join-Path $shotsDir "$($clip.shot).mp4"
        if (-not (Test-Path -LiteralPath $source)) { throw "Shot $($clip.shot) has not been filmed yet." }
        $have = [double](& $ffprobe -v error -show_entries format=duration -of csv=p=0 $source)
        if ($have -lt $clip.from + $length) { throw "Shot $($clip.shot) is $have s long; the cut needs $($clip.from + $length) s of it." }
        $vf = "fps=$fps,scale=1920:1080:flags=lanczos,setsar=1"
        if ($clip.fade) { $vf += ",fade=t=in:st=0:d=$($clip.fade):color=$ink" }
        Invoke-Ffmpeg (@('-ss', "$($clip.from)", '-t', "$length", '-i', $source, '-vf', $vf) + $encode + $file)
        if ($clip.on) { $cueTimes += $t; $cueKinds += $clip.on }
        foreach ($mark in @($clip.marks)) { if ($mark) { $cueTimes += $t + $mark[0]; $cueKinds += $mark[1] } }
        if ($clip.riser) { $riserFrom = $t }
        $keyTimes += $t + $length; $keyValues += $clip.level
    } elseif ($clip.drop) {
        $length = $clip.drop
        Invoke-Ffmpeg (@('-f', 'lavfi', '-i', "color=c=$($night):s=1920x1080:r=$($fps):d=$length", '-vf', 'setsar=1') + $encode + $file)
        $cueTimes += $t; $cueKinds += 'drop'
        if ($riserFrom -ge 0) { $riserTo = $t }
    } else {
        # The bell tolls in the black; the capsule comes up slowly out of it, then the ask under its name.
        $length = $clip.title
        if (-not (Test-Path -LiteralPath $capsule)) { throw "The end card needs the store's main capsule at $capsule." }
        $up = { param($at, $over) "alpha='if(lt(t,$at),0,if(lt(t,$($at + $over)),(t-$at)/$over,1))'" }
        # The capsule fills the frame's height; its name sits right of centre, so the ask goes under it.
        $card = "[1:v]scale=-2:1080:flags=lanczos,format=rgba[art];[0:v][art]overlay=x=(W-w)/2:y=0:shortest=1," +
            "fade=t=in:st=0.3:d=2.2:color=$night," +
            "drawtext=fontfile='$font':text='Wishlist on Steam':fontsize=46:fontcolor=$($tan):x=1372-tw/2:y=884:$(& $up 3.0 1.0)," +
            "fade=t=out:st=$($length - 1.2):d=1.2:color=$night,setsar=1"
        Invoke-Ffmpeg (@('-f', 'lavfi', '-i', "color=c=$($night):s=1920x1080:r=$($fps):d=$length",
            '-loop', '1', '-framerate', "$fps", '-t', "$length", '-i', $capsule, '-filter_complex', $card) + $encode + $file)
        $cueTimes += $t; $cueKinds += 'title'
    }
    $parts += $file
    $t += $length
}
$total = $t
$keyTimes += $total; $keyValues += 1.0
$list = Join-Path $out 'parts.txt'
[IO.File]::WriteAllLines($list, @($parts | ForEach-Object { "file '$($_ -replace '\\', '/')'" }))
$silent = Join-Path $out 'picture.mp4'
Invoke-Ffmpeg @('-f', 'concat', '-safe', '0', '-i', $list, '-c', 'copy', $silent)

# The score is made from the cut: its marks, its dread and its drop (trailer_score.cs).
if (-not ('TrailerScore' -as [type])) { Add-Type -Path (Join-Path $PSScriptRoot 'trailer_score.cs') }
$score = Join-Path $out 'score.wav'
[TrailerScore]::Render($score, $total, [double[]]$cueTimes, [string[]]$cueKinds, [double[]]$keyTimes, [double[]]$keyValues, $riserFrom, $riserTo, 7)

$final = Join-Path $out 'trailer.mp4'
Invoke-Ffmpeg @('-i', $silent, '-i', $score, '-map', '0:v', '-map', '1:a', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', '-shortest', $final)
Get-ChildItem -LiteralPath $out -Filter 'part*.mp4' | Remove-Item -Force
Remove-Item -LiteralPath $list, $silent -Force
Write-Host ("Trailer: {0} ({1:n1} s)" -f $final, $total)
