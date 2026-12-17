Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

# ============================================================
# GITHUB-DATEN
# ============================================================

$GitHubBenutzer = "dakix_2323"
$GitHubRepository = "meine-lokale-ki"
$GitHubBranch = "main"

$RawBaseUrl =
    "https://raw.githubusercontent.com/$GitHubBenutzer/$GitHubRepository/$GitHubBranch"

$VersionUrl = "$RawBaseUrl/version.json"
$GuiDownloadUrl = "$RawBaseUrl/ai_gui.ps1"

# ============================================================
# LOKALE PFADE
# ============================================================

$LocalFolder = Split-Path -Parent $MyInvocation.MyCommand.Path

$VersionFile = Join-Path `
    $LocalFolder `
    "version.txt"

$GuiFile = Join-Path `
    $LocalFolder `
    "ai_gui.ps1"

$NewGuiFile = Join-Path `
    $LocalFolder `
    "ai_gui.new.ps1"

$BackupFile = Join-Path `
    $LocalFolder `
    "ai_gui.backup.ps1"

# ============================================================
# LOKALE VERSION
# ============================================================

if (-not (Test-Path $VersionFile)) {
    "0.1" | Set-Content `
        -Path $VersionFile `
        -Encoding UTF8
}

$localVersionText = (
    Get-Content `
        -Path $VersionFile `
        -Raw
).Trim()

try {
    $localVersion = [version]$localVersionText
}
catch {
    $localVersion = [version]"0.2"
}

# ============================================================
# GITHUB-VERSION ABRUFEN
# ============================================================

try {
    $updateInfo = Invoke-RestMethod `
        -Uri $VersionUrl `
        -Method Get `
        -TimeoutSec 8
}
catch {
    # Kein Internet oder GitHub nicht erreichbar:
    # Die KI darf trotzdem starten.
    exit 0
}

if ($null -eq $updateInfo.version) {
    exit 0
}

try {
    $remoteVersion = [version]$updateInfo.version
}
catch {
    exit 0
}

if ($remoteVersion -le $localVersion) {
    exit 0
}

$notes = [string]$updateInfo.notes

$message = @"
Eine neue Version ist verfügbar.

Installierte Version: $localVersion
Neue Version: $remoteVersion

Änderungen:
$notes

Möchtest du das Update installieren?
"@

$result = [System.Windows.Forms.MessageBox]::Show(
    $message,
    "Neue Version verfügbar",
    [System.Windows.Forms.MessageBoxButtons]::YesNo,
    [System.Windows.Forms.MessageBoxIcon]::Information
)

if ($result -ne [System.Windows.Forms.DialogResult]::Yes) {
    exit 0
}

# ============================================================
# NEUE GUI HERUNTERLADEN
# ============================================================

try {
    Invoke-Web