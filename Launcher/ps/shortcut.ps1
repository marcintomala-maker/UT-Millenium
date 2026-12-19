# One time: a Desktop shortcut "UT Millennium" with the Unreal Tournament icon
# (a .cmd file can't have its own icon, a shortcut can).
try {
    $desk = [Environment]::GetFolderPath('Desktop')
    $lnk = Join-Path $desk 'UT Millennium.lnk'
    # the name was spelled 'UT Millenium' until 2026-12-19: remove that old shortcut
    $old = Join-Path $desk 'UT Millenium.lnk'
    if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -ErrorAction SilentlyContinue }
    $sh = New-Object -ComObject WScript.Shell
    $s = $sh.CreateShortcut($lnk)
    # UTM_ENTRY: set by the start window ("UT Millennium"), so the shortcut opens that window
    $target = $env:UTM_SELF
    if ($env:UTM_ENTRY -and (Test-Path -LiteralPath $env:UTM_ENTRY)) { $target = $env:UTM_ENTRY }
    $s.TargetPath = $target
    $s.WorkingDirectory = Split-Path -Parent $target
    $s.IconLocation = (Join-Path $env:UTM_GAME 'System\UnrealTournament.exe') + ',0'
    $s.Description = 'UT Millennium - Quick Play for Unreal Tournament'
    $s.Save()
    Set-Content -LiteralPath (Join-Path $env:UTM_GAME 'shortcut.done') -Value $lnk
    Write-Output ('shortcut ' + $lnk)
} catch {
    Write-Output ('no shortcut: ' + $_)
}
