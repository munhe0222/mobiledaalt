@echo off
chcp 65001 >nul
rem Вэб хувилбарыг бүтээж GitHub Pages (gh-pages салбар) руу оруулна.
rem Хаяг: https://munhe0222.github.io/mobile/
call flutter build web --release --base-href /mobile/ || exit /b 1
cd build\web
type nul > .nojekyll
if exist .git rmdir /s /q .git
git init -q -b gh-pages
git add -A
git commit -q -m "Вэб хувилбар шинэчлэв"
git push -f https://munhe0222@github.com/munhe0222/mobile.git gh-pages
rmdir /s /q .git
cd ..\..
echo.
echo Beleen! https://munhe0222.github.io/mobile/ (1-2 minutyn daraa shinechlegdene)
pause
