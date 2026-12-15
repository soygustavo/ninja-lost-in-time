---
Type: findings
Ticket: 02-play-requirements
Checked: 2026-12-15
---

# Google Play requirements, 2026 — brand-new personal account, one simple offline game

Answers ticket [02-play-requirements.md](../issues/02-play-requirements.md). Scenario: a **new
personal** Play Console account publishing **one offline Android game** (landscape action game,
port of "Ninja del Tiempo" in Godot 4): no permissions, no in-app billing, no ads, no data
collection. Everything below was checked **2026-12-15** against Google's own help pages unless
flagged otherwise; secondary/community sources are explicitly marked.

## TL;DR — hard gates for a brand-new personal account

1. **Closed testing: 12 testers, 14 continuous days, no bypass** for personal accounts created
   after 2023-11-13. This is the dominant calendar gate (~2 weeks minimum, plus review time).
2. **Device verification**: the account owner must verify a **real, non-rooted physical Android
   device** (Android 10+) via the Play Console mobile app before the app can go live.
3. **Build gates**: new apps must be an **AAB**, must target **API 36 (Android 16)** since
   2026-08-31, and must be **16 KB page-size aligned** (native libs) since 2025-11-01. These
   constrain the Godot export (see §9).
4. **Privacy policy is required even with zero data collection**: a hosted, publicly accessible
   URL plus a policy link/text inside the app, and the Data safety form must still be completed
   ("no data collected").
5. Play App Signing is mandatory for AABs — Google holds the app signing key; you keep an upload
   key. This feeds directly into ticket 03 (keystore/AAB mechanics).

Realistic floor from "create account" to "live on production": **~3–4 weeks**, dominated by the
14-day closed test and two review steps (production-access application ≤ ~7 days per Google;
initial release review typically a few days, no published SLA).

---

## 1. Account registration

Source: [Get started with Play Console](https://support.google.com/googleplay/android-developer/answer/6112435) (checked 2026-12-15).

- **Age/account**: must be 18+, with an active Google Account. Sign up at
  `play.google.com/apps/publish/signup` and accept the Developer Distribution Agreement.
- **Fee**: **US$25 one-time** registration fee. Payable by Mastercard, Visa, American Express,
  Discover (US only), Visa Electron (outside US). **No prepaid cards.**
- **Identity verification** (Step 5): Google "may require a valid **government ID** and a
  **credit card, both issued under your legal name**" to process the account. **If that
  information is invalid, the registration fee is not refunded.** Requirements vary by country
  (e.g. EEA/UK also ask about trader status — per secondary sources, not re-verified here).
- **How long setup takes**: Google publishes **no SLA** for identity review. Community reports
  (testerbee, backtodev, KappS, all late 2025/2026) describe same-day-to-few-days for a clean
  submission, longer if documents are rejected. **Treat "a few days" as the planning figure and
  flag it as uncertain.** The one officially-timed step later in the pipeline is the
  production-access review: "usually takes seven days or less" (see §4).
- **Personal-account-specific obligations** (Step 6, official): personal accounts must complete
  the app testing requirements (§4) **and** device verification (§8.1) before distributing apps.
- Account type matters and is chosen at signup: the closed-testing rule (§4) applies **only to
  personal accounts**; organization accounts (D-U-N-S number required) are outside its stated
  scope. Not relevant here — the user has no business — but it is the only "bypass" that exists.

## 2. Target API level (current requirement for new apps/updates)

Source: [Target API level requirements for Google Play apps](https://support.google.com/googleplay/android-developer/answer/11926878) and
[developer.android.com/google/play/requirements/target-sdk](https://developer.android.com/google/play/requirements/target-sdk) (checked 2026-12-15).

- **Starting August 31, 2026 — now in force — new apps and app updates must target
  Android 16 (API level 36) or higher** to be submitted to Google Play (phones/tablets; Wear OS
  and Automotive need 35, TV/XR need 34 — not our case).
- An extension to **November 1, 2026** could be requested via the Play Console policy-status page
  for non-compliant apps; that window has now passed and the form is aimed at existing apps with
  policy warnings. **A brand-new app submitted today must simply target API 36.**
- Historical table (official): API 35 was required from 2025-08-31; API 36 from 2026-08-31. The
  floor moves roughly yearly — expect API 37 around August 2027. **This number is
  changeable; re-check the help page at build time.**
- Consequence for the port: the exported AAB's merged manifest must say
  `android:targetSdkVersion="36"`. See §9 for the Godot side.

## 3. AAB-only rule for new apps

Source: [Inspect app versions on the Latest releases and bundles page](https://support.google.com/googleplay/android-developer/answer/9844279),
[Add or test APK expansion files](https://support.google.com/googleplay/android-developer/answer/2481797) (checked 2026-12-15).

- **Since August 2021, new apps are required to publish as Android App Bundle (.aab)**. APKs are
  no longer accepted for new apps; apps >200 MB use Play Asset/Feature Delivery (irrelevant for a
  small web-game port).
- **Using app bundles requires enrolling in Play App Signing** (official prerequisite on the same
  page; [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)).
  Practical meaning: you generate a keystore, but Google holds the **app signing key** and you
  sign uploads with an **upload key** (which Google can reset). Losing your upload key is
  recoverable; losing your app signing key scenario doesn't apply because Google keeps it. This
  is exactly the mechanics question ticket 03 will decide.
- Godot's own docs restate the rule: "All new apps uploaded to Google Play after August 2021 must
  be an AAB" ([Exporting for Android — Godot docs](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)).

## 4. Closed testing requirement for personal accounts — YES, still exists in 2026

Source: [App testing requirements for new personal developer accounts](https://support.google.com/googleplay/android-developer/answer/14151465) (fetched in full 2026-12-15);
announcement + update: [Android Developers Blog, "Ensuring high-quality apps on Google Play"](https://android-developers.googleblog.com/2023/11/ensuring-high-quality-apps-on-google-play.html)
(2023-11-09, with a **December 11, 2024 update** reducing 20 → 12 testers); official community
announcement [Reduced testing requirements for personal developer accounts](https://support.google.com/googleplay/android-developer/thread/312771181) (2024-12-11).

- **Who**: personal accounts **created after November 13, 2023** — a brand-new account always
  qualifies. The requirement is scoped **per app**. Organization accounts and personal accounts
  created on/before 2023-11-13 are outside the rule.
- **What**: run a **closed test** with **at least 12 testers opted in continuously for at least
  14 days** before you may apply for production access. (It was 20 testers at launch in Nov 2023;
  Google reduced it to 12 on 2024-12-11. The number has moved once before — **re-check the help
  page before planning the test**, though multiple sources checked Oct–Dec 2026 all still say
  12/14.)
- **Continuity rules (official FAQ)**: a tester who opts out before 14 days doesn't count; if a
  tester opts out and back in, their 14 days restart. The count is evaluated **when you apply**:
  ≥12 testers must still be opted in, having been opted in for the preceding 14 consecutive days.
  Practical advice from Google's own guidance: recruit more than 12 (e.g. 15) because dropouts
  silently reset the clock.
- **Can internal testing or another track bypass it? No.** Official track table:
  - *Internal testing*: optional, no requirements, but it **does not satisfy** the rule — the
    production track explicitly requires a **closed** test.
  - *Closed testing*: requires completed app setup; this is the required track.
  - *Open testing*: only becomes available **after** you gain production access.
  - *Production*: disabled until the closed-test criteria are met and you apply.
  - *Pre-registration*: also disabled until the requirement is met.
  The only exemptions in Google's docs are organization accounts and pre-2023-11-13 personal
  accounts — neither is available to this user.
- **Application + review**: after meeting the criteria you answer a three-part questionnaire
  (about your closed test, your app/game, your production readiness — including tester-engagement
  details and a feedback summary). Google reviews it: **"usually takes seven days or less, but can
  occasionally take longer."** If engagement was insufficient (testers not actually using the app),
  Google can require **more testing** — headcount alone is not enough.
- **Calendar impact**: minimum ~14 days of live closed testing + setup/review steps before the app
  can even be *applied for* production. Plan tester recruitment (friends/family/communities —
  Google's suggested channels) so 12+ real people stay opted in; testers must genuinely use the
  game and you must be able to summarize their feedback.

## 5. Data safety for an offline game that collects no data

Sources: [Provide information for Google Play's Data safety section](https://support.google.com/googleplay/android-developer/answer/10787469),
[Developer Program Policy](https://support.google.com/googleplay/android-developer/answer/18265346) (2026-10-29 snapshot),
[User Data policy](https://support.google.com/googleplay/android-developer/answer/10144311) (checked 2026-12-15).

- **The Data safety form is mandatory for every published app — including apps that collect no
  data at all.** Official wording: "Even developers with apps that do not collect any user data
  must complete this form **and provide a link to their privacy policy**." It applies to all
  tracks except internal-only; since closed testing is required anyway, the form must be done
  before production.
- For this game the declaration is simply **"No data collected"** — the listing then shows "This
  app doesn't collect or share your data." The encryption-in-transit / data-deletion questions
  only apply to data types you declare you collect.
- **The declaration must cover anything in the app, including third-party SDKs.** A stock Godot 4
  export ships no ads/analytics/crash SDKs and requests no Android permissions, so "no data
  collected" is accurate **as long as no SDK is ever added**. If an analytics/crash/ads SDK is
  added later, the form must be updated — and ads would also drag in the Families-policy and
  consent machinery, which this project wants to avoid.
- **Privacy policy is required even for a zero-data app** (Developer Program Policy, current):
  "All apps must post a privacy policy link in the designated field within Play Console, **and a
  privacy policy link or text within the app itself**." It must be on an active, publicly
  accessible, non-geofenced URL (no PDFs) and consistent with the Data safety section.
  → **Action item for the port**: host a short Spanish privacy policy (e.g. a GitHub Pages page
  stating "this game collects no data") and include a policy link/text inside the game (a menu or
  credits screen suffices). This is a small scope addition to F-list execution.
- The App content section also asks for an **App access** declaration (no sign-in / no gated
  functionality for this game) — trivial to complete, but part of the required setup.

## 6. Listing requirements

Sources: [Create and set up your app](https://support.google.com/googleplay/android-developer/answer/9859152),
[Add preview assets to showcase your app](https://support.google.com/googleplay/android-developer/answer/9866151) (fetched in full 2026-12-15),
[Best practices for your store listing](https://support.google.com/googleplay/android-developer/answer/13393723).

**Text (official limits):**

| Field | Limit | Notes |
|---|---|---|
| App name | **30 chars** | one localized name per language; policy also caps title length and bans promo/ranking words |
| Short description | **80 chars** | required to publish |
| Full description | **4,000 chars** | |
| Promotional description | 80 chars (separate field) | appears in search/results |

**Required graphics (official):**

- **App icon** (store listing, separate from the launcher icon): **512×512 px, 32-bit PNG with
  alpha, ≤1024 KB**, must follow
  [Google Play's icon design specifications](https://developer.android.com/google-play/resources/icon-design-specifications); no ranking/price badges.
- **Feature graphic**: **1024×500 px, JPEG or 24-bit PNG (no alpha)** — required to publish;
  keep focal content centered (cutoff zones are documented on the help page).
- **Screenshots**: **minimum 2 across device types** to publish. Phones: 2–8 screenshots,
  PNG/JPEG, ≤8 MB each, every side between **320 px and 3,840 px** (max side ≤2.3× min side for
  standard phone/tablet shots). 9:16 portrait and/or 16:9 landscape both accepted. For games,
  the *recommendation* (affects large-format promotional placement eligibility, not publishing):
  **≥3 screenshots at 1920×1080 (16:9) or 1080×1920 (9:16)** showing actual in-game experience.
  A landscape game can satisfy this with 16:9 landscape captures. Tablet/large-screen screenshots
  (min 4, 1,080–7,680 px) are optional unless you distribute to those device classes.
- **Preview video**: optional (YouTube URL; ads disabled, public/unlisted, not age-restricted),
  but "we highly recommend" it for games, and some Play surfaces require it for games.
- Alt text on graphics is recommended (accessibility).
- Metadata policy applies to all translations: no keyword spam, no "Free"/"No Ads" style text in
  title/icon — relevant since the listing will be in Spanish; write it to the same rules.

**Adaptive icon rules:** Play Console does **not** require an adaptive icon upload — the store
listing icon is the flat 512×512 PNG above. Adaptive icons are an **APK/manifest** concern
(Android 8+ launchers mask/clip legacy icons). Design rule (Google via Godot docs): keep critical
artwork inside the **safe zone — a centered circle of 66 dp diameter (264 px at xxxhdpi)**. Godot 4
export presets expose exactly the needed fields: main icon (≥192×192), **adaptive foreground and
background (≥432×432)**, and optional monochrome/themed icon (≥432×432), with documented fallbacks
([Godot docs — Providing launcher icons](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html#providing-launcher-icons)).
The map's "adaptive icon from `icon.svg`" plan maps cleanly onto: render `icon.svg` into
foreground/background layers (solid-color or gradient background recommended) at ≥432×432, plus a
192×192 main icon, plus the separate 512×512 store icon.

## 7. (Cross-check) Content rating, target audience, category

Not asked in the ticket but part of the required App content setup:

- Games must complete the **IARC content-rating questionnaire**
  ([Content rating requirements](https://support.google.com/googleplay/android-developer/answer/9859655)); an arena-survival game with
  violence will typically rate Teen-equivalent. Store-listing imagery must not contain graphic
  violence ([best practices](https://support.google.com/googleplay/android-developer/answer/13393723)).
- The **target audience declaration** ([Manage target audience and app content settings](https://support.google.com/googleplay/android-developer/answer/9867159)) determines
  whether the stricter **Designed for Families** program applies. A violent arena game should
  **not** be declared as directed at young children; declare a teen/adult audience to stay out of
  Families requirements. (Exact age-band options live in the Console; not re-verified here.)

## 8. Gates the ticket didn't ask about but that block this exact scenario

### 8.1 Device verification (new personal accounts) — hard gate

Source: [Device verification requirements for new developer accounts](https://support.google.com/googleplay/android-developer/answer/14316361) (fetched in full 2026-12-15).

- Since early 2024, **new personal-account owners must verify access to a real Android mobile
  device using the Play Console mobile app before they can make their app available on Google
  Play.**
- Device must be a **physical, non-rooted** Android phone running **Android 10+** (emulators don't
  count; the device's phone number is irrelevant; any device works, and a different one can be
  used for future re-verifications). Verification itself takes **under a minute** (QR code from
  Play Console → install Play Console mobile app → sign in as account owner → Verify).
- The plan already includes a real device (`ZY32CC37X9`) for debug-build testing — **use that same
  device for this verification**; just confirm it's non-rooted and on Android 10+.

### 8.2 16 KB page-size compatibility — technical gate, applies from day one

Sources: [developer.android.com/guide/practices/page-sizes](https://developer.android.com/guide/practices/page-sizes) (fetched 2026-12-15),
[Android Developers Blog 2025-05-08](https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html),
[official clarification, 2025-08-29](https://support.google.com/googleplay/android-developer/thread/368982598).

- All apps **targeting API 35+** must support **16 KB memory page sizes on 64-bit devices**.
  Required for new apps/updates since **2025-11-01** (blog; Google later clarified the deadline is
  Nov 1 2025 after a wrong-date message, with extensions to 2026-05-31 for existing apps). The
  current developer.android.com page states that **from February 1, 2027, updates that don't
  support 16 KB can't be released at all**. Since our app will target API 36, **it must be 16 KB
  aligned from the first upload** — Play Console checks bundles and flags non-compliance.
- What matters technically: every native `.so` (the Godot engine libs count — Godot apps *do*
  have native code) must be ELF-segment aligned to 16 KB (`2**14`), and the bundle zip-aligned
  accordingly (AGP ≥8.5.1 / NDK r28+ produce this by default). Verify with
  `bundletool dump config --bundle=x.aab | grep alignment` (want `PAGE_ALIGNMENT_16K`) and
  `zipalign -c -P 16 -v 4` on the generated APKs.
- Note the wording discrepancy above (Nov 2025 blog vs Feb 2027 hard-block on the docs page):
  either way the safe planning stance for a December-2026 new app is **"must be 16 KB compatible
  now."** Marked as a fact with mildly conflicting official wording.

### 8.3 64-bit requirement (standing)

New apps must include 64-bit native code (arm64-v8a/x86_64) — in force since August 2019
([64-bit requirement](https://developer.android.com/google/play/requirements/64-bit)). Godot exports arm64-v8a by default; keep it in the
AAB (it's also what the 16 KB check inspects).

### 8.4 Review times

- Production-access application: "usually seven days or less" (official, §4).
- First production release review: no published SLA; commonly a few days. **Uncertain — plan
  slack.**
- Closed-test builds on internal/closed tracks are distributed to testers within seconds/minutes
  (official).

## 9. Godot 4 interaction notes (flags for ticket 03 and execution)

Google-side facts above are engine-agnostic. The engine-side claims below are **community-sourced
(MEKAI devlog Nov 2026; shipth-is/godot-android-sdk-upgrade; jeromestphan blog; godotforum)** —
consistent across sources but not verified against Godot release notes in this pass. **Verify
against the exact Godot version chosen in F1 before trusting them.**

- **Target SDK 36**: Godot 4 AAB export requires **Gradle build enabled**, and the **Target SDK
  override lives in the Gradle Build section** of the export preset. Community reports (late
  2026): Godot **4.5.x** export templates default to compile/target SDK **35** (a default 4.5
  export would be *rejected* by today's Play rule) while **4.6.3+/4.7** default to **36**. Older
  lines (4.0–4.4) ship templates at 33/34 and no longer get updates.
- **16 KB alignment**: community reports put Godot's 16 KB support at **4.5** (templates built with
  NDK r28+, which aligns 16 KB by default per Android docs). 4.0–4.4 templates are **not** 16 KB
  compatible; there is a third-party backport effort (shipth-is) for older lines — prefer a
  current official version instead.
- **Android 16 back-gesture bug**: community reports that targeting SDK 36 on Android 16+ breaks
  the back gesture unless the Godot fix (issue #117653, in 4.6.3+/4.7) is present — relevant
  because testers' devices will increasingly run Android 16. Another reason to use a recent Godot.
- **Verification, not trust**: after export, check the built AAB itself — merged manifest
  `targetSdkVersion`, `bundletool` alignment output, and a real-device install (the map's F-step
  device flow already does the install half). Google also publishes an official
  [Godot export guide](https://developer.android.com/games/engines/godot/godot-export) (updated Nov 2026) worth reading during F1.
- **Keystore/Play App Signing** (feeds ticket 03): generate the upload keystore in Godot's export
  preset flow; enroll the app in Play App Signing during Console setup; Google then re-signs with
  the app key. Godot docs warn the keystore password rules and that the release keystore must be
  configured before export ([Godot docs](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)).
- **Adaptive icon**: Godot export fields `launcher_icons/adaptive_foreground_432x432` /
  `adaptive_background_432x432` / `main_192x192` (+ monochrome) — see §6.

## 10. Calendar-gate summary (new personal account, checked 2026-12-15)

| Step | Gate | Time | Bypass? |
|---|---|---|---|
| Register account | $25 fee, 18+, gov ID + card in legal name | hours–days (no SLA; uncertain) | none |
| Identity verification | gov ID; fee not refunded if invalid | days (no SLA; uncertain) | none |
| Device verification | physical non-rooted Android 10+ device, Play Console app | <1 min, must precede publish | none for personal accounts |
| Build compliance | AAB + target API 36 + 16 KB aligned + 64-bit | engineering (Godot version choice) | none |
| App setup | store listing, Data safety ("no data collected"), privacy policy URL + in-app text, IARC rating, target audience, app access | hours of work | none |
| **Closed test** | **≥12 testers opted in, 14 consecutive days** | **≥14 days, hard** | **none for personal accounts** (org accounts exempt) |
| Production access application | 3-part questionnaire; Google review | ≤~7 days usually | none |
| First release review | standard review | days (no SLA) | none |

**Bottom line for the plan**: the port can produce a signed AAB and asset pack well before
publication, but the user should (a) create the Play account early — identity verification is
outside anyone's control; (b) recruit 15+ testers (buffer over the 12 minimum) and start the
closed test the moment a testable build exists; (c) keep the build 16 KB-aligned and API-36-target
from the first export; (d) prepare a hosted Spanish privacy policy and an in-app policy line.

## Sources (all checked 2026-12-15)

Primary (Google):
- https://support.google.com/googleplay/android-developer/answer/6112435 — Get started with Play Console (fee, ID, steps)
- https://support.google.com/googleplay/android-developer/answer/11926878 — Target API level requirements
- https://developer.android.com/google/play/requirements/target-sdk — target SDK policy (same facts)
- https://support.google.com/googleplay/android-developer/answer/9844279 — AAB required since Aug 2021; Play App Signing prerequisite
- https://support.google.com/googleplay/android-developer/answer/14151465 — App testing requirements for new personal accounts (12/14 rule, tracks, application, review ≤7 days)
- https://android-developers.googleblog.com/2023/11/ensuring-high-quality-apps-on-google-play.html — announcement + 2024-12-11 update (20→12)
- https://support.google.com/googleplay/android-developer/thread/312771181 — official 20→12 announcement (2024-12-11)
- https://support.google.com/googleplay/android-developer/answer/14316361 — Device verification requirements
- https://support.google.com/googleplay/android-developer/answer/10787469 — Data safety form (required even with no data; privacy policy link)
- https://support.google.com/googleplay/android-developer/answer/18265346 — Developer Program Policy (privacy policy link in Console + in-app)
- https://support.google.com/googleplay/android-developer/answer/9859152 — Create and set up your app (30/80/4000 limits)
- https://support.google.com/googleplay/android-developer/answer/9866151 — Preview assets (icon/feature graphic/screenshot specs)
- https://support.google.com/googleplay/android-developer/answer/9859655 — Content rating requirements (IARC)
- https://support.google.com/googleplay/android-developer/answer/9867159 — Target audience and app content settings
- https://developer.android.com/guide/practices/page-sizes — 16 KB requirement (Feb 1 2027 update block; NDK r28+/AGP 8.5.1+ guidance)
- https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html — 16 KB Nov 1 2025 requirement
- https://support.google.com/googleplay/android-developer/thread/368982598 — 16 KB deadline clarification (Nov 1 2025; extensions to May 31 2026)
- https://developer.android.com/google/play/requirements/64-bit — 64-bit requirement
- https://developer.android.com/google/play/resources/icon-design-specifications — icon design specs

Engine (Godot) / community (marked as such in §9):
- https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html — launcher icons, AAB note, keystore flow
- https://developer.android.com/games/engines/godot/godot-export — official Google Godot export guide
- MEKAI Games devlog (Nov 2026), shipth-is/godot-android-sdk-upgrade README, jeromestphan.com export guide, forum.godotengine.org thread 142631 — Godot version/targetSDK/16 KB claims (community-sourced)