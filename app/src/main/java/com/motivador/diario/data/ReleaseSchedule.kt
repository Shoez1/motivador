package com.motivador.diario.data

object ReleaseSchedule {

    fun availablePeriods(hour: Int): List<String> = when {
        hour >= 18 -> listOf("manha", "tarde")
        hour >= 5 -> listOf("manha")
        else -> emptyList()
    }

    fun currentPeriod(hour: Int): String? = when {
        hour >= 18 -> "tarde"
        hour >= 5 -> "manha"
        else -> null
    }

    fun nextWindowLabel(hour: Int): String = when (hour) {
        in 0..4 -> "Próxima frase prevista às 05:00 (horário de Brasília)."
        in 5..17 -> "Próxima frase prevista às 18:00 (horário de Brasília)."
        else -> "Novas frases a partir das 05:00 (horário de Brasília) de amanhã."
    }
}
