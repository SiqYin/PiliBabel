> **Declaración:** distribuir los paquetes de instalación de PiliBabel sin permiso constituye una infracción. Descargue únicamente del canal oficial [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Declaración completa: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logotipo: una torre de Babel en espiral abstracta y vanguardista — cinco crecientes blancos afilados que ascienden con ritmo, simbolizando lenguas diversas uniéndose sin barreras.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Un cliente de Bilibili de terceros con traducción por IA.</b></p>
    <p>Babel — derribar la barrera del idioma, para que cada persona disfrute de bilibili en el suyo.</p>
    <p>Unifica los 151 idiomas que bilibili admite oficialmente con 7 más que no cubre — chino tradicional, wu simplificado y tradicional, hokkien de Taiwán, y zhuang, Tâi-gí — en una sola lista.</p>
    <p>La traducción funciona nada más instalar, con el modelo gratuito de bilibili: no hace falta clave de API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <b>Español</b> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Inicio" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinámicas" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Yo" />
</div>

<br/>

> **Aviso legal.** PiliBabel es un cliente **no oficial, de código abierto y de terceros**. **No está afiliado a bilibili / bilibili Inc., ni cuenta con su respaldo o patrocinio**. Todas las API provienen de puntos de acceso públicos oficiales; **no se desbloquea ni se piratea ningún contenido de pago**. Lee íntegramente las secciones [Aviso legal](#aviso-legal) y [Licencia](#licencia).

## ¿Qué es PiliBabel?

PiliBabel es un **fork independiente de terceros construido sobre [PiliNara](https://github.com/Starfallan/PiliNara)**, y hereda todo lo que PiliNara hereda:

```
bilibili (API pública oficial)
        ▲
   PiliPala / PiliPalaX        — el proyecto original
        ▲
   PiliPlus                    — fork activo
        ▲
   PiliNara                    — fork de PiliPlus (ajustes personales)
        ▲
   PiliBabel  ← estás aquí      — fork de PiliNara
```

PiliBabel conserva **todas las funciones de PiliNara / PiliPlus** (consulta el [registro de funciones heredadas](#registro-de-funciones-heredadas-de-pilinara--piliplus) al final) y añade **dos capacidades principales que los clientes originales no tienen**:

> **Traducción de interfaz y contenido por IA**: toda la aplicación (etiquetas de la interfaz, títulos de vídeos, nombres de los UP, comentarios, dinámicas, el feed e incluso los danmaku en directo) se muestra en el idioma **que tú** elijas.

Y desde la 1.0 funciona **nada más instalar**: el modelo de traducción viene **integrado**. bilibili publicó su propio modelo de traducción, [Index-Translate](https://github.com/bilibili/Index-Translate), servido desde un punto de acceso público y gratuito. PiliBabel apunta ahí por defecto, así que la traducción funciona en cuanto instalas la aplicación: sin registro, sin clave y sin factura. Si prefieres tu propio modelo, la vía de «API propia» sigue ahí, a un toque.

> **Audio por auriculares que de verdad va sincronizado** — con auriculares Bluetooth o con cable, el sonido ya no se queda por detrás de la imagen. La app oficial lo consigue; PiliNara y PiliPlus no, tal como vienen. Ahora PiliBabel pide a mpv **AudioTrack** en primer lugar: igual que el cliente oficial, este backend **mide** la latencia de salida de audio, mientras que **OpenSL ES** (el ajuste anterior por defecto) solo la **estima**.

## Funciones principales

- **Audio por auriculares sin retardo.** El reproductor usa por defecto el backend **AudioTrack** de mpv (orden `audiotrack,aaudio,opensles`) en lugar de **OpenSL ES**. AudioTrack informa de una latencia **medida** — lee los fotogramas ya reproducidos y la marca de tiempo de presentación del dispositivo —, que es justo como la app oficial de bilibili y el propio `MediaSync` de Android mantienen juntos imagen y sonido. OpenSL ES solo la **estima**, así que con auriculares Bluetooth el reloj de audio se desviaba y la imagen se mostraba antes de tiempo. En las pruebas, el retardo ha desaparecido prácticamente. El orden se puede cambiar cuando quieras en Ajustes → Vídeo → Dispositivo de salida de audio.

- **Traducción por IA, en todas partes.** Barras de navegación, tarjetas de vídeo, páginas de detalle, comentarios, dinámicas y las pantallas Yo / Favoritos / Historial / Mensajes / Búsqueda: un barrido global cubre **unos 1650 textos de interfaz**, más el contenido dinámico (títulos, nombres de autores, contadores).
- **Dos motores, un interruptor.** *Integrado* (predeterminado) usa el endpoint gratuito oficial **Index-Translate** de bilibili (niveles `Auto / 2B / 9B / 35B`; `Auto` enruta la UI en vivo al rápido `Index-Translate-2B` con disyuntor y rescate `2B` inmediato). *API propia* apunta a cualquier endpoint compatible con OpenAI `/chat/completions`; resumen y traducción siguen siendo **independientes**.
- **Una sola lista de idiomas, para ambos motores.** La lista de idiomas de destino no se divide por motor: es la misma elijas el que elijas. Reúne los **151 idiomas** del modelo oficial de bilibili con **7 más que no cubre** — chino tradicional, wu simplificado y tradicional, hokkien de Taiwán, y zhuang, Tâi-gí. Las variantes regionales y de escritura se mantienen como **entradas separadas** en lugar de fusionarse: el árabe marroquí / egipcio / najdí / levantino son cada uno su propia opción, igual que el serbio, el uzbeko y el urdu en cirílico o en latino.
- **Honesto con la cobertura.** Los idiomas dentro del inventario oficial los cubre el modelo de bilibili. Los pocos que quedan fuera —el chino tradicional y los dialectos chinos y lenguas minoritarias anteriores que bilibili no recoge— siguen apareciendo en la lista, marcados como tales, para que veas de un vistazo que un mejor resultado puede requerir tu propio modelo.
- **Se traduce una vez y queda fijado.** Cada cadena de origen se traduce **exactamente una vez**; el resultado se guarda en local y **nunca se vuelve a traducir** al reabrir una pantalla, el mismo principio que el cliente oficial, para conseguir traducciones estables y predecibles.
- **Conmutador Original ⇄ Traducción por comentario** (un icono pequeño, no una palabra). Las `@menciones / [emojis] / #temas# / enlaces` se conservan como tokens, y **los comentarios con hipervínculos se traducen manteniendo el enlace pulsable**.
- **Traducción de danmaku**: un interruptor independiente en la barra de control superior derecha del reproductor, **desactivado por defecto** y protegido por una confirmación cuyo propio texto también se traduce. Una vez activado, los danmaku por delante de la posición de reproducción se pretraducen en **lotes de unos 15 segundos** (un salto al medio se trata correctamente, no desde el principio), de modo que la traducción suele estar lista cuando pasan por pantalla.
- **Interruptor del modo de razonamiento** (`enable_thinking`) para elegir entre calidad y velocidad, más los botones **«probar traducción»** y **vaciar caché** en los ajustes.
- **Cambio de idioma rápido**: peticiones por lotes con concurrencia limitada sobre una caché persistente; cambiar de idioma reconstruye una vez la pantalla actual, para no dejarte mirando texto sin traducir. Desactivar la traducción por IA devuelve toda la interfaz al texto original y **no envía ninguna petición**.
- **Guía en el primer arranque.** La primera vez que abres la aplicación, un diálogo en inglés ofrece activar la traducción. Si aceptas, activa la traducción, selecciona el modelo integrado, abre la página de ajustes de IA y pregunta de inmediato qué idioma quieres: un usuario nuevo pasa de «recién instalado» a «ya traducido» con dos toques.
- **Reproducción que funciona en todo el mundo.** PiliBabel selecciona el nodo extranjero (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) que el `playurl` con enrutado geográfico de bilibili ya ofrece, en lugar de clavarte a un nodo de China continental (Alibaba Cloud / Shenzhen), así que quienes están fuera de China continental ya no sufren los bloqueos de «el audio sigue, la imagen se congela». Aun así, puedes fijar un CDN manualmente en los ajustes.
- **Una página «Tema y color» de estilo Material You.** Claro / oscuro / seguir al sistema se eligen en **tres tarjetas de vista previa en vivo** — cada una dibuja una miniatura de la interfaz real con los colores que ese modo aplicaría (la tarjeta «seguir al sistema» va partida en diagonal, claro arriba a la izquierda, oscuro abajo a la derecha). Debajo: **color dinámico** (tomado del fondo de pantalla del sistema cuando el dispositivo lo permite), **oscuro de alto contraste** (superficies negras, más agradable de noche) y **reproductor siempre oscuro**. La mitad de color mantiene la paleta FlexScheme completa: **19 colores base** más un **«estilo de paleta»** aparte que decide cómo se deriva cada color de contenedor a partir del color base, con independencia de qué color base elijas.
- **LXGW WenKai viene incluido.** La tipografía **霞鹜文楷 (LXGW WenKai)** está **incluida y configurada como predeterminada** — una fuente china cálida y muy legible que tienes nada más instalar, en lugar de buscarla en un selector. Se aplica a toda la interfaz *y* a los danmaku. Puedes volver a la fuente del sistema, elegir cualquier fuente instalada o importar tu propio `.ttf` / `.otf` / `.ttc`; si antes habías elegido una fuente explícitamente, se conserva tras la actualización. El peso y el tamaño siguen siendo ajustables como antes.

## Caché de audio sin conexión y descarga a una carpeta local (exclusivo de PiliBabel)

Dos funciones que PiliNara / PiliPlus no tienen, y el motivo principal para usar este fork.

### Caché de audio (solo la pista)

- En el menú de arriba a la derecha de la página de vídeo, *Caché de audio* está justo debajo de *Caché de vídeo*; en la barra superior de la página de escucha hay además un botón *Caché de audio* a la izquierda de ordenar / temporizador / más.
- Calidad a elegir: Hi-Res sin pérdida, Dolby Atmos, 192K, 132K o 64K, la misma lista de preajustes que la calidad de vídeo.
- El archivo se escribe en su contenedor original (`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`), sin transcodificar.
- La página de caché se divide en *Vídeos en caché* / *Audio en caché* y recuerda el módulo que usaste la última vez.
- Al tocar un audio en caché se abre directamente el reproductor de audio; se pueden borrar de uno en uno o en bloque.

### Descarga a una carpeta local

- *Descargar a una carpeta local* es una entrada propia del menú de la página de vídeo, justo debajo de *Caché de audio*: el caché dentro de la app y el guardado en tu carpeta son dos acciones distintas.
- Primero pregunta *Descargar vídeo* o *Descargar audio*, y después la calidad (vídeo / audio).
- La carpeta se elige con el gestor de archivos del sistema (Ajustes → *Carpeta de descarga*); se puede cambiar o borrar en cualquier momento. Si aún no está definida, el selector se abre al momento.
- El vídeo se obtiene como un único flujo multiplexado (`fnval=1`), así que en el disco queda un MP4 que abre cualquier reproductor.
- El audio mantiene su formato original, igual que el caché interno.
- Los archivos se nombran con el título del vídeo y nunca sobrescriben una descarga existente.

## Los dos motores de traducción

| | Integrado (por defecto) | API propia |
|---|---|---|
| Modelo | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | cualquier modelo compatible con OpenAI |
| Punto de acceso | `index-translate.bilibili.com/v1` | tu URL base |
| Clave de API | **no hace falta** | la tuya |
| Coste | gratuito | según tu proveedor |
| Solicitudes | microlotes JSON (6 visibles / 8 precarga) + respaldo 4× | por lotes (≤ 16 por solicitud) |
| Idiomas adicionales | — | cualquier idioma que conozca tu modelo |

**Microlotes JSON en el motor integrado.** PiliBabel agrupa pequeños microlotes JSON (6 textos visibles / 8 de precarga por solicitud) para reducir ~6–8× los viajes HTTP. Si una respuesta llega malformada, solo se retraducen las ranuras fallidas con respaldo automático de 4 solicitudes individuales concurrentes.

**Actualización desde la 0.3.x.** Tus ajustes de API propia —URL base, clave y modelo— se **dejan exactamente como los configuraste**. La selección de motor simplemente pasa al modelo integrado, así que en el primer arranque tras la actualización estarás con el modelo gratuito de bilibili; abre *Ajustes → IA → Funciones de IA → motor de traducción* y vuelve a *API propia* para regresar al instante a tu configuración.

## Cómo funciona la traducción de interfaz (técnico)

El repositorio **no tiene ninguna capa de recursos i18n / ARB**: los textos de la interfaz están escritos en chino directamente en el código. En lugar de reescribir cada widget, PiliBabel añade una fina capa de traducción por encima:

1. **Un envoltorio global de consulta.** `lib/services/ui_translate/` expone una función de nivel superior `uiTx(String src)`. Donde antes había `Text('中文')` ahora hay `Text(uiTx('中文'))`. Un **codemod con script** lo aplicó a todo el proyecto (`tool/ui_translate_*.py`): unos **223 archivos / 1650 cadenas**, quitando automáticamente la palabra clave `const` que dejaba de ser válida donde hacía falta (incluidos genéricos como `const X<T>(...)` y nombres con punto como `const Positioned.fill(...)`), y convirtiendo las declaraciones `static const` de listas y mapas en `static final`.
2. **Un núcleo `GetxService`** (`ui_translate_service.dart`):
   - una caché persistente **origen → traducción** (respaldada por GetStorage), de modo que cada cadena se traduce una vez y se reutiliza para siempre;
   - `tx()` lee primero un `RxInt revision` y luego decide: si está desactivado → devuelve el original; si el destino es el **chino simplificado (`zh-CN`)** → devuelve el original sin petición a la API (el contenido de bilibili es abrumadoramente chino simplificado). Cualquier otro destino —incluidos el chino tradicional, el cantonés, el wu y el minnan— pasa por el motor configurado; pertenecer a la familia china no basta para saltarse la traducción. Después: servir desde la caché o **encolar**;
   - las cadenas en cola se procesan en un **grupo continuo de workers** con 4 colas LIFO acotadas (`urgent` ↔ visibles máx. 96 > apodos máx. 96 > precarga máx. 300, máx. 3 workers), limitación periódica de `250ms` y guardado `4s` por marca sucia más volcado en segundo plano. Tamaños: **6 / 8** integrado, **≤ 16 (≤ 10 en paralelo)** en API propia.
3. **Resolución del motor.** `TranslateProvider` (`builtin` / `custom`) determina qué URL, clave y modelo usa la capa de transporte; aparte de eso, ambos motores comparten una única ruta de código y una única lista de idiomas, así que cambiar de motor es un solo ajuste y **nunca un conjunto de funciones distinto**.
4. **El transporte** reutiliza el mismo canal **en streaming** ya probado que el resumen de vídeo por IA: `AiChatService.streamChat` → `{base}/chat/completions` con `stream: true` (compatible con pasarelas que solo admiten streaming), ampliado para que la traducción pueda usar sus **propios** `apiUrl` / `apiKey` / `model` y un indicador `enable_thinking`. El cambio es **retrocompatible**, así que el resumen de vídeo sigue funcionando igual.
5. **Las frases con marcadores** pasan por `uiTxP(template, args)`: una frase entera con marcadores `{0}`/`{1}` se traduce como una clave estable (el prompt pide al modelo que conserve los marcadores) y luego se sustituyen los valores, de modo que cadenas como `"共 {0} 条"` se traducen sin estropear las partes dinámicas.
6. **Tabla de idiomas** (`app_language.dart`): cada `AppLanguage` lleva un autónimo para mostrar, una cadena de prompt `toModel` que codifica convenciones de escritura y región, y un indicador de si el inventario oficial de bilibili la cubre. Las reglas de escritura (simplificado / tradicional) y las indicaciones de coherencia dialectal llegan al modelo **solo a través del prompt**, y después una pasada determinista de normalización en el cliente corrige los caracteres rebeldes.
7. **Los comentarios** pasan por `uiTxComment(text, id)`, manteniendo `@ / [emojis] / #tema# / enlace` como tokens intactos; los tramos de texto enriquecido con enlaces se traducen preservando el reconocimiento de enlaces, y un conjunto de identificadores por comentario gobierna el conmutador Original ⇄ Traducción.
8. **Danmaku** (`danmaku/view.dart`): al activarlo, la precarga recorre `[cabezal, cabezal + 15s]` en pasos de `3s` con barrido completo de cubos de `100ms` en un grupo HTTP aislado (`6` conexiones, semáforo); el danmaku en vivo lee caché síncrono con `txCachedOnly`.
9. **Claves de almacenamiento**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Interfaz de ajustes**: una sola página de primer nivel «Funciones de IA» (`lib/pages/setting/ui_translate/`), con bloques independientes para el resumen de vídeo por IA y la traducción de interfaz.

**CDN global (`VideoUtils.getCdnUrl`).** Las URL de streaming van firmadas, y reescribir el host de una URL provoca un 403, así que la reproducción nunca reescribe el host. PiliBabel devuelve la URL con enrutado geográfico que bilibili entrega a la IP del cliente y, cuando la lista de candidatos ya incluye un nodo extranjero (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`), se prefiere ese. Las descargas, donde cambiar el host sí es seguro, además prefieren el nodo global de Akamai y rotan al siguiente candidato firmado cuando una línea se atasca o rechaza una reanudación. Los enlaces P2P directos `/v/resource` siguen recurriendo al relé existente para evitar errores 404.

**Compromisos de diseño / límites conocidos.** Como las cadenas se envuelven en su sitio en lugar de extraerse a recursos, algunos parámetros de cadena que no son `Text` y ciertos tramos de texto enriquecido aún se van completando poco a poco. Las cadenas que además sirven como **claves lógicas** (comparadas con `==`, usadas como nombres de pestaña como `简介`, o como etiquetas de enumeración en conmutadores) **deliberadamente no** se envuelven en bloque, para no romper el comportamiento. La traducción de danmaku es de mejor esfuerzo sobre un lienzo en movimiento: con danmaku muy densos puede que veas brevemente el original antes de que llegue la traducción. La traducción necesita red; sin ella, los destinos distintos del chino simplemente no surten efecto. El punto de acceso integrado es un servicio público gratuito operado por bilibili: si alguna vez se limita o deja de estar disponible, la aplicación te lo indica y puedes cambiar a tu propia API.

## Compilación y verificación

La aplicación se compila con un SDK de Flutter parcheado y paquetes `material_ui` / `cupertino_ui` parcheados, mediante `lib/scripts/patch.ps1` y `lib/scripts/build.ps1` (igual que PiliNara / PiliPlus). GitHub Actions produce un **APK de depuración** en cada push (`.github/workflows/ui-translate-debug.yml`), y **publicar una etiqueta `v*` compila y publica automáticamente los artefactos de Android, Windows y Linux** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Plataformas
- [x] Android
- [ ] iOS
- [ ] Tableta
- [x] Windows
- [x] Linux

PiliBabel ofrece compilaciones de **Android (APK), Windows y Linux** en Releases; iOS y tableta aún no se empaquetan en este fork.

<br/>

## Descarga

Consigue una compilación en **Releases**, o clona el repositorio y compílalo en local.

### Arch Linux

Gracias a [@nlsdt](https://github.com/nlsdt) por el empaquetado (la receta de PiliNara sirve igual para PiliBabel).

```bash
sudo pacman -S pilinara      # desde el repositorio Arch Linux CN
paru -S pilinara-bin         # o vía AUR: pilinara-bin (precompilado) / pilinara (código fuente)
```

<br/>

## Historial de cambios: 2.6.x → 3.13.31

Resumen de hitos por versión; el historial detallado está en `CHANGELOG.md`.

- **2.6.x–3.8.x** — Caché de audio sin conexión y descargas locales, base CDN internacional y gRPC, reproducción adaptativa, glosario multilingüe de juegos/VTubers, subtítulos IA en tiempo real, pretraducción por lotes de danmaku y espejo RTL.
- **3.9.x–3.10.21** — Sincronización con PiliNara, búsqueda en vivo simplificado/tradicional, idioma del sistema, solo audio desacoplado, editor de diseño a pantalla completa, comentarios en hilo, historial local sin sesión, mongol tradicional sin conexión (`mn-Mong`) con fuente recortada y arrastre de ventana sin bordes.
- **3.10.22–3.10.35** — Sincronización de PiliNara 2.2.1 y PiliPlus (`PiliBabelData` portátil, doble toque con dos dedos para danmaku, SponsorBlock `bsb.prts.cc`, filtro de listas, botón `skip`), subtítulos sin pausas eternas, ID único BV, copia del texto traducido y renovación de `GlossaryMatcher` (desambiguación por contexto, nombres propios de 2 caracteres, limpieza Ruby/Wiki, búsqueda inversa y título de vídeo en danmaku).
- **3.11.0** — Refina el emparejamiento del glosario (normalización tradicional→simplificado en origen, +64 filtros de palabras cotidianas, contexto compartido por vídeo en subtítulos/danmaku y título de vídeo para subtítulos) y completa la ampliación oficial en 3 fases (+8.818 campos, +5.685 entradas completas en 5 idiomas hasta 31.014 / 34.663 en 20 juegos; 34.684 términos integrados, incluidos `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100 %, `bd` 100 %, `zzz` e `imas`/`holo`/`niji`).
- **3.11.1** — Optimiza `GlossaryMatcher` con un índice de máscara de bits por prefijo de 2 unidades, escaneo en una sola pasada de contexto y términos, tabla O(1) BMP tradicional→simplificado y rutas rápidas sin asignaciones (índice 7,6× más rápido en ~260 ms, búsqueda exacta 35×, escaneo de feed/EN/subtítulos/danmaku 102×–660×, comentarios de 500 caracteres 763× más rápidos en 5,8 ms; paridad total y caché conservada).
- **3.11.2** — Corrige la lentitud y fallos de la traducción integrada: selector de modelo (`Auto / 2B / 9B / 35B`) con disyuntor automático (`Index-Translate-2B` por defecto, sondeo `35B/9B` en segundo plano y reserva ante 504), cola de precarga separada por ventanas, cancelación real `CancelToken` (`25s/75s`), reintentos con espera (`2s→300s`), grupo Keep-Alive y respaldo de subtítulos en 4 hilos (20 ítems en caliente `1.07s` / `0.49s` prom., 20 líneas `3.50s`, caché conservada).
- **3.11.3** — Corrige tres entradas `0 min` en el temporizador (validación de marcadores, autorreparación de caché y plantillas fijas) y los botones inferiores recortados (`Wrap`); mejora el botón **Pista de audio** abajo a la derecha del reproductor (icono + texto, resaltado, marcas y conservación de posición) y añade selector doble en *Ajustes → Traducción IA* (*Seguir idioma* / *Audio original*, caché conservada).
- **3.11.4** — Sincronización PiliNara/PiliPlus: rediseño de rendimiento al fusionar danmaku (índice invertido, IPC columnar, Worker compartido, decodificación sin conexión), limpieza de ciclo de vida y referencias PiP, contexto multi-P y salto de marcas de tiempo IA, renovación automática de token y Geetest4, SponsorBlock AIGC/lista de nodos/salto en ms, selector con búsqueda, control de paginación en populares, protección TCP/me gusta continuo/copia en directo, ajustes CDN/volumen y escritorio (caché conservada).
- **3.11.5** — Corrección urgente de la pantalla en blanco al iniciar causada por el conteo de campos Hive en `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), con autorreparación sin pérdida de `account.hive` y filtrado estricto de versiones preliminares (caché conservada).
- **3.12.0** — Gran rediseño de interfaz de burbujas Material You (M3 Expressive) y animaciones globales (conservando toda la paleta Material You y funciones): barra inferior flotante activada por defecto con plegado/despliegue parabólico de «muro invisible», morphing continuo 1:1 en una sola capa e indicador activo fijo por índice normalizado; *Ajustes → Estilo y animaciones* (PiliBabel/PiliPlus clásico, Completo/Reducido/Desactivado, vista previa) y aviso burbuja automático en dispositivos modestos; expansión de textos traducidos vinculada a `Pref.videoTitleFull`, correcciones de recorte, adaptación multiplataforma móvil/tableta/escritorio, recuperación de `LoginAccountAdapter` y barra de búsqueda (caché conservada).
- **3.12.1** — Corrección raíz del comprobador de actualizaciones: `?per_page=10` (~26 KB gzip) y espera Dio de `10s`, evita que el reintento de 10 s cierre el diálogo abierto (con deduplicación), detiene reintentos en `HTTP 403/429` con respaldo de redirección `/releases/latest`, reduce el intervalo a `15 min` y añade comparación SemVer de prelanzamientos (caché conservada).
- **3.12.2** — Mejora integral del planificador, rendimiento, caché, fusión de texto enriquecido y canalización de danmaku (P0–P3): throttle periódico de `250ms`, pool continuo de workers con colas LIFO acotadas de 4 niveles (títulos/UI > apodos > precache máx. 3), `Index-Translate-2B` rápido para UI en vivo en `auto` (timeout `10s`, sonda completa `4s`, rescate inmediato a `2B`), micro-lotes JSON (6/8) con respaldo, pretraducción de títulos en `RcmdController` y `HotController`, migración de las 201 llamadas dinámicas `uiTx` a `uiTxP`, guardado `4s` con dirty flag y en segundo plano, `RichTextTranslationMerger` para comentarios/dinámicas, pools HTTP separados `interactive` (12) y `background` (6), `AsyncSemaphore`, consulta `txCachedOnly` para danmaku, anticipación de `3s` y pretraducción incremental por segmento (caché conservada).
- **3.12.3** — Cierre de detalles y expansión a pantallas secundarias: migración de las últimas 3 llamadas `uiTx` multilínea con interpolación dinámica a `uiTxP` (0 restantes en `lib/`), corrección de `_effectivePrecacheBatchSize` en `_pumpWorkers()`, precarga de títulos en búsqueda, vídeos de creadores, relacionados y dinámicas, extensión de `RichTextTranslationMerger` a republicaciones y artículos opus (sin tocar código/LaTeX), y actualización técnica de los 45 README (`promptRevision = 11` preservado).
- **3.12.4** — Pulido visual, transiciones fluidas y compatibilidad Android Live Updates de doble capa sin lista blanca: elimina la antigua `NavigationBar` residual en Tema y color; suaviza el cambio `PiliBabel ⇄ PiliPlus` (`alwaysAnimate`, tema diferido, transformación de tarjetas); cambia el icono de Diseño y movimiento a `Icons.dashboard_customize_outlined`; añade animación rápida de burbuja y desplazamiento en el refresco de inicio (sin latencia extra); rediseña el aviso de baja calidad como burbuja flotante Material You (desenfoque opcional, resorte, barra de 10s); mejora `MediaSession` (títulos traducidos, portada JPG, velocidad) y añade `Notification.ProgressStyle` nativo de Android 16+ para descargas y subtítulos con respaldo automático e interruptor (`promptRevision = 11` preservado).
- **3.12.5** — Resumen de vídeo IA unificado (Opción A): une el resumen oficial gratuito de Bilibili y el chat IA compatible con OpenAI en una sola entrada `AI` activa por defecto con selector `BubbleSegmentedControl` (`Resumen oficial` / `Chat IA`), usa por defecto el resumen gratuito si no hay API propia, traduce `summary`/`title`/`content` con `uiTx`, añade salto por marcas de tiempo, copiar/actualizar, tarjetas de ayuda y unifica Ajustes (`promptRevision = 11` preservado).
- **3.13.0** — Renovación total del icono de marca (`C5-5D`): sustituye la torre clásica y la `P` verde por una nueva torre de Babel en espiral de 5 crecientes blancos sobre el degradado `#000000 → #3A6DA2` en todas las plataformas: lanzadores, vector adaptativo de Android e icono de notificaciones/Live Updates, pantallas de inicio Android/iOS, `.ico` de Windows, iconos de bandeja y paquete macOS/Linux, avatar «Todos» en Dinámica, Acerca de, insignia de guardado y los 45 README (`promptRevision = 11` conservado).
- **3.13.1** — Sustituye el hueco de tamaño de tarjeta «Visto aquí la última vez» en la portada por un fino separador de burbuja horizontal (`RcmdLastSeenDivider` con `SliverMainAxisGroup`) con traducción reactiva `uiTx` y precarga, y actualiza las 9 capturas de muestra EN/ZH/JA (`promptRevision = 11` preservado).
- **3.13.2** — Añade rotación automática de color según el espectro (activada por defecto, al iniciar y reanudar, ciclo de 1 a 100 pasos, modo Sin repetir y reinicio de origen al volver a pulsar) y unifica la interfaz de burbujas PiliBabel en tabletas Android, Windows y Linux (botones circulares arriba a la izquierda, barra flotante centrada de ancho dinámico, cuadrícula de 6 columnas y plegado/desplegado parabólico con la rueda del ratón; `promptRevision = 11` preservado).
- **3.13.3** — Corrige la posición de los botones circulares arriba a la izquierda y centra la campana de notificaciones en tabletas Android, Windows y Linux; acelera la carga inicial del feed (reutilización de precarga, carga paralela en pantalla ancha, inicio diferido de WebView2); suaviza las animaciones simultáneas y el cambio entre color dinámico y rotación (`AppTransitionScheduler`, `RepaintBoundary`); y acelera subtítulos y danmaku con carril rápido `2B`, microbloques de 8 líneas, rescate JSON parcial y pool interactivo (`promptRevision = 11` preservado).
- **3.13.4** — Corrige la colisión de traducción en las pestañas de perfil (traducciones cortas fijadas en 10 idiomas y actualización reactiva de `MemberPage` / `UserInfoCard`), conecta a la traducción IA más de 17 archivos auditados, añade adaptación completa al modo horizontal en teléfonos Android (activado por defecto con migración única, barra compacta de `52px`, encabezado lateralizado en Perfil) y sincroniza el plegado/desplegado parabólico entre la barra superior y la burbuja inferior en todas las plataformas (`promptRevision = 11` preservado).
- **3.13.5** — Añade uigur latino bajo demanda (`ug-Latn`, ULY 2008, LTR sin espejo con mayúsculas correctas) y pasa mongol tradicional (`mn-Mong`, léxico + fuente `Noto Sans Mongolian`, ~689 KB menos) a paquetes descargables con progreso fluido, múltiples CDN, SHA-256 y borrado al no estar en uso; despliega además cristal esmerilado Lotes 1–2 (`GlassSurface`, 3 intensidades, OLED, `BackdropGroup`) en inicio, 5 pestañas, navegación, dinámicas, perfil y búsqueda (`promptRevision = 11` preservado).
- **3.13.6** — Completa cristal esmerilado Lotes 3–5: superposiciones, hojas, diálogos, menús, Toasts y segmentos (`GlassAppBar`), páginas secundarias y ajustes (`extendBodyBehindAppBar` + márgenes), e inmersión multimedia (HUD `AppBarAni` sin desenfoque al ocultarse, `QualityDowngradeBubble` unificado, `AudioPage` con fondo difuminado e indicador cápsula `GalleryViewer`; `promptRevision = 11` preservado).
- **3.13.7** — Renueva la barra superior de inicio con una coreografía de 3 pasos (búsqueda a círculo → fusión centrada → reducción conjunta, inversa exacta al expandir), hace el cristal esmerilado realmente translúcido (menor opacidad, mayor desenfoque, bordes luminosos) y añade inglés en alfabeto shaviano bajo demanda (`en-Shaw`, motor Dart puro + fuente `Noto Sans Shavian` dinámica en `en_shaw_pack.zip`, SHA-256, borrado si no está en uso; `promptRevision = 11` preservado).
- **3.13.8** — Corrige un fallo crítico por el que el cuadro de búsqueda desaparecía en `SearchPage` (migración a `GlassAppBar` con altura acotada y estilo explícito de texto) y renueva por completo la animación de repliegue/expansión de la barra superior para lograr una fluidez continua (540/580 ms, contracción simétrica sin inversión, árbol de widgets invariante + `RepaintBoundary` + `Visibility` persistente y movimiento inmediato en pantalla ancha; `promptRevision = 11` preservado).
- **3.13.9** — Unifica el repliegue/expansión de la barra superior en un solo movimiento continuo simultáneo (`540/580 ms` con `easeInOutSine` suave: la búsqueda se contrae mientras campana y avatar permanecen pegados a su derecha y se deslizan juntos hacia arriba-izquierda; inversa exacta al abrir) y corrige el cursor invisible en vacío en `SearchPage` por el clonado Hero del `TextField` (`flightShuttleBuilder` estático + foco diferido; `promptRevision = 11` preservado).
- **3.13.10** — Elimina el borde circular blanco del avatar conectado para que tenga exactamente la misma área que el botón de notificaciones (`42×42` / `38×38` / `36×36`) y acelera la barra superior (`280/300 ms`, reducido `150/165 ms`) para que repliegue y expansión terminen antes que la burbuja inferior (`360/390 ms`; `promptRevision = 11` preservado).
- **3.13.11** — Añade la curva parabólica de gravedad asimétrica a la barra superior en todas las plataformas y orientaciones (`280/300 ms`), eleva el cristal esmerilado a cristal ultratransparente de 3.ª generación (`0.10–0.22`) y confirma diámetros idénticos entre avatar y notificación (`42/38/36`; `promptRevision = 11` preservado).
- **3.13.12** — Auditoría global de cristal esmerilado: revierte a transparentes todas las superposiciones originalmente transparentes (barras `AppBarAni`, indicador `GalleryViewer`, controles/fondo `AudioPage`, franjas de `DynamicsPage`/`MinePage`, desenfoque del fondo en diálogos) y mantiene el cristal solo en superficies opacas. Restaura también el modo horizontal nativo en teléfonos Android (pantalla completa automática en vídeo/directo en lugar de vista de tableta; `promptRevision = 11` preservado).
- **3.13.13** — Corrige 5 bloqueos de orientación que impedían girar en horizontal Inicio, Dinámicas y Yo en teléfonos Android, manteniendo pantalla completa automática en vídeo y directo. Restaura el cristal en las cabeceras opacas de `DynamicsPage`/`MinePage` (las capas transparentes siguen transparentes) y vuelve a redactar `.github/release-notes.md` en inglés (`promptRevision = 11` preservado).
- **3.13.14** — Desliza suavemente la barra de pestañas superior de Inicio al centro exacto en horizontal/pantalla ancha (Android, tablet, Windows, Linux) cuando se contraen los 3 botones superiores izquierdos (`layoutWideTopBar`). Corrige además dos graves errores en AudioPage: progreso/pausa congelados al cambiar a línea de respaldo y desaparición permanente de la duración total (`promptRevision = 11` preservado).
- **3.13.15** — Mueve la insignia de imagen larga en las miniaturas de `ImageGridView` de la esquina inferior derecha a la superior derecha con ancho limitado y elipsis en una línea, evitando superposición con `CoverTranslateButton` (`promptRevision = 11` preservado).
- **3.13.16** — Integra las 24 correcciones de estabilidad categoría A de PiliNara y PiliPlus: Range acotado Akamai (403), puertos explícitos UPOS, caché WBI, actualización de `csrf`, cierre `onCloseAll`/`exitDesktopPip`, `xdg-open` desacoplado y parche Wayland en Linux, comprobaciones null del reproductor, reinicio de descarga HTTP 200, protección contra paginación infinita, reintento inicial y `replyCast` `memberV2` (`promptRevision = 11` preservado).
- **3.13.17** — Integra los lotes B1, B2, C1 y C2 de PiliPlus (24 elementos): recuperación `playOwner`, `isPipMode` obligatorio, permisos de emotes en vivo, opción de progreso de imagen, fechas de búsqueda libres, URL PGC limpias, protección `app_logo.png`, panel de fans en vivo, respaldo `PingFang SC` en iOS, posición del rayo de monedas, accesibilidad, umbral gestual `14px`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension` obligatorio, `CommonReloadMixin` (19 archivos), `dlna_dart 0.1.4`, AppStream Linux, refactor `PlayerBar` (migración `skip`) y `ThemeExt.bold` en 42 archivos (`promptRevision = 11` preservado).
- **3.13.18** — Corrección de raíz en modo audio (doble audio, pausa/reproducción inactiva y cambio forzado a respaldo): suspende `PlPlayerController` en `/audio`, aísla `MediaProxy` por ámbito `video`/`audio`, evita inyectar `Referer` con `BiliDroid`/`noReferer`, mueve `stream-lavf-o` a `setProperty`, filtra errores de opciones mpv y usa `play()`/`pause()` explícitos (`promptRevision = 11` preservado).
- **3.13.19** — Corrige el Issue #19 (búsqueda en Windows): limita la altura de `appBar` en `SimpleScaffold`, añade `24px` superiores en ventanas sin borde para evitar el solapamiento con `DragToMoveArea`, hace clicable toda la cápsula de búsqueda y añade `Ctrl+K` (`Cmd+K` en macOS) (`promptRevision = 11` preservado).
- **3.13.20** — Corrige el contraste de los avisos sobre pantalla negra de vídeo y el indicador de carga al enviar danmaku (cristal oscuro, texto blanco, spinner brillante), añade el ajuste «Traducción unificada de términos específicos» (activado por defecto) y abrevia las regiones IP (`Hong Kong`, `Macao`, `Taiwán`, `EE. UU.`, etc.) (`promptRevision = 11` preservado).
- **3.13.21** — Revisión integral de puntuación para los 159 idiomas: corrige apóstrofo y coma en uigur latino (`ug-Latn`, ASCII `'` y puntuación de medio ancho, `uey_to_uly_pack.json.gz` reconstruido), añade `punctuation_normalizer.dart`, repara la caché existente (`promptRevision = 11` preservado) y elimina puntuación CJK fija en la interfaz.
- **3.13.22** — Corrige el diálogo de actualización: elimina el enlace de commit adicional bajo la descripción, repara el botón `Github` inactivo en el respaldo 302 (siempre abre la página Release) y obtiene notas sin cuota REST (`promptRevision = 11` preservado).
- **3.13.23** — Corrige que la cabecera del perfil quedara parcialmente cubierta tras la traducción: cuando los textos traducidos llegan de forma asíncrona y la cabecera crece, la barra superior fija no volvía a medir su altura expandida, por lo que las últimas filas (lista de cargas y flota) quedaban recortadas tras la barra de pestañas; ahora la altura se vuelve a medir en cada reconstrucción del delegate y se suscribe a la revisión de traducción (`promptRevision = 11` preservado).
- **3.13.24** — Actualiza el motor de transliteración al shaviano (`en-Shaw`) a shavian-transliteratar v1.0.0: corrige la ortografía estadounidense (ligaduras róticas como `car` → 𐑒𐑸, vocal LOT 𐑪, signo `and` 𐑯) y admite los dos estándares, ReadLex (predeterminado) y General American; un selector ReadLex / General American se despliega suavemente bajo la opción de idioma de la aplicación solo cuando se elige inglés (Shavian) (`promptRevision = 11` preservado).
- **3.13.25** — Corrige un fallo ocasional por el que el fondo inferior del marco principal cambiaba a un color de tema sólido (p. ej. verde oscuro) y quedaba bloqueado hasta el siguiente cambio de color en modo claro. El fondo se dibuja ahora con una capa de color opaca sencilla envuelta en un RepaintBoundary cuya clave cambia con el color de fondo y la generación de rotación, creando una capa nueva en cada cambio; un Material transparente conserva los efectos de tinta.
- **3.13.26** — Corrige alucinaciones de código y bucles infinitos en la traducción de subtítulos: detección unificada de degeneración, cancelación temprana de flujo con reintento `9B`, rechazo de ranuras inválidas en micro-lotes JSON y `verifierVersion = 3` para reverificar VTT en caché (`promptRevision = 11` preservado).
- **3.13.27** — Añade compatibilidad HDR y Live Photo en imágenes y portadas (micro-insignias superiores izquierdas, cambio gris→naranja, HDR por hardware en Android 14+, preservación al subir y ajustes de apariencia) además de burbujas no leídas de cristal esmerilado Material You con arrastre elástico y estallido en cascada (`promptRevision = 11` preservado).
- **3.13.28** — Perfecciona la burbuja no leída de cristal esmerilado Material You: círculo perfecto (punto, 1–2 dígitos, `99+`) más minimalista, posición superior derecha corregida sin tapar la campana ni recortes, arrastre 1:1 sin retraso con resorte real y estallido ágil estilo QQ (destello, onda fina, nubes nacaradas y gotitas; `promptRevision = 11` preservado).
- **3.13.29** — Añade migración de caché oficial de Bilibili en Android, Windows y Linux (solicitud automática de Shizuku al iniciar, respaldo SAF/carpeta pública, detección de escritorio sin permisos eliminando prefijos de 9 bytes, vista previa seleccionable, revinculación en línea y archivo sin conexión con danmaku XML→PB) y ubica las insignias circulares no leídas dentro de los botones circulares en la esquina superior derecha del icono (`promptRevision = 11` preservado).
- **3.13.30** — Convierte el botón de importación en un flujo automático de lectura y comparación (por pestaña vídeo/audio, avisos exactos, lista marcada por defecto con Seleccionar todo arriba a la izquierda, Cancelar abajo a la izquierda y Confirmar abajo a la derecha, selector manual solo si falla) y añade animaciones fluidas de expansión/cierre y cristal esmerilado a todos los diálogos (`promptRevision = 11` preservado).
- **3.13.31** — Corrige la detección de Shizuku en Android (`ShizukuProvider` en el manifiesto, propagación de errores, `onResume`, doble ruta de escaneo). Elimina la detección automática al entrar en caché y el aviso de 3 botones «No volver a mostrar». Corrige la actualización al eliminar vídeos en caché dentro de carpetas y añade una animación fluida de desaparición para vídeos y audios en caché. Renueva los menús de 3 puntos con cristal esmerilado legible sin tapar el botón y activa traducción IA reactiva en diálogos y menús (`promptRevision = 11` preservado).

## Registro de funciones heredadas (de PiliNara / PiliPlus)

Todo lo siguiente proviene de PiliNara (y, de forma transitiva, de PiliPlus); PiliBabel añade encima la capa de traducción por IA.

**Interfaz y adaptación a plataformas**
- [x] Aplicación renombrada por plataforma para que varios clientes convivan (PiliBabel se instala junto a PiliNara)
- [x] Renderizado de Flutter corregido en la miniventana de Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), vía [venera#467](https://github.com/venera-app/venera/pull/467)); animación de retroceso predictivo en Android
- [x] Orden y número de las tarjetas de «Yo» personalizables; vista previa de las tarjetas de historial y sección «ver más tarde»
- [x] Cambio automático de la barra lateral con ancho de activación configurable; copiar imagen con pulsación larga / clic derecho; gran renovación de estilo MD3E

**Sistema de fuentes** — un grupo de importación unificado con deduplicación por hash de contenido, fuentes de danmaku fusionadas en el mismo grupo, `loadFontFromList` con soporte de ttc y nombres de familia de fuente en ASCII puro.

**Reproducción, miniventana y calidad** — miniventana integrada (arrastrar, redimensionar, salto de SponsorBlock, PIP del sistema automático, barra de autorrescate en directo), reproducción de audio concurrente, volumen dentro de la app hasta el 200 %, dominio CDN de vídeo personalizado y selección de nodo regional con prueba de latencia, calidad predeterminada distinta en media pantalla y pantalla completa, bloqueo de velocidad con deslizamiento hacia arriba, control por teclado en tabletas, marcas de tiempo de SuperChat en directo, latido para la intimidad de los fans en directo.

**Subtítulos, IA y sin conexión** — subtítulos bilingües con estilo independiente del subtítulo secundario, análisis de subtítulos por IA (punto de acceso compatible con OpenAI personalizado, salto a la marca de tiempo, plantillas, conversaciones persistidas, reserva suave cuando no hay subtítulos), exportación a WEBVTT/SRT, doble vista de la caché sin conexión con gestión de carpetas y persistencia de metadatos, exportación de descargas a la carpeta Download pública (Android).

**Danmaku y bloqueo** — escalado mejorado de danmaku fusionados (estilo [Pakku.js](https://github.com/xmcp/pakku.js)), bloqueo visual por expresiones regulares en forma de lista con importación y exportación, salto dentro del segmento de SponsorBlock, barra de progreso de alta energía con núcleo gaussiano.

**Filtrado de recomendaciones / dinámicas / comentarios** — palabras clave de título / UP / sección, duración, número de reproducciones, tasa de «me gusta», exención de UP seguidos, filtrado de no autorizados / exclusivos para cargadores, lista blanca compartida, dinámicas comerciales / no autorizadas, exención de los comentarios propios del UP y de los fijados, modo de feed combinado App + Web.

**Dinámicas, búsqueda e información de usuario** — notas personalizadas para los UP, la nota sustituye el apodo en 13 posiciones, ordenación independiente de respuestas anidadas, filtro de búsqueda por palabra clave local, salto de enlaces cortos b23.tv, distintivo «exclusivo para cargadores», ajuste para ocultar el motivo de la recomendación, visualización de la experiencia de monedas.

**Mejoras del directo** — panel de colocación de la medalla de fan, emisión DLNA con preferencia por HLS, visualización de la hora de los SuperChat, barra de control inferior de la miniventana para el autorrescate.

**Integración con el sistema y escritorio** — Windows SMTC, Linux MPRIS (`audio_service_mpris`), gestión del foco de audio reescrita.

<details>
<summary>Lista completa de funciones originales (literal, de PiliNara — pulsa para desplegar)</summary>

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

## Aviso legal

PiliBabel es un proyecto personal, movido por el interés, y se ofrece **solo para aprendizaje y pruebas**; elimínalo en las **24 horas** siguientes a su descarga.

- PiliBabel es un cliente **de terceros no oficial** y **no está afiliado a bilibili ni cuenta con su respaldo o patrocinio**.
- Todas las API provienen de puntos de acceso públicos oficiales; **no se ofrece contenido pirateado, con privilegios excesivos ni que eluda muros de pago**.
- **La traducción por IA se ejecuta en un punto de acceso de modelo de terceros.** Por defecto es el servicio público y gratuito Index-Translate de la propia bilibili; si cambias a tu propia API, es el punto de acceso que hayas configurado. La calidad y el cumplimiento de las traducciones son responsabilidad del usuario y del proveedor de modelo elegido; este proyecto **no aloja ningún modelo ni proporciona ninguna clave de API**.
- Respeta los derechos de autor y las condiciones de uso de bilibili. Úsalo con responsabilidad.

Con respeto a los autores originales y anteriores por su dedicación al código abierto:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — el proyecto padre directo de PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — la familia de modelos de traducción de código abierto que llama el motor integrado

Si algún contenido infringe tus derechos, contáctanos para retirarlo.

<br/>

## Licencia

PiliBabel se distribuye bajo la **GNU General Public License v3.0 (GPL-3.0)**, la misma licencia que PiliNara, PiliPlus y PiliPala. Al ser una obra derivada, **PiliBabel también debe distribuirse bajo GPL-3.0**: eres libre de usarlo, estudiarlo, compartirlo y modificarlo siempre que conserves la misma licencia, los avisos de copyright y este texto de licencia. Consulta [`LICENSE`](./LICENSE).

Los componentes de terceros (paquetes de Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), etc.) siguen bajo sus propias licencias.

La tipografía **霞鹜文楷** incluida se licencia por separado bajo la **SIL Open Font License 1.1**; su texto de licencia se distribuye con la aplicación en `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Agradecimientos

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — la familia de modelos de traducción de código abierto de bilibili y el punto de acceso público gratuito que hay detrás del motor integrado
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — la tipografía china de código abierto incluida en la aplicación, bajo la SIL Open Font License 1.1
- y más
- Inspirado en la «traducción de interfaz por IA» oficial de bilibili.
<br/>

---

> **Nota sobre el idioma de la documentación.** Este README y sus traducciones se escriben y mantienen con ayuda de herramientas de traducción por IA; si alguna redacción resulta incoherente, la versión inglesa es la referencia.
