<div align="center">

# 🦁🦅🐂👼 Glory Quest Arcade

### *The Kerubic Signs descend into Samsara: four legendary beings, four unique battles, one sacred mission.*

A browser-playable Godot arcade collection built around the four Holy Living Creatures (Tetramorph) from Ezekiel 1:10 and Revelation 4:7, drawing from the **Hermetic**, **Thelemic** and **Gnostic** mystical traditions.

[![Play in browser](https://img.shields.io/badge/▶_play-in_your_browser-ff9f1c)](https://khrollo963.github.io/Occult-Video-Game-/)
[![Godot 4.8](https://img.shields.io/badge/Godot-4.8-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Export Web](https://github.com/khrollo963/Occult-Video-Game-/actions/workflows/export-web.yml/badge.svg)](https://github.com/khrollo963/Occult-Video-Game-/actions/workflows/export-web.yml)
[![Leaderboard: Supabase](https://img.shields.io/badge/leaderboard-Supabase-3ecf8e?logo=supabase&logoColor=white)](docs/leaderboard-setup.md)

[The Games](#-the-four-games) · [Controls](#-controls) · [Occult Themes](#-occult-themes) · [Local Development](#-local-development) · [Leaderboard](#-leaderboard) · [Status](#-status--roadmap)

![Glory Quest Arcade main menu with the four character cards: Yuri, Raph, Gabe and Mike](docs/screenshots/menu.png)

</div>

---

## 💡 What is this?

Four short arcade games behind one menu. Pick a Kerub, or press **Start Game** for a random one. Each run ends in a score, a local personal best and, if the build is configured for it, a spot on the global leaderboard.

The menu also has **Lore**, **Scripture**, **Dev Team**, **Settings** (per-game tuning, background style, visual effects, medals), **Leaderboard** and the **Arcade Codex** (recent runs and mastery goals).

## 🎮 The four games

| Mike's Daunting Quest | Gabe's Spectacular Collector |
| :---: | :---: |
| ![Mike the lion in level 1, Malkuth, of the side-scroller](docs/screenshots/mike.png) | ![Gabe the eagle flying among apples while a demon fires at it](docs/screenshots/gabe.png) |
| **Yuri's Crazy Endless Runner** | **Raph's Funny Flight** |
| ![Yuri the bull running toward obstacles](docs/screenshots/yuri.png) | ![Raph the angel climbing between platforms with a chalice above](docs/screenshots/raph.png) |

| Character | Game | Genre | Score | Mastery goal |
| --- | --- | --- | --- | --- |
| **Mike** (Lion) | Mike's Daunting Quest | Side-scrolling platformer + melee | Reach the goal; defeat enemies | Reach chapter 10 |
| **Gabe** (Eagle) | Gabe's Spectacular Collector | Flying collector / hazard dodge | Collect apples; survive hazards | Reach wave 9 |
| **Yuri** (Bull) | Yuri's Crazy Endless Runner | Endless runner (jump + duck) | Distance travelled | Run 1000m |
| **Raph** (Angel) | Raph's Funny Flight | Vertical platformer | Height climbed | Climb 5000m |

- **Mike** climbs ten levels named for the Sephiroth, Malkuth to Keter, with melee and ranged attacks and 5 HP. Keter is still a work in progress.
- **Gabe** flaps through 9 waves, collecting apples (green 10, red 20, yellow 30), shooting demons and picking up hearts to heal.
- **Yuri** jumps ground obstacles, ducks overhead beams, chains combos and grabs shield, slow and multiplier power-ups.
- **Raph** bounces up through normal, moving, crumbling, spiked, spring and golden platforms, with chalices to restore HP.

## 🕹️ Controls

See **Settings → How to Play** in-game for the full control reference.

| Action | Keys |
| --- | --- |
| Move | `A` / `D` or Arrow keys |
| Jump / flap | `Space` |
| Attack | `Enter` (Mike, Gabe) |
| Duck | `S` or Down arrow (Yuri) |
| Pause | `Escape` (currently Mike only) |

On-screen touch buttons (◀ ▶ JUMP DUCK ATK) are drawn in all four games.

![Settings screen with per-game tuning sliders, initials, visual effect toggles and medals](docs/screenshots/settings.png)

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
│   ├── enemies/          # Enemy sprites
│   ├── obstacles/        # Hazard / platform sprites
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

---

## 📈 Status & Roadmap

### What's done

- [x] Godot 4 project with four playable prototypes
- [x] Main menu (character select, random start, Lore, Dev Team, Scripture, Settings, Leaderboard, Arcade Codex)
- [x] Settings with per-game tuning sliders + background style toggle
- [x] How to Play + Controls in Settings
- [x] Shared HUD, game over flow, scene transitions
- [x] Local high scores + medals; global Supabase leaderboard
- [x] AudioManager, EventBus, VFX particles, parallax backgrounds
- [x] Character sprite pipeline (`tools/slice_sprites.py`)
- [x] GitHub Pages Web export CI
- [x] Button sheen shader on menu buttons
- [x] Yuri duck mechanic for overhead obstacles
- [x] On-screen touch controls

### What's left (stretch)

- [ ] Full boss battles for Raph (original README vision)
- [ ] Dedicated occult art pass (replace placeholder sprites)
- [ ] Localization

### Development phases

| Phase | Theme | Delivered |
| --- | --- | --- |
| 1 ✅ | Foundation | Repo, Godot project, main menu, four prototypes, Web CI |
| 2 ✅ | Arcade Polish | AudioManager, transitions, local scores, EventBus, VFX, How to Play |
| 3 ✅ | Visual Identity | Parallax backgrounds, placeholder sprites, hit/glow shaders |
| 4 ✅ | Game Depth | Mike level variety, Gabe 9 waves, Yuri power-ups, Raph hazards + HP |
| 5 ✅ | Global Leaderboard | OccultVideoGame Supabase project, 3-char initials, public leaderboard UI |
| 6 ✅ | Meta & Release | Menu high scores, medals, random-start splash, Leaderboard button |
| 7 ✅ | Production | UID fixes, headless tests, visual quality preset, leaderboard docs |

The longer backlog lives in [.github/ROADMAP.md](.github/ROADMAP.md).

---

<div align="center">

*Built with Godot 4 • Inspired by the Western Esoteric Tradition • Glory Quest Arcade*

</div>
