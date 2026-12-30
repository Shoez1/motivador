# Motivador Diário — iOS

Versão iOS (SwiftUI) do app Android **Motivador Diário**, usando a mesma API e o mesmo servidor.

## Funcionalidades

- Frase de hoje em destaque, com autor e período.
- Histórico das frases recebidas no dia.
- Sincronização automática ao abrir o app e ao voltar para o primeiro plano.
- Busca em dois períodos, no horário de Brasília: **05:00 (manhã)** e **18:00 (tarde)**.
- Cache local em JSON; sem internet, mostra as frases já salvas ou uma frase local de apoio quando ainda não há cache do período.
- Notificações locais agendadas todos os dias às **05:00** e **18:00** (horário de Brasília), com lembrete para abrir a frase do período.
- Botão manual "Sincronizar agora" opcional (Configurações).
- Tema escuro idêntico ao Android.

## Requisitos

O projeto pode ser compilado de duas formas:

### Windows + WSL + xtool (recomendado neste repositório)

- WSL2 com Ubuntu 24.04 (o disco da distribuição deve ficar em um drive com espaço, de preferência `X:`).
- Swift 6.4 para Linux (instalado com `swiftly`).
- `usbmuxd` e `libimobiledevice-utils` para instalar em um iPhone.
- [xtool](https://xtool.sh/documentation/xtool/) 1.24 ou superior.
- **Xcode 27.1.xip**, baixado de <https://developer.apple.com/download/all/?q=Xcode> com uma conta Apple. O xtool gera o SDK Darwin do iOS a partir desse arquivo.

### macOS + Xcode

- macOS com Xcode 15 ou superior.
- iOS 16.0+.
- Conta Apple para assinar e instalar no aparelho (o simulador não exige conta).

> **Status atual:** o app compila e instala no iPhone via xtool (conta Apple gratuita), com notificações locais e botão de teste. O projeto Xcode ainda será validado no macOS pelo CI do GitHub Actions; a publicação na App Store depende do Apple Developer Program pago. Veja `AppStore/README.md`.

## Build no Windows com xtool

Dentro do WSL:

```bash
cd /mnt/x/Projetos/APKs/motivador/IOS

# Uma única vez, com o caminho do Xcode baixado no Windows:
bash Tools/install_xtool_sdk.sh /mnt/x/Xcode/Xcode_27.1.xip
# Equivale a: xtool sdk install /mnt/x/Xcode/Xcode_27.1.xip --slim

# Compila para iPhone (arm64). O app fica em xtool/Motivador.app.
bash Tools/build_xtool.sh

# Opcional: release, assinado e empacotado como IPA.
xtool auth login
bash Tools/build_xtool.sh --configuration release --sign --ipa

# Instalar no iPhone conectado (veja a seção de conexão abaixo):
xtool devices
xtool install xtool/Motivador.ipa
```

O script `Tools/build_xtool.sh` só chama `xtool dev build`; ele não altera o projeto.

### Conectar o iPhone ao WSL

O xtool fala com o iPhone pelo `usbmuxd`. No Windows, o iTunes (ou o app **Apple Devices**) já mantém esse serviço em `127.0.0.1:27015`; o WSL precisa de um encaminhamento de porta.

1. Instale o iTunes ou o app **Apple Devices**, conecte o iPhone por USB, desbloqueie e toque em **Confiar neste computador**.
2. No iPhone, ative **Ajustes → Privacidade e Segurança → Modo de Desenvolvedor** e reinicie o aparelho (necessário para instalar apps de desenvolvimento).
3. Em um PowerShell **como Administrador**, na pasta do projeto, rode uma vez:

   ```powershell
   powershell -ExecutionPolicy Bypass -File Tools\setup_device_relay.ps1
   ```

4. No WSL, aponte o `usbmuxd` para o Windows e confirme que o aparelho aparece:

   ```bash
   export USBMUXD_SOCKET_ADDRESS="$(ip route list default | awk '{print $3}'):27015"
   ideviceinfo
   xtool devices
   ```

5. Rode o build assinado e instale:

   ```bash
   bash Tools/build_xtool.sh --configuration release --sign --ipa
   xtool install xtool/Motivador.ipa
   ```

Se o WSL ou o Windows reiniciarem e o IP do host mudar, execute o script de novo. Para remover a regra e o encaminhamento:

```powershell
powershell -ExecutionPolicy Bypass -File Tools\setup_device_relay.ps1 -Remove
```

> O login do `xtool auth login` é interativo e deve ser feito por você, no seu terminal: ele pede Apple ID + 2FA (conta gratuita) ou uma API key (conta paga). Nenhuma senha precisa ser enviada por chat.


### Estrutura usada pelo xtool

- `Package.swift`: expõe o produto de biblioteca `Motivador` consumido pelo xtool.
- `xtool.yml`: bundle ID, Info.plist, ícone e Privacy Manifest do build xtool.
- `xtool-config/Info.plist`: versão do Info.plist usada pelo xtool (o xtool preenche automaticamente as chaves de execução).
- `Motivador/Info.plist`: Info.plist completo usado pelo projeto Xcode.

> A API key real não é commitada: `Motivador/Info.plist` usa o placeholder `$(MOTIVADOR_API_KEY)` e o valor vem de build setting/secret. O `xtool-config/Info.plist` é local e ignorado pelo git; mantenha a chave apenas nele para builds xtool.

## CI e App Store

O repositório tem dois workflows em `.github/workflows/`:

- `ios-build.yml`: compila o scheme `Motivador` no simulador com o Xcode do macOS a cada push em `IOS/**`.
- `ios-release.yml`: manual; arquiva, exporta o IPA e envia ao App Store Connect com a chave de API.

A configuração da conta paga, secrets, metadados, privacidade e checklist está em [`AppStore/README.md`](AppStore/README.md). O CI não substitui o Apple Developer Program pago.

## Como rodar no Xcode

1. Abra `Motivador.xcodeproj` no Xcode.
2. Selecione o target **Motivador** → aba **Signing & Capabilities**.
3. Escolha seu **Team** e, se necessário, altere o **Bundle Identifier**.
4. Selecione um simulador ou iPhone e rode com **⌘R**.

Para instalar no aparelho, habilite o modo de desenvolvedor no iPhone e confie no certificado em Ajustes.

## Configuração

Os valores ficam em `Motivador/Info.plist` (Xcode) e `xtool-config/Info.plist` (xtool):

| Chave | Valor |
|---|---|
| `MOTIVADOR_BASE_URL` | `https://motivador.sysdev2.serv00.net/` (padrão no código) |
| `MOTIVADOR_API_KEY` | mesma chave usada pelo app Android; obrigatória em runtime |

No Xcode, informe a chave sem editá-la no Info.plist versionado:

```bash
xcodebuild -project Motivador.xcodeproj -scheme Motivador \
  MOTIVADOR_API_KEY=sua-chave build
# ou no Xcode: target Motivador > Build Settings > User-Defined > MOTIVADOR_API_KEY
```

No CI de release, configure o secret `MOTIVADOR_API_KEY` no GitHub (junto com os secrets do App Store Connect). Sem a chave, o app abre mas o servidor recusa as requisições (`401`).

O app envia `x-api-key` e `x-device-id` como o Android.

## Estrutura

```
Motivador/
  MotivadorApp.swift
  Models/Phrase.swift
  Services/
    APIClient.swift
    BackgroundRefresh.swift
    DeviceIdentity.swift
    NotificationScheduler.swift
    PhraseStore.swift
    SyncService.swift
  Support/Theme.swift
  ViewModels/MainViewModel.swift
  Views/
    MainView.swift
    SettingsView.swift
  Assets.xcassets/
  Info.plist
  PrivacyInfo.xcprivacy
Package.swift
xtool.yml
xtool-config/Info.plist (gerado localmente; ignorado pelo git)
AppStore/
  README.md
  metadata-pt-BR.md
  review-notes.md
  privacy-answers.md
  screenshots.md
```

A pasta `Tools/` contém apenas scripts auxiliares (build xtool, geração do ícone e checagem de sintaxe), não faz parte do app.

## Notificações no iOS

O Android usa `WorkManager` para acordar às 05:00/18:00, buscar e notificar. O iOS não permite executar código em segundo plano no horário exato de forma confiável (`BGAppRefreshTask` é oportunista), então o app usa notificações locais agendadas com `UNCalendarNotificationTrigger`:

- Dois avisos recorrentes por dia, às **05:00** e **18:00** no fuso `America/Sao_Paulo`, mesmo que o iPhone esteja em outro fuso.
- O texto do aviso é um lembrete ("Sua nova frase já está disponível"); a frase completa aparece ao abrir o app, que sincroniza na hora.
- O agendamento é refeito ao abrir o app, ao voltar para o primeiro plano e ao entrar em segundo plano.
- Em **Configurações → Notificações** há um botão para enviar uma notificação de teste.

Para a frase completa aparecer na própria notificação, seria necessário **push (APNs)** com o servidor enviando o conteúdo no horário exato. Essa parte não está incluída porque exige chave APNs e alteração no servidor.

## Limitações conhecidas

- Build xtool verificado com Xcode 27.3 beta 2 (SDK `iPhoneOS27.3`).
- A notificação diária é um lembrete: o iOS não garante execução em segundo plano no horário exato para buscar e exibir a frase completa. Para isso seria necessário APNs.
- A API key fica embutida no app, assim como no Android.
- O ícone do build xtool é copiado como PNG (`iconPath`); o catálogo de assets completo é usado apenas pelo build Xcode.
- Sem testes automatizados nesta primeira versão.
