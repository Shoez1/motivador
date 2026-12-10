# Privacidade no App Store Connect

## Rastreamento

- O app rastreia o usuário? **Não**
- Usa dados para rastreamento? **Não**
- Compartilha dados com data brokers? **Não**
- Publicidade de terceiros? **Não**
- SDKs de analytics/publicidade? **Nenhum**

## Dados coletados

| Tipo | Categoria | Finalidade | Vinculado ao usuário? | Rastreamento? |
|---|---|---|---|---|
| Device ID | Identificadores | App Functionality | Não | Não |

O identificador é um UUID aleatório criado pelo app, não é o IDFA/IDFV e não está ligado a uma conta.

## Retenção e exclusão

- Servidor: até 90 dias.
- Dispositivo: até desinstalar o app.
- Exclusão local: desinstalar o app.
- Exclusão no servidor: solicitar via suporte com o ID do dispositivo (ou aguardar a purga automática de 90 dias).

## Segurança

- HTTPS em todas as chamadas.
- Nenhum dado sensível (saúde, finanças, localização, contatos) é coletado.

## Manifesto de privacidade do app

O arquivo `IOS/Motivador/PrivacyInfo.xcprivacy` declara:

- `NSPrivacyTracking = false`
- `NSPrivacyCollectedDataTypes` → `DeviceID`, finalidade `AppFunctionality`, não vinculado, sem tracking.
- `NSPrivacyAccessedAPITypes` → `UserDefaults` (CA92.1).

Manter o manifesto e as respostas do App Store Connect consistentes.
