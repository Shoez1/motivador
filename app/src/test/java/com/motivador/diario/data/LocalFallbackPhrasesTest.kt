package com.motivador.diario.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test

class LocalFallbackPhrasesTest {

    @Test
    fun phraseIsDeterministicForDateAndPeriod() {
        val first = LocalFallbackPhrases.phrase("2026-05-24", "manha")
        val second = LocalFallbackPhrases.phrase("2026-05-24", "manha")

        assertEquals(first, second)
        assertFalse(first.isNullOrBlank())
    }

    @Test
    fun phraseExistsForBothPeriodsAndNullForUnknown() {
        assertFalse(LocalFallbackPhrases.phrase("2026-05-24", "manha").isNullOrBlank())
        assertFalse(LocalFallbackPhrases.phrase("2026-05-24", "tarde").isNullOrBlank())
        assertNull(LocalFallbackPhrases.phrase("2026-05-24", "noite"))
    }
}
