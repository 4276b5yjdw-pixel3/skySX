# skySX (branche smooth-motion)

> **La version de [skySX](https://github.com/4276b5yjdw-pixel3/skySX) avec NVIDIA Smooth Motion**, la génération d'images du pilote (RTX 40 et 50). On peut y lancer les 4 versions pour les comparer : Series S et Series X, avec et sans Smooth Motion.

**skySX** est notre version de [Vice-Tay](https://github.com/TaynanGT/Vice-Tay) (lui-même basé sur [VIctory](https://github.com/Marvisak/VIctory)). Elle sert à jouer à la version Xbox Series du jeu sur PC, en **Series X** ou en **Series S**.

> **Notre machine : tout ici tourne et a été mesuré sur une NVIDIA GeForce RTX 5060 8 Go et un Intel Core i5-12400F (6 cœurs, 12 fils), avec 32 Go de RAM, sous Windows 11.**
>
> Les réglages (multicœur, réserves de la carte, RAM) sont faits pour cette config. Sur une autre machine, ils peuvent demander des ajustements.

**Aucun fichier, code ou élément du jeu n'est dans ce dépôt.** Il te faut ta propre copie du jeu (version Xbox Series 1.0.2.1). skySX n'est ni affilié ni approuvé par le développeur ou l'éditeur du jeu.

## Ce qu'on a changé par rapport à Vice-Tay

Base : Vice-Tay `a252348`. Le code de Vice-Tay n'a qu'**un seul correctif** :
- **Le plafond de RAM (`WINDOW_BUDGET_MB`) marche vraiment.** Avant, Vice-Tay ne comptait que les copies qu'il avait le droit de lâcher. Le plafond n'agissait donc jamais : on mesurait 3,9 à 4,7 Go de copies sous un plafond de 2 Go. Maintenant, toutes les copies comptent, et les plus vieilles dont plus rien ne se sert sont lâchées. Correctif repris de [LooperSalty/AnyXboxX#466](https://github.com/LooperSalty/AnyXboxX/pull/466), écrit par KainanP.

Tout le reste passe par les propres réglages de Vice-Tay (`VICTORY_*`), dans le script `Lancer-SeriesS.ps1` :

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

## Mesures : Series S ou Series X ?

Ces mesures sont tirées des journaux du jeu, qui notent les images/s toutes les 5 secondes, sur notre PC, en 1080p. Les chiffres ne comptent que les moments dans le monde, sans les écrans de chargement.

| | Series S (12 min) | Series X (15 min) | **Series S optimisée (39 min)** | Series X optimisée (7 min) |
|---|---|---|---|---|
| Images/s (médiane) | 16,4 | 15,4 | **16,1** | 11,0 |
| Images/s, minute par minute | 13 à 18 | 15 à 16 | **16 à 18** | 14 à 15,6, puis chute jusqu'à 0,4 |
| 10 % des moments les plus lents | 7,7 | 10,8 | **11,5** | 1,2 |
| Images de plus de 100 ms | 2 par min | 0,9 par min | **0,9 par min** | 4,4 par min |
| Objets dessinés par image | 3 000 | 4 700 | 3 900 | 4 300 |
| RAM du jeu (médiane / max) | 20,4 / 22,0 Go | 22,7 / 23,5 Go | 21,3 / 23,0 Go | 22,3 / 23,8 Go |
| Mémoire réservable restante, au plus bas | 2,9 Go | 0,35 Go | **2,1 Go** | 0,3 Go |
| VRAM (médiane / max) | 5,7 / 5,7 Go | 5,8 / 6,0 Go | 6,0 / 6,1 Go | 5,9 / 6,1 Go |
| Plantages | 0 | 0 | 0 | 0 |

« Optimisée » veut dire avec le correctif RAM et les ombres baissées (voir plus bas).

**Sur une machine de 32 Go, joue en Series S.** Elle donne les mêmes images/s que la X, elle est plus régulière, et elle a tenu 39 minutes avec de la mémoire en réserve. La Series X demande environ 2,3 Go de RAM de plus. Avec 32 Go, il ne reste alors que 0,3 Go de mémoire réservable, au bord du plantage.

À titre de comparaison, Vice-Tay en 4K Series X tournait à 2,8 images/s sur ce PC.

## NVIDIA Smooth Motion

Smooth Motion est la génération d'images du **pilote** NVIDIA, sur les RTX 40 et 50. Le pilote insère une image calculée entre deux images du jeu : il y a deux fois plus d'images affichées, mais le jeu ne réagit pas plus vite. Ce n'est **pas** le DLSS Frame Generation. Il marche avec les jeux DirectX 11, DirectX 12 et Vulkan, et Vice-Tay utilise DirectX 12.

**Comment on l'active pour une seule version :**
- Le pilote garde le réglage **par nom d'exe**. Avec `-SmoothMotion`, le jeu tourne donc avec une copie de la même build, `target\diagictory-sm.exe`.
- `tools\smooth-motion` active Smooth Motion pour ce seul nom. `victory.exe` reste sans, ce qui permet de comparer les deux.
- Pour compiler l'outil :
  ```
  cd tools\smooth-motion
  cargo build --release
  ```

**Officiel ou pas :**
- NVIDIA ne publie aucune API pour activer Smooth Motion depuis une application sous Windows. La seule méthode officielle est l'application NVIDIA : Graphisme, Paramètres de programme, ajouter `victory-sm.exe`, puis Smooth Motion activé.
- L'outil écrit les identifiants de réglage de NVIDIA Profile Inspector, que NVIDIA ne documente pas et peut changer.
- Sans droits administrateur, le pilote refuse le réglage « API autorisées », qui garde alors sa valeur par défaut. Si Smooth Motion ne s'active pas, passe par l'application NVIDIA.

| Version | Lancement |
|---|---|
| Series S | `Lancer-SeriesS.cmd` |
| Series S + Smooth Motion | `Lancer-SeriesS.cmd -SmoothMotion` |
| Series X | `Lancer-SeriesX.cmd` |
| Series X + Smooth Motion | `Lancer-SeriesX.cmd -SmoothMotion` |

### Premières mesures avec Smooth Motion

| | Series S optimisée (39 min) | Series X optimisée (7 min) | **Series X + Smooth Motion** (3 min) | **Series S + Smooth Motion** (3 min) |
|---|---|---|---|---|
| Images/s calculées par le jeu (médiane) | 16,1 | 11,0 | 3,8 | 12,5 |
| 10 % des moments les plus lents | 11,5 | 1,2 | 0,6 | 1,8 |
| RAM du jeu (médiane / max) | 21,3 / 23,0 Go | 22,3 / 23,8 Go | 22,1 / 23,1 Go | 20,4 / 21,0 Go |
| Mémoire réservable restante, au plus bas | 2,1 Go | 0,3 Go | 0,4 Go | 4,6 Go |
| VRAM (médiane / max) | 6,0 / 6,1 Go | 5,9 / 6,1 Go | 5,8 / 6,1 Go | 5,7 / 6,1 Go |

**Record : 38 FPS affichés par le panneau sur l'écran de chargement**, avec 9 dessins par image et 3,6 Go de VRAM, dans une partie avec Smooth Motion. Le panneau n'avait encore jamais dépassé la limite de 30 images/s du jeu. C'est un pic instantané : les moyennes sur 5 secondes du journal restent à 32 au plus, dans toutes nos parties.

**Limites de ces mesures :**
- Le journal compte les images que le **jeu** calcule. Il ne voit pas celles que le pilote ajoute : pour elles, il faut le compteur de l'application NVIDIA.
- Les parties avec Smooth Motion ne durent que 3 minutes dans le monde, surtout le début, qui est la phase la plus lourde. Des parties plus longues restent à faire.

## Ombres baissées (optionnel)

Les réglages d'ombres du jeu sont dans son fichier `settings.xml`, dans `%LOCALAPPDATA%\victory-vicetay\data\7952987A\storage\settings\`. Nous y avons :
- désactivé les ombres secondaires : `shadowParticleShadows`, `shadowAlphaTintedShadows` et `rtDynamicShadows` à `false` ;
- baissé la qualité des ombres principales, en ajoutant `directionalShadowQuality` (soleil) et `localShadowQuality` (lampes) à `0.000000` dans `<advancedGraphics>`.

Le jeu connaît ces deux derniers réglages mais ne les écrit pas dans son fichier : leur effet exact n'est pas encore mesuré. Sauvegarde le fichier avant de le modifier.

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

- **RAM** : le jeu prend 20 à 23 Go. Avec 32 Go, garde un fichier d'échange géré par Windows, d'au moins 16 Go si tu joues en Series X.
- **Processeur** : c'est lui qui limite sur ce PC. Il passe environ 50 ms par image à préparer le travail de la carte graphique, qui n'est utilisée qu'à moitié.
- **VRAM** : sur une carte de 8 Go, Windows ne donne qu'environ 6,5 à 7 Go. Ne monte pas `TEXTURE_ROOM_PERCENT` : on a mesuré que la carte dépassait alors son budget.
- **Series S** : les indications de touches peuvent paraître petites (en cours d'étude).

## Licence et crédits

GPL-3.0-or-later, comme Vice-Tay (`LICENSE`). Tout le travail sur l'émulateur vient de Vice-Tay et de ceux qu'il crédite : voir [README-Vice-Tay.md](README-Vice-Tay.md). skySX y ajoute les scripts de lancement, leurs réglages et le correctif RAM de KainanP.

La version sans Smooth Motion : la branche [`main`](https://github.com/4276b5yjdw-pixel3/skySX). Le code NVAPI de `tools\smooth-motion` vient du launcher d'AnyXboxX (`crates/anyxboxx-launcher/src/smooth_motion.rs`).
