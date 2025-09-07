# ThriftHub

ThriftHub is a sustainable fashion marketplace app for Nepal, connecting buyers and sellers of pre-owned clothing and accessories.

## Firebase Setup

ThriftHub now uses Firebase for backend services. Follow these steps to set up Firebase:

### Step 1: Create a Firebase Project

1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" and follow the setup wizard
3. Name your project "ThriftHub" (or your preferred name)
4. Enable Google Analytics if desired
5. Click "Create project"

### Step 2: Register Your iOS App with Firebase

1. In the Firebase console, click the iOS icon to add an iOS app
2. Enter your app's bundle ID (e.g., "com.yourname.ThriftHub")
3. Enter a nickname for your app (optional)
4. Click "Register app"
5. Download the `GoogleService-Info.plist` file

### Step 3: Add the Firebase SDK to Your App

#### Using Swift Package Manager (SPM):

1. In Xcode, select your project in the Project Navigator
2. Go to File > Add Packages...
3. Enter the Firebase iOS SDK URL: https://github.com/firebase/firebase-ios-sdk
4. Select the Firebase packages you need:
   - FirebaseAuth
   - FirebaseFirestore
   - FirebaseStorage
   - FirebaseMessaging (optional, for push notifications)
5. Click "Add Package"

### Step 4: Configure Firebase in Your App

1. Add the `GoogleService-Info.plist` file to your Xcode project:
   - Drag the file into your project in Xcode
   - Make sure "Copy items if needed" is checked
   - Add to your main target

2. Uncomment Firebase initialization code:
   - Open `ThriftHubApp.swift` and uncomment the Firebase import line
   - Uncomment the `FirebaseApp.configure()` line in the AppDelegate

### Step 5: Enable Firebase Services

#### Authentication:
1. In the Firebase console, go to Authentication
2. Click "Get started"
3. Enable Email/Password authentication
4. (Optional) Enable other authentication methods

#### Firestore Database:
1. Go to Firestore Database
2. Click "Create database"
3. Start in test mode for development
4. Choose a location close to your users

#### Storage:
1. Go to Storage
2. Click "Get started"
3. Start in test mode for development
4. Choose a location close to your users

## Features

- User authentication and profiles
- Product listings with sustainability metrics
- Real-time messaging between buyers and sellers
- Secure payment processing
- Order tracking and management
- Wishlist functionality
- Advanced search and filtering
- Personalized recommendations

## Sustainability Focus

ThriftHub promotes sustainable fashion by:

- Calculating environmental impact savings for each secondhand purchase
- Highlighting the sustainability benefits of buying pre-owned items
- Offering repair and upcycling services
- Providing educational content about sustainable fashion

## Technology Stack

- Swift and SwiftUI for iOS development
- Firebase for backend services
- Firebase Authentication for user management
- Cloud Firestore for database
- Firebase Storage for images and media
- Firebase Cloud Functions for serverless operations

## Getting Started

1. Clone the repository
2. Follow the Firebase setup instructions above
3. Open the project in Xcode
4. Build and run the app

## License

[Your license information here] 