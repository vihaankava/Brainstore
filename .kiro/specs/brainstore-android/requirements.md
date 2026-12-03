# BrainStore Android Application — Requirements

## 1. Executive Summary

BrainStore is a native Android application that serves as the "business brain" for independent hardware stores. It bridges physical store operations with AI-powered decision support through three integrated interfaces: Customer (project consultation), Staff (inventory reporting and voice assistance), and Owner (business intelligence and ordering).

The application solves a critical problem: independent hardware stores operate with scattered information (sales data in registers, supplier details in email, operational knowledge in the owner's memory), and many use older POS systems that cannot integrate with modern software. BrainStore captures this tribal knowledge, connects it to live inventory through QR codes and mobile scanning, and applies Generative AI to support every stakeholder.

## 2. Product Vision

### 2.1 Core Principle
Every AI response is grounded in the store's actual inventory, locations, prices, and operational history — not general knowledge alone.

### 2.2 Three Interfaces on One Shared Data Layer

| Interface | Primary User | Purpose |
|-----------|--------------|---------|
| **Customer** | Shoppers | AI project consultant that converts a described problem into a parts list (matched to in-stock items), step-by-step repair guidance, and in-store locations |
| **Staff** | Floor employees | Hands-free voice assistant for item location, pricing, and project guidance; QR scanning to report stock conditions (low, overstock, not moving, damaged) |
| **Owner** | Store owner | Business health dashboard with low-stock/overstock alerts, AI-generated order recommendations (using weather and sales history), supplier email drafts, and demand trend analysis |

### 2.3 Design Principles
- **Works with any register:** No dependency on modern POS; stock conditions reported by staff via QR scans
- **Grounded in store data:** Every AI answer draws on actual inventory, not generic advice
- **Generative AI at the core:** Not an add-on feature; AI drives the main experience in all three interfaces
- **Iterative development:** Simplified version of all three interfaces first, then depth from the backlog

## 3. End-to-End User Flow

This scenario demonstrates how the three interfaces work together:

1. **Customer describes project:** "My bathroom faucet is leaking from the handle" → AI generates parts list (cartridge, O-rings, plumber's grease) matched to in-stock items with aisle/bin locations and repair steps

2. **Staff assists:** Uses voice interface: "Where are the faucet cartridges, and how much are they?" → App replies by voice with location and price

3. **Staff reports stock:** While at shelf, scans bin QR code, marks "Low Stock" with current count (2 remaining); elsewhere notices overflowing shelf, scans and marks "Overstock"

4. **System records demand:** Customer conversation logged as demand signal (project type, products recommended, any requested items not carried)

5. **Owner reviews health:** Dashboard shows low-stock alert for cartridges, overstock report, demand trends. Owner asks: "Given my low-stock alerts and next week's weather, what should Monday's order be? Draft the email to my supplier." → AI produces prioritized order list with quantities and reasoning, plus supplier email draft

6. **Owner acts:** Reviews email, marks items as ordered, decides on clearance plan for overstocked item

```
[Customer describes] → [AI grounded response] → [Parts list + guidance + locations]
                            ↓
[Staff QR scan: low/overstock] → [Shared store database] → [Owner dashboard]
                            ↓                                      ↓
                    [Demand signals]                    [Weather + history]
                                                               ↓
                                              [Order plan + supplier email]
```

## 4. Functional Requirements

### 4.1 Shared Data and Foundation (F1)

**F1: Product Catalog**
- Each product record contains: ID, name, category, price, aisle, bin, stock_count, reorder_threshold, supplier_id
- Initial implementation: 10–30 sample items covering common hardware categories (fasteners, plumbing, electrical, tools, paint, seasonal)
- Stored in Firebase Firestore for real-time sync across all interfaces
- Seed data must be representative of actual hardware store inventory for realistic demos

### 4.2 Owner Interface Features

**F2: QR Code Generator**
- Owner selects a product from catalog
- App generates unique QR code containing product ID
- QR code links to product record (name, price, aisle, bin, stock)
- Support two print modes:
  - Single code for immediate printing
  - Sheet of codes for batch printing
- Uses ZXing library for QR generation
- Codes must be scannable by standard QR readers and by the app's ML Kit scanner

**F4: Owner Dashboard — Low-Stock Alerts**
- Display list of products flagged as low stock from staff QR scans
- Each alert shows: product name, current count, reorder threshold, last scan timestamp, staff member who reported
- "Mark as Ordered" action on each alert
- Alert states: open, ordered, resolved
- Real-time updates when staff report new low-stock items

**F7: Conversational Order Assistant**
- Chat interface for owner to ask questions in plain language
- Key capability: "What should I reorder this week?"
  - Gathers low-stock reports from QR scans
  - Considers sales history (simulated for initial version)
  - Integrates weather forecast for coming week
  - Produces prioritized order list with suggested quantities
  - Provides reasoning for each recommendation
  - Drafts supplier order email ready to send
- Must maintain conversation context across multiple turns
- Each recommendation must cite its data sources (which scans, which weather conditions)

**F10: Weather Integration**
- Fetch 7-day forecast for store location
- Use public API (Open-Meteo or similar)
- Weather influences order recommendations:
  - Rain → umbrellas, tarps, waterproofing
  - Snow → salt, shovels, ice melt
  - Heat → fans, garden supplies, cooling products
- Display current weather on owner dashboard

**F11: Overstock and Dead Stock Analysis** (Iteration 3)
- Combines staff "overstock" and "not moving" reports with sales history
- Flags items with no sales in 90 days
- For each flagged item:
  - Estimates cash tied up (stock_count × wholesale_cost)
  - Suggests clearance approach: markdown percentage, bundle with popular item, move to prominent display
- Example: "Drill bit set: 15 units, $180 tied up, no sales in 120 days. Suggest: Bundle with [Popular Drill Model] or 30% markdown"

**F12: Customer Demand Intelligence** (Iteration 3)
- Aggregates demand signals from customer and staff AI conversations
- Each signal captures: project type, products discussed, products requested but not carried
- Trend detection: "5 customers asked about organic pest control this week — store doesn't carry it"
- Suggests new product lines based on accumulated demand
- Helps owner make buying and positioning decisions

**F13: Business Health Summary** (Iteration 3)
- Dashboard home view showing:
  - Low-stock items count
  - Overstock/dead stock count with total cash tied up
  - Outstanding orders
  - Top demand trends
- Owner can ask for plain-language summary by section: "Plumbing is healthy; garden has too much cash tied up in soil that's not moving"

### 4.3 Staff Interface Features

**F3: Inventory Scanner with Stock Status Reporting**
- ML Kit barcode scanning for QR codes
- Camera viewfinder with scan guidance
- After scanning QR, display product details
- Staff selects stock condition:
  - **Low stock:** Current count required (number input)
  - **Overstock:** Shelf overflowing or excess in back room
  - **Not moving:** Item appears untouched or dusty for extended period
  - **Damaged:** Item in poor condition, cannot be sold
  - **Misplaced:** Item in wrong location
- Each report time-stamped and attributed to staff member
- Report writes to Firestore immediately
- Success confirmation feedback

**F6: Item Locator**
- Text search by product name or description
- Returns: product name, price, aisle, bin, current stock
- Search must handle partial matches and common misspellings
- Foundation for voice assistant (F8)

**F8: Staff Voice Assistant** (Iteration 2)
- Hands-free operation: speak request → spoken response + on-screen display
- Uses Android SpeechRecognizer for speech-to-text
- Uses Android Text-to-Speech for responses
- Handles three query types:
  1. Item location: "Where are the faucet cartridges?" → "Aisle 7, bin B, three in stock, priced at $12.99"
  2. Price check: "How much are the half-inch washers?"
  3. Project guidance: "Customer needs to fix a leaking outdoor faucet" → AI-generated parts list and repair steps (same as customer interface but voice output)
- Microphone button for push-to-talk
- Voice responses must be clear, concise, hands-free friendly
- Logged as demand signals for owner intelligence

**F9: Extended Scanner Statuses** (Iteration 2)
- Adds overstock, not moving, damaged, misplaced to F3's low-stock reporting
- Each status has appropriate input fields:
  - Overstock: optional count
  - Not moving: optional days since last sale (if known)
  - Damaged: optional note
  - Misplaced: optional correct location

### 4.4 Customer Interface Features

**F5: AI Project Guide**
- Text chat interface powered by Gemini API
- User describes problem in plain language: "My bathroom faucet is leaking from the handle"
- AI response includes:
  1. **Parts list:** Items matched against store's actual inventory
  2. **Step-by-step guidance:** How to complete the repair
  3. **Item locations:** Aisle and bin for each part
  4. **Stock availability:** Explicitly states if item is out of stock
  5. **Alternatives:** Suggests in-stock alternatives when primary item unavailable
- Multi-turn conversation support (clarifying questions)
- Example clarification: "Is it a compression faucet or a cartridge faucet?" before recommending parts
- Conversation logged to `conversations` collection for demand intelligence
- Must handle common hardware store project types:
  - Plumbing repairs (faucets, drains, toilets)
  - Electrical work (outlets, switches, fixtures)
  - Fasteners and hardware (bolts, screws, anchors)
  - Paint projects (surface prep, primer, finish)
  - Seasonal (winterization, garden setup)

**F14: Digital Store Map** (Iteration 3)
- Simple grid-based store layout
- Highlights location when item is searched
- For multi-item projects, shows efficient path through store (optimize aisle order)
- Tap aisle to see list of items in that aisle
- Owner can configure store layout (number of aisles, special zones)

**F15: Visual Part Identification** (Stretch)
- User photographs unknown or damaged part
- Gemini multimodal model identifies part type
- Matches to product in catalog
- Returns: product name, aisle/bin location, price
- Fallback: If no match, AI describes part and suggests search terms

## 5. Non-Functional Requirements

### 5.1 Performance
- QR scanning must respond within 500ms of scan
- AI responses must stream within 2 seconds of request
- Database writes must complete within 1 second
- Voice recognition latency: under 1 second

### 5.2 Usability
- Staff interface optimized for one-handed use and gloves
- Voice assistant must work in noisy store environment
- QR codes must be scannable from 6-12 inches in typical store lighting
- All text must be readable on 5-6 inch phone screens

### 5.3 Data Integrity
- Stock reports must never be lost (offline queue if no connection)
- All AI recommendations must cite data sources for owner verification
- Conversation logs must preserve privacy (no PII unless explicitly provided)

### 5.4 Compatibility
- Target Android API level 26+ (Android 8.0 Oreo and above)
- Support for devices without Google Play Services (use ML Kit bundled model)
- Graceful degradation if voice or camera unavailable

### 5.5 Security
- Firebase security rules: staff can write to stock_reports, owner can read all data, customers can only read products
- No authentication required for customer interface (public kiosk mode)
- Staff and owner interfaces require authentication (Firebase Auth)

## 6. Technical Architecture

### 6.1 Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Language & UI** | Kotlin + Jetpack Compose | Native Android, declarative UI, modern Android development |
| **Database** | Firebase Firestore | Real-time NoSQL, automatic sync, offline support |
| **File Storage** | Firebase Storage | Product images, part photos for identification |
| **Generative AI** | Gemini API (Google AI SDK for Android) | Project guidance, order planning, email drafting, summaries |
| **QR Scanning** | ML Kit Barcode Scanning | On-device QR code reading |
| **QR Generation** | ZXing Android Embedded | QR code creation for printing |
| **Voice Input** | Android SpeechRecognizer | Speech-to-text |
| **Voice Output** | Android TextToSpeech | Text-to-speech |
| **Networking** | Retrofit + OkHttp | Weather API calls |
| **Image Loading** | Coil | Async image loading in Compose |
| **Dependency Injection** | Hilt | Service and repository injection |

### 6.2 Data Model

**Firestore Collections:**

```
products/
  {product_id}:
    - name: String
    - category: String
    - price: Double
    - aisle: String
    - bin: String
    - stock_count: Int
    - reorder_threshold: Int
    - supplier_id: String
    - image_url: String (optional)

stock_reports/
  {report_id}:
    - product_id: String
    - status: String (low, overstock, not_moving, damaged, misplaced)
    - count: Int (optional)
    - notes: String (optional)
    - reported_by: String
    - timestamp: Timestamp

alerts/
  {alert_id}:
    - product_id: String
    - type: String (low_stock, overstock, dead_stock)
    - priority: String (high, medium, low)
    - state: String (open, ordered, resolved)
    - created_at: Timestamp
    - resolved_at: Timestamp (optional)

orders/
  {order_id}:
    - supplier_id: String
    - items: Array<{product_id, quantity}>
    - email_draft: String
    - state: String (draft, sent, received)
    - created_at: Timestamp

conversations/
  {conversation_id}:
    - interface: String (customer, staff)
    - messages: Array<{role, content, timestamp}>
    - summary: String
    - project_type: String
    - products_recommended: Array<product_id>
    - products_requested_not_carried: Array<String>
    - timestamp: Timestamp

suppliers/
  {supplier_id}:
    - name: String
    - contact_email: String
    - contact_phone: String (optional)
```

### 6.3 AI Prompt Design

**Grounding Strategy:**
Before each Gemini API call, the app retrieves relevant Firestore data and injects it into the prompt:

```
You are BrainStore, an AI assistant for [Store Name] hardware store.

CURRENT INVENTORY (in stock today):
- [Product 1]: $[price], Aisle [X], Bin [Y], [count] in stock
- [Product 2]: ...

USER REQUEST: [user's question or problem description]

INSTRUCTIONS:
- Recommend ONLY products from the CURRENT INVENTORY list above
- Include aisle and bin for each recommended item
- If a needed item is not in stock, explicitly say so and suggest an in-stock alternative if one exists
- Provide step-by-step guidance for the repair or project
```

For order assistant:
```
CONTEXT:
- Low stock reports: [list of products with counts]
- Weather forecast: [7-day forecast]
- Recent sales: [simulated data or historical patterns]

Generate a prioritized order list with quantities and reasoning, then draft a supplier email.
```

### 6.4 Project Structure

```
app/
├── data/
│   ├── model/              (Product, StockReport, Alert, Order, Conversation)
│   ├── repository/         (ProductRepository, StockReportRepository, etc.)
│   └── local/              (Offline queue for stock reports)
├── domain/
│   ├── usecase/            (ScanQRUseCase, GenerateOrderUseCase, etc.)
│   └── ai/                 (GeminiService, PromptBuilder)
├── ui/
│   ├── customer/           (ProjectGuideScreen, ChatUI)
│   ├── staff/              (ScannerScreen, VoiceAssistantScreen, ItemLocatorScreen)
│   ├── owner/              (DashboardScreen, OrderAssistantScreen, AlertsScreen)
│   ├── common/             (Navigation, theme, shared components)
│   └── MainScreen.kt       (Interface selector: Customer | Staff | Owner)
├── util/
│   ├── QRGenerator.kt
│   ├── VoiceManager.kt
│   └── WeatherService.kt
└── BrainStoreApplication.kt
```

## 7. Feature Prioritization (Iterations)

### Iteration 1 (Core End-to-End)
**Goal:** Demonstrate the complete flow from customer query → staff scan → owner alert → order

- F1: Product Catalog (seed data)
- F2: QR Generator
- F3: Inventory Scanner (low stock only)
- F4: Owner Dashboard (low-stock alerts)
- F5: AI Project Guide (text chat)
- F6: Item Locator (text search)

**Deliverable:** Working app with all three interfaces, grounded AI responses, QR scanning, and owner alerts

### Iteration 2 (Voice and Rich Data)
**Goal:** Add hands-free operation and weather-driven intelligence

- F7: Conversational Order Assistant (with email draft)
- F8: Staff Voice Assistant
- F9: Extended Scanner Statuses (overstock, not moving, damaged, misplaced)
- F10: Weather Integration

**Deliverable:** Voice-first staff experience, AI-generated orders with weather context

### Iteration 3 (Business Intelligence)
**Goal:** Complete owner intelligence and customer navigation

- F11: Overstock and Dead Stock Analysis
- F12: Customer Demand Intelligence
- F13: Business Health Summary
- F14: Digital Store Map

**Deliverable:** Full business intelligence suite, visual store navigation

### Stretch Goals
- F15: Visual Part Identification (multimodal Gemini)
- F16: Staff Knowledge Base (tribal knowledge capture)

## 8. Success Criteria

### 8.1 Functional Success
- [ ] Customer can describe a problem and receive a parts list matched to in-stock items with locations
- [ ] Staff can scan a QR code and report stock status in under 10 seconds
- [ ] Owner sees low-stock alerts within 5 seconds of staff scan
- [ ] Owner can generate a supplier order email draft through conversation with AI
- [ ] All AI responses cite the store's actual inventory

### 8.2 Demo Success
- [ ] 3-minute end-to-end scenario from section 3 runs without technical issues
- [ ] QR codes are readable in demo lighting conditions
- [ ] Voice assistant responds clearly in demo environment
- [ ] AI recommendations are relevant and grounded in demo inventory

### 8.3 Judging Success
- [ ] Can clearly articulate value vs. general-purpose LLM (ChatGPT)
- [ ] Physical-to-digital bridge (QR, camera, voice) is visually demonstrated
- [ ] Contextual grounding is evident in every AI response
- [ ] Workflow automation (order email generation) is complete, not advisory

## 9. Assumptions and Dependencies

### 9.1 Assumptions
- Store owner can configure initial product catalog (name, price, aisle, bin)
- Staff have Android devices (phone or tablet) for scanning
- Store has Wi-Fi or cellular connectivity (offline queue for temporary outages)
- Gemini API quota sufficient for demo and testing (rate limits)
- Weather API has free tier adequate for development

### 9.2 External Dependencies
- **Firebase:** Account created, project configured, Firestore and Storage enabled
- **Gemini API:** API key obtained from Google AI Studio or Firebase AI Logic SDK configured
- **Weather API:** API key for Open-Meteo or similar service
- **Android SDK:** API level 26+ (Oreo) for development and testing

### 9.3 Out of Scope (Explicitly Not Included)
- Multi-store support (single store only)
- POS system integration
- Payment processing
- E-commerce/online ordering
- Advanced analytics dashboards
- Multi-language support (English only for initial version)
- iOS version
- Web version
- Barcode scanning for retail UPC codes (QR codes only)

## 10. Risks and Mitigations

| Risk | Impact | Mitigation |
|------|--------|-----------|
| Gemini API rate limits exceeded during demo | High | Implement response caching; use mock responses as fallback |
| QR codes don't scan reliably in store lighting | High | Test in multiple lighting conditions; provide manual entry fallback |
| Voice recognition fails in noisy environment | Medium | Show text interface as alternative; use push-to-talk with noise cancellation |
| Firebase quota exceeded during development | Medium | Use emulator for testing; monitor usage |
| Weather API downtime | Low | Cache last forecast; show "weather unavailable" in order reasoning |
| Seed data not representative | Medium | Interview store owner or use public hardware store catalogs as reference |

## 11. Open Questions

1. **Authentication:** Should customer interface be truly public (no login), or should stores require an access code?
2. **Offline mode depth:** Should the app cache entire product catalog for offline use, or only queue stock reports?
3. **Multi-supplier handling:** Should order assistant handle multiple suppliers, or assume single supplier for initial version?
4. **Conversation privacy:** Should customer conversations be anonymized, or can stores opt into full logging?
5. **Store layout configuration:** Should owner draw the store map, or use a predefined grid?

---

## Document Version
- **Version:** 1.0
- **Date:** December 2, 2026
- **Author:** Kiro AI
- **Status:** Draft for Review
