import Foundation

/// Matemática da semana em centavos inteiros: semana seg–dom.
/// Saldo da quarta (o que conta pra meta) = confirmado + pendente
/// − dinheiro em mão (já recebido, não cai no repasse).
public enum WeekMath {
    public static func weekStart(of date: Date, offsetWeeks: Int = 0,
                                 calendar: Calendar = .current) -> Date {
        var cal = calendar
        cal.firstWeekday = 2 // segunda
        let start = cal.startOfDay(for: date)
        let dow = (cal.component(.weekday, from: start) + 5) % 7 // seg=0..dom=6
        return cal.date(byAdding: .day, value: -dow + 7 * offsetWeeks, to: start)!
    }

    public static func saldo(confirmed: Int, pending: Int, cash: Int) -> Int {
        confirmed + pending - cash
    }

    public static func inWeek(_ date: Date, weekStart: Date) -> Bool {
        date >= weekStart && date < weekStart.addingTimeInterval(7 * 86400)
    }

    /// Dias restantes na semana contando hoje (seg=7 .. dom=1).
    public static func daysLeft(now: Date, calendar: Calendar = .current) -> Int {
        let dow = (calendar.component(.weekday, from: now) + 5) % 7
        return 7 - dow
    }

    public static func periodWord(cents: Int) -> String {
        switch cents {
        case ...0: return "nada ainda"
        case ..<3000: return "fraco"
        case ..<6000: return "mais ou menos"
        case ..<10000: return "bom"
        default: return "excelente"
        }
    }

    public static func rhythm(saldo: Int, goalMin: Int, goalTarget: Int,
                              daysLeft: Int) -> String {
        let perDay = Int(ceil(Double(max(0, goalMin - saldo)) / Double(max(1, daysLeft))))
        if saldo >= goalTarget { return "meta cheia batida" }
        if saldo >= goalMin { return "mínimo batido, rumo ao alvo" }
        if perDay <= 16400 { return "ritmo fecha o mínimo" }
        if perDay <= 22000 { return "ritmo apertado pro mínimo" }
        return "ritmo abaixo do mínimo — precisa acelerar"
    }

    /// R$ 1.234,56 (negativo com sinal).
    public static func brl(cents: Int) -> String {
        let abs = Swift.abs(cents)
        var reais = String(abs / 100)
        var grouped = ""
        while reais.count > 3 {
            grouped = "." + reais.suffix(3) + grouped
            reais = String(reais.dropLast(3))
        }
        grouped = reais + grouped
        return (cents < 0 ? "-" : "") + "R$ " + grouped
            + "," + String(format: "%02d", abs % 100)
    }
}
