# BrainStore iOS — Session Handoff Document

Use this document to resume work on a new machine with Kiro. Paste the contents of the **"Prompt to resume"** section at the bottom into a new Kiro chat.

---

## Project Summary

**BrainStore** is a native iOS app that serves as the "business brain" for independent hardware stores. It has three interfaces on one shared Firebase backend:

| Interface | Users | Purpose |
|-----------|-------|---------|
| Customer | Shoppers | AI chat (Gemini) describes a repair → grounded parts list with aisle/bin locations + shopping route planner |
| Staff | Floor employees | QR scanning to report stock, item locator, voice assistant, store map |
| Owner | Store owner | Real-time low-stock dashboard, AI order assistant with weather, supplier email drafts |

---

## Repository

**GitHub:** https://github.com/vihaankava/Brainstore.git
**Branch:** main
**All code is committed and up to date.**

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Language & UI | Swift + SwiftUI |
| Architecture | MVVM + async/await |
| Database | Firebase Firestore (real-time) |
| Auth | Firebase Auth |
| Storage | Firebase Storage |
| AI | Gemini API — model: `gemini-3.5-flash-lite` |
| QR Generation | CoreImage (CIQRCodeGenerator) |
| QR Scanning | AVFoundation (AVCaptureMetadataOutput) |
| Voice Input | SFSpeechRecognizer (Speech framework) |
| Voice Output | AVSpeechSynthesizer |
| Weather | Open-Meteo API (free, no key) |

---

## Credentials and Keys

### Firebase
- **Project ID:** brainstore-eccba
- **Bundle ID:** com.brainstore.app
- **GoogleService-Info.plist:** Already in `BrainStore/GoogleService-Info.plist` (committed to repo)

### Gemini API
- **Key:** `[SEE CREDENTIALS BELOW — do not store in git]`
- **Model:** `gemini-3.5-flash-lite`
- **Location in code:** `BrainStore/Info.plist` — key `GEMINI_API_KEY` (this file is gitignored, must be recreated on new machine — see setup below)

### App Login Credentials (Firebase Auth)
| Role | Email | Password |
|------|-------|----------|
| Staff | staff@brainstore.app | BrainStore2024! |
| Owner | owner@brainstore.app | BrainStore2024! |

### Seed Data
30 hardware products already seeded in Firestore. The seed loader only runs if the products collection is empty, so it will not duplicate.

---

## Project Structure

```
BrainStore/
├── App/
│   ├── BrainStoreApp.swift           # Entry point, Firebase init
│   └── ContentView.swift             # 3-tab navigation (Customer/Staff/Owner)
├── Core/
│   ├── Models/                       # Product, StockReport, Alert, Order, Conversation, WeatherForecast, StoreMap
│   ├── Services/
│   │   ├── FirestoreService.swift    # All Firestore reads/writes + real-time listener
│   │   ├── AuthService.swift         # Firebase Auth
│   │   ├── GeminiService.swift       # All AI prompts (grounded in inventory)
│   │   ├── QRService.swift           # CoreImage QR generation
│   │   ├── VoiceService.swift        # SFSpeechRecognizer + AVSpeechSynthesizer
│   │   └── WeatherService.swift      # Open-Meteo 7-day forecast
│   └── Utilities/
│       ├── Constants.swift           # API keys, Firestore collection names, store config
│       └── SeedLoader.swift          # Seeds 30 products into Firestore on first launch
├── Features/
│   ├── Customer/
│   │   ├── ProjectGuideView.swift    # AI chat interface
│   │   ├── ProjectGuideViewModel.swift
│   │   └── Components/
│   │       ├── ChatBubble.swift
│   │       └── ShoppingRouteView.swift  # Route planner with store map
│   ├── Staff/
│   │   ├── ScannerView.swift         # QR scanning + stock reporting
│   │   ├── ScannerViewModel.swift
│   │   ├── ItemLocatorView.swift     # Text search for products
│   │   ├── ItemLocatorViewModel.swift
│   │   ├── StoreMapStaffView.swift   # Interactive store map for staff
│   │   ├── VoiceAssistantView.swift  # Voice-first query interface
│   │   ├── VoiceAssistantViewModel.swift
│   │   ├── StaffTabView.swift        # 4 tabs: Scanner, Locator, Map, Voice
│   │   └── Components/
│   │       └── CameraPreview.swift   # UIViewRepresentable for AVFoundation
│   └── Owner/
│       ├── DashboardView.swift       # Real-time alerts + weather widget
│       ├── DashboardViewModel.swift
│       ├── OrderAssistantView.swift  # AI chat for order recommendations
│       ├── OrderAssistantViewModel.swift
│       ├── QRGeneratorView.swift     # Generate + share QR codes per product
│       ├── OwnerTabView.swift        # 3 tabs: Dashboard, Orders, QR Codes
│       └── Components/
│           ├── AlertRow.swift
│           ├── WeatherWidget.swift
│           └── EmailDraftView.swift
├── Shared/
│   ├── Components/
│   │   ├── LoginView.swift
│   │   ├── ProductCard.swift
│   │   ├── LoadingView.swift
│   │   └── StoreMapView.swift        # Reusable 12-aisle grid map
│   └── Theme/
│       ├── Colors.swift
│       └── Spacing.swift
└── Resources/
    ├── SeedData.json                 # 30 hardware products
    └── GoogleService-Info.plist      # Firebase config (committed)
```

---

## Store Layout (matches seed data)

| Aisle | Category | Products |
|-------|----------|---------|
| 1 | Seasonal | Ice melt, snow shovel, weatherstripping |
| 2 | Tools | Wrench, utility knife, tape measure, drill bits |
| 3 | Plumbing | PVC cement, shut-off valve, drain snake |
| 4 | Hardware | (empty — placeholder aisle) |
| 5 | Electrical | GFCI outlet, switches, wire nuts, tape, breaker, extension cord |
| 6 | Safety | (placeholder) |
| 7 | Plumbing | Faucet cartridge, O-rings, plumber's grease, teflon tape, flapper valve |
| 8 | Storage | (placeholder) |
| 9 | Fasteners | Wood screws, drywall anchors, hex bolts, washers, nails, toggle bolts |
| 10 | Adhesives | (placeholder) |
| 11 | Paint | Wall paint, primer, painter's tape |
| 12 | Misc | (placeholder) |

---

## What Works (as of this session)

- ✅ App launches in iOS Simulator (iPhone 17)
- ✅ Customer interface: AI chat with Gemini, grounded in real store inventory, suggestion chips
- ✅ Customer interface: Shopping route planner — after AI responds, "Plan Your Route" banner appears, opens store map with numbered stops
- ✅ Staff interface: QR scanning with AVFoundation (all 5 stock statuses)
- ✅ Staff interface: Item locator (text search with debounce)
- ✅ Staff interface: Store map — interactive 12-aisle grid, tap aisle to see products + stock levels
- ✅ Staff interface: Voice assistant (fixed — proper audio session management)
- ✅ Owner interface: Real-time low-stock dashboard (Firestore listener, <5 sec updates)
- ✅ Owner interface: AI order assistant with weather integration + supplier email draft
- ✅ Owner interface: QR code generator (CoreImage, shareable)
- ✅ Firebase seeded with 30 products on first launch
- ✅ Firebase Auth: staff and owner accounts created

---

## Known Issues / What Still Needs Work

- Voice assistant fixed in last commit but **not yet tested on physical device** (simulator has no mic — needs iPhone to test)
- `Info.plist` is gitignored (contains Gemini API key) — must be recreated on new machine (see setup below)
- Owner dashboard weather widget shows but weather-influenced order recommendations need end-to-end testing
- Firestore security rules are still in test mode (open read/write) — need tightening before any real use
- No dark mode polish
- Iteration 3 features not yet built: Overstock analysis (F11), Demand intelligence (F12), Business health summary (F13)

---

## Setup on New Machine

### 1. Clone the repo
```bash
git clone https://github.com/vihaankava/Brainstore.git
cd Brainstore
```

### 2. Install xcodegen
```bash
brew install xcodegen
```

### 3. Regenerate the Xcode project
```bash
xcodegen generate
```

### 4. Recreate Info.plist (gitignored — must be done manually)
Create `BrainStore/Info.plist` with this content — replace the Gemini key value:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleDisplayName</key>
    <string>BrainStore</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>com.brainstore.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>BrainStore</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>NSCameraUsageDescription</key>
    <string>BrainStore uses your camera to scan product QR codes</string>
    <key>NSMicrophoneUsageDescription</key>
    <string>BrainStore uses your microphone for the voice assistant</string>
    <key>NSSpeechRecognitionUsageDescription</key>
    <string>BrainStore uses speech recognition for hands-free staff queries</string>
    <key>GEMINI_API_KEY</key>
    <string>YOUR_GEMINI_API_KEY_HERE</string>
    <key>UIApplicationSceneManifest</key>
    <dict>
        <key>UIApplicationSupportsMultipleScenes</key>
        <false/>
    </dict>
    <key>UIRequiredDeviceCapabilities</key>
    <array>
        <string>armv7</string>
    </array>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
    </array>
</dict>
</plist>
```

### 5. Open in Xcode
```bash
open BrainStore.xcodeproj
```

### 6. Resolve packages
In Xcode: **File → Packages → Resolve Package Versions**
Wait for Firebase and Gemini SDKs to download (~2 minutes).

### 7. Build and run
Select **iPhone 17** simulator → **Command + R**

---

## Remaining Features to Build (from task list)

### Iteration 3 (next up)
- **F11:** Overstock and dead stock analysis with AI clearance suggestions
- **F12:** Customer demand intelligence (aggregate conversation trends)
- **F13:** Business health summary by store section

### Stretch
- **F15:** Visual part identification (Gemini multimodal — photograph a part, get a match)
- **F16:** Staff knowledge base

---

## Prompt to Resume in New Kiro Session

Copy everything between the lines below and paste it as your first message in a new Kiro chat on the new machine.

---

I am continuing development of BrainStore, a native iOS app for independent hardware stores, from a previous Kiro session. Here is the full context:

**GitHub repo:** https://github.com/vihaankava/Brainstore.git (branch: main)

**What BrainStore is:** A native iOS app (Swift + SwiftUI) with three interfaces — Customer (AI project guide + shopping route planner), Staff (QR scanner, item locator, store map, voice assistant), and Owner (real-time low-stock dashboard, AI order assistant with weather, QR generator). Backend is Firebase Firestore + Auth. AI is Gemini API (model: gemini-3.5-flash-lite).

**What is already built and working:**
- Full Xcode project generated with xcodegen
- All three interfaces with working navigation
- Customer: Gemini-powered AI chat grounded in store inventory (30 seed products), shopping route planner with store map
- Staff: QR scanning (AVFoundation), item locator, interactive store map (12-aisle grid), voice assistant (SFSpeechRecognizer + AVSpeechSynthesizer — just fixed, needs device testing)
- Owner: Real-time low-stock alerts (Firestore listener), AI order assistant with Open-Meteo weather, supplier email drafts, QR code generator
- Firebase seeded with 30 products across 6 categories (plumbing, electrical, fasteners, tools, paint, seasonal)
- Firebase Auth accounts: staff@brainstore.app / BrainStore2024! and owner@brainstore.app / BrainStore2024!

**Setup needed on this machine:**
1. `git clone https://github.com/vihaankava/Brainstore.git`
2. `brew install xcodegen && xcodegen generate`
3. Recreate `BrainStore/Info.plist` (gitignored) — full content is in `.kiro/specs/brainstore-ios/handoff.md` in the repo
4. Open `BrainStore.xcodeproj` in Xcode, resolve packages, build

**What to work on next:**
The spec and task list are in `.kiro/specs/brainstore-ios/`. The next features are Iteration 3: F11 (overstock/dead stock analysis), F12 (customer demand intelligence), F13 (business health summary). After that, F15 (visual part identification using Gemini multimodal).

Please start by cloning the repo and getting the build running on this machine, then we can continue building.

---
