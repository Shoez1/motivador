# Publicação na App Store — Motivador Diário

Este diretório reúne o que falta para publicar o app iOS na App Store oficial.

## Situação atual

- O app iOS compila e roda no iPhone via xtool com conta Apple gratuita.
- A conta gratuita **não permite** publicar na App Store nem usar TestFlight.
- O CI (GitHub Actions) resolve o Mac para compilar, arquivar e enviar o build.
- O CI **não substitui** o Apple Developer Program pago (US$ 99/ano).

## Decisão de conta

- Tipo: **individual / pessoa física**.
- Não exige CNPJ nem D-U-N-S.
- O nome de vendedor exibido na App Store será o **nome legal** da conta Apple.
- “MTS Productions” pode ser usado como marca no app, no ícone, no copyright e na descrição.
- Para o vendedor ser “MTS Productions”, seria necessário conta **organização** com D-U-N-S e CNPJ. Não é o caminho escolhido.

## Passo a passo

### 1. Conta Apple Developer paga

1. Acesse <https://developer.apple.com/programs/enroll/>.
2. Entre com a mesma Apple ID usada no xtool (`mtsalt1@hotmail.com`) e confirme o 2FA.
3. Escolha **Individual / Sole Proprietor**.
4. Preencha nome legal, endereço e telefone. A Apple pode pedir documento com foto.
5. Pague US$ 99/ano com cartão internacional.
6. Aguarde a aprovação (normalmente 24–48 h; pode levar mais).
7. Em <https://developer.apple.com/account> → **Membership**, copie o **Team ID**.

### 2. App Store Connect

1. Aceite os contratos em <https://appstoreconnect.apple.com>.
2. Em **Certificates, Identifiers & Profiles → Identifiers**, registre `com.mtsproduction.motivador` se ainda não existir.
3. Em **Apps → + → New App**:
   - Plataforma: iOS
   - Nome: `Motivador Diário`
   - Idioma principal: Português (Brasil)
   - Bundle ID: `com.mtsproduction.motivador`
   - SKU: `motivador-diario-ios`
   - Acesso: acesso total
4. Preencha preço (grátis), categoria, classificação etária e os textos de `metadata-pt-BR.md`.

### 3. Chave de API do App Store Connect

1. Em **Users and Access → Integrations → App Store Connect API**.
2. Gere uma **Team Key** com função **App Manager**.
3. Anote o **Key ID** e o **Issuer ID**.
4. Baixe o arquivo `.p8` (só é possível baixar uma vez).

### 4. Secrets no GitHub

No repositório `Shoez1/motivador` → **Settings → Secrets and variables → Actions**, crie:

| Secret | Conteúdo |
|---|---|
| `APPLE_TEAM_ID` | Team ID da conta paga (10 caracteres) |
| `ASC_KEY_ID` | Key ID da chave de API |
| `ASC_ISSUER_ID` | Issuer ID da chave de API |
| `ASC_PRIVATE_KEY` | Conteúdo do `.p8` em Base64 |
| `MOTIVADOR_API_KEY` | Chave da API do Motivador (`x-api-key`), usada no build de release |

Para gerar o Base64 no Windows:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\caminho\AuthKey_XXXXXXXXXX.p8"))
```

Nunca commite o `.p8`, o `.p12` ou o `.mobileprovision`.

### 5. GitHub Pages (política de privacidade e suporte)

1. **Settings → Pages → Build and deployment → Source: GitHub Actions**.
2. Rode o workflow **Deploy Docs** (ou faça um push em `docs/`).
3. URLs esperadas:
   - Privacidade: `https://shoez1.github.io/motivador/privacy.html`
   - Suporte: `https://shoez1.github.io/motivador/support.html`

### 6. Validar o build no CI

O workflow **iOS Build** roda automaticamente em pushes para `main` que alterem `IOS/**`.
Ele compila o scheme `Motivador` para o simulador com Xcode real do macOS, sem assinatura.

Se falhar, baixe o artefato `xcodebuild-log` na aba **Actions**.

### 7. Gerar e enviar o build

1. Abra **Actions → iOS Release → Run workflow**.
2. Informe a versão de marketing (ex.: `1.1`) e o build (ex.: `1`). Cada upload precisa de um build novo.
3. O workflow:
   - importa a chave de API do App Store Connect;
   - injeta `MOTIVADOR_API_KEY` no Info.plist durante o archive;
   - arquiva com `xcodebuild`;
   - exporta o IPA com assinatura automática;
   - envia ao App Store Connect com `altool`;
   - guarda o IPA como artefato.
4. Se a assinatura automática falhar por limite de certificados, será necessário migrar para assinatura manual (certificado `.p12` + perfil App Store) armazenado em secrets.

### 8. TestFlight e revisão

1. Aguarde o processamento do build no App Store Connect.
2. Em **TestFlight**, teste no seu iPhone.
3. Na versão do app, selecione o build, preencha “Novidades”, screenshots e envie para revisão.
4. Em **App Review Information**, use as observações de `review-notes.md`.

## Checklist antes de enviar

- [ ] Conta Apple Developer paga aprovada.
- [ ] Team ID copiado.
- [ ] Bundle ID `com.mtsproduction.motivador` registrado.
- [ ] App criado no App Store Connect.
- [ ] Chave de API criada e secrets configurados.
- [ ] GitHub Pages publicado.
- [ ] Build do CI passando.
- [ ] IPA enviado e processado.
- [ ] Screenshots 6.9" anexadas.
- [ ] Política de privacidade e suporte acessíveis.
- [ ] Privacy labels preenchidos (Device ID, App Functionality, não vinculado, sem tracking).
- [ ] Classificação etária e categoria definidas.
- [ ] Revisão dos direitos das frases (fonte e atribuição).
- [ ] Teste de notificação validado no iPhone.

## Riscos conhecidos

- **Conta paga:** sem ela, não há App Store nem TestFlight. É o bloqueio principal.
- **Servidor:** o app depende de `motivador.sysdev2.serv00.net`. Se estiver fora do ar na revisão, o app pode parecer vazio. Recomenda-se um conjunto local de frases de fallback antes do envio.
- **Direitos de conteúdo:** as frases vêm do Pensador com atribuição de autor. Avaliar a origem e manter créditos visíveis.
- **Funcionalidade mínima:** apps de frases podem ser questionados pela diretriz 4.2. Histórico, notificações e cache offline ajudam; se houver rejeição, adicionar favoritos/compartilhamento/widget.
