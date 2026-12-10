package com.okkodex.quickieshare

import android.content.Context
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.provider.OpenableColumns

/**
 * Storage Access Framework helpers. Files are read straight from their
 * content:// URIs through a file descriptor, so nothing is copied to a
 * temporary file before sending.
 */
object Documents {

    /** Name, size and modified time of each URI. */
    fun describe(ctx: Context, uris: List<Uri>): List<Map<String, Any?>> = uris.mapNotNull { uri ->
        try {
            ctx.contentResolver.query(uri, null, null, null, null)?.use { c ->
                if (!c.moveToFirst()) return@use null
                val nameIdx = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                val sizeIdx = c.getColumnIndex(OpenableColumns.SIZE)
                val modIdx = c.getColumnIndex(DocumentsContract.Document.COLUMN_LAST_MODIFIED)
                mapOf(
                    "uri" to uri.toString(),
                    "name" to ((if (nameIdx >= 0) c.getString(nameIdx) else null) ?: uri.lastPathSegment ?: "file"),
                    "size" to (if (sizeIdx >= 0 && !c.isNull(sizeIdx)) c.getLong(sizeIdx) else statSize(ctx, uri)),
                    "modified" to (if (modIdx >= 0 && !c.isNull(modIdx)) c.getLong(modIdx) else 0L),
                    "rel" to null,
                )
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun statSize(ctx: Context, uri: Uri): Long = try {
        ctx.contentResolver.openFileDescriptor(uri, "r")?.use { it.statSize } ?: 0L
    } catch (_: Exception) {
        0L
    }

    /**
     * Every file under a folder the user picked, with its path relative to
     * that folder so the structure is kept on the other phone.
     */
    fun walkTree(ctx: Context, tree: Uri, limit: Int = 20_000): List<Map<String, Any?>> {
        val out = ArrayList<Map<String, Any?>>()
        val rootId = DocumentsContract.getTreeDocumentId(tree)
        val rootName = queryName(ctx, DocumentsContract.buildDocumentUriUsingTree(tree, rootId)) ?: "Folder"
        val stack = ArrayDeque<Pair<String, String>>()
        stack.add(rootId to rootName)
        val projection = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_SIZE,
            DocumentsContract.Document.COLUMN_LAST_MODIFIED,
        )
        while (stack.isNotEmpty() && out.size < limit) {
            val (docId, path) = stack.removeLast()
            val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, docId)
            ctx.contentResolver.query(children, projection, null, null, null)?.use { c ->
                while (c.moveToNext() && out.size < limit) {
                    val id = c.getString(0)
                    val name = c.getString(1) ?: continue
                    val mime = c.getString(2)
                    if (name.startsWith(".")) continue
                    if (mime == DocumentsContract.Document.MIME_TYPE_DIR) {
                        stack.add(id to "$path/$name")
                    } else {
                        out.add(
                            mapOf(
                                "uri" to DocumentsContract.buildDocumentUriUsingTree(tree, id).toString(),
                                "name" to name,
                                "size" to (if (c.isNull(3)) 0L else c.getLong(3)),
                                "modified" to (if (c.isNull(4)) 0L else c.getLong(4)),
                                "rel" to "$path/$name",
                            ),
                        )
                    }
                }
            }
        }
        return out
    }

    private fun queryName(ctx: Context, uri: Uri): String? = try {
        ctx.contentResolver.query(
            uri,
            arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME),
            null,
            null,
            null,
        )?.use { if (it.moveToFirst()) it.getString(0) else null }
    } catch (_: Exception) {
        null
    }

    /** A raw descriptor Dart can open as /proc/self/fd/N. */
    fun openFd(ctx: Context, uri: Uri): Int {
        val pfd = ctx.contentResolver.openFileDescriptor(uri, "r")
            ?: throw IllegalStateException("Could not open $uri")
        return pfd.detachFd()
    }

    fun closeFd(fd: Int) {
        try {
            ParcelFileDescriptor.adoptFd(fd).close()
        } catch (_: Exception) {
        }
    }
}
