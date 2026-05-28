# App Store Release Checklist

## Project Settings

- App display name: `宠昵` for Simplified Chinese, `PetAffinity` for English
- Bundle ID: `com.tahiti.petaffinity`
- Team ID: `56HDZ4J3G9`
- Version: `2.0`
- Build: `3`
- Minimum iOS: `16.0`

Before uploading, confirm the Bundle ID matches the App Identifier and App Store Connect app record. If you prefer a company or personal domain, replace `com.tahiti.petaffinity` in `Package.swift`.

## Required Assets

- App icon is configured through `Sources/Resources/Assets.xcassets/AppIcon.appiconset`.
- App Store Connect still needs a 1024 x 1024 marketing icon, screenshots, description, keywords, support URL, and privacy policy URL. Use `宠昵` as the Simplified Chinese app name and `PetAffinity` as the English app name/localization.
- Before ICP filing is complete, do not use `tahiti-studio.cn` in App Store Connect. Use a reachable temporary static hosting URL instead, for example:
  - Privacy Policy URL: `https://ketsu-shan.github.io/PetaffinityApp/privacy/`
  - Support URL: `https://ketsu-shan.github.io/PetaffinityApp/support/`
  - Marketing URL: `https://ketsu-shan.github.io/PetaffinityApp/`
- Metadata draft: `APP_STORE_METADATA.md`.
- Privacy policy draft: `PRIVACY_POLICY.md`.
- Static privacy policy page: `docs/privacy-policy.html`.
- Static support page: `docs/support.html`.

## Privacy

- Location permission: records an approximate diary location when the user taps location.
- Photo picker: lets users select pet and diary photos.
- Photo library add permission: saves the pet information card to Photos.
- Privacy manifest: `Sources/Resources/PrivacyInfo.xcprivacy`.

Review the App Store Connect App Privacy questionnaire before submission. The current app is designed for local storage and does not include tracking or third-party analytics.

## Upload Steps

1. Open `PetAffinity.swiftpm` in Xcode.
2. Select your Apple Developer team in Signing & Capabilities.
3. Build on a real device or generic iOS device.
4. Choose `Product > Archive`.
5. In Organizer, choose `Distribute App > App Store Connect`.
6. Upload the build, then select it in App Store Connect and submit for review.
