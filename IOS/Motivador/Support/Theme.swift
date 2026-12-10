import SwiftUI

enum Theme {
    static let background = Color(red: 0x12 / 255, green: 0x12 / 255, blue: 0x12 / 255)
    static let card = Color(red: 0x1E / 255, green: 0x1E / 255, blue: 0x1E / 255)
    static let textPrimary = Color.white
    static let textSecondary = Color(red: 0xB3 / 255, green: 0xB3 / 255, blue: 0xB3 / 255)
    static let accent = Color(red: 0xBB / 255, green: 0x86 / 255, blue: 0xFC / 255)
    static let morning = Color(red: 0xFF / 255, green: 0x98 / 255, blue: 0x00 / 255)
    static let evening = Color(red: 0xE9 / 255, green: 0x1E / 255, blue: 0x63 / 255)
    static let cardCorner: CGFloat = 16
}

enum L10n {
    static let appName = "Motivador Diário"
    static let titleTodayPhrase = "Frase de hoje"
    static let settings = "Configurações"
    static let syncNow = "Sincronizar agora"
    static let syncing = "Sincronizando…"
    static let historyTitle = "Mais cedo hoje"
    static let waiting = "Aguardando frase de hoje…"

    static let statusSynced = "Frases do dia sincronizadas agora."
    static let statusOfflineCached = "Sem conexão. Exibindo frases salvas."
    static let statusAuthFailedCached = "Acesso ao servidor recusado. Exibindo frases salvas."
    static let statusServerErrorCached = "Servidor indisponível. Exibindo frases salvas."
    static let statusPendingReleaseCached = "Conteúdo atual salvo. A próxima frase ainda não foi liberada."
    static let statusAlreadyUpdated = "Frases do dia já estão atualizadas."
    static let statusSyncDone = "Sincronização concluída."
    static let statusAuthFailed = "O servidor recusou a autenticação do aplicativo."
    static let statusServerError = "O servidor está online, mas não conseguiu obter a frase."
    static let statusOffline = "Não foi possível conectar ao servidor."
    static let statusPendingRelease = "Aguardando a liberação da frase do período."

    static let settingsPreferences = "Preferências"
    static let settingsShowRefresh = "Mostrar botão \"Sincronizar agora\""
    static let settingsShowRefreshDescription = "Ative para exibir um botão de sincronização manual. Desative para usar apenas o modo automático."
    static let settingsNotifications = "Notificações"
    static let settingsAbout = "Sobre"
    static let settingsAboutText = """
    Motivador Diário foi criado com um propósito simples: trazer um raio de esperança e motivação para o seu dia, todos os dias.

    Acreditamos que pequenas palavras podem transformar grandes desafios em oportunidades de crescimento. Cada frase é selecionada para iluminar sua jornada matinal e trazer reflexão ao seu dia.

    Que estas mensagens possam ser o combustível para seus sonhos e a força para suas batalhas.
    """
    static let signature = "MTS Productions © 2026"

    static let notificationsAllowed = "Permitidas"
    static let notificationsDenied = "Desativadas"
    static let notificationsUndetermined = "Não definidas"
    static let notificationsSchedule = "Todos os dias às 05:00 e às 18:00 (horário de Brasília)."
    static let notificationsDescription = "As notificações são agendadas no próprio iPhone. Toque no aviso para abrir a frase do período."
    static let notificationsTest = "Enviar notificação de teste"
    static let notificationsTestScheduled = "Teste agendado. Tranque o iPhone e aguarde alguns segundos."
    static let notificationsTestFailed = "Não foi possível agendar. Verifique as permissões do app nos Ajustes do iOS."
    static let openIOSSettings = "Abrir Ajustes do iOS"
    static let done = "Concluir"

    static let settingsPrivacy = "Privacidade e suporte"
    static let privacyPolicy = "Política de Privacidade"
    static let support = "Suporte"
    static let deviceID = "ID do dispositivo"
    static let deviceIDDescription = "Identificador aleatório usado para entregar a frase e evitar repetições. Informe este ID ao solicitar a exclusão dos dados no servidor."
    static let copyDeviceID = "Copiar ID"
    static let copied = "Copiado"
    static let version = "Versão"
    static let source = "Fonte das frases"
    static let sourceDescription = "As frases são citações de autores diversos, exibidas com atribuição. Fonte: pensador.com."
}

enum AppLinks {
    static let privacy = URL(string: "https://shoez1.github.io/motivador/privacy.html")!
    static let support = URL(string: "https://shoez1.github.io/motivador/support.html")!
    static let pensador = URL(string: "https://www.pensador.com")!
}
