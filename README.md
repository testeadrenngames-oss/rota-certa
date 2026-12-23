# RotaCerta iOS (nativo Swift/SwiftUI)

Versão iPhone do RotaCerta, refeita do zero depois dos runs #5–#10.
Sem vigia por cima do iFood (o iOS não permite overlay): análise por
transmissão de tela (ReplayKit) com veredito por notificação, print
compartilhado e análise dentro do app, tudo com OCR on-device
(Vision, pt-BR). Mesma lógica do Android: veredito por R$/km, saldo
da quarta = confirmado + pendente − dinheiro em mão, importação do
JSON da paginazinha sem duplicar, sincronização opcional com a
paginazinha hospedada.

Estrutura:
- `Sources/RotaCertaCore/` — núcleo puro (Foundation), testável com
  `swift test` em qualquer plataforma com Swift.
- `App/` — SwiftUI + extensões (Broadcast/Share), só compila com
  Xcode/macOS.
- `project.yml` — XcodeGen gera o `.xcodeproj`.
- `.github/workflows/ios.yml` — único workflow: testes, XcodeGen,
  build Release sem assinatura, IPA como artefato.

Regras que os runs ensinaram (não quebrar):
1. Todo struct público do core tem inicializador público explícito —
   o memberwise é interno e a App só enxergaria `init(from:)`.
2. Testes importam o core SEM `@testable`, igual à camada App.
3. `Form(content: { ... })` explícito, nunca `Form { ... }` puro.
4. Decode tolerante: chave opcional ausente não derruba a importação.
5. Info.plists completos (bundle id, executável, package type) e
   `SWIFT_VERSION` fixado no `project.yml`.

Instalar no iPhone: ver `GUIA-INSTALAR-WINDOWS11.md`.
Plano de distribuição: ver `PLANO-IOS.md`.
