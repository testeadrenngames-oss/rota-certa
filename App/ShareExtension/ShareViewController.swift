import UIKit
import UniformTypeIdentifiers
import Vision

/// Compartilhar print → RotaCerta: OCR on-device, texto vai pra caixa
/// compartilhada e o app abre já com o veredito. Também serve de base
/// pro Atalho "Analisar print" (App Intents) no iOS.
final class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let item = extensionContext?.inputItems.first
                as? NSExtensionItem,
              let provider = item.attachments?.first else { finish() ; return }
        provider.loadItem(forTypeIdentifier: UTType.image.identifier) {
            [weak self] data, _ in
            var image: UIImage?
            if let url = data as? URL { image = UIImage(contentsOfFile: url.path) }
            if let raw = data as? Data { image = UIImage(data: raw) }
            guard let cg = image?.cgImage else { self?.finish(); return }
            let request = VNRecognizeTextRequest { req, _ in
                let text = (req.results as? [VNRecognizedTextObservation] ?? [])
                    .compactMap { $0.topCandidates(1).first?.string }
                    .joined(separator: "\n")
                if let dir = FileManager.default.containerURL(
                    forSecurityApplicationGroupIdentifier:
                        "group.br.com.paginazinha.rotacerta") {
                    try? text.write(
                        to: dir.appendingPathComponent("inbox.txt"),
                        atomically: true, encoding: .utf8)
                }
                self?.finish()
            }
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["pt-BR"]
            try? VNImageRequestHandler(cgImage: cg, options: [:])
                .perform([request])
        }
    }

    private func finish() {
        DispatchQueue.main.async {
            self.extensionContext?.completeRequest(returningItems: nil)
        }
    }
}
