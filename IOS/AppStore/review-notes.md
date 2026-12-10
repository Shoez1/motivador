# App Review Information

## Observações para a Apple

O Motivador Diário não exige login, cadastro, compra ou assinatura.

Ao abrir o app, ele consulta uma API própria em `https://motivador.sysdev2.serv00.net/` para obter a frase do período (manhã ou tarde) e a salva localmente. As notificações são agendadas localmente no iPhone com `UNCalendarNotificationTrigger`, às 05:00 e 18:00 no fuso `America/Sao_Paulo`. O usuário pode permitir ou negar as notificações; o app continua funcionando.

### Como testar

1. Abra o app e aguarde a sincronização inicial.
2. A frase da manhã é liberada a partir das 05:00 (Brasília); a da tarde, a partir das 18:00. Antes disso, o servidor responde 404 e o app mostra a próxima janela prevista, mantendo o cache.
3. Abra **Configurações → Notificações** e toque em **Enviar notificação de teste**. Permita as notificações quando solicitado e tranque o iPhone por alguns segundos.
4. Ative **Mostrar botão “Sincronizar agora”** em **Configurações → Preferências** para testar a sincronização manual.

### Privacidade

O app envia apenas um UUID aleatório (`x-device-id`) e o período solicitado. Não envia nome, e-mail, localização, contatos, fotos ou IDFA. O servidor mantém os registros por até 90 dias. A política de privacidade está em `https://shoez1.github.io/motivador/privacy.html`.

### Conteúdo

As frases são citações curtas de autores diversos, exibidas com o nome do autor. O app não permite conteúdo gerado por usuários, compras, apostas, violência ou conteúdo adulto.

### Contato

Usar o e-mail e o telefone cadastrados na conta Apple Developer.
