package com.motivador.diario.data

object PhraseLabels {
    fun tipoLabel(tipo: String): String = when (tipo) {
        "historica" -> "Clássica"
        "ia" -> "IA"
        "local" -> "Local"
        else -> tipo
    }
}
