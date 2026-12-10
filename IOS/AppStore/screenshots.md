# Screenshots da App Store

## Tamanhos exigidos

O App Store Connect mostra os tamanhos obrigatórios ao criar a versão. Para app iPhone-only, o conjunto principal é:

| Display | Resolução | Obrigatório |
|---|---|---|
| iPhone 6.9" | 1320 × 2868 ou 1290 × 2796 | Sim |
| iPhone 6.5" | 1284 × 2778 ou 1242 × 2688 | Depende da exigência atual |
| iPad 13" | — | Não (app iPhone-only) |

Enviar de 3 a 10 imagens. A primeira é a que aparece na busca.

## Sugestão de telas

1. Frase da manhã em destaque.
2. Frase da tarde.
3. Histórico “Mais cedo hoje”.
4. Configurações → Notificações com o botão de teste.
5. Tema escuro / detalhe da assinatura.

## Como gerar

### Opção A — Simulador no CI (recomendado)

Adicionar um workflow manual que:

1. Compila para o simulador.
2. Instala o app no `iPhone 16 Pro Max` (6.9").
3. Usa um UI test ou `simctl` para abrir as telas.
4. Captura com `xcrun simctl io booted screenshot`.

### Opção B — iPhone físico + mockup

1. Capturar no iPhone 14 Pro (6.1").
2. Montar em um template 6.9" (1320 × 2868) com fundo escuro e moldura.
3. Não distorcer a interface; manter proporção e legibilidade.

## Cuidados

- Sem textos falsos, prêmios ou depoimentos inventados.
- Sem telas de outros apps.
- Manter o idioma português.
- Revisar se a frase exibida tem atribuição de autor.
