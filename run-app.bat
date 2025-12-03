@echo off
echo Checking Flutter installation...
flutter --version
if %errorlevel% neq 0 (
    echo Flutter not found. Please install Flutter from: https://flutter.dev/docs/get-started/install/windows
    echo Then add Flutter to your PATH
    pause
    exit /b 1
)

echo Running Flutter app...
cd mobile_app
flutter pub get
flutter run