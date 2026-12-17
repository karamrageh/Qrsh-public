package com.qrsh.qrsh

import io.flutter.embedding.android.FlutterActivity

/**
 * The app has no platform channels of its own any more.
 *
 * The backup used to be written through a storage-access-framework folder
 * channel and wrapped with a keystore key. It is now a copy in the person's own
 * Google account, which needs neither: signing in is the authorization and the
 * account is where the copy belongs.
 */
class MainActivity : FlutterActivity()
