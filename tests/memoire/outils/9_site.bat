@echo off
cd /d "%~dp0"
if not exist journaux mkdir journaux
if not exist films mkdir films
if not exist site.zip (
  echo Il manque site.zip dans ce dossier.
  pause
  exit /b 1
)
echo Mise en place de l'outil du site...
"%SystemRoot%\System32\tar.exe" -xf site.zip -C . > journaux\site_maj.txt 2>&1
> journaux\site.txt echo debut %date% %time%
echo.
echo Les photos du site : le jeu passe d'un endroit a l'autre tout seul, puis se ferme. Ne touchez a rien.
"%~dp0..\Godot_v4.7.2-stable_win64_console.exe" --path "%~dp0jeu" --xr-mode off --audio-driver Dummy --resolution 1920x1080 --position 0,0 -- plan=photos >> journaux\site.txt 2>&1
>> journaux\site.txt echo PHOTOS_FIN %errorlevel% %date% %time%
"%SystemRoot%\System32\tar.exe" -a -c -f films\site1.zip -C films site1 >> journaux\site_maj.txt 2>&1
for %%p in (archipel ombrelac neopolis_avenue neopolis_tours magie) do (
  echo Le film %%p : le jeu se relance, filme, puis se ferme...
  "%~dp0..\Godot_v4.7.2-stable_win64_console.exe" --path "%~dp0jeu" --xr-mode off --resolution 1920x1080 --position 0,0 --fixed-fps 60 --write-movie "%~dp0films\%%p.avi" -- plan=%%p >> journaux\site.txt 2>&1
  >> journaux\site.txt echo FILM_FIN %%p %errorlevel% %date% %time%
)
"%SystemRoot%\System32\tar.exe" -a -c -f films\site1.zip -C films site1 >> journaux\site_maj.txt 2>&1
rem la copie du jeu redevient ce qu'elle etait (le dernier paquet applique), sauf si un paquet attend deja
if not exist maj.zip if exist journaux\maj_appliquee.zip "%SystemRoot%\System32\tar.exe" -xf journaux\maj_appliquee.zip -C . >> journaux\site_maj.txt 2>&1
>> journaux\site.txt echo FINI %date% %time%
echo.
echo C'est fini. Vous pouvez fermer cette fenetre.
pause
