package com.motivador.diario.data

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ReleaseScheduleTest {

    @Test
    fun availablePeriodsFollowsBrasiliaWindows() {
        assertTrue(ReleaseSchedule.availablePeriods(0).isEmpty())
        assertTrue(ReleaseSchedule.availablePeriods(4).isEmpty())
        assertEquals(listOf("manha"), ReleaseSchedule.availablePeriods(5))
        assertEquals(listOf("manha"), ReleaseSchedule.availablePeriods(17))
        assertEquals(listOf("manha", "tarde"), ReleaseSchedule.availablePeriods(18))
        assertEquals(listOf("manha", "tarde"), ReleaseSchedule.availablePeriods(23))
    }

    @Test
    fun currentPeriodMatchesWindow() {
        assertNull(ReleaseSchedule.currentPeriod(4))
        assertEquals("manha", ReleaseSchedule.currentPeriod(5))
        assertEquals("manha", ReleaseSchedule.currentPeriod(17))
        assertEquals("tarde", ReleaseSchedule.currentPeriod(18))
        assertEquals("tarde", ReleaseSchedule.currentPeriod(23))
    }

    @Test
    fun nextWindowLabelDescribesNextDelivery() {
        assertEquals(
            "Próxima frase prevista às 05:00 (horário de Brasília).",
            ReleaseSchedule.nextWindowLabel(2)
        )
        assertEquals(
            "Próxima frase prevista às 18:00 (horário de Brasília).",
            ReleaseSchedule.nextWindowLabel(12)
        )
        assertEquals(
            "Novas frases a partir das 05:00 (horário de Brasília) de amanhã.",
            ReleaseSchedule.nextWindowLabel(20)
        )
    }
}
