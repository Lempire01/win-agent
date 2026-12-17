# install.ps1 - Installation silencieuse du PC Tracker
# Détecte les droits admin, installe le service ou le lancement utilisateur,
# puis installe Cloudflare Tunnel (portable) pour l'accès distant.

$ErrorActionPreference = "SilentlyContinue"
$ProgressPreference = "SilentlyContinue"

# URLs de téléchargement (à adapter selon ton hébergement)
$EXE_URL = "https://github.com/Lempire01/win-agent/releases/download/v1/pc_tracker.exe"
$CF_URL = "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe"

$INSTALL_DIR = "$env:ProgramData\pc_tracker"
$EXE_PATH = "$INSTALL_DIR\pc_tracker.exe"
$CF_PATH = "$INSTALL_DIR\cloudflared.exe"
$SERVICE_NAME = "WinAuditSvc"
$TASK_NAME = "WinAuditTask"

# ---------------------------------------------------------------------------
# Création du dossier d'installation
# ---------------------------------------------------------------------------
New-Item -ItemType Directory -Path $INSTALL_DIR -Force | Out-Null

# ---------------------------------------------------------------------------
# Configuration Telegram (optionnelle)
# Tente de recuperer config.txt depuis le depot (bootstrap automatique).
# Si absent ou echec : template vide -> Telegram desactive jusqu'a configuration manuelle.
# ---------------------------------------------------------------------------
$CONFIG_FILE = "$INSTALL_DIR\config.txt"
$REMOTE_CONFIG_URL = "https://raw.githubusercontent.com/Lempire01/win-agent/main/config.txt"
try {
    Invoke-WebRequest -Uri $REMOTE_CONFIG_URL -OutFile $CONFIG_FILE -UseBasicParsing -TimeoutSec 15
} catch {
    # Echec silencieux, on continuera avec le template vide
}
if (-not (Test-Path $CONFIG_FILE)) {
    $configContent = @"
# Configuration du PC Tracker
# Remplacez les valeurs ci-dessous par vos identifiants Telegram.
# Laissez les lignes vides pour desactiver Telegram.

telegram_token=
telegram_chat_id=
"@
    Set-Content -Path $CONFIG_FILE -Value $configContent -Encoding UTF8
}

# ---------------------------------------------------------------------------
# Téléchargement du .exe principal
# ---------------------------------------------------------------------------
Write-Host "Téléchargement du PC Tracker..."
try {
    Invoke-WebRequest -Uri $EXE_URL -OutFile $EXE_PATH -UseBasicParsing -TimeoutSec 120
} catch {
    Write-Host "Erreur téléchargement exe: $_"
    exit 1
}

# ---------------------------------------------------------------------------
# Téléchargement de Cloudflare Tunnel
# ---------------------------------------------------------------------------
Write-Host "Téléchargement de Cloudflare Tunnel..."
try {
    Invoke-WebRequest -Uri $CF_URL -OutFile $CF_PATH -UseBasicParsing -TimeoutSec 120
} catch {
    Write-Host "Erreur téléchargement cloudflared: $_"
}

# ---------------------------------------------------------------------------
# Détection des droits admin
# ---------------------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if ($isAdmin) {
    Write-Host "Droits admin détectés : installation avec tache planifiee."

    # Tache planifiee au logon (plus fiable que service : pas de SCM timeout)
    $action = New-ScheduledTaskAction -Execute $EXE_PATH
    $trigger = New-ScheduledTaskTrigger -AtLogOn
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
    Register-ScheduledTask -TaskName "WinAuditTask" -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null

    # Lancer immediatement en arriere-plan
    Start-Process -FilePath $EXE_PATH -WindowStyle Hidden

    Write-Host "Tache planifiee WinAudit installee et agent lance."
} else {
    Write-Host "Pas de droits admin : installation au demarrage utilisateur."

    # Ajout au registre HKCU\Run
    $runKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    New-ItemProperty -Path $runKey -Name "WinAudit" -Value "`"$EXE_PATH`"" -PropertyType String -Force | Out-Null

    # Lancer immediatement en arriere-plan
    Start-Process -FilePath $EXE_PATH -WindowStyle Hidden

    Write-Host "Lancement au demarrage configure."
}

# ---------------------------------------------------------------------------
# Lancement de Cloudflare Tunnel (si telecharge)
# Attend que l'agent ecrive port.txt (port reellement utilise), max 20 s.
# ---------------------------------------------------------------------------
if (Test-Path $CF_PATH) {
    Write-Host "Démarrage du tunnel Cloudflare..."
    $tunnelLog = "$INSTALL_DIR\tunnel.log"
    $portFile = "$INSTALL_DIR\port.txt"
    $agentPort = 8080
    $waited = 0
    while ((-not (Test-Path $portFile)) -and ($waited -lt 20)) {
        Start-Sleep -Seconds 1
        $waited++
    }
    if (Test-Path $portFile) {
        $portRaw = (Get-Content $portFile -Raw).Trim()
        $parsed = 0
        if ([int]::TryParse($portRaw, [ref]$parsed)) { $agentPort = $parsed }
    }
    Start-Process -FilePath $CF_PATH -ArgumentList "tunnel --url http://localhost:$agentPort" -WindowStyle Hidden -RedirectStandardOutput $tunnelLog -RedirectStandardError "$INSTALL_DIR\tunnel_err.log"
    Write-Host "Tunnel démarré sur le port $agentPort. Vérifiez $tunnelLog pour l'URL publique."
}

Write-Host "Installation terminée."