# 05 — Powerups handoff (for another agent, after the port)

> Split from the handoff doc §5 into English per ticket 01. Powerups enter **when the touch port
> is already in the project**, to avoid fighting over the same code. The port does **not** refactor
> the game loop: it leaves stable anchors.

## Proposed powerups (5)

1. **Escudo (shield):** absorbs the next hit (no life lost), with a flash.
2. **Campo temporal (time field):** `world_scale` to 0.5 for 3 s (stackable down to 0.3).
3. **Imán de fragmentos (fragment magnet):** attracts fragments toward the player for 5 s.
4. **Puntuación ×2 (score ×2):** for 8 s.
5. **Vida extra (extra life):** +1 life (cap 5), very rare.

## Spawn rules

- Every ~12 s, one single powerup in field; its own silhouette and color (a mix of the palette),
  emissive to stand out; picked up via `Area3D` like the fragments.
- HUD indicator with the remaining time of the active effect.

## Anchors in the native code

- `spawner.gd`: a powerup timer **separate** from the enemy/fragment timers.
- `run.gd`: effects with timers (shield active, magnet, ×2) consumed in `hurt()` and scoring.
- Pickup: copy the pattern of `pickup.gd` (fragment).

## Restrictions for the powerups agent

- One Godot project; do not touch `input`/HUD owned by the port without coordinating.
- Use the run's seeded RNG (reproducibility).
- Test on the real device with `adb` and a clean logcat.
- Update `docs/` with what was added.