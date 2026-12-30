package com.motivador.diario.worker

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import com.motivador.diario.R
import com.motivador.diario.data.MotivadorRepository
import com.motivador.diario.notification.NotificationHelper
import com.motivador.diario.ui.SettingsActivity
import kotlinx.coroutines.CancellationException
import retrofit2.HttpException

class FetchPhraseWorker(
    appContext: Context,
    workerParams: WorkerParameters
) : CoroutineWorker(appContext, workerParams) {

    override suspend fun doWork(): Result {
        val periodo = inputData.getString(KEY_PERIODO) ?: return Result.failure()

        return try {
            val repo = MotivadorRepository(applicationContext)
            val result = repo.fetchAndCache(periodo)
            val phrase = result.phrase

            if (phrase.notifiedAt == null) {
                val title = periodoNotificationTitle(applicationContext, periodo)

                val notified = NotificationHelper.showPhraseNotification(
                    applicationContext,
                    title = title,
                    text = phrase.texto,
                    author = phrase.autor
                )

                if (notified) {
                    repo.markPhraseNotified(phrase)

                    val prefs = applicationContext.getSharedPreferences(
                        SettingsActivity.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    prefs.edit()
                        .putLong(SettingsActivity.KEY_LAST_NOTIFICATION_TIME, System.currentTimeMillis())
                        .putString(SettingsActivity.KEY_LAST_NOTIFICATION_PERIODO, periodo)
                        .apply()
                }
            }

            Result.success()
        } catch (e: CancellationException) {
            throw e
        } catch (e: HttpException) {
            when {
                // O servidor pode ainda não ter liberado a frase no horário exato;
                // tenta novamente com backoff algumas vezes antes de desistir.
                e.code() == 404 -> {
                    if (runAttemptCount < MAX_NOT_READY_RETRIES) Result.retry() else Result.success()
                }
                e.code() in 400..499 -> Result.failure()
                else -> Result.retry()
            }
        } catch (e: Exception) {
            Result.retry()
        }
    }

    companion object {
        const val KEY_PERIODO = "periodo"
        const val PERIODO_MANHA = "manha"
        const val PERIODO_TARDE = "tarde"

        /** Total de 3 tentativas (a original + 2 reexecuções) para 404. */
        const val MAX_NOT_READY_RETRIES = 2

        /** Label de notificação/exibição para cada período. Fonte única de verdade. */
        fun periodoNotificationTitle(context: Context, periodo: String): String {
            val resId = when (periodo) {
                PERIODO_MANHA -> R.string.notification_title_manha
                PERIODO_TARDE -> R.string.notification_title_tarde
                else -> R.string.notification_title_default
            }
            return context.getString(resId)
        }

        /** Label curto para exibição no histórico. */
        fun periodoLabel(context: Context, periodo: String): String =
            periodoNotificationTitle(context, periodo)
    }
}
