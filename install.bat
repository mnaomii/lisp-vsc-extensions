@echo off
setlocal
cd /d "%~dp0"
echo Lisp Colors installer
echo.

if not exist "%~dp0lisp-colors.vsix" (
  echo ERROR: lisp-colors.vsix is missing from this folder.
  echo Download the whole folder again, then run this installer.
  goto :fail
)

set "CODE_CMD="
for %%I in (code.cmd) do if not defined CODE_CMD set "CODE_CMD=%%~$PATH:I"
if not defined CODE_CMD if exist "%LOCALAPPDATA%\Programs\Microsoft VS Code\bin\code.cmd" set "CODE_CMD=%LOCALAPPDATA%\Programs\Microsoft VS Code\bin\code.cmd"
if not defined CODE_CMD if exist "%ProgramFiles%\Microsoft VS Code\bin\code.cmd" set "CODE_CMD=%ProgramFiles%\Microsoft VS Code\bin\code.cmd"
if not defined CODE_CMD (
  echo ERROR: VS Code was not found.
  echo Install VS Code first, then run this installer again.
  goto :fail
)

echo Installing the extension into VS Code...
call "%CODE_CMD%" --install-extension "%~dp0lisp-colors.vsix" --force < nul
if errorlevel 1 (
  echo ERROR: VS Code could not install the extension.
  goto :fail
)
echo Extension installed. Colors will work after VS Code reloads.
echo.

echo Checking the Run button requirement (WSL)...
wsl -e true >nul 2>&1 < nul
if errorlevel 1 goto :no_wsl

wsl -e clisp --version >nul 2>&1 < nul
if errorlevel 1 goto :no_clisp

echo CLISP found in WSL. The Run button is ready.
goto :finish

:no_wsl
echo WARNING: WSL is not working. Colors work, but the Run button needs WSL.
echo To fix it:
echo   1. Open PowerShell or Windows Terminal as administrator.
echo   2. Run:  wsl --install
echo   3. Restart the computer.
echo   4. Run this installer again.
goto :finish

:no_clisp
echo WARNING: CLISP is not installed in WSL. The Run button needs it.
set "ANSWER="
set /p "ANSWER=Install CLISP in WSL now? (Y/N): "
if /i "%ANSWER%"=="Y" goto :install_clisp
echo.
echo Skipped. To install it later, run this command in PowerShell:
echo   wsl -u root -e sh -c ^"apt-get update ^&^& apt-get install -y clisp^"
goto :finish

:install_clisp
echo Installing CLISP in WSL (this can take a few minutes)...
wsl -u root -e sh -c "apt-get update && apt-get install -y clisp"
wsl -e clisp --version >nul 2>&1 < nul
if errorlevel 1 (
  echo ERROR: CLISP is still not working in WSL. Install failed.
  goto :fail
)
echo CLISP installed in WSL. The Run button is ready.
goto :finish

:finish
echo.
echo Done. Reload or restart VS Code to use Lisp Colors.
pause
exit /b 0

:fail
echo.
echo The installation did not finish. See the message above.
echo Reload or restart VS Code after fixing the problem, then run this installer again.
pause
exit /b 1
