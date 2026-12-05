# BrainStore iOS — Task List

Each task is self-contained and maps to a specific file or action. Work through them in order within each day. Check off each task as you complete it.

**References:**
- Requirements: `requirements.md`
- Design: `design.md`
- Prerequisites: `prerequisites.md`

---

## Iteration 1 — Core End-to-End Demo (Days 1–4)

**Goal:** All 3 interfaces working, grounded AI, QR scanning, real-time owner alerts

---

### Day 1 — Foundation (F1)

#### 1.1 Create Xcode Project
- [ ] Open Xcode → "Create a new Xcode project"
- [ ] Select **App** under iOS
- [ ] Product Name: `BrainStore`
- [ ] Bundle Identifier: `com.brainstore.app`
- [ ] Interface: **SwiftUI**
- [ ] Language: **Swift**
- [ ] Uncheck "Include Tests" for now
- [ ] Save project inside `/Users/prafulkava/Documents/projects/Brainstore/`

#### 1.2 Add Firebase SDK
- [ ] In Xcode: File → Add Package Dependencies
- [ ] Enter URL: `https://github.com/firebase/firebase-ios-sdk`
- [ ] Select version: **Up to Next Major** from latest
- [ ] Add these products:
  - `FirebaseFirestore`
  - `FirebaseFirestoreSwift`
  - `FirebaseStorage`
  - `FirebaseAuth`
- [ ] Click **Add Package**

#### 1.3 Add Gemini SDK
- [ ] In Xcode: File → Add Package Dependencies
- [ ] Enter URL: `https://github.com/google/generative-ai-swift`
- [ ] Select version: **Up to Next Major** from latest
- [ ] Add product: `GoogleGenerativeAI`
- [ ] Click **Add Package**

#### 1.4 Add Kingfisher (image loading)
- [ ] In Xcode: File → Add Package Dependencies
- [ ] Enter URL: `https://github.com/onevcat/Kingfisher`
- [ ] Add product: `Kingfisher`
- [ ] Click **Add Package**

#### 1.5 Add GoogleService-Info.plist
- [ ] Drag `GoogleService-Info.plist` (downloaded from Firebase Console) into the Xcode project navigator
- [ ] In the dialog: check **"Copy items if needed"**
- [ ] Ensure target **BrainStore** is checked
- [ ] Click **Finish**

#### 1.6 Configure Info.plist Permissions
- [ ] Open `Info.plist`
- [ ] Add key: `NSCameraUsageDescription` → Value: `BrainStore uses your camera to scan product QR codes`
- [ ] Add key: `NSMicrophoneUsageDescription` → Value: `BrainStore uses your microphone for the voice assistant`
- [ ] Add key: `NSSpeechRecognitionUsageDescription` → Value: `BrainStore uses speech recognition for hands-free staff queries`

#### 1.7 Initialize Firebase in App Entry Point
- [ ] Open `BrainStoreApp.swift`
- [ ] Import `Firebase`
- [ ] In the `init()` method call `FirebaseApp.configure()`
- [ ] Build the project (Command-B) — confirm zero errors

#### 1.8 Create Project Folder Structure
Create the following empty groups in Xcode navigator (right-click → New Group):
- [ ] `Core/Models`
- [ ] `Core/Services`
- [ ] `Core/Utilities`
- [ ] `Features/Customer`
- [ ] `Features/Customer/Components`
- [ ] `Features/Staff`
- [ ] `Features/Staff/Components`
- [ ] `Features/Owner`
- [ ] `Features/Owner/Components`
- [ ] `Shared/Components`
- [ ] `Shared/Theme`
- [ ] `Shared/Extensions`
- [ ] `Resources`

#### 1.9 Create Constants File
- [ ] Create `Core/Utilities/Constants.swift`
- [ ] Define:
  ```swift
  enum Constants {
      enum Firestore {
          static let products = "products"
          static let stockReports = "stock_reports"
          static let alerts = "alerts"
          static let orders = "orders"
          static let conversations = "conversations"
          static let suppliers = "suppliers"
          static let storeConfig = "store_config"
      }
      enum Gemini {
          static let apiKey = "YOUR_GEMINI_API_KEY"  // Replace with actual key
          static let modelName = "gemini-1.5-flash"
      }
      enum Store {
          static let name = "BrainStore Demo Store"
          static let supplierEmail = "orders@supplier.com"
          static let location = "Chicago, IL"
      }
  }
  ```

#### 1.10 Create Swift Data Models
- [ ] Create `Core/Models/Product.swift` — copy model from design.md section 3.2
- [ ] Create `Core/Models/StockReport.swift` — copy model from design.md section 3.2
- [ ] Create `Core/Models/Alert.swift` — copy model from design.md section 3.2
- [ ] Create `Core/Models/Order.swift` — copy model from design.md section 3.2
- [ ] Create `Core/Models/Conversation.swift` — copy model from design.md section 3.2
- [ ] Build project (Command-B) — confirm zero errors

#### 1.11 Create FirestoreService
- [ ] Create `Core/Services/FirestoreService.swift`
- [ ] Implement as an `ObservableObject` class
- [ ] Add Firestore instance: `private let db = Firestore.firestore()`
- [ ] Implement `fetchProducts() async throws -> [Product]`
- [ ] Implement `fetchProduct(id: String) async throws -> Product`
- [ ] Implement `createStockReport(_ report: StockReport) async throws`
- [ ] Implement `fetchAlerts(state: AlertState) async throws -> [Alert]`
- [ ] Implement `updateAlertState(alertId: String, newState: AlertState) async throws`
- [ ] Implement `createOrder(_ order: Order) async throws`
- [ ] Implement `logConversation(_ conversation: Conversation) async throws`
- [ ] Implement `observeAlerts() -> AsyncStream<[Alert]>` (real-time listener)

#### 1.12 Create Seed Data File
- [ ] Create `Resources/SeedData.json` with 30 hardware products
- [ ] Include categories: plumbing (8), electrical (6), fasteners (6), tools (4), paint (3), seasonal (3)
- [ ] Each product must have: name, category, price, aisle, bin, stockCount, reorderThreshold, supplierId
- [ ] Example entries:
  ```json
  [
    {
      "name": "Faucet Cartridge - Single Handle",
      "category": "plumbing",
      "price": 12.99,
      "aisle": "7",
      "bin": "B",
      "stockCount": 3,
      "reorderThreshold": 5,
      "supplierId": "default_supplier"
    },
    {
      "name": "O-Ring Assortment (50-pack)",
      "category": "plumbing",
      "price": 8.49,
      "aisle": "7",
      "bin": "D",
      "stockCount": 15,
      "reorderThreshold": 10,
      "supplierId": "default_supplier"
    }
  ]
  ```

#### 1.13 Seed Firestore with Product Data
- [ ] Create `Core/Utilities/SeedLoader.swift`
- [ ] Implement `func seedProductsIfNeeded() async` — reads `SeedData.json`, checks if products collection is empty, writes all products to Firestore
- [ ] Call `seedProductsIfNeeded()` from `BrainStoreApp.swift` on first launch
- [ ] Run app in Simulator, verify products appear in Firebase Console → Firestore → products collection

#### 1.14 Create Theme Files
- [ ] Create `Shared/Theme/Colors.swift` — define brand colors (primary: dark hardware-store blue, accent: orange)
- [ ] Create `Shared/Theme/Typography.swift` — define text styles (title, headline, body, caption)
- [ ] Create `Shared/Theme/Spacing.swift` — define spacing constants (small: 8, medium: 16, large: 24)

#### 1.15 Build Three-Tab Navigation
- [ ] Open `ContentView.swift`
- [ ] Replace default content with a `TabView`
- [ ] Tab 1: Customer (person.fill icon, label "Customer")
- [ ] Tab 2: Staff (barcode.viewfinder icon, label "Staff")
- [ ] Tab 3: Owner (chart.bar.fill icon, label "Owner")
- [ ] Each tab shows a placeholder `Text("Coming Soon")` view
- [ ] Run in Simulator — confirm 3 tabs appear and switch correctly

**Day 1 complete when:** App launches, shows 3 tabs, Firebase is initialized, 30 products visible in Firestore Console.

---

### Day 2 — Staff Interface: QR and Scanner (F2, F3, F6)

#### 2.1 Create QRService
- [ ] Create `Core/Services/QRService.swift`
- [ ] Implement `generateQRCode(for productId: String, size: CGSize) -> UIImage?` using `CIQRCodeGenerator` — copy code from design.md section 9.1
- [ ] Implement `generateQRSheet(for products: [Product], codesPerRow: Int = 3) -> UIImage?` — arranges individual QR codes into a grid image for batch printing

#### 2.2 Create QRGeneratorView
- [ ] Create `Features/Owner/QRGeneratorView.swift`
- [ ] Show a list of all products (fetch from Firestore via FirestoreService)
- [ ] Tapping a product shows its QR code (generated by QRService)
- [ ] Display product name, aisle, bin below the QR code
- [ ] "Share / Print" button uses SwiftUI `ShareLink` to share the QR image
- [ ] "Print All" button calls `generateQRSheet` and shares the full grid

#### 2.3 Create CameraPreview Component
- [ ] Create `Features/Staff/Components/CameraPreview.swift`
- [ ] Implement as `UIViewRepresentable` wrapping `AVCaptureSession`
- [ ] Restrict metadata types to `.qr` only
- [ ] On scan: set `@Binding var scannedCode: String?` with the decoded string
- [ ] On scan: play haptic feedback (`UIImpactFeedbackGenerator`)
- [ ] Copy implementation from design.md section 9.2

#### 2.4 Create ScannerViewModel
- [ ] Create `Features/Staff/ScannerViewModel.swift`
- [ ] `@Published var scannedProduct: Product?`
- [ ] `@Published var scanState: ScanState` (idle, scanning, found, error)
- [ ] `@Published var submitState: SubmitState` (idle, submitting, success, error)
- [ ] `func handleScannedCode(_ code: String) async` — looks up product by ID in Firestore
- [ ] `func submitStockReport(status: StockStatus, count: Int?, notes: String?) async` — creates StockReport and writes to Firestore, then creates or updates Alert

#### 2.5 Create ScannerView
- [ ] Create `Features/Staff/ScannerView.swift`
- [ ] State 1 (scanning): Full-screen `CameraPreview` with targeting reticle overlay and "Point camera at QR code" label
- [ ] State 2 (product found): Show product card (name, price, aisle, bin, current stock)
- [ ] State 3 (status selector):
  - Segmented control or list of radio buttons for: Low Stock, Overstock, Not Moving, Damaged, Misplaced
  - Show count field (required) when Low Stock is selected
  - Show notes field (optional) for all statuses
  - "Submit Report" button calls `ScannerViewModel.submitStockReport`
- [ ] State 4 (success): Green checkmark with "Report submitted" message, "Scan Another" button resets to State 1
- [ ] State 5 (error): Red error message with retry option

#### 2.6 Auto-Create Alert on Low Stock Report
- [ ] In `ScannerViewModel.submitStockReport`: after writing the stock report, check if `status == .low`
- [ ] If low stock, check if an open alert already exists for this product
- [ ] If no existing open alert: create a new `Alert` document in Firestore with type `.lowStock`, priority based on how far below threshold (high if 0–1, medium if 2–3, low otherwise)
- [ ] If alert already exists: update its `stockCount` and `updatedAt`

#### 2.7 Create ItemLocatorViewModel
- [ ] Create `Features/Staff/ItemLocatorViewModel.swift`
- [ ] `@Published var searchQuery: String = ""`
- [ ] `@Published var results: [Product] = []`
- [ ] `func search() async` — fetches all products and filters by name containing `searchQuery` (case-insensitive)
- [ ] Debounce search: trigger `search()` 300ms after last keystroke using `async` + `Task.sleep`

#### 2.8 Create ItemLocatorView
- [ ] Create `Features/Staff/ItemLocatorView.swift`
- [ ] Search bar at top (SwiftUI `TextField` or `searchable` modifier)
- [ ] Results list showing: product name, aisle, bin, price, stock count
- [ ] Stock count shown in color: green (above threshold), orange (near threshold), red (below threshold)
- [ ] Empty state: "No products found" when no results
- [ ] Loading state: `ProgressView` while fetching

#### 2.9 Create Staff Tab Navigation
- [ ] Create `Features/Staff/StaffTabView.swift`
- [ ] Bottom tab bar with:
  - Tab 1: Scanner (barcode.viewfinder icon) → `ScannerView`
  - Tab 2: Item Locator (magnifyingglass icon) → `ItemLocatorView`
- [ ] Replace placeholder in `ContentView.swift` Staff tab with `StaffTabView`

#### 2.10 Add Staff Authentication Gate
- [ ] Create `Core/Services/AuthService.swift`
- [ ] `@Published var currentUser: FirebaseAuth.User?`
- [ ] `@Published var isAuthenticated: Bool`
- [ ] `func signIn(email: String, password: String) async throws`
- [ ] `func signOut() throws`
- [ ] Create `Shared/Components/LoginView.swift` — simple email/password form
- [ ] In `StaffTabView`: if not authenticated, show `LoginView` instead of tab content
- [ ] In `OwnerTabView` (created Day 4): same pattern

**Day 2 complete when:** Staff can scan a QR code, see the product, submit a low-stock report, and find items by text search.

---

### Day 3 — Customer Interface: AI Project Guide (F5)

#### 3.1 Create GeminiService
- [ ] Create `Core/Services/GeminiService.swift`
- [ ] Import `GoogleGenerativeAI`
- [ ] Initialize model: `GenerativeModel(name: Constants.Gemini.modelName, apiKey: Constants.Gemini.apiKey)`
- [ ] Implement `func buildInventoryContext(products: [Product]) -> String` — formats product list as plain text for prompt injection
- [ ] Implement `func generateProjectGuide(userQuery: String, conversationHistory: [ConversationMessage]) async throws -> String`
  - Fetch all products from FirestoreService
  - Build inventory context string
  - Build system prompt using template from design.md section 5.2
  - Send to Gemini with conversation history for multi-turn support
  - Return response string
- [ ] Implement `func logConversation(messages: [ConversationMessage], projectType: String?) async` — writes conversation summary to Firestore

#### 3.2 Create ProjectGuideViewModel
- [ ] Create `Features/Customer/ProjectGuideViewModel.swift`
- [ ] `@Published var messages: [ConversationMessage] = []`
- [ ] `@Published var inputText: String = ""`
- [ ] `@Published var isLoading: Bool = false`
- [ ] `@Published var errorMessage: String?`
- [ ] `func sendMessage() async` — appends user message, calls GeminiService, appends assistant response
- [ ] On first message: show welcome message "Describe your project or repair and I'll find the right parts in this store"
- [ ] On error: set `errorMessage` and show retry option

#### 3.3 Create ChatBubble Component
- [ ] Create `Features/Customer/Components/ChatBubble.swift`
- [ ] User message: right-aligned, blue background, white text
- [ ] Assistant message: left-aligned, light grey background, dark text
- [ ] Show timestamp below each bubble
- [ ] Animate new messages appearing (slide up)
- [ ] Support Markdown-style bold text in assistant messages (for product names)

#### 3.4 Create ProjectGuideView
- [ ] Create `Features/Customer/ProjectGuideView.swift`
- [ ] Navigation title: "BrainStore — Project Guide"
- [ ] `ScrollView` with `LazyVStack` of `ChatBubble` views
- [ ] Auto-scroll to bottom when new message arrives (use `ScrollViewReader`)
- [ ] Bottom toolbar: `TextField` ("Describe your project...") + Send button
- [ ] Send button disabled when `inputText` is empty or `isLoading` is true
- [ ] Show `ProgressView` ("BrainStore is thinking...") while `isLoading`
- [ ] Welcome screen (zero messages state): logo, store name, prompt "What can I help you build or fix today?"
- [ ] Replace placeholder in `ContentView.swift` Customer tab with `ProjectGuideView`

#### 3.5 Test Gemini Grounding
- [ ] Run app in Simulator
- [ ] Type: "My bathroom faucet is leaking from the handle"
- [ ] Verify: response includes products from seed data with aisle/bin locations
- [ ] Verify: response does NOT recommend products not in the catalog
- [ ] Type a follow-up: "What tools do I need?"
- [ ] Verify: conversation history is maintained (Gemini remembers the faucet context)

#### 3.6 Log Conversations to Firestore
- [ ] After each completed conversation (or on view disappear), call `GeminiService.logConversation`
- [ ] Extract `projectType` from AI response keywords (plumbing, electrical, etc.) — simple keyword matching
- [ ] Extract `productsRecommended` — parse product names from response, match to product IDs
- [ ] Write conversation document to Firestore `conversations` collection
- [ ] Verify in Firebase Console that conversations are being logged

**Day 3 complete when:** Customer can describe a repair problem, receive a Gemini response grounded in the store's actual seed inventory with aisle/bin locations, hold a multi-turn conversation, and have the conversation logged to Firestore.

---

### Day 4 — Owner Interface: Dashboard and Alerts (F4)

#### 4.1 Create DashboardViewModel
- [ ] Create `Features/Owner/DashboardViewModel.swift`
- [ ] `@Published var openAlerts: [Alert] = []`
- [ ] `@Published var products: [String: Product] = [:]` (lookup map by product ID)
- [ ] `@Published var isLoading: Bool = false`
- [ ] `func startObservingAlerts()` — starts Firestore real-time listener using `observeAlerts()` from FirestoreService, populates `openAlerts`
- [ ] `func markAsOrdered(alert: Alert) async` — calls `updateAlertState(alertId:newState:)` with `.ordered`
- [ ] `func markAsResolved(alert: Alert) async` — calls `updateAlertState` with `.resolved`
- [ ] `func fetchProductDetails() async` — batch fetch products for all alert product IDs
- [ ] Stop listener when ViewModel is deallocated (`deinit`)

#### 4.2 Create AlertRow Component
- [ ] Create `Features/Owner/Components/AlertRow.swift`
- [ ] Show: product name, aisle/bin, current stock count, reorder threshold, timestamp, reporter
- [ ] Priority indicator: red dot (high), orange dot (medium), yellow dot (low)
- [ ] "Mark as Ordered" button — calls `DashboardViewModel.markAsOrdered`
- [ ] Swipe to resolve (SwiftUI `swipeActions`)

#### 4.3 Create DashboardView
- [ ] Create `Features/Owner/DashboardView.swift`
- [ ] Navigation title: "Owner Dashboard"
- [ ] Section: "Low Stock Alerts ([count])" — `List` of `AlertRow` views
- [ ] Sorted by priority (high first) then timestamp (newest first)
- [ ] Empty state: "No open alerts — your stock looks healthy ✓"
- [ ] Pull to refresh
- [ ] Real-time badge on tab icon showing open alert count
- [ ] Call `startObservingAlerts()` on appear, verify UI updates within 5 seconds of a staff scan

#### 4.4 Create AlertsView (Detailed)
- [ ] Create `Features/Owner/AlertsView.swift`
- [ ] Filter bar: All, Open, Ordered, Resolved
- [ ] Sorted list of all alerts with status badges
- [ ] Tap alert row to see full product details

#### 4.5 Create QRGeneratorView (Owner Tool)
- [ ] Create `Features/Owner/QRGeneratorView.swift` (may have been started Day 2 — complete it now)
- [ ] Product picker: searchable list of all products
- [ ] After selection: show QR code image (generated by QRService)
- [ ] Show product name, aisle, bin under the QR code
- [ ] "Share" button: uses `ShareLink` to share QR image (save to Photos or AirDrop to printer)
- [ ] "Print All" button: calls `generateQRSheet` and shares the grid

#### 4.6 Create Owner Tab Navigation
- [ ] Create `Features/Owner/OwnerTabView.swift`
- [ ] Tab 1: Dashboard (house.fill icon) → `DashboardView`
- [ ] Tab 2: Alerts (bell.fill icon) → `AlertsView`
- [ ] Tab 3: QR Generator (qrcode icon) → `QRGeneratorView`
- [ ] Replace placeholder in `ContentView.swift` Owner tab with `OwnerTabView`
- [ ] Add authentication gate (same pattern as Staff)

#### 4.7 End-to-End Iteration 1 Test
- [ ] Open Customer tab → type "My bathroom faucet is leaking" → verify grounded parts list
- [ ] Open Staff tab → scan a printed or screen-displayed QR code → submit Low Stock report with count 2
- [ ] Open Owner tab → verify alert appears within 5 seconds with correct product name, count, and priority
- [ ] Tap "Mark as Ordered" on the alert → verify alert disappears from open list
- [ ] Check Firebase Console → confirm all data is in correct collections

**Day 4 complete when:** Full end-to-end flow works: customer query → staff scan → owner alert → mark as ordered. This is the core demo flow.

---

## Iteration 2 — Voice and Weather Intelligence (Days 5–6)

**Goal:** Hands-free staff experience, AI-generated orders with weather context

---

### Day 5 — Voice Assistant and Extended Scanning (F8, F9)

#### 5.1 Create VoiceService
- [ ] Create `Core/Services/VoiceService.swift`
- [ ] Import `Speech` and `AVFoundation`
- [ ] `@Published var isListening: Bool = false`
- [ ] `@Published var transcribedText: String = ""`
- [ ] `@Published var permissionGranted: Bool = false`
- [ ] `func requestPermissions() async -> Bool` — requests microphone + speech recognition authorization
- [ ] `func startListening() async throws` — copy implementation from design.md section 9.4
- [ ] `func stopListening()` — stops `AVAudioEngine` and recognition task
- [ ] `func speak(_ text: String)` — copy implementation from design.md section 9.5
- [ ] `func stopSpeaking()`

#### 5.2 Create VoiceAssistantViewModel
- [ ] Create `Features/Staff/VoiceAssistantViewModel.swift`
- [ ] `@Published var isListening: Bool = false`
- [ ] `@Published var query: String = ""`
- [ ] `@Published var response: String = ""`
- [ ] `@Published var isProcessing: Bool = false`
- [ ] `func toggleListening() async` — start or stop VoiceService listening
- [ ] `func processQuery() async` — when listening stops, send `query` to GeminiService using staff voice prompt template, then call `voiceService.speak(response)`
- [ ] Log query and response to Firestore conversations collection (interface: "staff")

#### 5.3 Create VoiceAssistantView
- [ ] Create `Features/Staff/VoiceAssistantView.swift`
- [ ] Large microphone button centered on screen (SF Symbol: `mic.fill`)
- [ ] Animate button: pulse when listening (scale + opacity animation)
- [ ] Show transcribed text below button while listening
- [ ] Show AI response text in a card below once processing completes
- [ ] Response is also spoken aloud by VoiceService
- [ ] "Listening…" / "Thinking…" / "Done" status label
- [ ] Handle permission denied: show Settings link

#### 5.4 Add Voice Tab to Staff Interface
- [ ] In `StaffTabView.swift`: add Tab 3 — Voice Assistant (mic.fill icon)
- [ ] On appear: call `voiceService.requestPermissions()` if not already granted

#### 5.5 Update Staff Voice Prompt in GeminiService
- [ ] Add `func generateStaffVoiceResponse(query: String) async throws -> String` to `GeminiService`
- [ ] Use voice-specific prompt template from design.md section 5.2 (concise, voice-friendly, under 30 seconds)
- [ ] Same grounding approach: fetch products, inject into prompt

#### 5.6 Extend Scanner Statuses (F9)
- [ ] Update `ScannerView.swift` status selector to show all 5 statuses (was Low Stock only on Day 2)
- [ ] Add conditional input fields per status:
  - **Overstock:** optional count field ("How many are there?")
  - **Not Moving:** optional stepper for approximate days since last sale
  - **Damaged:** optional notes text field
  - **Misplaced:** optional text field for correct location
- [ ] Update `ScannerViewModel.submitStockReport` to include new fields in `StockReport`
- [ ] Update `ScannerViewModel`: for Overstock status, create an alert of type `.overstock`

**Day 5 complete when:** Staff can speak "Where are the faucet cartridges?" and hear + see "Aisle 7, Bin B, 3 in stock, $12.99". All 5 scanner statuses work.

---

### Day 6 — Order Assistant and Weather (F7, F10)

#### 6.1 Create WeatherService
- [ ] Create `Core/Services/WeatherService.swift`
- [ ] Use Open-Meteo API (free, no key needed): `https://api.open-meteo.com/v1/forecast`
- [ ] Parameters: `latitude`, `longitude`, `daily=weathercode,temperature_2m_max,temperature_2m_min`, `forecast_days=7`
- [ ] Get latitude/longitude for `Constants.Store.location` (hardcode Chicago coords for demo: lat 41.85, lon -87.65)
- [ ] Implement `func fetchForecast() async throws -> WeatherForecast`
- [ ] Parse Open-Meteo response into `[DayForecast]` array using `URLSession` and `Codable`
- [ ] Cache result for 1 hour (store in `UserDefaults` with timestamp)
- [ ] Map WMO weather codes to human-readable conditions (0=Clear, 61-65=Rain, 71-75=Snow, etc.)

#### 6.2 Create WeatherWidget Component
- [ ] Create `Features/Owner/Components/WeatherWidget.swift`
- [ ] Compact horizontal scroll of 7-day forecast
- [ ] Each day shows: day label (Mon, Tue…), weather icon (SF Symbols: sun.max.fill, cloud.rain.fill, etc.), high/low temp
- [ ] Highlight weather that will impact ordering (rain/snow days shown in blue/grey)

#### 6.3 Add Weather to DashboardView
- [ ] In `DashboardViewModel`: add `@Published var forecast: WeatherForecast?`
- [ ] Call `WeatherService.fetchForecast()` on appear, store in `forecast`
- [ ] In `DashboardView`: add `WeatherWidget` above the alerts list
- [ ] Show "Weather unavailable" placeholder if fetch fails

#### 6.4 Add Order Recommendation Prompt to GeminiService
- [ ] Add `func generateOrderRecommendation(alerts: [Alert], products: [Product], forecast: WeatherForecast) async throws -> OrderRecommendation` to `GeminiService`
- [ ] `OrderRecommendation` struct:
  ```swift
  struct OrderRecommendation {
      var items: [OrderItem]
      var emailDraft: String
      var reasoning: String
  }
  ```
- [ ] Build order prompt using template from design.md section 5.2:
  - Include formatted low-stock alerts with current counts and thresholds
  - Include 7-day weather summary
  - Include sales trend note (simulated: "typical seasonal demand for Chicago in [current month]")
  - Request structured JSON response with items array + email draft
- [ ] Parse JSON response into `OrderRecommendation`
- [ ] Fallback: if JSON parsing fails, return raw text as `reasoning`

#### 6.5 Create OrderAssistantViewModel
- [ ] Create `Features/Owner/OrderAssistantViewModel.swift`
- [ ] `@Published var messages: [ConversationMessage] = []`
- [ ] `@Published var inputText: String = ""`
- [ ] `@Published var isLoading: Bool = false`
- [ ] `@Published var currentOrder: Order?`
- [ ] `func sendMessage() async` — sends owner query to GeminiService order prompt
- [ ] `func saveOrder(_ recommendation: OrderRecommendation) async` — creates `Order` document in Firestore
- [ ] `func markAlertsAsOrdered(_ alertIds: [String]) async` — batch update alert states to `.ordered`

#### 6.6 Create OrderAssistantView
- [ ] Create `Features/Owner/OrderAssistantView.swift`
- [ ] Chat interface (same structure as `ProjectGuideView`)
- [ ] Welcome message: "Ask me what to order based on your low-stock alerts and this week's weather"
- [ ] Suggested prompt chip: "What should I order this week?" (tapping pre-fills text field)
- [ ] When AI returns order recommendation, show structured card below chat:
  - List of recommended items with quantities and reasoning
  - "View Email Draft" button → navigates to email draft view
  - "Mark All as Ordered" button → calls `markAlertsAsOrdered` and `saveOrder`

#### 6.7 Create Email Draft View
- [ ] Create `Features/Owner/Components/EmailDraftView.swift` (sheet modal)
- [ ] Show: To, Subject, email body (editable `TextEditor`)
- [ ] "Copy to Clipboard" button
- [ ] "Open in Mail" button — uses `MFMailComposeViewController` or `mailto:` URL scheme
- [ ] Pre-fills email with supplier email from `Constants.Store.supplierEmail`

#### 6.8 Add Order Assistant Tab to Owner Interface
- [ ] In `OwnerTabView.swift`: add Tab 4 — Order Assistant (cart.fill icon)
- [ ] → `OrderAssistantView`

**Day 6 complete when:** Owner can ask "What should I order this week?" and receive a prioritized order list with quantities, reasoning citing specific low-stock alerts and weather, plus a formatted supplier email draft ready to send.

---

## Iteration 3 — Business Intelligence (Days 7–8)

**Goal:** Overstock analysis, demand trends, store map

---

### Day 7 — Advanced Owner Features (F11, F12, F13)

#### 7.1 Overstock and Dead Stock Analysis (F11)
- [ ] Add `fetchOverstockReports() async throws -> [StockReport]` to `FirestoreService` — fetch stock_reports where status == overstock or notMoving
- [ ] Add `analyzeOverstock(reports: [StockReport], products: [Product]) async throws -> String` to `GeminiService`
  - Build prompt listing overstocked items with estimated cash tied up (count × price)
  - Request clearance suggestions (markdown %, bundle option, display move)
- [ ] Add `@Published var overstockSummary: String?` to `DashboardViewModel`
- [ ] Add overstock section to `DashboardView` below low-stock alerts — collapsible card showing AI analysis and suggestions

#### 7.2 Customer Demand Intelligence (F12)
- [ ] Add `fetchRecentConversations(days: Int) async throws -> [Conversation]` to `FirestoreService`
- [ ] Add `generateDemandSummary(conversations: [Conversation]) async throws -> String` to `GeminiService`
  - Use demand intelligence prompt from design.md section 5.2
  - Identify: trending project types, frequently requested items not in catalog, top products recommended
- [ ] Add `@Published var demandSummary: String?` to `DashboardViewModel`
- [ ] Fetch and generate on `DashboardView` appear (once per day, cached)

#### 7.3 Create DemandTrendsCard Component
- [ ] Create `Features/Owner/Components/DemandTrendsCard.swift`
- [ ] Show: top 3 trending project types with count
- [ ] Show: products customers asked for that store doesn't carry (new product opportunities)
- [ ] "Get Full Analysis" button — opens AI chat in `OrderAssistantView` pre-seeded with demand context

#### 7.4 Business Health Summary (F13)
- [ ] Update `DashboardView` to show summary header:
  - Total open low-stock alerts
  - Total overstock items + estimated cash tied up
  - Outstanding orders (count)
  - Top demand trend (one line)
- [ ] Add "Get Summary" button — sends to `OrderAssistantViewModel` with pre-filled: "Give me a plain language business health summary by store section"

---

### Day 8 — Store Map (F14)

#### 8.1 Create Store Map Data Model
- [ ] Add `StoreLayout` model to `Core/Models/`
  ```swift
  struct StoreLayout: Codable {
      var aisleCount: Int
      var aisles: [AisleInfo]
  }
  
  struct AisleInfo: Identifiable, Codable {
      var id: String  // "1", "2", etc.
      var label: String  // "Aisle 1"
      var category: String  // primary category in this aisle
  }
  ```
- [ ] Add default layout (10 aisles) to `SeedData` and seed to `store_config/settings` in Firestore

#### 8.2 Create StoreMapView
- [ ] Create `Features/Customer/Components/StoreMapView.swift`
- [ ] Render a simple grid using SwiftUI `Canvas` or `Grid`:
  - Rows of aisle rectangles
  - Each aisle labelled with aisle number and category
  - Entrance at bottom center
- [ ] `@Binding var highlightedAisles: [String]` — highlighted aisles shown in orange
- [ ] Show legend: orange = items you need

#### 8.3 Integrate Map with Project Guide
- [ ] After Gemini returns a parts list in `ProjectGuideView`, extract recommended aisles
- [ ] Show `StoreMapView` below the chat response with highlighted aisles
- [ ] "Show on Map" button toggles map visibility

#### 8.4 Multi-Item Path Optimization
- [ ] In `ProjectGuideViewModel`, after extracting recommended products, sort them by aisle number (ascending)
- [ ] Display in `ProjectGuideView` as a numbered shopping path: "Start at Aisle 3 → Aisle 7 → Aisle 9"

---

## Stretch Goals (If Time Permits)

### S1 — Visual Part Identification (F15)

#### S1.1
- [ ] Add "Identify a Part" button to `ProjectGuideView`
- [ ] Present `PhotosPicker` to let user select or capture a photo
- [ ] Convert selected image to `Data` and pass to `GeminiService`

#### S1.2
- [ ] Add `func identifyPart(imageData: Data) async throws -> String` to `GeminiService`
- [ ] Use Gemini multimodal API: send image + prompt "Identify this hardware part and suggest what it might be used for"
- [ ] Follow up with: "Match this to a product in our inventory: [inventory list]"
- [ ] Display identification result and matching product (aisle/bin) in chat

---

## Final Prep — Demo Day

### D1 — End-to-End Verification
- [ ] Run full demo scenario from design.md section 4.2 without interruption:
  1. Customer: "My bathroom faucet is leaking from the handle" → parts list with locations
  2. Staff: scan a QR code → submit low stock report
  3. Owner: alert appears in dashboard
  4. Owner: "What should I order this week?" → order list + email draft
- [ ] Time the demo — target under 3 minutes

### D2 — Device Testing
- [ ] Install app on physical iPhone (Product → Run, select your device)
- [ ] Test QR scanning with printed or screen-displayed QR codes
- [ ] Test voice assistant in real environment
- [ ] Verify all features work on device (not just Simulator)

### D3 — Demo Polish
- [ ] Ensure seed data matches demo narrative (faucet cartridge, O-rings, etc. should be low stock for realistic alerts)
- [ ] Pre-create 2–3 open low-stock alerts in Firestore so dashboard looks active at demo start
- [ ] Pre-log 5–10 conversations in Firestore so demand intelligence has data to analyze
- [ ] Confirm Gemini API key has sufficient quota for demo day

### D4 — Judging Prep
- [ ] Prepare one-line answer for: "ChatGPT can do this — what's your value add?"
  - Answer: "ChatGPT doesn't know what's on the shelf in Aisle 7 today. BrainStore grounds every answer in this store's live inventory, connects the physical store through QR scanning and voice, and automates the owner's ordering workflow — it doesn't just advise, it acts."
- [ ] Identify 3 moments in the demo where the physical-to-digital bridge is obvious (QR scan, voice query, weather-influenced order)
- [ ] Record a backup demo video in case of live connectivity issues

---

## Task Summary

| Iteration | Days | Features | Tasks |
|-----------|------|----------|-------|
| Iteration 1 | 1–4 | F1, F2, F3, F4, F5, F6 | 1.1–4.7 |
| Iteration 2 | 5–6 | F7, F8, F9, F10 | 5.1–6.8 |
| Iteration 3 | 7–8 | F11, F12, F13, F14 | 7.1–8.4 |
| Stretch | As time permits | F15 | S1.1–S1.2 |
| Demo prep | Final day | — | D1–D4 |

---

## Document Version
- **Version:** 1.0
- **Date:** December 2, 2026
- **Author:** Kiro AI
- **Status:** Ready for Implementation
