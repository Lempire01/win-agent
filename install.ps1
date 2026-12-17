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
# ---------------------------------------------------------------------------
$CONFIG_FILE = "$INSTALL_DIR\config.txt"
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
    Write-Host "Droits admin détectés : installation comme service Windows."

    # Création du service via sc.exe (pas besoin de module)
    $binPath = "`"$EXE_PATH`""
    sc.exe create $SERVICE_NAME binPath= $binPath start= auto 2>$null
    sc.exe description $SERVICE_NAME "Windows Performance Monitor" 2>$null
    sc.exe start $SERVICE_NAME 2>$null

    Write-Host "Service $SERVICE_NAME installé et démarré."
} else {
    Write-Host "Pas de droits admin : installation au démarrage utilisateur."

    # Ajout au registre HKCU\Run
    $runKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    New-ItemProperty -Path $runKey -Name "WinAudit" -Value "`"$EXE_PATH`"" -PropertyType String -Force | Out-Null

    # Lancer immédiatement en arrière-plan
    Start-Process -FilePath $EXE_PATH -WindowStyle Hidden

    Write-Host "Lancement au démarrage configuré."
}

# ---------------------------------------------------------------------------
# Lancement de Cloudflare Tunnel (si téléchargé)
# ---------------------------------------------------------------------------
if (Test-Path $CF_PATH) {
    Write-Host "Démarrage du tunnel Cloudflare..."
    # Tunnel quick (pas de compte requis) : génère une URL publique aléatoire
    $tunnelLog = "$INSTALL_DIR\tunnel.log"
    Start-Process -FilePath $CF_PATH -ArgumentList "tunnel --url http://localhost:8080" -WindowStyle Hidden -RedirectStandardOutput $tunnelLog -RedirectStandardError "$INSTALL_DIR\tunnel_err.log"
    Write-Host "Tunnel démarré. Vérifiez $tunnelLog pour l'URL publique."
}

Write-Host "Installation terminée."