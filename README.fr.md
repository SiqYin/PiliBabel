> **Déclaration :** distribuer les paquets d'installation de PiliBabel sans autorisation constitue une violation de droits. Veuillez télécharger uniquement depuis la source officielle [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Texte intégral : [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logo : une tour de Babel en spirale abstraite et avant-gardiste — cinq croissants blancs effilés s’élevant en rythme, symbole des langues qui convergent au-delà des frontières.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Un client Bilibili tiers avec traduction par IA.</b></p>
    <p>Babel — abattre la barrière de la langue, pour que chacun profite de bilibili dans la sienne.</p>
    <p>Réunit les 151 langues officiellement prises en charge par bilibili et 7 de plus qu'il ne couvre pas — chinois traditionnel, wu simplifié et traditionnel, hokkien de Taïwan, et zhuang, Tâi-gí — en une seule liste.</p>
    <p>La traduction fonctionne dès l'installation, sur le modèle gratuit de bilibili — aucune clé d'API requise.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <b>Français</b> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Accueil" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dynamiques" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Moi" />
</div>

<br/>

> **Avertissement.** PiliBabel est un client **non officiel, open source et tiers**. Il n'est **ni affilié à, ni approuvé par, ni sponsorisé par** bilibili / bilibili Inc. Toutes les API proviennent des points d'accès publics officiels ; **aucun contenu payant n'est déverrouillé ni piraté**. Merci de lire en entier les sections [Avertissement](#avertissement) et [Licence](#licence).

## Qu'est-ce que PiliBabel ?

PiliBabel est un **fork tiers indépendant construit au-dessus de [PiliNara](https://github.com/Starfallan/PiliNara)**, et il hérite de tout ce dont PiliNara hérite :

```
bilibili (API publique officielle)
        ▲
   PiliPala / PiliPalaX        — le projet d'origine
        ▲
   PiliPlus                    — fork actif
        ▲
   PiliNara                    — fork de PiliPlus (ajustements personnels)
        ▲
   PiliBabel  ← vous êtes ici   — fork de PiliNara
```

PiliBabel conserve **toutes les fonctionnalités de PiliNara / PiliPlus** (voir le [journal des fonctionnalités héritées](#journal-des-fonctionnalités-héritées-de-pilinara--piliplus) en bas de page) et ajoute **deux capacités phares que les clients amont n'ont pas** :

> **Traduction d'interface et de contenu par IA** — toute l'application (libellés d'interface, titres de vidéos, noms des UP, commentaires, dynamiques, fil d'actualité et même les danmaku en direct) s'affiche dans la langue **que vous** choisissez.

Et depuis la 1.0, cela fonctionne **dès l'installation** : le modèle de traduction est **intégré**. bilibili a ouvert son propre modèle de traduction, [Index-Translate](https://github.com/bilibili/Index-Translate), servi par un point d'accès public gratuit. PiliBabel pointe dessus par défaut : la traduction marche dès que vous installez l'application — sans inscription, sans clé, sans facture. Si vous préférez votre propre modèle, la voie « API personnelle » est toujours là, à un clic.

> **Un son au casque vraiment synchronisé** — avec un casque Bluetooth ou filaire, le son ne traîne plus derrière l'image. L'application officielle y parvient ; PiliNara et PiliPlus, non, en l'état. PiliBabel demande désormais **AudioTrack** à mpv en priorité : comme le client officiel, ce backend **mesure** la latence de sortie audio, là où **OpenSL ES** (l'ancien réglage par défaut) ne fait que l'**estimer**.

## Fonctionnalités principales

- **Un son au casque sans retard.** Le lecteur utilise désormais le backend **AudioTrack** de mpv par défaut (ordre `audiotrack,aaudio,opensles`) au lieu d'**OpenSL ES**. AudioTrack rapporte une latence **mesurée** — il lit le nombre d'images déjà restituées et l'horodatage de présentation de l'appareil — exactement comme le font l'application officielle bilibili et le `MediaSync` d'Android pour aligner image et son. OpenSL ES ne fait que l'**estimer** : sur un casque Bluetooth, l'horloge audio dérivait et l'image s'affichait en avance. À l'usage, le retard a pratiquement disparu. L'ordre reste modifiable dans Réglages → Vidéo → Périphérique de sortie audio.

- **La traduction par IA, partout.** Barres de navigation, cartes vidéo, pages de détail, commentaires, dynamiques, ainsi que les écrans Moi / Favoris / Historique / Messages / Recherche — un balayage global couvre **environ 1 650 chaînes d'interface**, plus le contenu dynamique (titres, noms d'auteurs, compteurs).
- **Deux moteurs, un seul interrupteur.** *Intégré* (par défaut) utilise le point d'accès gratuit officiel **Index-Translate** de bilibili (niveaux `Auto / 2B / 9B / 35B` ; `Auto` route l'UI en direct vers `Index-Translate-2B` rapide avec disjoncteur et secours `2B` immédiat) sans configuration. *API personnelle* cible tout endpoint compatible OpenAI `/chat/completions` ; résumé vidéo et traduction restent **totalement indépendants**.
- **Une seule liste de langues, pour les deux moteurs.** La liste des langues cibles n'est pas scindée selon le moteur : c'est la même quel que soit celui que vous choisissez. Elle réunit les **151 langues** du modèle officiel de bilibili et **7 de plus qu'il ne couvre pas** — chinois traditionnel, wu simplifié et traditionnel, hokkien de Taïwan, et zhuang, Tâi-gí. Les variantes régionales et d'écriture restent des **entrées séparées** au lieu d'être fusionnées : l'arabe marocain / égyptien / najdi / levantin sont chacun une option à part, tout comme le serbe, l'ouzbek et l'ourdou en cyrillique ou en latin.
- **Franc sur la couverture.** Les langues incluses dans l'inventaire officiel sont couvertes par le modèle de bilibili. Les quelques-unes qui en sont absentes — chinois traditionnel, et les dialectes chinois et langues minoritaires ci-dessus que bilibili ne référence pas — apparaissent quand même dans la liste, signalées comme telles, pour que vous sachiez d'un coup d'œil qu'un meilleur résultat peut nécessiter votre propre modèle.
- **Traduit une fois, puis figé.** Chaque chaîne source est traduite **exactement une fois** ; le résultat est conservé localement et **jamais retraduit** quand vous rouvrez un écran — le même principe que le client officiel, pour des traductions stables et prévisibles.
- **Bascule Original ⇄ Traduction commentaire par commentaire** (une petite icône, pas un mot). Les `@mentions / [émojis] / #sujets# / liens` sont préservés comme jetons, et **les commentaires contenant des hyperliens sont traduits tout en gardant le lien cliquable**.
- **Traduction des danmaku** — un interrupteur indépendant dans la barre de contrôle en haut à droite du lecteur, **désactivé par défaut** et soumis à une confirmation dont le texte est lui-même traduit. Une fois activé, les danmaku en avance sur la tête de lecture sont prétraduits par **lots d'environ 15 secondes** (un saut au milieu est traité correctement, pas depuis le début), si bien que la traduction est généralement prête quand ils défilent.
- **Interrupteur du mode réflexion** (`enable_thinking`) pour arbitrer entre qualité et rapidité, plus des boutons **« tester la traduction »** et **vider le cache** dans les réglages.
- **Changement de langue rapide** : requêtes par lots avec concurrence limitée sur un cache persistant ; changer de langue reconstruit une fois l'écran courant, pour ne pas vous laisser devant du texte non traduit. Désactiver la traduction par IA restaure tout l'affichage en texte d'origine et n'envoie **absolument aucune requête**.
- **Prise en main au premier lancement.** À la première ouverture, une boîte de dialogue en anglais propose d'activer la traduction. En acceptant, elle active la traduction, sélectionne le modèle intégré, ouvre la page de réglages IA et demande immédiatement quelle langue vous voulez — un nouvel utilisateur passe de « tout juste installé » à « application traduite » en deux appuis.
- **Une lecture qui marche partout dans le monde.** PiliBabel sélectionne le point de terminaison étranger (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) que le `playurl` géo-routé de bilibili propose déjà, au lieu de vous épingler sur un nœud continental (Alibaba Cloud / Shenzhen) — les utilisateurs hors de Chine continentale ne subissent donc plus les blocages « le son continue, l'image se figent ». Vous pouvez toujours épingler un CDN manuellement dans les réglages.
- **Une page « Thème et couleurs » de style Material You.** Clair / sombre / suivre le système se choisissent parmi **trois cartes d'aperçu en direct** — chacune dessine une miniature de l'interface réelle avec les couleurs que ce mode appliquerait (la carte « suivre le système » est coupée en diagonale, clair en haut à gauche, sombre en bas à droite). En dessous : **couleurs dynamiques** (issues du fond d'écran système quand l'appareil le permet), **sombre haute contrastée** (surfaces noires, plus reposantes la nuit) et **lecteur toujours sombre**. La moitié couleur conserve toute la palette FlexScheme — **19 teintes de base**, plus un **« style de palette »** distinct qui décide de la façon dont chaque couleur de conteneur est dérivée de la teinte de base, indépendamment de la teinte choisie.
- **LXGW WenKai est fourni avec l'application.** La police **霞鹜文楷 (LXGW WenKai)** est **incluse et définie par défaut** — une police chinoise chaleureuse et très lisible, disponible dès l'installation, au lieu d'aller la chercher dans un sélecteur. Elle s'applique à toute l'interface *et* aux danmaku. Vous pouvez revenir à la police système, choisir n'importe quelle police installée, ou importer votre propre `.ttf` / `.otf` / `.ttc` ; une police choisie explicitement avant la mise à jour est conservée. Le poids et la taille restent réglables comme avant.

## Cache audio hors ligne et téléchargement dans un dossier local (propre à PiliBabel)

Deux fonctions absentes de PiliNara / PiliPlus — et la principale raison d'utiliser ce fork.

### Cache audio (la piste seule)

- Dans le menu en haut à droite de la page vidéo, *Cache audio* se trouve juste sous *Cache vidéo* ; dans la barre supérieure de la page d'écoute, un bouton *Cache audio* est placé à gauche de trier / minuterie / plus.
- Qualité au choix : Hi-Res sans perte, Dolby Atmos, 192K, 132K ou 64K — la même liste de préréglages que la qualité vidéo.
- Le fichier est écrit dans son conteneur d'origine (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`), sans transcodage.
- La page de cache est scindée en *Vidéos en cache* / *Audio en cache* et retient le module utilisé la dernière fois.
- Un appui sur un élément audio en cache ouvre directement le lecteur audio ; suppression à l'unité ou en lot.

### Téléchargement dans un dossier local

- *Télécharger dans un dossier local* est une entrée distincte du menu de la page vidéo, juste sous *Cache audio* : le cache dans l'application et l'enregistrement dans votre dossier sont deux actions séparées.
- Elle demande d'abord *Télécharger la vidéo* ou *Télécharger l'audio*, puis la qualité (vidéo / audio).
- Le dossier se choisit via le gestionnaire de fichiers du système (Paramètres → *Dossier de téléchargement*) ; modifiable ou effaçable à tout moment. S'il n'est pas encore défini, le sélecteur s'ouvre directement.
- La vidéo est récupérée comme un flux multiplexé unique (`fnval=1`) : sur le disque arrive donc un MP4 que n'importe quel lecteur ouvre.
- L'audio conserve son format d'origine, comme le cache interne.
- Les fichiers portent le titre de la vidéo et n'écrasent jamais un téléchargement existant.

## Les deux moteurs de traduction

| | Intégré (par défaut) | API personnelle |
|---|---|---|
| Modèle | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | tout modèle compatible OpenAI |
| Point d'accès | `index-translate.bilibili.com/v1` | votre URL de base |
| Clé d'API | **inutile** | la vôtre |
| Coût | gratuit | selon votre fournisseur |
| Requêtes | micro-lots JSON (6 visibles / 8 préchargés) + repli 4× | par lots (≤ 16 par requête) |
| Langues supplémentaires | — | toute langue que votre modèle connaît |

**Micro-lots JSON sur le moteur intégré.** PiliBabel envoie de petits micro-lots JSON (6 chaînes visibles / 8 préchargées par requête) pour réduire les allers-retours HTTP d'un facteur 6 à 8. En cas de format invalide, seuls les emplacements erronés sont retraduits, avec repli transparent vers 4 requêtes unitaires concurrentes.

**Mise à niveau depuis la 0.3.x.** Vos réglages d'API personnelle — URL de base, clé et modèle — sont **laissés exactement tels que vous les avez configurés**. Le choix du moteur passe simplement au modèle intégré : au premier lancement après la mise à niveau, vous serez donc sur le modèle gratuit de bilibili ; ouvrez *Réglages → IA → Fonctions IA → moteur de traduction* et repassez à *API personnelle* pour revenir instantanément à votre configuration.

## Comment fonctionne la traduction d'interface (technique)

Le dépôt n'a **aucune couche de ressources i18n / ARB** — les chaînes d'interface sont en chinois en dur. Plutôt que de réécrire chaque widget, PiliBabel ajoute une fine couche de traduction par-dessus :

1. **Un habillage de recherche global.** `lib/services/ui_translate/` expose une fonction de premier niveau `uiTx(String src)`. Un `Text('中文')` devient `Text(uiTx('中文'))`. Un **codemod scripté** l'a appliqué à tout le projet (`tool/ui_translate_*.py`) — environ **223 fichiers / 1 650 chaînes** — en retirant automatiquement le mot-clé `const` devenu invalide là où c'était nécessaire (y compris les génériques comme `const X<T>(...)` et les noms pointés comme `const Positioned.fill(...)`), et en convertissant les déclarations `static const` de listes / maps en `static final`.
2. **Un cœur `GetxService`** (`ui_translate_service.dart`) :
   - un cache persistant **source → traduction** (adossé à GetStorage), donc chaque chaîne est traduite une fois et réutilisée pour toujours ;
   - `tx()` lit d'abord un `RxInt revision`, puis décide : si désactivé → retourne l'original ; si la cible est le **chinois simplifié (`zh-CN`)** → retourne l'original sans requête API (le contenu de bilibili est très majoritairement en chinois simplifié). Toute autre cible — y compris le chinois traditionnel, le cantonais, le wu et le minnan — passe par le moteur configuré ; appartenir à la famille chinoise ne suffit pas à sauter la traduction. Ensuite : servir depuis le cache ou **mettre en file** ;
   - les chaînes en file sont traitées par un **pool de workers continu en pipeline** sur 4 niveaux LIFO bornés (`urgent` ↔ `primaryVisible` max 96 > `secondaryVisible` max 96 > `precache` max 300, plafonné à 3 workers), avec limitation périodique `250ms` et persistance par drapeau sale `4s` + vidage en arrière-plan. Taille : **6 / 8** intégré, **≤ 16 (≤ 10 concurrents)** en API personnelle.
3. **Résolution du moteur.** `TranslateProvider` (`builtin` / `custom`) détermine l'URL, la clé et le modèle utilisés par la couche de transport ; à cela près, les deux moteurs partagent un seul chemin de code et une seule liste de langues — changer de moteur est donc un simple réglage, **jamais un autre jeu de fonctionnalités**.
4. **Le transport** réutilise le même canal **en flux** que le résumé vidéo par IA — `AiChatService.streamChat` → `{base}/chat/completions` avec `stream: true` (compatible avec les passerelles qui ne gèrent que le flux) — étendu pour que la traduction puisse utiliser ses **propres** `apiUrl` / `apiKey` / `model` et un drapeau `enable_thinking`. Le changement est **rétrocompatible**, le résumé vidéo continue de fonctionner tel quel.
5. **Les phrases interpolées** passent par `uiTxP(template, args)` : une phrase entière avec des marqueurs `{0}`/`{1}` est traduite comme une clé stable (le prompt demande au modèle de conserver les marqueurs), puis les valeurs sont réinjectées — les chaînes du type `"共 {0} 条"` se traduisent donc sans abîmer les parties dynamiques.
6. **Table des langues** (`app_language.dart`) : chaque `AppLanguage` porte un autonyme d'affichage, une chaîne de prompt `toModel` qui encode les conventions d'écriture et de région, et un indicateur précisant si l'inventaire officiel de bilibili la couvre. Les règles d'écriture (simplifié / traditionnel) et les consignes de cohérence dialectale n'atteignent le modèle **que par le prompt**, et une passe déterministe de normalisation côté client corrige ensuite les caractères récalcitrants.
7. **Les commentaires** passent par `uiTxComment(text, id)`, en gardant `@ / [émojis] / #sujet# / lien` comme jetons intacts ; les segments de texte riche portant des liens sont traduits tout en préservant la reconnaissance des liens, et un ensemble d'identifiants par commentaire pilote la bascule Original ⇄ Traduction.
8. **Danmaku** (`danmaku/view.dart`) : lorsqu'il est activé, le préchargement parcourt `[tête, tête + 15s]` par pas de `3s` avec balayage complet des tranches `100ms` sur un pool HTTP d'arrière-plan isolé (`6` connexions, sémaphore) ; les danmakus en direct utilisent uniquement la lecture synchrone `txCachedOnly`.
9. **Clés de stockage** : `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Interface de réglages** : une seule page de premier niveau « Fonctions IA » (`lib/pages/setting/ui_translate/`), avec des blocs indépendants pour le résumé vidéo IA et la traduction d'interface.

**CDN mondial (`VideoUtils.getCdnUrl`).** Les URL de flux sont signées, et réécrire l'hôte d'une URL la fait rejeter en 403 — la lecture ne réécrit donc jamais l'hôte. PiliBabel renvoie l'URL géo-routée que bilibili remet à l'IP du client, et lorsque la liste de candidats contient déjà un point de terminaison étranger (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`) c'est celui-là qui est préféré. Les téléchargements, où un échange d'hôte est sans risque, préfèrent en plus le point de terminaison Akamai mondial et passent au candidat signé suivant lorsqu'une ligne se bloque ou refuse une reprise. Les liens P2P bruts `/v/resource` retombent toujours sur le relais existant pour éviter les 404.

**Compromis de conception / limites connues.** Comme les chaînes sont habillées sur place plutôt qu'extraites en ressources, quelques paramètres de chaîne non `Text` et certains segments de texte riche sont encore complétés progressivement. Les chaînes qui servent aussi de **clés logiques** (comparées avec `==`, utilisées comme noms d'onglet tels que `简介`, ou comme libellés d'énumération dans des switch) ne sont **délibérément pas** habillées en bloc, afin de ne pas casser le comportement. La traduction des danmaku est faite au mieux sur un canevas défilant — sous des danmaku très denses, vous pouvez brièvement voir l'original avant que la traduction n'arrive. La traduction nécessite un réseau ; sans lui, les cibles non chinoises ne prennent simplement pas effet. Le point d'accès intégré est un service public gratuit exploité par bilibili — s'il est un jour limité en débit ou indisponible, l'application vous le signale et vous pouvez passer à votre propre API.

## Compilation et vérification

L'application se compile avec un SDK Flutter patché ainsi que des paquets `material_ui` / `cupertino_ui` patchés, via `lib/scripts/patch.ps1` et `lib/scripts/build.ps1` (exactement comme PiliNara / PiliPlus). GitHub Actions produit un **APK de débogage** à chaque push (`.github/workflows/ui-translate-debug.yml`), et **publier un tag `v*` compile et publie automatiquement les artefacts Android, Windows et Linux** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Plateformes
- [x] Android
- [ ] iOS
- [ ] Tablette
- [x] Windows
- [x] Linux

PiliBabel fournit des compilations **Android (APK), Windows et Linux** dans les Releases ; iOS et tablette ne sont pas encore empaquetés dans ce fork.

<br/>

## Téléchargement

Récupérez une compilation dans les **Releases**, ou clonez le dépôt et compilez-le localement.

### Arch Linux

Merci à [@nlsdt](https://github.com/nlsdt) pour l'empaquetage (la recette PiliNara vaut aussi pour PiliBabel).

```bash
sudo pacman -S pilinara      # via le dépôt Arch Linux CN
paru -S pilinara-bin         # ou via AUR : pilinara-bin (précompilé) / pilinara (source)
```

<br/>

## Journal des modifications : 2.6.x → 3.13.31

Résumé des étapes clés. L'historique détaillé figure dans `CHANGELOG.md`.

- **2.6.x–3.8.x** — Cache audio hors ligne et téléchargements locaux, base CDN outre-mer et gRPC, lecture adaptative, glossaire multilingue jeux/VTubers, sous-titres IA en temps réel et pré-traduction par lots des danmaku, et miroir d’interface RTL.
- **3.9.x–3.10.21** — Synchronisation PiliNara, recherche instantanée simplifié/traditionnel, suivi de la langue système, audio seul découplé, éditeur de disposition plein écran, commentaires en fil, historique local hors connexion, mongol traditionnel hors ligne (`mn-Mong`) avec police réduite et déplacement de fenêtre sans bordure.
- **3.10.22–3.10.35** — Synchronisation PiliNara 2.2.1 et PiliPlus (`PiliBabelData` portable, double-tap à deux doigts pour les danmaku, SponsorBlock `bsb.prts.cc`, filtre de liste, bouton `skip`), reprise sans blocage sur sous-titres lents, identifiant BV unique, copie du texte traduit et refonte de `GlossaryMatcher` (désambiguïsation contextuelle, noms propres courts, nettoyage Ruby/Wiki, recherche inversée, contexte de titre pour les danmaku).
- **3.11.0** — Affine la correspondance du glossaire (normalisation traditionnel→simplifié à la source, +64 garde-fous de mots courants, contexte partagé par vidéo pour sous-titres/danmaku, titre vidéo transmis aux sous-titres) et finalise l’extension officielle en 3 paliers (+8 818 champs, +5 685 entrées complètes en 5 langues à 31 014 / 34 663 sur 20 jeux ; 34 684 termes embarqués dont `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100 %, `bd` 100 %, `zzz` et `imas`/`holo`/`niji`).
- **3.11.1** — Accélère `GlossaryMatcher` avec un index de masque de bits par préfixe sur 2 unités de code, une analyse en passe unique contexte/termes, une table O(1) BMP traditionnel→simplifié et des chemins critiques sans allocation (indexation 7,6× plus rapide à ~260 ms, recherche exacte 35×, balayage flux/EN/sous-titres/danmaku 102×–660×, commentaires de 500 caractères 763× plus rapides à 5,8 ms ; parité totale et cache conservé).
- **3.11.2** — Corrige les lenteurs et échecs de la traduction intégrée : sélecteur de modèle (`Auto / 2B / 9B / 35B`) avec disjoncteur automatique (`Index-Translate-2B` par défaut, sonde `35B/9B` en arrière-plan, repli sur 504), file de préchargement basse priorité fenêtrée, vraie annulation `CancelToken` (`25s/75s`), reprises progressives (`2s→300s`), pool Keep-Alive et repli sous-titres sur 4 fils (20 éléments à chaud `1.07s` / `0.49s` moy., 20 lignes `3.50s`, cache conservé).
- **3.11.3** — Corrige le minuteur de veille affichant trois `0 min` (validation des espaces réservés, auto-réparation du cache, modèles fixes) et les boutons du bas coupés (`Wrap`) ; améliore le bouton **Piste audio** en bas à droite du lecteur (icône + libellé, surbrillance, coches, reprise de position) et ajoute un choix binaire dans *Paramètres → Traduction IA* (*Suivre la langue* / *Audio d'origine*, cache conservé).
- **3.11.4** — Synchro PiliNara/PiliPlus : refonte des perfs de fusion des danmakus (index inversé, IPC colonnaire, Worker partagé, décodage hors ligne), nettoyage du cycle de vie PiP et des compteurs de réf., contexte multi-P et saut d'horodatage IA, rafraîchissement auto des jetons et Geetest4, SponsorBlock AIGC/nœuds/saut en ms, sélecteur recherchable, limitation des tendances, garde TCP/like continu/copie en direct, correctifs CDN/volume et bureau (cache conservé).
- **3.11.5** — Correctif d'urgence de l'écran blanc au démarrage dû au nombre de champs Hive incohérent dans `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), avec auto-réparation sans perte de `account.hive` et filtrage strict des préversions (cache conservé).
- **3.12.0** — Refonte majeure Material You (M3 Expressive) à bulles et animations globales (palette Material You et fonctions conservées) : barre inférieure flottante par défaut avec repli/déploiement parabolique façon « mur invisible », morphing continu 1:1 monocouche et indicateur actif verrouillé par indice normalisé ; page *Paramètres → Style et animations* (PiliBabel / PiliPlus classique, Complet/Réduit/Désactivé, aperçu) et alerte bulle d'ajustement auto au premier lancement ; extension des libellés traduits liée à `Pref.videoTitleFull`, correctifs de troncature, adaptation multiplateforme mobile/tablette/bureau (barre latérale flottante), réparation `LoginAccountAdapter` et barre de recherche d'accueil (cache conservé).
- **3.12.1** — Correction de fond du vérificateur de mises à jour : ajout de `?per_page=10` (~26 Ko gzip) et délai Dio `10s`, suppression de la fermeture accidentelle de la fenêtre par la relance à 10 s (avec déduplication), arrêt immédiat sur `HTTP 403/429` et secours par redirection `/releases/latest`, délai ramené à `15 min` et tri SemVer des préversions (cache conservé).
- **3.12.2** — Refonte complète du planificateur de traduction UI, du débit, du cache, de la fusion du texte enrichi et du pipeline danmaku (P0–P3) : throttle périodique de `250ms`, pool continu de workers avec files LIFO bornées à 4 niveaux (titres/UI > pseudos > préchargement max 3), `Index-Translate-2B` rapide pour l’UI en direct en `auto` (timeout `10s`, sonde complète `4s`, secours immédiat `2B`), micro-lots JSON (6/8) avec repli, prétraduction des titres dans `RcmdController` et `HotController`, migration des 201 appels dynamiques `uiTx` vers `uiTxP`, sauvegarde `4s` avec drapeau dirty et en arrière-plan, `RichTextTranslationMerger` pour commentaires/dynamiques, pools HTTP isolés `interactive` (12) et `background` (6), `AsyncSemaphore`, recherche `txCachedOnly` pour danmaku, anticipation `3s` et prétraduction incrémentale (cache conservé).
- **3.12.3** — Finalisation et extension aux vues secondaires : migration des 3 derniers appels `uiTx` multilignes à interpolation dynamique vers `uiTxP` (0 restant dans `lib/`), correction de `_effectivePrecacheBatchSize` dans `_pumpWorkers()`, ajout du préchargement de titres dans la recherche, les vidéos d'auteur, les vidéos similaires et les fils dynamiques, extension de `RichTextTranslationMerger` aux partages et articles opus (code et LaTeX intacts) et mise à jour des 45 README (`promptRevision = 11` conservé).
- **3.12.4** — Finitions UI, transitions fluides et prise en charge Android Live Updates double couche sans liste blanche : suppression de l'ancienne `NavigationBar` en bas de Thème et couleur ; bascule `PiliBabel ⇄ PiliPlus` fluide (`alwaysAnimate`, thème différé, morphing des cartes) ; icône Mise en page & animations remplacée par `Icons.dashboard_customize_outlined` ; animation rapide en bulle lors du tirage pour actualiser l'accueil (latence nulle) ; refonte complète de l'invite de baisse de qualité en bulle flottante Material You (flou optionnel, ressort, barre 10s) ; renforcement `MediaSession` (titres traduits, pochette JPG, vitesse) et `Notification.ProgressStyle` Android 16+ pour téléchargements et sous-titres avec repli automatique et interrupteur (`promptRevision = 11` conservé).
- **3.12.5** — Résumé vidéo IA unifié (Option A) : regroupe le résumé officiel gratuit de Bilibili et le chat IA OpenAI compatible sous un seul bouton `AI` actif par défaut avec sélecteur `BubbleSegmentedControl` (`Résumé officiel` / `Chat IA`), bascule automatiquement vers le résumé gratuit si aucune API personnalisée n'est configurée, traduit `summary`/`title`/`content` via `uiTx`, ajoute le saut par horodatage, la copie/actualisation, les cartes d'aide et unifie les paramètres (`promptRevision = 11` conservé).
- **3.13.0** — Refonte complète de l'icône de marque (`C5-5D`) : remplace les anciennes icônes tour et `P` vert par une nouvelle tour de Babel spirale à 5 croissants blancs effilés sur le dégradé `#000000 → #3A6DA2` sur toutes les plateformes — lanceurs, vecteur adaptatif Android et icône monochrome de notification/Live Updates, écrans de démarrage Android/iOS, `.ico` Windows, icônes macOS/Linux, avatar « Tous » dans Dynamiques, page À propos, badge d'enregistrement et les 45 README (`promptRevision = 11` conservé).
- **3.13.1** — Remplace l'espace d'une carte complète « Vu ici la dernière fois » du flux d'accueil par un fin séparateur bulle horizontal (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) avec traduction réactive `uiTx` et préchargement, et actualise les 9 captures de démonstration EN/ZH/JA (`promptRevision = 11` préservé).
- **3.13.2** — Ajoute la rotation automatique des couleurs selon le spectre (activée par défaut, au démarrage et à la reprise, cycle de 1 à 100 pas, mode Sans répétition et réinitialisation par re-tap) et unifie l'interface bulle PiliBabel sur tablettes Android, Windows et Linux (bulles circulaires en haut à gauche, barre flottante centrée à largeur dynamique, grille 6 colonnes et pliage/dépliage parabolique à la molette; `promptRevision = 11` préservé).
- **3.13.3** — Corrige l'alignement des boutons circulaires en haut à gauche et centre la cloche de notifications sur tablettes Android, Windows et Linux ; accélère le chargement initial du fil (réutilisation du préchargement, chargement parallèle sur grand écran, init WebView2 différée) ; fluidifie les transitions multi-animations et le basculement Couleur dynamique/Rotation (`AppTransitionScheduler`, `RepaintBoundary`) ; et accélère la traduction des sous-titres et danmaku (voie rapide `2B`, micro-blocs de 8 répliques, récupération JSON partielle et pool interactif prioritaire ; `promptRevision = 11` préservé).
- **3.13.4** — Corrige la collision de traduction des onglets de profil (traductions courtes épinglées en 10 langues et mise à jour réactive de `MemberPage` / `UserInfoCard`) ; intègre plus de 17 fichiers de chaînes non traduites dans la traduction IA ; ajoute l'adaptation complète du mode paysage sur téléphone Android (activé par défaut avec migration unique, barre compacte `52px`, en-tête Moi côte à côte) ; et synchronise le pliage/dépliage parabolique entre la barre supérieure et la bulle inférieure sur toutes les plateformes (`promptRevision = 11` préservé).
- **3.13.5** — Ajoute l'ouïghour latin à la demande (`ug-Latn`, ULY 2008, LTR sans miroir avec majuscules conformes) et convertit le mongol traditionnel (`mn-Mong`, lexique + police `Noto Sans Mongolian`, ~689 Ko gagnés) en packs téléchargeables à la demande avec progression fluide, miroirs multi-CDN, vérification SHA-256 et gestion de suppression ; déploie également les lots 1–2 du verre dépoli (`GlassSurface`, 3 intensités, OLED, `BackdropGroup`) sur l'accueil, les 5 onglets, la navigation, les dynamiques, Moi, la recherche et le profil (`promptRevision = 11` préservé).
- **3.13.6** — Finalise les lots 3–5 du verre dépoli : fenêtres/feuilles/menus/Toasts/contrôles segmentés (`GlassAppBar`), pages secondaires et réglages (`extendBodyBehindAppBar` + marges), et immersion média (HUD `AppBarAni` sans flou lorsqu'il est masqué, `QualityDowngradeBubble` unifié, `AudioPage` avec fond flouté et indicateur capsule `GalleryViewer` ; `promptRevision = 11` préservé).
- **3.13.7** — Refond la barre supérieure de l'accueil en une chorégraphie à 3 étapes (réduction en cercle → fusion centrée → réduction groupée, inverse exact à l'ouverture), rend le verre dépoli nettement translucide (opacité abaissée, flou accru, bords lumineux) et ajoute l'anglais shavien à la demande (`en-Shaw`, moteur Dart pur + police `Noto Sans Shavian` dynamique dans `en_shaw_pack.zip`, SHA-256, suppression si inactif ; `promptRevision = 11` préservé).
- **3.13.8** — Corrige un bug critique où la barre de recherche disparaissait sur `SearchPage` (migration vers `GlassAppBar` à hauteur bornée et style explicite du texte), et refond totalement l'animation de repli/dépliement de la barre supérieure d'accueil pour un mouvement fluide continu (540/580 ms, rétrécissement symétrique sans inversion, arbre de widgets invariant + `RepaintBoundary` + `Visibility` persistant, glissement immédiat sur grand écran ; `promptRevision = 11` préservé).
- **3.13.9** — Unifie le repli/dépliement de la barre supérieure en un seul mouvement continu et simultané (`540/580 ms` avec `easeInOutSine` fluide : la barre de recherche rétrécit tandis que les notifications et l'avatar restent collés à sa droite et glissent ensemble vers le haut-gauche, inverse exact à l'ouverture), et corrige le curseur invisible à vide sur `SearchPage` causé par le clonage Hero du `TextField` (`flightShuttleBuilder` statique + focus différé après transition ; `promptRevision = 11` préservé).
- **3.13.10** — Supprime la bordure blanche en verre autour de l'avatar connecté pour qu'il ait exactement la même surface que le bouton de notification voisin (`42×42` / `38×38` / `36×36`), et accélère la barre supérieure d'accueil (`280/300 ms`, réduit `150/165 ms`) afin que repli et dépliement se terminent avant la bulle inférieure (`360/390 ms` ; `promptRevision = 11` préservé).
- **3.13.11** — Ajoute la courbe de gravité parabolique asymétrique à la barre supérieure sur toutes les plateformes et orientations (`280/300 ms`), passe le verre dépoli en version 3 ultra-transparente (opacité `0.10–0.22`, bords lumineux) et confirme le diamètre identique entre l'avatar connecté et la notification (`42/38/36` ; `promptRevision = 11` préservé).
- **3.13.12** — Audit global du verre dépoli : restaure la transparence de toutes les superpositions initialement transparentes (barres `AppBarAni` du lecteur vidéo, indicateur `GalleryViewer`, contrôles/fond `AudioPage`, bandeaux `DynamicsPage`/`MinePage`, flou de fond des boîtes de dialogue) et ne garde le verre cristal que sur les surfaces opaques. Restaure aussi le mode paysage natif des téléphones Android (plein écran automatique en vidéo/direct au lieu de la vue tablette ; `promptRevision = 11` préservé).
- **3.13.13** — Corrige le blocage de rotation paysage des pages de navigation sur téléphone Android (Accueil, Dynamiques, Moi) via 5 correctifs de verrouillage tout en conservant le plein écran auto en vidéo/direct. Restaure le verre cristal sur les en-têtes opaques de `DynamicsPage`/`MinePage` (les couches transparentes restent transparentes) et remet `.github/release-notes.md` en anglais (`promptRevision = 11` préservé).
- **3.13.14** — Centre fluidement la barre d'onglets d'accueil en mode paysage/large (Android, tablette, Windows, Linux) lorsque les 3 boutons circulaires supérieurs gauches se replient (`layoutWideTopBar`). Corrige aussi deux bugs majeurs d'AudioPage : gel de la barre/boutons lecture-pause lors du basculement de ligne et disparition permanente de la durée totale (`promptRevision = 11` préservé).
- **3.13.15** — Déplace le badge `Image longue` des miniatures `ImageGridView` du bas droit vers le haut droit avec limitation de largeur et ellipse sur une ligne, évitant tout chevauchement avec `CoverTranslateButton` (`promptRevision = 11` préservé).
- **3.13.16** — Intègre les 24 correctifs de stabilité catégorie A de PiliNara et PiliPlus : Range borné Akamai (403), ports explicites UPOS, cache WBI, mise à jour `csrf`, nettoyage `onCloseAll`/`exitDesktopPip`, `xdg-open` détaché et correctif Wayland Linux, gardes null/URL tardive du lecteur, reprise de téléchargement HTTP 200, pagination infinie, réessai accueil et `replyCast` `memberV2` (`promptRevision = 11` préservé).
- **3.13.17** — Intègre les lots B1, B2, C1 et C2 de PiliPlus (24 éléments) : reprise `playOwner`, `isPipMode` requis, permissions d'émotes live, barre de progression d'image, dates de recherche libres, URL PGC propres, protection `app_logo.png`, panneau fans live, repli `PingFang SC` iOS, tonnerre pièce, accessibilité, seuil gestuel `14px`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension` requis, `CommonReloadMixin` (19 fichiers), `dlna_dart 0.1.4`, AppStream Linux, refactor `PlayerBar` (migration `skip`) et `ThemeExt.bold` sur 42 fichiers (`promptRevision = 11` préservé).
- **3.13.18** — Correction profonde du mode audio (double audio, lecture/pause inactive, bascule forcée vers la ligne de secours) : suspension de `PlPlayerController` dans `/audio`, isolation `video`/`audio` dans `MediaProxy`, arrêt de l'injection `Referer` pour `BiliDroid`/`noReferer`, `stream-lavf-o` via `setProperty`, filtrage des erreurs d'options mpv et `play()`/`pause()` explicites (`promptRevision = 11` préservé).
- **3.13.19** — Corrige l'Issue #19 (page de recherche Windows) : borne la hauteur d'`appBar` dans `SimpleScaffold`, ajoute `24px` en haut sur fenêtre sans bordure pour éviter le chevauchement avec `DragToMoveArea`, rend toute la pilule de recherche cliquable et ajoute `Ctrl+K` (`Cmd+K` sous macOS) (`promptRevision = 11` préservé).
- **3.13.20** — Corrige le contraste des bulles sur écran noir vidéo et du chargement d'envoi de danmaku (verre dépoli sombre, texte blanc, indicateur lumineux), ajoute le réglage « Traduction unifiée des termes spécifiques » (activé par défaut) et raccourcit les régions IP (`Hong Kong`, `Macau`, `Taiwan`, `USA`, etc.) (`promptRevision = 11` préservé).
- **3.13.21** — Refonte complète de la ponctuation pour les 159 langues : corrige l’apostrophe et la virgule en ouïghour latin (`ug-Latn`, apostrophe ASCII `'` et ponctuation demi-chasse, `uey_to_uly_pack.json.gz` reconstruit), ajoute `punctuation_normalizer.dart` (159 langues), répare le cache en place (`promptRevision = 11` préservé) et remplace la ponctuation CJC figée dans l’UI.
- **3.13.22** — Corrige la boîte de dialogue de mise à jour : supprime le lien commit supplémentaire sous la description, corrige le bouton `Github` inactif lors du repli 302 (`assets` vide) en ouvrant toujours la page Release, et récupère les notes sans quota REST (`promptRevision = 11` préservé).
- **3.13.23** — Corrige le recouvrement partiel de l'en-tête de la page membre après traduction : quand les textes traduits arrivent de façon asynchrone et que l'en-tête grandit, la barre supérieure épinglée ne remesurait pas sa hauteur déployée, si bien que les dernières lignes (liste de recharge et flotte) étaient coupées derrière la barre d'onglets ; la hauteur est maintenant remesurée à chaque reconstruction du delegate et la révision de traduction est observée (`promptRevision = 11` préservé).
- **3.13.24** — Mise à niveau du moteur de translittération shavien (`en-Shaw`) intégré vers shavian-transliteratar v1.0.0 : corrige l'orthographe américaine (ligatures rhotiques comme `car` → 𐑒𐑸, voyelle LOT 𐑪, signe `and` 𐑯) et prend en charge les deux normes ReadLex (par défaut) et General American ; un sélecteur ReadLex / General American se déploie en douceur sous le choix de langue de l'application uniquement quand l'anglais (Shavian) est sélectionné (`promptRevision = 11` préservé).
- **3.13.25** — Corrige un bug rare où le fond du cadre principal restait figé sur une couleur accentuée pleine (par exemple vert foncé) jusqu'au changement de couleur suivant en mode clair. Le fond est désormais dessiné par une couche de couleur opaque simple placée dans une RepaintBoundary dédiée dont la clé change à chaque couleur ou cycle de rotation, créant ainsi une nouvelle couche à chaque changement ; un Material transparent conserve les effets d'encre.
- **3.13.26** — Corrige les hallucinations de code et boucles infinies dans la traduction des sous-titres : détection unifiée de dégénérescence, arrêt anticipé du flux avec relance `9B`, rejet des créneaux invalides en micro-lot JSON et `verifierVersion = 3` pour revérifier les caches VTT (`promptRevision = 11` préservé).
- **3.13.27** — Ajoute la compatibilité HDR et Live Photo sur toutes les images et couvertures (micro-badges en haut à gauche, bascule gris→orange, rendu matériel HDR Android 14+, préservation à l'envoi et réglages d'apparence) ainsi que des bulles non lues en verre dépoli Material You avec éclatement par glisser-déposer et cascade de haut en bas (`promptRevision = 11` préservé).
- **3.13.28** — Perfectionne la bulle non lue en verre dépoli Material You : forme parfaitement ronde (point, 1–2 chiffres, `99+`) au rendu plus épuré, repositionnement en haut à droite sans masquer la cloche ni rognage par les bulles circulaires, suivi 1:1 sans latence avec ressort physique et éclatement vif façon QQ (flash, fine ondulation, nuages nacrés et gouttelettes ; `promptRevision = 11` préservé).
- **3.13.29** — Ajoute la migration du cache officiel Bilibili sur Android, Windows et Linux (demande automatique Shizuku au démarrage, secours SAF/dossier public, détection bureau sans permission, suppression de l'en-tête 9 octets Electron, aperçu sélectionnable, reliaison en ligne et archivage hors ligne avec danmaku XML→PB) et place les badges ronds non lus à l'intérieur des boutons circulaires, en haut à droite de l'icône (`promptRevision = 11` préservé).
- **3.13.30** — Transforme l'import du cache officiel en détection/comparaison automatique (par onglet vidéo/audio, messages dédiés, liste cochée par défaut avec Tout sélectionner en haut à gauche, Annuler en bas à gauche, Confirmer en bas à droite, sélecteur manuel uniquement en cas d'échec) et applique des animations fluides d'ouverture/fermeture avec verre dépoli aux boîtes de dialogue de toute l'application (`promptRevision = 11` préservé).
- **3.13.31** — Corrige la détection de Shizuku sur Android (`ShizukuProvider` dans `AndroidManifest.xml`, remontée d'erreurs `ShizukuFileService`, `onResume`, double chemin de scan). Supprime la détection automatique à l'entrée du cache et le dialogue « Ne plus afficher ». Corrige le rafraîchissement lors de la suppression d'une vidéo en cache dans un dossier et ajoute une animation fluide de disparition pour les vidéos/audios en cache. Refonte des menus 3 points en verre dépoli lisible sans masquer le bouton, avec mise à jour réactive de la traduction IA (`promptRevision = 11` préservé).

## Journal des fonctionnalités héritées (de PiliNara / PiliPlus)

Tout ce qui suit provient de PiliNara (et, transitivement, de PiliPlus) ; PiliBabel ajoute la couche de traduction par IA par-dessus.

**Interface et adaptation aux plateformes**
- [x] Application renommée par plateforme pour que plusieurs clients coexistent (PiliBabel s'installe à côté de PiliNara)
- [x] Rendu Flutter corrigé sous la mini-fenêtre de Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)) ; animation de retour prédictif sous Android
- [x] Ordre et nombre des cartes « Moi » personnalisables ; aperçu des cartes d'historique et section « regarder plus tard »
- [x] Bascule automatique de la barre latérale avec largeur de déclenchement réglable ; copie d'image par appui long / clic droit ; grande refonte de style MD3E

**Système de polices** — un pool d'import unifié avec déduplication par hachage de contenu, les polices de danmaku fusionnées dans le même pool, `loadFontFromList` avec prise en charge des ttc, et des noms de famille de police en ASCII pur.

**Lecture, mini-fenêtre et qualité** — mini-fenêtre intégrée (glisser, redimensionner, saut SponsorBlock, PIP système automatique, barre d'auto-récupération pour le direct), lecture audio concurrente, volume intégré jusqu'à 200 %, domaine CDN vidéo personnalisé et sélection de nœud régional avec test de latence, qualité par défaut distincte en demi-écran et plein écran, verrouillage de la vitesse par balayage vers le haut, contrôle clavier sur tablette, horodatage des SuperChat en direct, battement de cœur pour l'intimité des fans en direct.

**Sous-titres, IA et hors ligne** — sous-titres bilingues avec style indépendant du sous-titre secondaire, analyse de sous-titres par IA (point d'accès compatible OpenAI personnalisé, saut à l'horodatage, gabarits, conversations persistées, repli doux sans sous-titre), export WEBVTT/SRT, double vue du cache hors ligne avec gestion des dossiers et persistance des métadonnées, export des téléchargements vers le dossier Download public (Android).

**Danmaku et blocage** — mise à l'échelle améliorée des danmaku fusionnés (à la [Pakku.js](https://github.com/xmcp/pakku.js)), blocage par expressions régulières visuelles sous forme de liste avec import/export, saut dans le segment SponsorBlock, barre de progression à haute énergie par noyau gaussien.

**Filtrage des recommandations / dynamiques / commentaires** — mots-clés de titre / UP / chaîne, durée, nombre de vues, taux de likes, exemption des UP suivis, filtrage des vidéos non autorisées / réservées aux abonnés, liste blanche partagée, dynamiques commerciales / non autorisées, exemption des commentaires de l'UP et des commentaires épinglés, mode de fil fusionné App + Web.

**Dynamiques, recherche et informations utilisateur** — notes personnalisées pour les UP, note remplaçant le pseudo sur 13 emplacements, tri indépendant des réponses imbriquées, filtre de recherche par mot-clé local, saut des liens courts b23.tv, badge « réservé aux abonnés », réglage pour masquer la raison de recommandation, affichage de l'XP des pièces.

**Améliorations du direct** — panneau de port du fan-medal, diffusion DLNA privilégiant HLS, affichage de l'heure des SuperChat, barre de contrôle inférieure de la mini-fenêtre pour l'auto-récupération.

**Intégration système et bureau** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), gestion du focus audio réécrite.

<details>
<summary>Liste complète des fonctionnalités d'origine (verbatim, de PiliNara — cliquez pour déplier)</summary>

**feat**
编辑动态 · DLNA 投屏 · 离线缓存/播放 · 点击弹幕悬停(点赞/复制/举报) · 播放音频 · 跳过番剧片头/片尾 · 安卓 `loudnorm` · Win/Mac 极验/短信登录 · 视频截取动图 · AI 原声翻译 · SuperChat · 播放课堂视频 · 发起投票 · 发布动态/评论支持富文本/表情/@用户 · 修改消息/聊天设置 · 展示折叠消息 · 查看用户图文 · 动态话题 · 直播分区 · 分享至消息 · 创建/修改/删除关注分组 · 移除粉丝 · 直播弹幕发送表情 · 收藏夹排序 · 稍后再看分类 · WebDAV 备份/恢复 · 保存评论/动态 · 高级弹幕 · 取消/置顶评论 · 记笔记 · 多账号支持 · 屏蔽带货动态/评论 · 互动视频 · 发评/动态反诈 · 高能进度条 · 滑动跳转预览缩略图 · Live Photo · 复制/移动/排序收藏夹 · 超分辨率 · 会员彩色弹幕 · 播放全部/继续/倒序 · Cookie 登录 · 显示视频分段信息 · 调节字幕/全屏弹幕大小 · 收藏夹多选删除 · 搜索用户动态 · 直播弹幕 · 修改资料 · 创建/编辑/删除收藏夹 · 评论楼中楼对话/定位/排序 · 评论点踩 · 私信发图 · 投币动画 · 取消/追番 · 取消/订阅合集 · SponsorBlock · 显示完整合集 · 三连/番剧三连动画 · 带图评论 · 视频 TAG · 筛选搜索 · 转发动态 · 合集图片 · 私信删除/置顶/撤回 · 举报 · 发布/删除/置顶动态

**opt**
专栏界面 · 私信界面 · 收藏面板 · PIP · 视频封面 · 回复界面 · 系统通知 · 评论显示 · 亮度调节 · 视频播放 · 视频 staff · 防止 bottomsheet 遮挡全屏视频

**fix**
番剧分集点赞/投币/收藏 · bugs

**功能**
推荐视频列表(app 端) · 最热视频 · 热门直播 · 番剧列表 · 黑名单屏蔽 · 无痕模式 · 游客模式；用户(粉丝/关注/拉黑、主页、关注取关、离线缓存、稍后再看、观看记录、我的收藏、站内私信)；动态(全部/投稿/番剧、评论与回复)；播放(双击快进快退、播放暂停、亮度音量、上滑全屏、手势快进、全屏方向、倍速、硬件加速、画质/音质/解码、弹幕、字幕、记忆播放、比例)；搜索(热搜、历史、默认词、投稿/番剧/直播/用户、排序与时长筛选)；视频详情(分 P 切换、点赞投币收藏、相关视频、评论身份、排序与二楼、回复、点赞、笔记图)；设置(画质/音质/解码预设、图片质量、主题、震动、高帧率、自动全屏、横屏适配)

</details>

<br/>

## Avertissement

PiliBabel est un projet personnel, motivé par l'intérêt, fourni **à des fins d'apprentissage et de test uniquement** ; merci de le supprimer dans les **24 heures** suivant le téléchargement.

- PiliBabel est un client **tiers non officiel** et n'est **ni affilié à, ni approuvé par, ni sponsorisé par bilibili**.
- Toutes les API proviennent de points d'accès publics officiels ; **aucun contenu piraté, sur-privilégié ou contournant un paywall** n'est fourni.
- **La traduction par IA s'exécute sur un point d'accès de modèle tiers.** Par défaut, il s'agit du service public gratuit Index-Translate de bilibili lui-même ; si vous passez à votre propre API, il s'agit du point d'accès que vous avez configuré. La qualité et la conformité des traductions relèvent de l'utilisateur et du fournisseur de modèle choisi ; ce projet **n'héberge aucun modèle et aucune clé d'API**.
- Respectez le droit d'auteur et les conditions d'utilisation de bilibili. Utilisez-le de manière responsable.

Avec le respect dû aux auteurs d'origine et amont pour leur engagement open source :
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — le projet parent direct de PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — la famille de modèles de traduction open source appelée par le moteur intégré

Si un contenu porte atteinte à vos droits, contactez-nous pour son retrait.

<br/>

## Licence

PiliBabel est distribué sous **GNU General Public License v3.0 (GPL-3.0)** — la même licence que PiliNara, PiliPlus et PiliPala. Parce qu'il s'agit d'une œuvre dérivée, **PiliBabel doit également être distribué sous GPL-3.0** : vous êtes libre de l'utiliser, de l'étudier, de le partager et de le modifier, à condition de conserver la même licence, les mentions de copyright et ce texte de licence. Voir [`LICENSE`](./LICENSE).

Les composants tiers (paquets Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), etc.) restent sous leurs propres licences.

La police **霞鹜文楷** incluse est soumise séparément à la **SIL Open Font License 1.1** ; son texte de licence est distribué avec l'application dans `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Remerciements

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — la famille de modèles de traduction open source de bilibili, et le point d'accès public gratuit derrière le moteur intégré
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — la police chinoise open source incluse dans l'application, sous licence SIL Open Font License 1.1
- et bien d'autres
- Inspiré par la « traduction d'interface par IA » officielle de bilibili.
<br/>

---

> **Note sur la langue de la documentation.** Ce README et ses traductions sont rédigés et maintenus avec l’aide d’outils de traduction par IA ; en cas de formulation incohérente, la version anglaise fait référence.
