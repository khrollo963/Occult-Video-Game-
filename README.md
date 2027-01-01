<div align="center">

# 🦁🦅🐂👼 Glory Quest Arcade

### *The Kerubic Signs descend into Samsara: four legendary beings, four unique battles, one sacred mission.*

A browser-playable Godot arcade collection built around the four Holy Living Creatures (Tetramorph) from Ezekiel 1:10 and Revelation 4:7, drawing from the **Hermetic**, **Thelemic** and **Gnostic** mystical traditions.

[![Play in browser](https://img.shields.io/badge/▶_play-in_your_browser-ff9f1c)](https://khrollo963.github.io/Occult-Video-Game-/)
[![Godot 4.8](https://img.shields.io/badge/Godot-4.8-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Export Web](https://github.com/khrollo963/Occult-Video-Game-/actions/workflows/export-web.yml/badge.svg)](https://github.com/khrollo963/Occult-Video-Game-/actions/workflows/export-web.yml)
[![Leaderboard: Supabase](https://img.shields.io/badge/leaderboard-Supabase-3ecf8e?logo=supabase&logoColor=white)](docs/leaderboard-setup.md)

[The Games](#-the-four-games) · [Controls](#-controls) · [Occult Themes](#-occult-themes) · [Local Development](#-local-development) · [Leaderboard](#-leaderboard) · [Status](#-status--roadmap)

![Glory Quest Arcade main menu with a star canopy and the four character cards: Yuri, Raph, Gabe and Mike](docs/screenshots/menu.png)

</div>

---

## 💡 What is this?

Four short arcade games behind one menu. Pick a Kerub, or press **Start Game** for a random one. Each run ends in a score, a local personal best and, if the build is configured for it, a spot on the global leaderboard.

The menu also has **Lore**, **Scripture**, **Dev Team**, **Settings** (background style, initials, visual effects, parallax, How to Play, medals), **Leaderboard** and the **Arcade Codex** (recent runs and mastery goals).

## 🎮 The four games

| Mike's Daunting Quest | Gabe's Spectacular Collector |
| :---: | :---: |
| ![Mike the lion jumping through Malkuth among grass platforms, a mystery block and a sorcerer](docs/screenshots/mike.png) | ![Gabe the eagle flying among apples, demons and hazards](docs/screenshots/gabe.png) |
| **Yuri's Crazy Endless Runner** | **Raph's Funny Flight** |
| ![Yuri the bull on a four-lane temple track with coins and spikes](docs/screenshots/yuri.png) | ![Raph the angel climbing color-coded platforms with chalices and spiked ledges](docs/screenshots/raph.png) |

| Mike Anointed Mode | Gabe Phoenix form |
| :---: | :---: |
| ![White-lion Mike after collecting a star, with Score 700 on the HUD](docs/screenshots/Mike_Star.png) | ![Gabe in Phoenix form firing a spread of flame shots](docs/screenshots/gabe_phoenix.png) |

| Character | Game | Genre | Score | Current medal |
| --- | --- | --- | --- | --- |
| **Mike** (Lion) | Mike's Daunting Quest | Side-scrolling platformer + melee and ranged | Reach the goal; defeat enemies | Reach level 5 |
| **Gabe** (Eagle) | Gabe's Spectacular Collector | Flying collector / hazard dodge | Collect apples; survive hazards | Reach wave 20 |
| **Yuri** (Bull) | Yuri's Crazy Endless Runner | Four-lane matching runner | Distance, coins, and matched obstacles | Run 1000m |
| **Raph** (Angel) | Raph's Funny Flight | Vertical platformer | Height climbed | Climb 5000 height |

- **Mike** climbs twelve Sephiroth chapters, Malkuth to Keter, with 5 HP, a double jump, melee, and a ranged shot. Malkuth, Yesod, Hod, and Netzach are authored courses with branching routes; Netzach is an emerald sky parkour with left-right and up-down moving terraces. Dragons and the sorcerer patrol the ledges. Hearts restore 1 HP. Mystery blocks drop either a star for **Anointed Mode** (10 seconds of invincibility) or a sword for **Justice Mode** (rapid fire and a fire burst on every attack), each worth **+700** points. Hidden collection swords award **+1000** points. Keter is still a work in progress.
- **Gabe** flaps through 20 waves, collecting apples (green 10, red 20, yellow 30), shooting demons, dodging scorpions, and picking up hearts. Each wave raises every score award by 1.8%, up to 36% on wave 20, and the run stays endless after that. A clock slows time. A Phoenix pickup grants a timed fire form, and one Phoenix resurrection per run restores full health and resets the combat frame.
- **Yuri** changes lanes with Up / Down, then matches the obstacle: Space jumps ground spikes, Shift ducks beams, Enter charges golems. Ground evade awards **+150**, beam evade **+200**, and a broken golem **+441**. Coins, healing coins, Salt Shield, Salt Time, and Bull Rush sit on the track. The star starts **Gold Rush**: every coin turns gold for 9 seconds.
- **Raph** bounces up through left, center, and right routes on color-coded platforms: normal, moving, crumbling, spiked, spring, golden, and amber breaking ledges. Spring pads grant invincible frames and a phase-through boost. Chalices restore HP.

## 🕹️ Controls

See **Settings → How to Play** in-game for the full control reference.

| Action | Keys |
| --- | --- |
| Move | `A` / `D` or Left / Right arrows |
| Jump / flap | `Space` |
| Mike melee / Gabe shot | `Enter` |
| Mike ranged shot | `Shift` |
| Yuri lanes | `Up` / `Down` arrows |
| Yuri jump spikes | `Space` |
| Yuri duck beams | `Shift` |
| Yuri charge golems | `Enter` |
| Pause | `Escape` (currently Mike only) |
| Confirm | `Enter` / `Space` |

On-screen touch buttons are drawn per game: Mike gets move / jump / attack / shift, Gabe gets move / jump / attack, Yuri gets lane / jump / duck / charge, and Raph gets left / right.

---

## 🔮 Occult Themes

| Character | Element | Zodiac | Hermetic Principle |
| --- | --- | --- | --- |
| **Mike** | Fire | Leo | Sulfur: Spirit ascending |
| **Gabe** | Air/Water | Scorpio | Mercury: The Word in motion |
| **Yuri** | Earth | Taurus | Salt: Matter reclaimed |
| **Raph** | Quintessence | Aquarius | The Great Work completed |

---

## 🚀 Local Development

1. Open the project in **Godot 4.8** (the version CI uses), or run `godot4.exe` from the project root if present.
2. Regenerate character frames (needs Pillow): `.venv\Scripts\python.exe tools\slice_sprites.py`
3. Generate placeholder art: `python tools/generate_placeholders.py`
4. Player settings persist to `user://settings.cfg`; scores to `user://arcade_save.cfg`.
5. Copy `config/leaderboard.cfg.example` → `config/leaderboard.cfg` and fill in the Supabase URL and anon key (see [docs/leaderboard-setup.md](docs/leaderboard-setup.md)).

Run the same smoke test as CI:

```bash
godot --headless --path . --script tests/run_smoke.gd
```

## 📁 Project Structure

```
Occult-Video-Game-/
├── addons/               # Editor plugin (Ziva agent)
├── assets/
│   ├── characters/       # Source PNGs + frames/*.tres
│   ├── enemies/          # Enemy sprites, including Mike dragons
│   ├── obstacles/        # Hazard / pickup sprites
│   ├── platforms/        # Mike platform art
│   ├── fonts/
│   └── ui/               # Theme, shaders
├── audio/                # Music
├── config/
│   └── leaderboard.cfg.example
├── docs/
│   ├── leaderboard-setup.md
│   └── screenshots/
├── scenes/
│   ├── levels/
│   │   ├── Michael/      # Mike platformer
│   │   ├── Gabriel/      # Gabe collector
│   │   ├── Uriel/        # Yuri runner
│   │   └── Raphael/      # Raph vertical jumper
│   ├── UI/               # Menu, settings, leaderboard, HUD
│   └── vfx/              # Shared particle effects
├── scripts/              # Autoloads
├── supabase/migrations/  # Leaderboard schema
├── tests/                # Smoke and feature tests
├── tools/
│   ├── generate_placeholders.py
│   └── slice_sprites.py
└── project.godot
```

---

## 🏆 Leaderboard

Global scores are stored in the Supabase project **OccultVideoGame**, under 3-character arcade initials. Setup instructions: [docs/leaderboard-setup.md](docs/leaderboard-setup.md).

For local dev, copy `config/leaderboard.cfg.example` to `config/leaderboard.cfg` and add your anon key. For GitHub Pages, set the `SUPABASE_URL` and `SUPABASE_ANON_KEY` repository secrets so CI injects the config at export time.

## ❓ Known Issues

- On a fresh clone, delete `.godot/` and reimport if you see invalid UID warnings.
- The theme is referenced via `res://assets/ui/arcade_theme.tres` in `project.godot` (not hand-written UIDs).
- Mike chapters Tiphereth through Keter still use the older generated layouts. Keter remains a work in progress.
- Current medals are a short list: First Run, Yuri 1000m, Gabe Wave 20, Mike Level 5, and Raph 5000 height.

---

## 📈 Status & Roadmap

### Done now

- [x] Four playable games with the current mechanics above
- [x] Star-canopy main menu (character select, random start, Lore, Dev Team, Scripture, Settings, Leaderboard, Arcade Codex)
- [x] Settings with background style, initials, visual effects, parallax, How to Play, and medals
- [x] Shared HUD, game over flow, scene transitions
- [x] Local high scores + medals; global Supabase leaderboard
- [x] AudioManager, EventBus, VFX particles, parallax backgrounds
- [x] Character, enemy, obstacle, and Mike platform art in the current games
- [x] GitHub Pages Web export CI
- [x] Per-game on-screen touch controls

### Next

- [ ] Finish Mike's remaining Sephiroth, Tiphereth through Keter, one level at a time
- [ ] Keep README screenshots current as those levels land
- [ ] Add better achievements and milestones across all four games
- [ ] Open Beta on Play2Review
- [ ] Release on Steam Browser
- [ ] Art and readability pass on any remaining placeholder pieces
- [ ] Localization

### Later

- [ ] Boss encounters, if the original stretch vision still holds
- [ ] Extra game modes, once the four core games feel settled

The longer backlog lives in [.github/ROADMAP.md](.github/ROADMAP.md).

---

<div align="center">

*Built with Godot 4 • Inspired by the Western Esoteric Tradition • Glory Quest Arcade*

</div>
