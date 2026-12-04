@echo off
chcp 65001 >nul
echo ================================
echo  HoolGo appyg beltgej baina...
echo ================================
call flutter create --project-name hoolgo --org mn.hoolgo --platforms=android,web,windows .
call flutter pub get
echo.
echo Beleen! Odoo "flutter run -d chrome" esvel VS Code deer F5 darna uu.
pause
