import XCTest
// SEM @testable de propósito: estes testes enxergam o core exatamente
// como a camada App enxerga. Foi o @testable que escondeu a falta de
// inicializadores públicos e quebrou os runs #5–#9 no CI.
import RotaCertaCore

final class CoreTests: XCTestCase {
    func testJudgeBands() {
        XCTAssertEqual(Judge.judge(valueCents: 1500, km: 10, minutes: nil,
                                   minRsPerKm: 1.5).verdict, .aceita)
        XCTAssertEqual(Judge.judge(valueCents: 1300, km: 10, minutes: nil,
                                   minRsPerKm: 1.5).verdict, .pensar)
        XCTAssertEqual(Judge.judge(valueCents: 1000, km: 10, minutes: nil,
                                   minRsPerKm: 1.5).verdict, .rejeita)
        // R$/h baixo rebaixa aceita pra pensar
        XCTAssertEqual(Judge.judge(valueCents: 1500, km: 10, minutes: 60,
                                   minRsPerKm: 1.5).verdict, .pensar)
    }

    func testSaldoExcludesCash() {
        // Semana 21–27/12/2026 real: ganhos 68,26 − dinheiro 40,98 = 27,28
        XCTAssertEqual(WeekMath.saldo(confirmed: 6826, pending: 0, cash: 4098), 2728)
        XCTAssertEqual(WeekMath.brl(cents: 2728), "R$ 27,28")
        XCTAssertEqual(WeekMath.brl(cents: 115000), "R$ 1.150,00")
    }

    func testParserOfferCard() {
        let text = """
        Chegou nova rota
        R$ 15,60
        Valor da rota
        8,2 km
        18 min
        Restaurante Exemplo
        Quadra 206 Sul Alameda 6
        1) Q. 804 Sul Alameda 2
        Aceitar
        """
        XCTAssertTrue(OfferParser.looksLikeOffer(text))
        let o = OfferParser.parse(text)
        XCTAssertEqual(o.valueCents, 1560)
        XCTAssertEqual(o.km ?? 0, 8.2, accuracy: 0.001)
        XCTAssertEqual(o.minutes, 18)
        XCTAssertEqual(o.stops.count, 1)
        XCTAssertTrue(o.complete)
    }

    func testImportMergeNoDuplicates() {
        var a = ExportFile()
        a.entregas = [Delivery(id: 1, valorCentavos: 1000, km: 5,
                               registradaEm: "2026-12-21T12:00:00Z")]
        let merged = Importer.merge(into: a, a)
        XCTAssertEqual(merged.entregas.count, 1)
    }

    func testWeakDestination() {
        XCTAssertTrue(Judge.destinationWeak(stops: ["Q. 1006 Sul"]))
        XCTAssertTrue(Judge.destinationWeak(stops: ["Taquaralto"]))
        XCTAssertFalse(Judge.destinationWeak(stops: ["Q. 206 Sul"]))
    }

    // MARK: - Regressão da API pública (runs #5–#9)
    // Cada struct público do core precisa ser construível daqui de fora.

    func testPublicRulesInitializer() {
        let rules = Rules()
        XCTAssertEqual(rules.minimoRsPorKm, 1.5)
        XCTAssertEqual(rules.metaSemanalCentavos, 115_000)
        XCTAssertEqual(rules.metaMinimaSemanalCentavos, 100_000)
    }

    func testPublicDeliveryInitializer() {
        let delivery = Delivery(
            id: 42,
            valorCentavos: 1560,
            km: 8.2,
            registradaEm: "2026-12-21T12:00:00Z"
        )
        XCTAssertEqual(delivery.id, 42)
        XCTAssertEqual(delivery.valorCentavos, 1560)
        XCTAssertEqual(delivery.km, 8.2)
        XCTAssertEqual(delivery.paradas, [])
        XCTAssertNil(delivery.minutos)
        XCTAssertNil(delivery.coleta)
    }

    func testPublicEntryInitializer() {
        let entry = Entry(id: 3, tipo: "dinheiro", valorCentavos: -4098,
                          quando: "2026-12-21T12:25:00Z")
        XCTAssertEqual(entry.tipo, "dinheiro")
        XCTAssertEqual(entry.valorCentavos, -4098)
        XCTAssertNil(entry.descricao)
        XCTAssertNil(entry.entregaId)
        XCTAssertNil(entry.registradoEm)
    }

    func testPublicWeekStartPointInitializer() {
        let point = WeekStartPoint(semanaInicioSegunda: "2026-12-21")
        XCTAssertEqual(point.jaFeitoForaDaquiCentavos, 0)
        XCTAssertEqual(point.dinheiroEmMaoCentavos, 0)
    }

    func testPublicExportFileInitializer() {
        let empty = ExportFile()
        XCTAssertNil(empty.exportadoEm)
        XCTAssertNil(empty.regras)
        XCTAssertTrue(empty.entregas.isEmpty)
        XCTAssertTrue(empty.lancamentos.isEmpty)
        XCTAssertTrue(empty.pontosDePartidaPorSemana.isEmpty)

        let full = ExportFile(exportadoEm: "2026-12-21T12:00:00Z",
                              regras: Rules(),
                              entregas: [Delivery(id: 1, valorCentavos: 1000,
                                                  km: 5,
                                                  registradaEm: "2026-12-21T12:00:00Z")])
        XCTAssertEqual(full.entregas.count, 1)
        XCTAssertEqual(full.regras?.minimoRsPorKm, 1.5)
    }

    func testPublicOfferInitializer() {
        let empty = Offer()
        XCTAssertNil(empty.valueCents)
        XCTAssertEqual(empty.stops, [])
        XCTAssertFalse(empty.complete)

        let offer = Offer(valueCents: 1560, km: 8.2, minutes: 18,
                          pickup: "Restaurante Exemplo",
                          stops: ["Q. 804 Sul Alameda 2"])
        XCTAssertTrue(offer.complete)
        XCTAssertEqual(offer.stops.count, 1)
    }

    func testPublicJudgeResultInitializer() {
        let result = JudgeResult(verdict: .aceita, rsPerKm: 1.9)
        XCTAssertEqual(result.verdict, .aceita)
        XCTAssertEqual(result.verdict.label, "ACEITA")
        XCTAssertNil(result.rsPerHour)
    }

    func testPublicSyncConfigInitializer() {
        let empty = SyncConfig()
        XCTAssertEqual(empty.baseURL, "")
        XCTAssertEqual(empty.nome, "")
        XCTAssertEqual(empty.pin, "")
        XCTAssertFalse(empty.isConfigured)

        let config = SyncConfig(baseURL: "https://paginazinha.vercel.app",
                                nome: "jonatas", pin: "1234")
        XCTAssertEqual(config.baseURL, "https://paginazinha.vercel.app")
        XCTAssertEqual(config.nome, "jonatas")
        XCTAssertEqual(config.pin, "1234")
        XCTAssertTrue(config.isConfigured)

        // SyncClient também precisa ser construível de fora do módulo.
        _ = SyncClient(config: config)
    }

    // MARK: - Codable tolerante e round-trip

    func testDeliveryEncodingAndDecoding() throws {
        let delivery = Delivery(
            id: 7,
            valorCentavos: 1000,
            km: 5,
            registradaEm: "2026-12-21T12:00:00Z"
        )
        let data = try JSONEncoder().encode(delivery)
        let decoded = try JSONDecoder().decode(Delivery.self, from: data)
        XCTAssertEqual(decoded, delivery)
    }

    func testSyncConfigEncodingAndDecoding() throws {
        let config = SyncConfig(baseURL: "https://paginazinha.vercel.app",
                                nome: "jonatas", pin: "1234")
        let data = try JSONEncoder().encode(config)
        let decoded = try JSONDecoder().decode(SyncConfig.self, from: data)
        XCTAssertEqual(decoded, config)
        XCTAssertTrue(decoded.isConfigured)
    }

    func testTolerantDecodingMissingOptionalKeys() throws {
        // JSON antigo/parcial da paginazinha: sem paradas, sem opcionais.
        let json = """
        {"entregas":[{"id":9,"valorCentavos":1560,"km":8.2,
        "registradaEm":"2026-12-21T12:00:00Z"}],
        "lancamentos":[{"id":2,"tipo":"dinheiro","valorCentavos":-4098,
        "quando":"2026-12-21T12:25:00Z"}],
        "pontosDePartidaPorSemana":[{"semanaInicioSegunda":"2026-12-21"}],
        "regras":{}}
        """
        let file = try JSONDecoder().decode(ExportFile.self,
                                            from: Data(json.utf8))
        XCTAssertEqual(file.entregas.count, 1)
        XCTAssertEqual(file.entregas[0].paradas, [])
        XCTAssertEqual(file.lancamentos.count, 1)
        XCTAssertEqual(file.pontosDePartidaPorSemana[0].dinheiroEmMaoCentavos, 0)
        XCTAssertEqual(file.regras?.minimoRsPorKm, 1.5)
        XCTAssertEqual(file.regras?.metaSemanalCentavos, 115_000)
    }

    func testExportFileRoundTrip() throws {
        var file = ExportFile(exportadoEm: "2026-12-21T12:00:00Z",
                              regras: Rules())
        file.entregas = [Delivery(id: 1, valorCentavos: 1560, km: 8.2,
                                  paradas: ["Q. 804 Sul"],
                                  minhaDecisao: "aceitei",
                                  situacaoNoIfood: "pendente",
                                  registradaEm: "2026-12-21T12:00:00Z")]
        file.lancamentos = [Entry(id: 1, tipo: "dinheiro",
                                  valorCentavos: -4098,
                                  quando: "2026-12-21T12:25:00Z")]
        let data = try JSONEncoder().encode(file)
        let decoded = try JSONDecoder().decode(ExportFile.self, from: data)
        XCTAssertEqual(decoded, file)
    }
}
