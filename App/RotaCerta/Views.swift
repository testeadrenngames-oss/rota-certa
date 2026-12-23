import SwiftUI
import PhotosUI
import ReplayKit
import UIKit
import UniformTypeIdentifiers
import RotaCertaCore

struct AnalyzeView: View {
    @EnvironmentObject var store: AppStore
    @State private var photo: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Transmissão de tela: o iOS não deixa vigia por cima do
                // iFood, mas a transmissão (ReplayKit) enxerga a oferta e
                // devolve o veredito por notificação.
                BroadcastPicker()
                    .frame(height: 52)
                Text("liga a transmissão, volta pro iFood e a oferta é lida sozinha")
                    .font(.footnote).foregroundStyle(.secondary)

                PhotosPicker(selection: $photo, matching: .images) {
                    Label("Analisar print", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .onChange(of: photo) { item in
                    Task {
                        guard let item,
                              let data = try? await item.loadTransferable(type: Data.self),
                              let image = UIImage(data: data) else { return }
                        store.analyze(ocrText: await OCRService.recognizeText(in: image))
                    }
                }

                if let verdict = store.lastVerdict, let offer = store.lastOffer {
                    VerdictCard(offer: offer, verdict: verdict)
                    HStack {
                        Button("Aceitei") { store.register(decision: "aceitei") }
                            .buttonStyle(.borderedProminent)
                        Button("Rejeitei") { store.register(decision: "rejeitei") }
                            .buttonStyle(.bordered)
                    }
                } else if store.lastOffer != nil {
                    Text("não li valor e km do card — confere o print")
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
            .navigationTitle("RotaCerta")
            .onAppear { store.drainSharedInbox() }
        }
    }
}

struct VerdictCard: View {
    @EnvironmentObject var store: AppStore
    let offer: Offer
    let verdict: JudgeResult
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verdict.verdict.label)
                .font(.largeTitle.bold())
                .foregroundStyle(verdict.verdict == .aceita ? .green
                                 : verdict.verdict == .pensar ? .orange : .red)
            Text(Judge.why(valueCents: offer.valueCents ?? 0, km: offer.km ?? 0,
                           minutes: offer.minutes,
                           minRsPerKm: store.rules.minimoRsPorKm,
                           result: verdict, pickup: offer.pickup,
                           stops: offer.stops))
                .font(.callout)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

/// Botão oficial de iniciar transmissão (extensão BroadcastExtension).
struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(
            frame: CGRect(x: 0, y: 0, width: 60, height: 52))
        picker.preferredExtension = "br.com.paginazinha.rotacerta.broadcast"
        picker.showsMicrophoneButton = false
        return picker
    }
    func updateUIView(_ view: RPSystemBroadcastPickerView, context: Context) {}
}

struct WeekView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        let saldo = store.weekSaldo()
        let rules = store.rules
        NavigationStack {
            VStack(spacing: 12) {
                Text("Saldo da quarta").font(.headline)
                Text(WeekMath.brl(cents: saldo)).font(.largeTitle.bold())
                Text(WeekMath.rhythm(saldo: saldo,
                                     goalMin: rules.metaMinimaSemanalCentavos,
                                     goalTarget: rules.metaSemanalCentavos,
                                     daysLeft: WeekMath.daysLeft(now: Date())))
                ProgressView(
                    value: Double(min(max(saldo, 0), rules.metaSemanalCentavos)),
                    total: Double(max(rules.metaSemanalCentavos, 1)))
                Text("mínimo \(WeekMath.brl(cents: rules.metaMinimaSemanalCentavos))"
                     + " · alvo \(WeekMath.brl(cents: rules.metaSemanalCentavos))")
                    .font(.footnote).foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("Semana")
        }
    }
}

struct HistoryView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        NavigationStack {
            List(store.data.entregas.reversed()) { d in
                VStack(alignment: .leading) {
                    Text("\(WeekMath.brl(cents: d.valorCentavos)) · "
                         + "\(Judge.fmt(d.km)) km · \(d.minhaDecisao ?? "-")")
                    if let coleta = d.coleta {
                        Text(coleta).font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Histórico")
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @State private var importing = false
    @State private var serverURL = ""
    @State private var nome = ""
    @State private var pin = ""

    var body: some View {
        NavigationStack {
            // Form(content:) explícito: o Form { } puro é ambíguo com o
            // init(FormStyleConfiguration) no Xcode atual (run #8).
            Form(content: {
                Section("Dados") {
                    Button("Importar JSON da paginazinha") { importing = true }
                    if let url = store.exportJSON() {
                        ShareLink(item: url) { Text("Exportar dados") }
                    }
                }
                Section("Sincronização (paginazinha hospedada)") {
                    TextField("URL do servidor (https)", text: $serverURL)
                        .textInputAutocapitalization(.never)
                    TextField("Nome", text: $nome)
                    SecureField("PIN", text: $pin)
                    Button("Sincronizar agora") {
                        Task {
                            await store.syncNow(config: SyncConfig(
                                baseURL: serverURL, nome: nome, pin: pin))
                        }
                    }
                }
                if let msg = store.syncMessage {
                    Section { Text(msg) }
                }
            })
            .navigationTitle("Ajustes")
            .fileImporter(isPresented: $importing,
                          allowedContentTypes: [.json]) { result in
                if case .success(let url) = result { store.importJSON(at: url) }
            }
        }
    }
}
