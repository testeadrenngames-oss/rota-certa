import Foundation
import Vision
import UIKit

/// OCR on-device (Vision): nada sai do aparelho.
/// Request e handler nascem e morrem na fila de fundo — nada de objeto
/// Vision atravessando fronteira de concorrência (warnings dos runs).
enum OCRService {
    static func recognizeText(in image: UIImage) async -> String {
        guard let cg = image.cgImage else { return "" }
        return await withCheckedContinuation { cont in
            // perform pode chamar o completion E lançar: retomar uma vez só.
            let lock = NSLock()
            var resumed = false
            let resumeOnce: (String) -> Void = { text in
                lock.lock()
                let shouldResume = !resumed
                resumed = true
                lock.unlock()
                if shouldResume { cont.resume(returning: text) }
            }
            DispatchQueue.global(qos: .userInitiated).async {
                let request = VNRecognizeTextRequest { req, _ in
                    let lines = (req.results as? [VNRecognizedTextObservation] ?? [])
                        .compactMap { $0.topCandidates(1).first?.string }
                    resumeOnce(lines.joined(separator: "\n"))
                }
                request.recognitionLevel = .accurate
                request.recognitionLanguages = ["pt-BR"]
                request.usesLanguageCorrection = false
                let handler = VNImageRequestHandler(cgImage: cg, options: [:])
                do {
                    try handler.perform([request])
                } catch {
                    resumeOnce("")
                }
            }
        }
    }
}
