@echo off
setlocal

set "ROOT=%~1"
if not defined ROOT set "ROOT=%~dp0"
for %%I in ("%ROOT%") do set "ROOT=%%~fI"
set "LOG=%ROOT%\accumulative.log"

rem Extensions included when none are supplied on the command line.
rem Add or remove quoted extensions here, with or without a leading dot.
set INCLUDED_EXTENSIONS=".h" ".cpp" ".js" ".html"

rem Additional filename patterns included with INCLUDED_EXTENSIONS.
rem Examples: "README*" "*.inl" "specific-file.txt"
set INCLUDED_FILE_PATTERNS=

rem Folder names to exclude from the accumulated output.
rem Add or remove quoted names here. Names containing spaces are supported.
set EXCLUDED_FOLDERS=".git" ".svn" ".hg" ".vs" ".vscode" ".idea" ".cache" ".gradle" ".pio" "node_modules" "bower_components" "__pycache__" ".pytest_cache" ".mypy_cache" ".ruff_cache" "blitter"

rem File names to exclude regardless of the requested extension.
rem Add or remove quoted names here. Matching is case-insensitive.
set EXCLUDED_FILES="Thumbs.db" "desktop.ini" ".DS_Store"

rem Filename patterns to exclude after the include lists are evaluated.
rem Examples: "*.min.js" "*.generated.*" "temporary-*"
set EXCLUDED_FILE_PATTERNS=

shift

if "%~1"=="" goto configuredFiles

:nextExtension
if "%~1"=="" goto done
call :appendExtension "%~1"
shift
goto nextExtension

:configuredFiles
for %%E in (%INCLUDED_EXTENSIONS%) do call :appendExtension "%%~E"
for %%P in (%INCLUDED_FILE_PATTERNS%) do call :appendPattern "%%~P"

:done
endlocal
exit /B

:appendExtension
set "EXTENSION=%~1"
if "%EXTENSION:~0,1%"=="." set "EXTENSION=%EXTENSION:~1%"
call :appendPattern "*.%EXTENSION%"
exit /B

:appendPattern
for /R "%ROOT%" %%F in ("%~1") do if exist "%%~fF" call :appendFile "%%~fF"
exit /B

:appendFile
if /I "%~f1"=="%LOG%" exit /B
if /I "%~f1"=="%~f0" exit /B
call :isExcludedFolder "%~f1"
if not errorlevel 1 exit /B
call :isExcludedFile "%~nx1"
if not errorlevel 1 exit /B
call :isExcludedFilePattern "%~f1"
if not errorlevel 1 exit /B
>>"%LOG%" echo(
>>"%LOG%" echo ===== %~f1 =====
cmd.exe /D /C type "%~f1" >>"%LOG%"
exit /B

:isExcludedFolder
setlocal EnableDelayedExpansion
set "CANDIDATE=\%~f1\"
for %%D in (%EXCLUDED_FOLDERS%) do (
	set "WITHOUT_FOLDER=!CANDIDATE:\%%~D\=!"
	if /I not "!WITHOUT_FOLDER!"=="!CANDIDATE!" (
		endlocal
		exit /B 0
	)
)
endlocal
exit /B 1

:isExcludedFile
for %%F in (%EXCLUDED_FILES%) do if /I "%~1"=="%%~F" exit /B 0
exit /B 1

:isExcludedFilePattern
for %%P in (%EXCLUDED_FILE_PATTERNS%) do (
	for %%M in ("%~dp1%%~P") do if /I "%%~fM"=="%~f1" exit /B 0
)
exit /B 1

