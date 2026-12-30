package com.motivador.diario.data

import org.junit.Assert.assertEquals
import org.junit.Test

class PhraseLabelsTest {

    @Test
    fun mapsKnownTypesToReadableLabels() {
        assertEquals("Clássica", PhraseLabels.tipoLabel("historica"))
        assertEquals("IA", PhraseLabels.tipoLabel("ia"))
        assertEquals("Local", PhraseLabels.tipoLabel("local"))
        assertEquals("desconhecido", PhraseLabels.tipoLabel("desconhecido"))
    }
}
