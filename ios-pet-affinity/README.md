# PetAffinity iOS Native App (SwiftUI)

This is a native iOS implementation of the PetAffinity application, built using SwiftUI.

## Features
- **Home**: Manage multiple pets with a story-style navigation.
- **Ledger**: Track expenses with category breakdown and budget summaries.
- **Pet Detail**: High-fidelity pet profiles with health info and weight trends.
- **Diary**: Timeline-based photo and text logs for pet moments.
- **Reminders**: Schedule management for vaccines, deworming, etc.
- **Stats**: Detailed analytics on spending and habits.

## How to run in Xcode
1. Create a new **App** project in Xcode.
2. Select **SwiftUI** for Interface and **Swift** for Language.
3. Replace the contents of the generated project with the files in this folder.
   - Map `PetAffinity/PetAffinityApp.swift` to your `App` file.
   - Import the `Models`, `Theme`, and `Views` folders.
4. Ensure your project target is set to **iOS 16.0** or later.
5. Build and Run!

## Modern iOS Architecture
- **SwiftUI**: Declarative UI with high-performance animations.
- **Combine**: Reactive state management via `@ObservedObject` and `@Published`.
- **AsyncImage**: Modern handling of remote pet avatars.
- **Custom Shapes**: Organic wavy designs for a premium feel.
