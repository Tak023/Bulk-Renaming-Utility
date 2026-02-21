# Bulk Renaming Utility

A lightweight Windows desktop application for batch renaming video files using customizable naming patterns. Built with PowerShell and Windows Forms, it provides a modern dark-themed GUI with live preview, smart metadata extraction, and one-click renaming.

---

## Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Naming Pattern Tokens](#naming-pattern-tokens)
- [Pattern Examples](#pattern-examples)
- [Usage Examples](#usage-examples)
- [Advanced Features](#advanced-features)
- [Safety Features](#safety-features)
- [Supported File Formats](#supported-file-formats)
- [File Structure](#file-structure)
- [Troubleshooting](#troubleshooting)
- [Known Limitations](#known-limitations)
- [License](#license)

---

## Features

- **Custom Format Patterns** -- Build any naming scheme using token placeholders like `{name}`, `{year}`, `{quality}`, and more
- **Live Preview** -- See exactly how every file will be renamed before committing any changes
- **Smart Metadata Extraction** -- Automatically parses movie names, release years, and quality tags from filenames
- **Batch Processing** -- Rename hundreds of files in a single operation
- **Sequential Counter** -- Auto-incrementing zero-padded counter (`01`, `02`, `03`...) for numbered series
- **Automatic Cleanup** -- Removes empty parentheses, brackets, and extra whitespace from generated names
- **Dark Modern UI** -- Clean dark theme with accent highlights, hover effects, and a resizable layout
- **Confirmation Dialog** -- Prompts before executing renames to prevent accidental changes
- **Detailed Results** -- Post-rename summary showing success, skip, and error counts with specific failure reasons
- **No Installation Required** -- Portable application; just place the files in a folder and run

---

## Screenshots

The application features a dark-themed interface with four main sections:

1. **Title Bar** -- Application name in accent blue
2. **Folder Selection** -- Browse to any directory containing video files
3. **Rename Format** -- Enter your pattern string with a built-in placeholder reference
4. **Preview Panel** -- Side-by-side list showing original and new filenames

---

## Requirements

| Requirement | Details |
|---|---|
| **Operating System** | Windows 7, 8, 10, or 11 |
| **PowerShell** | Version 5.1 or later (pre-installed on Windows 10/11) |
| **.NET Framework** | Windows Forms support (included with Windows) |
| **Permissions** | Read/write access to the target folder |

> **Note:** No additional software, modules, or internet connection required.

---

## Installation

### Option 1: Automated Shortcut (Recommended)

1. Place the project folder in a permanent location (e.g., `C:\Tools\BulkRenamer`)
2. Double-click **`Create_Desktop_Shortcut.bat`**
3. A shortcut named **Bulk Renaming Utility** will appear on your desktop with the app icon

### Option 2: Manual Shortcut

1. Place all files in the same folder
2. Right-click `Launch_Bulk_Renamer.vbs` and select **Create shortcut**
3. Move the shortcut to your Desktop
4. Right-click the shortcut > **Properties** > **Change Icon...** > Browse to `app_icon.ico`
5. Rename the shortcut to "Bulk Renaming Utility"

### Option 3: Direct Launch

Double-click any of the launchers directly from the project folder:
- **`Launch_Bulk_Renamer.vbs`** -- Silent launch (no console window)
- **`Launch_Bulk_Renamer.bat`** -- Launches with a visible PowerShell window (useful for debugging)

### Pin to Taskbar

After creating a desktop shortcut, right-click it and select **Pin to taskbar** for quick access.

---

## Quick Start

1. Launch the application using your preferred method
2. Click **Browse...** and select a folder containing video files
3. Enter a naming pattern in the **Format** field (or use the default)
4. Review the **Preview** panel -- original names on the left, new names on the right
5. Click **Rename Files** and confirm when prompted
6. Review the results summary

---

## Naming Pattern Tokens

Tokens are placeholders wrapped in curly braces that get replaced with extracted metadata from each filename.

| Token | Description | Extraction Logic | Example Output |
|---|---|---|---|
| `{name}` | Movie/video title | Text before the year or quality marker; dots, dashes, and underscores are converted to spaces | `The Dark Knight` |
| `{year}` | Release year | Four-digit number found inside parentheses `(2024)` or brackets `[2024]` | `2024` |
| `{quality}` | Video quality/resolution | Matches `480p`, `720p`, `1080p`, `2160p`, `4K`, `UHD`, or `HD` (case-insensitive) | `1080p` |
| `{ext}` | File extension | Original file extension without the leading dot | `mkv` |
| `{number}` | First number in filename | First numeric sequence found in the extracted name | `3` |
| `{counter}` | Sequential counter | Zero-padded two-digit counter that increments for each file (`01`, `02`, `03`...) | `07` |

### Token Behavior Notes

- If a token has no match (e.g., no year found), it is replaced with an empty string
- Empty parentheses `()` and brackets `[]` left behind by missing tokens are automatically removed
- Multiple consecutive spaces are collapsed to a single space
- Leading and trailing whitespace is trimmed

---

## Pattern Examples

### Standard Movie Format
```
{name} ({year}) [{quality}].{ext}
```
| Before | After |
|---|---|
| `The.Dark.Knight.(2008).1080p.BluRay.mkv` | `The Dark Knight (2008) [1080p].mkv` |
| `Inception_[2010]_720p.mp4` | `Inception (2010) [720p].mp4` |

### Name and Year Only
```
{name} ({year}).{ext}
```
| Before | After |
|---|---|
| `Interstellar.(2014).2160p.UHD.mkv` | `Interstellar (2014).mkv` |
| `The-Matrix-[1999]-1080p.avi` | `The Matrix (1999).avi` |

### Numbered Series
```
{counter} - {name}.{ext}
```
| Before | After |
|---|---|
| `Breaking.Bad.S01E01.mp4` | `01 - Breaking Bad S01E01.mp4` |
| `Breaking.Bad.S01E02.mp4` | `02 - Breaking Bad S01E02.mp4` |

### Quality-First Format
```
[{quality}] {name} ({year}).{ext}
```
| Before | After |
|---|---|
| `Blade.Runner.2049.(2017).4K.mkv` | `[4K] Blade Runner 2049 (2017).mkv` |

### Simple Clean-Up (Name Only)
```
{name}.{ext}
```
| Before | After |
|---|---|
| `Some.Movie.2023.1080p.BluRay.x264.mkv` | `Some Movie 2023 1080p BluRay x264.mkv` |

### Counter with Fixed Prefix
```
Movie_{counter}.{ext}
```
| Before | After |
|---|---|
| `random_file_001.mp4` | `Movie_01.mp4` |
| `another-clip.mp4` | `Movie_02.mp4` |

---

## Usage Examples

### Example 1: Organize a Movie Collection

You have a folder of downloaded movies with messy names:

```
Downloads/
  The.Shawshank.Redemption.(1994).1080p.BluRay.x264-GROUP.mkv
  Pulp.Fiction.[1994].720p.BrRip.mp4
  Fight-Club_(1999)_1080p.avi
```

**Pattern:** `{name} ({year}) [{quality}].{ext}`

**Result:**
```
Downloads/
  The Shawshank Redemption (1994) [1080p].mkv
  Pulp Fiction (1994) [720p].mp4
  Fight Club (1999) [1080p].avi
```

### Example 2: Create a Numbered Playlist

You want to create a sequential playlist order:

```
Videos/
  Yoga_Morning_Routine.mp4
  Yoga_Evening_Stretch.mp4
  Yoga_Core_Workout.mp4
```

**Pattern:** `{counter} - {name}.{ext}`

**Result:**
```
Videos/
  01 - Yoga Core Workout.mp4
  02 - Yoga Evening Stretch.mp4
  03 - Yoga Morning Routine.mp4
```

> **Note:** Files are sorted alphabetically before counter assignment.

### Example 3: Standardize a TV Series Folder

```
Shows/
  breaking.bad.s01e01.720p.mkv
  Breaking_Bad_S01E02_1080p.mkv
  breaking-bad-s01e03.480p.avi
```

**Pattern:** `{name} [{quality}].{ext}`

**Result:**
```
Shows/
  breaking bad s01e01 [720p].mkv
  Breaking Bad S01E02 [1080p].mkv
  breaking bad s01e03 [480p].avi
```

---

## Advanced Features

### Automatic Cleanup Engine

The format engine performs post-processing on every generated filename:

| Rule | Before | After |
|---|---|---|
| Collapse multiple spaces | `Movie  Title` | `Movie Title` |
| Remove empty parentheses | `Movie ()` | `Movie` |
| Remove empty brackets | `Movie []` | `Movie` |
| Trim whitespace | `  Movie Title  ` | `Movie Title` |

This means you can safely include `({year})` or `[{quality}]` in your pattern even if some files lack that metadata -- the empty delimiters are removed automatically.

### Smart Name Extraction

The parser applies these rules when extracting the `{name}` token:

1. Strips the file extension
2. Locates the year marker (if present) and takes everything before it as the name
3. Replaces dots `.`, dashes `-`, and underscores `_` with spaces
4. Trims leading and trailing whitespace

### File Sort Order

Files are sorted **alphabetically by original filename** before processing. This determines the `{counter}` assignment order. The sort is consistent across preview and rename operations.

### Resizable Interface

The application window can be resized freely (minimum 800x600). The preview panel, text fields, and buttons adjust dynamically using anchor-based layout.

---

## Safety Features

The application includes multiple safeguards to protect your files:

| Feature | Description |
|---|---|
| **Preview Before Rename** | Always see the exact result before any file is modified |
| **Confirmation Dialog** | A Yes/No prompt appears before executing any rename operation |
| **Source File Verification** | Checks that each source file still exists before renaming |
| **Duplicate Detection** | Skips renaming if the destination filename already exists on disk |
| **No-Change Skip** | Files whose new name matches the original are skipped automatically |
| **Post-Rename Verification** | Verifies each renamed file exists at its new path after the operation |
| **Error Reporting** | Displays detailed per-file error messages (up to 5) if any renames fail |
| **Fresh File Reload** | Re-reads the directory immediately before renaming to ensure file objects are current |
| **Non-Destructive** | Uses `Move-Item` (rename in place) -- files are never copied, deleted, or moved to another folder |
| **LiteralPath Handling** | Uses `-LiteralPath` for all file operations, correctly handling filenames with special characters like `[` and `]` |

---

## Supported File Formats

The application filters for common video file extensions:

| Extension | Format |
|---|---|
| `.mp4` | MPEG-4 Part 14 |
| `.mkv` | Matroska Video |
| `.avi` | Audio Video Interleave |
| `.mov` | Apple QuickTime |
| `.wmv` | Windows Media Video |
| `.flv` | Flash Video |
| `.webm` | WebM |
| `.m4v` | iTunes Video |
| `.mpg` | MPEG-1/2 Video |
| `.mpeg` | MPEG-1/2 Video |

> Non-video files in the selected folder are ignored and will not appear in the preview.

---

## File Structure

```
Bulk Renaming Utility/
  Bulk_Renaming_Utility.ps1      Main application (PowerShell + Windows Forms)
  app_icon.ico                   Application icon for shortcuts and title bar
  Launch_Bulk_Renamer.vbs        Silent launcher (no console window)
  Launch_Bulk_Renamer.bat        Launcher with visible PowerShell window
  Create_Desktop_Shortcut.bat    Creates a desktop shortcut with the app icon
  README.md                      This file
```

| File | Purpose |
|---|---|
| `Bulk_Renaming_Utility.ps1` | The complete application -- GUI, logic, and event handlers in a single script |
| `app_icon.ico` | Multi-resolution icon used for the window title bar and desktop shortcut |
| `Launch_Bulk_Renamer.vbs` | VBScript wrapper that launches PowerShell hidden (no console flash) -- **recommended launcher** |
| `Launch_Bulk_Renamer.bat` | Batch file launcher that shows the PowerShell console (useful for debugging) |
| `Create_Desktop_Shortcut.bat` | One-click shortcut creator -- places a shortcut with the app icon on your desktop |
| `README.md` | Documentation and usage guide |

---

## Troubleshooting

### Application won't launch

**Symptom:** Nothing happens when double-clicking the launcher.

**Cause:** PowerShell execution policy is restricting script execution.

**Fix:** The launchers include `-ExecutionPolicy Bypass` which should handle this. If it still fails, open PowerShell as Administrator and run:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

### "No files loaded" after selecting a folder

**Symptom:** The status bar shows 0 files after browsing to a folder.

**Cause:** The folder contains no files with supported video extensions.

**Fix:** Verify the folder contains files with one of the supported extensions (`.mp4`, `.mkv`, `.avi`, `.mov`, `.wmv`, `.flv`, `.webm`, `.m4v`, `.mpg`, `.mpeg`). The application only displays video files.

---

### Year or quality not detected

**Symptom:** The `{year}` or `{quality}` token produces an empty value.

**Cause:**
- **Year:** The parser looks for a four-digit number inside parentheses `(2024)` or brackets `[2024]`. Bare years like `Movie.2024.mkv` without delimiters are not matched.
- **Quality:** Only these specific values are recognized: `480p`, `720p`, `1080p`, `2160p`, `4K`, `UHD`, `HD`.

**Fix:** Ensure your source filenames include the year in parentheses or brackets. For quality, verify the tag matches one of the supported values.

---

### Files renamed incorrectly or unexpectedly

**Symptom:** The new filenames don't look right.

**Fix:**
1. Always use **Preview** before clicking **Rename Files**
2. Check the format string for typos or misplaced tokens
3. Remember that `{name}` extracts everything before the year marker -- if there's no year, the entire filename (minus extension) becomes the name

---

### Rename fails with "Destination file already exists"

**Symptom:** Some files fail to rename with a destination conflict error.

**Cause:** Two or more source files produce the same new filename with the current pattern.

**Fix:** Add a `{counter}` token to your pattern to ensure unique names:
```
{name} ({year}) [{quality}] {counter}.{ext}
```

---

### Shortcut has a generic icon

**Symptom:** The desktop shortcut shows a default Windows icon instead of the app icon.

**Fix:**
1. Right-click the shortcut > **Properties**
2. Click **Change Icon...**
3. Click **Browse...** and navigate to the project folder
4. Select `app_icon.ico` and click **OK** twice

If you used `Create_Desktop_Shortcut.bat`, the icon should already be set. Try deleting the shortcut and running the batch file again.

---

### PowerShell console flashes briefly on launch

**Symptom:** A black console window appears and disappears when launching.

**Cause:** You're using `Launch_Bulk_Renamer.bat` instead of the VBS launcher.

**Fix:** Use `Launch_Bulk_Renamer.vbs` or the desktop shortcut (which points to the VBS launcher). The VBS file launches PowerShell with `-WindowStyle Hidden`, preventing the console flash.

---

### Application is slow with many files

**Symptom:** Preview or rename operations are noticeably slow with large directories.

**Cause:** The preview list rebuilds entirely on each update. Directories with thousands of video files may take a moment to process.

**Fix:** This is expected for very large directories. The application processes files sequentially. For best performance, point it at folders with a few hundred files at a time.

---

## Known Limitations

- **Video files only** -- The application filters exclusively for video extensions; other file types are not supported
- **Single folder depth** -- Only scans the selected folder; subdirectories are not included
- **No undo** -- Renames cannot be reverted from within the application (consider backing up files first)
- **Year detection requires delimiters** -- Years must be wrapped in `()` or `[]` to be recognized
- **Case-sensitive name comparison** -- The skip-if-unchanged check uses exact case matching
- **Counter is always two digits** -- The `{counter}` token zero-pads to two digits (01-99); files beyond 99 will use three digits (100, 101...)

---

## License

This project is provided as-is for personal use. Feel free to modify and distribute.
