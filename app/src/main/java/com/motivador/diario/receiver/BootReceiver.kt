package com.motivador.diario.receiver

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.work.BackoffPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.workDataOf
import com.motivador.diario.data.ReleaseSchedule
import com.motivador.diario.worker.DailyScheduler
import com.motivador.diario.worker.FetchPhraseWorker
import java.util.Calendar
import java.util.TimeZone
import java.util.concurrent.TimeUnit

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action

        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            // Agenda os trabalhos diários quando o celular liga ou o app é atualizado
            DailyScheduler.scheduleDailyWork(context)

            val tz = TimeZone.getTimeZone("America/Sao_Paulo")
            val hour = Calendar.getInstance(tz).get(Calendar.HOUR_OF_DAY)

            for (periodo in ReleaseSchedule.availablePeriods(hour)) {
                enqueueImmediateFetch(context, periodo, "motivador_boot_fetch_$periodo")
            }
        }
    }

    private fun enqueueImmediateFetch(context: Context, periodo: String, uniqueName: String) {
        val request = OneTimeWorkRequestBuilder<FetchPhraseWorker>()
            .setBackoffCriteria(BackoffPolicy.EXPONENTIAL, 5, TimeUnit.MINUTES)
            .setInputData(workDataOf(FetchPhraseWorker.KEY_PERIODO to periodo))
            .build()

        WorkManager.getInstance(context)
            .enqueueUniqueWork(uniqueName, ExistingWorkPolicy.REPLACE, request)
    }
}
