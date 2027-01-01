# Releasing the app

Everything here is done once, and some of it can never be undone. Read the
whole page before starting.

## The permanent bits

| Thing | Value | Can it change later? |
| --- | --- | --- |
| Application id | `com.dhruvapps.kidslearning` | **No.** Play keys an app on it forever. A change is a new app. |
| Upload key | `android/app/upload-keystore.jks` | Only through Play's key reset, once. Keep two copies. |
| App name on the launcher | `Milo's Learning Club` in `AndroidManifest.xml` | Yes, but the Play title must match it. |

Changing the application id also gives the app a fresh, empty storage area: every
device starts again at zero stars. That is why it is already done in this
version, before anyone has installed a build.

## 1. Make the upload key (Android Studio)

1. **Build → Generate Signed App Bundle or APK → Android App Bundle → Next.**
2. **Create new…** and fill in:
   - Key store path: `android/app/upload-keystore.jks`
   - Key alias: `upload`
   - Validity: 25 years or more
   - Password and key password: use a long one, and store it in a password
     manager. Losing it means the app can never be updated.
3. Finish the wizard only as far as the key creation. The actual build can be
   done from the command line afterwards.

## 2. Point the build at the key

Create `android/key.properties` (already ignored by git) in this shape:

```properties
storePassword=the store password you chose
keyPassword=the key password you chose
keyAlias=upload
storeFile=upload-keystore.jks
```

`storeFile` is relative to `android/`. A missing `key.properties` stops a
release build with a message pointing here — it never falls back to the debug
key, because Play rejects debug-signed uploads and a debug-signed install cannot
be updated by a real one.

## 3. Build

```powershell
flutter build appbundle --release   # what Play wants
flutter build apk --release         # a sideload copy, same signature
```

Check the size before uploading:

```powershell
flutter build appbundle --release --analyze-size
```

## 4. Version numbers

`version: 1.0.0+1` in `pubspec.yaml`. The part after `+` is the version code and
must go **up** for every upload, even for a fix. Play refuses a version code it
has already seen. Bump both for a real change: `1.0.1+2`.

## 5. Play Console

1. Create the app with the package id above.
2. **Monetise → Products → In-app products**, create:
   - `unlock_all` — the one-time unlock. Price ₹199 in India, $3.99 elsewhere.
3. **Setup → License testing** — add your own Google account so a purchase can
   be made and refunded without being charged.
4. **App content** — fill in the data safety form from
   `docs/privacy_policy.md`, set the target audience to children under 13, and
   paste the public privacy policy URL.
5. Upload the bundle to **Internal testing** first, install from the Play link,
   and test:
   - one real purchase of `unlock_all`, then reinstall and confirm it is still
     unlocked (restore path);
   - one cancelled purchase, and one restore on a device that never bought it.
6. Promote to closed testing, then production. A new personal developer account
   needs 12 testers for 14 days before production is allowed.

## 6. Before you press publish

- [ ] Real support address in `docs/privacy_policy.md`, published at a public URL
- [ ] Placeholder email `support@example.com` removed everywhere
- [ ] Icon, splash and title checked on a clean install
- [ ] `flutter analyze` and `flutter test --concurrency=1` both clean
- [ ] `key.properties`, `*.jks` and `*.keystore` still absent from git
- [ ] `unlock_all` price and title approved in Play Console
- [ ] Data safety form matches `docs/privacy_policy.md`
