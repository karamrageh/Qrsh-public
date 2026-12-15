package com.qrsh.qrsh

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.security.keystore.UserNotAuthenticatedException
import android.util.Base64
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import java.security.UnrecoverableKeyException
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * The device half of a backup's third wrap.
 *
 * The key is generated inside the Android keystore and never leaves it: this
 * channel can ask the keystore to wrap 32 bytes and to unwrap them again, and
 * that is all. There is no method that returns the key, because a key that can
 * be read out is not a keystore key and the wrap would be theatre.
 *
 * A key can be destroyed by a factory reset or by a lock-screen change. When
 * that happens the calls fail with KEY_INVALIDATED and the Dart side rewrites
 * the backup with a fresh key rather than losing the ability to write one.
 */
class DeviceKeyChannel {

    companion object {
        const val CHANNEL = "com.qrsh.qrsh/device_key"
        private const val KEY_ALIAS = "qrsh.backup.wrap"
        private const val KEYSTORE = "AndroidKeyStore"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val TAG_BITS = 128
        private const val NONCE_BYTES = 12
    }

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "wrap" -> {
                    val plain = call.argument<String>("plain")
                    if (plain == null) {
                        result.error("BAD_ARGUMENT", "plain is required", null)
                        return
                    }
                    result.success(Base64.encodeToString(wrap(Base64.decode(plain, Base64.NO_WRAP)), Base64.NO_WRAP))
                }
                "unwrap" -> {
                    val wrapped = call.argument<String>("wrapped")
                    if (wrapped == null) {
                        result.error("BAD_ARGUMENT", "wrapped is required", null)
                        return
                    }
                    val plain = unwrap(Base64.decode(wrapped, Base64.NO_WRAP))
                    result.success(Base64.encodeToString(plain, Base64.NO_WRAP))
                }
                "available" -> result.success(isAvailable())
                "reset" -> {
                    // Used when the key is invalidated: drop what is left so the
                    // next wrap generates a fresh one inside the keystore.
                    keyStore().deleteEntry(KEY_ALIAS)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        } catch (e: UnrecoverableKeyException) {
            result.error("KEY_INVALIDATED", "the device key is gone", null)
        } catch (e: UserNotAuthenticatedException) {
            result.error("KEY_LOCKED", "the device is locked", null)
        } catch (e: Exception) {
            result.error("KEYSTORE_ERROR", e.message ?: e.javaClass.simpleName, null)
        }
    }

    private fun keyStore(): KeyStore =
        KeyStore.getInstance(KEYSTORE).apply { load(null) }

    private fun isAvailable(): Boolean = try {
        keyStore().containsAlias(KEY_ALIAS) || generate().algorithm == KeyProperties.KEY_ALGORITHM_AES
    } catch (e: Exception) {
        false
    }

    private fun generate(): SecretKey {
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE)
        generator.init(
            KeyGenParameterSpec.Builder(
                KEY_ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
            )
                // No user authentication requirement: an automatic backup runs
                // with nobody present. The key is still non-exportable, which
                // is the property that matters here.
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build()
        )
        return generator.generateKey()
    }

    private fun key(): SecretKey {
        val existing = keyStore().getKey(KEY_ALIAS, null) as? SecretKey
        return existing ?: generate()
    }

    /** Nonce first, then ciphertext with its tag, as one blob. */
    private fun wrap(plain: ByteArray): ByteArray {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, key())
        val nonce = cipher.iv
        require(nonce.size == NONCE_BYTES) { "unexpected nonce length" }
        return nonce + cipher.doFinal(plain)
    }

    private fun unwrap(blob: ByteArray): ByteArray {
        require(blob.size > NONCE_BYTES) { "wrapped value is too short" }
        val nonce = blob.copyOfRange(0, NONCE_BYTES)
        val body = blob.copyOfRange(NONCE_BYTES, blob.size)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(TAG_BITS, nonce))
        return cipher.doFinal(body)
    }
}
