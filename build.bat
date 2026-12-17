@echo off
REM build.bat - Compile main.py en .exe autonome via PyInstaller
REM Résultat : pc_tracker.exe (~15-20 MB), sans console, sans dépendance Python.

pip install pyinstaller psutil --quiet

pyinstaller --onefile --noconsole --name pc_tracker --clean main.py

echo.
echo Compilation terminée. L'exécutable est dans dist\pc_tracker.exe
echo Poussez-le sur GitHub Releases pour que la victime puisse le télécharger.
pause