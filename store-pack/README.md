# Store asset pack (ticket 15)

> Everything the human Play-listing steps need, on disk: flat store icon, feature graphic,
> per-era + game-over screenshots, and the Spanish listing drafts within Play's text limits —
> so listing entry is fast once the account exists. This directory carries a `.gdignore`: Godot
> never imports or exports the pack (repo material for Play Console, never shipped inside the
> AAB). Specs from `.scratch/chrono-ninja-native/findings/02-play-requirements.md` §6 (checked
> 2026-12-15); screenshots are ticket 19's verified captures. Account registration, listing
> entry and the Data safety form remain human steps.

## Files → Play Console fields

| File | Play Console field | Play spec | Verified 2026-12-16 |
|---|---|---|---|
| `icon-512.png` | App icon (store listing) | 512×512 px, 32-bit PNG with alpha, ≤ 1024 KB | 512×512, sRGBA (alpha channel present), 10 KB ✓ |
| `feature-graphic-1024x500.png` | Feature graphic | 1024×500 px, JPEG or 24-bit PNG (no alpha) | 1024×500, 24-bit PNG (rgb, no alpha), 34 KB ✓ |
| `screenshots/*.png` | Phone screenshots (2–8) | PNG/JPEG ≤ 8 MB, every side 320–3840 px, longest side ≤ 2.3× shortest | 5 shots, 720×1600 portrait, 43,176–62,964 bytes, ratio 2.222 ✓ |

## Provenance

- **`icon-512.png`** — rendered on this machine from the web game's `icon.svg`
  (`~/Games/vibes/chrono-ninja/icon.svg`, the same source as the launcher icon —
  [docs/04-android.md](../docs/04-android.md)), with the corners squared (`rx` dropped → a flat
  full-bleed square for the listing; the rounded corners are the launcher mask, not a store
  requirement), alpha channel forced to PNG32 (Play's "32-bit PNG with alpha" is a format
  requirement; the art is fully opaque).
- **`feature-graphic-1024x500.png`** — composed on this machine from the fixed palette
  ([docs/01-rules.md](../docs/01-rules.md): background `#1a1b26`, accent `#7aa2f7`, foreground
  `#a9b1d6`, headband red `#f7768e`), the game's own font
  (`assets/fonts/JetBrainsMonoNerdFont-Regular.ttf`), an `icon.svg` tile and the in-game objective
  line verbatim; focal content centered.
- **`screenshots/`** — verbatim copies of ticket 19's verified on-device captures
  (`.scratch/native-android-port/screenshots/t19-*.png`; ZY32CC37X9 moto g30, Android 12,
  portrait + touch-worded build):

  | Pack file | Ticket 19 capture | Shows |
  |---|---|---|
  | `era-feudal.png` | `t19-era-feudal.png` | ÉPOCA FEUDAL — shurikens, fragmentos, HUD |
  | `era-edo.png` | `t19-era-edo.png` | EDÔ SOMBRÍO — chasing specters |
  | `era-3026.png` | `t19-era-3026.png` | AÑO 3026 — drones + orange bullets |
  | `gameover.png` | `t19-gameover.png` | EL TIEMPO TE ATRAPÓ + record |
  | `gameover-fragments.png` | `t19-gameover-fragments.png` | same screen, "4 fragmentos recogidos" |

  **Resolution note (the ticket asks for it):** 720×1600 portrait is the phone's portrait render
  resolution — every capture meets Play's hard screenshot limits (every side 320–3840 px, ratio
  ≤ 2.3, ≤ 8 MB) but sits below the 1080×1920 recommendation for large-format promotional
  placement (a recommendation, not a publishing gate); nothing is upscaled. Ticket 13's landscape
  captures do not qualify under the portrait-only revision of 2026-12-16.

  Recommended upload order: `era-feudal`, `era-edo`, `era-3026`, then `gameover`
  (`gameover-fragments` is a verified alternate/spare — Play accepts up to 8 phone shots; more
  verified t19 captures — title, help, slip-active, stick — stay in the tracker folder if more
  are wanted).

## Listing drafts (Spanish — copy-paste)

Metadata policy applies to every translation: no promo/ranking wording, no keyword spam (finding
02 §6). The privacy line below matches the Data safety declaration ("no data collected").

### App name (≤ 30 chars) — 16/30

```
NINJA DEL TIEMPO
```

Matches the in-game title verbatim (`scenes/title.tscn`; the spec keeps the in-game title as
NINJA DEL TIEMPO — the repo folder name is not branding).

### Short description (≤ 80 chars) — 75/80

```
Sobrevive a las anomalías y recoge fragmentos de tiempo para volver a casa.
```

(The in-game objective line, portal clause reworded.)

### Full description (≤ 4000 chars) — 1459/4000

```
Ninja del Tiempo es un juego de arcade de supervivencia: un ninja perdido en el tiempo. Un fallo temporal te ha dejado perdido entre eras — sobrevive a las anomalías y recoge fragmentos de tiempo para abrir el portal a casa.

TRES ÉPOCAS, TRES AMENAZAS
La línea temporal cambia cada 22 segundos y con ella el peligro:
· ÉPOCA FEUDAL — shurikens que cruzan la arena hacia ti.
· EDÔ SOMBRÍO — espectros samurái que te persiguen y aceleran.
· AÑO 3026 — drones que te disparan desde el cielo.
La dificultad crece con el tiempo: más enemigos, más rápidos.

DESLIZAMIENTO TEMPORAL
Tu carta: un toque rápido en la pantalla y el mundo se ralentiza al 30 % durante 2,4 s para esquivar lo imposible. Después recarga 8 s: no te hace invulnerable, solo te da tiempo.

FRAGMENTOS Y RÉCORD
Sobrevive y suma +10 puntos por segundo; recoge fragmentos de tiempo para 40 puntos extra más bonus por racha. Tu mejor puntuación (MEJOR) queda guardada en el dispositivo.

VIDAS
Tres vidas (los rombos rojos). Un impacto cuesta una vida y concede 1,6 s de invulnerabilidad… hasta que llega EL TIEMPO TE ATRAPÓ. Toca para volver a intentarlo.

CONTROLES TÁCTILES
· Joystick flotante: arrastra el dedo donde quieras para moverte.
· Toque rápido: deslizamiento temporal.
· Botón de pausa o el botón atrás: pausa — continuar o salir.

SIN CONEXIÓN, SIN DATOS
Juega completamente sin conexión. No recopila ni comparte datos personales, y no incluye anuncios ni compras dentro de la app.
```

## Alt text (accessibility — Play recommends it on every graphic)

- `icon-512.png`: "Icono de Ninja del Tiempo: una cabeza de ninja con cinta roja sobre fondo azul oscuro."
- `feature-graphic-1024x500.png`: "Banner oscuro con el icono del ninja, el título NINJA DEL TIEMPO y las tres épocas del juego."
- `era-feudal.png`: "Juego en la época feudal: el ninja esquiva shurikens en la arena de neón, con el HUD de vidas, puntos y época."
- `era-edo.png`: "Juego en la época edo: espectros samurái persiguen al ninja por la arena."
- `era-3026.png`: "Juego en el año 3026: drones disparan balas naranjas al ninja."
- `gameover.png` / `gameover-fragments.png`: "Pantalla de fin de partida: EL TIEMPO TE ATRAPÓ con segundos sobrevividos, fragmentos recogidos y récord."
