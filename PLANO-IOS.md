# RotaCerta iOS — plano pra colocar no ar

Data: 21/12/2026. Aparelho alvo: iPhone 15 do Jonatas. Nada foi
publicado e nenhuma conta foi criada — contas e publicação são dele.

## O que o app iOS faz (e o que não dá)

Não existe vigia por cima do iFood no iOS: overlay/acessibilidade de
outro app é proibido pelo sistema. Usamos tudo que dá:

1. **Transmissão de tela (ReplayKit)** — liga a transmissão dentro do
   RotaCerta, volta pro iFood; a extensão lê cada quadro com OCR
   on-device (Vision, pt-BR), detecta a oferta com o mesmo gatilho
   largo do Android e manda o veredito por notificação. Limites
   honestos: indicador de transmissão visível, extensão com ~50 MB
   de memória, ele pode parar quando quiser, bateria gasta mais.
2. **Print compartilhado** — compartilhar o print → "Analisar no
   RotaCerta" (Share Extension) ou Atalhos; OCR e veredito na hora.
3. **Análise dentro do app** — escolher print da galeria, veredito com
   o porquê linha a linha, registrar aceitei/rejeitei (aceita soma
   pendente na hora, rejeitada nunca soma, stacked ligado à base).
4. **Mesma lógica do Android** — Judge (R$/km contra mínimo R$ 1,50,
   faixa pensar a 85%, rebaixamento R$/h < 25, destino fraco),
   WeekMath (semana seg–dom, saldo da quarta = confirmado + pendente
   − dinheiro em mão, metas R$ 1.000/R$ 1.150), OfferParser (card só,
   lista numerada manda nas paradas, sem duplicar).
5. **Dados** — importa o `meus-dados-paginazinha-*.json` atual sem
   duplicar (mescla por id), exporta no mesmo formato, e sincroniza
   com a paginazinha hospedada (URL + nome + PIN, só HTTPS,
   offline-first) quando ele publicar o servidor na Vercel dele.

## Rotas de distribuição comparadas (custos/limites reais, dez/2026)

| Rota | Custo | Limites | Serve pra |
|---|---|---|---|
| **SideStore** (sideload, Apple ID grátis) | R$ 0 | Assinatura expira em **7 dias** (renova no iPhone, sem PC, depois da configuração inicial com PC uma vez); máx. **3 apps** sideload por aparelho (SideStore conta como 1); 10 App IDs/semana | **Uso pessoal dele agora** |
| **AltStore Classic** (sideload) | R$ 0 | Mesmos 7 dias/3 apps; renovação precisa do PC com AltServer na mesma rede (ou Remote AltServer) | Alternativa ao SideStore |
| **Sideloadly** | R$ 0 | Mesmos 7 dias/3 apps; PC com cabo toda semana | Instalação avulsa |
| **AltStore PAL Brasil** (marketplace oficial) | **US$ 99/ano** (Apple Developer) + notarização; AltStore 0% de comissão; Apple cobra 5% só sobre venda digital (app grátis = nada) | Sem expiração de 7 dias, sem limite de 3 apps; exige iOS 26.5+, conta App Store brasileira, estar no Brasil; hospedar o pacote e a fonte JSON | **Colocar no ar pra outros entregadores no Brasil** sem App Store |
| **TestFlight** | US$ 99/ano (incluído) | Até 100 testadores internos, 10.000 externos (1ª build externa passa por revisão); **cada build expira em 90 dias** | Beta fechado |
| **App Store** | US$ 99/ano | Revisão completa da Apple; app de leitura de tela de outro app pode esbarrar em diretriz — declarar uso pessoal/ferramenta do entregador, sem automatizar aceite | Público geral, se aprovar |

Fontes: AltStore para desenvolvedores (PAL x Classic, US$ 99/ano,
notarização, 5%); 9to5Mac/Tecnoblog (PAL no Brasil desde 18/06/2026,
iOS 26.5+, acordo CADE); documentação TestFlight (100/10.000/90 dias);
guias SideStore/AltStore (7 dias, 3 apps, 10 App IDs).

## Rota recomendada (em fases, custo zero primeiro)

**Fase 1 — agora, R$ 0:** SideStore no iPhone dele (PC Windows dele
uma vez pra configuração/pairing, Developer Mode ligado), IPA
compilado no CI (abaixo), renovar a assinatura 1x por semana com um
toque. Prova real: transmissão ligada com iFood tocando oferta.

**Fase 2 — quando fizer sentido, US$ 99/ano:** Apple Developer no
nome dele → TestFlight pra testar sem expiração semanal e/ou
**AltStore PAL Brasil** pra distribuir pra outros entregadores
(notarização é revisão mais leve que App Store; app grátis não paga
os 5%). App Store só depois, se quiser alcance máximo.

Não recomendo pagar US$ 99 agora: com a dívida atual, a fase 1 prova
o app de graça. A conta paga entra quando o iOS virar produto.

## Build sem Mac (ele não tem Mac)

- **GitHub Actions** (workflow incluído): runner macOS compila e roda
  os testes. Repo público = minutos macOS grátis; privado =
  ~US$ 0,062/min com US$ 12/mês incluídos no Free (~190 min).
- **Codemagic** (yaml incluído): minutos macOS grátis/mês pra conta
  pessoal (conferir cota atual) e ferramentas de assinatura prontas.
- Xcode Cloud exige conta paga (25 h/mês incluídas nela).

## O que exige Mac/Xcode/conta dele (declarado)

- Neste ambiente Linux **não há Swift nem Xcode**: o núcleo puro
  (Judge/WeekMath/OfferParser/Models/Sync) está escrito pra compilar
  e testar com `swift test` em qualquer máquina com Swift, e a camada
  SwiftUI/ReplayKit/Vision só compila em macOS/Xcode (CI acima).
  Nenhuma compilação foi executada aqui — primeira prova é o CI.
- Assinar o IPA: Apple ID dele (grátis, via SideStore) ou conta
  Developer paga dele. Senha/certificado nunca em chat nem em repo.
- App Group (caixa compartilhada app↔extensões) precisa confirmar no
  Apple ID grátis na primeira instalação; se o perfil grátis recusar,
  cai pra análise só dentro do app + print, sem perder dados.
- Publicar (TestFlight/PAL/App Store) é ação dele, com a conta dele.

## Próximos passos dele

1. Criar repo (GitHub) e subir esta pasta → CI compila e testa.
2. Instalar SideStore seguindo o guia oficial (PC uma vez).
3. Instalar o IPA, importar o JSON de dados, ligar a transmissão e
   testar com oferta real do iFood/Mais Entregas.
4. Me mandar o resultado/foto do erro que eu corrijo.
