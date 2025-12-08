@echo off
echo Building Project...

:: Compile the project
cmake --build build

:: Check if the build failed
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ****************************
    echo *** BUILD FAILED! Errors above ***
    echo ****************************
    pause
    exit /b
)

echo.
echo Build Successful! Launching...
echo.

:: Add MinGW to path for DLLs
set PATH=C:\msys64\ucrt64\bin;%PATH%

:: Run the executable
build\Blackhole.exe

:: Keep window open on crash
if %ERRORLEVEL% NEQ 0 pause