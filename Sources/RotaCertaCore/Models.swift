import Foundation

/// Modelos no MESMO formato do JSON exportado pela paginazinha/Android
/// (meus-dados-paginazinha-*.json): importar não duplica nem converte.
///
/// REGRA DESTE MÓDULO (lição dos runs #5–#9): todo struct público tem
/// inicializador PÚBLICO explícito. O memberwise padrão é interno e a
/// camada App (outro módulo) só enxergaria `init(from:)` do Codable.
/// O decode é tolerante: chave opcional ausente vira nil/default em vez
/// de derrubar a importação inteira.

public struct Rules: Codable, Equatable, Sendable {
    public var minimoRsPorKm: Double
    public var metaSemanalCentavos: Int
    public var metaMinimaSemanalCentavos: Int

    public init(
        minimoRsPorKm: Double = 1.5,
        metaSemanalCentavos: Int = 115_000,
        metaMinimaSemanalCentavos: Int = 100_000
    ) {
        self.minimoRsPorKm = minimoRsPorKm
        self.metaSemanalCentavos = metaSemanalCentavos
        self.metaMinimaSemanalCentavos = metaMinimaSemanalCentavos
    }

    enum CodingKeys: String, CodingKey {
        case minimoRsPorKm, metaSemanalCentavos, metaMinimaSemanalCentavos
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        minimoRsPorKm = try c.decodeIfPresent(Double.self, forKey: .minimoRsPorKm) ?? 1.5
        metaSemanalCentavos = try c.decodeIfPresent(Int.self, forKey: .metaSemanalCentavos) ?? 115_000
        metaMinimaSemanalCentavos = try c.decodeIfPresent(Int.self, forKey: .metaMinimaSemanalCentavos) ?? 100_000
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(minimoRsPorKm, forKey: .minimoRsPorKm)
        try c.encode(metaSemanalCentavos, forKey: .metaSemanalCentavos)
        try c.encode(metaMinimaSemanalCentavos, forKey: .metaMinimaSemanalCentavos)
    }
}

public struct Delivery: Codable, Identifiable, Equatable, Sendable {
    public var id: Int
    public var valorCentavos: Int
    public var km: Double
    public var minutos: Int?
    public var coleta: String?
    public var paradas: [String]
    public var rsPorKm: Double?
    public var vereditoDoSistema: String?
    public var minhaDecisao: String?       // aceitei | rejeitei
    public var situacaoNoIfood: String?    // fechada | pendente | cancelada
    public var situacaoAtualizadaEm: String?
    public var foiJuntoComEntregaId: Int?  // stacked: adicional ligado à base
    public var origem: String?
    public var registradaEm: String

    public init(
        id: Int,
        valorCentavos: Int,
        km: Double,
        minutos: Int? = nil,
        coleta: String? = nil,
        paradas: [String] = [],
        rsPorKm: Double? = nil,
        vereditoDoSistema: String? = nil,
        minhaDecisao: String? = nil,
        situacaoNoIfood: String? = nil,
        situacaoAtualizadaEm: String? = nil,
        foiJuntoComEntregaId: Int? = nil,
        origem: String? = nil,
        registradaEm: String
    ) {
        self.id = id
        self.valorCentavos = valorCentavos
        self.km = km
        self.minutos = minutos
        self.coleta = coleta
        self.paradas = paradas
        self.rsPorKm = rsPorKm
        self.vereditoDoSistema = vereditoDoSistema
        self.minhaDecisao = minhaDecisao
        self.situacaoNoIfood = situacaoNoIfood
        self.situacaoAtualizadaEm = situacaoAtualizadaEm
        self.foiJuntoComEntregaId = foiJuntoComEntregaId
        self.origem = origem
        self.registradaEm = registradaEm
    }

    enum CodingKeys: String, CodingKey {
        case id, valorCentavos, km, minutos, coleta, paradas, rsPorKm
        case vereditoDoSistema, minhaDecisao, situacaoNoIfood
        case situacaoAtualizadaEm, foiJuntoComEntregaId, origem, registradaEm
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(Int.self, forKey: .id) ?? 0
        valorCentavos = try c.decodeIfPresent(Int.self, forKey: .valorCentavos) ?? 0
        km = try c.decodeIfPresent(Double.self, forKey: .km) ?? 0
        minutos = try c.decodeIfPresent(Int.self, forKey: .minutos)
        coleta = try c.decodeIfPresent(String.self, forKey: .coleta)
        paradas = try c.decodeIfPresent([String].self, forKey: .paradas) ?? []
        rsPorKm = try c.decodeIfPresent(Double.self, forKey: .rsPorKm)
        vereditoDoSistema = try c.decodeIfPresent(String.self, forKey: .vereditoDoSistema)
        minhaDecisao = try c.decodeIfPresent(String.self, forKey: .minhaDecisao)
        situacaoNoIfood = try c.decodeIfPresent(String.self, forKey: .situacaoNoIfood)
        situacaoAtualizadaEm = try c.decodeIfPresent(String.self, forKey: .situacaoAtualizadaEm)
        foiJuntoComEntregaId = try c.decodeIfPresent(Int.self, forKey: .foiJuntoComEntregaId)
        origem = try c.decodeIfPresent(String.self, forKey: .origem)
        registradaEm = try c.decodeIfPresent(String.self, forKey: .registradaEm) ?? ""
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(valorCentavos, forKey: .valorCentavos)
        try c.encode(km, forKey: .km)
        try c.encodeIfPresent(minutos, forKey: .minutos)
        try c.encodeIfPresent(coleta, forKey: .coleta)
        try c.encode(paradas, forKey: .paradas)
        try c.encodeIfPresent(rsPorKm, forKey: .rsPorKm)
        try c.encodeIfPresent(vereditoDoSistema, forKey: .vereditoDoSistema)
        try c.encodeIfPresent(minhaDecisao, forKey: .minhaDecisao)
        try c.encodeIfPresent(situacaoNoIfood, forKey: .situacaoNoIfood)
        try c.encodeIfPresent(situacaoAtualizadaEm, forKey: .situacaoAtualizadaEm)
        try c.encodeIfPresent(foiJuntoComEntregaId, forKey: .foiJuntoComEntregaId)
        try c.encodeIfPresent(origem, forKey: .origem)
        try c.encode(registradaEm, forKey: .registradaEm)
    }
}

public struct Entry: Codable, Identifiable, Equatable, Sendable {
    public var id: Int
    public var tipo: String   // gorjeta | espera | divergencia | antecipacao | dinheiro | ajuste...
    public var valorCentavos: Int
    public var descricao: String?
    public var entregaId: Int?
    public var quando: String
    public var registradoEm: String?

    public init(
        id: Int,
        tipo: String,
        valorCentavos: Int,
        descricao: String? = nil,
        entregaId: Int? = nil,
        quando: String,
        registradoEm: String? = nil
    ) {
        self.id = id
        self.tipo = tipo
        self.valorCentavos = valorCentavos
        self.descricao = descricao
        self.entregaId = entregaId
        self.quando = quando
        self.registradoEm = registradoEm
    }

    enum CodingKeys: String, CodingKey {
        case id, tipo, valorCentavos, descricao, entregaId, quando, registradoEm
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(Int.self, forKey: .id) ?? 0
        tipo = try c.decodeIfPresent(String.self, forKey: .tipo) ?? ""
        valorCentavos = try c.decodeIfPresent(Int.self, forKey: .valorCentavos) ?? 0
        descricao = try c.decodeIfPresent(String.self, forKey: .descricao)
        entregaId = try c.decodeIfPresent(Int.self, forKey: .entregaId)
        quando = try c.decodeIfPresent(String.self, forKey: .quando) ?? ""
        registradoEm = try c.decodeIfPresent(String.self, forKey: .registradoEm)
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(tipo, forKey: .tipo)
        try c.encode(valorCentavos, forKey: .valorCentavos)
        try c.encodeIfPresent(descricao, forKey: .descricao)
        try c.encodeIfPresent(entregaId, forKey: .entregaId)
        try c.encode(quando, forKey: .quando)
        try c.encodeIfPresent(registradoEm, forKey: .registradoEm)
    }
}

public struct WeekStartPoint: Codable, Equatable, Sendable {
    public var semanaInicioSegunda: String
    public var jaFeitoForaDaquiCentavos: Int
    public var dinheiroEmMaoCentavos: Int

    public init(
        semanaInicioSegunda: String,
        jaFeitoForaDaquiCentavos: Int = 0,
        dinheiroEmMaoCentavos: Int = 0
    ) {
        self.semanaInicioSegunda = semanaInicioSegunda
        self.jaFeitoForaDaquiCentavos = jaFeitoForaDaquiCentavos
        self.dinheiroEmMaoCentavos = dinheiroEmMaoCentavos
    }

    enum CodingKeys: String, CodingKey {
        case semanaInicioSegunda, jaFeitoForaDaquiCentavos, dinheiroEmMaoCentavos
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        semanaInicioSegunda = try c.decodeIfPresent(String.self, forKey: .semanaInicioSegunda) ?? ""
        jaFeitoForaDaquiCentavos = try c.decodeIfPresent(Int.self, forKey: .jaFeitoForaDaquiCentavos) ?? 0
        dinheiroEmMaoCentavos = try c.decodeIfPresent(Int.self, forKey: .dinheiroEmMaoCentavos) ?? 0
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(semanaInicioSegunda, forKey: .semanaInicioSegunda)
        try c.encode(jaFeitoForaDaquiCentavos, forKey: .jaFeitoForaDaquiCentavos)
        try c.encode(dinheiroEmMaoCentavos, forKey: .dinheiroEmMaoCentavos)
    }
}

public struct ExportFile: Codable, Equatable, Sendable {
    public var exportadoEm: String?
    public var regras: Rules?
    public var pontosDePartidaPorSemana: [WeekStartPoint]
    public var entregas: [Delivery]
    public var lancamentos: [Entry]

    public init(
        exportadoEm: String? = nil,
        regras: Rules? = nil,
        pontosDePartidaPorSemana: [WeekStartPoint] = [],
        entregas: [Delivery] = [],
        lancamentos: [Entry] = []
    ) {
        self.exportadoEm = exportadoEm
        self.regras = regras
        self.pontosDePartidaPorSemana = pontosDePartidaPorSemana
        self.entregas = entregas
        self.lancamentos = lancamentos
    }

    enum CodingKeys: String, CodingKey {
        case exportadoEm, regras, pontosDePartidaPorSemana, entregas, lancamentos
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        exportadoEm = try c.decodeIfPresent(String.self, forKey: .exportadoEm)
        regras = try c.decodeIfPresent(Rules.self, forKey: .regras)
        pontosDePartidaPorSemana = try c.decodeIfPresent(
            [WeekStartPoint].self, forKey: .pontosDePartidaPorSemana) ?? []
        entregas = try c.decodeIfPresent([Delivery].self, forKey: .entregas) ?? []
        lancamentos = try c.decodeIfPresent([Entry].self, forKey: .lancamentos) ?? []
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(exportadoEm, forKey: .exportadoEm)
        try c.encodeIfPresent(regras, forKey: .regras)
        try c.encode(pontosDePartidaPorSemana, forKey: .pontosDePartidaPorSemana)
        try c.encode(entregas, forKey: .entregas)
        try c.encode(lancamentos, forKey: .lancamentos)
    }
}

public enum Importer {
    /// Importa mesclando por id: importar de novo não duplica.
    public static func merge(into base: ExportFile, _ incoming: ExportFile) -> ExportFile {
        var out = base
        if let r = incoming.regras { out.regras = r }
        var deliveryIds = Set(out.entregas.map(\.id))
        for d in incoming.entregas where !deliveryIds.contains(d.id) {
            out.entregas.append(d); deliveryIds.insert(d.id)
        }
        var entryIds = Set(out.lancamentos.map(\.id))
        for e in incoming.lancamentos where !entryIds.contains(e.id) {
            out.lancamentos.append(e); entryIds.insert(e.id)
        }
        var weeks = Set(out.pontosDePartidaPorSemana.map(\.semanaInicioSegunda))
        for w in incoming.pontosDePartidaPorSemana
        where !weeks.contains(w.semanaInicioSegunda) {
            out.pontosDePartidaPorSemana.append(w)
            weeks.insert(w.semanaInicioSegunda)
        }
        return out
    }

    /// Saldo da semana (meta): confirmado + pendente − dinheiro em mão.
    /// Aceita soma pendente na hora; fechada ajusta pro real; cancelada
    /// sai; rejeitada nunca soma. Lançamentos próprios visíveis.
    public static func weekSaldo(data: ExportFile, weekStart: Date) -> Int {
        let iso = ISO8601DateFormatter()
        var confirmed = 0, pending = 0, cash = 0
        for d in data.entregas where d.minhaDecisao == "aceitei" {
            guard let date = iso.date(from: d.registradaEm),
                  WeekMath.inWeek(date, weekStart: weekStart) else { continue }
            switch d.situacaoNoIfood {
            case "fechada": confirmed += d.valorCentavos
            case "cancelada": break
            default: pending += d.valorCentavos
            }
        }
        for e in data.lancamentos {
            guard let date = iso.date(from: e.quando),
                  WeekMath.inWeek(date, weekStart: weekStart) else { continue }
            if e.tipo == "dinheiro" { cash += abs(e.valorCentavos) }
            else if e.tipo != "antecipacao" { confirmed += e.valorCentavos }
        }
        return WeekMath.saldo(confirmed: confirmed, pending: pending, cash: cash)
    }
}
