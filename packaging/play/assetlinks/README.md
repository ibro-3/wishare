Host this (with `__RELEASE_SHA256__` replaced by the **release upload key's**
SHA-256 certificate fingerprint, colon-separated uppercase hex, e.g. from
`keytool -list -v` or Play Console → App signing) at:

  https://wishare.app/.well-known/assetlinks.json

`AndroidManifest.xml` declares `android:autoVerify="true"` for
`https://wishare.app/pair`. Until this file is served with HTTP 200 and a valid
matching fingerprint, Android App Links verification fails (links fall back to
a browser prompt; the app still works). Get the fingerprint with:

  keytool -list -v -keystore wishare-release.jks -alias wishare

or, for Play App Signing, from the Console's App Signing page (upload key vs
app-signing key: Android verifies against the **app-signing** key Play
publishes; include both fingerprints if unsure).
