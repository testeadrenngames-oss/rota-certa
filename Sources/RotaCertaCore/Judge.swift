import Foundation

/// Mesmo julgamento do Android/paginazinha: faixas por R$/km contra o
/// mínimo do Jonatas, rebaixamento por R$/h baixo. Dinheiro em centavos.
public enum Verdict: String, Codable, Equatable, Sendable {
    case aceita, pensar, rejeita
    public var label: String {
        switch self {
        case .aceita: return "ACEITA"
        case .pensar: return "PENSAR BEM"
        case .rejeita: return "REJEITA"
        }
    }
}

public struct JudgeResult: Equatable, Sendable {
    public let verdict: Verdict
    public let rsPerKm: Double
    public let rsPerHour: Double?

    public init(verdict: Verdict, rsPerKm: Double, rsPerHour: Double? = nil) {
        self.verdict = verdict
        self.rsPerKm = rsPerKm
        self.rsPerHour = rsPerHour
    }
}

public enum Judge {
    public static func judge(valueCents: Int, km: Double, minutes: Int?,
                             minRsPerKm: Double) -> JudgeResult {
        let value = Double(valueCents) / 100.0
        let rsPerKm = value / km
        let rsPerHour = (minutes ?? 0) > 0 ? value / (Double(minutes!) / 60.0) : nil
        var verdict: Verdict
        if rsPerKm >= minRsPerKm { verdict = .aceita }
        else if rsPerKm >= minRsPerKm * 0.85 { verdict = .pensar }
        else { verdict = .rejeita }
        if let h = rsPerHour, h < 25, verdict == .aceita { verdict = .pensar }
        return JudgeResult(verdict: verdict, rsPerKm: rsPerKm, rsPerHour: rsPerHour)
    }

    /// Destino fraco pra próxima oferta (mesma regra da paginazinha).
    public static func destinationWeak(stops: [String]) -> Bool {
        guard let last = stops.last?.lowercased() else { return false }
        if last.contains("taquaralto") || last.contains("aureny") { return true }
        guard let m = last.range(of: #"\b(\d{3,4})\s*sul\b"#, options: .regularExpression)
        else { return false }
        let digits = last[m].filter { $0.isNumber }
        return (Int(digits) ?? 0) >= 1000
    }

    /// Porquê do veredito. Campo não lido = não identificado, nunca inventado.
    public static func why(valueCents: Int, km: Double, minutes: Int?,
                           minRsPerKm: Double, result r: JudgeResult,
                           pickup: String?, stops: [String]) -> String {
        var lines: [String] = []
        lines.append("Coleta → entrega: \(fmt(km)) km · R$ \(fmt(r.rsPerKm))/km")
        var total = "Total da rota: R$ \(fmt(Double(valueCents) / 100.0)) por \(fmt(km)) km"
            + " = R$ \(fmt(r.rsPerKm))/km · teu mínimo R$ \(fmt(minRsPerKm))/km"
        if r.rsPerKm >= minRsPerKm { total += " — acima do mínimo, a rota salvou." }
        else if r.rsPerKm >= minRsPerKm * 0.85 {
            total += " — pertinho do mínimo, nem boa nem lixo: pensar bem."
        } else { total += " — bem abaixo do mínimo, a rota derrubou." }
        lines.append(total)
        if let m = minutes, m > 0, let h = r.rsPerHour {
            lines.append("Tempo: \(m) min = R$ \(fmt(h))/h"
                + (h < 25 ? " — hora fraca, rebaixou o veredito." : " — hora ok."))
        } else { lines.append("Tempo: não identificado no card.") }
        if stops.isEmpty { lines.append("Destino: não identificado no card.") }
        else if destinationWeak(stops: stops) {
            lines.append("Destino fraco pra próxima oferta — volta pra região da Teotônio/JK depois.")
        } else { lines.append("Destino ok pra próxima oferta.") }
        if pickup == nil || pickup!.isEmpty {
            lines.append("Coleta: não identificada no card.")
        }
        return lines.joined(separator: "\n")
    }

    public static func fmt(_ v: Double) -> String {
        String(format: "%.2f", v).replacingOccurrences(of: ".", with: ",")
    }
}
