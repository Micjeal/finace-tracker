@echo off
echo Downloading Flutter SDK...
powershell -Command "Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.5-stable.zip' -OutFile 'flutter.zip'"

echo Extracting Flutter...
powershell -Command "Expand-Archive -Path 'flutter.zip' -DestinationPath 'C:\'"

echo Adding Flutter to PATH...
setx PATH "%PATH%;C:\flutter\bin"

echo Cleaning up...
del flutter.zip

echo Flutter installed! Please restart your command prompt and run: run-app.bat