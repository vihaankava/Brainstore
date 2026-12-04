# BrainStore iOS — Prerequisites Setup Guide

Complete every step in this guide before writing any code. At the end you will have all accounts, credentials, and tools needed to build BrainStore.

---

## 1. Google Account

Firebase and Gemini both run on Google infrastructure. You need a Google account for both.

If you already have a Gmail account, you are good to go. If not, create one at [accounts.google.com/signup](https://accounts.google.com/signup).

---

## 2. Firebase Project

### Step 1 — Open Firebase Console
Go to [console.firebase.google.com](https://console.firebase.google.com) and sign in with your Google account.

### Step 2 — Create a project
- Click **"Create a project"**
- Name it **BrainStore**
- Google Analytics: leave it on or turn it off — it does not affect BrainStore's features
- Click **Create project** and wait about 30 seconds

### Step 3 — Add an iOS app to the project
Once the project is created:
- Click the **iOS icon** (Apple logo) on the project overview page
- **Bundle ID:** enter `com.brainstore.app` — this must match exactly what you set in Xcode later
- App nickname: `BrainStore`
- App Store ID: leave blank
- Click **Register app**

### Step 4 — Download GoogleService-Info.plist
- Firebase will prompt you to download `GoogleService-Info.plist`
- Download it and keep it somewhere safe — you will drag it into your Xcode project later
- Click through the remaining setup steps — you do not need to run any SDK commands yet

### Step 5 — Enable Firestore
- In the left sidebar, click **Build → Firestore Database**
- Click **Create database**
- Choose **Start in test mode** (open read/write for now; security rules are added later)
- Pick a location close to you, for example `us-central1`
- Click **Enable**

### Step 6 — Enable Firebase Storage
- In the left sidebar, click **Build → Storage**
- Click **Get started**
- Choose **Start in test mode**
- Click **Done**

### Step 7 — Enable Firebase Authentication
- In the left sidebar, click **Build → Authentication**
- Click **Get started**
- Under Sign-in providers, click **Email/Password**
- Toggle **Enable** on
- Click **Save**

---

## 3. Gemini API Key

### Step 1 — Open Google AI Studio
Go to [aistudio.google.com](https://aistudio.google.com) and sign in with the same Google account.

### Step 2 — Create an API key
- Click **"Get API key"** in the left sidebar
- Click **"Create API key"**
- Select your **BrainStore** Firebase project from the dropdown — this links the key to your project
- Copy the key and save it somewhere safe — you will need it when wiring up the Gemini SDK in Xcode

---

## 4. Xcode

Xcode is Apple's development environment for building iOS apps. It is free and only runs on macOS.

- Open the **App Store** on your Mac
- Search for **Xcode**
- Click **Get** to download and install — it is large (~10 GB) and takes 20–30 minutes
- Once installed, open Xcode once so it can finish installing additional components

---

## 5. Checklist

Work through this list top to bottom. Come back to the design phase once every item is checked off.

### Google Account
- [ ] Google account exists and you can sign in

### Firebase
- [ ] Firebase project created and named **BrainStore**
- [ ] iOS app registered with bundle ID `com.brainstore.app`
- [ ] `GoogleService-Info.plist` downloaded and saved
- [ ] Firestore Database enabled (test mode)
- [ ] Firebase Storage enabled (test mode)
- [ ] Firebase Authentication enabled with Email/Password provider

### Gemini
- [ ] Gemini API key created in Google AI Studio
- [ ] API key linked to the BrainStore Firebase project
- [ ] API key copied and saved securely

### Development Tools
- [ ] Xcode installed (version 15 or later)
- [ ] Xcode opened at least once to complete component installation

---

## 6. Notes

- **Keep credentials private.** Do not paste your `GoogleService-Info.plist` or Gemini API key into public chat, commit them to a public repository, or share them in screenshots.
- **Test mode is temporary.** Firestore and Storage are opened in test mode for development. Before any real use, security rules must be tightened so only authenticated staff and owners can write data, and customers can only read the product catalog.
- **Bundle ID matters.** The bundle ID `com.brainstore.app` must be identical in Firebase and in your Xcode project settings. A mismatch means Firebase will not recognize the app and nothing will connect.
- **Same Google account throughout.** Use the same Google account for Firebase and Google AI Studio so the API key and project are linked correctly.

---

## Document Version
- **Version:** 1.0
- **Date:** December 2, 2026
- **Author:** Kiro AI
- **Status:** Reference
