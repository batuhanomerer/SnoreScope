@echo off
setlocal
pushd "%~dp0matlab"
where matlab.exe >nul 2>&1
if errorlevel 1 (
    echo Open the matlab folder in MATLAB and run main.
    pause
) else (
    matlab.exe -sd "%~dp0matlab" -r "main"
)
popd
endlocal
