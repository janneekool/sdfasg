# Safari Session Backup — diagnostic starter

Target: iPad 8 / iOS 14.8, installed with TrollStore. Build host: Windows 10 using GitHub Actions (macOS runner).

## What this starter does

- Builds a minimal SwiftUI iOS app targeting iOS 14.0+.
- Checks whether `/var/mobile/Library/Cookies/Cookies.binarycookies` exists and can actually be read.
- Exports the original file through the iOS share sheet.

## What it does NOT do yet

- It does not import or overwrite Safari cookies.
- It does not convert BinaryCookies to JSON.
- It does not prove that the candidate path is correct for every iOS 14.8 device.
- It does not include private entitlements. A plain unsigned IPA is only a build artifact; installation/access behavior depends on how TrollStore signs and installs it and on the app's entitlements.

This is deliberately read-only. Do not add restore functionality until the export path is confirmed and a verified backup exists.

## Build from Windows 10

1. Extract this ZIP.
2. Create a **private** GitHub repository, for example `SafariSessionBackup`.
3. Upload the contents of this folder to the repository root (including `.github`).
4. Open **Actions** in GitHub and enable workflows if prompted.
5. Run **Build IPA** → **Run workflow**.
6. When the run completes, open it and download the artifact `SafariSessionBackup-unsigned-IPA`.
7. Extract the artifact ZIP to obtain `SafariSessionBackup-unsigned.ipa`.

The workflow uses XcodeGen on a GitHub-hosted macOS runner to generate the `.xcodeproj`, then builds and packages the app. No Xcode installation on Windows is needed.

## Install / test

1. Transfer the IPA to the iPad.
2. Open it from the Files app or send it to TrollStore using your normal installation method.
3. Launch the app and tap **Проверить путь**.
4. If it reports the file is readable, tap **Экспортировать BinaryCookies** and save the file to a controlled location.
5. Keep the export private. A cookie backup can function as an authentication credential.

If TrollStore rejects the IPA, or the app launches but reports the file is missing/inaccessible, record the exact message. Do not try random entitlement combinations or overwrite system files.

## Next development step

After the first test, use the result to decide whether to:
- adjust the candidate path,
- configure and validate the required TrollStore entitlements for read-only access,
- integrate the CookiesTool parser for JSON export,
- add a separately tested restore flow with automatic pre-restore backup.

## Project references

- CookiesTool: https://github.com/Lessica/CookiesTool
- XcodeGen: https://github.com/yonaskolb/XcodeGen
