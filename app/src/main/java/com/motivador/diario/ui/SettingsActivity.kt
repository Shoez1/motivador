package com.motivador.diario.ui

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.provider.Settings
import android.view.View
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.motivador.diario.BuildConfig
import com.motivador.diario.R
import com.motivador.diario.data.DeviceIdProvider
import com.motivador.diario.databinding.ActivitySettingsBinding
import com.motivador.diario.notification.NotificationHelper

class SettingsActivity : AppCompatActivity() {

    private lateinit var binding: ActivitySettingsBinding
    private lateinit var prefs: SharedPreferences

    companion object {
        const val PREFS_NAME = "motivador_prefs"
        const val KEY_SHOW_REFRESH_BUTTON = "show_refresh_button"
        const val KEY_LAST_NOTIFICATION_TIME = "last_notification_time"
        const val KEY_LAST_NOTIFICATION_PERIODO = "last_notification_periodo"

        private const val PRIVACY_URL = "https://shoez1.github.io/motivador/privacy.html"
        private const val SUPPORT_URL = "https://shoez1.github.io/motivador/support.html"
        private const val PENSADOR_URL = "https://www.pensador.com"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivitySettingsBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)

        setupToolbar()
        setupSwitch()
        setupNotifications()
        setupDeviceAndLinks()
        setupAbout()
    }

    override fun onResume() {
        super.onResume()
        updateNotificationState()
    }

    private fun setupToolbar() {
        setSupportActionBar(binding.toolbar)
        supportActionBar?.apply {
            setDisplayHomeAsUpEnabled(true)
            setTitle(R.string.settings_title)
        }
    }

    private fun setupSwitch() {
        val showButton = prefs.getBoolean(KEY_SHOW_REFRESH_BUTTON, false)
        binding.switchShowRefreshButton.isChecked = showButton

        binding.switchShowRefreshButton.setOnCheckedChangeListener { _, isChecked ->
            prefs.edit()
                .putBoolean(KEY_SHOW_REFRESH_BUTTON, isChecked)
                .apply()
        }
    }

    private fun setupNotifications() {
        binding.notificationTestButton.setOnClickListener {
            val notified = NotificationHelper.showPhraseNotification(
                context = this,
                title = getString(R.string.notification_test_title),
                text = getString(R.string.notification_test_text),
                author = ""
            )
            binding.notificationTestMessage.text = getString(
                if (notified) R.string.settings_notifications_test_sent
                else R.string.settings_notifications_test_failed
            )
            binding.notificationTestMessage.visibility = View.VISIBLE
            updateNotificationState()
        }

        binding.openNotificationSettingsButton.setOnClickListener {
            openNotificationSettings()
        }
    }

    private fun updateNotificationState() {
        val enabled = NotificationManagerCompat.from(this).areNotificationsEnabled()

        binding.notificationStatusText.setText(
            if (enabled) R.string.settings_notifications_allowed
            else R.string.settings_notifications_denied
        )
        binding.notificationStatusText.setTextColor(
            ContextCompat.getColor(
                this,
                if (enabled) R.color.text_secondary else R.color.evening_color
            )
        )
        binding.notificationTestButton.visibility = if (enabled) View.VISIBLE else View.GONE
        binding.openNotificationSettingsButton.visibility = if (enabled) View.GONE else View.VISIBLE
    }

    private fun openNotificationSettings() {
        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        }
        try {
            startActivity(intent)
        } catch (_: Exception) {
            val fallback = Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:$packageName")
            )
            try {
                startActivity(fallback)
            } catch (_: Exception) {
                // Sem tela de configurações disponível.
            }
        }
    }

    private fun setupDeviceAndLinks() {
        val deviceId = DeviceIdProvider.getDeviceId(this)
        binding.deviceIdText.text = deviceId

        binding.copyDeviceIdButton.setOnClickListener {
            val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
            clipboard.setPrimaryClip(ClipData.newPlainText("device_id", deviceId))
            Toast.makeText(this, R.string.settings_copied, Toast.LENGTH_SHORT).show()
        }

        binding.privacyPolicyButton.setOnClickListener { openUrl(PRIVACY_URL) }
        binding.supportButton.setOnClickListener { openUrl(SUPPORT_URL) }
        binding.pensadorButton.setOnClickListener { openUrl(PENSADOR_URL) }
    }

    private fun setupAbout() {
        binding.versionText.text = getString(
            R.string.settings_version_value,
            BuildConfig.VERSION_NAME,
            BuildConfig.VERSION_CODE
        )
    }

    private fun openUrl(url: String) {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
        } catch (_: Exception) {
            // Mantém a tela funcional mesmo sem navegador.
        }
    }

    override fun onSupportNavigateUp(): Boolean {
        finish()
        return true
    }
}
