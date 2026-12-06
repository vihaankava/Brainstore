import Foundation

/// Turns whatever the AI wrote into a clean plain-text business email:
/// no Markdown symbols, no stray To/Subject lines, a greeting at the top,
/// the exact order list, and a sign-off at the bottom.
enum EmailFormatter {

    /// The AI is told to put this token where the order list belongs.
    static let listToken = "{{ORDER_LIST}}"

    struct Result {
        let subject: String
        let body: String
    }

    // MARK: - Public

    static func compose(body rawBody: String?, subject rawSubject: String?, items: [OrderItem]) -> Result {
        let supplier = Constants.Store.supplierName
        let store = Constants.Store.name
        let list = orderList(items)

        let cleaned = clean(rawBody ?? "")

        var subject = singleLine(rawSubject ?? "")
        if subject.isEmpty { subject = singleLine(cleaned.subject ?? "") }
        if subject.isEmpty {
            subject = "Order request from \(store) - \(Date().formatted(date: .abbreviated, time: .omitted))"
        }

        var text = cleaned.body.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty {
            text = defaultBody(list: listToken)
        }

        // Order list: swap in the token, or insert the list if the AI left it out.
        if text.contains(listToken) {
            text = text.replacingOccurrences(of: listToken, with: list)
        } else if !items.isEmpty, !mentionsFirstItem(text, items: items) {
            text = insertBeforeClosing(list, in: text)
        }

        // "[Your Name]" style placeholders become the store name.
        text = regexReplace(text, #"\[(?:Your|Store|Owner|Supplier|Company)[^\]]*\]"#, store)

        text = ensureGreeting(text, supplier: supplier)
        text = ensureClosing(text, store: store)
        text = collapseBlankLines(text)

        return Result(subject: subject, body: text)
    }

    /// Numbered list of what to order.
    static func orderList(_ items: [OrderItem]) -> String {
        guard !items.isEmpty else { return "" }
        let lines = items.enumerated().map { index, item in
            "\(index + 1). \(item.productName): \(item.quantity) unit\(item.quantity == 1 ? "" : "s")"
        }
        return "Order details:\n" + lines.joined(separator: "\n")
    }

    // MARK: - Default skeleton

    private static func defaultBody(list: String) -> String {
        """
        Hello \(Constants.Store.supplierName),

        I would like to place the following order for \(Constants.Store.name).

        \(list)

        Please confirm availability and the expected delivery date.

        Thank you,
        \(Constants.Store.name)
        """
    }

    // MARK: - Cleaning

    /// Removes Markdown and header lines. Returns the body and any subject the AI put inside it.
    private static func clean(_ raw: String) -> (body: String, subject: String?) {
        var text = raw
            .replacingOccurrences(of: "\\n", with: "\n")     // escaped newlines
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "```", with: "")
            .replacingOccurrences(of: "`", with: "")

        text = regexReplace(text, #"\*\*(.+?)\*\*"#, "$1")   // **bold**
        text = regexReplace(text, #"__(.+?)__"#, "$1")       // __bold__

        var subject: String?
        var lines: [String] = []

        for rawLine in text.components(separatedBy: "\n") {
            var line = rawLine.trimmingCharacters(in: .whitespaces)

            line = regexReplace(line, #"^#{1,6}\s*"#, "")                    // ### headings

            if regexMatches(line, #"^[-*_=|:\s]{3,}$"#) { continue }         // --- rules, table separators

            let lower = line.lowercased()
            if lower.hasPrefix("subject:") {
                subject = String(line.dropFirst("subject:".count))
                continue
            }
            if ["to:", "from:", "cc:", "bcc:", "date:"].contains(where: { lower.hasPrefix($0) }) { continue }

            line = regexReplace(line, #"^[*•]\s+"#, "- ")                     // bullets
            line = regexReplace(line, #"^[-–—]\s+"#, "- ")

            if line.contains("|") {                                            // table rows
                line = line.split(separator: "|")
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .filter { !$0.isEmpty }
                    .joined(separator: " - ")
            }

            line = line.replacingOccurrences(of: "*", with: "")
            lines.append(line)
        }

        return (lines.joined(separator: "\n"), subject)
    }

    private static func singleLine(_ text: String) -> String {
        var s = text
            .replacingOccurrences(of: "*", with: "")
            .replacingOccurrences(of: "`", with: "")
            .replacingOccurrences(of: "\n", with: " ")
        s = regexReplace(s, #"^#{1,6}\s*"#, "")
        s = regexReplace(s, #"(?i)^subject:\s*"#, "")
        s = regexReplace(s, #"\s+"#, " ")
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Structure

    private static let greetingPrefixes = ["hello", "hi ", "hi,", "dear", "good morning", "good afternoon", "greetings"]
    private static let closingPrefixes = [
        "thank you", "thanks", "many thanks", "best regards", "kind regards", "warm regards",
        "regards", "sincerely", "best,", "yours"
    ]

    private static func ensureGreeting(_ text: String, supplier: String) -> String {
        let first = text
            .components(separatedBy: "\n")
            .first { !$0.trimmingCharacters(in: .whitespaces).isEmpty }?
            .lowercased() ?? ""
        if greetingPrefixes.contains(where: { first.hasPrefix($0) }) { return text }
        return "Hello \(supplier),\n\n" + text
    }

    private static func ensureClosing(_ text: String, store: String) -> String {
        var lines = text.components(separatedBy: "\n")

        if let closing = closingLineIndex(in: lines) {
            let after = lines[(closing + 1)...].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            if after.isEmpty {
                lines.append(store)               // closing phrase but no signature
            }
            return lines.joined(separator: "\n")
        }
        return text + "\n\nThank you,\n\(store)"
    }

    /// Index of a sign-off line such as "Thank you," within the last few non-empty lines.
    private static func closingLineIndex(in lines: [String]) -> Int? {
        var seen = 0
        for index in stride(from: lines.count - 1, through: 0, by: -1) {
            let trimmed = lines[index].trimmingCharacters(in: .whitespaces).lowercased()
            if trimmed.isEmpty { continue }
            seen += 1
            if closingPrefixes.contains(where: { trimmed.hasPrefix($0) }) { return index }
            if seen >= 4 { break }
        }
        return nil
    }

    private static func insertBeforeClosing(_ list: String, in text: String) -> String {
        var lines = text.components(separatedBy: "\n")
        if let closing = closingLineIndex(in: lines) {
            lines.insert(contentsOf: [list, ""], at: closing)
        } else {
            lines.append(contentsOf: ["", list])
        }
        return lines.joined(separator: "\n")
    }

    private static func mentionsFirstItem(_ text: String, items: [OrderItem]) -> Bool {
        guard let first = items.first else { return true }
        return text.localizedCaseInsensitiveContains(first.productName)
    }

    private static func collapseBlankLines(_ text: String) -> String {
        regexReplace(text, #"\n{3,}"#, "\n\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Regex helpers

    private static func regexReplace(_ text: String, _ pattern: String, _ template: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return text }
        let range = NSRange(text.startIndex..., in: text)
        return regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: template)
    }

    private static func regexMatches(_ text: String, _ pattern: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return false }
        let range = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, options: [], range: range) != nil
    }
}
