package com.codepic.nsrsvp_mobile

import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract.CommonDataKinds.Email
import android.provider.ContactsContract.CommonDataKinds.Phone
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Reads only name, number and email, in two queries, away from the screen thread. */
class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private val screen = Handler(Looper.getMainLooper())

    private class Person(val id: String, var name: String) {
        val phones = ArrayList<String>()
        val emails = ArrayList<String>()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nsrsvp/contacts").setMethodCallHandler { call, result ->
            if (call.method == "list") {
                worker.execute {
                    try {
                        val rows = readContacts()
                        screen.post { result.success(rows) }
                    } catch (e: Exception) {
                        screen.post { result.error("contacts", e.javaClass.simpleName, null) }
                    }
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun readContacts(): List<Map<String, Any>> {
        val people = LinkedHashMap<String, Person>()
        contentResolver.query(Phone.CONTENT_URI, arrayOf(Phone.CONTACT_ID, Phone.DISPLAY_NAME, Phone.NUMBER), null, null, null)?.use { c ->
            while (c.moveToNext()) {
                val id = c.getString(0) ?: continue
                val number = c.getString(2) ?: continue
                people.getOrPut(id) { Person(id, c.getString(1) ?: "") }.phones.add(number)
            }
        }
        contentResolver.query(Email.CONTENT_URI, arrayOf(Email.CONTACT_ID, Email.DISPLAY_NAME, Email.ADDRESS), null, null, null)?.use { c ->
            while (c.moveToNext()) {
                val id = c.getString(0) ?: continue
                val address = c.getString(2) ?: continue
                people.getOrPut(id) { Person(id, c.getString(1) ?: "") }.emails.add(address)
            }
        }
        return people.values.map { mapOf("id" to it.id, "name" to it.name, "phones" to it.phones, "emails" to it.emails) }
    }
}
