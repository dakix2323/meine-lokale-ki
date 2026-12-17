# ==========================================
# Meine lokale KI
# Version 0.2
# ==========================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

# ==========================================
# Einstellungen
# ==========================================

$Model = "llama3.2"
$Version = "0.2"

# ==========================================
# Farben
# ==========================================

$BackgroundColor = [System.Drawing.Color]::FromArgb(24, 24, 28)
$PanelColor = [System.Drawing.Color]::FromArgb(32, 32, 38)
$InputColor = [System.Drawing.Color]::FromArgb(43, 43, 52)

$TextColor = [System.Drawing.Color]::FromArgb(235, 235, 240)
$SecondaryColor = [System.Drawing.Color]::FromArgb(160, 160, 170)

$AccentColor = [System.Drawing.Color]::FromArgb(80, 160, 255)
$UserColor = [System.Drawing.Color]::FromArgb(110, 195, 255)
$AiColor = [System.Drawing.Color]::FromArgb(235, 235, 240)
$ErrorColor = [System.Drawing.Color]::FromArgb(255, 110, 110)
$WaitingColor = [System.Drawing.Color]::Gold

# ==========================================
# Variablen
# ==========================================

$script:IsBusy = $false
$script:AiProcess = $null

# ==========================================
# Hauptfenster
# ==========================================

$form = New-Object System.Windows.Forms.Form
$form.Text = "Meine lokale KI - Version $Version"
$form.StartPosition = "CenterScreen"
$form.Size = New-Object System.Drawing.Size(950, 700)
$form.MinimumSize = New-Object System.Drawing.Size(700, 500)
$form.BackColor = $BackgroundColor
$form.ForeColor = $TextColor
$form.Font = New-Object System.Drawing.Font(
    "Segoe UI",
    10,
    [System.Drawing.FontStyle]::Regular
)

# ==========================================
# Kopfbereich
# ==========================================

$header = New-Object System.Windows.Forms.Panel
$header.Dock = [System.Windows.Forms.DockStyle]::Top
$header.Height = 82
$header.BackColor = $PanelColor
$form.Controls.Add($header)

$title = New-Object System.Windows.Forms.Label
$title.Text = "Meine lokale KI"
$title.AutoSize = $true
$title.Location = New-Object System.Drawing.Point(25, 12)
$title.ForeColor = $TextColor
$title.Font = New-Object System.Drawing.Font(
    "Segoe UI Semibold",
    20,
    [System.Drawing.FontStyle]::Bold
)
$header.Controls.Add($title)

$status = New-Object System.Windows.Forms.Label
$status.Text = "● Bereit  |  Version $Version  |  Modell: $Model"
$status.AutoSize = $true
$status.Location = New-Object System.Drawing.Point(29, 51)
$status.ForeColor = [System.Drawing.Color]::LightGreen
$status.Font = New-Object System.Drawing.Font(
    "Segoe UI",
    9
)
$header.Controls.Add($status)

# ==========================================
# Chatbereich
# ==========================================

$chatBox = New-Object System.Windows.Forms.RichTextBox
$chatBox.Dock = [System.Windows.Forms.DockStyle]::Fill
$chatBox.ReadOnly = $true
$chatBox.BorderStyle = [System.Windows.Forms.BorderStyle]::None
$chatBox.BackColor = $BackgroundColor
$chatBox.ForeColor = $TextColor
$chatBox.Font = New-Object System.Drawing.Font(
    "Segoe UI",
    11
)
$chatBox.ScrollBars = [System.Windows.Forms.RichTextBoxScrollBars]::Vertical
$chatBox.Padding = New-Object System.Windows.Forms.Padding(25, 20, 25, 20)
$form.Controls.Add($chatBox)

# ==========================================
# Eingabebereich
# ==========================================

$bottomPanel = New-Object System.Windows.Forms.Panel
$bottomPanel.Dock = [System.Windows.Forms.DockStyle]::Bottom
$bottomPanel.Height = 95
$bottomPanel.BackColor = $PanelColor
$form.Controls.Add($bottomPanel)

$inputBox = New-Object System.Windows.Forms.TextBox
$inputBox.Location = New-Object System.Drawing.Point(25, 20)
$inputBox.Height = 42
$inputBox.BackColor = $InputColor
$inputBox.ForeColor = $TextColor
$inputBox.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$inputBox.Font = New-Object System.Drawing.Font(
    "Segoe UI",
    11
)
$inputBox.Anchor = (
    [System.Windows.Forms.AnchorStyles]::Left -bor
    [System.Windows.Forms.AnchorStyles]::Right -bor
    [System.Windows.Forms.AnchorStyles]::Top
)
$bottomPanel.Controls.Add($inputBox)

$sendButton = New-Object System.Windows.Forms.Button
$sendButton.Text = "Senden"
$sendButton.Width = 105
$sendButton.Height = 42
$sendButton.BackColor = $AccentColor
$sendButton.ForeColor = [System.Drawing.Color]::White
$sendButton.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$sendButton.FlatAppearance.BorderSize = 0
$sendButton.Font = New-Object System.Drawing.Font(
    "Segoe UI Semibold",
    10,
    [System.Drawing.FontStyle]::Bold
)
$sendButton.Anchor = (
    [System.Windows.Forms.AnchorStyles]::Right -bor
    [System.Windows.Forms.AnchorStyles]::Top
)
$bottomPanel.Controls.Add($sendButton)

$hint = New-Object System.Windows.Forms.Label
$hint.Text = "Enter drücken zum Senden"
$hint.AutoSize = $true
$hint.Location = New-Object System.Drawing.Point(28, 68)
$hint.ForeColor = $SecondaryColor
$hint.Font = New-Object System.Drawing.Font(
    "Segoe UI",
    8
)
$bottomPanel.Controls.Add($hint)

# ==========================================
# Fenstergröße anpassen
# ==========================================

function Update-Layout {
    $sendButton.Left = $bottomPanel.ClientSize.Width - $sendButton.Width - 25
    $sendButton.Top = 20

    $inputBox.Left = 25
    $inputBox.Top = 20
    $inputBox.Width = $sendButton.Left - $inputBox.Left - 15
}

$form.Add_Resize({
    Update-Layout
})

# ==========================================
# Text in den Chat schreiben
# ==========================================

function Add-ChatText {
    param(
        [string]$Text,
        [System.Drawing.Color]$Color,
        [bool]$Bold = $false
    )

    $chatBox.SelectionStart = $chatBox.TextLength
    $chatBox.SelectionLength = 0
    $chatBox.SelectionColor = $Color

    if ($Bold) {
        $chatBox.SelectionFont = New-Object System.Drawing.Font(
            "Segoe UI Semibold",
            11,
            [System.Drawing.FontStyle]::Bold
        )
    }
    else {
        $chatBox.SelectionFont = New-Object System.Drawing.Font(
            "Segoe UI",
            11,
            [System.Drawing.FontStyle]::Regular
        )
    }

    $chatBox.AppendText($Text)
    $chatBox.ScrollToCaret()
}

# ==========================================
# Status setzen
# ==========================================

function Set-ReadyStatus {
    $status.Text = "● Bereit  |  Version $Version  |  Modell: $Model"
    $status.ForeColor = [System.Drawing.Color]::LightGreen
}

# ==========================================
# Begrüßung
# ==========================================

Add-ChatText `
    "Willkommen bei deiner lokalen KI.`r`n`r`n" `
    $AccentColor `
    $true

Add-ChatText `
    "Schreibe eine Nachricht und drücke Enter.`r`n" `
    $SecondaryColor `
    $false

Add-ChatText `
    "Version $Version`r`n`r`n" `
    $SecondaryColor `
    $false

# ==========================================
# KI-Anfrage senden
# ==========================================

function Send-Question {
    if ($script:IsBusy) {
        return
    }

    $question = $inputBox.Text.Trim()

    if ([string]::IsNullOrWhiteSpace($question)) {
        return
    }

    # Eingabefeld sofort leeren
    $inputBox.Clear()
    $inputBox.Focus()

    # Nachricht des Benutzers anzeigen
    Add-ChatText `
        "Du:`r`n" `
        $UserColor `
        $true

    Add-ChatText `
        "$question`r`n`r`n" `
        $TextColor `
        $false

    # Status oben ändern
    $status.Text = "● KI denkt nach ...  |  Version $Version"
    $status.ForeColor = $WaitingColor

    $script:IsBusy = $true
    $inputBox.Enabled = $false
    $sendButton.Enabled = $false

    # Prozessinformationen für Ollama
    $processInfo = New-Object System.Diagnostics.ProcessStartInfo
    $processInfo.FileName = "ollama.exe"
    $processInfo.Arguments = "run $Model `"$question`""
    $processInfo.UseShellExecute = $false
    $processInfo.CreateNoWindow = $true
    $processInfo.RedirectStandardOutput = $true
    $processInfo.RedirectStandardError = $true
    $processInfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $processInfo.StandardErrorEncoding = [System.Text.Encoding]::UTF8

    try {
        $script:AiProcess = New-Object System.Diagnostics.Process
        $script:AiProcess.StartInfo = $processInfo

        [void]$script:AiProcess.Start()

        # Timer prüft später, ob Ollama fertig ist
        $responseTimer.Start()
    }
    catch {
        Add-ChatText `
            "Fehler beim Starten von Ollama:`r`n$($_.Exception.Message)`r`n`r`n" `
            $ErrorColor `
            $true

        $script:IsBusy = $false
        $script:AiProcess = $null

        $inputBox.Enabled = $true
        $sendButton.Enabled = $true
        $inputBox.Focus()

        Set-ReadyStatus
    }
}

# ==========================================
# Timer für die KI-Antwort
# ==========================================

$responseTimer = New-Object System.Windows.Forms.Timer
$responseTimer.Interval = 300

$responseTimer.Add_Tick({
    if (-not $script:IsBusy) {
        return
    }

    if ($null -eq $script:AiProcess) {
        return
    }

    try {
        if (-not $script:AiProcess.HasExited) {
            return
        }

        $responseTimer.Stop()

        $answer = $script:AiProcess.StandardOutput.ReadToEnd()
        $errorText = $script:AiProcess.StandardError.ReadToEnd()

        if ([string]::IsNullOrWhiteSpace($answer)) {
            $answer = $errorText
        }

        if ([string]::IsNullOrWhiteSpace($answer)) {
            $answer = "Ollama hat keine Antwort zurückgegeben."
        }

        Add-ChatText `
            "KI:`r`n" `
            $AiColor `
            $true

        Add-ChatText `
            "$($answer.Trim())`r`n`r`n" `
            $TextColor `
            $false

        $script:AiProcess.Dispose()
        $script:AiProcess = $null
        $script:IsBusy = $false

        $inputBox.Enabled = $true
        $sendButton.Enabled = $true
        $inputBox.Focus()

        Set-ReadyStatus
    }
    catch {
        $responseTimer.Stop()

        Add-ChatText `
            "Fehler beim Lesen der KI-Antwort:`r`n$($_.Exception.Message)`r`n`r`n" `
            $ErrorColor `
            $true

        if ($null -ne $script:AiProcess) {
            try {
                $script:AiProcess.Dispose()
            }
            catch {
            }
        }

        $script:AiProcess = $null
        $script:IsBusy = $false

        $inputBox.Enabled = $true
        $sendButton.Enabled = $true
        $inputBox.Focus()

        Set-ReadyStatus
    }
})

# ==========================================
# Enter-Taste
# ==========================================

$inputBox.Add_KeyDown({
    param(
        $sender,
        $event
    )

    if ($event.KeyCode -eq [System.Windows.Forms.Keys]::Enter) {
        $event.SuppressKeyPress = $true
        $event.Handled = $true

        Send-Question
    }
})

# ==========================================
# Senden-Button
# ==========================================

$sendButton.Add_Click({
    Send-Question
})

# ==========================================
# Beim Anzeigen des Fensters
# ==========================================

$form.Add_Shown({
    Update-Layout
    $inputBox.Focus()
})

# ==========================================
# Beim Schließen aufräumen
# ==========================================

$form.Add_FormClosing({
    $responseTimer.Stop()

    if ($null -ne $script:AiProcess) {
        try {
            if (-not $script:AiProcess.HasExited) {
                $script:AiProcess.Kill()
            }

            $script:AiProcess.Dispose()
        }
        catch {
        }
    }
})

# ==========================================
# GUI starten
# ==========================================

[System.Windows.Forms.Application]::Run($form)
