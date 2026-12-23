import Foundation
import SwiftUI
import RotaCertaCore

/// Estado do app: dados locais (mesmo formato JSON da paginazinha),
/// importação sem duplicar, sincronização opcional com o servidor dele.
@MainActor
final class AppStore: ObservableObject {
    @Published var data = ExportFile()
    @Published var lastOffer: Offer?
    @Published var lastVerdict: JudgeResult?
    @Published var syncMessage: String?

    private var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("rotacerta-dados.json")
    }
    /// Caixa compartilhada com as extensões (App Group).
    static let appGroup = "group.br.com.paginazinha.rotacerta"

    init() { load(); drainSharedInbox() }

    func load() {
        guard let raw = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(ExportFile.self, from: raw)
        else { return }
        data = decoded
    }

    func save() {
        if let raw = try? JSONEncoder().encode(data) {
            try? raw.write(to: fileURL, options: .atomic)
        }
    }

    var rules: Rules { data.regras ?? Rules() }

    func importJSON(at url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let raw = try? Data(contentsOf: url),
              let incoming = try? JSONDecoder().decode(ExportFile.self, from: raw)
        else { syncMessage = "arquivo não reconhecido"; return }
        data = Importer.merge(into: data, incoming)
        save()
        syncMessage = "dados importados sem duplicar"
    }

    func exportJSON() -> URL? {
        var out = data
        out.exportadoEm = ISO8601DateFormatter().string(from: Date())
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("meus-dados-paginazinha-ios.json")
        guard let raw = try? JSONEncoder().encode(out),
              (try? raw.write(to: url)) != nil else { return nil }
        return url
    }

    /// Texto OCR (print, transmissão ou atalho) → oferta + veredito.
    func analyze(ocrText: String) {
        let offer = OfferParser.parse(ocrText)
        lastOffer = offer
        if offer.complete, let v = offer.valueCents, let km = offer.km {
            lastVerdict = Judge.judge(valueCents: v, km: km,
                                      minutes: offer.minutes,
                                      minRsPerKm: rules.minimoRsPorKm)
        } else { lastVerdict = nil }
    }

    /// Registra a decisão: aceita soma pendente na hora; rejeitada não soma.
    func register(decision: String, stackedOn baseId: Int? = nil) {
        guard let o = lastOffer, let v = o.valueCents, let km = o.km else { return }
        let nextId = (data.entregas.map(\.id).max() ?? 0) + 1
        data.entregas.append(Delivery(
            id: nextId, valorCentavos: v, km: km, minutos: o.minutes,
            coleta: o.pickup, paradas: o.stops,
            rsPorKm: Double(v) / 100.0 / km,
            vereditoDoSistema: lastVerdict?.verdict.rawValue,
            minhaDecisao: decision,
            situacaoNoIfood: decision == "aceitei" ? "pendente" : nil,
            foiJuntoComEntregaId: baseId, origem: "ios",
            registradaEm: ISO8601DateFormatter().string(from: Date())))
        save()
    }

    func weekSaldo() -> Int {
        Importer.weekSaldo(data: data,
                           weekStart: WeekMath.weekStart(of: Date()))
    }

    /// Prints/textos deixados pela extensão de compartilhamento e pela
    /// transmissão de tela na caixa do App Group.
    func drainSharedInbox() {
        guard let dir = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.appGroup) else { return }
        let inbox = dir.appendingPathComponent("inbox.txt")
        guard let text = try? String(contentsOf: inbox, encoding: .utf8),
              !text.isEmpty else { return }
        try? FileManager.default.removeItem(at: inbox)
        analyze(ocrText: text)
    }

    func handleIncoming(url: URL) {
        if url.isFileURL { importJSON(at: url) } else { drainSharedInbox() }
    }

    func syncNow(config: SyncConfig) async {
        let client = SyncClient(config: config)
        do {
            let remote = try await client.pull()
            data = Importer.merge(into: data, remote)
            try await client.push(data)
            save()
            syncMessage = "sincronizado"
        } catch {
            syncMessage = "sem sincronizar agora — dados salvos no aparelho"
        }
    }
}
