@echo off
cd /d "%~dp0"
if not exist journaux mkdir journaux
if exist maj.zip (
  echo Mise a jour de la copie du jeu...
  "%SystemRoot%\System32\tar.exe" -xf maj.zip -C . > journaux\maj.txt 2>&1
  move /y maj.zip journaux\maj_appliquee.zip > nul
)
rem V206 : on garde les journaux des cinq parties d'avant (vr_1.txt : la precedente)
if exist journaux\vr_5.txt del journaux\vr_5.txt
if exist journaux\vr_4.txt ren journaux\vr_4.txt vr_5.txt
if exist journaux\vr_3.txt ren journaux\vr_3.txt vr_4.txt
if exist journaux\vr_2.txt ren journaux\vr_2.txt vr_3.txt
if exist journaux\vr_1.txt ren journaux\vr_1.txt vr_2.txt
if exist journaux\vr.txt ren journaux\vr.txt vr_1.txt
rem V226 : l'image est preparee sur un second coeur (comme dans l'EXE VR ; la copie de controle ne le faisait pas)
echo Lancez d'abord Quest Link dans le casque. Le jeu demarre en VR ; quand il s'arrete, la fenetre se ferme.
> journaux\vr.txt echo debut %date% %time%
"%~dp0..\Godot_v4.7.2-stable_win64_console.exe" --render-thread separate --path "%~dp0jeu" >> journaux\vr.txt 2>&1
>> journaux\vr.txt echo FINI %errorlevel% %date% %time%
