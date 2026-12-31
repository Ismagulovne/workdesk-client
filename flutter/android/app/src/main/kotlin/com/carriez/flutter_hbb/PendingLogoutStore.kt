package com.carriez.flutter_hbb

import android.content.Context
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * WorkDesk: выходы, о которых сервер ещё не знает (не было связи). Содержит токены, поэтому файл зашифрован ключом
 * Android Keystore и лежит в noBackupFilesDir: в копии Android он не попадает.
 */
internal object PendingLogoutStore {
    private const val ALIAS = "workdesk_pending_logout"
    private const val PROVIDER = "AndroidKeyStore"
    private const val IV_SIZE = 12

    private fun file(context: Context) = AtomicFile(File(context.noBackupFilesDir, "pending_logout"))

    private fun key(create: Boolean): SecretKey? {
        val store = KeyStore.getInstance(PROVIDER).apply { load(null) }
        (store.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        if (!create || Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return null
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, PROVIDER).run {
            init(
                KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .setKeySize(256)
                    .build()
            )
            generateKey()
        }
    }

    /** Пустая строка, если записи нет или прочитать её больше нельзя (тогда она удаляется). */
    @Synchronized
    fun read(context: Context): String {
        val file = file(context)
        if (!file.baseFile.exists()) return ""
        return try {
            val data = file.readFully()
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, key(false), GCMParameterSpec(128, data, 0, IV_SIZE))
            String(cipher.doFinal(data, IV_SIZE, data.size - IV_SIZE), Charsets.UTF_8)
        } catch (e: Exception) {
            file.delete()
            ""
        }
    }

    /** false - сохранить зашифрованным нельзя (Android 5.1 или сбой Keystore). Открытым текстом не пишем. */
    @Synchronized
    fun write(context: Context, value: String): Boolean {
        val file = file(context)
        if (value.isEmpty()) {
            file.delete()
            return true
        }
        return try {
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.ENCRYPT_MODE, key(true) ?: return false)
            val data = cipher.iv + cipher.doFinal(value.toByteArray(Charsets.UTF_8))
            val out = file.startWrite()
            try {
                out.write(data)
                file.finishWrite(out)
            } catch (e: Exception) {
                file.failWrite(out)
                throw e
            }
            true
        } catch (e: Exception) {
            false
        }
    }
}
