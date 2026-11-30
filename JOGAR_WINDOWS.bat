@echo off
title One More Orbit - Servidor Local Web
cd /d "%~dp0"
set PORT=8080
set URL=http://localhost:%PORT%/

echo ==================================================
echo   One More Orbit - Versao Web Local (Preview)
echo ==================================================
echo.
echo Iniciando servidor local em %URL% ...
echo (Mantenha esta janela aberta enquanto joga. Feche para encerrar.)
echo.

where py >nul 2>nul
if %errorlevel%==0 (
    start "" "%URL%"
    py -3 -m http.server %PORT% --bind 127.0.0.1
    goto :end
)

where python >nul 2>nul
if %errorlevel%==0 (
    start "" "%URL%"
    python -m http.server %PORT% --bind 127.0.0.1
    goto :end
)

where python3 >nul 2>nul
if %errorlevel%==0 (
    start "" "%URL%"
    python3 -m http.server %PORT% --bind 127.0.0.1
    goto :end
)

where npx >nul 2>nul
if %errorlevel%==0 (
    start "" "%URL%"
    npx --yes serve -l %PORT% .
    goto :end
)

echo [ERRO] Nao foi encontrado Python nem Node.js (npx) neste computador.
echo Instale o Python em https://www.python.org/downloads/ ou abra esta pasta
echo usando a extensao "Live Server" do VS Code.
echo.
pause

:end
