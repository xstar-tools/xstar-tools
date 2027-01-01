
@echo off
setlocal

set "XSTAR_TOOLS_NATIVE=required"
set "XSTAR_TOOLS_NATIVE_PROFILE=pypi-windows"
set "XSTAR_TOOLS_NATIVE_JOBS=%CPU_COUNT%"
set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"

if not defined XSTAR_TOOLS_NATIVE_JOBS set "XSTAR_TOOLS_NATIVE_JOBS=2"

if not defined CXX exit /b 1
if not defined PYTHON exit /b 1

rem Configure CFITSIO discovery.
set "PKG_CONFIG_PATH=%PREFIX%\Library\lib\pkgconfig;%PREFIX%\Library\share\pkgconfig"
set "PKG_CONFIG_ALLOW_SYSTEM_CFLAGS=1"
set "PKG_CONFIG_ALLOW_SYSTEM_LIBS=1"

rem Explicitly provide the Conda host include directory to MinGW.
set "CPATH=%PREFIX%\Library\include"

rem Verify that the CFITSIO development header exists.
if not exist "%PREFIX%\Library\include\fitsio.h" (
    echo ERROR: CFITSIO header fitsio.h not found
    dir /s /b "%PREFIX%\Library\*fitsio.h"
    exit /b 1
)

%CXX% --version
if errorlevel 1 exit /b 1

make --version
if errorlevel 1 exit /b 1

pkg-config --modversion cfitsio
if errorlevel 1 exit /b 1

pkg-config --cflags cfitsio
if errorlevel 1 exit /b 1

pkg-config --libs cfitsio
if errorlevel 1 exit /b 1

"%PYTHON%" -m pip install . --no-deps --no-build-isolation --no-cache-dir -vv

if errorlevel 1 exit /b 1

endlocal
