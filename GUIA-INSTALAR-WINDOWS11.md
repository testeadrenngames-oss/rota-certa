# RotaCerta iOS — guia curto (versão refeita do zero)

## 1. Subir o código novo no GitHub
O zip já vem com os arquivos na raiz. No repo
`testeadrenngames-oss/rota-certa`, o conteúdo precisa ficar assim na
primeira tela: `project.yml`, `Package.swift`, `App/`, `Sources/`,
`Tests/` e `.github/workflows/ios.yml`.

Atenção: upload pela web do GitHub NÃO sobrescreve arquivo que já
existe e pode ignorar a pasta oculta `.github`. O jeito sem erro:
apagar os arquivos antigos do repo (ou criar repo novo) e subir o
conteúdo do zip de uma vez. Conferir se `.github/workflows/ios.yml`
existe e se o nome dentro dele é "RotaCerta iOS - gerar IPA" — se
aparecer "iOS starter workflow", é o workflow velho do GitHub e ele
não gera IPA.

## 2. Gerar o IPA
Aba **Actions** → **RotaCerta iOS - gerar IPA** → **Run workflow** →
branch `main` → confirmar. Um run por vez: push novo cancela o
anterior na fila, então não precisa cancelar na mão.

Verde → abrir o run → **Artifacts** → baixar
`1.0.0-rotacerta-unsigned-ipa` (dentro vem o
`1.0.0-rotacerta-unsigned.ipa`).

Vermelho → mandar o log completo do passo que falhou. Run cancelado
na fila sem nenhum passo executado é espera de runner, não erro de
código: só rodar de novo.

## 3. Instalar no iPhone (SideStore, grátis)
1. No Windows 11, seguir a rota oficial atual do SideStore (iloader):
   LocalDevVPN no iPhone, iTunes instalado, iloader oficial, cabo +
   Confiar, login só dentro do iloader/SideStore (nunca em chat).
2. No iPhone: Ajustes → Privacidade e Segurança → Modo
   Desenvolvedor ligado; confiar no perfil em Ajustes → Geral → VPN e
   Gerenciamento de Dispositivo.
3. Passar o `.ipa` pro iPhone (Arquivos), abrir o SideStore com o
   LocalDevVPN ligado, My Apps → **+** → escolher o IPA. Ele assina
   com teu Apple ID grátis e instala.
4. A cada 7 dias: LocalDevVPN + Wi-Fi → SideStore → Refresh All.
   Limite do Apple ID grátis: 3 apps de sideload por vez (o SideStore
   conta como um).

## Limites honestos
- Sem vigia por cima do iFood no iOS: a leitura é por transmissão de
  tela (ReplayKit), print compartilhado e análise no app.
- Conta grátis pode recusar o App Group: aí o veredito por
  notificação da transmissão continua, mas o registro cai pro print
  analisado dentro do app.
- Primeira prova de compilação é o CI; primeira prova de uso é no
  teu iPhone.
