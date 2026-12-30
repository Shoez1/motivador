# Motivador Diário

Aplicativos Android (Kotlin) e iOS (SwiftUI) + servidor REST (Node.js/Express + SQLite) que enviam frases motivacionais reais, com autor, sem repetição por dispositivo.

## Visão geral

- Os apps buscam duas frases por dia, no horário de Brasília:
  - **05:00**, período `manha`
  - **18:00**, período `tarde`
- O servidor mantém histórico por `device_id` e evita reenviar o mesmo texto para o mesmo aparelho.
- Os apps mantêm cache/histórico local. Sem conexão, exibem as frases já salvas.
- As frases são extraídas de páginas do Pensador.com (texto e autor), sem IA paga e sem lista fixa no servidor.

## Estrutura

- `app/`: aplicativo Android (Kotlin, Room, WorkManager, Retrofit)
- `IOS/`: aplicativo iOS (SwiftUI), com instruções próprias em [`IOS/README.md`](IOS/README.md)
- `server/`: servidor Node.js/Express + SQLite
- `docs/`: páginas estáticas de privacidade e suporte (GitHub Pages)

## Servidor

### Requisitos

- Node.js 18+ (20+ recomendado para rodar `npm test` com `node:test`)

### Instalação

```bash
cd server
npm install
```

### Configuração

Crie um arquivo `.env` em `server/` ou use variáveis de ambiente. A variável `API_KEY` é obrigatória: o servidor não inicia sem ela e não há chave padrão no código.

```env
PORT=8080
API_KEY=troque-esta-chave
SQLITE_PATH=./data/motivador.sqlite
RESEARCH_TIMEOUT_MS=12000
RESEARCH_USER_AGENT=Mozilla/5.0 (compatible; MotivadorDiario/1.8; +https://seu-dominio.com)
PENSADOR_BASE_URL=https://www.pensador.com
PENSADOR_CACHE_TTL_MS=21600000
PENSADOR_PAGE_LIMIT=12
PENSADOR_MIN_QUOTES=45
PENSADOR_MAX_EMPTY_ATTEMPTS=3
```

### Fonte das frases

- O servidor não guarda frases prontas no código.
- O servidor não usa IA paga nem gerador local para inventar frases.
- As frases são extraídas de páginas do Pensador.com, com texto e autor.
- `manha` prioriza páginas de motivação e bom dia.
- `tarde` prioriza reflexão, gratidão, paz e boa noite.
- O cache evita bater no site a cada requisição e o histórico por aparelho impede repetição.
- A coleta externa é feita gradualmente e funciona também em runtimes Node.js sem `fetch` global.

Páginas pesquisadas podem ser ajustadas:

```env
PENSADOR_PATHS_MANHA=frases_motivacionais,frases_de_motivacao,frases_de_bom_dia,mensagens_de_bom_dia,frases_de_reflexao
PENSADOR_PATHS_TARDE=frases_de_reflexao,frases_motivacionais,frases_de_gratidao,frases_de_paz,frases_de_boa_noite,mensagens_de_boa_noite
```

### Executar e testar

```bash
npm run dev
npm test
```

### Endpoints

- `GET http://localhost:8080/api/frase?periodo=manha`
- `GET http://localhost:8080/api/frase?periodo=tarde`
- `GET http://localhost:8080/api/teste`
- `GET http://localhost:8080/health`
- `GET https://motivador.sysdev2.serv00.net/api/frase?periodo=manha`
- `GET https://motivador.sysdev2.serv00.net/api/frase?periodo=tarde`
- `GET https://motivador.sysdev2.serv00.net/api/teste`

`/api/teste` pode ser aberto diretamente no navegador, sem headers. Use-o para confirmar que a API está online e conseguindo obter frases na fonte externa.

`/api/frase` é exclusivo do aplicativo e exige os headers que mantêm histórico individual por aparelho:

- `x-api-key: <API_KEY>`
- `x-device-id: <id-unico-do-dispositivo>`

Resposta:

```json
{
  "id": "quote-2026-05-24-manha-...",
  "texto": "...",
  "autor": "...",
  "tipo": "historica",
  "periodo": "manha"
}
```

## App Android

### Configuração

A API key não fica embutida no código. Informe `MOTIVADOR_API_KEY` em `local.properties` (fora do git) ou como variável de ambiente:

```properties
MOTIVADOR_API_KEY=sua-chave
```

`BASE_URL` fica em `app/src/main/java/com/motivador/diario/network/ApiConfig.kt`.

### Build e testes

```bash
gradlew.bat assembleRelease
gradlew.bat testDebugUnitTest
```

No Windows também é possível usar `COMPILAR-APK.bat`, que preserva a chave existente em `local.properties` ou lê `MOTIVADOR_API_KEY` do ambiente.

### Funcionalidades

- Frase de hoje em destaque, autor clicável (busca no Google), período e histórico do dia.
- Sincronização automática ao abrir/retomar o app e botão manual opcional.
- Notificação local com o texto completo da frase nos horários agendados.
- Fallback local quando o servidor não responde e ainda não há cache do período.
- Configurações com notificações (status e teste), ID do dispositivo, política de privacidade, suporte e versão.

### Agendamento

- O agendamento usa WorkManager com `PeriodicWorkRequest` (24h) e `initialDelay` calculado para o próximo 05:00/18:00 no fuso de Brasília.
- Se o app for forçado a parar ou sofrer restrições de bateria, o Android pode atrasar execuções. O WorkManager garante execução eventual.
- Um 404 no horário exato de liberação (antes de o servidor publicar a frase) é tentado novamente com backoff, até 3 tentativas.

## App iOS

Veja [`IOS/README.md`](IOS/README.md). Resumo:

- SwiftUI, iOS 16+, notificações locais agendadas às 05:00 e 18:00 (horário de Brasília) e sincronização via `BGAppRefreshTask`.
- A API key não fica no repositório: `Motivador/Info.plist` usa `$(MOTIVADOR_API_KEY)`, preenchido por build setting/secret; no build local via xtool, o valor fica em `xtool-config/Info.plist` (ignorado pelo git).
- Build no macOS/Xcode ou no Windows/WSL com xtool.

## Deploy no Serv00

- Use a pasta `server/` como projeto Node.js isolado para publicar no host.
- O Serv00 espera um `app.js` na raiz de `public_nodejs`; este repositório já inclui esse entrypoint.
- Depois de copiar os arquivos para `domains/motivador.sysdev2.serv00.net/public_nodejs/`, rode `npm install` e configure `API_KEY` no `.env` (ou variável de ambiente).
- Remova o arquivo padrão `public/index.html` criado pelo Serv00, senão a raiz `/` continuará mostrando a página padrão deles.
- Reinicie o domínio Node.js no painel do Serv00 ou via shell para carregar a aplicação nova.
- O servidor encerra de forma graciosa em `SIGINT`/`SIGTERM`, fechando o HTTP e o SQLite.
