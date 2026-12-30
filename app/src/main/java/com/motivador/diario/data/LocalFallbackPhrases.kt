package com.motivador.diario.data

import kotlin.math.abs

/**
 * Frases originais usadas apenas quando o servidor não responde e não há cache
 * do período. Não são gravadas no histórico, para que a frase real substitua
 * o conteúdo local assim que a sincronização funcionar.
 */
object LocalFallbackPhrases {
    private val morning = listOf(
        "Todo dia é uma nova chance de recomeçar com mais clareza e gentileza consigo mesmo.",
        "Pequenos passos consistentes constroem grandes mudanças.",
        "A pressa esconde o essencial; respire e escolha o próximo passo.",
        "Você não precisa ter todas as respostas para seguir em frente.",
        "A constância transforma o que a motivação sozinha não sustenta.",
        "Cuide da sua energia como cuida dos seus sonhos.",
        "O que você faz hoje prepara o terreno do amanhã.",
        "Nem todo avanço é visível, mas todo esforço honesto conta.",
        "Faça o possível com o que tem; o possível de hoje já é suficiente.",
        "A calma também é uma forma de coragem."
    )

    private val evening = listOf(
        "Desacelere: nem tudo precisa ser resolvido antes do fim do dia.",
        "Revise o que funcionou hoje e deixe o resto descansar.",
        "Você fez mais do que imagina, mesmo que ainda não veja o resultado.",
        "A noite também é um convite para cuidar de quem você está se tornando.",
        "Amanhã é uma página nova; hoje, apenas respire.",
        "Reconhecer o próprio esforço também é uma forma de progresso.",
        "Solte o que não depende de você e guarde energia para o que depende.",
        "Um dia difícil não define a pessoa que você escolhe ser.",
        "Gratidão não apaga os desafios, mas ilumina o que já foi conquistado.",
        "Termine o dia com gentileza: você também merece descanso."
    )

    fun phrase(dateKey: String, periodo: String): String? {
        val options = when (periodo) {
            "manha" -> morning
            "tarde" -> evening
            else -> return null
        }
        val seed = "$dateKey|$periodo"
        val score = seed.sumOf { it.code }
        return options[abs(score) % options.size]
    }
}
