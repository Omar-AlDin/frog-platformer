# Runs every tests/test_*.gd headless and reports failures.
# Usage (from the project root):
#   ./tests/run_tests.ps1 -Godot "C:\path\to\Godot_v4.7-stable_win64_console.exe"
#   ./tests/run_tests.ps1 -Only test_traps,test_menu
# -Godot defaults to $env:GODOT.
param(
	[string]$Godot = $env:GODOT,
	[string[]]$Only = @()
)

if (-not $Godot -or -not (Test-Path $Godot)) {
	Write-Error "Pass -Godot <path to Godot 4.7 console exe> or set `$env:GODOT."
	exit 2
}

$root = Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
	# Refresh the import cache and global class list first.
	& $Godot --headless --path . --import *>&1 | Out-Null

	$tests = Get-ChildItem "$PSScriptRoot\test_*.gd" | ForEach-Object { $_.BaseName }
	if ($Only.Count -gt 0) { $tests = $tests | Where-Object { $Only -contains $_ } }

	$failed = @()
	foreach ($t in $tests) {
		Write-Host "== $t"
		$out = & $Godot --headless --path . --script "res://tests/$t.gd" --quit-after 12000 *>&1 | ForEach-Object { "$_" }
		$out | Where-Object { $_ -match "^(PASS|FAIL)|SCRIPT ERROR|^ERROR" } | ForEach-Object { Write-Host "   $_" }
		if ($LASTEXITCODE -ne 0 -or ($out -match "^FAIL |SCRIPT ERROR") -or -not ($out -match "^FAILS: 0")) {
			$failed += $t
		}
	}

	Write-Host ""
	if ($failed.Count -eq 0) {
		Write-Host "All $($tests.Count) test files passed."
		exit 0
	}
	Write-Host "Failed: $($failed -join ', ')"
	exit 1
}
finally {
	Pop-Location
}
