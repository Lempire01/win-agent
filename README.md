# PC Tracker

Agent de tracking discret pour Windows, auto-installable par mail.

## Fonctionnalités

- 📊 **Dashboard système** : CPU, RAM, disque, utilisateurs, processus
- 📁 **Gestionnaire de fichiers** : navigation complète sur tous les disques
- 🎤 **Micro** : enregistrement audio à la demande
- 📷 **Webcam** : capture photo (OpenCV / ffmpeg / PowerShell)
- 💻 **Terminal web** : exécution de commandes à distance
- 🔄 **Autostart automatique** : service Windows ou tâche planifiée
- 🌐 **Accès distant** : via Cloudflare Tunnel (fallback Tailscale)
- 📧 **Installation silencieuse** : déclenchée par un lien email

## Installation

### Option 1 : Installation manuelle
1. Téléchargez `pc_tracker.exe` depuis GitHub Releases
2. Exécutez-le (double-clic)
3. Le tracker démarre sur `http://localhost:8080`

### Option 2 : Installation automatique par mail
1. Cliquez sur le lien dans l'email
2. Le script `.vbs` s'exécute silencieusement
3. Il télécharge et installe le tracker via `install.ps1`
4. Le tracker démarre automatiquement et survit aux redémarrages

## Configuration

Le tracker utilise le port `8080` par défaut. S'il est occupé, il essaie :
- `8443`
- `443`
- `80`

Pour forcer un port, créez un fichier `port.txt` dans le même dossier que `pc_tracker.exe` avec le numéro de port à l'intérieur.

## Architecture

- **Langage** : Python 3.14
- **Serveur** : `http.server` (stdlib, aucune dépendance externe)
- **Packaging** : PyInstaller `--onefile --noconsole`
- **Taille** : ~66 MB (Python + numpy + cv2 + psutil embarqués)

## API

- `GET /` : Dashboard HTML
- `GET /api/system` : Informations système (CPU, RAM, disque)
- `GET /api/users` : Liste des utilisateurs locaux
- `GET /api/processes` : Liste des processus actifs
- `GET /api/files?path=<path>` : Listing d'un dossier
- `GET /api/download?path=<path>` : Téléchargement d'un fichier
- `GET /api/exec?cmd=<command>` : Exécution d'une commande shell
- `GET /api/webcam` : Capture webcam (base64 JPEG)
- `GET /api/micro?duration=<seconds>` : Enregistrement micro (base64 WAV)

## Sécurité

- Pas de mot de passe sur la page web (par design)
- Logs minimaux (`.tracker.log` : 1 ligne, effacé à l'arrêt)
- Processus invisible (pas de fenêtre)
- Autostart discret (service ou tâche planifiée)

## Notes pour le développeur

### Webcam
- **OpenCV** : méthode principale (DSHOW, MSMF, ANY)
- **ffmpeg** : fallback avec détection des formats supportés
- **PowerShell** : fallback final via `Windows.Media.Capture`

Sur les machines sans webcam physique (ex. Meta Quest virtuel), la capture peut échouer — c'est normal.

### Installation silencieuse
Le script `install.vbs` appelle `install.ps1` qui :
1. Télécharge `pc_tracker.exe` depuis GitHub Releases
2. Le place dans `%ProgramData%\pc_tracker`
3. Configure l'autostart (service si admin, sinon tâche planifiée)
4. Démarre le tracker

### Tunnel distant
- **Cloudflare Tunnel** (préféré) : portable, pas besoin d'admin
- **Tailscale** (fallback) : nécessite admin pour installer le client

---

**Licence** : MIT  
**Auteur** : Votre nom ici