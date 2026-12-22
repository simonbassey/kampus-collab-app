@echo off
setlocal

set "TARGET=%~1"
if "%TARGET%"=="" goto :usage

if /I not "%TARGET%"=="apk" if /I not "%TARGET%"=="appbundle" if /I not "%TARGET%"=="ios" if /I not "%TARGET%"=="ipa" goto :usage

if not exist ".google-signin.local.json" (
  echo Create .google-signin.local.json from its example and set the Google client IDs.
  exit /b 1
)

if /I "%TARGET%"=="ios" if not exist "ios\Flutter\GoogleSignIn.local.xcconfig" (
  echo Create ios\Flutter\GoogleSignIn.local.xcconfig from its example and set the iOS client IDs and reversed client ID.
  exit /b 1
)

if /I "%TARGET%"=="ipa" if not exist "ios\Flutter\GoogleSignIn.local.xcconfig" (
  echo Create ios\Flutter\GoogleSignIn.local.xcconfig from its example and set the iOS client IDs and reversed client ID.
  exit /b 1
)

flutter build %TARGET% --dart-define-from-file=.google-signin.local.json
exit /b %ERRORLEVEL%

:usage
echo Usage: tool\build_release.cmd ^<apk^|appbundle^|ios^|ipa^>
exit /b 2
