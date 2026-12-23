import SwiftUI
import RotaCertaCore

// RotaCerta iOS — nativo SwiftUI. Sem vigia por cima do iFood (o iOS
// não permite overlay): análise por transmissão de tela (ReplayKit),
// print compartilhado/atalho e análise dentro do app com OCR on-device.
@main
struct RotaCertaApp: App {
    @StateObject private var store = AppStore()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store)
                .onOpenURL { url in store.handleIncoming(url: url) }
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            AnalyzeView()
                .tabItem { Label("Analisar", systemImage: "scope") }
            WeekView()
                .tabItem { Label("Semana", systemImage: "calendar") }
            HistoryView()
                .tabItem { Label("Histórico", systemImage: "list.bullet") }
            SettingsView()
                .tabItem { Label("Ajustes", systemImage: "gearshape") }
        }
    }
}
