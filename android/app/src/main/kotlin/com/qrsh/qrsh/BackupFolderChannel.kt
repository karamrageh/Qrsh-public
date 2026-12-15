package com.qrsh.qrsh

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * A folder the user picked once, written to through the storage access
 * framework.
 *
 * The grant is persisted, so a scheduled backup writes without asking again.
 * Nothing here assumes the folder is still there: a revoked grant or a deleted
 * folder comes back as FOLDER_UNAVAILABLE, which the app shows as "backups have
 * stopped" rather than failing quietly.
 */
class BackupFolderChannel(private val activity: Activity) {

    companion object {
        const val CHANNEL = "com.qrsh.qrsh/backup_folder"
        private const val PREFS = "qrsh.backup"
        private const val KEY_TREE = "treeUri"
        private const val REQUEST_PICK_TREE = 4711
    }

    private var pendingResult: MethodChannel.Result? = null

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isGranted" -> result.success(treeUri() != null && canWrite(treeUri()!!))
            "choose" -> choose(result)
            "write" -> {
                val name = call.argument<String>("name")
                val bytes = call.argument<ByteArray>("bytes")
                if (name == null || bytes == null) {
                    result.error("BAD_ARGUMENT", "name and bytes are required", null)
                    return
                }
                try {
                    write(name, bytes)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("FOLDER_UNAVAILABLE", e.message ?: "write failed", null)
                }
            }
            "read" -> {
                val name = call.argument<String>("name")
                if (name == null) {
                    result.error("BAD_ARGUMENT", "name is required", null)
                    return
                }
                try {
                    result.success(read(name))
                } catch (e: Exception) {
                    result.error("FOLDER_UNAVAILABLE", e.message ?: "read failed", null)
                }
            }
            "list" -> {
                try {
                    result.success(list())
                } catch (e: Exception) {
                    result.error("FOLDER_UNAVAILABLE", e.message ?: "list failed", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    /** Called from the activity when the folder picker returns. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_PICK_TREE) return false
        val result = pendingResult ?: return true
        pendingResult = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(false)
            return true
        }
        // Persist the grant: without this the permission dies with the process
        // and an automatic backup would silently stop working.
        val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or
            Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        activity.contentResolver.takePersistableUriPermission(uri, flags)
        prefs().edit().putString(KEY_TREE, uri.toString()).apply()
        result.success(true)
        return true
    }

    private fun choose(result: MethodChannel.Result) {
        if (pendingResult != null) {
            result.error("BUSY", "a folder picker is already open", null)
            return
        }
        pendingResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
            addFlags(Intent.FLAG_GRANT_PREFIX_URI_PERMISSION)
        }
        activity.startActivityForResult(intent, REQUEST_PICK_TREE)
    }

    private fun prefs() = activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun treeUri(): Uri? =
        prefs().getString(KEY_TREE, null)?.let { Uri.parse(it) }

    private fun canWrite(uri: Uri): Boolean =
        activity.contentResolver.persistedUriPermissions.any {
            it.uri == uri && it.isWritePermission
        }

    /** The document id of a file in the granted tree, creating it if needed. */
    private fun childUri(name: String): Uri {
        val tree = treeUri() ?: throw IllegalStateException("no folder granted")
        val parent = DocumentsContract.getTreeDocumentId(tree)
        val resolver = activity.contentResolver
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parent)
        resolver.query(
            childrenUri,
            arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID, DocumentsContract.Document.COLUMN_DISPLAY_NAME),
            null, null, null
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                if (cursor.getString(1) == name) {
                    return DocumentsContract.buildDocumentUriUsingTree(tree, cursor.getString(0))
                }
            }
        }
        val created = DocumentsContract.createDocument(
            resolver,
            DocumentsContract.buildDocumentUriUsingTree(tree, parent),
            "application/octet-stream",
            name
        ) ?: throw IllegalStateException("could not create $name")
        return created
    }

    private fun write(name: String, bytes: ByteArray) {
        val uri = childUri(name)
        activity.contentResolver.openOutputStream(uri, "wt")?.use { it.write(bytes) }
            ?: throw IllegalStateException("could not open $name")
    }

    private fun read(name: String): ByteArray? {
        val tree = treeUri() ?: return null
        val parent = DocumentsContract.getTreeDocumentId(tree)
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parent)
        val resolver = activity.contentResolver
        var docId: String? = null
        resolver.query(
            childrenUri,
            arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID, DocumentsContract.Document.COLUMN_DISPLAY_NAME),
            null, null, null
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                if (cursor.getString(1) == name) docId = cursor.getString(0)
            }
        }
        val id = docId ?: return null
        val uri = DocumentsContract.buildDocumentUriUsingTree(tree, id)
        return resolver.openInputStream(uri)?.use { it.readBytes() }
    }

    private fun list(): List<String> {
        val tree = treeUri() ?: return emptyList()
        val parent = DocumentsContract.getTreeDocumentId(tree)
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(tree, parent)
        val names = mutableListOf<String>()
        activity.contentResolver.query(
            childrenUri,
            arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME),
            null, null, null
        )?.use { cursor ->
            while (cursor.moveToNext()) {
                val name = cursor.getString(0)
                if (name.startsWith("qrsh-backup-")) names.add(name)
            }
        }
        names.sortDescending()
        return names
    }
}
