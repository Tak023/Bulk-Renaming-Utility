# Bulk Renaming Utility - Setup Instructions

## Files Included
- `Bulk_Renaming_Utility.ps1` - The main application
- `app_icon.ico` - Application icon
- `Launch_Bulk_Renamer.bat` - Batch file launcher
- `Launch_Bulk_Renamer.vbs` - Silent launcher (no command window)

## Setup Instructions

### Step 1: Place all files in the same folder
Create a folder (e.g., `C:\Tools\BulkRenamer`) and place all four files there.

### Step 2: Create a Desktop Shortcut with the Icon

1. Right-click on `Launch_Bulk_Renamer.vbs` and select **Create shortcut**
2. Move the shortcut to your Desktop
3. Right-click the shortcut and select **Properties**
4. Click the **Change Icon...** button
5. Click **Browse...** and navigate to the folder where you placed the files
6. Select `app_icon.ico` and click **Open**
7. Click **OK** to confirm the icon selection
8. Click **OK** to close Properties
9. Rename the shortcut to "Bulk Renaming Utility"

### Alternative: Pin to Taskbar
After creating the shortcut, you can right-click it and select **Pin to taskbar**.

## Running the Application
- Double-click the desktop shortcut, or
- Double-click `Launch_Bulk_Renamer.vbs` for a silent launch, or
- Double-click `Launch_Bulk_Renamer.bat` to see the PowerShell window
