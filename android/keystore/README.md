# The debug signing key

`debug.keystore` signs every APK this repository builds. It is not a secret and
it signs nothing that goes to a store:

- alias `androiddebugkey`, store and key password `android`, which are the
  well-known Android debug values.
- The certificate is `CN=Android Debug, O=Android, C=US`, valid until 2054.
- SHA-1 `44:69:38:31:2B:42:AB:1E:7A:DE:56:F2:B7:19:36:29:D0:E9:22:15`
- SHA-256 `BB:E9:C5:8F:05:65:C2:E9:1A:64:64:A2:0A:97:AD:77:D6:E6:43:86:6F:F3:FE:59:9A:0D:06:0D:62:A0:53:E6`

It is committed on purpose. Android refuses to install an APK over one signed
with a different key, and the Android OAuth client is registered against this
certificate, so losing the key breaks upgrades and Google sign-in at the same
moment. It used to live in an Actions cache, which can be evicted; the cache is
now a convenience at most and the repository is the source of truth.

Never replace this file with a newly generated key. A new key is worse than no
key: it makes every existing install uninstallable over, and Google will refuse
the sign-in. If it is ever lost, that is a decision for the owner, not a
regeneration.
