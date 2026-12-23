import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Sincronização com a paginazinha hospedada (mesmo servidor do Android):
/// URL base + nome + PIN viram token; só HTTPS; offline-first — a fila
/// local guarda e envia quando houver rede. Sem servidor configurado,
/// o app funciona 100% local e a ponte é o JSON de exportação.
public struct SyncConfig: Codable, Equatable, Sendable {
    public var baseURL: String   // ex.: https://paginazinha.vercel.app
    public var nome: String
    public var pin: String       // guardar no Keychain na camada App

    public init(baseURL: String = "", nome: String = "", pin: String = "") {
        self.baseURL = baseURL
        self.nome = nome
        self.pin = pin
    }

    public var isConfigured: Bool {
        baseURL.hasPrefix("https://") && !nome.isEmpty && !pin.isEmpty
    }

    enum CodingKeys: String, CodingKey { case baseURL, nome, pin }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        baseURL = try c.decodeIfPresent(String.self, forKey: .baseURL) ?? ""
        nome = try c.decodeIfPresent(String.self, forKey: .nome) ?? ""
        pin = try c.decodeIfPresent(String.self, forKey: .pin) ?? ""
    }
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(baseURL, forKey: .baseURL)
        try c.encode(nome, forKey: .nome)
        try c.encode(pin, forKey: .pin)
    }
}

public enum SyncError: Error, Equatable, Sendable {
    case notConfigured, http(Int), badResponse
}

/// Imutável depois de criado (config + URLSession são thread-safe),
/// por isso @unchecked Sendable é seguro aqui.
public final class SyncClient: @unchecked Sendable {
    private let config: SyncConfig
    private let session: URLSession
    public init(config: SyncConfig, session: URLSession = .shared) {
        self.config = config; self.session = session
    }

    private func request(path: String, method: String, body: Data?) throws -> URLRequest {
        guard config.isConfigured,
              let url = URL(string: config.baseURL + path) else {
            throw SyncError.notConfigured
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(config.nome, forHTTPHeaderField: "X-RotaCerta-Nome")
        req.setValue(config.pin, forHTTPHeaderField: "X-RotaCerta-Pin")
        req.httpBody = body
        return req
    }

    /// Baixa o estado do servidor (syncPull da paginazinha hospedada).
    public func pull() async throws -> ExportFile {
        let (data, resp) = try await session.data(
            for: try request(path: "/api/sync/pull", method: "GET", body: nil))
        guard let http = resp as? HTTPURLResponse else { throw SyncError.badResponse }
        guard http.statusCode == 200 else { throw SyncError.http(http.statusCode) }
        return try JSONDecoder().decode(ExportFile.self, from: data)
    }

    /// Envia o estado local (syncPush, idempotente por id no servidor).
    public func push(_ state: ExportFile) async throws {
        let body = try JSONEncoder().encode(state)
        let (_, resp) = try await session.data(
            for: try request(path: "/api/sync/push", method: "POST", body: body))
        guard let http = resp as? HTTPURLResponse else { throw SyncError.badResponse }
        guard (200..<300).contains(http.statusCode) else {
            throw SyncError.http(http.statusCode)
        }
    }
}
