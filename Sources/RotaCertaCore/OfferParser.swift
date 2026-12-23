import Foundation

/// Lê SÓ o card da oferta do texto OCR — porte fiel do OfferParser.java:
/// valor antes de "Valor da rota", distância, tempo, coleta e paradas
/// pela lista numerada (nº exato, sem duplicar, sem rótulo de mapa).
public struct Offer: Equatable, Sendable {
    public var valueCents: Int?
    public var km: Double?
    public var minutes: Int?
    public var pickup: String?
    public var stops: [String]

    public init(valueCents: Int? = nil, km: Double? = nil,
                minutes: Int? = nil, pickup: String? = nil,
                stops: [String] = []) {
        self.valueCents = valueCents
        self.km = km
        self.minutes = minutes
        self.pickup = pickup
        self.stops = stops
    }

    public var complete: Bool {
        guard let v = valueCents, let km = km else { return false }
        let perKm = Double(v) / 100.0 / km
        return v >= 100 && v <= 100_000 && km >= 0.3 && km <= 80
            && perKm >= 0.3 && perKm <= 15
    }
    public var signature: String {
        "\(valueCents ?? 0)|\(km ?? 0)|\((pickup ?? "").lowercased())"
    }
}

public enum OfferParser {
    private static let money = try! NSRegularExpression(
        pattern: #"R\$\s*(\d{1,3}(?:\.\d{3})*,\d{2}|\d+,\d{2}|\d+\.\d{2})"#)
    private static let kmRe = try! NSRegularExpression(
        pattern: #"(\d{1,3}[.,]\d{1,2})\s*km"#, options: .caseInsensitive)
    private static let minRe = try! NSRegularExpression(
        pattern: #"(\d{1,3})\s*min"#, options: .caseInsensitive)
    private static let numbered = try! NSRegularExpression(
        pattern: #"^\d{1,2}\s*[).]\s*(.+)"#)
    private static let noise = try! NSRegularExpression(
        pattern: "valor da rota|dist[âa]ncia|tempo|aceitar|relevante|chegou nova rota|bora aceitar|mapbox",
        options: .caseInsensitive)
    private static let address = try! NSRegularExpression(
        pattern: #"quadra|alameda|avenida|av\.|rua|plano diretor|arso|arse|arno|arne|acno|acne|acso|acse|acsu|orla|graciosa|taquaralto|aureny"#,
        options: .caseInsensitive)
    private static let quadra = try! NSRegularExpression(
        pattern: #"\d{3,4}\s*(norte|sul)\b"#, options: .caseInsensitive)

    /// Gatilho largo: iFood, Mais Entregas e layouts novos.
    public static func looksLikeOffer(_ text: String) -> Bool {
        let l = text.lowercased()
        for marker in ["valor da rota", "nova rota", "nova entrega",
                       "rota disponível", "rota disponivel",
                       "aceitar rota", "aceitar entrega"] where l.contains(marker) {
            return true
        }
        let money = l.contains("r$")
        let km = l.contains(" km") || l.contains("km\n") || l.hasSuffix("km")
        let action = ["aceitar", "recusar", "coleta", "entrega"]
            .contains { l.contains($0) }
        return money && km && action
    }

    public static func parse(_ raw: String) -> Offer {
        var o = Offer()
        let text = raw.replacingOccurrences(of: "\u{2018}", with: "'")
                      .replacingOccurrences(of: "\u{2019}", with: "'")
        let lower = text.lowercased()
        let labelIdx = lower.range(of: "valor da rota")
            .map { lower.distance(from: lower.startIndex, to: $0.lowerBound) }

        var before: Int?, first: Int?
        for m in matches(money, in: text) {
            guard let cents = moneyToken(group(m, 1, in: text)),
                  cents >= 100, cents <= 100_000 else { continue }
            if first == nil { first = cents }
            if let li = labelIdx, m.range.location < li { before = cents }
        }
        o.valueCents = before ?? first
        if let m = matches(kmRe, in: text).first {
            o.km = decimalToken(group(m, 1, in: text))
        }
        if let m = matches(minRe, in: text).first {
            o.minutes = Int(group(m, 1, in: text))
        }

        let lines = text.split(separator: "\n").map {
            $0.trimmingCharacters(in: .whitespaces)
        }.filter { $0.count >= 3 && !hasMatch(noise, in: $0) }

        var stops: [String] = []
        for line in lines {
            if let m = matches(numbered, in: line).first {
                let s = clean(group(m, 1, in: line))
                if s.count >= 3, !stops.contains(s) { stops.append(s) }
            }
        }
        var pickupAddrIdx: Int?
        for (i, line) in lines.enumerated() {
            if hasMatch(numbered, in: line) { continue }
            if hasMatch(address, in: line) || hasMatch(quadra, in: line) {
                pickupAddrIdx = i; break
            }
        }
        if stops.isEmpty, let p = pickupAddrIdx {
            for line in lines[(p + 1)...]
            where hasMatch(quadra, in: line) || hasMatch(address, in: line) {
                let s = clean(line)
                if !stops.contains(s) { stops.append(s) }
            }
        }
        o.stops = Array(stops.prefix(10))

        if let p = pickupAddrIdx {
            var addr = lines[p]
            for line in lines[(p + 1)...] {
                if hasMatch(numbered, in: line) || hasMatch(quadra, in: line) { break }
                let l = line.lowercased()
                if l.contains("plano diretor") || l.contains("palmas")
                    || l.hasPrefix("norte") || l.hasPrefix("sul") {
                    addr += " " + line
                } else { break }
            }
            var name: String?
            if p > 0 {
                let b = lines[p - 1]
                if !hasMatch(address, in: b), !hasMatch(numbered, in: b),
                   b.range(of: "[A-Za-zÀ-ÿ]{3,}", options: .regularExpression) != nil {
                    name = clean(b)
                }
            }
            o.pickup = String((name.map { $0 + " · " + addr } ?? addr).prefix(200))
        }
        if let pk = o.pickup?.lowercased() {
            o.stops.removeAll {
                let s = $0.lowercased()
                return pk.contains(s) || s.contains(pk)
            }
        }
        return o
    }

    // MARK: - helpers
    private static func matches(_ re: NSRegularExpression, in s: String)
        -> [NSTextCheckingResult] {
        re.matches(in: s, range: NSRange(s.startIndex..., in: s))
    }
    private static func hasMatch(_ re: NSRegularExpression, in s: String) -> Bool {
        re.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)) != nil
    }
    private static func group(_ m: NSTextCheckingResult, _ i: Int, in s: String) -> String {
        guard let r = Range(m.range(at: i), in: s) else { return "" }
        return String(s[r])
    }
    private static func clean(_ s: String) -> String {
        s.replacingOccurrences(of: #"^(?i)(?:fm|fi)\)\s*"#, with: "",
                               options: .regularExpression)
         .trimmingCharacters(in: .whitespaces)
    }
    private static func moneyToken(_ t: String) -> Int? {
        var s = t.replacingOccurrences(of: " ", with: "")
        if s.contains(","), s.contains(".") {
            s = s.replacingOccurrences(of: ".", with: "")
                 .replacingOccurrences(of: ",", with: ".")
        } else if s.contains(",") {
            s = s.replacingOccurrences(of: ",", with: ".")
        }
        guard let n = Double(s), n > 0 else { return nil }
        return Int((n * 100).rounded())
    }
    private static func decimalToken(_ t: String) -> Double? {
        guard let n = Double(t.replacingOccurrences(of: ",", with: ".")),
              n > 0 else { return nil }
        return n
    }
}
