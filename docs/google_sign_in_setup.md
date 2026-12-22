# Google Sign-In setup

The ignored local files already exist with empty values. Fill them once from
the Google Cloud OAuth client registrations. If they are absent in another
checkout, create them from the checked-in examples:

```powershell
Copy-Item .google-signin.local.json.example .google-signin.local.json
Copy-Item ios/Flutter/GoogleSignIn.local.xcconfig.example ios/Flutter/GoogleSignIn.local.xcconfig
```

Set the real values in those ignored local files:

- `GOOGLE_SERVER_CLIENT_ID` in `.google-signin.local.json` is the Google web/server OAuth client ID. It is used to request an ID token for Core-Service and must appear in `SocialAuth:Google:ClientIds` on the backend.
- `GOOGLE_IOS_CLIENT_ID` in `.google-signin.local.json` is the iOS OAuth client ID.
- `GOOGLE_IOS_CLIENT_ID` and `GOOGLE_SERVER_CLIENT_ID` in `GoogleSignIn.local.xcconfig` configure native iOS builds. Keep them in sync with the JSON values.
- `GOOGLE_REVERSED_CLIENT_ID` in `GoogleSignIn.local.xcconfig` is the iOS OAuth client's `REVERSED_CLIENT_ID`, used for the native callback URL scheme.

Until those values are set, Google sign-in displays a setup error instead of
opening the provider flow. Email/password and OTP authentication are unaffected.

The local VS Code profiles load the JSON file automatically. For release builds,
use the wrapper so the same Dart defines are supplied without typing flags:

```powershell
.\tool\build_release.cmd appbundle
.\tool\build_release.cmd ipa
```

The iOS Debug and Release xcconfigs include `GoogleSignIn.local.xcconfig`, so
Xcode resolves the Google client IDs and callback URL scheme for both native
configurations. VS Code and the release wrapper load Dart defines from the JSON
file for Flutter builds.

Android requires Google OAuth registration for application ID
`com.saviour.qolledge` and each debug/release signing certificate SHA-1. The
adapter passes the web/server OAuth ID to Google Sign-In; a `google-services.json`
file is not required.

Android application ID and the iOS, macOS and Linux application identifiers are
`com.saviour.qolledge`, matching ADR 005. Configure Google OAuth registrations
for this Android ID and the platform bundle IDs, plus each Android signing
certificate fingerprint, before running Google sign-in.

## Production CI

Store the three client IDs as environment-scoped CI variables. They are public
OAuth application identifiers, not client secrets. Before building, have the
pipeline materialize `.google-signin.local.json` and
`ios/Flutter/GoogleSignIn.local.xcconfig` from those variables, then invoke the
release wrapper. For example, a PowerShell CI step can create them as follows:

```powershell
@{
  GOOGLE_SERVER_CLIENT_ID = $env:GOOGLE_SERVER_CLIENT_ID
  GOOGLE_IOS_CLIENT_ID = $env:GOOGLE_IOS_CLIENT_ID
} | ConvertTo-Json | Set-Content .google-signin.local.json

@"
GOOGLE_IOS_CLIENT_ID = $env:GOOGLE_IOS_CLIENT_ID
GOOGLE_SERVER_CLIENT_ID = $env:GOOGLE_SERVER_CLIENT_ID
GOOGLE_REVERSED_CLIENT_ID = $env:GOOGLE_REVERSED_CLIENT_ID
"@ | Set-Content ios/Flutter/GoogleSignIn.local.xcconfig

.\tool\build_release.cmd appbundle
```

For an iOS archive, use `tool\build_release.cmd ipa`. Keep generated config
files out of artifacts and source control. Never add Google OAuth client
secrets, API credentials, or backend credentials to Flutter configuration.

The server client ID must also be included in Core-Service's
`SocialAuth:Google:ClientIds` allow-list. Android OAuth registration must match
the app ID and signing fingerprints used by each build variant. Apple Sign-In
remains inactive.
