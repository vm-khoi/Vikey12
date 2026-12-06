# Manual release checklist

Vikey12 has no in-app updater, appcast, website deployment or automated publishing script. Releases are prepared and published manually by the maintainer.

## Before building

1. Confirm the changes are committed and the macOS CI build is green.
2. Test the candidate on macOS 12 and a current macOS release.
3. Set the version in `project.yml`: `MARKETING_VERSION` for the user-visible version and increment `CURRENT_PROJECT_VERSION` for the build.
4. Open the generated project in Xcode and select your own Apple Developer Team for both the app and login-helper targets. Do not use another developer's signing identity.

## Build and archive

```sh
xcodegen generate
xcodebuild -project Vikey12.xcodeproj -scheme Vikey12 -configuration Release \
  -destination 'generic/platform=macOS' -archivePath build/Vikey12.xcarchive archive
```

Export the archive from Xcode using a Developer ID distribution profile appropriate to your account. Verify the exported app contains:

- `Vikey12.app/Contents/Library/LoginItems/Vikey12LoginHelper.app`
- Helper executable `Contents/MacOS/Vikey12LoginHelper`
- App bundle identifier `com.vikey.monterey`
- Helper bundle identifier `com.vikey.monterey.loginhelper`

## Notarize and package

Use your own Apple Developer credentials and a locally configured `notarytool` keychain profile:

```sh
xcrun notarytool submit Vikey12.zip --keychain-profile YOUR_PROFILE --wait
xcrun stapler staple Vikey12.app
hdiutil create -volname Vikey12 -srcfolder Vikey12.app -ov -format UDZO Vikey12.dmg
```

Re-run Gatekeeper assessment on the stapled app and DMG before publishing. Keep signing credentials and notarization profiles out of the repository.

## Publish

After the release candidate passes manual testing, create a GitHub release in `vm-khoi/Vikey12` and attach the DMG. Do not publish an appcast or deploy a website; this macOS-only project has no automatic update feed.
