#requires -Version 7.2
<#
Builds Plaag for Windows and uploads it to Steam with SteamPipe (App 5805230, depot 5805231).
  ./tools/steam/release.ps1 -Setup             # once per machine: copies steamcmd out of the Steamworks SDK
  ./tools/steam/release.ps1 -Login             # once per machine: you type your password and Steam Guard code
  ./tools/steam/release.ps1 -Preview           # dry run: export, smoke test, SteamPipe preview; nothing is uploaded
  ./tools/steam/release.ps1                    # export, smoke test, upload, set live on the beta branch
  ./tools/steam/release.ps1 -Branch playtest   # set live on another beta branch instead
  ./tools/steam/release.ps1 -NoSetLive         # upload without setting it live anywhere (the app's first build)
  ./tools/steam/release.ps1 -Live              # asks first; uploads to the beta branch, then you set it live on default by hand
docs/guidance/steam-release.md explains the branches, the version numbers and the steps done by hand.
Needs PowerShell 7: from Windows PowerShell 5.1 run  pwsh -NoProfile -File ./tools/steam/release.ps1 <switches>
The build is always cut from a commit (HEAD unless -Commit is given), never from uncommitted files.
steamcmd and its login token stay in -SteamRoot, outside the repository; nothing here stores a password.
#>
[CmdletBinding(DefaultParameterSetName = 'Release')]
param(
    [Parameter(ParameterSetName = 'Release')][switch]$Preview,
    [Parameter(ParameterSetName = 'Release')][ValidatePattern('^[A-Za-z0-9_-]+$')][string]$Branch = 'beta',
    [Parameter(ParameterSetName = 'Release')][switch]$Live,
    [Parameter(ParameterSetName = 'Release')][switch]$NoSetLive,
    [Parameter(ParameterSetName = 'Release')][string]$Commit = 'HEAD',
    [Parameter(ParameterSetName = 'Release')][string]$Note = '',
    [Parameter(ParameterSetName = 'Release')][switch]$SkipSmoke,
    [Parameter(ParameterSetName = 'Release')][switch]$SkipSteam,
    [Parameter(ParameterSetName = 'Release')][string]$ImportCache,
    [Parameter(ParameterSetName = 'Setup', Mandatory)][switch]$Setup,
    [Parameter(ParameterSetName = 'Login', Mandatory)][switch]$Login,
    [string]$SteamUser = $env:PLAAG_STEAM_USER,
    [string]$Sdk = $(if ($env:STEAMWORKS_SDK) { $env:STEAMWORKS_SDK } else { 'C:/Users/Home/Desktop/steamworks/sdk' }),
    [string]$SteamRoot = $(if ($env:PLAAG_STEAMCMD_ROOT) { $env:PLAAG_STEAMCMD_ROOT } else { Join-Path $env:LOCALAPPDATA 'Plaag/steamcmd' }),
    [string]$Godot = $env:GODOT_EXE,
    [ValidateRange(1, 7200)][int]$TimeoutSeconds = 1800,
    [ValidateRange(1, 3600)][int]$LockWaitSeconds = 600
)
$ErrorActionPreference = 'Stop'
if (-not $IsWindows) { throw 'The Steam release pipeline builds the Windows depot and runs on Windows only.' }
$repo = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$appId = '5805230'
$depotId = '5805231'
$preset = 'Windows Desktop'
$exeName = 'Plaag.exe'
$steamcmd = Join-Path $SteamRoot 'steamcmd.exe'
$userFile = Join-Path $SteamRoot 'plaag_steam_user.txt'
$buildsPage = "https://partner.steamgames.com/apps/builds/$appId"

function Get-SteamUser([switch]$Ask) {
    if ($SteamUser) { return $SteamUser.Trim() }
    if (Test-Path -LiteralPath $userFile) { return (Get-Content -LiteralPath $userFile -Raw).Trim() }
    if ($Ask) { return (Read-Host 'Steam account name for steamcmd').Trim() }
    throw "No Steam account name. Run ./tools/steam/release.ps1 -Login once, or pass -SteamUser."
}

# ---- One-off machine setup: steamcmd from the SDK, then a login typed by a person. ----
if ($Setup) {
    $source = Join-Path $Sdk 'tools/ContentBuilder/builder/steamcmd.exe'
    if (-not (Test-Path -LiteralPath $steamcmd)) {
        if (-not (Test-Path -LiteralPath $source)) { throw "steamcmd.exe was not found in the Steamworks SDK at $source; pass -Sdk <folder>." }
        [IO.Directory]::CreateDirectory($SteamRoot) | Out-Null
        Copy-Item -LiteralPath $source -Destination $steamcmd
        Write-Host "Copied steamcmd.exe from the SDK to $SteamRoot"
    }
    # steamcmd fetches the rest of itself from Valve on its first start.
    & $steamcmd +quit
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne 7) { throw "steamcmd's first start failed (exit $LASTEXITCODE)." }
    Write-Host "steamcmd is ready in $SteamRoot. Next, in your own terminal: pwsh -NoProfile -File ./tools/steam/release.ps1 -Login"
    return
}
if ($Login) {
    if (-not (Test-Path -LiteralPath $steamcmd)) { throw 'Run ./tools/steam/release.ps1 -Setup first.' }
    $user = Get-SteamUser -Ask
    if (-not $user) { throw 'No account name given.' }
    [IO.File]::WriteAllText($userFile, $user)
    Write-Host "steamcmd now asks for the password of '$user' and the Steam Guard code. They go to Steam only; this script never sees them."
    & $steamcmd +login $user +quit
    if ($LASTEXITCODE -ne 0) { throw "steamcmd login failed (exit $LASTEXITCODE)." }
    Write-Host 'Logged in. Later runs use the cached login and never ask for the password.'
    return
}

# ---- Release ----
if ($Branch -in @('default', 'public')) { throw "Steam does not let a script set the default branch live. Use -Live and set it live by hand in Steamworks." }
if ($Live -and $Preview) { throw '-Live uploads; -Preview never does. Choose one.' }
if ($Live -and $SkipSteam) { throw '-Live needs the upload; drop -SkipSteam.' }
if ($Live -and $NoSetLive) { throw '-Live sets the build live on a beta branch; drop -NoSetLive.' }
if (-not $Godot) {
    $default = 'C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe'
    $Godot = if (Test-Path -LiteralPath $default) { $default } else { (Get-Command godot -CommandType Application -ErrorAction SilentlyContinue).Source }
}
if (-not $Godot) { throw 'Supply -Godot <executable> or set GODOT_EXE.' }
$Godot = (Get-Command $Godot -CommandType Application).Source
# As in tests/run_tests.ps1: run the engine itself, not the console stub, so a kill reaches it.
if ($Godot.EndsWith('_console.exe', [StringComparison]::OrdinalIgnoreCase)) {
    $engine = $Godot.Substring(0, $Godot.Length - '_console.exe'.Length) + '.exe'
    if (-not (Test-Path -LiteralPath $engine)) { throw "Console launcher requires its sibling engine: $engine" }
    $Godot = $engine
}
$engineVersion = (Get-Item -LiteralPath $Godot).VersionInfo.ProductVersion
$templates = Join-Path $env:APPDATA 'Godot/export_templates/4.6.3.stable'
if (-not (Test-Path -LiteralPath (Join-Path $templates 'windows_release_x86_64.exe'))) {
    throw "Godot 4.6.3 export templates are missing from $templates. Install them from the editor (Editor > Manage Export Templates)."
}
if (-not $SkipSteam -and -not (Test-Path -LiteralPath $steamcmd)) { throw 'steamcmd is not set up on this machine: run ./tools/steam/release.ps1 -Setup, then -Login.' }

# The commit, its version and its build number.
function Invoke-Git { $out = & git -C $repo @args; if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed." }; $out }
$sha = (Invoke-Git rev-parse --verify "$Commit^{commit}").Trim()
$short = $sha.Substring(0, 8)
$base = ((Invoke-Git show "${sha}:tools/steam/version.txt") -join '').Trim()
if ($base -notmatch '^\d+\.\d+\.\d+$') { throw "tools/steam/version.txt at $short must hold MAJOR.MINOR.PATCH, not '$base'." }
$buildNumber = [int](Invoke-Git rev-list --count $sha).Trim()
if ($buildNumber -gt 65535) { throw 'The build number no longer fits a Windows file version; raise MINOR and count from a tag.' }
$version = "$base.$buildNumber"
$head = (Invoke-Git rev-parse HEAD).Trim()
if ($sha -eq $head -and (Invoke-Git status --porcelain)) { Write-Warning "Uncommitted changes are not in this build; it is cut from $short." }
$target = if ($Preview) { 'preview' } elseif ($SkipSteam) { 'local' } elseif ($NoSetLive) { 'unset' } else { $Branch }
$description = "Plaag $version $short $target"
if ($Note) { $description += " - $Note" }
Write-Host "Plaag $version from $short ($target), Godot $engineVersion"

if ($Live) {
    Write-Host "-Live: $version goes up and live on the '$Branch' branch. Making it live for everyone on 'default' is then done by hand in Steamworks."
    $answer = Read-Host "Type 'live $version' to go on"
    if ($answer -ne "live $version") { throw 'Not confirmed; nothing was built or uploaded.' }
}

# Folders: all below builds/, which git and the Godot editor both ignore.
$steamBuilds = [IO.Path]::GetFullPath((Join-Path $repo 'builds/steam'))
$source = Join-Path $steamBuilds 'source'
$content = Join-Path $steamBuilds 'content'
$output = Join-Path $steamBuilds 'output'
$runDir = Join-Path $steamBuilds ('runs/{0}-{1}-{2}' -f [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss'), $version, $target)
$isolated = Join-Path $steamBuilds 'appdata'
foreach ($dir in @((Join-Path $repo 'builds'), $source, $output, $runDir, $isolated)) { [IO.Directory]::CreateDirectory($dir) | Out-Null }
$marker = Join-Path $repo 'builds/.gdignore'
if (-not (Test-Path -LiteralPath $marker)) { [IO.File]::WriteAllText($marker, '') }
# The user's rule: only the current and the last version stay on disk, for run logs and
# releases alike. Every folder named with a version that is neither this run's nor the newest
# other one is deleted (folders without a version are left alone).
function Limit-Versions([string]$Dir) {
    if (-not (Test-Path -LiteralPath $Dir)) { return }
    $folders = @(Get-ChildItem -LiteralPath $Dir -Directory | ForEach-Object {
        if ($_.Name -match '(?:^|-)(\d+\.\d+\.\d+\.\d+)(?:-|$)') { [pscustomobject]@{ Dir = $_; Version = [version]$Matches[1] } } })
    $last = $folders.Version | Where-Object { $_ -ne [version]$version } | Sort-Object -Descending -Unique | Select-Object -First 1
    $folders | Where-Object { $_.Version -ne [version]$version -and $_.Version -ne $last } |
        ForEach-Object { Remove-Item -LiteralPath $_.Dir.FullName -Recurse -Force }
}
Limit-Versions (Join-Path $steamBuilds 'runs')

# 1. A clean source: exactly the commit's game files, plus the reusable import cache.
$watch = [Diagnostics.Stopwatch]::StartNew()
Get-ChildItem -LiteralPath $source -Force | Where-Object Name -ne '.godot' | Remove-Item -Recurse -Force
$tar = Join-Path $steamBuilds 'source.tar'
Invoke-Git archive --format=tar -o $tar $sha -- . ':(exclude)docs' ':(exclude)tools' ':(exclude)native' ':(exclude).claude' | Out-Null
& (Join-Path $env:SystemRoot 'System32/tar.exe') -xf $tar -C $source
if ($LASTEXITCODE -ne 0) { throw 'Extracting the source archive failed.' }
Remove-Item -LiteralPath $tar
$cache = Join-Path $source '.godot'
if (-not (Test-Path -LiteralPath $cache)) {
    if (-not $ImportCache) { $ImportCache = Join-Path $repo '.godot' }
    if (Test-Path -LiteralPath $ImportCache) {
        Write-Host "Seeding the import cache from $ImportCache"
        & robocopy $ImportCache $cache /E /NFL /NDL /NJH /NJS /NP /R:1 /W:1 | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "Copying the import cache failed (robocopy $LASTEXITCODE)." }
    }
}
$presets = Join-Path $source 'export_presets.cfg'
$presetText = [IO.File]::ReadAllText($presets)
if ($presetText -notmatch "(?m)^name=`"$preset`"") { throw "Commit $short has no '$preset' export preset." }
# 2. Stamp the version into the project and the executable's file properties.
$utf8 = [Text.UTF8Encoding]::new($false)
$presetText = $presetText -replace '(?m)^application/(file|product)_version=.*$', "application/`$1_version=`"$version`""
[IO.File]::WriteAllText($presets, $presetText, $utf8)
$projectFile = Join-Path $source 'project.godot'
$project = [IO.File]::ReadAllText($projectFile)
$project = if ($project -match '(?m)^config/version=') { $project -replace '(?m)^config/version=.*$', "config/version=`"$version`"" }
           else { $project -replace '(?m)^(config/name=.*)$', "`$1`nconfig/version=`"$version`"" }
[IO.File]::WriteAllText($projectFile, $project, $utf8)
Write-Host ('Source ready in {0:F0}s: {1}' -f $watch.Elapsed.TotalSeconds, $source)

# The editor reads export templates from APPDATA. Give it an isolated APPDATA holding a copy of
# the one template it needs, so no export touches the editor settings or saves of this machine.
$isoTemplates = Join-Path $isolated 'Godot/export_templates/4.6.3.stable'
[IO.Directory]::CreateDirectory($isoTemplates) | Out-Null
foreach ($name in @('version.txt', 'windows_release_x86_64.exe')) {
    $from = Get-Item -LiteralPath (Join-Path $templates $name)
    $to = Join-Path $isoTemplates $name
    if (-not (Test-Path -LiteralPath $to) -or (Get-Item -LiteralPath $to).Length -ne $from.Length) { Copy-Item -LiteralPath $from.FullName -Destination $to -Force }
}

# Engine jobs take both runner slots (tests/run_tests.ps1), so they never share the machine.
function Open-AllSlots {
    $root = Join-Path ([IO.Path]::GetTempPath()) 'plaag-godot-test-slots'
    [IO.Directory]::CreateDirectory($root) | Out-Null
    $held = @()
    $wait = [Diagnostics.Stopwatch]::StartNew()
    try {
        foreach ($slot in 0..1) {
            while ($true) {
                try { $held += [IO.File]::Open((Join-Path $root "$slot.lock"), 'OpenOrCreate', 'ReadWrite', 'None'); break }
                catch [IO.IOException] { }
                if ($wait.Elapsed.TotalSeconds -ge $LockWaitSeconds) { throw 'Timed out waiting for both Godot slots; another engine job is running.' }
                Start-Sleep -Milliseconds 200
            }
        }
        return $held
    } catch { foreach ($handle in $held) { $handle.Dispose() }; throw }
}

# Errors after a line matching -LateAfter are listed apart and do not fail a step; script and
# parse errors always count.
function Invoke-Engine([string]$Exe, [string]$Name, [string[]]$EngineArgs, [string]$AppData, [int]$Timeout, [string]$LateAfter = '') {
    $start = [Diagnostics.ProcessStartInfo]::new($Exe)
    $start.WorkingDirectory = Split-Path $Exe -Parent
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.Environment['APPDATA'] = $AppData
    $start.Environment['LOCALAPPDATA'] = Join-Path $AppData 'local'
    $start.Environment['XDG_DATA_HOME'] = Join-Path $AppData 'xdg-data'
    $start.Environment['XDG_CONFIG_HOME'] = Join-Path $AppData 'xdg-config'
    $start.Environment['XDG_CACHE_HOME'] = Join-Path $AppData 'xdg-cache'
    $log = Join-Path $runDir "$Name.log"
    foreach ($arg in @('--log-file', $log) + $EngineArgs) { $start.ArgumentList.Add($arg) }
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $process = [Diagnostics.Process]::Start($start)
    try {
        $out = $process.StandardOutput.ReadToEndAsync()
        $err = $process.StandardError.ReadToEndAsync()
        if (-not $process.WaitForExit($Timeout * 1000)) { throw "$Name timed out after $Timeout seconds." }
        $process.WaitForExit()
        $text = $out.GetAwaiter().GetResult() + $err.GetAwaiter().GetResult()
        [IO.File]::WriteAllText((Join-Path $runDir "$Name.out.log"), $text)
        $streams = @(, @($text -split "`r?`n"))
        if (Test-Path -LiteralPath $log) { $streams += , @(Get-Content -LiteralPath $log) }
        $errors = [Collections.Generic.List[string]]::new(); $late = [Collections.Generic.List[string]]::new(); $warnings = @{}
        foreach ($stream in $streams) {
            $after = $false
            foreach ($raw in $stream) {
                $line = $raw -replace '\x1b\[[0-9;]*m', ''
                if ($LateAfter -and $line -match $LateAfter) { $after = $true }
                if ($line -match '^WARNING:') { $warnings[$line] = 1; continue }
                if ($line -match '^SCRIPT ERROR:|Parse Error') { if (-not $errors.Contains($line)) { $errors.Add($line) }; continue }
                if ($line -notmatch '^(ERROR:|SHADER ERROR:)') { continue }
                if ($after) { if (-not $late.Contains($line)) { $late.Add($line) } }
                elseif (-not $errors.Contains($line)) { $errors.Add($line) }
            }
        }
        return [pscustomobject]@{ Name = $Name; ExitCode = $process.ExitCode; Errors = @($errors); Late = @($late); Warnings = $warnings.Count; Seconds = $clock.Elapsed.TotalSeconds }
    } finally {
        if (-not $process.HasExited) { $process.Kill($true); $process.WaitForExit(5000) | Out-Null }
        $process.Dispose()
    }
}

function Write-Step($result, [switch]$ErrorsFail) {
    $failed = $result.ExitCode -ne 0 -or ($ErrorsFail -and $result.Errors.Count)
    $line = '{0} {1} {2:F0}s exit {3}' -f $(if ($failed) { 'FAIL' } else { 'PASS' }), $result.Name, $result.Seconds, $result.ExitCode
    if ($result.Errors.Count) { $line += " [errors: $($result.Errors.Count)]" }
    if ($result.Late.Count) { $line += " [after the pack: $($result.Late.Count)]" }
    if ($result.Warnings) { $line += " [warnings: $($result.Warnings)]" }
    Write-Host $line
    foreach ($e in @($result.Errors | Select-Object -First 8)) { Write-Host "  $e" }
    foreach ($e in @($result.Late | Select-Object -First 4)) { Write-Host "  (after the pack) $e" }
    if ($failed) { throw "$($result.Name) failed; logs in $runDir" }
}

# 3. Import, export and smoke test, holding both engine slots.
$held = @(Open-AllSlots)
try {
    # A first import can log errors before the GDExtension classes register; the export decides.
    # The editor shuts down after writing the pack and its dummy renderer then compiles shaders
    # whose global uniforms (ink_look) only the game's InkStyle autoload registers: those come
    # after the pack, and the smoke test runs the real game.
    Write-Step (Invoke-Engine $Godot 'import' @('--headless', '--editor', '--import', '--path', $source) $isolated $TimeoutSeconds)
    if (Test-Path -LiteralPath $content) { Remove-Item -LiteralPath $content -Recurse -Force }
    [IO.Directory]::CreateDirectory($content) | Out-Null
    Write-Step (Invoke-Engine $Godot 'export' @('--headless', '--path', $source, '--export-release', $preset, (Join-Path $content $exeName)) $isolated $TimeoutSeconds '\[ DONE \].*savepack') -ErrorsFail
    foreach ($file in @($exeName, 'Plaag.pck', 'plaag_native.windows.template_release.x86_64.dll')) {
        if (-not (Test-Path -LiteralPath (Join-Path $content $file))) { throw "The export is missing $file; logs in $runDir" }
    }
    $stamped = (Get-Item -LiteralPath (Join-Path $content $exeName)).VersionInfo.FileVersion
    if ($stamped -ne $version) { Write-Warning "Plaag.exe carries file version '$stamped', not $version." }
    if (-not $SkipSmoke) {
        # The exported game itself, headless, with throwaway user data: the title, then a run.
        $smokeData = Join-Path $runDir 'smoke-appdata'
        $game = Join-Path $content $exeName
        Write-Step (Invoke-Engine $game 'smoke-title' @('--headless', '--audio-driver', 'Dummy', '--quit-after', '300') $smokeData 300) -ErrorsFail
        Write-Step (Invoke-Engine $game 'smoke-run' @('--headless', '--audio-driver', 'Dummy', '--fixed-fps', '30', '--quit-after', '900', '--', '--seed=43') $smokeData 600) -ErrorsFail
    }
} finally { foreach ($handle in $held) { $handle.Dispose() } }
$files = @(Get-ChildItem -LiteralPath $content -Recurse -File)
Write-Host ('Content: {0} files, {1:F1} MB in {2}' -f $files.Count, (($files | Measure-Object Length -Sum).Sum / 1MB), $content)
$files | ForEach-Object { '{0,12} {1}' -f $_.Length, $_.FullName.Substring($content.Length + 1) } | Set-Content -LiteralPath (Join-Path $runDir 'content.txt')

function Add-ReleaseLog([string]$Outcome) {
    $line = '{0} {1} {2} {3} {4}' -f [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ'), $version, $short, $target, $Outcome
    [IO.File]::AppendAllText((Join-Path $steamBuilds 'releases.log'), "$line`n")
}
if ($SkipSteam) { Add-ReleaseLog 'exported'; Write-Host "Exported $version; SteamPipe skipped."; return }

# 4. SteamPipe: this run's copy of the committed app build, with absolute folders.
$appVdf = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "app_build_$appId.vdf"))
function Set-VdfValue([string]$Text, [string]$Key, [string]$Value) {
    # steamcmd reads VDF strings raw (its own samples end paths in \"), so quotes are dropped, not escaped.
    $escaped = $Value.Replace('"', "'")
    $pattern = '(?m)^(\s*"' + [regex]::Escape($Key) + '"\s+)"[^"\r\n]*"'
    if ($Text -notmatch $pattern) { throw "app_build_$appId.vdf has no $Key." }
    return [regex]::Replace($Text, $pattern, { param($m) $m.Groups[1].Value + '"' + $escaped + '"' })
}
$appVdf = Set-VdfValue $appVdf 'Desc' $description
$appVdf = Set-VdfValue $appVdf 'Preview' $(if ($Preview) { '1' } else { '0' })
$appVdf = Set-VdfValue $appVdf 'SetLive' $(if ($Preview -or $NoSetLive) { '' } else { $Branch })
$appVdf = Set-VdfValue $appVdf 'ContentRoot' "$content\"
$appVdf = Set-VdfValue $appVdf 'BuildOutput' "$output\"
$appVdf = Set-VdfValue $appVdf $depotId (Join-Path $PSScriptRoot "depot_build_$depotId.vdf")
$runVdf = Join-Path $runDir "app_build_$appId.vdf"
[IO.File]::WriteAllText($runVdf, $appVdf, $utf8)
$user = Get-SteamUser
Write-Host "SteamPipe $(if ($Preview) { 'preview (nothing is uploaded)' } elseif ($NoSetLive) { 'upload, not set live' } else { "upload, live on '$Branch'" })"
$steamLog = Join-Path $runDir 'steamcmd.log'
# The cached login only: with no token steamcmd fails instead of asking for a password.
& $steamcmd '+@ShutdownOnFailedCommand' 1 '+@NoPromptForPassword' 1 +login $user +run_app_build $runVdf +quit 2>&1 | Tee-Object -FilePath $steamLog
$steamExit = $LASTEXITCODE
$log = Get-Content -LiteralPath $steamLog -Raw
if ($steamExit -ne 0 -or $log -notmatch 'Successfully finished AppID') {
    Add-ReleaseLog 'failed'
    # steamcmd echoes '@NoPromptForPassword', so match its failure lines, not the word.
    if ($log -match 'Login Failure|Invalid Password|[Cc]ached credentials|Steam Guard|Two-factor|password:') { throw 'steamcmd has no valid cached login: run ./tools/steam/release.ps1 -Login in your own terminal.' }
    if ($log -match 'Access Denied') { throw "The Steam account has no SteamPipe rights for app $appId (anonymous never has); see $steamLog" }
    throw "SteamPipe failed (exit $steamExit); see $steamLog"
}
$buildId = if ($log -match 'BuildID (\d+)') { $Matches[1] } else { '?' }
if ($Preview) {
    Add-ReleaseLog 'preview'
    Write-Host "PASS preview: $version would upload as shown in $output; nothing left this machine."
    return
}
Add-ReleaseLog "uploaded BuildID $buildId"
# Keep what was uploaded beside the version before it; builds/steam/content is the next export's.
# One folder per version: uploading the same version to another branch replaces it.
$releases = Join-Path $steamBuilds 'releases'
$kept = Join-Path $releases $version
[IO.Directory]::CreateDirectory($releases) | Out-Null
if (Test-Path -LiteralPath $kept) { Remove-Item -LiteralPath $kept -Recurse -Force }
Move-Item -LiteralPath $content -Destination $kept
Limit-Versions $releases
Write-Host "PASS upload: BuildID $buildId, $version, $(if ($NoSetLive) { 'not live on any branch' } else { "live on '$Branch'" }). $buildsPage"
if ($Live) {
    Write-Host "To make it live for everyone: open $buildsPage, find BuildID $buildId and set it live on 'default'."
    Write-Host 'Steamworks asks you to confirm there. Nobody else, script or agent, takes that step.'
}
