# skySX

**skySX** est notre version de [Vice-Tay](https://github.com/TaynanGT/Vice-Tay) (lui-même basé sur [VIctory](https://github.com/Marvisak/VIctory)). Elle sert à jouer à la version Xbox Series du jeu sur PC, en **Series X** ou en **Series S**.

> **Notre machine : tout ici tourne et a été mesuré sur une NVIDIA GeForce RTX 5060 8 Go et un Intel Core i5-12400F (6 cœurs, 12 fils), avec 32 Go de RAM, sous Windows 11.**
>
> Les réglages (multicœur, réserves de la carte, RAM) sont faits pour cette config. Sur une autre machine, ils peuvent demander des ajustements.

**Aucun fichier, code ou élément du jeu n'est dans ce dépôt.** Il te faut ta propre copie du jeu (version Xbox Series 1.0.2.1). skySX n'est ni affilié ni approuvé par le développeur ou l'éditeur du jeu.

## Ce qu'on a changé par rapport à Vice-Tay

**Le code de Vice-Tay n'est pas modifié** (base `a252348`). Tout passe par ses propres réglages (`VICTORY_*`), dans le script `Lancer-SeriesS.ps1` :

| Réglage | Ce qu'il fait |
|---|---|
| Base de `scripts\play.ps1` | Les réglages de Vice-Tay pour toutes les cartes. |
| `WAVE_WIDE=1` + `WAVE_WIDE_ONLY` | Les 4 programmes wave64 que NVIDIA prend en forme large. `play.ps1` ne met que la liste, qui n'est lue qu'avec `WAVE_WIDE=1` : sans lui, leurs dessins sont perdus. |
| **Multicœur** : `THIN`, `ASYNC_SUBMIT`, `THIN/UNDER/LAND_THREADS=6/4/3`, `MAP_THREADS=1`, `PIPELINE_WORKERS=3`, `JOIN_PARTS=8`, `UPLOAD_AHEAD`, `INDIRECT_BATCH=2`, `PLACED_ORDER` | Le travail réparti sur les 12 fils d'un 6 cœurs. |
| **1080p** : `VICTORY_OUTPUT=1920x1080` (+ `DISPLAY_MODE`) | La taille que le jeu rend vraiment. Sans elle, il rend en 3840x2160. L'image est calculée aux 2/3 (1280x720) puis agrandie par le jeu. |
| **Carte 8 Go** : `CARD_BUFFERS_MIN_KB=64`, `CARD_BUFFERS_MB=1024`, `CARD_WINDOWS_MB=256` | Des réserves sur la carte adaptées à 8 Go. |
| **RAM** : `WINDOW_BUDGET_MB=2048` | Plafonne les copies de fenêtres de la mémoire du jeu, seulement quand la RAM du PC manque. |
| `PIPELINE_BOOK=1` | Note chaque pipeline créé par le jeu, pour le compiler à l'avance. |
| `PANEL=1` | Panneau de performances : FPS, GPU, CPU, VRAM, RAM. F3 le cache. |

**Mesuré** sur le PC ci-dessus, en Series X 1080p :

| | |
|---|---|
| Images/s en se déplaçant | **15 à 17** (contre 2,8 avec Vice-Tay en 4K) |
| VRAM utilisée | **environ 6 Go** sur les 8 de la carte |

## Installer

1. Installe Rust (la version est fixée par `rust-toolchain.toml`), Visual Studio Build Tools (C++) et un pilote graphique à jour.
2. Compile, depuis ce dossier :
   ```
   cargo build --locked --profile diag -p victory --features diagnostics
   ```
3. Mets ta copie du jeu dans un dossier `gta vi` **à côté** de ce dépôt. Sinon, donne son chemin avec `-GameDir "D:\chemin\du\jeu"`, ou dans la variable `VICTORY_GAME_DIR`.

## Jouer

- `Lancer-SeriesX.cmd` : Series X.
- `Lancer-SeriesS.cmd` : Series S.

Chaque lancement fait, dans l'ordre :
1. **Shaders** : ils sont traduits la première fois, ce qui prend environ 3 min 20. Ensuite, l'étape est sautée tant que la build et les réglages n'ont pas changé.
2. **Pipelines** : ceux que tes parties précédentes ont dessinés sont compilés à l'avance. Environ 2 min la première fois, quelques secondes après.
3. **Le jeu**.

Options (à ajouter au `.cmd`, ou en lançant `Lancer-SeriesS.ps1`) :

| Option | Effet |
|---|---|
| `-Windowed` | Une fenêtre au lieu du plein écran. F11 bascule en jeu. |
| `-RayTracing` | Lumière indirecte (intérieurs éclairés), environ un tiers plus lent. |
| `-Resolution 2560x1440` | Une autre taille du jeu : 1280x720, 1664x936, 1920x1080, 2560x1440 ou 3840x2160. |
| `-SkipWarm` | Lance le jeu sans précharger. |
| `-PreloadOnly` | Précharge sans lancer le jeu. |
| `-FullWarm` | Compile **tous** les pipelines du carnet (environ 88 000, de 2 h 30 à 3 h 30 la première fois). Si tu l'arrêtes, il reprend là où il s'est arrêté. |

Le cache, les sauvegardes et les journaux sont dans `%LOCALAPPDATA%\victory-vicetay`. Les pipelines compilés vont dans le cache du pilote NVIDIA : ils sont perdus si le pilote change.

## Limites connues

- **RAM** : en Series X, le jeu prend environ 22 Go. Avec 32 Go, garde un fichier d'échange géré par Windows. La Series S demande moins de mémoire que la Series X.
- **VRAM** : sur une carte de 8 Go, Windows ne donne qu'environ 6,5 à 7 Go. Ne monte pas `TEXTURE_ROOM_PERCENT` : on a mesuré que la carte dépassait alors son budget.
- **Series S** : les indications de touches peuvent paraître petites (en cours d'étude).

## Licence et crédits

GPL-3.0-or-later, comme Vice-Tay (`LICENSE`). Tout le travail sur l'émulateur vient de Vice-Tay et de ceux qu'il crédite : voir [README-Vice-Tay.md](README-Vice-Tay.md). skySX y ajoute seulement les scripts de lancement et leurs réglages.
