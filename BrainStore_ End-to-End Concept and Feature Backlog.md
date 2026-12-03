# BrainStore: End-to-End Concept and Feature Backlog

*A Generative AI operating system for independent hardware stores, built on Android*

## 1\. Background: How an Independent Hardware Store Operates

An independent hardware store runs on five connected areas of the business. BrainStore is designed around them, so they are summarized here first.

### 1.1 Inventory and Supply Chain

Inventory is everything the store holds on its shelves and in its back room for sale: fasteners, plumbing parts, electrical supplies, tools, paint, and seasonal goods. A typical store carries thousands of small, distinct items, which makes inventory the hardest area to manage. Inventory is also capital sitting on a shelf. When the store buys too much of an item that does not sell, cash is tied up in that product. When it buys too little, a customer leaves without the part they came for.

Inventory work divides into two activities. Inventory management covers the present: what is on hand and where it is located. Inventory prediction covers the future: what customers will need in the coming weeks. Store owners base their predictions on sales history from the register, seasonal patterns (garden hoses in spring, salt and shovels in winter), and local knowledge, such as the age and style of homes in the neighborhood.

Items that stop selling are called dead stock. Owners typically mark them down or move them to clearance to recover some cash and free the shelf space for products that sell.

Many independent stores buy through retailer-owned cooperatives, such as Ace Hardware. A cooperative works like a wholesale club for store owners rather than shoppers. By ordering together, thousands of independent stores obtain pricing close to what national chains pay, while the cooperative handles distribution and vendor contracts. Because the cooperative is member-owned, profits are often returned to the store owners.

### 1.2 Pricing

Stores price most items with a markup: the wholesale cost plus a percentage that covers rent, utilities, and wages. Markup is not uniform. Destination items, such as well-known power tool brands whose prices customers already know, carry a low markup so the store stays competitive. Convenience items, such as a single specialized washer needed to fix a leak today, carry a higher markup because the customer values not having to drive elsewhere. Stores also use loss leaders: popular items, such as potting soil, priced very low to bring customers in, with profit coming from the related items they buy on the same trip.

### 1.3 Customer Experience and Expertise

A local hardware store sells advice as much as product. When a customer arrives with a broken fitting and a description of the problem, staff help diagnose it and find the exact fix. This expertise builds loyalty and gives customers a reason to shop locally instead of ordering online.

### 1.4 Operations and Logistics

Operations include the point of sale (POS) system, a physical layout that keeps thousands of small items findable, delivery of bulky goods such as lumber, and staff scheduling. Much of this operational knowledge exists only in the owner's head, including where obscure parts are kept, which supplier to call, and what sold last winter. This "tribal knowledge" is difficult to hand over to staff.

### 1.5 Market Positioning

An independent store competes alongside large home-improvement chains. It must decide whether to serve the neighborhood as a generalist or to specialize in a category such as paint, plumbing, or garden supplies.

## 2\. The Problem

Owners of independent hardware stores hold most of the information needed to run the business, but it is scattered. Sales data sits in the register, supplier details sit in email, and the most valuable knowledge sits in the owner's memory. Many stores also run older registers that cannot share data with modern software. As a result, owners tend to react to problems, such as an empty shelf or a pile of unsold stock, instead of anticipating them, and staff depend on the owner for answers they could otherwise find themselves.

## 3\. The Product Vision

BrainStore is the "business brain" of a hardware store. It captures the store's knowledge in one place, connects the physical store to that knowledge through QR codes, the phone camera, and voice, and uses Generative AI to turn the data into guidance and action for everyone in the store.

BrainStore provides three interfaces on one shared data layer.

<table data-table-id="9c41160aa7d64e59-83e" style="min-width: 75px;"><colgroup><col style="min-width: 25px;"><col style="min-width: 25px;"><col style="min-width: 25px;"></colgroup><tbody><tr><th colspan="1" rowspan="1"><p>Interface</p></th><th colspan="1" rowspan="1"><p>Primary user</p></th><th colspan="1" rowspan="1"><p>Role in the store</p></th></tr><tr><td colspan="1" rowspan="1"><p>Customer</p></td><td colspan="1" rowspan="1"><p>Shoppers</p></td><td colspan="1" rowspan="1"><p>AI project consultant that turns a described problem into a parts list, step-by-step guidance, and in-store locations</p></td></tr><tr><td colspan="1" rowspan="1"><p>Staff</p></td><td colspan="1" rowspan="1"><p>Floor employees</p></td><td colspan="1" rowspan="1"><p>Hands-free voice assistant for locations, prices, and project guidance, plus QR scanning to report stock conditions</p></td></tr><tr><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>Store owner</p></td><td colspan="1" rowspan="1"><p>Business health view covering low stock, overstock, dead stock, AI-generated ordering, and customer demand trends</p></td></tr></tbody></table>

The staff act as the eyes and ears of the store on the floor. The owner interface acts as the brain in the office, combining what staff report with sales history, weather, and customer conversations to show how the business is doing and what to do next.

### 3.1 Design Principles

-   **Works with any register.** BrainStore does not depend on a modern POS. Stock conditions are reported by staff through QR scans, so the app works in stores with older equipment.
    
-   **Grounded in the store's own data.** Every AI answer draws on the store's actual inventory, locations, prices, and history rather than general knowledge alone.
    
-   **Generative AI at the core.** Generative AI drives the main experience in all three interfaces rather than serving as an add-on.
    
-   **Built iteratively.** The first iteration delivers a simplified version of all three interfaces. Additional features are taken from the backlog as time permits.
    

## 4\. End-to-End Flow

The following scenario shows how the three interfaces work together.

1.  **The customer describes a project.** A customer opens the Customer interface and types or says, "My bathroom faucet is leaking from the handle." The AI asks a clarifying question if needed, then generates a parts list (for example, a replacement cartridge, O-rings, and plumber's grease) matched to products the store actually carries, with the aisle and bin of each item and short repair guidance.
    
2.  **The staff member assists.** If the customer needs help, a staff member uses the Staff interface hands-free: "Where are the faucet cartridges, and how much are they?" The app answers by voice with the location and price. The staff member can also describe the customer's situation and receive guidance on the right fix.
    
3.  **The staff member reports stock conditions.** While at the shelf, the staff member notices only two cartridges remain. They scan the bin's QR code and mark it as low stock with the current count. Elsewhere in the aisle they notice a shelf overflowing with an item that has not moved, scan its QR code, and mark it as overstock.
    
4.  **The system records demand signals.** The customer's conversation is logged as a demand signal: a faucet repair project, the products recommended, and any product the customer asked for that the store does not carry.
    
5.  **The owner reviews business health.** On the Owner interface, the owner sees the low-stock alert for faucet cartridges, the overstock report, and a summary of demand trends. The owner asks, "Given my low-stock alerts and next week's weather, what should Monday's order be? Draft the email to my supplier." The AI produces a prioritized order list and a draft supplier email. For the overstocked item, it suggests a clearance approach, such as a bundle or a specific discount.
    
6.  **The owner acts.** The owner reviews and sends the email, marks the items as ordered, and decides on the clearance plan.
    

```mermaid
flowchart LR
    C["Customer describes project"] --> AI["BrainStore AI"]
    AI --> L["Parts list, guidance, aisle and bin"]
    S["Staff voice query"] --> AI
    Q["Staff QR scan: low stock or overstock"] --> DB["Shared store data"]
    AI --> DS["Demand signals"]
    DS --> DB
    DB --> O["Owner business health view"]
    W["Weather and sales history"] --> O
    O --> P["Order plan and supplier email"]
    O --> X["Clearance plan for slow stock"]
    O --> T["Demand trends and new product ideas"]
```

## 5\. Feature Descriptions

### 5.1 QR Generator (Owner)

The owner selects a product from the catalog and the app generates a unique QR code tied to that product's record: name, price, aisle, bin, and current stock. Codes can be printed singly or as a sheet and attached to shelves or bins. This is the foundation that lets BrainStore work in stores with older registers.

### 5.2 Inventory Scanner with Stock Status Reporting (Staff)

A staff member scans a bin's QR code with the phone camera. The app shows the product and lets the staff member record its condition:

-   **Low stock,** with the current count
    
-   **Overstock,** when a shelf is overflowing or the back room holds more than the shelf can display
    
-   **Not moving,** when an item looks untouched or dusty for a long period
    
-   **Damaged or misplaced,** when an item is in poor condition or in the wrong location
    

Each report is time-stamped and written to the shared database, where it feeds the Owner interface. Staff reports capture what sales data alone cannot show, such as stock hidden behind other items or damaged goods that cannot be sold.

### 5.3 Digital Store Map and Item Locator (Staff and Customer)

Each product record carries its aisle and bin. Searching for an item by name or description returns its location, and the app shows a simple store layout with the location highlighted. For a multi-item project, the app orders the items into an efficient path through the store.

### 5.4 AI Project Guide (Customer)

A customer describes a problem or project in plain language. Generative AI produces three things: a parts list matched against the store's current inventory, short step-by-step guidance for the repair, and the location of each item. When the store is out of a needed item, the guide says so and suggests an in-stock alternative where one exists. Every conversation is also recorded as a demand signal (see 5.8).

### 5.5 Staff Voice Assistant (Staff)

The staff interface is voice-first so employees can keep their hands free while helping customers. A staff member speaks a request, such as an item name, a price check, or a description of what a customer is trying to do. The app replies by voice and on screen with the location, price, and guidance on the right fix. This lets less experienced staff answer questions that would otherwise require the owner.

### 5.6 Conversational Order Assistant (Owner)

The Owner interface includes a chat assistant that works from the store's live data. The owner can ask questions in plain language, such as "What should I reorder this week?" The assistant:

1.  Gathers low-stock reports from QR scans
    
2.  Considers sales history and the weather forecast for the coming week
    
3.  Produces a prioritized order list with suggested quantities and the reasoning behind them
    
4.  Drafts the supplier order email for the owner to review and send
    

Each alert includes a "Mark as Ordered" action so the owner can track what has been handled.

### 5.7 Overstock and Dead Stock Analysis (Owner)

The assistant combines staff overstock and "not moving" reports with sales history to identify slow-moving products. For example, it can flag items with no sales in 90 days. For each flagged product, it estimates the cash tied up and suggests a clearance approach: a markdown percentage, a bundle with a related item that sells well (for example, a drill bit set paired with a popular drill), or a move to a more visible display. This addresses the second half of inventory health: avoiding frozen cash as well as empty shelves.

### 5.8 Customer Demand Intelligence (Owner)

Every customer conversation with the AI Project Guide, and every staff request through the voice assistant, is summarized into a structured demand signal: the project type, the products discussed, and any product requested that the store does not carry. Over time these signals accumulate into a view of what the neighborhood needs. The assistant reports trends to the owner, for example: "Five customers asked about organic pest control this week, and the store does not carry it. Consider adding a product line." Demand intelligence turns everyday conversations into input for buying and positioning decisions.

### 5.9 Business Health Summary (Owner)

The Owner interface opens on a summary of the business: low-stock items, overstock and dead stock with the cash tied up, outstanding orders, and demand trends. The owner can ask the assistant for a plain-language summary by store section, for example: "Plumbing is healthy; garden has too much cash tied up in soil that is not moving."

### 5.10 Visual Part Identification (Staff and Customer)

A customer often brings in a worn or broken part without knowing its name. The staff member or customer photographs it, and a multimodal Generative AI model identifies the part, matches it to a product in the store's catalog, and shows its location.

## 6\. Feature Backlog

All features are tracked as a single backlog. The first iteration delivers a simplified version of all three interfaces so the end-to-end story can be demonstrated. Later iterations add depth in priority order as time permits.

Feature backlog, grouped by iteration.

<table data-table-id="97a7fcfd24f4e7d-83f" style="min-width: 125px;"><colgroup><col style="min-width: 25px;"><col style="min-width: 25px;"><col style="min-width: 25px;"><col style="min-width: 25px;"><col style="min-width: 25px;"></colgroup><tbody><tr><th colspan="1" rowspan="1"><p>ID</p></th><th colspan="1" rowspan="1"><p>Feature</p></th><th colspan="1" rowspan="1"><p>Interface</p></th><th colspan="1" rowspan="1"><p>Iteration</p></th><th colspan="1" rowspan="1"><p>Notes</p></th></tr><tr><td colspan="1" rowspan="1"><p>F1</p></td><td colspan="1" rowspan="1"><p>Product catalog with price, aisle, bin, and stock (10–30 sample items)</p></td><td colspan="1" rowspan="1"><p>Shared</p></td><td colspan="1" rowspan="1"><p>1</p></td><td colspan="1" rowspan="1"><p>Seed data for every other feature</p></td></tr><tr><td colspan="1" rowspan="1"><p>F2</p></td><td colspan="1" rowspan="1"><p>QR Generator</p></td><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>1</p></td><td colspan="1" rowspan="1"><p>One printable code per product</p></td></tr><tr><td colspan="1" rowspan="1"><p>F3</p></td><td colspan="1" rowspan="1"><p>Inventory Scanner: low stock with count</p></td><td colspan="1" rowspan="1"><p>Staff</p></td><td colspan="1" rowspan="1"><p>1</p></td><td colspan="1" rowspan="1"><p>Core input for owner alerts</p></td></tr><tr><td colspan="1" rowspan="1"><p>F4</p></td><td colspan="1" rowspan="1"><p>Owner dashboard: low-stock alert list with "Mark as Ordered"</p></td><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>1</p></td><td colspan="1" rowspan="1"><p>Closes the loop from scan to action</p></td></tr><tr><td colspan="1" rowspan="1"><p>F5</p></td><td colspan="1" rowspan="1"><p>AI Project Guide: text chat grounded in store inventory</p></td><td colspan="1" rowspan="1"><p>Customer</p></td><td colspan="1" rowspan="1"><p>1</p></td><td colspan="1" rowspan="1"><p>Parts list, guidance, and locations</p></td></tr><tr><td colspan="1" rowspan="1"><p>F6</p></td><td colspan="1" rowspan="1"><p>Item Locator: text search returning aisle and bin</p></td><td colspan="1" rowspan="1"><p>Staff</p></td><td colspan="1" rowspan="1"><p>1</p></td><td colspan="1" rowspan="1"><p>Basis for the voice assistant</p></td></tr><tr><td colspan="1" rowspan="1"><p>F7</p></td><td colspan="1" rowspan="1"><p>Conversational Order Assistant: order list and supplier email draft</p></td><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>2</p></td><td colspan="1" rowspan="1"><p>Primary Generative AI feature for the owner</p></td></tr><tr><td colspan="1" rowspan="1"><p>F8</p></td><td colspan="1" rowspan="1"><p>Staff Voice Assistant: speech in, speech out</p></td><td colspan="1" rowspan="1"><p>Staff</p></td><td colspan="1" rowspan="1"><p>2</p></td><td colspan="1" rowspan="1"><p>Location, price, and guidance hands-free</p></td></tr><tr><td colspan="1" rowspan="1"><p>F9</p></td><td colspan="1" rowspan="1"><p>Scanner statuses: overstock, not moving, damaged, misplaced</p></td><td colspan="1" rowspan="1"><p>Staff</p></td><td colspan="1" rowspan="1"><p>2</p></td><td colspan="1" rowspan="1"><p>Extends F3</p></td></tr><tr><td colspan="1" rowspan="1"><p>F10</p></td><td colspan="1" rowspan="1"><p>Weather input to order recommendations</p></td><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>2</p></td><td colspan="1" rowspan="1"><p>Extends F7</p></td></tr><tr><td colspan="1" rowspan="1"><p>F11</p></td><td colspan="1" rowspan="1"><p>Overstock and Dead Stock Analysis with clearance suggestions</p></td><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>3</p></td><td colspan="1" rowspan="1"><p>Uses F9 and sales history</p></td></tr><tr><td colspan="1" rowspan="1"><p>F12</p></td><td colspan="1" rowspan="1"><p>Customer Demand Intelligence</p></td><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>3</p></td><td colspan="1" rowspan="1"><p>Uses logged conversations from F5 and F8</p></td></tr><tr><td colspan="1" rowspan="1"><p>F13</p></td><td colspan="1" rowspan="1"><p>Business Health Summary by store section</p></td><td colspan="1" rowspan="1"><p>Owner</p></td><td colspan="1" rowspan="1"><p>3</p></td><td colspan="1" rowspan="1"><p>Combines F4, F11, and F12</p></td></tr><tr><td colspan="1" rowspan="1"><p>F14</p></td><td colspan="1" rowspan="1"><p>Store map with highlighted location and multi-item path</p></td><td colspan="1" rowspan="1"><p>Staff and Customer</p></td><td colspan="1" rowspan="1"><p>3</p></td><td colspan="1" rowspan="1"><p>Extends F6</p></td></tr><tr><td colspan="1" rowspan="1"><p>F15</p></td><td colspan="1" rowspan="1"><p>Visual Part Identification from a photo</p></td><td colspan="1" rowspan="1"><p>Staff and Customer</p></td><td colspan="1" rowspan="1"><p>Stretch</p></td><td colspan="1" rowspan="1"><p>Multimodal model</p></td></tr><tr><td colspan="1" rowspan="1"><p>F16</p></td><td colspan="1" rowspan="1"><p>Staff knowledge base capturing the owner's "how-to" knowledge</p></td><td colspan="1" rowspan="1"><p>Staff</p></td><td colspan="1" rowspan="1"><p>Stretch</p></td><td colspan="1" rowspan="1"><p>Addresses tribal knowledge directly</p></td></tr></tbody></table>

## 7\. Technical Architecture (Android)

BrainStore is a native Android app. Firebase provides the backend so no separate server is needed during the hackathon.

Technology stack by layer.

<table data-table-id="2e2e17d8fe5849b9-840" style="min-width: 75px;"><colgroup><col style="min-width: 25px;"><col style="min-width: 25px;"><col style="min-width: 25px;"></colgroup><tbody><tr><th colspan="1" rowspan="1"><p>Layer</p></th><th colspan="1" rowspan="1"><p>Technology</p></th><th colspan="1" rowspan="1"><p>Role in BrainStore</p></th></tr><tr><td colspan="1" rowspan="1"><p>Language and UI</p></td><td colspan="1" rowspan="1"><p>Kotlin with Jetpack Compose</p></td><td colspan="1" rowspan="1"><p>Native app with Customer, Staff, and Owner screens</p></td></tr><tr><td colspan="1" rowspan="1"><p>Database</p></td><td colspan="1" rowspan="1"><p>Firebase Firestore</p></td><td colspan="1" rowspan="1"><p>Real-time store for products, locations, stock reports, alerts, orders, and demand signals</p></td></tr><tr><td colspan="1" rowspan="1"><p>File storage</p></td><td colspan="1" rowspan="1"><p>Firebase Storage</p></td><td colspan="1" rowspan="1"><p>Product images and photos for part identification</p></td></tr><tr><td colspan="1" rowspan="1"><p>Generative AI</p></td><td colspan="1" rowspan="1"><p>Gemini API, through the Firebase AI Logic SDK</p></td><td colspan="1" rowspan="1"><p>Project guidance, order planning, email drafting, clearance suggestions, demand summaries, and photo-based identification</p></td></tr><tr><td colspan="1" rowspan="1"><p>QR scanning</p></td><td colspan="1" rowspan="1"><p>ML Kit Barcode Scanning</p></td><td colspan="1" rowspan="1"><p>On-device reading of QR codes with the camera</p></td></tr><tr><td colspan="1" rowspan="1"><p>QR generation</p></td><td colspan="1" rowspan="1"><p>ZXing</p></td><td colspan="1" rowspan="1"><p>Creating printable QR codes per product</p></td></tr><tr><td colspan="1" rowspan="1"><p>Voice input</p></td><td colspan="1" rowspan="1"><p>Android SpeechRecognizer</p></td><td colspan="1" rowspan="1"><p>Speech-to-text for staff requests</p></td></tr><tr><td colspan="1" rowspan="1"><p>Voice output</p></td><td colspan="1" rowspan="1"><p>Android Text-to-Speech</p></td><td colspan="1" rowspan="1"><p>Spoken answers to staff</p></td></tr><tr><td colspan="1" rowspan="1"><p>Networking</p></td><td colspan="1" rowspan="1"><p>Retrofit</p></td><td colspan="1" rowspan="1"><p>Calls to the weather API and other external services</p></td></tr><tr><td colspan="1" rowspan="1"><p>Image loading</p></td><td colspan="1" rowspan="1"><p>Coil</p></td><td colspan="1" rowspan="1"><p>Loading product images into the UI</p></td></tr><tr><td colspan="1" rowspan="1"><p>Weather data</p></td><td colspan="1" rowspan="1"><p>A public weather API (for example, Open-Meteo)</p></td><td colspan="1" rowspan="1"><p>Forecast input to order recommendations</p></td></tr></tbody></table>

An alternative large language model API, such as OpenAI, can replace Gemini for the conversational features if preferred.

### 7.1 Core Data Model

Main collections in Firestore.

<table data-table-id="f0c0dc02a6dd457e-841" style="min-width: 50px;"><colgroup><col style="min-width: 25px;"><col style="min-width: 25px;"></colgroup><tbody><tr><th colspan="1" rowspan="1"><p>Collection</p></th><th colspan="1" rowspan="1"><p>Key fields</p></th></tr><tr><td colspan="1" rowspan="1"><p>products</p></td><td colspan="1" rowspan="1"><p>id, name, category, price, aisle, bin, stock_count, reorder_threshold, supplier_id</p></td></tr><tr><td colspan="1" rowspan="1"><p>stock_reports</p></td><td colspan="1" rowspan="1"><p>product_id, status (low, overstock, not_moving, damaged, misplaced), count, reported_by, timestamp</p></td></tr><tr><td colspan="1" rowspan="1"><p>alerts</p></td><td colspan="1" rowspan="1"><p>product_id, type, priority, state (open, ordered, resolved)</p></td></tr><tr><td colspan="1" rowspan="1"><p>orders</p></td><td colspan="1" rowspan="1"><p>supplier_id, items, quantities, email_draft, state</p></td></tr><tr><td colspan="1" rowspan="1"><p>conversations</p></td><td colspan="1" rowspan="1"><p>interface (customer or staff), summary, project_type, products_recommended, products_requested_not_carried, timestamp</p></td></tr><tr><td colspan="1" rowspan="1"><p>suppliers</p></td><td colspan="1" rowspan="1"><p>id, name, contact_email</p></td></tr></tbody></table>

### 7.2 How Generative AI Is Grounded

Before each AI request, the app retrieves the relevant store data from Firestore, such as matching products and their stock, open alerts, recent sales, or demand signals, and includes it in the prompt. The model is instructed to recommend only products from that data and to say when an item is not carried. This keeps answers tied to what is actually on the shelves, which is the basis of the judging argument in section 9.

## 8\. Daily Sprint Plan

The build runs as seven one-day sprints. Each sprint ends with something that works and can be shown.

<table data-table-id="8521ae31885d469c-842" style="min-width: 75px;"><colgroup><col style="min-width: 25px;"><col style="min-width: 25px;"><col style="min-width: 25px;"></colgroup><tbody><tr><th colspan="1" rowspan="1"><p>Day</p></th><th colspan="1" rowspan="1"><p>Sprint goal</p></th><th colspan="1" rowspan="1"><p>Deliverables</p></th></tr><tr><td colspan="1" rowspan="1"><p>1</p></td><td colspan="1" rowspan="1"><p>Foundation and research</p></td><td colspan="1" rowspan="1"><p>Short interview with a store owner, or a review of POS user feedback; Firebase project; sample catalog (F1); navigation shell with the three interface screens</p></td></tr><tr><td colspan="1" rowspan="1"><p>2</p></td><td colspan="1" rowspan="1"><p>Staff scanning</p></td><td colspan="1" rowspan="1"><p>QR Generator (F2); Inventory Scanner with low-stock reporting (F3); Item Locator by text (F6)</p></td></tr><tr><td colspan="1" rowspan="1"><p>3</p></td><td colspan="1" rowspan="1"><p>Customer AI</p></td><td colspan="1" rowspan="1"><p>AI Project Guide grounded in the catalog (F5); conversations saved for later analysis</p></td></tr><tr><td colspan="1" rowspan="1"><p>4</p></td><td colspan="1" rowspan="1"><p>Owner AI</p></td><td colspan="1" rowspan="1"><p>Low-stock dashboard (F4); Conversational Order Assistant with supplier email draft (F7); weather input (F10)</p></td></tr><tr><td colspan="1" rowspan="1"><p>5</p></td><td colspan="1" rowspan="1"><p>Voice and richer reporting</p></td><td colspan="1" rowspan="1"><p>Staff Voice Assistant (F8); additional scanner statuses (F9)</p></td></tr><tr><td colspan="1" rowspan="1"><p>6</p></td><td colspan="1" rowspan="1"><p>Integration and depth</p></td><td colspan="1" rowspan="1"><p>End-to-end test of the full flow in section 4; Overstock and Dead Stock Analysis (F11) and Demand Intelligence (F12) if time permits</p></td></tr><tr><td colspan="1" rowspan="1"><p>7</p></td><td colspan="1" rowspan="1"><p>Pitch and demo</p></td><td colspan="1" rowspan="1"><p>Demo video and presentation built around the end-to-end scenario; rehearsal of judging questions</p></td></tr></tbody></table>

If a sprint finishes early, the next item is taken from the backlog in section 6. If a sprint runs late, the following sprint's lowest-priority item moves back to the backlog so the end-to-end demonstration stays intact.

## 9\. Judging Strategy

### 9.1 Anticipated Question

Judges commonly ask: "A general assistant such as ChatGPT could do all of this. What is your application's value addition?"

### 9.2 Response

A general-purpose assistant answers from general knowledge. BrainStore is a specialist connected to one physical store, and its value comes from three things a general assistant does not have.

1.  **Contextual integration.** A general assistant does not know what is on the shelf in Aisle 4 today. BrainStore grounds every answer in the store's live inventory, locations, prices, staff reports, and history.
    
2.  **A bridge from the physical store to the digital one.** A general assistant cannot scan a bin or read the condition of a shelf. BrainStore uses QR codes, the camera, and voice to bring what is happening on the floor into the AI's context.
    
3.  **Workflow automation.** A general assistant can explain how to write an order email. BrainStore produces the order list and the email from real low-stock reports and forecasts, and tracks the order once it is placed. It completes a business process rather than offering advice.
    

A concise way to state it: a general assistant is a reference book; BrainStore works like a member of the store's team.

### 9.3 Demonstration Points

The demo should show the end-to-end scenario from section 4 in under three minutes: a customer's project question producing an in-stock parts list with locations, a staff QR scan creating an alert, and the owner turning that alert into a drafted supplier order. Each step should visibly use the store's own data.