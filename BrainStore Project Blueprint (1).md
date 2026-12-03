# BrainStore — Project Blueprint

*A Generative AI operating system for independent hardware stores*

---

## 1. Business Overview

An independent hardware store must manage four core areas.

### 1.1 Inventory and Supply Chain
- **Inventory** is everything the store holds on its shelves and in the back room for sale: fasteners, plumbing parts, tools, paint, seasonal goods.
- Inventory is capital on a shelf. Overstock ties up cash; understock loses the sale.
- **Inventory management** tracks the current state (what is on hand, where it is).
- **Inventory prediction** forecasts what customers will need next, using:
  - Point of Sale (POS) sales history
  - Seasonal demand (garden hoses in spring, salt and shovels in winter)
  - Local knowledge (for example, older homes in the area requiring specialized hardware)
- **Dead stock** (items that do not sell) is marked down or cleared to recover cash and free shelf space.
- **Cooperatives** (for example, retailer-owned co-ops such as Ace Hardware) pool the buying power of thousands of independent stores. The co-op handles distribution and vendor contracts so a small store can buy at near big-box wholesale prices. Profits are often returned to member owners.

### 1.2 Pricing
- **Markup:** Wholesale cost plus a percentage to cover rent, utilities, and wages.
- **Destination items** (well-known branded products) carry low markup to stay competitive.
- **Convenience items** (a single specialized washer needed immediately) carry higher markup.
- **Loss leaders** (for example, low-priced potting soil) draw customers in; profit comes from related purchases.

### 1.3 Customer Experience and Expertise
- The local store sells advice as much as product. Staff diagnose the customer's problem and identify the exact fix.
- Expertise builds loyalty and keeps customers from ordering online.

### 1.4 Operations and Logistics
- POS systems, physical layout for thousands of small items, delivery of bulky goods, and staff scheduling.
- Much operational knowledge exists only in the owner's head ("tribal knowledge").

### 1.5 Market Positioning
- Competing alongside big-box retailers requires a clear choice: neighborhood generalist or specialist (paint, plumbing, garden).

---

## 2. The Product Vision

**BrainStore** is the "business brain" of a hardware store. It captures the owner's tribal knowledge, connects the physical store to live data, and applies Generative AI to support every person in the store.

BrainStore provides three interfaces on a shared data layer:

| Interface | User | Purpose |
|---|---|---|
| **Customer** | Shoppers | AI project consultant: describes a repair, receives a parts list, guidance, and in-store locations |
| **Staff** | Floor employees | Hands-free voice assistant for item location, pricing, and project guidance; QR scanning for stock status |
| **Owner** | Store owner | Inventory alerts, AI-generated ordering, and business performance tracking |

**Development approach:** Build a simplified version of all three interfaces first, then add features iteratively as time permits.

---

## 3. Feature Set

### 3.1 QR Generator (Owner)
- Owner selects a product; the app generates a unique QR code tied to that item's record (name, price, aisle, bin, stock).
- Codes are printed and attached to shelves or bins.
- Works with any store regardless of the age of its register system.

### 3.2 Inventory Scanner (Staff)
- Staff scans a bin's QR code with the phone camera.
- Staff enters the current count or a status such as "Low Stock."
- The update writes to the shared database and feeds the Owner Dashboard.

### 3.3 AI Project Guide (Customer and Staff)
- User describes a problem in plain language (for example, "My bathroom faucet is leaking from the handle").
- Generative AI produces a parts list matched against the store's **actual inventory**, step-by-step guidance, and the location of each item.
- Includes a **Digital Store Map**: searching for an item returns aisle and bin, with a highlighted store layout.
- **Staff voice mode:** Staff speak the customer's need; the app replies with location, price, and guidance.
- **Visual Part Identification (stretch):** Photograph an unknown or damaged part; the AI identifies it and links it to the matching product.

### 3.4 Conversational Order Assistant (Owner)
- Owner Dashboard lists low-stock alerts with a "Mark as Ordered" action.
- Owner converses with the assistant in plain language, for example: *"Based on my low-stock alerts and next week's weather, what should Monday's order list be? Draft the email to my supplier."*
- The AI:
  1. Analyzes low-stock data from QR scans
  2. Cross-references weather forecasts and sales history
  3. Generates a prioritized procurement plan
  4. Drafts supplier order emails
  5. Summarizes business health on request

---

## 4. Technical Stack (Android)

| Layer | Technology | Role |
|---|---|---|
| Language and UI | **Kotlin + Jetpack Compose** | Native Android app with three interface screens |
| Database | **Firebase Firestore** | Real-time NoSQL store for products, locations, stock, and alerts |
| File storage | **Firebase Storage** | Product and part images for visual identification |
| Generative AI | **Gemini API (Google AI SDK for Android)** | Project guidance, order planning, email drafting, business analysis |
| QR scanning and vision | **ML Kit** | On-device barcode/QR scanning and image labeling |
| QR generation | **ZXing** | Creates printable QR codes per product |
| Networking | **Retrofit** | Calls to weather and other external APIs |
| Image loading | **Coil** | Fast loading of product images in the UI |
| Voice input | **Android SpeechRecognizer** | Speech-to-text for staff queries |
| Voice output | **Android Text-to-Speech** | Spoken responses to staff |

*Alternative LLM: OpenAI API, if preferred for conversational logic.*

---

## 5. Daily Sprint Plan

Each day is a self-contained sprint with a working outcome.

| Day | Sprint | Deliverable |
|---|---|---|
| **1** | Foundation and Research | Brief interview with a store owner or review of POS feedback; sample dataset of 10–30 products (name, price, aisle, bin, stock); three placeholder screens (Customer, Staff, Owner); Firebase project set up |
| **2** | Staff Interface: QR and Scanner | ZXing QR generation per product; ML Kit scanning; scan updates stock in Firestore; basic item location lookup |
| **3** | Customer Interface: AI Project Guide | Gemini integration; problem description returns a parts list grounded in store inventory, with aisle and bin locations |
| **4** | Owner Interface: Order Assistant | Owner Dashboard with low-stock alerts; AI-generated order recommendations using weather data; drafted supplier email |
| **5** | Audio Layer | Speech-to-text and text-to-speech for hands-free staff queries on location, price, and guidance |
| **6** | Integration and Polish | All three interfaces on one real-time database; end-to-end test: customer request → staff scan → owner alert and order |
| **7** | Pitch and Demo | Demo video and presentation built around the end-to-end story |

**Stretch goals (if time permits):** Visual Part Identification, business-health summaries, highlighted store map.

---

## 6. Judging Strategy

**Anticipated question:** *"ChatGPT could do all of this. What is your application's value addition?"*

**Answer:** A general LLM is a generalist; BrainStore is a specialist integrated into a physical store.

1. **Contextual Integration**
   A general LLM does not know what is on the shelf in Aisle 4. BrainStore grounds every AI response in the store's live inventory, locations, and prices.

2. **Physical-to-Digital Bridge**
   A general LLM cannot scan a bin or see the part in a customer's hand. BrainStore uses the phone's camera, QR codes, and microphone to bring the physical store into the AI's context.

3. **Workflow Automation**
   A general LLM explains how to write an order email. BrainStore generates it from real-time low-stock alerts and forecasts, ready for the owner to send. It executes a business process rather than offering advice.

**Summary line:** *A general LLM is a textbook; BrainStore is an employee.*
