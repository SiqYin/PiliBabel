> **Déclaration :** distribuer les paquets d'installation de PiliBabel sans autorisation constitue une violation de droits. Veuillez télécharger uniquement depuis la source officielle [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Texte intégral : [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <h1>PiliBabel</h1>
    <p><b>Un client Bilibili tiers avec traduction par IA.</b></p>
    <p>Babel — abattre la barrière de la langue, pour que chacun profite de bilibili dans la sienne.</p>
    <p>Réunit les 151 langues officiellement prises en charge par bilibili et 6 de plus qu'il ne couvre pas — chinois traditionnel, wu simplifié et traditionnel, hokkien de Taïwan, et zhuang, Tâi-gí — en une seule liste.</p>
    <p>La traduction fonctionne dès l'installation, sur le modèle gratuit de bilibili — aucune clé d'API requise.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <b>Français</b> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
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
- **Deux moteurs, un seul réglage.** *Intégré* (par défaut) utilise le point d'accès gratuit du modèle officiel **Index-Translate-35B-A3B** de bilibili — rien à configurer. *API personnelle* conserve le comportement précédent : pointez-le vers n'importe quel point d'accès `/chat/completions` compatible OpenAI, avec votre propre URL de base / clé / modèle. Le résumé vidéo par IA et la traduction par IA gardent des points d'accès et des réglages **totalement indépendants**, réunis dans une seule page **« Fonctions IA »**.
- **Une seule liste de langues, pour les deux moteurs.** La liste des langues cibles n'est pas scindée selon le moteur : c'est la même quel que soit celui que vous choisissez. Elle réunit les **151 langues** du modèle officiel de bilibili et **6 de plus qu'il ne couvre pas** — chinois traditionnel, wu simplifié et traditionnel, hokkien de Taïwan, et zhuang, Tâi-gí. Les variantes régionales et d'écriture restent des **entrées séparées** au lieu d'être fusionnées : l'arabe marocain / égyptien / najdi / levantin sont chacun une option à part, tout comme le serbe, l'ouzbek et l'ourdou en cyrillique ou en latin.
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
| Modèle | bilibili **Index-Translate-35B-A3B** | n'importe quel modèle compatible OpenAI |
| Point d'accès | `index-translate.bilibili.com/v1` | votre URL de base |
| Clé d'API | **inutile** | la vôtre |
| Coût | gratuit | selon votre fournisseur |
| Requêtes | une chaîne par requête | par lots (≤ 16 par requête) |
| Langues supplémentaires | — | toute langue que votre modèle connaît |

**Pourquoi une requête par chaîne pour le moteur intégré.** Index-Translate est un modèle **spécialisé** en traduction, et la convention d'appel documentée par ses auteurs est un gabarit à un seul élément (« traduis le texte suivant en X, ne renvoie que la traduction »). PiliBabel envoie donc une chaîne par requête sur ce moteur, plutôt que le prompt par lots « liste numérotée / tableau JSON » utilisé pour une API personnelle. Le point d'accès est gratuit : il n'y a rien à gagner à parier sur une sortie par lots — c'est un compromis délibéré : quelques requêtes de plus contre beaucoup moins de façons d'échouer.

**Mise à niveau depuis la 0.3.x.** Vos réglages d'API personnelle — URL de base, clé et modèle — sont **laissés exactement tels que vous les avez configurés**. Le choix du moteur passe simplement au modèle intégré : au premier lancement après la mise à niveau, vous serez donc sur le modèle gratuit de bilibili ; ouvrez *Réglages → IA → Fonctions IA → moteur de traduction* et repassez à *API personnelle* pour revenir instantanément à votre configuration.

## Comment fonctionne la traduction d'interface (technique)

Le dépôt n'a **aucune couche de ressources i18n / ARB** — les chaînes d'interface sont en chinois en dur. Plutôt que de réécrire chaque widget, PiliBabel ajoute une fine couche de traduction par-dessus :

1. **Un habillage de recherche global.** `lib/services/ui_translate/` expose une fonction de premier niveau `uiTx(String src)`. Un `Text('中文')` devient `Text(uiTx('中文'))`. Un **codemod scripté** l'a appliqué à tout le projet (`tool/ui_translate_*.py`) — environ **223 fichiers / 1 650 chaînes** — en retirant automatiquement le mot-clé `const` devenu invalide là où c'était nécessaire (y compris les génériques comme `const X<T>(...)` et les noms pointés comme `const Positioned.fill(...)`), et en convertissant les déclarations `static const` de listes / maps en `static final`.
2. **Un cœur `GetxService`** (`ui_translate_service.dart`) :
   - un cache persistant **source → traduction** (adossé à GetStorage), donc chaque chaîne est traduite une fois et réutilisée pour toujours ;
   - `tx()` lit d'abord un `RxInt revision`, puis décide : si désactivé → retourne l'original ; si la cible est le **chinois simplifié (`zh-CN`)** → retourne l'original sans requête API (le contenu de bilibili est très majoritairement en chinois simplifié). Toute autre cible — y compris le chinois traditionnel, le cantonais, le wu et le minnan — passe par le moteur configuré ; appartenir à la famille chinoise ne suffit pas à sauter la traduction. Ensuite : servir depuis le cache ou **mettre en file** ;
   - les chaînes en file sont traitées par un **pool de workers** avec **application incrémentale par bloc** (chaque bloc renvoyé incrémente `revision`, le texte se met donc à jour progressivement), et les résultats sont **persistés** (avec limitation de fréquence). La taille des lots et la concurrence suivent le moteur : **1 par requête** sur le modèle intégré, **≤ 16 avec ≤ 10 en vol** sur votre propre API.
3. **Résolution du moteur.** `TranslateProvider` (`builtin` / `custom`) détermine l'URL, la clé et le modèle utilisés par la couche de transport ; à cela près, les deux moteurs partagent un seul chemin de code et une seule liste de langues — changer de moteur est donc un simple réglage, **jamais un autre jeu de fonctionnalités**.
4. **Le transport** réutilise le même canal **en flux** que le résumé vidéo par IA — `AiChatService.streamChat` → `{base}/chat/completions` avec `stream: true` (compatible avec les passerelles qui ne gèrent que le flux) — étendu pour que la traduction puisse utiliser ses **propres** `apiUrl` / `apiKey` / `model` et un drapeau `enable_thinking`. Le changement est **rétrocompatible**, le résumé vidéo continue de fonctionner tel quel.
5. **Les phrases interpolées** passent par `uiTxP(template, args)` : une phrase entière avec des marqueurs `{0}`/`{1}` est traduite comme une clé stable (le prompt demande au modèle de conserver les marqueurs), puis les valeurs sont réinjectées — les chaînes du type `"共 {0} 条"` se traduisent donc sans abîmer les parties dynamiques.
6. **Table des langues** (`app_language.dart`) : chaque `AppLanguage` porte un autonyme d'affichage, une chaîne de prompt `toModel` qui encode les conventions d'écriture et de région, et un indicateur précisant si l'inventaire officiel de bilibili la couvre. Les règles d'écriture (simplifié / traditionnel) et les consignes de cohérence dialectale n'atteignent le modèle **que par le prompt**, et une passe déterministe de normalisation côté client corrige ensuite les caractères récalcitrants.
7. **Les commentaires** passent par `uiTxComment(text, id)`, en gardant `@ / [émojis] / #sujet# / lien` comme jetons intacts ; les segments de texte riche portant des liens sont traduits tout en préservant la reconnaissance des liens, et un ensemble d'identifiants par commentaire pilote la bascule Original ⇄ Traduction.
8. **Danmaku** (`danmaku/view.dart`) : lorsque son interrupteur est activé, un écouteur de position parcourt `[tête de lecture, tête de lecture + 15 s]` seconde par seconde et préchauffe `uiTx()` sur le contenu de chaque danmaku, si bien que les éléments sont prétraduits avant d'atteindre l'écran ; l'activation vide et redessine le canevas.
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

## Journal des modifications : 2.6.x → 3.10.10

- **2.6.x** — cache audio (modules séparés vidéo/audio, mémorisation du dernier choix, entrées sur la page vidéo, la page audio seule et le lecteur audio ; format d'origine conservé ; qualité au choix) et téléchargement sur l'appareil (entrée de menu distincte : d'abord vidéo/audio, puis la qualité ; sélecteur de fichiers système si aucun dossier n'est défini).

- **3.0.x** — auto-réparation du réseau à l'étranger : suivi de l'état par hôte avec bascule principal/secours, résolution DNS avec cache, préchauffage des connexions, refroidissement après contrôle (412), détection de région avec choix manuel, test de débit CDN partagé avec la couche API.

- **3.1.0** — mémoire tampon avant adaptée au débit de la piste vidéo, ainsi que des corrections du lecteur et de l'audio.

- **3.2.0** — socle réseau aligné sur l'application officielle : empreinte de requête (buvid/fp/session_id/env), bascule des hôtes gRPC, intercepteur de réessai, limite de requêtes simultanées par hôte, préchargement du premier flux au démarrage à froid, paramètres d'événement officiels du feed, ordre des candidats CDN avec repli à l'étranger ; préchargement de la deuxième page du flux, file d'attente bornée pour les vignettes, préchargement des URL de lecture ; audio et commentaires sur le même socle.

- **3.3.0–3.3.3** — rendu des dynamiques (P3) via gRPC, puis corrections : erreur de compilation sur la durée de la mémoire tampon de la page audio et plantage de conversion de type lors du préchargement des commentaires, qui faisait échouer chaque nouvelle tentative instantanément.

- **3.3.4** — cartes de dynamique pour les publications payantes, les mini-applications, les ensembles de sujets et les abonnements ; correction de l'absence totale de vignettes sur le premier écran d'accueil ; reprise des évolutions de PiliNara (barre d'état, reprise du téléchargement après fermeture du processus, mise à jour de media-kit, contournement de l'écran noir sous Wayland, choix de la qualité audio lors de la mise en cache) ; audit de la traduction AI pour tous les textes d'interface ajoutés depuis 3.0.5 ; ce journal.

- **3.3.x — la longue traîne.** Rendu des dynamiques (P3) via gRPC et cartes de dynamique pour les charges, les mini-applications, les ensembles de sujets et les abonnements ; correction de la première page d’accueil qui perdait ses vignettes ; une synchronisation avec PiliNara (barre d’état noire, reprise du téléchargement après arrêt du processus, mise à jour de media-kit, contournement de la vidéo noire sous Wayland) ; puis une passe de finition qui a refait le pipeline d’images en connexion directe (corrigeant à la fois « les vignettes demandent un tirer-pour-rafraîchir » et une panne de données généralisée), mis les requêtes de données en direct par défaut, fait passer l’audio et la vidéo par un proxy segmenté multi-connexions, plafonné l’attente de déplacement à 600 ms et rétabli le comportement de « afficher le titre complet » écran par écran.

- **3.4.0 — l’audit.** L’analyseur descend à **0 erreur / 0 avertissement**, les 44 README linguistiques reçoivent une note sur la traduction par IA, et la liste des tâches restantes ainsi que les différences de comportement connues face à l’application officielle sont consignées dans `docs/`.

- **3.5.0–3.10.10 — terminologie, traduction, sous-titres, finitions et correctifs du lecteur.** Le glossaire passe à **15 tables en cinq langues** (12 jeux plus hololive, NIJISANJI et THE iDOLM@STER, plus de 11 600 termes) et sait résoudre les noms courts, chaque fragment d’un nom composé et les termes au milieu d’une phrase, avec un interrupteur par table. S’y ajoutent : la piste officielle de doublage IA qui suit la langue de l’interface, les recherches tendance traduites et affichées sur deux lignes, la fenêtre de mise à jour lue en texte brut plutôt qu’en Markdown et traduite en priorité pour ne jamais s’ouvrir en chinois, la vérification automatique des mises à jour du glossaire, et la saccade qui apparaissait avec la traduction IA activée a disparu. Le plantage introduit en 3.6.3 (activer la traduction IA pouvait laisser les pages vides puis fermer l’application) est corrigé en 3.6.4. En 3.6.5, un terme intégré n’empêche plus la traduction du reste du paragraphe, l’écran du glossaire suit le thème de l’application, les tables sont activées par défaut et la version que l’application annonce correspond à son tag de publication. La 3.6.6 corrige les fragments de nom qui s’étendaient en nom complet, fait de nouveau suivre le thème à l’écran du glossaire (interrupteurs fonctionnels) et laisse les noms officiels primer sur les traductions obsolètes en cache ; la 3.6.7 corrige le compteur bloqué à 14/15 malgré toutes les tables activées et les chiffres affichés de trois tables (Reverse: 1999 n’embarquait aucune entrée). La 3.6.8 ajoute la traduction automatique des sous-titres : les sous-titres chinois sont traduits par blocs conscients du contexte, avec mémoire tampon en temps réel, gestion par piste, un dictionnaire vietnamien hors ligne et un routage proxy facultatif (contribution de [saukhoai](https://github.com/saukhoai) via [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)). La 3.6.9 ajuste la taille du bouton de sous-titres, ajoute la configuration automatique au premier lancement avec détection de la langue du système, traduit les informations de segment de la barre de lecture, fait suivre le changement de langue à la piste audio et corrige les messages d’action non traduits. La 3.7.0 ajoute un badge HiRes dans la barre de lecture, corrige les bugs de déplacement et de réouverture du lecteur audio, détecte automatiquement la perte de la piste audio et la restaure sans perte, et corrige le clignotement de la barre de progression pendant un déplacement. La 3.7.1 transforme le bouton de sous-titres de la vignette en une simple icône de la taille du bouton de traduction de la vignette, placée juste au-dessus, explique les deux boutons une fois au premier lancement, lance la pré-traduction des sous-titres dès l'ouverture d'une vidéo et ne traite plus « pas de sous-titres / non connecté » comme une erreur. La 3.7.2 corrige le défaut qui empêchait toute traduction de sous-titres d'aboutir : au lieu de rejeter chaque ligne identique à l'original, la vérification porte désormais sur le bloc entier (les langues de la famille chinoise sont exemptées), l'appel groupé retombe sur une traduction ligne par ligne en cas d'échec, les repères temporels invalides sont écartés, une tâche bloquée s'arrête en indiquant la cause réelle, et la réussite comme l'échec sont signalés ; « non connecté » est également traduit. La 3.7.3 passe au crible toute la chaîne des sous-titres : les animés partagent désormais une même clé d'identité entre la tâche de fond et le lecteur, si bien qu'une traduction terminée est réellement retrouvée et que « supprimer la traduction » supprime vraiment ; un double appui ne peut plus transformer un succès en échec ; les pistes téléchargées portent le code complet de la langue cible, donc passer du chinois simplifié au traditionnel, au cantonais ou au wu n'affiche plus la mauvaise écriture ; les repères temporels désordonnés sont triés avant nettoyage, une piste vide n'est plus considérée comme un téléchargement réussi, le japonais et le coréen ne sont plus jugés non traduits, l'état des plusieurs parties est agrégé au lieu d'être écrasé, et tous les messages de retour des sous-titres sont préchargés. 3.7.4 corrige le bouton de mise en cache des sous-titres qui pouvait tourner indéfiniment : les traitements par lot se terminent toujours (une partie sans sous-titres ne bloque plus tout l'ensemble), un même épisode ouvert depuis différentes entrées n'est plus traduit deux fois ni manqué, les notifications de fin et d'échec arrivent toujours, les noms de pistes en vietnamien n'affichent plus brièvement du chinois, le téléchargement des sous-titres essaie aussi l'adresse v2, et une traduction abîmée n'est jamais copiée dans les vidéos hors ligne. 3.7.5 rend la traduction des danmaku réellement efficace : les segments entiers sont prétraduits par lots pour que les commentaires arrivent déjà traduits à l'écran ; la file d'attente ne laisse plus les titres fraîchement actualisés mourir de faim derrière les textes préchauffés ; l'anneau de progression du bouton de couverture se transforme en coche dès qu'il se remplit et se lit mieux pendant le chargement ; les anciennes pistes nommées par une simple étiquette de langue sont récupérées au lieu d'être retraduites ; et l'archive des release-notes est de nouveau complète. 3.7.6 unifie les anneaux de progression des deux boutons de couverture : les deux utilisent désormais le même anneau de 17 pixels à progression déterministe, qui se remplit dans le sens horaire à partir de zéro au lieu de tourner sans fin ; le bug où les tâches par lot (collection / multi-parties) entraient en collision avec la clé d'état de la partie sélectionnée est corrigé : cette partie démarre enfin et le lot peut se terminer. 3.7.7 transforme les boutons de couverture en colonne de trois — danmaku, sous-titres et traduction de couverture : chaque bouton est petit au repos, grandit pendant le chargement et revient à un petit état avec une coche verte une fois terminé, et la colonne s'écarte en douceur dès que l'un grandit ; l'anneau de couverture affiche désormais la progression réelle du téléchargement ; la pré-traduction des danmaku obtient son propre bouton qui récupère tous les segments et les traduit par lots ; et les noms d'uploader utilisent toujours la forme longue du glossaire tandis que titres et commentaires gardent la forme courte — スターレイル gagne aussi sa forme courte autonome スタレ. 3.7.8 poursuit sur sa lancée : le popup de première session explique désormais les trois boutons de couverture (danmaku, sous-titres et traduction) ; ouvrir une vidéo lance automatiquement la pré-traduction des danmaku en même temps que celle des sous-titres ; la pré-traduction des danmaku passe au même pool de workers simultanés que les sous-titres, même réactivité ; et les requêtes de reconnaissance de couverture sont sérialisées dans l'ordre des clics avec relance automatique des erreurs de passerelle — cliquer plusieurs coups de suite ne casse plus les premiers et les 504 se réparent seuls. 3.7.9 ajoute la mise en miroir de droite à gauche : quand la langue d'interface s'écrit de droite à gauche (arabe, hébreu, ouïghour et autres variantes en écriture arabe/hébraïque), la navigation, les listes, l'alignement et les marges se reflètent automatiquement ; les images et les vidéos ne sont jamais retournées — la timeline du lecteur reste de gauche à droite. La colonne de boutons de traduction de couverture et les badges changent aussi de côté selon le sens de lecture. 3.7.10 ajoute la mise en miroir de droite à gauche : quand la langue d'interface s'écrit de droite à gauche (arabe, hébreu, ouïghour et autres variantes en écriture arabe/hébraïque), la navigation, les listes, l'alignement et les marges se reflètent automatiquement ; les images et les vidéos ne sont jamais retournées — la timeline du lecteur reste de gauche à droite. La colonne de boutons de traduction de couverture et les badges changent aussi de côté selon le sens de lecture. 3.7.11 dispose les trois boutons de couverture à l'horizontale au lieu de la verticale — traduction de couverture ancrée au coin, puis sous-titres, puis danmaku — avec la même animation de croissance/retour et l'adaptation de décalage désormais le long de la rangée ; le miroir RTL suit le sens de lecture. 3.7.12 ajoute annuler/annuler à les trois boutons de couverture : retoucher un bouton pendant le chargement arrête la tâche, efface tout ce qu'elle a mis en cache et le ramène au repos ; un bouton terminé (coche verte) peut aussi être révoqué et son cache effacé — même une tâche réussie peut toujours être reprise. 3.7.12→3.8.0 : les danmaku passent sur place à leur traduction — si la traduction n'était pas prête à l'affichage, le texte bascule automatiquement vers la traduction dès qu'elle arrive en arrière-plan, sans redémarrer la lecture. Les trois boutons de couverture passent aussi en rangée horizontale (couverture, sous-titres, danmaku), l'intro de première session les décrit de gauche à droite, et le moteur canvas_danmaku est intégré au dépôt pour permettre l'échange sur place. 3.7.12→3.8.1 conclut l'ère 3.7 : sous-titres durcis de bout en bout, danmaku pré-traduits avec bascule sur place, vision de couverture avec annuler/révoquer, miroir RTL avec transition en flip fluide — et chaque langue est désormais trouvable par autonyme ou nom anglais (ouïghour inclus). 3.8.2 rend le changement de direction sûr et la recherche fluide : la transition de retournement au passage en mode miroir n'assombrit plus l'écran — la vue pivote jusqu'à la tranche, change de sens sur place puis se déplie à nouveau ; l'ancienne approche qui montait le navigateur en double a été remplacée. Le sélecteur de langue retire aussi les caractères de contrôle invisibles du texte collé, adapte la direction du champ de recherche à ce que vous tapez et actualise les résultats en temps réel — sans appuyer sur Entrée. 3.8.3 rend l'icône de marque là où elle était devenue vide : l'avatar « tous les uploadeurs » des dynamiques et le logo du panneau d'enregistrement affichent à nouveau le vrai logo en couleurs, au lieu du disque monochrome laissé par le remplacement de l'ancien visuel en contour par le visuel dégradé pleine surface. 3.8.4 intègre le durcissement contribué par saukhoai : l'attente d'une route de proxy de traduction expire désormais après 60 secondes et les waiting abandonnés ne peuvent plus voler un emplacement libéré ; un nouvel interrupteur (activé par défaut) décide si la lecture peut se mettre en pause quand le tampon des sous-titres temps réel décroche, et la lecture reprend toujours quand une tâche de sous-titres abandonne ; onze libellés fixes supplémentaires ont leur traduction vietnamienne hors ligne. 3.8.5 lance la traduction des sous-titres à partir de l'instant où la lecture commence réellement : reprendre une longue vidéo n'oblige plus à traduire tout ce qui précède, et démarrer à 0:00 reste inchangé. 3.8.6 fait enfin apparaître réellement le badge HiRes de la barre du lecteur : il lisait jusqu'ici un champ ordinaire à l'intérieur d'un bloc réactif, ce que GetX refuse catégoriquement, si bien qu'il n'avait jamais été rendu depuis 3.7.0 ; il se place désormais à gauche des informations de segment, se masque quand la vidéo n'a pas de piste HiRes, s'allume pendant la lecture HiRes et peut être touché pour basculer entre HiRes et la meilleure piste non HiRes. 3.8.7 — Tâi-gí. 3.8.8 corrige le champ de recherche des langues — la liste se filtre désormais pendant la saisie, sans appui sur Entrée — et ajoute deux interrupteurs pour l’activation de la traduction automatique des sous-titres et des danmaku à l’ouverture d’une vidéo (tous deux activés par défaut). 3.8.9 termine les deux interrupteurs de traduction automatique (les désactiver arrête réellement toutes les traductions automatiques des sous-titres et des danmaku), rend les caches de traduction propres à chaque langue et accélère la traduction des danmaku. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) En 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1, les fonctions de PiliNara ont été portées : recherche par `#tag`, masquage des libellés de la barre latérale, volume à la molette, numéro av, segments jumpscare, retour arrière continu, rotation vidéo, transparence du SuperChat, arrêt du chat IA et panneau des sections. **3.9.2 / 3.9.3** porte le glossaire intégré de 11 742 à 19 482 entrées (Genshin 5 788, Star Rail 2 823, ZZZ 1 815, Wuthering Waves 1 443), ajoute les noms de jeux aux 15 tables (异环 devient NTE en japonais) et dote chaque nouvelle table d'une forme longue et d'une forme courte. 3.9.4 fait faire à l'icône de téléchargement du lecteur audio ce qu'elle annonce : elle ouvrait jusqu'ici le cache interne, qui écrit dans le stockage de l'application, où rien n'apparaît dans vos dossiers. Elle enregistre désormais l'audio dans le dossier de téléchargement choisi, l'ancienne entrée de cache restant dans le menu ⋮, avec un sous-titre qui précise où finit chaque fichier. 3.9.5 rend chaque champ de recherche compatible simplifié/traduit : les mots-clés sont automatiquement recherchés dans les deux formes d'écriture et les résultats fusionnés (y compris les formes de substitution pour les caractères à candidats multiples comme 發/髮 et 幹/乾). Les champs qui contournaient encore la traduction IA des mots-clés — direct, espace UP, commentaires, sujets, mentions @, liste de téléchargement, réglages, liste de vidéos musicales — y sont désormais raccordés. 3.9.6 fait apparaître les résultats dès la saisie dans tous les champs de recherche hors de l'écran d'accueil (anti-rebond de 200 ms, sans appuyer sur Entrée) — historique, favoris, à regarder plus tard, abonnements, liste de téléchargement, direct, espace UP, commentaires, sujets et mentions @. La barre de segments sous la vidéo passe désormais à la ligne automatiquement, jusqu'à 3 lignes dans son propre segment (avec points de suspension au-delà) ; la taille de police reste fixe et la barre adapte sa hauteur au lieu de réduire le texte jusqu'à le rendre illisible. 3.9.7 ajoute sous le sélecteur de langue un bouton « suivre la langue du système / verrouiller mon choix » : par défaut, l'application suit désormais la langue du système à chaque lancement — en cas de différence, une animation guidée fait défiler jusqu'au champ, ouvre la liste et bascule automatiquement (ce que vous touchez vous-même dans ce délai l'emporte) ; revenir sur « suivre » aligne aussitôt. En « verrouiller », plus aucune bascule automatique. L'ancien tutoriel réservé au premier lancement disparaît, remplacé par ce flux unique. 3.9.8 corrige les deux bugs de réglages de police signalés par @masktao (#5, #6) — merci pour le signalement ! En disposition deux colonnes des fenêtres larges, la page police n'avait aucun bouton Réinitialiser/Appliquer, et les changements repartaient silencieusement après redémarrage — la même paire s'installe désormais au pied de la page intégrée (et « Appliquer » ne referme plus toute la page de réglages) ; la recherche des réglages indexe enfin les entrées de niveau page (police, traduction IA, thème, WebDAV, À propos) jusqu'ici totalement absentes. 3.9.9 rend la page d'écoute indépendante de la vidéo : elle récupère elle-même son flux audio et démarre dès que l'audio est prêt, tandis que la requête de flux en cours, les tâches de sous-titres et le lecteur bloqué côté vidéo sont abandonnés dès l'entrée — une vidéo qui ne charge pas n'entraîne donc plus l'audio avec elle. Si une ligne ne répond pas, l'adresse candidate suivante est essayée puis le flux rechargé, avec « Chargement de l'audio » au lieu de deux 00:00 figés. 3.9.10 agrandit l'affichage du temps du lecteur, figé à 10, jusqu'à 12, et le fait suivre le réglage « Paramètres → Police → Taille de police » (jusqu'ici, le changer n'avait aucun effet). Elle rend aussi déplaçable une fenêtre sans barre de titre : une bande transparente en haut déplace la fenêtre (double-clic pour maximiser/restaurer), et en plein écran intégré ou en PiP bureau, on peut même faire glisser l'image elle-même. Merci à @masktao pour le signalement (#7, #8). 3.10.0 synchronise de nombreuses fonctions avec l'amont PiliPlus 2.2.1 / PiliNara : interrupteur de filtre à danmaku avec bandeau de pause, densité de danmaku pour les vidéos en cache, filtrage par mot-clé du nom des commentateurs, listes d'articles inversées, commentaires en fil, normalisation du volume hors ligne, trace de visionnage en direct, page de gestion des médailles de fan avec port automatique. Corrige aussi la file de téléchargement après changement de qualité, la récupération du buvid anonyme, les plantages sur flux DASH vides, la navigation article/dynamique et l'absence de données de volume dans les entrées de téléchargement. 3.10.1 ajoute un éditeur de disposition du lecteur plein écran (glisser les commandes entre en-tête/actions/bas/gauche/droite, les masquer, restaurer par orientation), un ratio de panneaux ajustable sur la page vidéo avec une entrée « Ratio de page », corrige la zone sûre et l’aperçu de l’éditeur en portrait, reporte le plein écran macOS au double-clic confirmé, et synchronise l’UI du panneau de téléchargement et les finitions dynamic fold_action depuis l’amont. 3.10.2 corrige la traduction de l’interface « Accueil → Messages → Likes reçus » : les en-têtes Récents/Tous, « a aimé mon danmaku/commentaire/vidéo », le pseudo de l’auteur du like, le contenu de mes commentaires/danmakus et le titre de la vidéo, ainsi que les textes correspondants dans « Détails du like » sont désormais traduits. 3.10.3 achève la synchronisation amont : commentaires en fil complets avec indentation, repli/dépli et liste de commentaires repliable, contenu d’article inversé, nouveaux champs proto (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), navigation d’article unifiée, retour ESC de main via maybePop, carte de gestion du filtre danmaku dans les réglages live, service start/stop du trace live et migration live_dm_block → live_info_by_user. 3.10.4 scinde le contrôleur de salle de direct en onze modules mixin (refactorisation structurelle sans changement de comportement, env. 1330→554 lignes) et intègre les nouveaux textes d’interface au pipeline de traduction IA. 3.10.5 ajoute un contrôle « nombre de danmaku » à la disposition du lecteur plein écran, affichant le nombre de danmaku de la partie en cours dans l'en-tête. 3.10.6 corrige le réglage de vitesse de lecture impossible à remodifier après la première fois, ainsi que la liste CDN dont tous les tests de débit échouaient et où le CDN choisi était ignoré en lecture à la demande (saccades). Merci à @masktao pour le signalement. 3.10.7 limite les cartes de recommandation de l'accueil à deux lignes de titre et resserre la mise en page, comme sur le web. Merci à @masktao pour le signalement. 3.10.8 rétablit la barre latérale des vidéos similaires sur une seule colonne et corrige l'option « afficher le titre complet » (deux lignes par défaut, complet si activé). Merci à @masktao pour le signalement. 3.10.9 ajoute un bouton « fermer la fenêtre » en bas de la barre de navigation gauche lorsque la barre de titre système est masquée. Merci à @masktao pour la suggestion. 3.10.10 renomme le fichier de sauvegarde des paramètres en pilibabel_settings (plus piliplus) et conserve la restauration des anciennes sauvegardes. Merci à @masktao pour le signalement.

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
