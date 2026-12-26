@echo off
cd /d "%~dp0"
if not exist journaux mkdir journaux
if exist maj.zip (
  echo Mise a jour de la copie du jeu...
  "%SystemRoot%\System32\tar.exe" -xf maj.zip -C . > journaux\maj.txt 2>&1
  move /y maj.zip journaux\maj_appliquee.zip > nul
)
rem V281 : le casque simule : le jeu sur l'ecran dessine les deux yeux du casque (sa taille d'image, ses reglages).
rem On joue au clavier et a la souris ; la sonde note la fluidite comme au casque (journaux\casque_simule.txt).
if exist journaux\casque_simule_1.txt del journaux\casque_simule_1.txt
if exist journaux\casque_simule.txt ren journaux\casque_simule.txt casque_simule_1.txt
echo Le jeu demarre en casque simule (pas besoin du casque). Quand vous quittez, la fenetre se ferme.
> journaux\casque_simule.txt echo debut %date% %time%
"%~dp0..\Godot_v4.7.2-stable_win64_console.exe" --render-thread separate --path "%~dp0jeu" --xr-mode off --resolution 1600x860 -- --casque-simule >> journaux\casque_simule.txt 2>&1
>> journaux\casque_simule.txt echo FINI %errorlevel% %date% %time%
