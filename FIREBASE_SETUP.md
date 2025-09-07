# Firebase Setup for ThriftHub

This document outlines how to set up Firebase for the ThriftHub app.

## Step 1: Create a Firebase Project

1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" and follow the setup wizard
3. Name your project (e.g., "ThriftHub")
4. Enable Google Analytics if desired
5. Click "Create project"

## Step 2: Register Your iOS App with Firebase

1. In the Firebase console, click the iOS icon to add an iOS app
2. Enter your app's bundle ID (e.g., "com.yourname.ThriftHub")
3. Enter a nickname for your app (optional)
4. Click "Register app"
5. Download the `GoogleService-Info.plist` file

## Step 3: Add the Firebase SDK to Your App

### Using Swift Package Manager (SPM):

1. In Xcode, select your project in the Project Navigator
2. Go to File > Add Packages...
3. Enter the Firebase iOS SDK URL: https://github.com/firebase/firebase-ios-sdk
4. Select the Firebase packages you need:
   - FirebaseAuth
   - FirebaseFirestore
   - FirebaseStorage
   - FirebaseMessaging (optional, for push notifications)
5. Click "Add Package"

## Step 4: Configure Firebase in Your App

1. Add the `GoogleService-Info.plist` file to your Xcode project:
   - Drag the file into your project in Xcode
   - Make sure "Copy items if needed" is checked
   - Add to your main target

2. Initialize Firebase in your `ThriftHubApp.swift` file:

```swift
import SwiftUI
import Firebase

@main
struct ThriftHubApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}
```

## Step 5: Enable Firebase Services

### Authentication:
1. In the Firebase console, go to Authentication
2. Click "Get started"
3. Enable Email/Password authentication
4. (Optional) Enable other authentication methods

### Firestore Database:
1. Go to Firestore Database
2. Click "Create database"
3. Start in test mode for development
4. Choose a location close to your users

### Storage:
1. Go to Storage
2. Click "Get started"
3. Start in test mode for development
4. Choose a location close to your users

## Step 6: Update Security Rules

For Firestore and Storage, update the security rules to match your app's requirements. For development, you can use test mode, but for production, set up proper authentication rules.

## Step 7: Update Your Services

Update your services to use Firebase instead of the previous backend. The `FirebaseService.swift` file provides a starting point with placeholders for Firebase implementation.

## Need Help?

Refer to the [Firebase Documentation](https://firebase.google.com/docs) for detailed guides and API references. 