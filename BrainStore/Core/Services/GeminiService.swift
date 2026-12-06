import Foundation
import GoogleGenerativeAI

@MainActor
class GeminiService: ObservableObject {
    private let model: GenerativeModel
    private let jsonModel: GenerativeModel
    private let firestoreService: FirestoreService

    init(firestoreService: FirestoreService) {
        self.firestoreService = firestoreService
        self.model = GenerativeModel(
            name: Constants.Gemini.modelName,
            apiKey: Constants.Gemini.apiKey
        )
        self.jsonModel = GenerativeModel(
            name: Constants.Gemini.modelName,
            apiKey: Constants.Gemini.apiKey,
            generationConfig: GenerationConfig(responseMIMEType: "application/json")
        )
    }

    // MARK: - Inventory Context Builder

    private func buildInventoryContext(from products: [Product]) -> String {
        products.map { p in
            "- \(p.name): \(p.formattedPrice), Aisle \(p.aisle), Bin \(p.bin), \(p.stockCount) in stock"
        }.joined(separator: "\n")
    }

    // MARK: - Customer Project Guide (F5)

    func generateProjectGuide(
        userQuery: String,
        history: [ConversationMessage]
    ) async throws -> String {
        let products = try await firestoreService.fetchProducts()
        let inventoryContext = buildInventoryContext(from: products)

        let systemPrompt = """
        You are BrainStore, an AI assistant for \(Constants.Store.name) hardware store.

        CURRENT INVENTORY (in stock today):
        \(inventoryContext)

        INSTRUCTIONS:
        - Recommend ONLY products from the CURRENT INVENTORY list above.
        - Include aisle and bin for each recommended item.
        - If a needed item is not in stock, explicitly say so and suggest an in-stock alternative if one exists.
        - Provide numbered step-by-step guidance for the repair or project.
        - Format your parts list clearly: product name, location, price, and quantity needed.
        - Keep your tone friendly and practical — like a knowledgeable hardware store employee.
        """

        var chat = model.startChat(history: history.toGeminiHistory())
        let fullPrompt = history.isEmpty ? "\(systemPrompt)\n\nCUSTOMER: \(userQuery)" : userQuery
        let response = try await chat.sendMessage(fullPrompt)
        return response.text ?? "I couldn't generate a response. Please try again."
    }

    // MARK: - Staff Voice Response (F8)

    func generateStaffVoiceResponse(query: String) async throws -> String {
        let products = try await firestoreService.fetchProducts()
        let inventoryContext = buildInventoryContext(from: products)

        let prompt = """
        You are BrainStore, a voice assistant for \(Constants.Store.name) staff.

        CURRENT INVENTORY:
        \(inventoryContext)

        STAFF QUERY: \(query)

        INSTRUCTIONS:
        - Respond concisely — this will be spoken aloud, so keep it under 30 seconds of speaking.
        - For location queries: "[Product name] is in Aisle [X], Bin [Y], [count] in stock, priced at $[price]"
        - For project guidance: give a brief parts list and the aisles to visit.
        - Do not use markdown formatting — plain spoken language only.
        """

        let response = try await model.generateContent(prompt)
        return response.text ?? "Sorry, I couldn't find that information."
    }

    // MARK: - Owner chatbot

    /// Conversational assistant for the owner. Grounded in live inventory, alerts, overstock
    /// reports, customer demand and the weather. Returns an order only when one is asked for.
    func ownerChat(
        question: String,
        history: [ConversationMessage],
        context: OwnerChatContext
    ) async throws -> OwnerChatReply {
        let prompt = buildOwnerPrompt(question: question, context: context)
        let contents = history.toGeminiHistory() + [ModelContent(role: "user", parts: [.text(prompt)])]
        let response = try await jsonModel.generateContent(contents)
        return parseOwnerReply(response.text ?? "", products: context.products)
    }

    private func buildOwnerPrompt(question: String, context: OwnerChatContext) -> String {
        let products = context.products
        let stats = InventoryStats(products: products)

        func line(_ p: Product) -> String {
            "- \(p.name): \(p.stockCount) on hand, reorder at \(p.reorderThreshold), \(p.formattedPrice), Aisle \(p.aisle) Bin \(p.bin)"
        }

        let needsAttention = products
            .filter { $0.stockLevel != .healthy }
            .sorted { ($0.stockCount - $0.reorderThreshold) < ($1.stockCount - $1.reorderThreshold) }
            .map(line)
            .joined(separator: "\n")

        let healthy = products
            .filter { $0.stockLevel == .healthy }
            .map { "- \($0.name): \($0.stockCount) on hand" }
            .joined(separator: "\n")

        let alerts = context.openAlerts.map { alert -> String in
            let count = alert.stockCount.map { "\($0) left" } ?? "count unknown"
            return "- \(alert.productName) (\(alert.type.displayName), \(count), reported by \(alert.reportedBy ?? "staff"))"
        }.joined(separator: "\n")

        let overstockIds = Set(context.overstockReports.map(\.productId))
        let overstock = products.filter { overstockIds.contains($0.id ?? "") }.map { p in
            "- \(p.name): \(p.stockCount) units, about $\(String(format: "%.0f", p.stockValue)) tied up"
        }.joined(separator: "\n")

        let projectCounts = Dictionary(grouping: context.conversations.compactMap(\.projectType), by: { $0 })
            .sorted { $0.value.count > $1.value.count }
            .prefix(4)
            .map { "\($0.key) (\($0.value.count))" }
            .joined(separator: ", ")

        let weather = context.forecast?.promptDescription ?? "Forecast not available."

        return """
        You are BrainStore, the business assistant for \(Constants.Store.name). You are chatting with the store owner.

        LIVE STORE DATA
        Inventory: \(stats.skuCount) products, \(stats.totalUnits) units, retail value about $\(String(format: "%.0f", stats.totalValue)). Stock health score \(stats.healthScore) out of 100.

        Products at or below their reorder level (most urgent first):
        \(needsAttention.isEmpty ? "None" : needsAttention)

        Other products:
        \(healthy.isEmpty ? "None" : healthy)

        Open low-stock alerts from staff scans:
        \(alerts.isEmpty ? "None" : alerts)

        Overstock or slow-moving products reported by staff:
        \(overstock.isEmpty ? "None" : overstock)

        Customer conversations in the last 7 days: \(context.conversations.count). Top project types: \(projectCounts.isEmpty ? "no data yet" : projectCounts).

        Weather forecast for \(Constants.Store.location):
        \(weather)

        Supplier: \(Constants.Store.supplierName) <\(Constants.Store.supplierEmail)>

        RULES
        - Answer the owner's question directly, using only the data above. If the data cannot answer it, say so.
        - Keep it short and practical. Plain text only: short paragraphs or lines starting with "- ". No markdown, no asterisks, no headings.
        - Include an "order" object ONLY when the owner asks what or how much to order, or asks for a supplier email. Otherwise set "order" to null.
        - In "order", write product names exactly as they appear above. List items at or below their reorder level first, then weather-driven extras. Aim for about 2 to 3 weeks of stock.
        - When you include an "order", write the email like a real business email in "emailBody", in plain text:
          1. First line: "Hello \(Constants.Store.supplierName),"
          2. One or two friendly sentences saying the store would like to place an order. Mention anything time-sensitive, such as the weather.
          3. A line containing only {{ORDER_LIST}} (the app replaces it with the numbered items and quantities, so do not list the items yourself).
          4. One sentence asking them to confirm availability and the expected delivery date.
          5. A closing line "Thank you," followed on the next line by "\(Constants.Store.name)".
          Never use markdown, asterisks, hash signs, dashes as dividers, tables, or "To:" and "Subject:" lines inside emailBody. Use \\n for line breaks inside the JSON string.
        - "emailSubject" is a short plain-text subject line.

        Reply with JSON only, in exactly one of these shapes:
        {"reply": "your answer", "order": null}
        {"reply": "your answer", "order": {"items": [{"productName": "name", "quantity": 20, "reasoning": "why"}], "emailSubject": "subject line", "emailBody": "Hello ...", "summary": "one sentence"}}

        OWNER'S QUESTION: \(question)
        """
    }

    private func parseOwnerReply(_ raw: String, products: [Product]) -> OwnerChatReply {
        var cleaned = raw
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let start = cleaned.firstIndex(of: "{"), let end = cleaned.lastIndex(of: "}"), start < end {
            cleaned = String(cleaned[start...end])
        }

        guard let data = cleaned.data(using: .utf8),
              let json = try? JSONDecoder().decode(OwnerChatJSON.self, from: data) else {
            // The model ignored the JSON format. Show whatever it said instead of failing.
            let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return OwnerChatReply(
                text: text.isEmpty ? "Sorry, I couldn't put that together. Please try again." : text,
                order: nil
            )
        }

        var order: OrderRecommendation?
        if let jsonOrder = json.order, !jsonOrder.items.isEmpty {
            let items = jsonOrder.items.map { item -> OrderItem in
                let wanted = item.productName.lowercased()
                let match = products.first { $0.name.lowercased() == wanted }
                    ?? products.first { wanted.contains($0.name.lowercased()) || $0.name.lowercased().contains(wanted) }
                return OrderItem(
                    productId: match?.id ?? "",
                    productName: match?.name ?? item.productName,
                    quantity: max(item.quantity, 1),
                    reasoning: item.reasoning ?? ""
                )
            }
            let email = EmailFormatter.compose(
                body: jsonOrder.emailBody ?? jsonOrder.emailDraft,
                subject: jsonOrder.emailSubject,
                items: items
            )
            order = OrderRecommendation(
                items: items,
                emailDraft: email.body,
                reasoning: jsonOrder.summary ?? "",
                emailSubject: email.subject
            )
        }
        return OwnerChatReply(text: json.reply, order: order)
    }

    // MARK: - Intelligent Thresholds (F6 from notes)

    func generateIntelligentThreshold(
        product: Product,
        recentReports: [StockReport],
        forecast: WeatherForecast?
    ) async throws -> Int {
        let reportSummary = recentReports.isEmpty
            ? "No recent stock reports."
            : recentReports.prefix(10).map { "- \($0.status.displayName) on \($0.timestamp.formatted(date: .abbreviated, time: .omitted))" }.joined(separator: "\n")

        let weatherContext = forecast?.promptDescription ?? "No forecast available."

        let prompt = """
        You are a retail inventory analyst for a hardware store.

        PRODUCT: \(product.name)
        CATEGORY: \(product.category.displayName)
        CURRENT STOCK: \(product.stockCount)
        CURRENT REORDER THRESHOLD: \(product.reorderThreshold)
        PRICE: \(product.formattedPrice)

        RECENT STOCK HISTORY:
        \(reportSummary)

        UPCOMING WEATHER (\(Constants.Store.location)):
        \(weatherContext)

        Based on the product category, stock history, and upcoming weather, suggest an optimal reorder threshold.
        Consider: seasonal demand, how often this product goes low, and weather-driven spikes.
        Respond with ONLY a single integer — the recommended threshold number. No explanation, just the number.
        """

        let response = try await model.generateContent(prompt)
        let text = response.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        // Extract just the number
        let number = text.components(separatedBy: .decimalDigits.inverted).joined()
        return Int(number) ?? product.reorderThreshold
    }

    // MARK: - Overstock Discount Suggestion (F5 from notes)

    func generateDiscountSuggestion(product: Product) async throws -> String {
        let cashTiedUp = product.price * Double(product.stockCount)
        let prompt = """
        You are a retail pricing advisor for a hardware store.

        OVERSTOCKED PRODUCT: \(product.name)
        UNITS ON HAND: \(product.stockCount)
        RETAIL PRICE: \(product.formattedPrice)
        CASH TIED UP: $\(String(format: "%.2f", cashTiedUp))

        Suggest ONE specific clearance action. Options: a markdown percentage, a bundle deal with a complementary product, or a prominent display move.
        Be specific and brief — one or two sentences maximum.
        """
        let response = try await model.generateContent(prompt)
        return response.text ?? "Consider a 20% markdown to move this stock."
    }

    func generateDemandSummary(conversations: [Conversation]) async throws -> String {
        let summaries = conversations.prefix(50).map { c in
            "- \(c.projectType ?? "General"): \(c.summary)"
        }.joined(separator: "\n")

        let prompt = """
        You are BrainStore, a business intelligence assistant.

        CUSTOMER CONVERSATIONS (past 7 days):
        \(summaries.isEmpty ? "No recent conversations." : summaries)

        INSTRUCTIONS:
        - Identify the top 3 trending project types.
        - List products customers requested that the store likely doesn't carry.
        - Suggest 1–2 new product lines based on demand.
        - Format as a concise bullet list, plain language.
        """

        let response = try await model.generateContent(prompt)
        return response.text ?? "No demand data available yet."
    }

    // MARK: - Business Health Summary (F13)

    func generateHealthSummary(
        openAlerts: [StoreAlert],
        overstockReports: [StockReport],
        conversations: [Conversation],
        products: [Product],
        cashTiedUp: Double
    ) async throws -> String {
        let lowStockList = openAlerts.prefix(5).map { "- \($0.productName): \($0.stockCount ?? 0) in stock" }.joined(separator: "\n")
        let overstockList = Array(Set(overstockReports.map(\.productId))).prefix(5).compactMap { id in
            products.first { $0.id == id }?.name
        }.map { "- \($0)" }.joined(separator: "\n")
        let projectTypes = Dictionary(grouping: conversations.compactMap(\.projectType), by: { $0 })
            .sorted { $0.value.count > $1.value.count }
            .prefix(3)
            .map { "- \($0.key): \($0.value.count) customer(s)" }
            .joined(separator: "\n")

        let prompt = """
        You are BrainStore, a business intelligence assistant for \(Constants.Store.name).

        CURRENT STORE STATUS:
        - Open low-stock alerts: \(openAlerts.count)
        \(lowStockList.isEmpty ? "  None" : lowStockList)

        - Overstocked / slow-moving items: \(Set(overstockReports.map(\.productId)).count)
        \(overstockList.isEmpty ? "  None reported" : overstockList)
        - Estimated cash tied up in overstock: $\(String(format: "%.0f", cashTiedUp))

        - Customer conversations this week: \(conversations.count)
        - Top project types requested:
        \(projectTypes.isEmpty ? "  No data yet" : projectTypes)

        INSTRUCTIONS:
        - Write a plain-language business health summary in 3–4 sentences.
        - Cover inventory health, overstock situation, and what customers are asking for.
        - Be direct and practical — like advice from a trusted business advisor.
        - End with one specific recommendation for what the owner should focus on this week.
        """

        let response = try await model.generateContent(prompt)
        return response.text ?? "Could not generate summary."
    }

    func generateOverstockAnalysis(overstockProducts: [(product: Product, reportCount: Int)]) async throws -> String {
        let context = overstockProducts.map { item in
            let cashTiedUp = item.product.price * Double(item.product.stockCount)
            return "- \(item.product.name): \(item.product.stockCount) units, $\(String(format: "%.2f", cashTiedUp)) tied up, \(item.reportCount) overstock report(s)"
        }.joined(separator: "\n")

        let prompt = """
        You are BrainStore, an inventory analyst.

        OVERSTOCKED ITEMS:
        \(context.isEmpty ? "No overstock reports." : context)

        INSTRUCTIONS:
        - For each item, suggest a clearance approach: markdown %, bundle with a popular item, or display move.
        - Estimate how quickly each should be cleared.
        - Format as a brief bullet list per product.
        """

        let response = try await model.generateContent(prompt)
        return response.text ?? "No overstock analysis available."
    }
}

// MARK: - Owner chat types

struct OwnerChatContext {
    var products: [Product]
    var openAlerts: [StoreAlert]
    var overstockReports: [StockReport]
    var conversations: [Conversation]
    var forecast: WeatherForecast?
}

struct OwnerChatReply {
    var text: String
    var order: OrderRecommendation?
}

private struct OwnerChatJSON: Decodable {
    let reply: String
    let order: OwnerOrderJSON?
}

private struct OwnerOrderJSON: Decodable {
    let items: [OwnerOrderItemJSON]
    let emailBody: String?
    let emailDraft: String?      // older field name, still accepted
    let emailSubject: String?
    let summary: String?
}

private struct OwnerOrderItemJSON: Decodable {
    let productName: String
    let quantity: Int
    let reasoning: String?

    enum CodingKeys: String, CodingKey { case productName, quantity, reasoning }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        productName = try c.decode(String.self, forKey: .productName)
        reasoning = try? c.decode(String.self, forKey: .reasoning)
        // Accept 20, 20.0 or "20"
        if let value = try? c.decode(Int.self, forKey: .quantity) {
            quantity = value
        } else if let value = try? c.decode(Double.self, forKey: .quantity) {
            quantity = Int(value)
        } else if let text = try? c.decode(String.self, forKey: .quantity), let value = Int(text) {
            quantity = value
        } else {
            quantity = 1
        }
    }
}

// MARK: - Conversation History Helpers

extension Array where Element == ConversationMessage {
    func toGeminiHistory() -> [ModelContent] {
        return self.map { message in
            ModelContent(
                role: message.role == .user ? "user" : "model",
                parts: [.text(message.content)]
            )
        }
    }
}
