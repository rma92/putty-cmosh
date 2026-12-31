@echo off
setlocal

set "ROOT=%~dp0"
set "CMAKE=cmake"
if exist "C:\w64devkit\bin\cmake.exe" set "CMAKE=C:\w64devkit\bin\cmake.exe"

pushd "%ROOT%"
if errorlevel 1 exit /b 1

if not exist release mkdir release

%CMAKE% --build build-msvc-x64 --config Release --target putty
if errorlevel 1 goto build_failed
copy /Y build-msvc-x64\Release\putty.exe release\putty-amd64.exe >nul
if errorlevel 1 goto copy_failed

%CMAKE% --build build-msvc-x86 --config Release --target putty
if errorlevel 1 goto build_failed
copy /Y build-msvc-x86\Release\putty.exe release\putty-x86.exe >nul
if errorlevel 1 goto copy_failed

if exist build-msvc-arm64\putty.slnx (
    %CMAKE% --build build-msvc-arm64 --config Release --target putty
    if errorlevel 1 goto build_failed
    copy /Y build-msvc-arm64\Release\putty.exe release\putty-arm64.exe >nul
    if errorlevel 1 goto copy_failed
) else (
    echo ARM64 build is not configured; skipping putty-arm64.exe.
)

echo Release binaries are in %ROOT%release
popd
exit /b 0

:build_failed
echo Release build failed.
popd
exit /b 1

:copy_failed
echo Copying a release binary failed.
popd
exit /b 1
