import Foundation
import GoogleGenerativeAI

@MainActor
class GeminiService: ObservableObject {
    private let model: GenerativeModel
    private let firestoreService: FirestoreService

    init(firestoreService: FirestoreService) {
        self.firestoreService = firestoreService
        self.model = GenerativeModel(
            name: Constants.Gemini.modelName,
            apiKey: Constants.Gemini.apiKey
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

    // MARK: - Owner Order Assistant (F7)

    func generateOrderRecommendation(
        alerts: [StoreAlert],
        products: [Product],
        forecast: WeatherForecast?
    ) async throws -> OrderRecommendation {
        let alertContext = alerts.compactMap { alert -> String? in
            guard let count = alert.stockCount, let threshold = alert.reorderThreshold else { return nil }
            return "- \(alert.productName): \(count) in stock (threshold: \(threshold))"
        }.joined(separator: "\n")

        let weatherContext = forecast?.promptDescription ?? "Weather data unavailable"

        let prompt = """
        You are BrainStore, an ordering assistant for \(Constants.Store.name).

        LOW-STOCK ALERTS:
        \(alertContext.isEmpty ? "No current low-stock alerts." : alertContext)

        WEATHER FORECAST (next 7 days for \(Constants.Store.location)):
        \(weatherContext)

        INSTRUCTIONS:
        - Generate a prioritized order list with quantities and clear reasoning.
        - Factor weather into recommendations (rain → tarps/waterproofing, snow → salt/shovels).
        - Suggest quantities to cover 2–3 weeks of demand.
        - Draft a professional but friendly supplier email.
        - Respond in this exact JSON format:
        {
          "items": [
            {"productName": "...", "quantity": 0, "reasoning": "..."}
          ],
          "emailDraft": "Full email text here",
          "summary": "One sentence summary of the order rationale"
        }
        """

        let response = try await model.generateContent(prompt)
        let text = response.text ?? ""

        return parseOrderRecommendation(from: text, alerts: alerts)
    }

    private func parseOrderRecommendation(from text: String, alerts: [StoreAlert]) -> OrderRecommendation {
        // Extract JSON from response
        if let jsonStart = text.range(of: "{"),
           let jsonEnd = text.range(of: "}", options: .backwards),
           jsonStart.lowerBound < jsonEnd.upperBound {
            let jsonString = String(text[jsonStart.lowerBound...jsonEnd.upperBound])
            if let data = jsonString.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {

                let items = (json["items"] as? [[String: Any]] ?? []).map { item in
                    OrderItem(
                        productId: alerts.first(where: { $0.productName == item["productName"] as? String })?.productId ?? "",
                        productName: item["productName"] as? String ?? "",
                        quantity: item["quantity"] as? Int ?? 1,
                        reasoning: item["reasoning"] as? String ?? ""
                    )
                }
                let emailDraft = json["emailDraft"] as? String ?? text
                let summary = json["summary"] as? String ?? ""

                return OrderRecommendation(items: items, emailDraft: emailDraft, reasoning: summary)
            }
        }
        // Fallback: return raw text as email draft
        return OrderRecommendation(
            items: alerts.map { alert in
                OrderItem(productId: alert.productId, productName: alert.productName, quantity: 10, reasoning: "Low stock alert")
            },
            emailDraft: text,
            reasoning: "See email draft for details."
        )
    }

    // MARK: - Demand Intelligence Summary (F12)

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
