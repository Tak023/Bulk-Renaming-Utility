#requires -version 5.1

<#
.SYNOPSIS
    Movie Bulk Renamer - Windows PowerShell Edition
.DESCRIPTION
    A GUI application to bulk rename movie files using custom format strings
.NOTES
    Author: Movie Renamer
    Version: 2.0
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Enable visual styles
[System.Windows.Forms.Application]::EnableVisualStyles()

# Global variables
$script:Files = @()
$script:PreviewData = @()
$script:FolderPath = ""

# Video file extensions
$script:VideoExtensions = @('.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm', '.m4v', '.mpg', '.mpeg')

# Modern Color Scheme
$script:Colors = @{
    Background = [System.Drawing.Color]::FromArgb(30, 30, 30)
    Surface = [System.Drawing.Color]::FromArgb(45, 45, 45)
    SurfaceLight = [System.Drawing.Color]::FromArgb(60, 60, 60)
    Border = [System.Drawing.Color]::FromArgb(70, 70, 70)
    TextPrimary = [System.Drawing.Color]::FromArgb(240, 240, 240)
    TextSecondary = [System.Drawing.Color]::FromArgb(160, 160, 160)
    Accent = [System.Drawing.Color]::FromArgb(0, 122, 204)
    AccentHover = [System.Drawing.Color]::FromArgb(28, 151, 234)
    Success = [System.Drawing.Color]::FromArgb(46, 160, 67)
    ButtonSecondary = [System.Drawing.Color]::FromArgb(55, 55, 55)
    ButtonSecondaryHover = [System.Drawing.Color]::FromArgb(75, 75, 75)
}

#region Helper Functions

function Show-CustomFolderBrowser {
    param([string]$StartPath = "")

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = "Select Folder"
    $dlg.Size = New-Object System.Drawing.Size(700, 500)
    $dlg.MinimumSize = New-Object System.Drawing.Size(500, 400)
    $dlg.StartPosition = "CenterParent"
    $dlg.BackColor = $script:Colors.Background
    $dlg.ForeColor = $script:Colors.TextPrimary
    $dlg.Font = New-Object System.Drawing.Font("Segoe UI", 10)

    # Path bar
    $pnlPath = New-Object System.Windows.Forms.Panel
    $pnlPath.Dock = "Top"
    $pnlPath.Height = 40
    $pnlPath.Padding = New-Object System.Windows.Forms.Padding(8,8,8,4)

    $txtPath = New-Object System.Windows.Forms.TextBox
    $txtPath.Dock = "Fill"
    $txtPath.BackColor = $script:Colors.Surface
    $txtPath.ForeColor = $script:Colors.TextPrimary
    $txtPath.BorderStyle = "FixedSingle"
    $txtPath.Font = New-Object System.Drawing.Font("Segoe UI", 10)

    $btnUp = New-Object System.Windows.Forms.Button
    $btnUp.Dock = "Left"
    $btnUp.Width = 60
    $btnUp.Text = "Up"
    $btnUp.FlatStyle = "Flat"
    $btnUp.BackColor = $script:Colors.ButtonSecondary
    $btnUp.ForeColor = $script:Colors.TextPrimary
    $btnUp.FlatAppearance.BorderColor = $script:Colors.Border
    $btnUp.Margin = New-Object System.Windows.Forms.Padding(0,0,8,0)

    $pnlPath.Controls.Add($txtPath)
    $pnlPath.Controls.Add($btnUp)

    # ListView for folders/drives
    $lv = New-Object System.Windows.Forms.ListView
    $lv.Dock = "Fill"
    $lv.View = "Details"
    $lv.FullRowSelect = $true
    $lv.BackColor = $script:Colors.Surface
    $lv.ForeColor = $script:Colors.TextPrimary
    $lv.BorderStyle = "FixedSingle"
    $lv.Font = New-Object System.Drawing.Font("Segoe UI", 10)
    $lv.Columns.Add("Name", 400) | Out-Null
    $lv.Columns.Add("Type", 200) | Out-Null

    # Bottom panel with buttons
    $pnlBottom = New-Object System.Windows.Forms.Panel
    $pnlBottom.Dock = "Bottom"
    $pnlBottom.Height = 45
    $pnlBottom.Padding = New-Object System.Windows.Forms.Padding(8,8,8,4)

    $btnCancel = New-Object System.Windows.Forms.Button
    $btnCancel.Dock = "Right"
    $btnCancel.Width = 100
    $btnCancel.Text = "Cancel"
    $btnCancel.FlatStyle = "Flat"
    $btnCancel.BackColor = $script:Colors.ButtonSecondary
    $btnCancel.ForeColor = $script:Colors.TextPrimary
    $btnCancel.FlatAppearance.BorderColor = $script:Colors.Border
    $btnCancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel

    $btnSelect = New-Object System.Windows.Forms.Button
    $btnSelect.Dock = "Right"
    $btnSelect.Width = 140
    $btnSelect.Text = "Select This Folder"
    $btnSelect.FlatStyle = "Flat"
    $btnSelect.BackColor = $script:Colors.Accent
    $btnSelect.ForeColor = [System.Drawing.Color]::White
    $btnSelect.FlatAppearance.BorderSize = 0
    $btnSelect.DialogResult = [System.Windows.Forms.DialogResult]::OK

    $pnlBottom.Controls.Add($btnCancel)
    $pnlBottom.Controls.Add($btnSelect)

    $dlg.Controls.Add($lv)
    $dlg.Controls.Add($pnlPath)
    $dlg.Controls.Add($pnlBottom)
    $dlg.AcceptButton = $btnSelect
    $dlg.CancelButton = $btnCancel

    # Navigation function
    $navigateTo = {
        param([string]$path)
        $lv.Items.Clear()
        $txtPath.Text = $path
        $dlg.Tag = $path  # store current path

        if ([string]::IsNullOrEmpty($path)) {
            # Show all drives including mapped/network
            foreach ($drive in [System.IO.DriveInfo]::GetDrives()) {
                $driveType = switch ($drive.DriveType) {
                    "Fixed"     { "Local Disk" }
                    "Network"   { "Network Drive" }
                    "Removable" { "Removable" }
                    "CDRom"     { "CD-ROM" }
                    default     { "Drive" }
                }
                $label = $drive.Name
                try {
                    if ($drive.IsReady -and $drive.VolumeLabel) {
                        $label = "$($drive.VolumeLabel) ($($drive.Name.TrimEnd('\')))"
                    }
                } catch {}
                $item = New-Object System.Windows.Forms.ListViewItem($label)
                $item.SubItems.Add($driveType) | Out-Null
                $item.Tag = $drive.RootDirectory.FullName
                $lv.Items.Add($item) | Out-Null
            }
        } else {
            try {
                $dirInfo = New-Object System.IO.DirectoryInfo($path)
                foreach ($dir in $dirInfo.GetDirectories()) {
                    try {
                        $item = New-Object System.Windows.Forms.ListViewItem($dir.Name)
                        $item.SubItems.Add("Folder") | Out-Null
                        $item.Tag = $dir.FullName
                        $lv.Items.Add($item) | Out-Null
                    } catch {}
                }
            } catch {
                [System.Windows.Forms.MessageBox]::Show("Cannot access this folder:`n$($_.Exception.Message)", "Access Denied", "OK", "Warning")
            }
        }
    }

    # Wire up events
    $lv.Add_DoubleClick({
        if ($lv.SelectedItems.Count -gt 0) {
            $target = $lv.SelectedItems[0].Tag
            & $navigateTo $target
        }
    })

    $btnUp.Add_Click({
        $current = $dlg.Tag
        if ([string]::IsNullOrEmpty($current)) { return }
        $parent = [System.IO.Directory]::GetParent($current)
        if ($parent) {
            & $navigateTo $parent.FullName
        } else {
            & $navigateTo ""
        }
    })

    $txtPath.Add_KeyDown({
        if ($_.KeyCode -eq "Return") {
            $p = $txtPath.Text.Trim()
            if ([System.IO.Directory]::Exists($p)) {
                & $navigateTo $p
            } else {
                [System.Windows.Forms.MessageBox]::Show("The path does not exist:`n$p", "Invalid Path", "OK", "Warning")
            }
            $_.Handled = $true
            $_.SuppressKeyPress = $true
        }
    })

    # Initial navigation
    if ($StartPath -and [System.IO.Directory]::Exists($StartPath)) {
        & $navigateTo $StartPath
    } else {
        & $navigateTo ""
    }

    $result = $dlg.ShowDialog()
    $selectedPath = $dlg.Tag

    $dlg.Dispose()

    if ($result -eq [System.Windows.Forms.DialogResult]::OK -and $selectedPath -and [System.IO.Directory]::Exists($selectedPath)) {
        return $selectedPath
    }
    return $null
}

function Extract-MovieInfo {
    param (
        [string]$FileName
    )
    
    $nameWithoutExt = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
    $ext = [System.IO.Path]::GetExtension($FileName).TrimStart('.')
    
    # Extract year (4 digits in parentheses or brackets)
    $yearMatch = [regex]::Match($nameWithoutExt, '[\(\[](\d{4})[\)\]]')
    $year = if ($yearMatch.Success) { $yearMatch.Groups[1].Value } else { "" }
    
    # Extract quality (720p, 1080p, 4K, etc.)
    $qualityMatch = [regex]::Match($nameWithoutExt, '(480p|720p|1080p|2160p|4K|UHD|HD)', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    $quality = if ($qualityMatch.Success) { $qualityMatch.Groups[1].Value } else { "" }
    
    # Extract name (before year or quality markers)
    $name = $nameWithoutExt
    if ($yearMatch.Success) {
        $name = $nameWithoutExt.Substring(0, $yearMatch.Index).Trim()
    }
    $name = $name -replace '[\.\-_]+', ' '
    $name = $name.Trim()
    
    return @{
        Name = $name
        Year = $year
        Quality = $quality
        Extension = $ext
        Original = $FileName
    }
}

function Apply-Format {
    param (
        [hashtable]$Info,
        [int]$Counter,
        [string]$FormatString
    )
    
    # Extract numbers from original filename
    $numbers = [regex]::Matches($Info.Name, '\d+')
    $number = if ($numbers.Count -gt 0) { $numbers[0].Value } else { "" }
    
    # Create replacements
    $newName = $FormatString
    $newName = $newName -replace '\{name\}', $Info.Name
    $newName = $newName -replace '\{number\}', $number
    $newName = $newName -replace '\{counter\}', $Counter.ToString('00')
    $newName = $newName -replace '\{year\}', $Info.Year
    $newName = $newName -replace '\{quality\}', $Info.Quality
    $newName = $newName -replace '\{ext\}', $Info.Extension
    
    # Clean up multiple spaces and empty brackets/parentheses
    $newName = $newName -replace '\s+', ' '
    $newName = $newName -replace '\s*\(\s*\)\s*', ''
    $newName = $newName -replace '\s*\[\s*\]\s*', ''
    $newName = $newName.Trim()
    
    return $newName
}

function Load-Files {
    param ([string]$Path)
    
    if (-not (Test-Path $Path)) {
        return @()
    }
    
    $files = Get-ChildItem -Path $Path -File | 
        Where-Object { $script:VideoExtensions -contains $_.Extension.ToLower() } |
        Sort-Object Name
    
    return $files
}

#endregion

#region Form Creation

# Create main form
$form = New-Object System.Windows.Forms.Form
$form.Text = "Bulk Renaming Utility"
$form.Size = New-Object System.Drawing.Size(1000, 750)
$form.MinimumSize = New-Object System.Drawing.Size(800, 600)
$form.StartPosition = "CenterScreen"
$form.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$form.BackColor = $script:Colors.Background
$form.ForeColor = $script:Colors.TextPrimary

# Set application icon
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $scriptDir) { $scriptDir = Get-Location }
$iconPath = Join-Path $scriptDir "app_icon.ico"
if (Test-Path $iconPath) {
    try {
        $form.Icon = New-Object System.Drawing.Icon($iconPath)
    } catch {
        Write-Host "Could not load icon: $_"
    }
}

# Title Label
$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Location = New-Object System.Drawing.Point(10, 15)
$lblTitle.Size = New-Object System.Drawing.Size(960, 40)
$lblTitle.Text = "BULK RENAMING UTILITY"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = $script:Colors.Accent
$lblTitle.TextAlign = "MiddleCenter"
$lblTitle.Anchor = "Top,Left,Right"

# Folder Selection Group
$groupFolder = New-Object System.Windows.Forms.GroupBox
$groupFolder.Location = New-Object System.Drawing.Point(10, 65)
$groupFolder.Size = New-Object System.Drawing.Size(960, 65)
$groupFolder.Text = "  Folder Selection  "
$groupFolder.ForeColor = $script:Colors.TextSecondary
$groupFolder.Anchor = "Top,Left,Right"

$txtFolder = New-Object System.Windows.Forms.TextBox
$txtFolder.Location = New-Object System.Drawing.Point(15, 28)
$txtFolder.Size = New-Object System.Drawing.Size(820, 25)
$txtFolder.Anchor = "Top,Left,Right"
$txtFolder.BackColor = $script:Colors.Surface
$txtFolder.ForeColor = $script:Colors.TextPrimary
$txtFolder.BorderStyle = "FixedSingle"
$txtFolder.Font = New-Object System.Drawing.Font("Segoe UI", 10)

$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Location = New-Object System.Drawing.Point(845, 25)
$btnBrowse.Size = New-Object System.Drawing.Size(100, 30)
$btnBrowse.Text = "Browse..."
$btnBrowse.Anchor = "Top,Right"
$btnBrowse.FlatStyle = "Flat"
$btnBrowse.BackColor = $script:Colors.ButtonSecondary
$btnBrowse.ForeColor = $script:Colors.TextPrimary
$btnBrowse.FlatAppearance.BorderColor = $script:Colors.Border
$btnBrowse.FlatAppearance.BorderSize = 1
$btnBrowse.Cursor = [System.Windows.Forms.Cursors]::Hand

$btnBrowse.Add_MouseEnter({ $this.BackColor = $script:Colors.ButtonSecondaryHover })
$btnBrowse.Add_MouseLeave({ $this.BackColor = $script:Colors.ButtonSecondary })

$groupFolder.Controls.AddRange(@($txtFolder, $btnBrowse))

# Format String Group
$groupFormat = New-Object System.Windows.Forms.GroupBox
$groupFormat.Location = New-Object System.Drawing.Point(10, 140)
$groupFormat.Size = New-Object System.Drawing.Size(960, 115)
$groupFormat.Text = "  Rename Format  "
$groupFormat.ForeColor = $script:Colors.TextSecondary
$groupFormat.Anchor = "Top,Left,Right"

$lblFormat = New-Object System.Windows.Forms.Label
$lblFormat.Location = New-Object System.Drawing.Point(15, 30)
$lblFormat.Size = New-Object System.Drawing.Size(60, 23)
$lblFormat.Text = "Format:"
$lblFormat.ForeColor = $script:Colors.TextPrimary
$lblFormat.TextAlign = "MiddleLeft"

$txtFormat = New-Object System.Windows.Forms.TextBox
$txtFormat.Location = New-Object System.Drawing.Point(80, 28)
$txtFormat.Size = New-Object System.Drawing.Size(650, 25)
$txtFormat.Text = "{name} ({year}) [{quality}].{ext}"
$txtFormat.Anchor = "Top,Left,Right"
$txtFormat.BackColor = $script:Colors.Surface
$txtFormat.ForeColor = $script:Colors.TextPrimary
$txtFormat.BorderStyle = "FixedSingle"
$txtFormat.Font = New-Object System.Drawing.Font("Consolas", 10)

$btnPreview = New-Object System.Windows.Forms.Button
$btnPreview.Location = New-Object System.Drawing.Point(845, 25)
$btnPreview.Size = New-Object System.Drawing.Size(100, 30)
$btnPreview.Text = "Preview"
$btnPreview.Anchor = "Top,Right"
$btnPreview.FlatStyle = "Flat"
$btnPreview.BackColor = $script:Colors.ButtonSecondary
$btnPreview.ForeColor = $script:Colors.TextPrimary
$btnPreview.FlatAppearance.BorderColor = $script:Colors.Border
$btnPreview.FlatAppearance.BorderSize = 1
$btnPreview.Cursor = [System.Windows.Forms.Cursors]::Hand

$btnPreview.Add_MouseEnter({ $this.BackColor = $script:Colors.ButtonSecondaryHover })
$btnPreview.Add_MouseLeave({ $this.BackColor = $script:Colors.ButtonSecondary })

$lblHelp = New-Object System.Windows.Forms.Label
$lblHelp.Location = New-Object System.Drawing.Point(80, 60)
$lblHelp.Size = New-Object System.Drawing.Size(865, 45)
$lblHelp.Text = "Available placeholders: {name}, {number}, {counter}, {year}, {quality}, {ext}`nExample: {name} ({year}) [{quality}].{ext} → Movie Title (2024) [1080p].mkv"
$lblHelp.ForeColor = $script:Colors.TextSecondary
$lblHelp.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$lblHelp.Anchor = "Top,Left,Right"

$groupFormat.Controls.AddRange(@($lblFormat, $txtFormat, $btnPreview, $lblHelp))

# Preview Group
$groupPreview = New-Object System.Windows.Forms.GroupBox
$groupPreview.Location = New-Object System.Drawing.Point(10, 265)
$groupPreview.Size = New-Object System.Drawing.Size(960, 365)
$groupPreview.Text = "  Preview  "
$groupPreview.ForeColor = $script:Colors.TextSecondary
$groupPreview.Anchor = "Top,Bottom,Left,Right"

$listView = New-Object System.Windows.Forms.ListView
$listView.Location = New-Object System.Drawing.Point(15, 25)
$listView.Size = New-Object System.Drawing.Size(930, 330)
$listView.View = "Details"
$listView.FullRowSelect = $true
$listView.GridLines = $false
$listView.Anchor = "Top,Bottom,Left,Right"
$listView.BackColor = $script:Colors.Surface
$listView.ForeColor = $script:Colors.TextPrimary
$listView.BorderStyle = "FixedSingle"
$listView.Font = New-Object System.Drawing.Font("Segoe UI", 9)

# Add columns
$colOriginal = $listView.Columns.Add("Original Name", 450)
$colNew = $listView.Columns.Add("New Name", 450)

$groupPreview.Controls.Add($listView)

# Buttons Panel
$panelButtons = New-Object System.Windows.Forms.Panel
$panelButtons.Location = New-Object System.Drawing.Point(10, 640)
$panelButtons.Size = New-Object System.Drawing.Size(960, 45)
$panelButtons.Anchor = "Bottom,Left,Right"

$btnRename = New-Object System.Windows.Forms.Button
$btnRename.Location = New-Object System.Drawing.Point(0, 5)
$btnRename.Size = New-Object System.Drawing.Size(130, 35)
$btnRename.Text = "Rename Files"
$btnRename.BackColor = $script:Colors.Accent
$btnRename.ForeColor = [System.Drawing.Color]::White
$btnRename.FlatStyle = "Flat"
$btnRename.FlatAppearance.BorderSize = 0
$btnRename.Font = New-Object System.Drawing.Font("Segoe UI Semibold", 10)
$btnRename.Cursor = [System.Windows.Forms.Cursors]::Hand

$btnRename.Add_MouseEnter({ $this.BackColor = $script:Colors.AccentHover })
$btnRename.Add_MouseLeave({ $this.BackColor = $script:Colors.Accent })

$btnRefresh = New-Object System.Windows.Forms.Button
$btnRefresh.Location = New-Object System.Drawing.Point(145, 5)
$btnRefresh.Size = New-Object System.Drawing.Size(100, 35)
$btnRefresh.Text = "Refresh"
$btnRefresh.FlatStyle = "Flat"
$btnRefresh.BackColor = $script:Colors.ButtonSecondary
$btnRefresh.ForeColor = $script:Colors.TextPrimary
$btnRefresh.FlatAppearance.BorderColor = $script:Colors.Border
$btnRefresh.FlatAppearance.BorderSize = 1
$btnRefresh.Cursor = [System.Windows.Forms.Cursors]::Hand

$btnRefresh.Add_MouseEnter({ $this.BackColor = $script:Colors.ButtonSecondaryHover })
$btnRefresh.Add_MouseLeave({ $this.BackColor = $script:Colors.ButtonSecondary })

$btnClear = New-Object System.Windows.Forms.Button
$btnClear.Location = New-Object System.Drawing.Point(255, 5)
$btnClear.Size = New-Object System.Drawing.Size(100, 35)
$btnClear.Text = "Clear"
$btnClear.FlatStyle = "Flat"
$btnClear.BackColor = $script:Colors.ButtonSecondary
$btnClear.ForeColor = $script:Colors.TextPrimary
$btnClear.FlatAppearance.BorderColor = $script:Colors.Border
$btnClear.FlatAppearance.BorderSize = 1
$btnClear.Cursor = [System.Windows.Forms.Cursors]::Hand

$btnClear.Add_MouseEnter({ $this.BackColor = $script:Colors.ButtonSecondaryHover })
$btnClear.Add_MouseLeave({ $this.BackColor = $script:Colors.ButtonSecondary })

$panelButtons.Controls.AddRange(@($btnRename, $btnRefresh, $btnClear))

# Status Bar - Custom Label instead of StatusBar for better styling
$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Dock = "Bottom"
$statusLabel.Height = 28
$statusLabel.Text = "    Ready"
$statusLabel.BackColor = $script:Colors.Surface
$statusLabel.ForeColor = $script:Colors.TextSecondary
$statusLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$statusLabel.TextAlign = "MiddleLeft"
$statusLabel.Padding = New-Object System.Windows.Forms.Padding(5, 0, 0, 0)

# Add all controls to form
$form.Controls.AddRange(@($lblTitle, $groupFolder, $groupFormat, $groupPreview, $panelButtons, $statusLabel))

#endregion

#region Event Handlers

# Allow typing a path (including UNC like \\server\share) in the folder textbox and pressing Enter
$txtFolder.Add_KeyDown({
    if ($_.KeyCode -eq "Return") {
        $p = $txtFolder.Text.Trim()
        if ([System.IO.Directory]::Exists($p)) {
            $script:FolderPath = $p
            $script:Files = Load-Files -Path $script:FolderPath
            $statusLabel.Text = "  Loaded $($script:Files.Count) video files"
            & $btnPreview.GetType().GetMethod("PerformClick").Invoke($btnPreview, $null)
        } else {
            [System.Windows.Forms.MessageBox]::Show("The path does not exist:`n$p", "Invalid Path", "OK", "Warning")
        }
        $_.Handled = $true
        $_.SuppressKeyPress = $true
    }
})

$btnBrowse.Add_Click({
    $selectedPath = Show-CustomFolderBrowser -StartPath $script:FolderPath

    if ($selectedPath) {
        $txtFolder.Text = $selectedPath
        $script:FolderPath = $selectedPath
        
        # Load files
        $script:Files = Load-Files -Path $script:FolderPath
        $statusLabel.Text = "  Loaded $($script:Files.Count) video files"
        
        # Generate preview
        & $btnPreview.GetType().GetMethod("PerformClick").Invoke($btnPreview, $null)
    }
})

$btnPreview.Add_Click({
    $listView.Items.Clear()
    $script:PreviewData = @()
    
    if ($script:Files.Count -eq 0) {
        $statusLabel.Text = "  No files loaded. Please select a folder."
        return
    }
    
    $counter = 1
    foreach ($file in $script:Files) {
        $info = Extract-MovieInfo -FileName $file.Name
        $newName = Apply-Format -Info $info -Counter $counter -FormatString $txtFormat.Text
        
        $item = New-Object System.Windows.Forms.ListViewItem($file.Name)
        $null = $item.SubItems.Add($newName)
        $null = $listView.Items.Add($item)
        
        $script:PreviewData += @{
            Original = $file.Name
            New = $newName
        }
        
        $counter++
    }
    
    $statusLabel.Text = "  Preview generated for $($script:Files.Count) files"
})

$btnClear.Add_Click({
    $listView.Items.Clear()
    $script:PreviewData = @()
    $statusLabel.Text = "  Preview cleared"
})

$btnRefresh.Add_Click({
    if ([string]::IsNullOrEmpty($script:FolderPath) -or -not (Test-Path $script:FolderPath)) {
        $statusLabel.Text = "  No folder selected"
        return
    }
    $script:Files = Load-Files -Path $script:FolderPath
    $statusLabel.Text = "  Loaded $($script:Files.Count) video files"
    & $btnPreview.GetType().GetMethod("PerformClick").Invoke($btnPreview, $null)
})

$btnRename.Add_Click({
    if ($script:PreviewData.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show(
            "Please generate a preview first.",
            "No Preview",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        )
        return
    }
    
    if (-not (Test-Path $script:FolderPath)) {
        [System.Windows.Forms.MessageBox]::Show(
            "Invalid folder path.",
            "Error",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        )
        return
    }
    
    # Confirm with user
    $result = [System.Windows.Forms.MessageBox]::Show(
        "Are you sure you want to rename $($script:PreviewData.Count) files?`n`nThis action cannot be undone.",
        "Confirm Rename",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    
    if ($result -ne "Yes") {
        return
    }
    
    $successCount = 0
    $errorCount = 0
    $skippedCount = 0
    $errors = @()
    $skipped = @()
    
    # Reload the current files to ensure we have fresh FileInfo objects
    $currentFiles = Get-ChildItem -Path $script:FolderPath -File | 
        Where-Object { $script:VideoExtensions -contains $_.Extension.ToLower() }
    
    foreach ($item in $script:PreviewData) {
        # Find the actual file object
        $fileObj = $currentFiles | Where-Object { $_.Name -eq $item.Original } | Select-Object -First 1
        
        if ($null -eq $fileObj) {
            $errors += "$($item.Original): File not found in folder"
            $errorCount++
            continue
        }
        
        $oldPath = $fileObj.FullName
        $newPath = Join-Path -Path $fileObj.DirectoryName -ChildPath $item.New
        
        try {
            # Check if source file exists
            if (-not (Test-Path -LiteralPath $oldPath)) {
                $errors += "$($item.Original): Source file does not exist"
                $errorCount++
                continue
            }
            
            # Skip if names are the same (no change needed)
            if ($item.Original -eq $item.New) {
                $skipped += "$($item.Original) (no change needed)"
                $skippedCount++
                continue
            }
            
            # Check if destination already exists and is different file
            if ((Test-Path -LiteralPath $newPath) -and ($oldPath -ne $newPath)) {
                $errors += "$($item.New): Destination file already exists"
                $errorCount++
                continue
            }
            
            # Perform the rename using Move-Item for more reliable operation
            Move-Item -LiteralPath $oldPath -Destination $newPath -Force -ErrorAction Stop
            
            # Verify the rename actually happened
            if (Test-Path -LiteralPath $newPath) {
                $successCount++
            }
            else {
                $errors += "$($item.Original): Rename appeared to succeed but new file not found"
                $errorCount++
            }
        }
        catch {
            $errors += "$($item.Original): $($_.Exception.Message)"
            $errorCount++
        }
    }
    
    # Show results
    $message = "Successfully renamed $successCount file(s)."
    
    if ($skippedCount -gt 0) {
        $message += "`n`nSkipped $skippedCount file(s) (no change needed):"
        $message += "`n" + (($skipped | Select-Object -First 3) -join "`n")
        if ($skipped.Count -gt 3) {
            $message += "`n... and $($skipped.Count - 3) more"
        }
    }
    
    if ($errorCount -gt 0) {
        $message += "`n`nFailed to rename $errorCount file(s):`n`n"
        $message += ($errors | Select-Object -First 5) -join "`n"
        if ($errors.Count -gt 5) {
            $message += "`n... and $($errors.Count - 5) more errors"
        }
    }
    
    $icon = if ($errorCount -gt 0) { 
        [System.Windows.Forms.MessageBoxIcon]::Warning 
    } elseif ($successCount -eq 0 -and $skippedCount -gt 0) {
        [System.Windows.Forms.MessageBoxIcon]::Information
    } else { 
        [System.Windows.Forms.MessageBoxIcon]::Information 
    }
    
    [System.Windows.Forms.MessageBox]::Show(
        $message,
        "Rename Complete",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        $icon
    )
    
    $statusLabel.Text = "  Renamed $successCount, Skipped $skippedCount, Errors $errorCount"
    
    # Reload and refresh preview
    $script:Files = Load-Files -Path $script:FolderPath
    & $btnPreview.GetType().GetMethod("PerformClick").Invoke($btnPreview, $null)
})

#endregion

# Show the form
[void]$form.ShowDialog()
