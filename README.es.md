> **Declaración:** distribuir los paquetes de instalación de PiliBabel sin permiso constituye una infracción. Descargue únicamente del canal oficial [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Declaración completa: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <h1>PiliBabel</h1>
    <p><b>Un cliente de Bilibili de terceros con traducción por IA.</b></p>
    <p>Babel — derribar la barrera del idioma, para que cada persona disfrute de bilibili en el suyo.</p>
    <p>Unifica los 151 idiomas que bilibili admite oficialmente con 6 más que no cubre — chino tradicional, wu simplificado y tradicional, hokkien de Taiwán, y zhuang, Tâi-gí — en una sola lista.</p>
    <p>La traducción funciona nada más instalar, con el modelo gratuito de bilibili: no hace falta clave de API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <b>Español</b> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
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
- **Dos motores, un solo ajuste.** *Integrado* (por defecto) usa el punto de acceso gratuito del modelo oficial **Index-Translate-35B-A3B** de bilibili: nada que configurar. *API propia* mantiene el comportamiento anterior: apúntala a cualquier punto de acceso `/chat/completions` compatible con OpenAI, con tu propia URL base / clave / modelo. El resumen de vídeo por IA y la traducción por IA siguen teniendo puntos de acceso y ajustes **totalmente independientes**, reunidos en una sola página **«Funciones de IA»**.
- **Una sola lista de idiomas, para ambos motores.** La lista de idiomas de destino no se divide por motor: es la misma elijas el que elijas. Reúne los **151 idiomas** del modelo oficial de bilibili con **6 más que no cubre** — chino tradicional, wu simplificado y tradicional, hokkien de Taiwán, y zhuang, Tâi-gí. Las variantes regionales y de escritura se mantienen como **entradas separadas** en lugar de fusionarse: el árabe marroquí / egipcio / najdí / levantino son cada uno su propia opción, igual que el serbio, el uzbeko y el urdu en cirílico o en latino.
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
| Modelo | bilibili **Index-Translate-35B-A3B** | cualquiera compatible con OpenAI |
| Punto de acceso | `index-translate.bilibili.com/v1` | tu URL base |
| Clave de API | **no hace falta** | la tuya |
| Coste | gratuito | según tu proveedor |
| Peticiones | una cadena por petición | por lotes (≤ 16 por petición) |
| Idiomas adicionales | — | cualquier idioma que conozca tu modelo |

**Por qué una cadena por petición en el motor integrado.** Index-Translate es un modelo **especializado** en traducción, y la convención de llamada que documentan sus autores es una plantilla de un solo elemento («traduce el texto siguiente a X, devuelve solo la traducción»). Por eso PiliBabel envía una cadena por petición en este motor, en lugar del prompt por lotes con «lista numerada / array JSON» que usa para las API propias. El punto de acceso es gratuito, así que no hay nada que ganar apostando por una salida por lotes: es un intercambio deliberado de unas pocas peticiones más por muchas menos formas de fallar.

**Actualización desde la 0.3.x.** Tus ajustes de API propia —URL base, clave y modelo— se **dejan exactamente como los configuraste**. La selección de motor simplemente pasa al modelo integrado, así que en el primer arranque tras la actualización estarás con el modelo gratuito de bilibili; abre *Ajustes → IA → Funciones de IA → motor de traducción* y vuelve a *API propia* para regresar al instante a tu configuración.

## Cómo funciona la traducción de interfaz (técnico)

El repositorio **no tiene ninguna capa de recursos i18n / ARB**: los textos de la interfaz están escritos en chino directamente en el código. En lugar de reescribir cada widget, PiliBabel añade una fina capa de traducción por encima:

1. **Un envoltorio global de consulta.** `lib/services/ui_translate/` expone una función de nivel superior `uiTx(String src)`. Donde antes había `Text('中文')` ahora hay `Text(uiTx('中文'))`. Un **codemod con script** lo aplicó a todo el proyecto (`tool/ui_translate_*.py`): unos **223 archivos / 1650 cadenas**, quitando automáticamente la palabra clave `const` que dejaba de ser válida donde hacía falta (incluidos genéricos como `const X<T>(...)` y nombres con punto como `const Positioned.fill(...)`), y convirtiendo las declaraciones `static const` de listas y mapas en `static final`.
2. **Un núcleo `GetxService`** (`ui_translate_service.dart`):
   - una caché persistente **origen → traducción** (respaldada por GetStorage), de modo que cada cadena se traduce una vez y se reutiliza para siempre;
   - `tx()` lee primero un `RxInt revision` y luego decide: si está desactivado → devuelve el original; si el destino es el **chino simplificado (`zh-CN`)** → devuelve el original sin petición a la API (el contenido de bilibili es abrumadoramente chino simplificado). Cualquier otro destino —incluidos el chino tradicional, el cantonés, el wu y el minnan— pasa por el motor configurado; pertenecer a la familia china no basta para saltarse la traducción. Después: servir desde la caché o **encolar**;
   - las cadenas encoladas las procesa un **grupo de workers** con **aplicación incremental por bloque** (cada bloque devuelto incrementa `revision`, así que el texto se actualiza de forma progresiva), y los resultados se **persisten** (con limitación de frecuencia). El tamaño de lote y la concurrencia siguen al motor: **1 por petición** en el modelo integrado, **≤ 16 con ≤ 10 en vuelo** en tu propia API.
3. **Resolución del motor.** `TranslateProvider` (`builtin` / `custom`) determina qué URL, clave y modelo usa la capa de transporte; aparte de eso, ambos motores comparten una única ruta de código y una única lista de idiomas, así que cambiar de motor es un solo ajuste y **nunca un conjunto de funciones distinto**.
4. **El transporte** reutiliza el mismo canal **en streaming** ya probado que el resumen de vídeo por IA: `AiChatService.streamChat` → `{base}/chat/completions` con `stream: true` (compatible con pasarelas que solo admiten streaming), ampliado para que la traducción pueda usar sus **propios** `apiUrl` / `apiKey` / `model` y un indicador `enable_thinking`. El cambio es **retrocompatible**, así que el resumen de vídeo sigue funcionando igual.
5. **Las frases con marcadores** pasan por `uiTxP(template, args)`: una frase entera con marcadores `{0}`/`{1}` se traduce como una clave estable (el prompt pide al modelo que conserve los marcadores) y luego se sustituyen los valores, de modo que cadenas como `"共 {0} 条"` se traducen sin estropear las partes dinámicas.
6. **Tabla de idiomas** (`app_language.dart`): cada `AppLanguage` lleva un autónimo para mostrar, una cadena de prompt `toModel` que codifica convenciones de escritura y región, y un indicador de si el inventario oficial de bilibili la cubre. Las reglas de escritura (simplificado / tradicional) y las indicaciones de coherencia dialectal llegan al modelo **solo a través del prompt**, y después una pasada determinista de normalización en el cliente corrige los caracteres rebeldes.
7. **Los comentarios** pasan por `uiTxComment(text, id)`, manteniendo `@ / [emojis] / #tema# / enlace` como tokens intactos; los tramos de texto enriquecido con enlaces se traducen preservando el reconocimiento de enlaces, y un conjunto de identificadores por comentario gobierna el conmutador Original ⇄ Traducción.
8. **Danmaku** (`danmaku/view.dart`): cuando su interruptor está activado, un escucha de posición recorre `[posición de reproducción, posición de reproducción + 15 s]` segundo a segundo y precalienta `uiTx()` sobre el contenido de cada danmaku, de modo que los elementos llegan ya traducidos a la pantalla; al activarlo se vacía y se repinta el lienzo.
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

## Historial de cambios: 2.6.x → 3.10.13

- **2.6.x** — caché de audio (módulos separados de vídeo y audio, recuerda la última elección, entradas en la página de vídeo, la de solo audio y el reproductor de audio; se conserva el formato original; calidad seleccionable) y descarga al dispositivo (elemento de menú propio: primero vídeo/audio y luego la calidad; si no hay carpeta configurada se abre el selector del sistema).

- **3.0.x** — autorreparación de la red en el extranjero: estado por host con conmutación principal/respaldo, resolución DNS con caché, precalentamiento de conexiones, enfriamiento tras el control de riesgo (412), detección de región con elección manual, prueba de velocidad de CDN compartida con la capa de API.

- **3.1.0** — búfer de avance adaptado al bitrate de la pista de vídeo, además de correcciones del reproductor y del audio.

- **3.2.0** — base de red al estilo de la app oficial: huella de petición (buvid/fp/session_id/env), conmutación de hosts gRPC, interceptor de reintentos, límite de peticiones simultáneas por host, precarga del primer feed en arranque en frío, parámetros oficiales de eventos del feed, orden de candidatos CDN con respaldo en el extranjero; precarga de la segunda página del feed, cola acotada de precarga de portadas, precarga de URL de reproducción; audio y comentarios sobre la misma base.

- **3.3.0–3.3.3** — representación de dinámicas (P3) por gRPC y, después, correcciones: error de compilación en la duración del búfer de la página de audio y fallo de conversión de tipo en la precarga de comentarios que hacía que cada reintento fallara al instante.

- **3.3.4** — tarjetas de dinámica para publicaciones de pago, miniaplicaciones, colecciones de temas y suscripciones; corregida la ausencia total de portadas en la primera pantalla de inicio; sincronización con PiliNara (barra de estado, reanudación de descargas tras cerrar el proceso, actualización de media-kit, solución al vídeo en negro en Wayland, selección de calidad de audio al cachear); auditoría de traducción AI de todos los textos de interfaz añadidos desde 3.0.5; este historial.

- **3.3.x — la cola larga.** Renderizado de dinámicas (P3) por gRPC y tarjetas de dinámica para cargas, miniaplicaciones, conjuntos de temas y suscripciones; corregida la portada de la pantalla de inicio que se quedaba sin carátulas; una sincronización con PiliNara (barra de estado negra, reanudación de descargas tras matar el proceso, actualización de media-kit, solución al vídeo en negro en Wayland); y una pasada final que rehízo el flujo de imágenes para conectarse en directo (arregla a la vez «las carátulas necesitan deslizar para actualizarse» y una caída general de datos), puso las peticiones de datos en conexión directa por defecto, llevó audio y vídeo por un proxy segmentado multiconexión, limitó la espera al buscar a 600 ms y restauró el comportamiento de «mostrar título completo» en cada pantalla.

- **3.4.0 — la auditoría.** El analizador queda en **0 errores / 0 advertencias**, los 44 README de idiomas reciben una nota sobre la traducción por IA, y la lista de tareas pendientes y las diferencias de comportamiento conocidas frente a la app oficial quedan escritas en `docs/`.

- **3.5.0–3.10.13 — terminología, traducción, subtítulos, pulido y correcciones del reproductor.** El glosario creció a **18 tablas en cinco idiomas** (12 juegos más hololive, NIJISANJI y THE iDOLM@STER, Silver Palace, Petit Planet and Honkai: Nexus Anima, más de 19.800 términos) y aprendió a resolver nombres cortos, cada fragmento de un nombre compuesto y términos dentro de una frase, con un interruptor por tabla. Además: la pista oficial de doblaje con IA sigue el idioma de la interfaz, las búsquedas en tendencia se traducen y ocupan dos líneas, el diálogo de actualización se lee como texto plano en lugar de Markdown en crudo y se traduce primero, así que nunca se abre en chino, comprobación automática de actualizaciones del glosario y el tirón que aparecía con la traducción por IA activada ha desaparecido. El fallo introducido en 3.6.3 (activar la traducción por IA podía dejar las páginas en blanco y cerrar la app) queda corregido en 3.6.4. En 3.6.5 un término incrustado ya no impide traducir el resto del párrafo, la pantalla del glosario sigue el tema de la app, las tablas vienen activadas y la versión que declara la app coincide con su etiqueta de publicación. La 3.6.6 corrige que fragmentos del apellido se expandieran al nombre completo, hace que la pantalla del glosario vuelva a seguir el tema (con interruptores que funcionan) y deja que los nombres oficiales prevalezcan sobre cachés obsoletos; la 3.6.7 corrige el contador atascado en 14/15 con todo activado y las cifras mostradas de tres tablas (Reverse: 1999 no incluía ninguna entrada). La 3.6.8 añade traducción automática de subtítulos: los subtítulos en chino se traducen en bloques con contexto, con búfer en tiempo real, gestión por pista, un diccionario vietnamita sin conexión y enrutado opcional por proxy (aportado por [saukhoai](https://github.com/saukhoai) mediante [PR #2](https://github.com/SiqYin/PiliBabel/pull/2)). La 3.6.9 ajusta el tamaño del botón de subtítulos, añade la configuración automática del primer inicio con detección del idioma del sistema, traduce la información de segmentos de la barra del reproductor, hace que la pista de audio siga el cambio de idioma y corrige los mensajes de acción sin traducir. La 3.7.0 añade el distintivo HiRes en la barra del reproductor, corrige los fallos de búsqueda y reentrada del reproductor de audio, detecta automáticamente la pérdida de la pista de audio y la recupera sin pérdidas, y corrige el parpadeo de la barra de progreso al buscar. La 3.7.1 convierte el botón de subtítulos de la portada en un icono simple del mismo tamaño que el de traducir la portada y lo coloca justo encima, explica ambos botones una vez en el primer arranque, empieza a pretraducir los subtítulos en cuanto se abre un vídeo y deja de tratar «sin subtítulos / sin sesión» como un fallo. La 3.7.2 corrige el fallo que impedía terminar cualquier traducción de subtítulos: en vez de rechazar cada línea idéntica al original, ahora se revisa el bloque completo (con exención para las lenguas chinas), la petición por lotes vuelve a la traducción línea por línea si falla, se descartan las marcas de tiempo inválidas, una tarea estancada se detiene indicando la causa real, y tanto el éxito como el error se avisan; también se traduce «sin sesión». La 3.7.3 audita toda la cadena de subtítulos: los animes comparten ahora una misma clave de identidad entre la tarea en segundo plano y el reproductor, así que una traducción terminada se encuentra de verdad y «eliminar traducción» borra de verdad; pulsar dos veces ya no convierte un éxito en un fallo; las pistas descargadas llevan el código completo del idioma destino, de modo que alternar entre chino simplificado, tradicional, cantonés y wu ya no monta la escritura equivocada; las señales desordenadas se ordenan antes de limpiarlas, una pista vacía ya no cuenta como descarga correcta, el japonés y el coreano dejan de juzgarse como no traducidos, el estado de varias partes se agrega en vez de sobrescribirse y todos los avisos de los subtítulos se precalientan. 3.7.4 corrige el botón de caché de subtítulos que podía girar para siempre: los procesos por lotes siempre terminan (una parte sin subtítulos ya no frena todo el conjunto), un mismo episodio abierto desde distintas entradas ya no se traduce dos veces ni se pierde, los avisos de éxito y fallo siempre llegan, los nombres de pista en vietnamita ya no parpadean en chino primero, la descarga de subtítulos también prueba la dirección v2, y una traducción dañada nunca se copia a los vídeos sin conexión. 3.7.5 hace que la traducción de danmaku funcione de verdad: los segmentos completos se pretraducen por lotes para que los comentarios lleguen ya traducidos a pantalla; la cola de traducción ya no deja morir de hambre a los títulos recién actualizados tras los textos precargados; el anillo de progreso del botón de portada se convierte en una marca de en cuanto se llena y se lee mejor durante la carga; las pistas antiguas con solo etiqueta de idioma se recuperan en vez de retraducirse; y el archivo de release-notes vuelve a estar completo. 3.7.6 unifica los anillos de progreso de los dos botones de portada: ambos usan ahora el mismo anillo de 17 píxeles con progreso determinado, que se llena en sentido horario desde cero en vez de girar sin fin; además se corrigió el fallo por el que los lotes (colección / multiparte) chocaban con la clave de estado de la parte seleccionada: esa parte ya empieza a traducirse y el lote puede terminar. 3.7.7 convierte los botones de portada en una columna de tres — danmaku, subtítulos y traducción de portada: cada botón está pequeño en reposo, crece al cargar y vuelve a pequeño con una marca verde al terminar, y la columna se aparta suavemente cuando uno crece; el anillo de portada muestra el progreso real de descarga; la pretraducción de danmaku tiene su propio botón que obtiene todos los segmentos y los traduce por lotes; y los nombres de uploader usan siempre la forma larga del glosario mientras títulos y comentarios mantienen la corta — スターレイル también gana su forma corta independiente スタレ. 3.7.8 sigue en racha: la introducción inicial explica ahora los tres botones de portada (danmaku, subtítulos y traducción); abrir un vídeo inicia automáticamente la pretraducción de danmaku junto con la de subtítulos; la pretraducción de danmaku pasa al mismo grupo de workers simultáneos que los subtítulos, con la misma rapidez; y las solicitudes de visión de portada se serializan en el orden de clic con reintentos automáticos ante errores de pasarela — pulsar varias portadas seguidas ya no rompe las primeras y los 504 se recuperan solos. 3.7.9 añade el espejo de interfaz de derecha a izquierda: cuando el idioma de la interfaz se escribe de derecha a izquierda (árabe, hebreo, uigur y otras variantes con escritura árabe/hebrea), la navegación, listas, alineación y márgenes se reflejan automáticamente; las imágenes y el video nunca se voltean — la línea de tiempo del reproductor sigue de izquierda a derecha. La columna de botones de traducción de portada y las insignias también cambian de lado según el sentido de lectura. 3.7.10 añade el espejo de interfaz de derecha a izquierda: cuando el idioma de la interfaz se escribe de derecha a izquierda (árabe, hebreo, uigur y otras variantes con escritura árabe/hebrea), la navegación, listas, alineación y márgenes se reflejan automáticamente; las imágenes y el video nunca se voltean — la línea de tiempo del reproductor sigue de izquierda a derecha. La columna de botones de traducción de portada y las insignias también cambian de lado según el sentido de lectura. 3.7.11 coloca los tres botones de portada en horizontal en lugar de vertical — traducción de portada anclada en la esquina, luego subtítulos, luego danmaku — con la misma animación de crecer/restaurar y el ajuste de empuje moviéndose ahora a lo largo de la fila; el espejo RTL sigue el sentido de lectura. 3.7.12 añade cancelar/deshacer a los tres botones de portada: tocar un botón mientras carga detiene la tarea, borra todo lo que haya guardado en caché y lo devuelve al reposo; uno terminado (marca verde) también puede revocarse y limpiarse su caché — incluso un trabajo completado siempre puede deshacerse. 3.7.12→3.8.0: los danmaku cambian a su traducción en el sitio: si la traducción no estaba lista al aparecer, el texto cambia automáticamente cuando llega, sin reiniciar la reproducción. Los tres botones de portada pasan a fila horizontal (portada, subtítulos, danmaku), la intro inicial los describe de izquierda a derecha, y el renderizador canvas_danmaku se incorporó al repositorio para permitir el intercambio en sitio. 3.7.12→3.8.1 cierra la era 3.7: subtítulos reforzados de principio a fin, danmaku pretraducidos con cambio en el sitio, visión de portada con cancelar/deshacer, espejo RTL con transición de volteo suave — y todos los idiomas ahora se encuentran por autónimo o nombre en inglés (incluido el uigur). 3.8.2 hace seguro el cambio de dirección y fluida la búsqueda: la transición de volteo al activar el espejo ya no deja la pantalla en negro — la vista gira hasta el canto, cambia de sentido en el sitio y vuelve a desplegarse; se sustituyó el enfoque anterior que montaba el navegador por duplicado. El selector de idiomas además elimina caracteres de control invisibles del texto pegado, adapta la dirección del campo de búsqueda a lo escrito y actualiza los resultados en tiempo real — sin pulsar Enter. 3.8.3 recupera el icono de marca donde se había quedado en blanco: el avatar de «todos los creadores» de las dinámicas y el logo del panel de guardado muestran de nuevo el logo real a todo color, en lugar del disco monocromo que quedó al sustituir el antiguo arte en contorno por el degradado de página completa. 3.8.4 incorpora el refuerzo aportado por saukhoai: la espera de una ruta de proxy de traducción ahora expira tras 60 segundos y los que abandonaron ya no pueden robar un hueco liberado; un nuevo interruptor (activado por defecto) decide si la reproducción puede pausarse cuando el búfer de subtítulos en tiempo real se queda corto, y la reproducción siempre se reanuda cuando un trabajo de subtítulos se rinde; once etiquetas fijas más tienen traducción vietnamita sin conexión. 3.8.5 inicia la traducción de subtítulos desde el instante en que realmente empieza la reproducción: reanudar un vídeo largo ya no obliga a traducir todo lo anterior, y empezar en 0:00 sigue igual. 3.8.6 hace que la insignia HiRes de la barra del reproductor aparezca por fin de verdad: hasta ahora leía un campo normal dentro de un bloque reactivo, algo que GetX rechaza de plano, así que nunca se había renderizado desde 3.7.0; ahora se sitúa a la izquierda de la información de segmentos, se oculta cuando el vídeo no tiene pista HiRes, se ilumina mientras suena HiRes y puede pulsarse para alternar entre HiRes y la mejor pista no HiRes. 3.8.7 — Tâi-gí. 3.8.8 arregla el campo de búsqueda de idiomas: la lista ahora se filtra mientras escribes, sin pulsar Enter; además añade dos interruptores para la traducción automática de subtítulos y danmaku al abrir un vídeo (ambos activados por defecto). 3.8.9 completa los dos interruptores de traducción automática (al desactivarlos se detienen realmente todas las traducciones automáticas de subtítulos y danmaku), separa las cachés de traducción por idioma y acelera la traducción de danmaku. (3.8.10, 3.8.11, 3.8.12) (3.8.10, 3.8.11, 3.8.12, 3.8.13) En 3.8.12 / 3.8.13 / 3.8.14 / 3.9.0 / 3.9.1 se portaron funciones de PiliNara: búsqueda por `#tag`, ocultar etiquetas de la barra lateral, volumen con la rueda, número av, segmentos jumpscare, retroceso continuo, rotación de vídeo, transparencia del SuperChat, cancelar el chat de IA y panel de secciones. **3.9.2 / 3.9.3** amplía el glosario integrado de 11.742 a 19.482 entradas (Genshin 5.788, Star Rail 2.823, ZZZ 1.815, Wuthering Waves 1.443), añade los nombres de los juegos a las 15 tablas (异环 pasa a ser NTE en japonés) y da a cada tabla nueva una forma completa y una abreviada. 3.9.4 hace que el icono de descarga del reproductor de audio cumpla lo que promete: antes abría la caché interna, que escribe en el almacenamiento de la app, donde no aparece nada en tus carpetas. Ahora guarda el audio en la carpeta de descargas que elijas, y la entrada de caché sigue en el menú ⋮, ambas con un subtítulo que indica dónde queda el archivo. 3.9.5 hace que todos los cuadros de búsqueda acepten indistintamente chino simplificado y tradicional: las palabras clave se buscan automáticamente en ambas grafías y se combinan los resultados (incluidas las formas sustitutas para caracteres con varios candidatos como 發/髮 y 幹/乾). Los cuadros que aún se saltaban la traducción IA de palabras clave — directo, espacio del UP, comentarios, temas, menciones @, lista de descargas, ajustes, lista de vídeos musicales — quedan conectados al mismo flujo. 3.9.6 hace que todos los cuadros de búsqueda fuera de la pantalla de inicio muestren resultados mientras escribes (antirrebote de 200 ms, sin pulsar Enter) — historial, favoritos, ver más tarde, seguidos, lista de descargas, directo, espacio del UP, comentarios, temas y menciones @. La barra de segmentos bajo el vídeo ahora ajusta los títulos largos a un máximo de 3 líneas dentro de su propio segmento (con puntos suspensivos si no cabe); el tamaño de letra es fijo y la barra adapta su altura en lugar de encoger el texto hasta volverlo ilegible. 3.9.7 añade bajo el selector de idioma un interruptor «seguir el idioma del sistema / fijar mi elección»: por defecto, la aplicación sigue ahora el idioma del sistema en cada inicio — si difiere, una animación guiada desplaza hasta el campo, abre la lista y cambia automáticamente (lo que toques tú en ese plazo manda); al volver a «seguir» se alinea al instante. En «fijar» no hay cambio automático. El tutorial exclusivo de la primera instalación desaparece, unificado en este flujo. 3.9.8 corrige los dos fallos de ajustes de fuente que reportó @masktao (#5, #6) — ¡gracias por reportarlos! En el diseño de dos columnas de ventanas anchas, la página de fuente carecía por completo de botones Restablecer/Aplicar y los cambios se deshacían en silencio tras reiniciar — la misma pareja ahora vive al pie de la página incrustada (y Aplicar ya no cierra toda la página de ajustes); la búsqueda de ajustes indexa por fin las entradas de nivel página (fuente, traducción IA, tema, WebDAV, Acerca de) que faltaban del todo. 3.9.9 hace que la página de solo audio sea independiente del vídeo: obtiene su propio flujo y reproduce en cuanto el audio está listo, mientras que la petición de flujo pendiente, las tareas de subtítulos y el reproductor atascado del lado del vídeo se descartan al entrar, así que un vídeo que no carga ya no arrastra al audio. Si una línea no responde se prueba la siguiente dirección candidata y luego se vuelve a pedir el flujo, mostrando «Cargando audio» en lugar de dos 00:00 congelados. 3.9.10 amplía el tiempo del reproductor, fijado en 10, hasta 12 y hace que siga el ajuste «Ajustes → Fuente → Tamaño de fuente» (antes cambiarlo no tenía efecto). También devuelve el arrastre a las ventanas sin barra de título: una franja transparente en la parte superior mueve la ventana (doble clic para maximizar/restaurar) y, en pantalla completa integrada o en PiP de escritorio, se puede arrastrar la propia imagen. Gracias a @masktao por el reporte (#7, #8). 3.10.0 sincroniza muchas funciones del upstream PiliPlus 2.2.1 / PiliNara: interruptor de filtro de danmaku con aviso de pausa, densidad de danmaku en vídeos en caché, filtrado por palabra clave del nombre de comentaristas, listas de artículos invertidas, comentarios en hilo, normalización de volumen sin conexión, trace de visualización en directo y página de gestión de medallas de fan con colocación automática. También corrige la cola de descargas tras cambiar de calidad, la obtención de buvid anónimo, los fallos con flujos DASH vacíos, la navegación de artículos/dinámicas y la falta de datos de volumen en las entradas de descarga. 3.10.1 añade un editor de diseño del reproductor a pantalla completa (arrastrar controles entre cabecera/acciones/inferior/izquierda/derecha, ocultarlos y restaurarlos por orientación), un ratio de paneles arrastrable en la página de vídeo con la entrada «Ratio de página», corrige el área segura y la vista previa del editor en vertical, retrasa la pantalla completa de macOS al doble clic confirmado y sincroniza la UI del panel de descargas y los remates de dynamic fold_action desde el upstream. 3.10.2 corrige la traducción de la interfaz en «Inicio → Mensajes → Me gusta recibidos»: las cabeceras Recientes/Todos, «le gustó mi danmaku/comentario/vídeo», el nombre del usuario que dio like, el contenido de mis comentarios/danmakus y el título del vídeo, además de los textos de «Detalles del me gusta», ahora se traducen. 3.10.3 completa la sincronización upstream: comentarios en hilo completos con sangría, plegar/desplegar y lista de comentarios plegable, contenido de artículo invertido, nuevos campos proto (ReplyInfo/HotReplyInfo/HotspotCard/FoldCard), navegación de artículos unificada, retroceso ESC de main con maybePop, tarjeta de gestión del filtro de danmaku en ajustes de directo, servicio start/stop del trace en directo y migración live_dm_block → live_info_by_user. 3.10.4 divide el controlador de la sala de directo en once módulos mixin (refactorización estructural sin cambio de comportamiento, ~1330→554 líneas) y conecta los nuevos textos de interfaz con el pipeline de traducción por IA. 3.10.5 añade un control de «número de danmaku» al diseño del reproductor a pantalla completa, que muestra el número de danmaku de la parte actual en el encabezado. 3.10.6 corrige el ajuste de velocidad de reproducción que no podía modificarse más de una vez, y la lista de CDN donde todas las pruebas de velocidad fallaban y el CDN elegido se ignoraba en la reproducción bajo demanda (tirones). Gracias a @masktao por el reporte. 3.10.7 limita las tarjetas de recomendación del inicio a dos líneas de título y compacta el diseño, igual que en la web. Gracias a @masktao por el reporte. 3.10.8 restaura la barra lateral de videos relacionados en una sola columna y corrige la opción «mostrar título completo» (dos líneas por defecto, completo al activar). Gracias a @masktao por el reporte. 3.10.9 añade un botón «cerrar ventana» en la parte inferior de la barra de navegación izquierda cuando se oculta la barra de título del sistema. Gracias a @masktao por la sugerencia. 3.10.10 renombra el archivo de copia de ajustes a pilibabel_settings (ya no piliplus) y mantiene la restauración de copias antiguas. Gracias a @masktao por el reporte. 3.10.11 establece el valor predeterminado de «mostrar título completo» según el idioma destino: chino (simplificado/tradicional), cantonés, wu (simplificado/tradicional) y hokkien taiwanés desactivados (máx. dos líneas), otros idiomas (incl. Tâi-gí) activados; el botón siempre se puede cambiar manualmente. Gracias a @masktao por el reporte. 3.10.12 corrige que la traducción se detenga tras cambiar el idioma destino de la traducción IA (antes solo se recuperaba reiniciando) y añade tres glosarios vacíos: Silver Palace, Petit Planet, Honkai: Nexus Anima. 3.10.13 actualiza las 18 tablas del glosario a las últimas versiones de los juegos (Star Rail 4.7, ZZZ 3.3, Arknights 2.7.91, Genshin con los datos de HoYoWiki recargados, Wuthering Waves hasta 4.0) — 19.482 → 19.876 entradas — y rellena las tres tablas que iban vacías: Silver Palace (21), Petit Planet (25) y Honkai: Nexus Anima (105).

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
