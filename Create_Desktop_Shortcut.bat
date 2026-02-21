@echo off
powershell -ExecutionPolicy Bypass -Command ^
  "$WshShell = New-Object -ComObject WScript.Shell;" ^
  "$DesktopPath = [System.Environment]::GetFolderPath('Desktop');" ^
  "$ShortcutPath = Join-Path $DesktopPath 'Bulk Renaming Utility.lnk';" ^
  "$Shortcut = $WshShell.CreateShortcut($ShortcutPath);" ^
  "$Shortcut.TargetPath = '%~dp0Launch_Bulk_Renamer.vbs';" ^
  "$Shortcut.WorkingDirectory = '%~dp0';" ^
  "$Shortcut.IconLocation = '%~dp0app_icon.ico,0';" ^
  "$Shortcut.Description = 'Bulk Renaming Utility - Rename video files in batch';" ^
  "$Shortcut.Save();" ^
  "if (Test-Path $ShortcutPath) { Write-Host 'Desktop shortcut created successfully.' } else { Write-Host 'ERROR: Failed to create shortcut.' }"
pause
