# Builds the plaag_native GDExtension (the Colony sim, class ColonySim) for
# Windows x64 into res://bin/: the template_debug DLL (editor, debug runs) and
# the template_release DLL (exports). The editor can stay open: the extension
# is reloadable, so Godot works from a copy and the DLLs are not locked.
#
#   powershell -File native/build.ps1            # both targets
#   powershell -File native/build.ps1 -Target template_debug
#   powershell -File native/build.ps1 -Clean     # rebuild everything
#
# Needs Python with SCons (python -m pip install scons), MSVC (Visual Studio
# C++ build tools) and godot-cpp in native/godot-cpp: it is cloned (branch 4.5)
# and its static libraries built the first time.
param(
	[ValidateSet("both", "template_debug", "template_release")]
	[string]$Target = "both",
	[switch]$Clean
)

$ErrorActionPreference = "Stop"
$native = $PSScriptRoot
$cpp = Join-Path $native "godot-cpp"
$targets = if ($Target -eq "both") { @("template_debug", "template_release") } else { @($Target) }

if (-not (Test-Path (Join-Path $cpp "SConstruct"))) {
	Write-Host "Cloning godot-cpp (branch 4.5)..."
	git clone --depth 1 --branch 4.5 https://github.com/godotengine/godot-cpp.git $cpp
	if ($LASTEXITCODE -ne 0) { throw "git clone of godot-cpp failed" }
}

Push-Location $native
try {
	foreach ($t in $targets) {
		$lib = Join-Path $cpp "bin/libgodot-cpp.windows.$t.x86_64.lib"
		if (-not (Test-Path $lib)) {
			Write-Host "Building godot-cpp ($t), once..."
			Push-Location $cpp
			try {
				python -m SCons platform=windows target=$t arch=x86_64
				if ($LASTEXITCODE -ne 0) { throw "godot-cpp build failed ($t)" }
			} finally {
				Pop-Location
			}
		}
		if ($Clean) {
			python -m SCons platform=windows target=$t arch=x86_64 -c
		}
		Write-Host "Building plaag_native ($t)..."
		python -m SCons platform=windows target=$t arch=x86_64
		if ($LASTEXITCODE -ne 0) { throw "plaag_native build failed ($t)" }
	}
} finally {
	Pop-Location
}

# Link leftovers next to the DLLs are not needed by Godot.
Get-ChildItem (Join-Path $native "../bin") -Include *.exp, *.lib -File -Recurse | Remove-Item -Force
Write-Host "Done: bin/plaag_native.windows.<target>.x86_64.dll"
