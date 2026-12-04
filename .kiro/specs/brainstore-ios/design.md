# BrainStore iOS Application — Design Document

## 1. Document Overview

This design document describes the complete architecture, data model, screen flows, and technical implementation for BrainStore iOS. It covers the full end state (all features F1–F16) with clear iteration boundaries showing what is built in each sprint.

**Design principles:**
- Native iOS using Swift and SwiftUI
- Real-time Firebase backend for all data
- Gemini API for all AI features, grounded in store inventory
- Single supplier model for order simplicity
- Public customer interface (no authentication)
- Authenticated staff and owner interfaces

---

## 2. System Architecture

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        BrainStore iOS App                        │
│  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐   │
│  │   Customer     │  │     Staff      │  │     Owner      │   │
│  │   Interface    │  │   Interface    │  │   Interface    │   │
│  │   (Public)     │  │  (Auth req'd)  │  │  (Auth req'd)  │   │
│  └────────┬───────┘  └────────┬───────┘  └────────┬───────┘   │
│           │                   │                    │            │
│           └───────────────────┼────────────────────┘            │
│                               │                                 │
│  ┌────────────────────────────┴──────────────────────────────┐ │
│  │               ViewModels (MVVM Layer)                      │ │
│  │  - ProjectGuideViewModel                                   │ │
│  │  - ScannerViewModel                                        │ │
│  │  - VoiceAssistantViewModel                                 │ │
│  │  - DashboardViewModel                                      │ │
│  │  - OrderAssistantViewModel                                 │ │
│  └────────────────────────────┬──────────────────────────────┘ │
│                               │                                 │
│  ┌────────────────────────────┴──────────────────────────────┐ │
│  │                   Services Layer                           │ │
│  │  - GeminiService (AI prompts, grounding)                   │ │
│  │  - FirebaseService (Firestore read/write)                  │ │
│  │  - AuthService (Firebase Auth)                             │ │
│  │  - QRService (generate, scan)                              │ │
│  │  - VoiceService (speech recognition, TTS)                  │ │
│  │  - WeatherService (Open-Meteo API)                         │ │
│  └────────────────────────────┬──────────────────────────────┘ │
│                               │                                 │
└───────────────────────────────┼─────────────────────────────────┘
                                │
                ┌───────────────┴───────────────┐
                │                               │
        ┌───────▼────────┐            ┌────────▼────────┐
        │  Firebase       │            │  Gemini API     │
        │  - Firestore    │            │  (Google AI)    │
        │  - Storage      │            │                 │
        │  - Auth         │            └─────────────────┘
        └─────────────────┘
                │
        ┌───────▼────────┐
        │  Open-Meteo    │
        │  Weather API   │
        └────────────────┘
```

### 2.2 Data Flow: End-to-End Scenario

```
1. CUSTOMER QUERY
   CustomerView → ProjectGuideViewModel → GeminiService
      ↓
   GeminiService fetches products from Firestore
      ↓
   GeminiService builds grounded prompt with inventory
      ↓
   Gemini API returns parts list + guidance
      ↓
   Conversation logged to Firestore (demand signal)

2. STAFF SCAN
   ScannerView (AVFoundation) → ScannerViewModel → FirebaseService
      ↓
   Stock report written to Firestore
      ↓
   Alert auto-created in Firestore (Cloud Function or client logic)

3. OWNER REVIEW
   DashboardView subscribes to Firestore alerts (real-time listener)
      ↓
   Alert appears in UI within 5 seconds
      ↓
   Owner opens OrderAssistantView
      ↓
   OrderAssistantViewModel → GeminiService
      ↓
   GeminiService fetches: alerts, weather forecast, sales history
      ↓
   GeminiService builds order recommendation prompt
      ↓
   Gemini API returns order list + supplier email draft
      ↓
   Owner marks alert as "ordered"
```

---

## 3. Data Model

### 3.1 Firestore Schema

**Collection: `products`**
```
products/{product_id}
  - id: String (document ID)
  - name: String
  - category: String (plumbing, electrical, fasteners, tools, paint, seasonal)
  - price: Double
  - aisle: String
  - bin: String
  - stockCount: Int
  - reorderThreshold: Int
  - supplierId: String (always "default_supplier" for single supplier model)
  - imageUrl: String? (optional, Firebase Storage URL)
  - createdAt: Timestamp
  - updatedAt: Timestamp
```

**Collection: `stock_reports`**
```
stock_reports/{report_id}
  - id: String (document ID)
  - productId: String (references products/{product_id})
  - status: String (low, overstock, notMoving, damaged, misplaced)
  - count: Int? (optional, required for "low" status)
  - notes: String? (optional)
  - reportedBy: String (staff user ID or email)
  - timestamp: Timestamp
```

**Collection: `alerts`**
```
alerts/{alert_id}
  - id: String (document ID)
  - productId: String (references products/{product_id})
  - type: String (low_stock, overstock, dead_stock)
  - priority: String (high, medium, low)
  - state: String (open, ordered, resolved)
  - stockCount: Int? (snapshot from stock report)
  - createdAt: Timestamp
  - resolvedAt: Timestamp? (optional)
```

**Collection: `orders`**
```
orders/{order_id}
  - id: String (document ID)
  - supplierId: String (always "default_supplier")
  - items: Array<Map>
      - productId: String
      - productName: String
      - quantity: Int
      - reasoning: String (why this quantity, e.g., "weather forecast: rain expected")
  - emailDraft: String (plain text email body)
  - state: String (draft, sent)
  - createdBy: String (owner user ID)
  - createdAt: Timestamp
```

**Collection: `conversations`**
```
conversations/{conversation_id}
  - id: String (document ID)
  - interface: String (customer, staff)
  - messages: Array<Map>
      - role: String (user, assistant)
      - content: String
      - timestamp: Timestamp
  - summary: String (AI-generated summary of conversation)
  - projectType: String? (plumbing, electrical, fasteners, paint, seasonal)
  - productsRecommended: Array<String> (product IDs)
  - productsRequestedNotCarried: Array<String> (product names customer asked for but store doesn't have)
  - timestamp: Timestamp
```

**Collection: `suppliers`**
```
suppliers/{supplier_id}
  - id: String (document ID, "default_supplier" for initial build)
  - name: String
  - contactEmail: String
  - contactPhone: String?
```

**Collection: `store_config`**
```
store_config/settings
  - storeName: String
  - location: String (city for weather API)
  - aisleCount: Int
  - storeLayoutGrid: Array<Array<String>> (2D array for store map, Iteration 3)
```

### 3.2 Swift Data Models

**Product.swift**
```swift
struct Product: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var category: ProductCategory
    var price: Double
    var aisle: String
    var bin: String
    var stockCount: Int
    var reorderThreshold: Int
    var supplierId: String
    var imageUrl: String?
    var createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name, category, price, aisle, bin
        case stockCount, reorderThreshold, supplierId, imageUrl
        case createdAt, updatedAt
    }
}

enum ProductCategory: String, Codable, CaseIterable {
    case plumbing, electrical, fasteners, tools, paint, seasonal
}
```

**StockReport.swift**
```swift
struct StockReport: Identifiable, Codable {
    @DocumentID var id: String?
    var productId: String
    var status: StockStatus
    var count: Int?
    var notes: String?
    var reportedBy: String
    var timestamp: Date
}

enum StockStatus: String, Codable, CaseIterable {
    case low, overstock, notMoving, damaged, misplaced
    
    var displayName: String {
        switch self {
        case .low: return "Low Stock"
        case .overstock: return "Overstock"
        case .notMoving: return "Not Moving"
        case .damaged: return "Damaged"
        case .misplaced: return "Misplaced"
        }
    }
}
```

**Alert.swift**
```swift
struct Alert: Identifiable, Codable {
    @DocumentID var id: String?
    var productId: String
    var type: AlertType
    var priority: AlertPriority
    var state: AlertState
    var stockCount: Int?
    var createdAt: Date
    var resolvedAt: Date?
}

enum AlertType: String, Codable {
    case lowStock = "low_stock"
    case overstock
    case deadStock = "dead_stock"
}

enum AlertPriority: String, Codable {
    case high, medium, low
}

enum AlertState: String, Codable {
    case open, ordered, resolved
}
```

**Order.swift**
```swift
struct Order: Identifiable, Codable {
    @DocumentID var id: String?
    var supplierId: String
    var items: [OrderItem]
    var emailDraft: String
    var state: OrderState
    var createdBy: String
    var createdAt: Date
}

struct OrderItem: Codable {
    var productId: String
    var productName: String
    var quantity: Int
    var reasoning: String
}

enum OrderState: String, Codable {
    case draft, sent
}
```

**Conversation.swift**
```swift
struct Conversation: Identifiable, Codable {
    @DocumentID var id: String?
    var interface: ConversationInterface
    var messages: [ConversationMessage]
    var summary: String
    var projectType: String?
    var productsRecommended: [String]
    var productsRequestedNotCarried: [String]
    var timestamp: Date
}

struct ConversationMessage: Codable, Identifiable {
    var id = UUID()
    var role: MessageRole
    var content: String
    var timestamp: Date
}

enum MessageRole: String, Codable {
    case user, assistant
}

enum ConversationInterface: String, Codable {
    case customer, staff
}
```

---

## 4. Screen Flows and UI Design

### 4.1 App Entry and Navigation

```
App Launch
   ↓
ContentView (interface selector)
   ├─→ Customer Interface (no auth required)
   ├─→ Staff Interface (Firebase Auth required)
   └─→ Owner Interface (Firebase Auth required)
```

**ContentView.swift** (TabView)
```
┌──────────────────────────────────────┐
│          BrainStore                  │
├──────────────────────────────────────┤
│                                      │
│  [Customer]  [Staff]  [Owner]       │  ← Tab bar at bottom
│                                      │
└──────────────────────────────────────┘
```

### 4.2 Customer Interface Flow

```
CustomerTabView
   └─→ ProjectGuideView (chat interface)
        ├─ Text input field
        ├─ Send button
        ├─ Message list (user/assistant bubbles)
        └─ AI response includes:
            - Parts list with aisle/bin
            - Step-by-step guidance
            - Stock availability
            - [Iteration 3] Store map with highlighted path
```

**ProjectGuideView Layout**
```
┌──────────────────────────────────────┐
│  ← BrainStore Project Guide          │
├──────────────────────────────────────┤
│                                      │
│  [User bubble]                       │
│  "My bathroom faucet is leaking      │
│   from the handle"                   │
│                                      │
│            [Assistant bubble]        │
│            "I can help! Is it a      │
│             compression or cartridge │
│             faucet?"                 │
│                                      │
│  [User bubble]                       │
│  "Cartridge"                         │
│                                      │
│            [Assistant bubble]        │
│            "Here's what you need:    │
│             • Faucet cartridge       │
│               Aisle 7, Bin B         │
│               $12.99 (3 in stock)    │
│             • O-rings (5-pack)       │
│               Aisle 7, Bin D         │
│               $3.49 (12 in stock)    │
│             [Show on map]"           │
│                                      │
├──────────────────────────────────────┤
│  [Type your question...]        [>]  │
└──────────────────────────────────────┘
```

### 4.3 Staff Interface Flow

```
StaffTabView
   ├─→ ScannerView (QR scanning)
   │    ├─ AVFoundation camera preview
   │    ├─ Scan detected → show product details
   │    └─ Stock status selector (low, overstock, etc.)
   │         └─ Submit → writes to Firestore
   │
   ├─→ ItemLocatorView (text search)
   │    ├─ Search bar
   │    └─ Results: product name, aisle, bin, price, stock
   │
   └─→ VoiceAssistantView (Iteration 2)
        ├─ Microphone button (push to talk)
        ├─ Transcribed question
        ├─ AI response (text + spoken)
        └─ Conversation history
```

**ScannerView Layout**
```
┌──────────────────────────────────────┐
│  ← Scanner                           │
├──────────────────────────────────────┤
│                                      │
│  ┌────────────────────────────────┐ │
│  │                                │ │
│  │   [Camera Preview]             │ │
│  │                                │ │
│  │   [QR targeting reticle]       │ │
│  │                                │ │
│  └────────────────────────────────┘ │
│                                      │
│  Point camera at QR code on bin      │
│                                      │
└──────────────────────────────────────┘

After scan:
┌──────────────────────────────────────┐
│  ← Scanner                           │
├──────────────────────────────────────┤
│  Faucet Cartridge - Single Handle    │
│  $12.99 • Aisle 7, Bin B             │
│  Current stock: 3                    │
├──────────────────────────────────────┤
│  Report Stock Status:                │
│  ○ Low Stock                         │
│  ○ Overstock                         │
│  ○ Not Moving                        │
│  ○ Damaged                           │
│  ○ Misplaced                         │
│                                      │
│  Count: [____]  (required for Low)   │
│  Notes: [____]  (optional)           │
│                                      │
│  [Submit Report]                     │
└──────────────────────────────────────┘
```

**ItemLocatorView Layout**
```
┌──────────────────────────────────────┐
│  ← Item Locator                      │
├──────────────────────────────────────┤
│  [Search for a product...]      [X]  │
├──────────────────────────────────────┤
│  Faucet Cartridge - Single Handle    │
│  Aisle 7, Bin B                      │
│  $12.99 • 3 in stock                 │
├──────────────────────────────────────┤
│  O-Ring Assortment (50-pack)         │
│  Aisle 7, Bin D                      │
│  $8.49 • 15 in stock                 │
├──────────────────────────────────────┤
│  ...                                 │
└──────────────────────────────────────┘
```

### 4.4 Owner Interface Flow

```
OwnerTabView
   ├─→ DashboardView
   │    ├─ Low-stock alerts (Iteration 1)
   │    ├─ Weather widget (Iteration 2)
   │    ├─ Overstock/dead stock summary (Iteration 3)
   │    └─ Demand trends (Iteration 3)
   │
   ├─→ OrderAssistantView (Iteration 2)
   │    ├─ Chat interface with Gemini
   │    ├─ "What should I order?" → AI generates list + email
   │    └─ Copy email button, mark items as ordered
   │
   └─→ AlertsView (detailed alert list)
        ├─ Filter by type/priority
        ├─ Tap alert → see product details
        └─ Mark as ordered/resolved
```

**DashboardView Layout (Iteration 1)**
```
┌──────────────────────────────────────┐
│  ← Owner Dashboard                   │
├──────────────────────────────────────┤
│  Low Stock Alerts             [3]    │
├──────────────────────────────────────┤
│  🔴 Faucet Cartridge                 │
│     Aisle 7, Bin B • 2 left          │
│     Threshold: 5                     │
│     [Mark as Ordered]                │
├──────────────────────────────────────┤
│  🔴 PVC Cement (8oz)                 │
│     Aisle 3, Bin F • 1 left          │
│     Threshold: 10                    │
│     [Mark as Ordered]                │
├──────────────────────────────────────┤
│  🟡 Half-inch Washers                │
│     Aisle 9, Bin A • 8 left          │
│     Threshold: 20                    │
│     [Mark as Ordered]                │
└──────────────────────────────────────┘
```

**OrderAssistantView Layout (Iteration 2)**
```
┌──────────────────────────────────────┐
│  ← Order Assistant                   │
├──────────────────────────────────────┤
│  [Owner bubble]                      │
│  "What should I order this week?"    │
│                                      │
│            [Assistant bubble]        │
│            "Based on 3 low-stock     │
│             alerts and rain forecast │
│             this week, here's your   │
│             recommended order:       │
│                                      │
│             • Faucet cartridges (20) │
│             • PVC cement 8oz (25)    │
│             • Tarps 10x12 (10)       │
│               [reason: rain]         │
│                                      │
│             [View Email Draft]"      │
│                                      │
├──────────────────────────────────────┤
│  [Ask a question...]            [>]  │
└──────────────────────────────────────┘

Tap "View Email Draft":
┌──────────────────────────────────────┐
│  ← Supplier Email                    │
├──────────────────────────────────────┤
│  To: orders@acehardware.com          │
│  Subject: Weekly Order - [Date]      │
│                                      │
│  Hi,                                 │
│                                      │
│  Please prepare the following order: │
│                                      │
│  - Faucet cartridges (SKU 12345): 20│
│  - PVC cement 8oz (SKU 67890): 25   │
│  - Tarps 10x12 (SKU 11223): 10      │
│                                      │
│  Rain is forecast this week so I've  │
│  increased tarps from usual.         │
│                                      │
│  Thanks,                             │
│  [Store Name]                        │
│                                      │
│  [Copy to Clipboard]  [Send via Mail]│
└──────────────────────────────────────┘
```

---

## 5. AI Integration: Gemini Prompt Design

### 5.1 Grounding Strategy

Every Gemini API call fetches relevant Firestore data first and injects it into the system prompt. This ensures all recommendations are grounded in the store's actual inventory.

**GeminiService.swift** (conceptual flow)
```swift
func generateProjectGuide(userQuery: String) async throws -> String {
    // 1. Fetch all products from Firestore
    let products = try await firestoreService.fetchProducts()
    
    // 2. Build inventory context string
    let inventoryContext = products.map { product in
        "\(product.name): $\(product.price), Aisle \(product.aisle), Bin \(product.bin), \(product.stockCount) in stock"
    }.joined(separator: "\n")
    
    // 3. Build grounded prompt
    let systemPrompt = """
    You are BrainStore, an AI assistant for \(storeName) hardware store.
    
    CURRENT INVENTORY (in stock today):
    \(inventoryContext)
    
    INSTRUCTIONS:
    - Recommend ONLY products from the CURRENT INVENTORY list above
    - Include aisle and bin for each recommended item
    - If a needed item is not in stock, explicitly say so and suggest an in-stock alternative if one exists
    - Provide step-by-step guidance for the repair or project
    - Format your response clearly with product names, locations, prices, and quantities
    """
    
    // 4. Send to Gemini API
    let response = try await geminiAPI.generate(
        systemPrompt: systemPrompt,
        userPrompt: userQuery
    )
    
    // 5. Log conversation for demand intelligence
    try await logConversation(query: userQuery, response: response)
    
    return response
}
```

### 5.2 Prompt Templates

**Customer Project Guide (F5)**
```
SYSTEM PROMPT:
You are BrainStore, an AI assistant for [Store Name] hardware store.

CURRENT INVENTORY (in stock today):
[Product 1]: $[price], Aisle [X], Bin [Y], [count] in stock
[Product 2]: $[price], Aisle [X], Bin [Y], [count] in stock
...

USER REQUEST: [user's question or problem description]

INSTRUCTIONS:
- Recommend ONLY products from the CURRENT INVENTORY list above
- Include aisle and bin for each recommended item
- If a needed item is not in stock, explicitly say so and suggest an in-stock alternative if one exists
- Provide step-by-step guidance for the repair or project
- Format your response with:
  1. Parts list (name, location, price, stock)
  2. Step-by-step repair instructions
  3. Any tips or warnings

USER: [actual query, e.g., "My bathroom faucet is leaking from the handle"]
```

**Staff Voice Assistant (F8, Iteration 2)**
```
SYSTEM PROMPT:
You are BrainStore, a voice assistant for [Store Name] staff.

CURRENT INVENTORY:
[same as above]

USER REQUEST: [staff member's spoken query]

INSTRUCTIONS:
- Provide concise, voice-friendly responses (staff member's hands are busy)
- For location queries, respond: "[Product name] is in Aisle [X], Bin [Y], [count] in stock, priced at $[price]"
- For project guidance, give a brief parts list and suggest the staff member show the customer the aisle
- Keep responses under 30 seconds of speaking time

USER: [transcribed speech, e.g., "Where are the faucet cartridges?"]
```

**Owner Order Assistant (F7, Iteration 2)**
```
SYSTEM PROMPT:
You are BrainStore, an ordering assistant for [Store Name] hardware store.

CONTEXT:
Low-stock alerts:
- [Product 1]: Current stock [count], threshold [threshold], last reported [date]
- [Product 2]: ...

Weather forecast (next 7 days):
- [Day 1]: [condition], [temp]
- [Day 2]: ...

Recent sales trends (simulated):
- [Category]: [trend description]

INSTRUCTIONS:
- Generate a prioritized order list with quantities
- Provide reasoning for each item (low stock + weather + trends)
- Suggest quantities that will cover 2-3 weeks of typical demand
- Draft a supplier email in a professional but friendly tone
- Include SKU codes if available in inventory (not in this iteration)

USER: [owner's question, e.g., "What should I order this week?"]
```

**Demand Intelligence Summary (F12, Iteration 3)**
```
SYSTEM PROMPT:
You are BrainStore, a business intelligence assistant.

CONTEXT:
Customer conversations from the past 7 days:
[List of conversation summaries with project types and products requested]

INSTRUCTIONS:
- Identify trending project types
- Highlight products customers requested that the store doesn't carry
- Suggest new product lines based on accumulated demand
- Format as a concise bullet list

USER: "What are customers asking for this week?"
```

### 5.3 Response Parsing

Gemini responses are streamed as text. The app displays them directly in chat bubbles. For structured extraction (e.g., extracting product IDs from a recommendation), use regex or ask Gemini to format responses as JSON.

Example JSON request:
```
INSTRUCTIONS:
...
- Format your parts list as JSON:
{
  "parts": [
    {"name": "...", "aisle": "...", "bin": "...", "price": ..., "quantity": ...}
  ],
  "guidance": "step-by-step instructions here"
}
```

---

## 6. Service Layer Design

### 6.1 GeminiService.swift

**Responsibilities:**
- Manage Gemini API key
- Build grounded prompts with Firestore data
- Stream responses from Gemini API
- Log conversations to Firestore

**Key methods:**
```swift
class GeminiService: ObservableObject {
    private let apiKey: String
    private let firestoreService: FirestoreService
    
    func generateProjectGuide(userQuery: String) async throws -> AsyncThrowingStream<String, Error>
    func generateOrderRecommendation(alerts: [Alert], weather: WeatherForecast) async throws -> OrderRecommendation
    func generateDemandSummary(conversations: [Conversation]) async throws -> String
}
```

### 6.2 FirestoreService.swift

**Responsibilities:**
- Read/write all Firestore collections
- Real-time listeners for alerts, products
- Offline queue for stock reports

**Key methods:**
```swift
class FirestoreService {
    func fetchProducts() async throws -> [Product]
    func fetchProduct(id: String) async throws -> Product
    func createStockReport(_ report: StockReport) async throws
    func fetchAlerts(state: AlertState) async throws -> [Alert]
    func updateAlertState(alertId: String, newState: AlertState) async throws
    func createOrder(_ order: Order) async throws
    func logConversation(_ conversation: Conversation) async throws
    func observeAlerts() -> AsyncStream<[Alert]>  // Real-time listener
}
```

### 6.3 AuthService.swift

**Responsibilities:**
- Firebase Auth login/logout
- Manage current user state
- Determine user role (staff vs owner)

**Key methods:**
```swift
class AuthService: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    
    func signIn(email: String, password: String) async throws
    func signOut() throws
    func isOwner() -> Bool  // Check user role (future: store in Firestore user doc)
}
```

### 6.4 QRService.swift

**Responsibilities:**
- Generate QR codes from product IDs (CoreImage)
- Decode scanned QR codes (AVFoundation)

**Key methods:**
```swift
class QRService {
    func generateQRCode(for productId: String, size: CGSize) -> UIImage?
    func generateQRSheet(for products: [Product]) -> UIImage?  // Grid of codes for printing
}

// Scanning handled in ScannerView directly with AVFoundation
```

### 6.5 VoiceService.swift (Iteration 2)

**Responsibilities:**
- Speech-to-text (SFSpeechRecognizer)
- Text-to-speech (AVSpeechSynthesizer)
- Manage microphone permissions

**Key methods:**
```swift
class VoiceService: ObservableObject {
    @Published var isListening: Bool = false
    @Published var transcribedText: String = ""
    
    func requestPermissions() async -> Bool
    func startListening() async throws
    func stopListening()
    func speak(_ text: String, rate: Float = AVSpeechUtteranceDefaultSpeechRate)
    func stopSpeaking()
}
```

### 6.6 WeatherService.swift (Iteration 2)

**Responsibilities:**
- Fetch 7-day forecast from Open-Meteo API
- Cache forecast to avoid repeated calls

**Key methods:**
```swift
struct WeatherForecast: Codable {
    var location: String
    var days: [DayForecast]
}

struct DayForecast: Codable {
    var date: Date
    var condition: String  // rain, snow, clear, etc.
    var tempHigh: Double
    var tempLow: Double
}

class WeatherService {
    func fetchForecast(for location: String) async throws -> WeatherForecast
}
```

---

## 7. Project Structure

```
BrainStore/
├── BrainStoreApp.swift               # App entry point, Firebase init
├── ContentView.swift                 # Interface selector (Customer/Staff/Owner tabs)
│
├── Core/
│   ├── Models/
│   │   ├── Product.swift
│   │   ├── StockReport.swift
│   │   ├── Alert.swift
│   │   ├── Order.swift
│   │   ├── Conversation.swift
│   │   └── WeatherForecast.swift
│   │
│   ├── Services/
│   │   ├── GeminiService.swift
│   │   ├── FirestoreService.swift
│   │   ├── AuthService.swift
│   │   ├── QRService.swift
│   │   ├── VoiceService.swift        # Iteration 2
│   │   └── WeatherService.swift      # Iteration 2
│   │
│   └── Utilities/
│       ├── OfflineQueue.swift        # Queue stock reports when offline
│       └── Constants.swift           # API keys, Firestore collection names
│
├── Features/
│   ├── Customer/
│   │   ├── ProjectGuideView.swift
│   │   ├── ProjectGuideViewModel.swift
│   │   └── Components/
│   │       ├── ChatBubble.swift
│   │       └── StoreMapView.swift    # Iteration 3
│   │
│   ├── Staff/
│   │   ├── ScannerView.swift
│   │   ├── ScannerViewModel.swift
│   │   ├── ItemLocatorView.swift
│   │   ├── ItemLocatorViewModel.swift
│   │   ├── VoiceAssistantView.swift  # Iteration 2
│   │   ├── VoiceAssistantViewModel.swift  # Iteration 2
│   │   └── Components/
│   │       └── CameraPreview.swift   # UIViewRepresentable for AVFoundation
│   │
│   └── Owner/
│       ├── DashboardView.swift
│       ├── DashboardViewModel.swift
│       ├── AlertsView.swift
│       ├── AlertsViewModel.swift
│       ├── OrderAssistantView.swift  # Iteration 2
│       ├── OrderAssistantViewModel.swift  # Iteration 2
│       ├── QRGeneratorView.swift
│       └── Components/
│           ├── AlertRow.swift
│           ├── WeatherWidget.swift   # Iteration 2
│           └── DemandTrendsCard.swift  # Iteration 3
│
├── Shared/
│   ├── Components/
│   │   ├── ProductCard.swift
│   │   ├── LoadingView.swift
│   │   └── ErrorView.swift
│   │
│   ├── Theme/
│   │   ├── Colors.swift
│   │   ├── Typography.swift
│   │   └── Spacing.swift
│   │
│   └── Extensions/
│       ├── View+Extensions.swift
│       ├── String+Extensions.swift
│       └── Date+Extensions.swift
│
├── Resources/
│   ├── SeedData.json                 # 30 sample hardware products
│   ├── GoogleService-Info.plist
│   └── Info.plist                    # Permissions: camera, microphone, speech
│
└── Preview Content/
    └── PreviewData.swift              # Mock data for SwiftUI previews
```

---

## 8. Build Sequence by Iteration

### Iteration 1: Core End-to-End Demo
**Goal:** Working app with all 3 interfaces, grounded AI, QR scanning, real-time alerts

**Day 1: Foundation (F1)**
- Create Xcode project, add Firebase and Gemini SDKs
- Set up Firestore schema
- Create Swift data models
- Implement FirestoreService
- Seed Firestore with 30 sample products (SeedData.json)
- Build ContentView with 3-tab navigation

**Day 2: Staff Interface (F2, F3, F6)**
- Build QRGeneratorView (CoreImage CIQRCodeGenerator)
- Build ScannerView with AVFoundation camera preview
- Implement QR code detection and product lookup
- Build stock status reporting UI (low stock only for now)
- Write stock report to Firestore
- Build ItemLocatorView (text search)

**Day 3: Customer Interface (F5)**
- Implement GeminiService with API key
- Build ProjectGuideView (chat UI)
- Implement grounded prompt building (fetch products, inject into prompt)
- Stream Gemini responses into chat bubbles
- Log conversations to Firestore

**Day 4: Owner Interface (F4)**
- Build DashboardView with real-time alert listener
- Display low-stock alerts from Firestore
- Implement "Mark as Ordered" action (update alert state)
- Build AlertsView (detailed list with filters)

**Deliverable:** End-to-end demo — customer asks question → gets grounded parts list → staff scans bin → owner sees alert

---

### Iteration 2: Voice and Weather Intelligence
**Goal:** Hands-free staff experience, AI-generated orders with weather context

**Day 5: Voice Assistant (F8, F9)**
- Implement VoiceService (SFSpeechRecognizer + AVSpeechSynthesizer)
- Build VoiceAssistantView with microphone button
- Integrate Gemini for voice queries (same grounding as customer interface)
- Add extended scanner statuses (overstock, not moving, damaged, misplaced)

**Day 6: Order Assistant and Weather (F7, F10)**
- Implement WeatherService (Open-Meteo API)
- Build OrderAssistantView (chat interface for owner)
- Implement order recommendation prompt (alerts + weather + sales trends)
- Generate supplier email draft
- Display weather widget on DashboardView

**Deliverable:** Owner asks "what should I order?" → receives prioritized list + email draft influenced by weather

---

### Iteration 3: Business Intelligence
**Goal:** Overstock analysis, demand trends, store map

**Day 7: Advanced Owner Features (F11, F12, F13)**
- Implement overstock/dead stock analysis (combine overstock reports with sales history)
- Implement demand intelligence (aggregate conversations, detect trends)
- Build business health summary on DashboardView
- Build DemandTrendsCard component

**Day 8: Store Map (F14)**
- Build StoreMapView (SwiftUI Canvas or Shape-based grid)
- Highlight item locations on map
- Optimize multi-item path through store (simple algorithm: sort by aisle)
- Add map to ProjectGuideView

**Stretch: Visual Part ID (F15)**
- Implement PhotosPicker or UIImagePickerController
- Send image to Gemini multimodal model
- Match identified part to catalog
- Display result with location

**Deliverable:** Complete business intelligence suite + visual store navigation

---

## 9. Key Implementation Details

### 9.1 QR Code Generation (CoreImage)

```swift
func generateQRCode(for productId: String, size: CGSize) -> UIImage? {
    let data = productId.data(using: .utf8)
    
    guard let qrFilter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
    qrFilter.setValue(data, forKey: "inputMessage")
    qrFilter.setValue("H", forKey: "inputCorrectionLevel")
    
    guard let qrImage = qrFilter.outputImage else { return nil }
    
    let scaleX = size.width / qrImage.extent.width
    let scaleY = size.height / qrImage.extent.height
    let scaledImage = qrImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
    
    let context = CIContext()
    guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else { return nil }
    
    return UIImage(cgImage: cgImage)
}
```

### 9.2 QR Code Scanning (AVFoundation)

```swift
// CameraPreview.swift (UIViewRepresentable)
struct CameraPreview: UIViewRepresentable {
    @Binding var scannedCode: String?
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        
        let captureSession = AVCaptureSession()
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return view }
        guard let videoInput = try? AVCaptureDeviceInput(device: videoCaptureDevice) else { return view }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)
            metadataOutput.setMetadataObjectsDelegate(context.coordinator, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        }
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        DispatchQueue.global(qos: .userInitiated).async {
            captureSession.startRunning()
        }
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        var parent: CameraPreview
        
        init(_ parent: CameraPreview) {
            self.parent = parent
        }
        
        func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
            if let metadataObject = metadataObjects.first {
                guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
                guard let stringValue = readableObject.stringValue else { return }
                AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
                parent.scannedCode = stringValue
            }
        }
    }
}
```

### 9.3 Real-Time Firestore Listener (Alerts)

```swift
func observeAlerts() -> AsyncStream<[Alert]> {
    AsyncStream { continuation in
        let listener = db.collection("alerts")
            .whereField("state", isEqualTo: "open")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    continuation.finish()
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    continuation.yield([])
                    return
                }
                
                let alerts = documents.compactMap { doc -> Alert? in
                    try? doc.data(as: Alert.self)
                }
                
                continuation.yield(alerts)
            }
        
        continuation.onTermination = { _ in
            listener.remove()
        }
    }
}
```

### 9.4 Speech Recognition (SFSpeechRecognizer)

```swift
func startListening() async throws {
    let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    let request = SFSpeechAudioBufferRecognitionRequest()
    
    let audioEngine = AVAudioEngine()
    let inputNode = audioEngine.inputNode
    let recordingFormat = inputNode.outputFormat(forBus: 0)
    
    inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
        request.append(buffer)
    }
    
    audioEngine.prepare()
    try audioEngine.start()
    
    isListening = true
    
    recognizer?.recognitionTask(with: request) { [weak self] result, error in
        if let result = result {
            self?.transcribedText = result.bestTranscription.formattedString
        }
        
        if error != nil || result?.isFinal == true {
            audioEngine.stop()
            inputNode.removeTap(onBus: 0)
            self?.isListening = false
        }
    }
}
```

### 9.5 Text-to-Speech (AVSpeechSynthesizer)

```swift
func speak(_ text: String, rate: Float = AVSpeechUtteranceDefaultSpeechRate) {
    let utterance = AVSpeechUtterance(string: text)
    utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
    utterance.rate = rate
    
    let synthesizer = AVSpeechSynthesizer()
    synthesizer.speak(utterance)
}
```

---

## 10. Testing Strategy

### 10.1 Manual Testing Checklist (End-to-End)

**Customer Interface:**
- [ ] User can type a repair question
- [ ] Gemini response includes parts list with aisle/bin
- [ ] Only in-stock products are recommended
- [ ] Out-of-stock items are explicitly mentioned with alternatives
- [ ] Conversation is logged to Firestore

**Staff Interface:**
- [ ] Camera preview launches
- [ ] QR code is detected within 500ms
- [ ] Product details display after scan
- [ ] Stock report submits successfully
- [ ] Item locator search returns accurate results

**Owner Interface:**
- [ ] Alert appears within 5 seconds of staff scan
- [ ] "Mark as Ordered" updates alert state
- [ ] Dashboard displays real-time updates
- [ ] Order assistant generates email draft influenced by weather

### 10.2 Simulator vs Device Testing

| Feature | Simulator | Device |
|---------|-----------|--------|
| QR scanning | ❌ (use mock mode) | ✅ |
| Speech recognition | ❌ (no mic access) | ✅ |
| Text-to-speech | ✅ | ✅ |
| Firestore | ✅ | ✅ |
| Gemini API | ✅ | ✅ |

**Recommendation:** Develop and test core features (chat, dashboard, data model) in Simulator. Test QR scanning and voice on a physical device before demo day.

---

## 11. Security and Performance

### 11.1 Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Products: public read, owner write
    match /products/{productId} {
      allow read: if true;
      allow write: if request.auth != null && isOwner();
    }
    
    // Stock reports: authenticated staff write, owner read
    match /stock_reports/{reportId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
    }
    
    // Alerts: owner read/write only
    match /alerts/{alertId} {
      allow read, write: if request.auth != null && isOwner();
    }
    
    // Orders: owner read/write only
    match /orders/{orderId} {
      allow read, write: if request.auth != null && isOwner();
    }
    
    // Conversations: public read for summaries (privacy permitting), write authenticated
    match /conversations/{conversationId} {
      allow read: if true;  // Adjust based on privacy requirements
      allow create: if true;  // Customer interface is public
    }
    
    // Suppliers: owner read/write only
    match /suppliers/{supplierId} {
      allow read, write: if request.auth != null && isOwner();
    }
    
    // Store config: owner read/write only
    match /store_config/{doc} {
      allow read, write: if request.auth != null && isOwner();
    }
    
    function isOwner() {
      // Future: check custom claims or user document with role field
      return true;  // For initial build, all authenticated users are owners
    }
  }
}
```

### 11.2 API Key Security

- **Never commit** `GoogleService-Info.plist` or Gemini API key to public repositories
- Store Gemini API key in `Info.plist` or environment variable
- Use `.gitignore` for sensitive files:

```
# .gitignore
GoogleService-Info.plist
*.xcconfig containing keys
```

### 11.3 Performance Optimization

**Firestore:**
- Index fields used in queries (Firestore will prompt if index needed)
- Limit real-time listeners to active screens only (remove listener on view dismiss)
- Cache product catalog locally to reduce reads

**Gemini API:**
- Stream responses for perceived speed
- Cache weather forecasts (1 hour TTL)
- Implement rate limiting if API quota is a concern

**Images:**
- Use Kingfisher or SDWebImage for automatic caching
- Compress product images before uploading to Firebase Storage (max 500KB)

---

## 12. Open Questions and Future Enhancements

### 12.1 Deferred to Post-Hackathon

- **Multi-store support:** Each store as a separate Firestore subcollection
- **User roles:** Staff vs Owner distinction with custom claims
- **Sales history:** Integrate with actual POS system or manual entry
- **SKU codes:** Add to product model for real supplier integration
- **Push notifications:** Alert owner when critical low-stock reported
- **Analytics:** Track which products are most searched, conversion rates

### 12.2 Stretch Goals (If Time Permits)

- **F15: Visual Part Identification** — Gemini multimodal API for photo-based product matching
- **F16: Staff Knowledge Base** — Owner uploads "how-to" guides, AI surfaces them in staff queries
- **Store map customization** — Owner draws actual store layout instead of grid
- **Offline mode depth** — Full product catalog cached locally, queue all writes

---

## Document Version
- **Version:** 1.0
- **Date:** December 2, 2026
- **Author:** Kiro AI
- **Status:** Final for Implementation
