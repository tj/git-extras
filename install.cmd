@ECHO OFF
:: don't leak env variables into the calling interpreter...
setlocal
:: better defaults for dealing with quotes...
:: You need to escape ! afterwards with ^^! or "^!"
SETLOCAL enabledelayedexpansion

:: A comment on quotes around file path variables:
:: only add quotes around the variable when you use the variable
:: as a file path (exists, type, pipe,...) and the parenthesis of a
:: for, not when used as a string (-> setting variables)

:: more does not work if the codepage is set to unicode 65001
for /F "tokens=*" %%F in ('chcp') do (
    for %%A in (%%F) do (set _last=%%A)
)
SET CP=%_last:~0%
if "!CP:~-1!"=="." (
    SET CP=!CP:~0,-1!
)
chcp 850 > NUL
:: echo %CP%

:: not so sane default...
SET PREFIX=C:\SCM\PortableGit\mingw64

:: The architecture directory (mingw64, clangarm64, ucrt64, ...) is the one
:: holding libexec\git-core; git --exec-path reports its location. Fall back
:: to the legacy detection below when git cannot tell us.
set EXECPATH=
for /F "delims=" %%F in ('git --exec-path 2^>NUL') do if not defined EXECPATH set "EXECPATH=%%F"
if not defined EXECPATH goto :legacydetect
for %%F in ("%EXECPATH%\..\..") do set "GITPREFIX=%%~fF"
if not exist "%GITPREFIX%\libexec\git-core\git.exe" goto :legacydetect
for %%F in ("%GITPREFIX%") do set "GITARCH=%%~nxF"
SET PREFIX=%GITPREFIX%
goto :foundprefix

:legacydetect
:: find a git.exe in path and use that as a default dir
where /Q git.exe
if errorlevel 1 goto :defaultpath

for /F "delims=" %%F in ('where git.exe') do (
    set bindir=%%~dpF
    rem break after the first, so that we get the first in path
    goto :break
)
goto :defaultpath

:break
rem remove the last slash
SET bindir=%bindir:~0,-1%
for %%G in ("%bindir%") do set installdir=%%~dpG
rem strip a trailing slash so we can inspect the leaf directory name
if "%installdir:~-1%"=="\" set installdir=%installdir:~0,-1%
rem git.exe found under <GitRoot>\mingw64\bin or <GitRoot>\clangarm64\bin
rem means installdir already is the architecture directory itself
for %%G in ("%installdir%") do set archdir=%%~nxG
if /I "%archdir%"=="mingw64" (
    set PREFIX=%installdir%
) else if /I "%archdir%"=="clangarm64" (
    set PREFIX=%installdir%
) else if exist "%installdir%\mingw64" (
    set PREFIX=%installdir%\mingw64
) else if exist "%installdir%\clangarm64" (
    set PREFIX=%installdir%\clangarm64
) else (
    set PREFIX=%installdir%\mingw64
)
goto :foundprefix

:defaultpath
:: default for Git for Windows 2.x
if exist "%ProgramFiles%\Git" (
    if exist "%ProgramFiles%\Git\mingw64" (
        set PREFIX=%ProgramFiles%\Git\mingw64
    ) else if exist "%ProgramFiles%\Git\clangarm64" (
        set PREFIX=%ProgramFiles%\Git\clangarm64
    ) else (
        set PREFIX=%ProgramFiles%\Git\mingw64
    )
)

:foundprefix
:: overwrite with whatever the user supplied...
IF NOT "%~1"=="" goto :userprefix
goto :prefixready

:userprefix
:: just supplying the git dir, or any architecture directory below it, is enough.
:: A root holding several architecture directories resolves to the one git reports.
for %%G in ("%~1") do set "USERDIR=%%~fG"
if exist "%USERDIR%\libexec\git-core" (
    set PREFIX=%USERDIR%
    goto :prefixready
)
call :pickarch "%USERDIR%"
goto :prefixready

:prefixready
:: remove a trailing slash, but only after removing quotes...
set PREFIX=!PREFIX:"=!
IF %PREFIX:~-1%==\ SET PREFIX=%PREFIX:~0,-1%

for %%H in ("%PREFIX%") do set GIT_INSTALL_DIR=%%~dpH

set GIT_INSTALL_DIR=!GIT_INSTALL_DIR:"=!
IF %GIT_INSTALL_DIR:~-1%==\ SET GIT_INSTALL_DIR=%GIT_INSTALL_DIR:~0,-1%

:: an architecture directory always carries libexec\git-core
if not exist "%PREFIX%\libexec\git-core" (
    echo No libexec folder found in %PREFIX%.
    echo.
    echo Please supply a proper "Git for Windows" install path, either the
    echo git root or the architecture directory below it:
    echo "install.cmd c:\[git-install-path]"
    set ERROR=1
    goto :exit
)

echo Installing to %PREFIX%
SET HTMLDIR=%PREFIX%\share\doc\git-doc
SET GITEXTRAS=%~dp0

IF NOT EXIST "%PREFIX%\bin" MKDIR "%PREFIX%\bin"

:: Check that we can install into that dir or need admin rights...
set _testfile=%PREFIX%\bin\testfile_to_check_if_dir_is_writeable-577423947123.~
copy NUL "%_testfile%" >NUL 2>&1
IF EXIST "%_testfile%" (
    set IS_WRITEABLE=yes
    del "%_testfile%"
) else (
    set IS_WRITEABLE=no
)
if "%IS_WRITEABLE%"=="no" (
    echo.
    echo Directory for binaries ["%PREFIX%\bin"] is not writeable by install.cmd.
    echo.
    echo You probably need to run install.cmd from an admin prompt.
    set ERROR=1
    goto :exit
)

FOR /F "eol=# delims=" %%A in (not_need_git_repo) DO (
    SET COMMANDS_WITHOUT_REPO=!COMMANDS_WITHOUT_REPO! %%A
)

echo Installing binaries...
FOR /R "%GITEXTRAS%\bin" %%i in (*.*) DO (
    IF "%DEBUG%"=="true" ( ECHO "Writing File: %PREFIX%\bin\%%~ni" )
    SET "COMMAND_SOURCE=%%~ni"
    REM Git for Windows can check out symbolic links as text files.
    IF "%%~ni"=="git-show-tree" SET "COMMAND_SOURCE=git-show-graph"

    ECHO #^^!/usr/bin/env bash > "%PREFIX%\bin\%%~ni"
    TYPE "%GITEXTRAS%\helper\reset-env" >> "%PREFIX%\bin\%%~ni"
    TYPE "%GITEXTRAS%\helper\git-extra-utility" >> "%PREFIX%\bin\%%~ni"
    TYPE "%GITEXTRAS%\helper\is-git-repo" >> "%PREFIX%\bin\%%~ni"

    REM Added /E option for installation fix on Windows 10.0.17134 and higher
    MORE /E +2 "%GITEXTRAS%\bin\!COMMAND_SOURCE!" >> "%PREFIX%\bin\%%~ni"
)

FOR %%i in (%COMMANDS_WITHOUT_REPO%) DO (
    IF "%DEBUG%"=="true" ( ECHO "Writing File: %PREFIX%\bin\%%i" )

    ECHO #^^!/usr/bin/env bash > "%PREFIX%\bin\%%i"
    TYPE "%GITEXTRAS%\helper\reset-env" >> "%PREFIX%\bin\%%i"
    TYPE "%GITEXTRAS%\helper\git-extra-utility" >> "%PREFIX%\bin\%%i"

    REM Added /E option for installation fix on Windows 10.0.17134 and higher
    MORE /E +2 "%GITEXTRAS%\bin\%%i" >> "%PREFIX%\bin\%%i"
)

echo Installing man pages...
set _QUIET=/NP /NFL /NDL /NJS /NJH
ROBOCOPY %_QUIET% /IS "%GITEXTRAS%\man" "%HTMLDIR%" *.html
IF %ERRORLEVEL% GTR 7 (
    echo Not all html docs could be copied to "%GITEXTRAS%\man".
    echo.
    echo You probably need to run the install.cmd script from an admin prompt.
    set ERROR=1
    goto :exit
)
echo done

if not exist "%GIT_INSTALL_DIR%\usr\bin\column.exe" (
    where /Q column.exe
    if errorlevel 1 (
        echo.
        echo column.exe is missing: Not in "%GIT_INSTALL_DIR%\usr\bin" or in PATH!
        echo.
        echo "git summary", "git summary-line" and "git ignore-io" do not work without.
        echo If you need these commands, please install Git for Windows > 2.7.0.
        echo.
    )
)


:exit
@chcp %CP% > NUL
:: Expand %ERROR% before endlocal discards the local error status.
@endlocal & exit /b %ERROR%

:pickarch
:: %1 is a git root: prefer the architecture directory git reports, then the legacy names.
set "ROOT=%~1"
if defined GITARCH if exist "%ROOT%\%GITARCH%\libexec\git-core" (
    SET PREFIX=%ROOT%\%GITARCH%
    goto :eof
)
if exist "%ROOT%\mingw64\libexec\git-core" (
    SET PREFIX=%ROOT%\mingw64
    goto :eof
)
if exist "%ROOT%\clangarm64\libexec\git-core" (
    SET PREFIX=%ROOT%\clangarm64
    goto :eof
)
for /D %%G in ("%ROOT%\*") do if exist "%%~fG\libexec\git-core\git.exe" (
   set "PREFIX=%%~fG"
   goto :eof
)
echo Using git install path "%ROOT%" as PREFIX, please make sure it's really a
echo path to the git architecture directory, the one holding libexec and bin...
echo.
SET PREFIX=%ROOT%
goto :eof
