package com.motivador.diario.ui

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import java.net.URLEncoder

/** Abre a busca do autor no navegador. Compartilhado entre a tela principal e o histórico. */
fun openAuthorSearch(context: Context, author: String) {
    try {
        val q = URLEncoder.encode(author, "UTF-8")
        val url = "https://www.google.com/search?q=$q"
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
            .addCategory(Intent.CATEGORY_BROWSABLE)
        if (context !is Activity) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(intent)
    } catch (_: Exception) {
        // Keep the app usable even if no browser is available.
    }
}
