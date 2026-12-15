---
Ticket: [04-privacy-policy.md](../issues/04-privacy-policy.md)
Type: draft — **approved by the user as-is, 2026-12-15** (publish at execution; refresh the date)
Target: https://soygustavo.github.io/chrononinja-privacy/ — GitHub Pages repo
  `soygustavo/chrononinja-privacy`, created at execution (F4). Convert to a single
  `index.html` when publishing.
Decisions this draft implements (2026-12-15, user-confirmed): hosted on GitHub Pages
under `soygustavo`; bilingual (Spanish first, English under it); no contact email.
Note for publishing: refresh the "Last updated / Última actualización" date on the day
the page goes live.
---

# Draft: privacy policy page (one page, both languages)

## Facts this text is built on (verified, not assumed)

- Proof build manifest (`.scratch/chrono-ninja-native/toolchain-proof/android/build/src/main/AndroidManifest.xml`):
  zero `<uses-permission>` entries, `android:allowBackup="false"`, game category, landscape.
- High score persists via Godot `ConfigFile` in `user://chrono-ninja.cfg` — app-private
  storage on-device only (handoff doc §1).
- Stock Godot 4 export ships no analytics/ads SDKs; the port adds no network code
  (handoff doc §3: synthesized audio, self-contained project).

---

## Page content

# Privacidad / Privacy — Ninja del Tiempo

App: **Ninja del Tiempo** (Android), package `com.apps77g.chrononinja`.

## Español

**Datos recopilados: ninguno.** _Ninja del Tiempo_ es un juego de arcade para Android que
funciona sin conexión. La app no recopila, no almacena en servidores y no comparte ningún
dato personal.

- **Sin conexión:** la app funciona completamente sin internet y no solicita ningún permiso
  de Android.
- **Sin rastreo:** no incluye analíticas, publicidad ni SDKs de terceros.
- **Sin cuentas:** no requiere registro ni inicio de sesión.
- **Datos en tu dispositivo:** la única información que la app guarda es tu puntuación más
  alta y los ajustes locales; se almacenan exclusivamente en el almacenamiento privado de la
  app en tu dispositivo (ni siquiera se copian en la copia de seguridad del sistema). No salen
  de tu dispositivo y se eliminan al desinstalar la app.

**Cambios:** cualquier cambio en esta política se publicará en esta misma dirección.

_Última actualización: 15 de diciembre de 2026._

## English

**Data collected: none.** _Ninja del Tiempo_ is an offline arcade game for Android. The app
does not collect, store on servers, or share any personal data.

- **No network:** the app works fully offline and requests no Android permissions.
- **No tracking:** it contains no analytics, no ads, and no third-party SDKs.
- **No accounts:** no registration or sign-in required.
- **Data on your device:** the only information the app keeps is your high score and local
  settings; they are stored exclusively in the app's private storage on your device (they are
  not even included in system backups). They never leave your device and are removed when you
  uninstall the app.

**Changes:** any change to this policy will be published at this same URL.

_Last updated: December 15, 2026._