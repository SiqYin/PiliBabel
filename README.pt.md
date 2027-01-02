> **Declaração:** distribuir os pacotes de instalação do PiliBabel sem autorização constitui uma infração. Baixe apenas pelo canal oficial [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases). Declaração completa: [STATEMENT.md](STATEMENT.md).

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>Logótipo: uma Torre de Babel em espiral abstrata e vanguardista — cinco crescentes brancos afiados que se elevam em ritmo, simbolizando diversas línguas convergindo além das barreiras.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>Um cliente de terceiros para a bilibili com tradução por IA.</b></p>
    <p>Babel — derrubando a barreira do idioma, para que todos possam aproveitar a bilibili no seu próprio idioma.</p>
    <p>Une o inventário oficial de 151 idiomas da bilibili com mais 7 que ele não cobre - chinês tradicional, wu simplificado e tradicional, hokkien de Taiwan, e zhuang, Tâi-gí.</p>
    <p>A tradução funciona logo de cara no modelo gratuito da própria bilibili — não é necessária chave de API.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <a href="README.ko.md">한국어</a> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <b>Português</b> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="Início" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="Dinâmicas" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="Meu perfil" />
</div>

<br/>

> **Aviso legal.** O PiliBabel é um cliente **não oficial, de código aberto e de terceiros**. Ele **não é afiliado, endossado nem patrocinado** pela bilibili / bilibili Inc. Todas as APIs são coletadas de endpoints públicos oficiais; **nenhum conteúdo pago é desbloqueado ou crackeado**. Por favor, leia as seções completas de [Aviso legal](#aviso-legal) e [Licença](#licença).

## O que é o PiliBabel?

O PiliBabel é um **fork de terceiros e independente, construído sobre o [PiliNara](https://github.com/Starfallan/PiliNara)**, e herda tudo o que o PiliNara herda:

```
bilibili (API pública oficial)
        ▲
   PiliPala / PiliPalaX        — o projeto original
        ▲
   PiliPlus                    — fork ativo
        ▲
   PiliNara                    — fork do PiliPlus (ajustes pessoais)
        ▲
   PiliBabel  ← você está aqui — fork do PiliNara
```

O PiliBabel mantém **todos os recursos do PiliNara / PiliPlus** (veja o [registro de recursos herdados](#registro-de-recursos-herdados-do-pilinara--piliplus) perto do final) e adiciona **duas capacidades de destaque que os clientes upstream não têm**:

> **Tradução de interface e conteúdo por IA** — o aplicativo inteiro (rótulos da interface, títulos de vídeos, nomes de UP, comentários, dinâmicas, feed e até danmaku ao vivo, os comentários flutuantes que atravessam a tela) é renderizado no idioma que **você** escolher.

E desde a versão 1.0 ele faz isso **pronto para uso**: o modelo de tradução vem **embutido**. A bilibili abriu o código da sua própria família de modelos de tradução, a [Index-Translate](https://github.com/bilibili/Index-Translate), e a serve de um endpoint público gratuito. O PiliBabel já vem apontado para ela, então a tradução funciona no momento em que você instala o aplicativo — sem cadastro, sem chave, sem cobrança. Se você preferir usar o seu próprio modelo, o caminho da API própria continua lá, a um toque de distância.

> **Áudio no fone de ouvido que realmente fica em sincronia** — com fones Bluetooth ou com fio, o som não fica mais atrás da imagem. O aplicativo oficial acerta nisso; PiliNara e PiliPlus, não, como vêm de fábrica. O PiliBabel agora pede ao mpv o **AudioTrack** primeiro, que *mede* a latência da saída de áudio do mesmo jeito que o cliente oficial, em vez do **OpenSL ES**, que apenas a *estima*.

## Principais recursos

- **Áudio do fone em sincronia.** O player agora usa por padrão o backend **AudioTrack** do mpv (ordem `audiotrack,aaudio,opensles`) em vez do **OpenSL ES**. O AudioTrack informa uma latência de saída *medida* — ele lê a contagem de quadros reproduzidos e o timestamp de apresentação do dispositivo — que é exatamente como o aplicativo oficial da bilibili e o próprio `MediaSync` do Android mantêm imagem e som juntos. O OpenSL ES apenas a *estima*, então em fones Bluetooth o relógio do áudio derivava e a imagem era exibida adiantada. Em testes, o atraso praticamente desapareceu. Reordene quando quiser em Configurações → Vídeo → Dispositivo de saída de áudio.

- **Tradução por IA, em todos os lugares.** Abas de navegação, cards de vídeo, páginas de detalhe, comentários, dinâmicas e as telas Meu / Favoritos / Histórico / Mensagens / Busca — uma varredura global cobre **~1.650+ textos de interface**, além de conteúdo dinâmico (títulos, nomes de autores, contagens de ações).
- **Dois motores, um interruptor.** *Integrado* (padrão) usa o endpoint gratuito oficial **Index-Translate** da bilibili (níveis `Auto / 2B / 9B / 35B`; `Auto` direciona a UI ao vivo para o rápido `Index-Translate-2B` com disjuntor e resgate `2B` imediato). *API própria* aceita qualquer endpoint compatível com OpenAI `/chat/completions`, mantendo resumo e tradução **totalmente independentes**.
- **Uma só lista de idiomas para os dois motores.** A lista de idiomas de destino não é dividida por motor — a mesma lista é oferecida qualquer que seja o motor escolhido. Ela une os **151 idiomas** do modelo oficial da bilibili com **mais 7 que ele não cobre** — chinês tradicional, wu simplificado e tradicional, hokkien de Taiwan, e zhuang, Tâi-gí. Variantes regionais e de escrita são mantidas como **entradas separadas** em vez de fundidas — árabe marroquino / egípcio / najdi / levantino são cada um uma escolha própria, assim como sérvio, uzbeque e urdu cirílico versus latino.
- **Honestidade sobre a cobertura.** Os idiomas dentro do inventário oficial são cobertos pelo modelo da bilibili. Os poucos fora dele — chinês tradicional, wu simplificado e tradicional, hokkien de Taiwan e zhuang, Tâi-gí — continuam aparecendo na lista, marcados como tal, para que você saiba de imediato que um resultado melhor pode exigir o seu próprio modelo.
- **Traduz uma vez, e fica fixo.** Cada texto de origem é traduzido **exatamente uma vez**; o resultado é persistido localmente e **nunca é traduzido de novo** quando você reabre uma tela — o mesmo princípio do cliente oficial, para traduções estáveis e previsíveis.
- **Alternância por comentário entre Original ⇄ Tradução** (um pequeno ícone, não uma palavra em chinês). `@menções / [emoji] / #tópicos# / links` são preservados como tokens, e **comentários com hyperlinks ainda são traduzidos mantendo o link clicável**.
- **Tradução de danmaku (弹幕)** — uma alternância independente na fileira de controles do canto superior direito do player, **desligada por padrão** e protegida por uma confirmação cujo próprio texto é traduzido. Uma vez ativada, os danmaku à frente do ponto de reprodução são pré-traduzidos em **lotes de ~15 segundos** (pular para o meio é tratado corretamente, não a partir do início), então a tradução normalmente fica pronta na hora em que o comentário rola para a tela.
- **Interruptor do modo de raciocínio** (`enable_thinking`) para qualidade versus velocidade, além dos botões de **"testar tradução"** e **limpar cache** nas configurações.
- **Troca de idioma rápida**: requisições em lote com concorrência limitada sobre um cache persistente; trocar de idioma força a reconstrução da tela atual uma única vez, para você não ficar olhando para um texto não traduzido. Desligar a tradução por IA reverte toda a interface para o texto original e não emite requisição nenhuma.
- **Boas-vindas na primeira execução.** Na primeira vez que você abrir o aplicativo, um diálogo em inglês oferece ativar a tradução. Aceitar ativa a tradução, seleciona o modelo integrado, abre a página de configurações de IA e pergunta imediatamente qual idioma você quer — então um novo usuário vai da instalação ao aplicativo traduzido em dois toques.
- **Reprodução que funciona no mundo inteiro.** O PiliBabel seleciona o ponto de borda internacional (global **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`) que o `playurl` com roteamento geográfico da bilibili já oferece, em vez de prender você a um nó do continente (Aliyun/Shenzhen) — assim, usuários fora da China continental não travam mais ("o áudio continua tocando, o vídeo congela"). Você ainda pode fixar um CDN manualmente nas Configurações.
- **Uma página "Tema e cor", estilo Material You.** Claro / escuro / seguir o sistema são escolhidos entre **três cards de pré-visualização ao vivo** — cada um renderiza uma miniatura da interface real nas cores exatas que aquele modo aplicaria (o card "seguir o sistema" é dividido na diagonal, claro sobre escuro). Abaixo deles: **cor dinâmica** (extraída do papel de parede do sistema, onde o aparelho suporta), **escuro de alto contraste** (superfícies em preto absoluto, mais suave para os olhos à noite) e **player sempre escuro**. A metade de cores mantém a paleta completa do FlexScheme — **19 cores-base** mais um **"estilo de paleta"** separado que decide como cada cor de contêiner é derivada da cor-base, independentemente de qual cor-base você escolher.
- **A LXGW WenKai acompanha o aplicativo.** A fonte **LXGW WenKai (霞鹜文楷)** vem **embutida e definida como padrão** — uma fonte chinesa acolhedora e altamente legível, que você tem no momento em que instala, em vez de sair procurando uma num seletor. Ela se aplica a toda a interface *e* aos danmaku. Você ainda pode voltar à fonte do sistema, escolher qualquer fonte de sistema instalada ou importar a sua própria `.ttf` / `.otf` / `.ttc`; uma fonte que você tinha escolhido explicitamente antes é preservada na atualização. Peso e tamanho continuam ajustáveis como antes.

## Cache de áudio offline e download para pasta local (exclusivo do PiliBabel)

Duas capacidades que o PiliNara / PiliPlus upstream não têm — ambas voltadas para você realmente possuir a sua mídia offline.

### Cache de áudio (cache offline somente de áudio)

- **A faixa, não o vídeo.** Uma entrada *Cache de áudio* fica logo abaixo de *Cache de vídeo* no menu da página do vídeo, além de um botão dedicado de cache de áudio na barra superior da página de vídeo para ouvir.
- **Escolha o nível de qualidade.** Hi-Res sem perdas, Dolby Atmos, 192K, 132K ou 64K — a mesma lista predefinida que o seletor de qualidade de vídeo usa.
- **Contêiner original, sem transcodificação.** O arquivo é gravado exatamente como o CDN o entrega: `m4a`, `mp3`, `flac`, `wav`, `aac` ou `ogg`.
- **Módulo próprio.** A página de cache é dividida em *Vídeos em cache* / *Áudios em cache* e lembra em qual módulo você estava da última vez.
- Tocar em um item de áudio em cache abre o player de áudio imediatamente; itens são excluídos um a um ou em massa.

### Download para pasta local

- **Entrada de menu própria.** *Download para pasta local* é uma entrada separada no menu da página do vídeo, logo abaixo de *Cache de áudio* — fazer cache dentro do aplicativo e salvar em uma pasta são duas ações diferentes.
- **Baixar vídeo ou baixar áudio.** A entrada primeiro pergunta qual dos dois, depois pergunta o nível de qualidade (seletor de qualidade de vídeo / de áudio).
- **Sua pasta, suas regras.** Escolha qualquer pasta pelo gerenciador de arquivos do sistema (Configurações → *Download para pasta local*) e altere-a ou limpe-a quando quiser. Se você ainda não tiver escolhido nenhuma, o seletor de pasta abre na hora.
- **Arquivos reproduzíveis diretamente.** O vídeo é baixado como um único fluxo já muxado (`fnval=1`), então o que chega ao disco é um MP4 comum que você pode entregar a qualquer player — sem fluxos paralelos para costurar.
- **O áudio mantém o formato original** — sem transcodificação, exatamente como o cache dentro do aplicativo.
- Os arquivos recebem o nome do título do vídeo e nunca sobrescrevem um download existente.

## Os dois motores de tradução

| | Integrado (padrão) | API própria |
|---|---|---|
| Modelo | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | qualquer modelo compatível com OpenAI |
| Endpoint | `index-translate.bilibili.com/v1` | a sua URL base |
| Chave de API | **não necessária** | a sua |
| Custo | gratuito | o que o seu provedor cobrar |
| Requisições | microlotes JSON (6 visíveis / 8 pré-carga) + fallback 4× | em lote (≤ 16 por requisição) |
| Idiomas extras | — | qualquer idioma que o seu modelo conheça |

**Microlotes JSON no motor integrado.** O PiliBabel envia pequenos microlotes JSON (6 textos visíveis / 8 de pré-carga por requisição), reduzindo ~6–8× as viagens HTTP. Se o formato falhar, apenas os itens inválidos são retraduzidos com fallback automático de 4 chamadas unitárias concorrentes.

**Atualizando do 0.3.x.** As suas configurações de API própria — URL base, chave e modelo — são **mantidas exatamente como você as configurou**. A seleção de motor simplesmente passa a padrão no modelo integrado, então na primeira execução após a atualização você estará no modelo gratuito da bilibili; abra *Configurações → IA → Recursos de IA → motor de tradução* e volte para *API própria* para retornar instantaneamente à sua configuração anterior.

## Como a tradução da interface por IA funciona (técnico)

O repositório **não tem camada de recursos de i18n / ARB** — os textos da interface são chinês fixado no código. Em vez de reescrever cada widget, o PiliBabel adiciona uma camada fina de tradução por cima:

1. **Um wrapper global de consulta.** `lib/services/ui_translate/` expõe um `uiTx(String src)` de nível superior. O texto de widget que antes era `Text('中文')` passa a ser `Text(uiTx('中文'))`. Um **codemod** roteirizado aplicou isso pelo projeto inteiro (`tool/ui_translate_*.py`) — cerca de **223 arquivos / ~1.650+ textos** — descartando automaticamente a palavra-chave `const` agora inválida onde fosse necessário (incluindo genéricos como `const X<T>(...)` e nomes pontilhados como `const Positioned.fill(...)`, e convertendo declarações de lista/mapa `static const` em `static final`).
2. **Um núcleo `GetxService`** (`ui_translate_service.dart`):
   - um cache persistente **origem → tradução** (sobre GetStorage), de modo que cada texto é traduzido uma vez e reutilizado para sempre;
   - `tx()` lê primeiro um `RxInt revision` e então decide: se desativado → devolve o original; se o destino for **chinês simplificado (`zh-CN`)**, devolve o original sem requisição à API (o conteúdo de origem da bilibili é esmagadoramente chinês simplificado). Qualquer outro destino — incluindo chinês tradicional, cantonês, wu/xangainês e hokkien/min nan — passa pelo motor configurado; só pertencer à família chinesa não pula a tradução. Em seguida, serve do cache ou **enfileira**;
   - os textos na fila são atendidos por um **pool contínuo de workers** em 4 filas LIFO limitadas (`urgent` ↔ visíveis máx. 96 > apelidos máx. 96 > pré-carga máx. 300, limite de 3 workers), com throttle periódico de `250ms` e persistência `4s` por dirty flag + flush em segundo plano. Tamanhos: **6 / 8** integrado, **≤ 16 (≤ 10 simultâneos)** na API própria.
3. **Resolução do motor.** `TranslateProvider` (`builtin` / `custom`) decide qual URL, chave e modelo o transporte usa; fora isso, os dois motores compartilham um único caminho de código e uma única lista de idiomas, então trocar de motor é uma única configuração e nunca um conjunto de recursos diferente.
4. **O transporte** reutiliza o mesmo canal de **streaming** já verificado do resumo de vídeo por IA — `AiChatService.streamChat` → `{base}/chat/completions` com `stream: true` (compatível com gateways que só suportam streaming) — estendido para que a tradução possa usar `apiUrl` / `apiKey` / `model` **próprios** e uma flag `enable_thinking`. A mudança é **retrocompatível**, então o resumo de vídeo continua funcionando sem alterações.
5. **Frases interpoladas** usam `uiTxP(template, args)`: uma frase inteira com marcadores `{0}`/`{1}` é traduzida como uma chave estável (o prompt pede ao modelo que mantenha os marcadores) e, então, os valores são substituídos de volta — assim, textos no estilo `"共 {0} 条"` são traduzidos sem mutilar as partes dinâmicas.
6. **Tabela de idiomas** (`app_language.dart`): cada `AppLanguage` carrega um autônimo de exibição, um texto de prompt `toModel` que codifica convenções de escrita/região e uma flag indicando se o inventário oficial da bilibili o cobre. As regras de escrita (simplificado versus tradicional, e as instruções de consistência de dialeto) chegam ao modelo apenas pelo prompt, e uma passada de normalização determinística no cliente corrige depois os glifos desviantes.
7. **Comentários** passam por `uiTxComment(text, id)`, mantendo `@ / [emoji] / #tópico# / link` como tokens intactos; spans de rich text que carregam links são traduzidos com o reconhecedor de links preservado, e um conjunto de ids por comentário comanda a alternância Original ⇄ Tradução.
8. **Danmaku** (`danmaku/view.dart`): quando ativado, o pré-carregamento percorre `[cursor, cursor + 15s]` em passos de `3s` com varredura de buckets de `100ms` em um pool HTTP isolado (`6` conexões, semáforo); o danmaku ao vivo consulta apenas `txCachedOnly` síncrono.
9. **Chaves de armazenamento**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **Interface de configurações**: uma única página de primeiro nível de "Recursos de IA" (`lib/pages/setting/ui_translate/`) com blocos independentes para o resumo de vídeo por IA e a tradução por IA.

**CDN mundial (`VideoUtils.getCdnUrl`).** As URLs de stream são assinadas, e reescrever o host de uma URL faz com que ela seja rejeitada com 403 — portanto a reprodução nunca reescreve hosts. O PiliBabel devolve a URL com roteamento geográfico que a bilibili entrega ao IP do cliente e, quando a lista de candidatas já contém uma borda internacional (`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`), essa é a preferida. Os downloads, nos quais a troca de host é segura, preferem adicionalmente a borda global da Akamai e rotacionam para a próxima candidata assinada quando uma linha trava ou rejeita um resume. Links P2P `/v/resource` brutos ainda caem no relay existente para evitar 404s.

**Compromissos de design / limitações conhecidas.** Como os textos são envolvidos no próprio lugar em vez de extraídos para recursos, alguns parâmetros de texto fora de `Text` e alguns spans de rich text ainda estão sendo preenchidos incrementalmente. Textos que também servem de **chaves de lógica** (comparados com `==`, usados como nomes de abas como `简介`, ou rótulos de enum usados em switches) deliberadamente **não** são envolvidos indiscriminadamente, para não quebrar o comportamento. A tradução de danmaku é best-effort em um canvas de rolagem — sob danmaku extremamente densos você pode ver brevemente o original antes de a tradução chegar. A tradução precisa de rede; sem ela, destinos não chineses simplesmente não surtem efeito. O endpoint integrado é um serviço público gratuito mantido pela bilibili — se algum dia for limitado ou ficar indisponível, o aplicativo avisa e você pode trocar para a sua própria API.

## Compilação e verificação

O aplicativo é construído com um SDK do Flutter corrigido por patch, além dos pacotes `material_ui` / `cupertino_ui` também corrigidos, via `lib/scripts/patch.ps1` e `lib/scripts/build.ps1` (exatamente como o PiliNara / PiliPlus). O GitHub Actions produz um **APK de debug** a cada push (`.github/workflows/ui-translate-debug.yml`), e **publicar uma tag `v*` compila e publica automaticamente artefatos Android, Windows e Linux** (`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## Plataformas
- [x] Android
- [ ] iOS
- [ ] Pad
- [x] Windows
- [x] Linux

O PiliBabel distribui compilações **Android (APK), Windows e Linux** pelos Releases; iOS/Pad ainda não são empacotados neste fork.

<br/>

## Download

Baixe uma compilação em **Releases**, ou clone o repositório e compile localmente.

### Arch Linux

Agradecimentos a [@nlsdt](https://github.com/nlsdt) pelo empacotamento (a receita do PiliNara vale para o PiliBabel).

```bash
sudo pacman -S pilinara      # via o repositório Arch Linux CN
paru -S pilinara-bin         # ou via AUR: pilinara-bin (pré-compilado) / pilinara (código-fonte)
```

<br/>

## Histórico de alterações: 2.6.x → 3.13.31

Resumo dos marcos por versão; o histórico detalhado fica em `CHANGELOG.md`.

- **2.6.x–3.8.x** — Cache de áudio offline e downloads locais, base CDN internacional e gRPC, reprodução adaptativa, glossário multilíngue de jogos/VTubers, legendas por IA em tempo real, pré-tradução em lote de danmaku e espelhamento RTL.
- **3.9.x–3.10.21** — Sincronização com PiliNara, busca instantânea simplificado/tradicional, idioma do sistema, áudio desacoplado, editor de layout em tela cheia, comentários em tópicos, histórico local sem login, mongol tradicional offline (`mn-Mong`) com fonte reduzida e janela sem bordas arrastável.
- **3.10.22–3.10.35** — Sincronização PiliNara 2.2.1 e PiliPlus (`PiliBabelData` portátil, toque duplo com dois dedos para danmaku, SponsorBlock `bsb.prts.cc`, filtro de listas, botão `skip`), fallback de legenda sem travar reprodução, ID único BV, cópia do texto traduzido e reforma do `GlossaryMatcher` (desambiguação por contexto, nomes próprios de 2 caracteres, limpeza Ruby/Wiki, busca reversa e título no danmaku).
- **3.11.0** — Aprimora a correspondência do glossário (normalização tradicional→simplificado na origem, +64 bloqueios de palavras comuns, contexto compartilhado por vídeo em legendas/danmaku e título do vídeo nas legendas) e conclui a expansão oficial em 3 níveis (+8.818 campos, +5.685 entradas completas em 5 idiomas para 31.014 / 34.663 em 20 jogos; 34.684 termos integrados incluindo `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz` e `imas`/`holo`/`niji`).
- **3.11.1** — Otimiza o `GlossaryMatcher` com índice de máscara de bits por prefixo de 2 unidades, varredura em passagem única de contexto e termos, tabela O(1) BMP tradicional→simplificado e caminhos rápidos sem alocações (índice 7,6× mais rápido em ~260 ms, busca exata 35×, varredura de feed/EN/legendas/danmaku 102×–660×, comentários de 500 caracteres 763× mais rápidos em 5,8 ms; paridade total e cache preservado).
- **3.11.2** — Corrige lentidão e falhas na tradução integrada: seletor de modelo (`Auto / 2B / 9B / 35B`) com disjuntor automático (`Index-Translate-2B` padrão, sondagem `35B/9B` em segundo plano e recuo em 504), fila de pré-cache separada em janelas, cancelamento real `CancelToken` (`25s/75s`), novas tentativas com espera (`2s→300s`), pool Keep-Alive e fallback de legendas em 4 vias (20 itens quentes `1.07s` / `0.49s` méd., 20 linhas `3.50s`, cache mantido).
- **3.11.3** — Corrige três entradas `0 min` no temporizador (validação de marcadores, autorreparo do cache e modelos fixos) e botões inferiores cortados (`Wrap`); aprimora o botão **Faixa de áudio** no canto inferior direito do player (ícone + rótulo, destaque, marcas e preservação da posição) e troca o alternador em *Configurações → Tradução IA* por 2 opções (*Seguir idioma* / *Áudio original*, cache mantido).
- **3.11.4** — Sincronização PiliNara/PiliPlus: reformulação da fusão de danmaku (índice invertido, IPC colunar, Worker compartilhado, decodificação offline), limpeza do ciclo de vida e referências PiP, contexto multi-P e salto de tempo IA, renovação automática de token e Geetest4, SponsorBlock AIGC/lista de nós/pulo em ms, seletor pesquisável, controle de paginação em em alta, proteção TCP/curtida contínua/cópia ao vivo, correções CDN/volume e desktop (cache mantido).
- **3.11.5** — Correção emergencial da tela branca na inicialização causada pela contagem de campos Hive em `LoginAccountAdapter` (`writeByte(6)` → `writeByte(5)`), com autorrecuperação sem perdas de `account.hive` e filtragem estrita de pré-lançamentos (cache mantido).
- **3.12.0** — Grande reformulação Material You (M3 Expressive) em bolhas e animações globais (mantendo a paleta Material You e todas as funções): barra inferior flutuante ativada por padrão com recolhimento/expansão parabólica de «parede invisível», morphing contínuo 1:1 em camada única e indicador ativo travado por índice normalizado; *Configurações → Estilo e animações* (PiliBabel/PiliPlus clássico, Completo/Reduzido/Desativado, prévia) e aviso automático em aparelhos básicos; expansão de textos traduzidos ligada a `Pref.videoTitleFull`, correções de corte, adaptação multiplataforma celular/tablet/desktop, recuperação de `LoginAccountAdapter` e barra de busca (cache mantido).
- **3.12.1** — Correção definitiva do verificador de atualizações: `?per_page=10` (~26 KB gzip) e timeout Dio de `10s`, impede que a nova tentativa de 10 s feche o diálogo ativo (com deduplicação), interrompe em `HTTP 403/429` com fallback de redirecionamento `/releases/latest`, reduz o intervalo para `15 min` e adiciona ordenação SemVer de pré-lançamentos (cache mantido).
- **3.12.2** — Reformulação completa do agendador de tradução da UI, taxa de transferência, cache, fusão de texto rico e isolamento do danmaku (P0–P3): throttle periódico de `250ms`, pool contínuo de workers com filas LIFO limitadas de 4 níveis (títulos/UI > apelidos > precache máx. 3), `Index-Translate-2B` rápido para UI ao vivo no modo `auto` (timeout `10s`, sonda de frase completa `4s`, resgate imediato `2B`), micro-lotes JSON (6/8) com fallback, pré-tradução de títulos em `RcmdController` e `HotController`, migração das 201 chamadas dinâmicas `uiTx` para `uiTxP`, gravação `4s` com flag dirty e em segundo plano, `RichTextTranslationMerger`, pools HTTP isolados `interactive` (12) e `background` (6), `AsyncSemaphore`, consulta `txCachedOnly`, antecipação de `3s` e pré-tradução incremental por segmento (cache preservado).
- **3.12.3** — Conclusão de ajustes finos e expansão secundária: migração das últimas 3 chamadas `uiTx` multilinha dinâmicas para `uiTxP` (0 restantes em `lib/`), correção de `_effectivePrecacheBatchSize` em `_pumpWorkers()`, pré-tradução de títulos em busca, vídeos do criador, relacionados e feed dinâmico, extensão de `RichTextTranslationMerger` para reposts e artigos opus (código/LaTeX intactos), e atualização técnica nos 45 READMEs (`promptRevision = 11` preservado).
- **3.12.4** — Acabamento visual, transições fluidas e suporte a Android Live Updates em camada dupla sem lista branca: remove a `NavigationBar` antiga em Tema e cor; suaviza a troca `PiliBabel ⇄ PiliPlus` (`alwaysAnimate`, tema adiado, morph de cartões); troca o ícone de Layout e movimento para `Icons.dashboard_customize_outlined`; adiciona animação rápida de bolha e descida ao atualizar o início (sem atraso); refatora o aviso de redução de qualidade em bolha flutuante Material You (desfoque opcional, mola, barra 10s); reforça `MediaSession` (títulos traduzidos, capa JPG, velocidade) e adiciona `Notification.ProgressStyle` nativo do Android 16+ para downloads e legendas com fallback automático e botão (`promptRevision = 11` preservado).
- **3.12.5** — Resumo de vídeo IA unificado (Opção A): reúne o resumo oficial gratuito do Bilibili e o chat IA compatível com OpenAI em um único botão `AI` ativo por padrão com alternador `BubbleSegmentedControl` (`Resumo oficial` / `Chat IA`), usa o resumo gratuito quando não há API personalizada, traduz `summary`/`title`/`content` via `uiTx`, adiciona salto por tempo, copiar/atualizar, cartões de guia e unifica as configurações (`promptRevision = 11` preservado).
- **3.13.0** — Renovação completa do ícone da marca (`C5-5D`): substitui os ícones antigos da torre e do `P` verde por uma nova Torre de Babel em espiral de 5 crescentes brancos sobre o gradiente `#000000 → #3A6DA2` em todas as plataformas — inicializadores, vetor adaptativo Android e ícone de notificações/Live Updates, telas de abertura Android/iOS, `.ico` Windows, ícones macOS/Linux, avatar «Todos» em Dinâmicas, Sobre, selo de salvamento e todos os 45 READMEs (`promptRevision = 11` preservado).
- **3.13.1** — Substitui o espaço do tamanho de um cartão de «Visto aqui pela última vez» no feed inicial por um fino separador em bolha horizontal (`RcmdLastSeenDivider` via `SliverMainAxisGroup`) com tradução reativa `uiTx` e pré-carregamento, e atualiza as 9 capturas de demonstração EN/ZH/JA (`promptRevision = 11` preservado).
- **3.13.2** — Adiciona rotação automática de cor pelo espectro (ativa por padrão, ao abrir e retomar, ciclo de 1 a 100 passos, modo Nunca repetir e redefinição da origem ao tocar novamente) e unifica a UI de bolhas PiliBabel em tablets Android, Windows e Linux (botões circulares no topo à esquerda, barra flutuante centralizada com largura dinâmica, grade de 6 colunas e recolhimento/expansão parabólica com a roda do mouse; `promptRevision = 11` preservado).
- **3.13.3** — Corrige a posição dos botões circulares no topo à esquerda e centraliza o sino de notificações em tablets Android, Windows e Linux; acelera o carregamento inicial do feed (reúso de pré-busca, carregamento paralelo em tela larga, inicialização adiada do WebView2); suaviza animações simultâneas e a alternância entre cor dinâmica e rotação (`AppTransitionScheduler`, `RepaintBoundary`); e acelera legendas e danmaku com via rápida `2B`, microblocos de 8 falas, resgate JSON parcial e pool interativo (`promptRevision = 11` preservado).
- **3.13.4** — Corrige a colisão de tradução nas abas de perfil (traduções curtas fixadas em 10 idiomas e atualização reativa de `MemberPage` / `UserInfoCard`), conecta mais de 17 arquivos auditados à tradução IA, adiciona adaptação completa ao modo paisagem em celulares Android (ativo por padrão com migração única, barra compacta de `52px`, cabeçalho lado a lado) e sincroniza o recolhimento/expansão parabólica entre a barra superior e a bolha inferior em todas as plataformas (`promptRevision = 11` preservado).
- **3.13.5** — Adiciona uigur latino sob demanda (`ug-Latn`, ULY 2008, LTR sem espelhamento e maiúsculas corretas) e converte mongol tradicional (`mn-Mong`, léxico + fonte `Noto Sans Mongolian`, ~689 KB economizados) em pacotes sob demanda com progresso suave, multi-CDN, SHA-256 e remoção quando inativo; aplica também vidro fosco Lotes 1–2 (`GlassSurface`, 3 intensidades, OLED, `BackdropGroup`) na inicial, 5 abas, navegação, dinâmicas, perfil e busca (`promptRevision = 11` preservado).
- **3.13.6** — Conclui vidro fosco Lotes 3–5: sobreposições, folhas, diálogos, menus, Toasts e segmentos (`GlassAppBar`), páginas secundárias e ajustes (`extendBodyBehindAppBar` + margens), e imersão de mídia (HUD `AppBarAni` sem desfoque quando oculto, `QualityDowngradeBubble` unificado, `AudioPage` com fundo desfocado e indicador cápsula `GalleryViewer`; `promptRevision = 11` preservado).
- **3.13.7** — Reformulação da barra superior inicial em 3 etapas (busca em círculo → fusão centralizada → redução conjunta, inverso exato ao expandir), vidro fosco muito mais translúcido (menor opacidade, maior desfoque, bordas luminosas) e adição de inglês em alfabeto shaviano sob demanda (`en-Shaw`, motor Dart puro + fonte `Noto Sans Shavian` dinâmica em `en_shaw_pack.zip`, SHA-256, remoção quando inativo; `promptRevision = 11` preservado).
- **3.13.8** — Corrige um bug crítico em que o campo de busca sumia na `SearchPage` (migração para `GlassAppBar` com altura limitada e estilo explícito de texto) e reformula completamente a animação da barra superior inicial para um movimento contínuo e sedoso (540/580 ms, contração simétrica sem inversão, árvore de widgets invariante + `RepaintBoundary` + `Visibility` persistente e deslize imediato em telas largas; `promptRevision = 11` preservado).
- **3.13.9** — Unifica o recolhimento/expansão da barra superior em um único movimento contínuo simultâneo (`540/580 ms` com `easeInOutSine` suave: a busca encolhe enquanto sino e avatar ficam colados à direita e deslizam juntos para cima-esquerda; inverso exato ao abrir) e corrige o cursor invisível vazio na `SearchPage` causado pela clonagem Hero do `TextField` (`flightShuttleBuilder` estático + foco adiado; `promptRevision = 11` preservado).
- **3.13.10** — Remove a borda branca circular do avatar conectado para igualar exatamente a área do botão de notificações (`42×42` / `38×38` / `36×36`) e acelera a barra superior (`280/300 ms`, reduzido `150/165 ms`) para que recolhimento e expansão terminem antes da bolha inferior (`360/390 ms`; `promptRevision = 11` preservado).
- **3.13.11** — Adiciona a curva parabólica de gravidade assimétrica à barra superior em todas as plataformas e orientações (`280/300 ms`), evolui o vidro fosco para cristal ultratransparente de 3.ª geração (`0.10–0.22`) e confirma diâmetros idênticos entre avatar e notificação (`42/38/36`; `promptRevision = 11` preservado).
- **3.13.12** — Auditoria global de vidro fosco: reverte para transparentes todas as sobreposições originalmente transparentes (barras `AppBarAni`, indicador `GalleryViewer`, controles/fundo `AudioPage`, faixas de `DynamicsPage`/`MinePage`, desfoque do fundo em diálogos) e mantém o cristal apenas em superfícies opacas. Restaura também o modo paisagem nativo em telefones Android (tela cheia automática em vídeo/ao vivo em vez de tela dividida de tablet; `promptRevision = 11` preservado).
- **3.13.13** — Corrige 5 bloqueios de orientação que impediam girar Início, Dinâmicas e Eu em celulares Android, mantendo tela cheia automática em vídeo/ao vivo. Restaura o vidro cristal nos cabeçalhos opacos de `DynamicsPage`/`MinePage` (camadas transparentes seguem transparentes) e restaura `.github/release-notes.md` em inglês (`promptRevision = 11` preservado).
- **3.13.14** — Desliza suavemente a barra de abas superior de Início para o centro em paisagem/tela larga (Android, tablet, Windows, Linux) quando os 3 botões superiores esquerdos recolhem (`layoutWideTopBar`). Corrige também dois bugs graves na AudioPage: progresso/pausa travados no failover e desaparecimento permanente da duração total (`promptRevision = 11` preservado).
- **3.13.15** — Move o selo de imagem longa nas miniaturas de `ImageGridView` do canto inferior direito para o superior direito com limite de largura e reticências em uma linha, evitando sobreposição com `CoverTranslateButton` (`promptRevision = 11` preservado).
- **3.13.16** — Integra todas as 24 correções de estabilidade categoria A de PiliNara e PiliPlus: Range limitado Akamai (403), portas explícitas UPOS, cache WBI, atualização de `csrf`, limpeza `onCloseAll`/`exitDesktopPip`, `xdg-open` desanexado e correção Wayland no Linux, checagens null no player, reinício de download HTTP 200, proteção de paginação, retry inicial e `replyCast` `memberV2` (`promptRevision = 11` preservado).
- **3.13.17** — Integra os lotes B1, B2, C1 e C2 de PiliPlus (24 itens): recuperação `playOwner`, `isPipMode` obrigatório, permissões de emotes ao vivo, opção de progresso de imagem, datas de busca livres, URLs PGC limpas, proteção `app_logo.png`, painel de fãs ao vivo, fallback `PingFang SC` iOS, posição do raio de moedas, acessibilidade, limiar gestual `14px`, gRPC `UpdateAck`/`GetTotalUnread`, `dimension` obrigatório, `CommonReloadMixin` (19 arquivos), `dlna_dart 0.1.4`, AppStream Linux, refatoração `PlayerBar` (migração `skip`) e `ThemeExt.bold` em 42 arquivos (`promptRevision = 11` preservado).
- **3.13.18** — Correção raiz no modo áudio (áudio duplo, play/pause inativo e troca forçada de linha): suspende `PlPlayerController` em `/audio`, isola `MediaProxy` por escopo `video`/`audio`, impede `Referer` em `BiliDroid`/`noReferer`, move `stream-lavf-o` para `setProperty`, filtra erros de opções mpv e usa `play()`/`pause()` explícitos (`promptRevision = 11` preservado).
- **3.13.19** — Corrige a Issue #19 (busca no Windows): limita a altura da `appBar` em `SimpleScaffold`, adiciona `24px` no topo em janelas sem borda evitando sobreposição com `DragToMoveArea`, torna toda a pílula de busca clicável e adiciona `Ctrl+K` (`Cmd+K` no macOS) (`promptRevision = 11` preservado).
- **3.13.20** — Corrige o contraste dos balões em tela preta de vídeo e do indicador ao enviar danmaku (vidro escuro, texto branco, spinner brilhante), adiciona a opção «Tradução unificada de termos específicos» (ativada por padrão) e abrevia regiões IP (`Hong Kong`, `Macau`, `Taiwan`, `EUA`, etc.) (`promptRevision = 11` preservado).
- **3.13.21** — Revisão completa de pontuação para os 159 idiomas: corrige apóstrofo e vírgula em uigur latino (`ug-Latn`, ASCII `'` e pontuação meia-largura, `uey_to_uly_pack.json.gz` reconstruído), adiciona `punctuation_normalizer.dart`, repara o cache existente (`promptRevision = 11` preservado) e remove pontuação CJK fixa na UI.
- **3.13.22** — Corrige a janela de atualização: remove o link extra de commit abaixo da descrição, conserta o botão `Github` sem resposta no fallback 302 (sempre abre a página Release) e busca notas sem cota REST (`promptRevision = 11` preservado).
- **3.13.23** — Corrige o cabeçalho da página de perfil parcialmente encoberto após a tradução: quando os textos traduzidos chegam de forma assíncrona e o cabeçalho fica mais alto, a barra fixada não media de novo a altura expandida, e as últimas linhas (lista de apoios e frota) ficavam cortadas atrás da barra de abas; a altura agora é medida novamente a cada reconstrução do delegate e observa a revisão da tradução (`promptRevision = 11` preservado).
- **3.13.24** — Atualiza o motor de transliteração xaviano (`en-Shaw`) integrado para shavian-transliteratar v1.0.0: corrige a ortografia americana (ligaduras róticas como `car` → 𐑒𐑸, vogal LOT 𐑪, sinal `and` 𐑯) e suporta os dois padrões, ReadLex (predefinido) e General American; um seletor ReadLex / General American expande-se suavemente sob a opção de idioma do aplicativo somente quando o inglês (Shavian) está selecionado (`promptRevision = 11` preservado).
- **3.13.25** — Corrige uma falha rara em que o fundo inferior do quadro principal mudava para uma cor sólida de tema (por exemplo verde-escuro) e ficava preso até a próxima mudança de cor no modo claro. O fundo agora é desenhado por uma camada simples de cor opaca dentro de um RepaintBoundary cuja chave muda com a cor de fundo e a geração da rotação, criando uma nova camada a cada mudança; um Material transparente preserva os efeitos de tinta.
- **3.13.26** — Corrige alucinações de código e loops infinitos na tradução de legendas: detecção unificada de degeneração, interrupção antecipada do stream com nova tentativa `9B`, rejeição de slots inválidos no micro-lote JSON e `verifierVersion = 3` para reverificar VTTs em cache (`promptRevision = 11` preservado).
- **3.13.27** — Adiciona compatibilidade HDR e Live Photo em imagens e capas (micro-selos no canto superior esquerdo, alternância cinza→laranja, HDR por hardware no Android 14+, preservação no envio e ajustes de aparência) além de bolhas não lidas em vidro fosco Material You com arrasto elástico e estouro em cascata (`promptRevision = 11` preservado).
- **3.13.28** — Aprimora a bolha não lida em vidro fosco Material You: círculo perfeito (ponto, 1–2 dígitos, `99+`) mais minimalista, posicionamento corrigido no canto superior direito sem cobrir o sino nem cortes, arrasto 1:1 sem atraso com mola real e estouro vivo estilo QQ (clarão, onda fina, nuvens peroladas e gotículas; `promptRevision = 11` preservado).
- **3.13.29** — Adiciona migração de cache oficial do Bilibili no Android, Windows e Linux (solicitação automática do Shizuku ao iniciar, fallback SAF/pasta pública, detecção sem permissão no desktop removendo prefixos de 9 bytes, prévia selecionável, revinculação online e arquivamento offline com danmaku XML→PB) e ajusta os selos circulares não lidos para dentro dos botões circulares no canto superior direito do ícone (`promptRevision = 11` preservado).
- **3.13.30** — Transforma o botão de importação em um fluxo automático de leitura e comparação (por aba vídeo/áudio, avisos exatos, lista marcada por padrão com Selecionar tudo acima à esquerda, Cancelar abaixo à esquerda e Confirmar abaixo à direita, seletor manual apenas em falha) e adiciona animações fluidas de abrir/fechar e vidro fosco em todos os diálogos (`promptRevision = 11` preservado).
- **3.13.31** — Corrige a detecção do Shizuku no Android (`ShizukuProvider` no manifesto, propagação de erros, `onResume`, varredura dupla). Remove a detecção automática ao abrir o cache e o diálogo de 3 botões «Não mostrar novamente». Corrige a atualização ao excluir vídeos em cache em pastas e adiciona animação suave de desaparecimento para vídeos e áudios em cache. Refaz os menus de 3 pontos em vidro fosco legível sem cobrir o botão e ativa tradução IA reativa em diálogos e menus (`promptRevision = 11` preservado).

## Registro de recursos herdados (do PiliNara / PiliPlus)

Tudo abaixo é herdado do PiliNara (e, por transitividade, do PiliPlus); o PiliBabel adiciona a camada de tradução por IA por cima.

**Adaptação de interface e plataforma**
- [x] Aplicativo renomeado por plataforma para que vários clientes possam coexistir (o PiliBabel instala ao lado do PiliNara)
- [x] Corrigida a renderização do Flutter na mini-janela do Xiaomi HyperOS ([#161086](https://github.com/flutter/flutter/issues/161086), via [venera#467](https://github.com/venera-app/venera/pull/467)); animação de back preditivo no Android
- [x] Ordem/contagem de cards de "Meu" personalizáveis; pré-visualização nos cards de histórico e seções de "assistir depois"
- [x] Alternância automática de barra lateral com largura de disparo configurável; copiar imagem por toque longo / clique com o botão direito; grande atualização de estilo MD3E

**Sistema de fontes** — um pool de importação unificado com deduplicação por hash de conteúdo, fontes de danmaku fundidas no mesmo pool, `loadFontFromList` com suporte a ttc e nomes de família em hash de ASCII puro.

**Reprodução, mini-janela e qualidade** — mini-janela dentro do aplicativo (arrastar, redimensionar, saltos do SponsorBlock, PIP de sistema automático, barra de auto-resgate em lives), reprodução de áudio simultânea, volume no aplicativo de até 200%, domínio de CDN de vídeo personalizado e seleção de nó regional com teste de latência, qualidade padrão separada para meia tela/tela cheia, bloqueio de velocidade ao deslizar para cima, controle por teclado no tablet, timestamps de SuperChat ao vivo, heartbeat de live para intimidade com fãs.

**Legendas, IA e offline** — legendas bilíngues com estilo independente da legenda secundária, análise de legendas por IA (endpoint personalizado compatível com OpenAI, salto por timestamp, modelos, conversas persistidas, fallback suave quando não há legenda), exportação WEBVTT/SRT, visão dupla do cache offline com gerenciamento de pastas e persistência de metadados, exportação de downloads para a pasta pública Download (Android).

**Danmaku e bloqueio** — dimensionamento aprimorado de danmaku mesclados (ao estilo [Pakku.js](https://github.com/xmcp/pakku.js)), bloqueio visual por regex baseado em listas com importação/exportação, skip do SponsorBlock ao buscar dentro do segmento, barra de progresso de alta energia com kernel gaussiano.

**Filtragem de recomendações / dinâmicas / comentários** — palavras-chave de título/UP/canal, duração, contagem de reproduções, taxa de curtidas, isenção para UPs seguidos, filtragem de não autorizados/somente pagos, lista branca compartilhada, dinâmicas comerciais/não autorizadas, isenções para comentário do próprio UP e comentário fixado, modo de feed mesclado App+Web.

**Dinâmicas, busca e informações do usuário** — notas personalizadas para UPs, nota substituindo apelido em 13 slots de nome, ordenação independente de comentários aninhados, filtro local de busca por palavra-chave, salto por link curto b23.tv, selo de conteúdo somente pago, alternância para ocultar o motivo da recomendação, exibição de XP de moedas.

**Melhorias de live** — painel para vestir medalhas de fã, transmissão DLNA preferindo HLS, exibição de horário do SuperChat, barra de controle na parte inferior da mini-janela para auto-resgate.

**Integração com o sistema e desktop** — SMTC no Windows, MPRIS no Linux (`audio_service_mpris`), tratamento de audio-focus reconstruído.

<details>
<summary>Lista completa original de recursos/checklist (literal, do PiliNara — clique para expandir)</summary>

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

O PiliBabel é um projeto pessoal, movido por interesse, fornecido **apenas para aprendizado e testes**; por favor, exclua-o dentro de **24 horas** após o download.

- O PiliBabel é um cliente **de terceiros e não oficial** e **não é afiliado, endossado ou patrocinado pela bilibili**.
- Todas as APIs são coletadas de endpoints públicos oficiais; **nenhum conteúdo crackeado, com privilégios excessivos ou que contorne paywalls** é fornecido.
- **A tradução por IA roda em um endpoint de modelo de terceiros.** Por padrão, esse é o próprio serviço público gratuito Index-Translate da bilibili; se você mudar para a sua própria API, é o endpoint que você configurou. A qualidade e a conformidade da tradução são responsabilidade do usuário e do provedor de modelo escolhido; este projeto hospeda **nenhum modelo e nenhuma chave de API**.
- Respeite os direitos autorais e os Termos de Serviço da bilibili. Use com responsabilidade.

Com respeito aos autores originais e upstream pela dedicação ao código aberto:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — o projeto pai direto do PiliBabel
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — a família de modelos de tradução de código aberto que o motor integrado chama

Se qualquer conteúdo infringir os seus direitos, entre em contato para remoção.

<br/>

## Licença

O PiliBabel é licenciado sob a **GNU General Public License v3.0 (GPL-3.0)** — a mesma licença do PiliNara, PiliPlus e PiliPala. Por ser um trabalho derivado, **o PiliBabel também deve ser distribuído sob a GPL-3.0**: você é livre para usá-lo, estudá-lo, compartilhá-lo e modificá-lo, desde que mantenha a mesma licença, os avisos de direitos autorais e este texto de licença. Veja [`LICENSE`](./LICENSE).

Componentes de terceiros (pacotes do Flutter, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio), etc.) permanecem sob as suas próprias licenças.

A fonte **LXGW WenKai** embutida é licenciada separadamente sob a **SIL Open Font License 1.1**; o texto da licença acompanha o aplicativo como `assets/fonts/LXGWWenKai-OFL.txt`.

<br/>

## Agradecimentos

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — a família de modelos de tradução de código aberto da bilibili e o endpoint público gratuito por trás do motor integrado
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai) (霞鹜文楷) — a fonte chinesa de código aberto embutida no aplicativo, sob a SIL Open Font License 1.1
- e mais
- Inspirado pela "tradução de interface por IA" oficial da bilibili.
<br/>

---

> **Nota sobre o idioma da documentação.** Este README e suas traduções são escritos e mantidos com o auxílio de ferramentas de tradução por IA; se alguma redação parecer inconsistente, a versão em inglês é a referência.
