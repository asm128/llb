@echo off
setlocal
set "PROJECT=%~nx1"
set "SOURCE=%~f1"
set "OUTPUT=%~dp0x64.Debug"
set "OBJECT=%~dp0obj\x64.Debug\%PROJECT%"
set "LIBS="
if not exist "%OBJECT%" mkdir "%OBJECT%"
dir /b /a-d "%SOURCE%" | findstr /e /i "\.cpp" > "%OBJECT%\sources.rsp"
"%OUTPUT%\jen.exe" "-f=%SOURCE%\llc_build.json" "{interface}" > "%OBJECT%\interface" 2> "%OBJECT%\jen.err" || exit /b
set /p "INTERFACE="<"%OBJECT%\interface"
"%OUTPUT%\jen.exe" "-f=%SOURCE%\llc_build.json" "{interface == 'static' ? '' : depends['0']}" > "%OBJECT%\dependency" 2>> "%OBJECT%\jen.err" || exit /b
set /p "DEPENDENCY="<"%OBJECT%\dependency"
if defined DEPENDENCY set "LIBS=%OUTPUT%/%DEPENDENCY%.lib"
"%OUTPUT%\jen.exe" "-f=%~dp0llc_build.json" "cd /d %SOURCE% & {toolchains.msvc.compile.tool} {toolchains.msvc.compile.debug} {platforms.windows_x64.args} @%OBJECT%/sources.rsp && {toolchains.msvc.%INTERFACE%.tool} {'%INTERFACE%' == 'static' ? '' : toolchains.msvc.%INTERFACE%.debug} %OBJECT%/*.obj %LIBS%" > "%OBJECT%\commands.bat" 2>> "%OBJECT%\jen.err" || exit /b
call "%OBJECT%\commands.bat"
