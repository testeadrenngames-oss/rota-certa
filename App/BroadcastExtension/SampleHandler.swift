import ReplayKit
import Vision
import UserNotifications
import RotaCertaCore

/// Transmissão de tela (ReplayKit): é o "vigia" possível no iOS.
/// O usuário liga a transmissão, volta pro iFood; cada quadro é lido
/// com OCR on-device e, quando uma oferta nova aparece, o veredito
/// chega por notificação. Nada sai do aparelho.
/// Limites honestos: o iOS mostra o indicador de transmissão, a
/// extensão tem ~50 MB de memória e o usuário pode parar quando quiser.
final class SampleHandler: RPBroadcastSampleHandler {
    private var lastSignature = ""
    private var lastRun = Date.distantPast
    private let minRsPerKm = 1.5 // sincronizar com as regras do app

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer,
                                      with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video,
              Date().timeIntervalSince(lastRun) > 0.7,
              let pixel = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        lastRun = Date()

        let request = VNRecognizeTextRequest { [weak self] req, _ in
            let text = (req.results as? [VNRecognizedTextObservation] ?? [])
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: "\n")
            self?.handle(text: text)
        }
        request.recognitionLevel = .fast
        request.recognitionLanguages = ["pt-BR"]
        request.usesLanguageCorrection = false
        try? VNImageRequestHandler(cvPixelBuffer: pixel, options: [:])
            .perform([request])
    }

    private func handle(text: String) {
        guard OfferParser.looksLikeOffer(text) else { return }
        let offer = OfferParser.parse(text)
        guard offer.complete, offer.signature != lastSignature,
              let v = offer.valueCents, let km = offer.km else { return }
        lastSignature = offer.signature
        let result = Judge.judge(valueCents: v, km: km,
                                 minutes: offer.minutes,
                                 minRsPerKm: minRsPerKm)
        // Deixa o texto na caixa compartilhada pro app registrar.
        if let dir = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier:
                "group.br.com.paginazinha.rotacerta") {
            try? text.write(to: dir.appendingPathComponent("inbox.txt"),
                            atomically: true, encoding: .utf8)
        }
        let content = UNMutableNotificationContent()
        content.title = "RotaCerta: \(result.verdict.label)"
        content.body = "\(WeekMath.brl(cents: v)) · \(Judge.fmt(km)) km · "
            + "R$ \(Judge.fmt(result.rsPerKm))/km"
        content.sound = .default
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: UUID().uuidString,
                                  content: content, trigger: nil))
    }
}
