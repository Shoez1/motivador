package com.motivador.diario.ui

import android.Manifest
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.graphics.Paint
import android.os.Build
import android.os.Bundle
import android.view.View
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import androidx.lifecycle.lifecycleScope
import androidx.recyclerview.widget.LinearLayoutManager
import com.motivador.diario.R
import com.motivador.diario.data.LocalFallbackPhrases
import com.motivador.diario.data.MotivadorRepository
import com.motivador.diario.data.PhraseEntity
import com.motivador.diario.data.PhraseLabels
import com.motivador.diario.databinding.ActivityMainBinding
import com.motivador.diario.worker.FetchPhraseWorker
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import retrofit2.HttpException
import java.io.IOException

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private lateinit var repo: MotivadorRepository
    private lateinit var prefs: SharedPreferences
    private val adapter = PhraseAdapter()
    private var syncJob: Job? = null

    private val requestNotificationsPermission = registerForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { _ ->
        // No-op: a próxima sincronização usa o estado mais recente da permissão.
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        repo = MotivadorRepository(this)
        prefs = getSharedPreferences(SettingsActivity.PREFS_NAME, MODE_PRIVATE)

        binding.historyList.layoutManager = LinearLayoutManager(this)
        binding.historyList.adapter = adapter

        binding.btnRefresh.setOnClickListener {
            syncAvailablePhrases(force = true, initiatedByUser = true)
        }

        binding.btnSettings.setOnClickListener {
            startActivity(Intent(this, SettingsActivity::class.java))
        }

        ensureNotificationsPermission()
        updateRefreshButtonVisibility()
    }

    override fun onResume() {
        super.onResume()
        updateRefreshButtonVisibility()
        syncAvailablePhrases(force = false, initiatedByUser = false)
    }

    private fun syncAvailablePhrases(force: Boolean, initiatedByUser: Boolean) {
        syncJob?.cancel()
        syncJob = lifecycleScope.launch {
            val cachedToday = withContext(Dispatchers.IO) { repo.getTodayPhrases() }
            renderTodayPhrases(cachedToday)

            val availablePeriods = repo.currentAvailablePeriods()
            if (availablePeriods.isEmpty()) {
                setSyncStatus(repo.nextExpectedWindowLabel())
                return@launch
            }

            setRefreshLoading(initiatedByUser, true)

            var inserted = 0
            var pendingRelease = false
            var hadNetworkFailure = false
            var hadServerFailure = false
            var hadAuthenticationFailure = false
            var attemptedRequests = 0

            try {
                withContext(Dispatchers.IO) {
                    for (periodo in availablePeriods) {
                        try {
                            if (!force && repo.hasTodayPhrase(periodo)) {
                                continue
                            }

                            attemptedRequests += 1
                            val result = repo.fetchAndCache(periodo)
                            if (result.inserted) {
                                inserted += 1
                            }
                        } catch (e: CancellationException) {
                            throw e
                        } catch (e: HttpException) {
                            when {
                                e.code() == 404 -> pendingRelease = true
                                e.code() == 401 || e.code() == 403 -> hadAuthenticationFailure = true
                                else -> hadServerFailure = true
                            }
                        } catch (e: IOException) {
                            hadNetworkFailure = true
                        } catch (e: Exception) {
                            hadServerFailure = true
                        }
                    }
                }
            } finally {
                setRefreshLoading(initiatedByUser, false)
            }

            val today = withContext(Dispatchers.IO) { repo.getTodayPhrases() }
            renderTodayPhrases(today)

            val fallbackShown = today.isEmpty() &&
                (hadNetworkFailure || hadServerFailure) &&
                showFallbackPhrase()

            val statusMessage = when {
                inserted > 0 -> getString(R.string.status_synced)
                today.isNotEmpty() && hadNetworkFailure -> getString(R.string.status_offline_cached)
                today.isNotEmpty() && hadAuthenticationFailure -> getString(R.string.status_auth_failed_cached)
                today.isNotEmpty() && hadServerFailure -> getString(R.string.status_server_error_cached)
                today.isNotEmpty() && pendingRelease -> getString(R.string.status_pending_release_cached)
                today.isNotEmpty() && attemptedRequests == 0 -> getString(R.string.status_already_updated)
                today.isNotEmpty() -> getString(R.string.status_sync_done)
                hadAuthenticationFailure -> getString(R.string.status_auth_failed)
                hadServerFailure -> getString(R.string.status_server_error)
                hadNetworkFailure -> getString(R.string.status_offline)
                pendingRelease -> getString(R.string.status_pending_release)
                else -> repo.nextExpectedWindowLabel()
            }

            setSyncStatus(
                statusMessage,
                isError = !fallbackShown && today.isEmpty() &&
                    (hadNetworkFailure || hadServerFailure || hadAuthenticationFailure)
            )
        }
    }

    private fun showFallbackPhrase(): Boolean {
        val periodo = repo.currentPeriod() ?: return false
        val text = LocalFallbackPhrases.phrase(repo.todayDateKey(), periodo) ?: return false
        val meta = "${FetchPhraseWorker.periodoLabel(this, periodo)} • ${PhraseLabels.tipoLabel("local")}"
        renderMainPhrase(text, getString(R.string.local_fallback_author), meta)
        binding.historyTitle.visibility = View.GONE
        adapter.submitList(emptyList())
        return true
    }

    private fun updateRefreshButtonVisibility() {
        val showButton = prefs.getBoolean(SettingsActivity.KEY_SHOW_REFRESH_BUTTON, false)
        binding.btnRefresh.visibility = if (showButton) View.VISIBLE else View.GONE
    }

    private fun setRefreshLoading(isVisibleAction: Boolean, loading: Boolean) {
        if (!isVisibleAction) return

        binding.btnRefresh.isEnabled = !loading
        binding.btnRefresh.alpha = if (loading) 0.6f else 1.0f
        binding.btnRefresh.text = if (loading) {
            getString(R.string.btn_syncing)
        } else {
            getString(R.string.btn_sync)
        }
    }

    private fun setSyncStatus(message: String, isError: Boolean = false) {
        binding.syncStatus.visibility = View.VISIBLE
        binding.syncStatus.text = message
        val colorRes = if (isError) R.color.evening_color else R.color.text_secondary
        binding.syncStatus.setTextColor(ContextCompat.getColor(this, colorRes))
    }

    private fun ensureNotificationsPermission() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return

        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.POST_NOTIFICATIONS
        ) == PackageManager.PERMISSION_GRANTED
        if (!granted) {
            requestNotificationsPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
        }
    }

    private fun renderTodayPhrases(today: List<PhraseEntity>) {
        if (today.isNotEmpty()) {
            val latestPhrase = today.maxByOrNull { it.receivedAt }

            if (latestPhrase != null) {
                val meta = "${FetchPhraseWorker.periodoLabel(this, latestPhrase.periodo)} • " +
                    PhraseLabels.tipoLabel(latestPhrase.tipo)
                renderMainPhrase(
                    latestPhrase.texto,
                    latestPhrase.autor,
                    meta
                )

                val previousPhrases = today.filter { it.localId != latestPhrase.localId }
                if (previousPhrases.isNotEmpty()) {
                    binding.historyTitle.visibility = View.VISIBLE
                    adapter.submitList(previousPhrases)
                } else {
                    binding.historyTitle.visibility = View.GONE
                    adapter.submitList(emptyList())
                }
                return
            }
        }

        renderMainPhrase(getString(R.string.phrase_waiting), "", "")
        binding.historyTitle.visibility = View.GONE
        adapter.submitList(emptyList())
    }

    private fun renderMainPhrase(text: String, author: String, meta: String) {
        binding.phraseText.text = text

        if (author.isNotBlank()) {
            binding.phraseAuthor.text = "- $author"
            binding.phraseAuthor.setTextColor(
                ContextCompat.getColor(this, R.color.accent_color)
            )
            binding.phraseAuthor.paintFlags =
                binding.phraseAuthor.paintFlags or Paint.UNDERLINE_TEXT_FLAG
            binding.phraseAuthor.setOnClickListener {
                openAuthorSearch(this, author)
            }
        } else {
            binding.phraseAuthor.text = ""
            binding.phraseAuthor.setTextColor(
                ContextCompat.getColor(this, R.color.text_secondary)
            )
            binding.phraseAuthor.paintFlags =
                binding.phraseAuthor.paintFlags and Paint.UNDERLINE_TEXT_FLAG.inv()
            binding.phraseAuthor.setOnClickListener(null)
        }

        binding.phraseMeta.text = meta
    }
}
