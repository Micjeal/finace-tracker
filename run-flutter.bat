@echo off
set FLUTTER_PATH=C:\flutter_windows_3.16.0-stable\flutter\bin
set PATH=%FLUTTER_PATH%;%PATH%

cd mobile_app
flutter pub get
flutter run