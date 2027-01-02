> **성명서**: 허가 없이 PiliBabel 설치 파일을 배포하는 것은 권리 침해입니다. 공식 [GitHub Releases](https://github.com/SiqYin/PiliBabel/releases)에서만 다운로드해 주세요. 전문은 [STATEMENT.md](STATEMENT.md)를 참고하세요.

<div align="center">
    <img width="200" height="200" src="assets/images/logo/logo.png">
    <p><sub><i>로고 의미: 추상적이고 전위적인 예리한 칼날 곡선으로 빚은 오층 나선형 바벨탑으로, 다양한 언어가 장벽을 넘어 위로 모이고 소통하는 모습을 상징합니다.</i></sub></p>
    <h1>PiliBabel</h1>
    <p><b>AI 번역을 갖춘 서드파티 Bilibili 클라이언트.</b></p>
    <p>Babel — 언어의 벽을 허물어, 누구나 자기 언어로 bilibili를 즐길 수 있도록.</p>
    <p>bilibili 공식 지원 151개 언어에 공식이 다루지 않는 7개 언어(번체 중국어, 간체·번체 우어, 대만 민남어, 좡어, Tâi-gí)를 더해 하나의 목록으로 통합했습니다.</p>
    <p>bilibili 공식 무료 모델을 내장해 설치하자마자 번역되며, API 키가 필요 없습니다.</p>
</div>
<!-- lang-switch:start -->
<div align="center">
    <p><a href="README.md">English</a> · <a href="README.zh.md">中文</a> · <a href="README.yue.md">粵語</a> · <a href="README.ja.md">日本語</a> · <a href="README.nan.md">台語</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.es.md">Español</a> · <b>한국어</b> · <a href="README.ar.md">العربية</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ms.md">Bahasa Melayu</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.mn.md">Монгол</a> · <a href="README.mn-Mong.md">ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ</a> · <a href="README.ru.md">Русский</a> · <a href="README.uk.md">Українська</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.pt.md">Português</a> · <a href="README.bn.md">বাংলা</a> · <a href="README.th.md">ไทย</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.it.md">Italiano</a> · <a href="README.fa.md">فارسی</a> · <a href="README.fil.md">Filipino</a> · <a href="README.ur.md">اردو</a> · <a href="README.mr.md">मराठी</a> · <a href="README.te.md">తెలుగు</a> · <a href="README.ta.md">தமிழ்</a> · <a href="README.pa.md">ਪੰਜਾਬੀ</a> · <a href="README.gu.md">ગુજરાતી</a> · <a href="README.ha.md">Hausa</a> · <a href="README.sw.md">Kiswahili</a> · <a href="README.nl.md">Nederlands</a> · <a href="README.my.md">မြန်မာ</a> · <a href="README.pl.md">Polski</a> · <a href="README.is.md">Íslenska</a> · <a href="README.nb.md">Norsk</a> · <a href="README.fi.md">Suomi</a> · <a href="README.sv.md">Svenska</a> · <a href="README.da.md">Dansk</a> · <a href="README.be.md">Беларуская</a> · <a href="README.ug.md">ئۇيغۇرچە</a> · <a href="README.kk.md">Қазақша</a> · <a href="README.bo.md">བོད་ཡིག</a></p>
</div>
<!-- lang-switch:end -->

<div align="center">
    <img src="assets/screenshots/readme_en_home.jpg" width="32%" alt="홈" />
    <img src="assets/screenshots/readme_en_dynamics.jpg" width="32%" alt="동적" />
    <img src="assets/screenshots/readme_en_mine.jpg" width="32%" alt="내 정보" />
</div>

<br/>

> **면책 조항.** PiliBabel은 **비공식 오픈소스 서드파티** 클라이언트이며, **bilibili / bilibili Inc.와 제휴·보증·후원 관계가 전혀 없습니다**. 모든 API는 공식 공개 엔드포인트에서 가져왔고, **유료 콘텐츠를 해제하거나 크랙하지 않습니다**. [면책 조항](#면책-조항)과 [라이선스](#라이선스) 두 절을 끝까지 읽어 주세요.

## PiliBabel이란?

PiliBabel은 **[PiliNara](https://github.com/Starfallan/PiliNara)를 기반으로 만들어진 독립적인 서드파티 포크**이며, PiliNara가 물려받은 모든 것을 그대로 물려받았습니다:

```
bilibili (공식 공개 API)
        ▲
   PiliPala / PiliPalaX        — 최초 프로젝트
        ▲
   PiliPlus                    — 활발한 포크
        ▲
   PiliNara                    — PiliPlus의 포크 (개인 조정)
        ▲
   PiliBabel  ← 여기          — PiliNara의 포크
```

PiliBabel은 **PiliNara / PiliPlus의 모든 기능을 그대로 유지**하고(아래 [상속된 기능 목록](#상속된-기능-목록-pilinara--piliplus-출처) 참고), 원본 클라이언트에는 없는 **핵심 기능 두 가지**를 더했습니다:

> **AI 인터페이스·콘텐츠 번역** — 앱 전체(인터페이스 문구, 영상 제목, UP 이름, 댓글, 동적, 피드, 나아가 라이브 탄막까지)가 **당신이** 고른 언어로 표시됩니다.

그리고 1.0부터는 이 기능이 **설치하자마자 바로 동작합니다**. 번역 모델이 **내장**되어 있기 때문입니다. bilibili는 자사의 번역 모델 [Index-Translate](https://github.com/bilibili/Index-Translate)를 오픈소스로 공개하고 무료 공개 엔드포인트로 제공합니다. PiliBabel은 기본적으로 그곳을 가리키므로 **앱을 설치하면 바로 번역이 됩니다** — 가입도, 키도, 요금도 필요 없습니다. 직접 만든 모델을 쓰고 싶다면 자체 API 경로가 그대로 남아 있고, 한 번의 터치로 전환할 수 있습니다.

> **헤드폰 소리가 실제로 화면과 맞습니다** —— 블루투스든 유선이든, 소리가 화면보다 늦게 도착하지 않습니다. 공식 앱은 원래 이렇게 동작하지만 PiliNara와 PiliPlus는 기본 설정으로는 그렇지 않습니다. PiliBabel은 이제 mpv에 **AudioTrack**을 먼저 요청합니다. 공식 클라이언트와 마찬가지로 오디오 출력 지연을 **실측**하는 백엔드입니다(기존 기본값 **OpenSL ES**는 **추정**에 불과합니다).

## 주요 기능

- **헤드폰 오디오가 더 이상 늦지 않습니다.** 플레이어는 기본적으로 mpv의 **AudioTrack** 백엔드(순서는 `audiotrack,aaudio,opensles`)를 사용하며 **OpenSL ES**는 사용하지 않습니다. AudioTrack이 보고하는 것은 **실측** 지연입니다(재생된 프레임 수와 기기의 표시 타임스탬프를 읽습니다). bilibili 공식 앱과 Android 기본 `MediaSync`가 화면과 소리를 맞추는 방식과 같습니다. OpenSL ES는 **추정**이므로 블루투스 헤드폰에서는 오디오 클록이 어긋나 화면이 먼저 표시되었습니다. 실기기 테스트에서 지연은 사실상 사라졌습니다. 순서는 설정 → 동영상 → 오디오 출력 장치에서 언제든 바꿀 수 있습니다.

- **앱 전체를 번역합니다.** 내비게이션 바, 영상 카드, 상세 페이지, 댓글, 동적, 그리고 내 정보 / 즐겨찾기 / 기록 / 메시지 / 검색 화면까지 — 전역 치환이 **약 1,650개 이상의 인터페이스 문구**를 덮고, 여기에 제목·작성자 이름·재생 수 같은 동적 콘텐츠가 더해집니다.
- **엔진 두 개, 스위치 하나.** *내장*(기본값)은 bilibili 공식 **Index-Translate** 무료 엔드포인트(`Auto / 2B / 9B / 35B` 선택, `Auto`는 실시간 UI를 빠른 `Index-Translate-2B`로 연결하고 서킷 브레이커와 즉시 `2B` 복구를 지원)로 별도 설정이 필요 없습니다. *자체 API*는 모든 OpenAI 호환 `/chat/completions`에 연결할 수 있으며, 영상 요약과 번역 설정은 **완전히 독립**되어 있습니다.
- **언어 목록 하나를 두 엔진이 공유합니다.** 번역 대상 언어 목록은 엔진별로 나뉘지 않습니다. 어느 엔진을 고르든 같은 목록을 씁니다. bilibili 공식 모델의 **151개 언어**에 공식 목록이 다루지 않는 **7개 언어** (번체 중국어·간체 우어·번체 우어·대만 민난어·좡어, Tâi-gí)를 더한 것입니다. 지역·문자 변종은 **합치지 않고 각각 별도 항목**으로 둡니다. 모로코 / 이집트 / 나지드 / 레반트 아랍어가 각각 독립된 선택지이고, 세르비아어·우즈베크어·우르두어의 키릴 / 라틴 표기도 마찬가지입니다.
- **지원 범위를 솔직하게 표시합니다.** 공식 목록 안의 언어는 bilibili 모델이 담당합니다. 목록 밖의 몇몇 — 번체 중국어, 그리고 bilibili가 수록하지 않은 위의 중국어 방언과 소수민족 언어 — 도 목록에 그대로 나오지만 그렇게 표시되므로, 더 나은 결과가 필요하면 자체 모델이 필요할 수 있음을 한눈에 알 수 있습니다.
- **한 번 번역하면 고정됩니다.** 각 원문은 **정확히 한 번** 번역되고, 결과는 로컬에 저장되어 화면을 다시 열어도 **다시 번역되지 않습니다** — 공식 클라이언트와 같은 원칙으로, 번역이 안정적이고 예측 가능합니다.
- **댓글별 원문 ⇄ 번역 전환**(중국어 단어가 아닌 작은 아이콘). `@멘션 / [이모지] / #토픽# / 링크`는 토큰으로 보존되며, **하이퍼링크가 있는 댓글도 번역되면서 링크는 계속 눌립니다**.
- **탄막 번역** — 플레이어 오른쪽 위 컨트롤 줄에 있는 독립 스위치로, **기본값은 꺼짐**이며 확인 문구 자체도 번역되는 확인 절차를 거칩니다. 켜면 재생 위치보다 앞선 탄막을 **약 15초 단위 묶음**으로 미리 번역합니다(중간으로 건너뛰어도 처음이 아니라 그 지점부터 처리합니다). 그래서 탄막이 화면을 지날 때쯤이면 번역이 준비되어 있습니다.
- **사고 모드 스위치**(`enable_thinking`)로 품질과 속도를 선택할 수 있고, 설정에 "**번역 테스트**"와 **캐시 비우기** 버튼도 있습니다.
- **빠른 언어 전환**: 지속 캐시 위에서 동시 실행 수를 제한한 묶음 요청을 사용하고, 언어를 바꾸면 현재 화면을 한 번 강제로 다시 그려서 번역되지 않은 텍스트를 멍하니 보게 되는 일이 없습니다. AI 번역을 끄면 인터페이스 전체가 원문으로 돌아가고 **요청을 전혀 보내지 않습니다**.
- **첫 실행 안내.** 앱을 처음 열면 영어 대화상자가 번역을 켤지 물어봅니다. 동의하면 번역을 켜고, 내장 모델을 선택하고, AI 설정 페이지를 연 뒤 곧바로 어떤 언어를 쓸지 묻습니다 — 새 사용자는 두 번의 터치로 "방금 설치"에서 "이미 번역됨"까지 갑니다.
- **전 세계에서 재생됩니다.** PiliBabel은 당신을 중국 본토(알리바바 클라우드 / 선전) 노드에 고정하는 대신, bilibili가 IP에 따라 내려주는 해외 엣지(글로벌 **Akamai**, `mirror*ov`, `cn-hk-eq-bcache`)를 우선 선택합니다. 그래서 중국 본토 밖 사용자에게 나타나던 "소리는 나오는데 화면이 멈추는" 현상이 사라집니다. 물론 설정에서 CDN을 직접 지정할 수도 있습니다.
- **Material You 스타일의 「테마 및 색상」.** 라이트 / 다크 / 시스템 따르기는 **실시간 미리보기 카드** 세 장으로 고른다. 각 카드에는 그 모드에서 실제로 적용될 색으로 앱 화면을 축소해 보여준다(「시스템 따르기」는 좌상단 라이트 · 우하단 다크의 대각 분할). 그 아래에는 **동적 색상**(지원되는 기기에서는 시스템 배경화면에서 추출), **고대비 다크**(순수 검은 배경, 야간에 눈부심 감소), **재생 화면은 항상 다크**가 있다. 색상 쪽은 FlexScheme 팔레트를 그대로 유지하며, **19가지 시드 컬러**와 별개로 독립적인 「**팔레트 스타일**」을 고를 수 있다 — 어떤 시드 색을 고르는지와 무관하게, 같은 색상에서 모든 컨테이너 색을 어떻게 유도할지만 바꾼다.
- **LXGW WenKai 내장.** 따뜻하고 가독성이 높은 중국어 글꼴 **霞鹜文楷(LXGW WenKai)** 을 **앱에 내장해 기본값으로 설정**했다. 설치 직후부터 쓸 수 있고, 글꼴 목록에서 찾아 고를 필요가 없다. 앱 전체에 적용되며 **다마쿠**에도 함께 쓰인다. 시스템 글꼴로 되돌리거나, 기기에 설치된 아무 글꼴이나 고르거나, `.ttf` / `.otf` / `.ttc` 를 직접 가져오는 것도 가능하다. 업그레이드 전에 명시적으로 골랐던 글꼴은 그대로 유지된다. 굵기와 크기도 예전처럼 조절할 수 있다.

## 오프라인 오디오 캐시와 로컬 다운로드 (PiliBabel 전용)

상위 프로젝트인 PiliNara / PiliPlus에는 없는 두 가지 기능이며, 이 fork를 쓰는 가장 큰 이유입니다.

### 오디오 캐시 (오디오 트랙만 저장)

- 동영상 페이지 오른쪽 위 메뉴에서 "오디오 캐시"가 "동영상 캐시" 바로 아래에 있습니다. 오디오 감상 페이지 상단 바에서도 정렬 / 타이머 종료 / 더보기 왼쪽에 "오디오 캐시" 버튼이 있습니다.
- 음질은 Hi-Res 무손실, 돌비 애트모스, 192K, 132K, 64K 중에서 고릅니다. 동영상 화질과 같은 프리셋 목록입니다.
- 파일은 원래 컨테이너 그대로 저장됩니다(`m4a` / `mp3` / `flac` / `wav` / `aac` / `ogg`). 트랜스코딩하지 않습니다.
- 캐시 페이지는 "동영상 캐시" / "오디오 캐시" 두 모듈로 나뉘고, 마지막으로 보던 모듈을 기억합니다.
- 캐시된 오디오를 누르면 바로 오디오 플레이어가 열리고, 하나씩 또는 여러 개를 한 번에 삭제할 수 있습니다.

### 로컬 폴더로 다운로드

- "로컬로 다운로드"는 동영상 페이지 메뉴의 독립된 항목으로 "오디오 캐시" 바로 아래에 있습니다. 앱 안 캐시와 내 폴더 저장은 서로 다른 동작입니다.
- 열면 먼저 "동영상 다운로드"인지 "오디오 다운로드"인지 고르고, 이어서 화질 / 음질을 고릅니다.
- 폴더는 시스템 파일 관리자로 선택합니다(설정 → "로컬 다운로드 위치"). 언제든 바꾸거나 지울 수 있고, 아직 설정하지 않았다면 그 자리에서 선택 창이 열립니다.
- 동영상은 단일 먹싱 스트림(`fnval=1`)으로 받아오므로 디스크에 남는 것은 아무 플레이어나 열 수 있는 일반 MP4입니다.
- 오디오는 원래 형식을 유지합니다. 앱 안 캐시와 같습니다.
- 파일 이름은 동영상 제목으로 붙이고, 같은 이름이 있어도 덮어쓰지 않습니다.

## 두 가지 번역 엔진

| | 내장(기본값) | 자체 API |
|---|---|---|
| 모델 | bilibili **Index-Translate** (`Auto / 2B / 9B / 35B`) | OpenAI 호환이면 무엇이든 |
| 엔드포인트 | `index-translate.bilibili.com/v1` | 당신의 베이스 URL |
| API 키 | **불필요** | 당신의 것 |
| 비용 | 무료 | 사용하는 제공자에 따름 |
| 요청 | 마이크로 배치 JSON(가시 6 / 예열 8) + 4병렬 단건 폴백 | 묶음(요청당 ≤ 16개) |
| 추가 언어 | — | 당신의 모델이 아는 모든 언어 |

**내장 엔진의 마이크로 배치 JSON.** PiliBabel은 내장 엔진에서 소규모 JSON 마이크로 배치(가시 6개 / 예열 8개 / 요청)를 사용해 HTTP 왕복을 약 6~8배 줄입니다. 응답 형식이 어긋나면 해당 슬롯만 재번역하거나 4병렬 단건 요청으로 자동 폴백합니다.

**0.3.x에서 업그레이드하는 경우.** 직접 설정한 API(베이스 URL, 키, 모델)는 **그대로 보존되며 덮어쓰지 않습니다**. 엔진 선택만 기본적으로 내장 모델로 바뀌므로, 업그레이드 후 처음 실행하면 bilibili의 무료 모델을 쓰게 됩니다. *설정 → AI → AI 기능 → 번역 엔진*에서 '자체 API'로 되돌리면 즉시 원래 설정으로 복귀합니다.

## AI 인터페이스 번역은 어떻게 동작하는가 (기술)

이 저장소에는 **i18n / ARB 리소스 계층이 전혀 없습니다** — 인터페이스 문구가 모두 중국어로 하드코딩되어 있습니다. PiliBabel은 모든 위젯을 다시 쓰는 대신 그 위에 얇은 번역 계층을 얹었습니다:

1. **전역 조회 래퍼.** `lib/services/ui_translate/`가 최상위 함수 `uiTx(String src)`를 제공합니다. `Text('中文')`이던 곳이 `Text(uiTx('中文'))`이 됩니다. **스크립트화된 codemod**가 프로젝트 전체에 적용했습니다(`tool/ui_translate_*.py`) — 약 **223개 파일 / 1,650개 문구** — 이 과정에서 무효가 된 `const` 키워드를 필요한 곳에서 자동으로 제거하고(제네릭 `const X<T>(...)`나 점 표기 `const Positioned.fill(...)` 포함), `static const` 목록 / 맵 선언을 `static final`로 바꿨습니다.
2. **`GetxService` 코어** (`ui_translate_service.dart`):
   - 영속적인 **원문 → 번역** 캐시(GetStorage 기반)로, 각 문구는 한 번만 번역되고 이후 영구히 재사용됩니다;
   - `tx()`는 먼저 `RxInt revision`을 읽고 판단합니다: 꺼져 있으면 → 원문 반환; 대상이 **중국어 간체** (`zh-CN`)면 → API 요청 없이 원문 반환(bilibili 콘텐츠는 압도적으로 간체입니다). 그 밖의 모든 대상 — 번체 중국어, 광둥어, 우어, 민난어 포함 — 은 설정된 엔진을 거칩니다. **중국어 계열이라는 사실만으로는 번역을 건너뛰지 않습니다.** 그다음 캐시를 확인하고, 없으면 **대기열에 넣습니다**;
   - 대기열 문구는 4계층 제한 LIFO 큐(`urgent` ↔ 가시 96 > 닉네임 96 > 예열 300·최대 3개 worker)의 **연속 파이프라인 worker 풀**이 처리하며 `250ms` 주기 스로틀 갱신, `4s` 더티 플래그 디바운스 저장 및 백그라운드 전환 플러시를 사용합니다. 내장 **6 / 8개**, 자체 API **≤ 16개·동시 ≤ 10**입니다.
3. **엔진 결정.** `TranslateProvider`(`builtin` / `custom`)가 전송 계층이 쓸 URL·키·모델을 정합니다. 그 외에는 두 엔진이 같은 코드 경로와 같은 언어 목록을 공유하므로, 엔진 전환은 설정 하나일 뿐 **기능 집합이 달라지는 일은 없습니다**.
4. **전송 계층**은 AI 영상 요약과 동일한, 이미 검증된 **스트리밍** 경로를 재사용합니다 — `AiChatService.streamChat` → `{base}/chat/completions`에 `stream: true`(스트리밍만 지원하는 게이트웨이와도 호환) — 그리고 번역 **전용** `apiUrl` / `apiKey` / `model`과 `enable_thinking` 플래그를 쓸 수 있게 확장했습니다. 이 변경은 **하위 호환**이라 영상 요약은 그대로 동작합니다.
5. **자리표시자가 있는 문장**은 `uiTxP(template, args)`를 씁니다. `{0}`/`{1}`가 들어간 문장을 하나의 안정된 키로 번역하고(프롬프트에서 자리표시자를 보존하도록 요청), 이후 값을 되돌려 채웁니다 — `"共 {0} 条"` 같은 문구도 동적 부분을 망가뜨리지 않습니다.
6. **언어 표** (`app_language.dart`): 각 `AppLanguage`는 표시용 자기 이름, 문자·지역 규범을 담은 `toModel` 프롬프트 문자열, 그리고 bilibili 공식 목록이 이를 포함하는지 나타내는 표시를 가집니다. 문자 규칙(간체 / 번체)과 방언 일관성 지침은 **오직 프롬프트를 통해서만** 모델에 전달되고, 이후 클라이언트 측에서 결정론적 문자 정규화를 한 번 돌려 어긋난 글자를 바로잡습니다.
7. **댓글**은 `uiTxComment(text, id)`를 거치며 `@ / [이모지] / #토픽# / 링크`를 온전한 토큰으로 유지합니다. 링크가 있는 리치 텍스트 구간도 번역하면서 링크 인식을 보존하고, 댓글별 id 집합이 원문 ⇄ 번역 전환을 구동합니다.
8. **탄막** (`danmaku/view.dart`): 켜면 격리된 백그라운드 HTTP 풀(`6` 연결, 세마포어 제한)에서 `[재생 위치, +15초]`를 `3s` 간격 + `100ms` 버킷으로 미리 번역하며, 실시간 탄막은 읽기 전용 동기 `txCachedOnly` 캐시 조회로 UI 대기열을 오염시키지 않습니다.
9. **저장 키**: `uiTranslate{Enabled,Provider,Lang,Model,ApiUrl,ApiKey,Thinking,Cache,Onboarded}`. **설정 UI**: 하나의 1차 페이지 "AI 기능"(`lib/pages/setting/ui_translate/`)에 AI 영상 요약과 인터페이스 번역 블록이 독립적으로 놓입니다.

**전 세계 CDN (`VideoUtils.getCdnUrl`).** 스트림 URL은 서명되어 있고 호스트를 바꾸면 403으로 거부되므로, **재생 측은 절대 호스트를 바꾸지 않습니다**. PiliBabel은 bilibili가 클라이언트 IP에 따라 내려주는 지리 라우팅 URL을 그대로 쓰고, 후보 목록에 이미 해외 엣지(`*.akamaized.net`, `mirror(cos|ali|hw)ov`, `cn-hk-eq-bcache`)가 있으면 그것을 우선합니다. 호스트 교체가 안전한 다운로드에서는 추가로 전역 Akamai 엣지를 우선하고, 회선이 멈추거나 이어받기를 거부하면 다음 서명된 후보로 넘어갑니다. 원시 `/v/resource`(P2P) 링크는 404를 피하기 위해 기존 중계로 폴백합니다.

**설계상의 맞바꿈 / 알려진 한계.** 문구를 리소스로 추출하지 않고 제자리에서 감싸기 때문에, `Text`가 아닌 일부 문자열 매개변수와 일부 리치 텍스트 구간은 아직 순차적으로 채워지고 있습니다. **논리 키를 겸하는** 문자열(`==`로 비교되거나 `简介` 같은 탭 이름, 스위치의 열거 라벨로 쓰이는 것)은 동작을 깨지 않기 위해 **의도적으로** 일괄 래핑하지 않았습니다. 탄막 번역은 움직이는 캔버스 위에서의 최선 노력 방식이라, 탄막이 극도로 빽빽하면 번역이 도착하기 전에 원문이 잠깐 보일 수 있습니다. 번역에는 네트워크가 필요하며, 없으면 중국어 이외 대상은 반영되지 않습니다. 내장 엔드포인트는 bilibili가 운영하는 무료 공개 서비스로, 만약 속도 제한이나 중단이 있으면 앱이 명확히 알려주고 자체 API로 전환할 수 있습니다.

## 빌드와 검증

빌드 방식은 PiliNara / PiliPlus와 완전히 같습니다. 패치된 Flutter SDK와 패치된 `material_ui` / `cupertino_ui` 패키지를 `lib/scripts/patch.ps1`과 `lib/scripts/build.ps1`로 처리합니다. GitHub Actions는 푸시마다 **디버그 APK**를 만들고(`.github/workflows/ui-translate-debug.yml`), **`v*` 태그를 푸시하면 Android / Windows / Linux 산출물을 자동으로 빌드·배포**합니다(`.github/workflows/release.yml`, `win_x64.yml`, `linux_x64.yml`).

<br/>

## 플랫폼
- [x] Android
- [ ] iOS
- [ ] 태블릿
- [x] Windows
- [x] Linux

PiliBabel은 Releases에서 **Android(APK), Windows, Linux** 빌드를 제공합니다. 이 포크에서는 iOS와 태블릿은 아직 패키징하지 않습니다.

<br/>

## 다운로드

**Releases**에서 빌드를 받거나, 저장소를 복제해 직접 빌드하세요.

### Arch Linux

패키징해 주신 [@nlsdt](https://github.com/nlsdt)께 감사드립니다(PiliNara 레시피가 PiliBabel에도 그대로 적용됩니다).

```bash
sudo pacman -S pilinara      # Arch Linux CN 저장소에서
paru -S pilinara-bin         # 또는 AUR: pilinara-bin(미리 빌드됨) / pilinara(소스)
```

<br/>

## 변경 기록: 2.6.x → 3.13.29

버전별 주요 요약이며, 전체 상세 내역은 `CHANGELOG.md`에 있습니다.

- **2.6.x–3.8.x** — 오프라인 오디오 캐시 및 로컬 다운로드, 해외 CDN 및 gRPC 기반, 적응형 버퍼 재생, 다국어 게임/VTuber 용어집, 실시간 AI 자막 및 탄막 일괄 사전 번역, RTL 인터페이스 미러링.
- **3.9.x–3.10.21** — PiliNara 업스트림 동기화, 간체/번체 교차 실시간 검색, 시스템 언어 따라가기, 오디오 전용 재생 분리, 전체 화면 레이아웃 편집기, 스레드 댓글, 비로그인 로컬 시청 기록, 오프라인 전통 몽골어(`mn-Mong`) 및 서브셋 글꼴, 테두리 없는 창 드래그.
- **3.10.22–3.10.35** — PiliNara 2.2.1 및 PiliPlus 동기화(포터블 `PiliBabelData`, 두 손가락 더블탭 탄막 전환, SponsorBlock `bsb.prts.cc`, 목록 필터, `skip` 통합), 자막 지연 시 재생 멈춤 방지, BV 단일 영상 ID, 번역본 복사 일관성, `GlossaryMatcher` 개편(다중 후보 문맥 해소, 2자 고유명사 매칭, Ruby/Wiki 정리, 검색 역조회, 탄막 제목 문맥).
- **3.11.0** — 용어집 매칭을 보강하고(원문 번체→간체 정규화, 일상 2자 단어 +64개 오탐 방지, 단일 영상 자막/탄막 배치 문맥 공유, 자막에 영상 제목 문맥 전달) 3단계 공식 다국어 용어집 확장을 완료(+8,818개 필드, 5개 언어 완비 +5,685개로 31,014 / 34,663, 20개 작품·내장 34,684개: `ananta`, `genshin`, `wuwa`, `hi3`, `ak`, `ba` 100%, `bd` 100%, `zzz`, `imas`/`holo`/`niji`).
- **3.11.1** — `GlossaryMatcher` 성능 개편: 2-코드유닛 접두 길이 비트마스크 인덱스, 문맥·용어 단일 패스 스캔, O(1) BMP 번체→간체 테이블, 무할당 핫패스 적용(인덱스 구축 7.6× ~260 ms, 정확 조회 35×, 피드/영문/자막/탄막 스캔 102×~660×, 500자 댓글 763× 단축된 5.8 ms; 매칭 결과 100% 동일·기존 캐시 유지).
- **3.11.2** — 내장 번역 지연·실패 수정: 모델 등급 선택(`Auto / 2B / 9B / 35B`) 및 자동 서킷 브레이커(기본 `Index-Translate-2B`, `35B/9B` 비동기 점검·504 시 자동 강등), 저우선 프리캐시 큐 분리와 소형 윈도우 처리, `CancelToken` 실제 취소 워치독(`25s/75s`), 백오프 재시도(`2s→300s`), Keep-Alive 연결 풀, 자막 4병렬 폴백 적용(20건 웜 `1.07s`/평균 `0.49s`, 20줄 자막 `3.50s`, 캐시 유지).
- **3.11.3** — 취침 타이머에 `0분`이 세 번 표시되는 문제(플레이스홀더 검증·캐시 자동 복구·시간 템플릿 고정)와 하단 버튼 잘림(`Wrap` 줄바꿈)을 수정했습니다. 플레이어 우측 하단 **오디오 트랙** 전환 버튼을 강화(아이콘+라벨, 강조, 체크 표시, 재생 위치 유지)하고 설정 → AI 번역의 기본 트랙 옵션을 2지선다(앱 언어 따르기/원본 오디오, 캐시 유지)로 개편했습니다.
- **3.11.4** — 업스트림 PiliNara/PiliPlus 동기화: 탄막 병합 성능 개편(역색인·열 기반 IPC·공유 Worker·오프라인 디코딩), 앱 내 PiP 수명주기 및 참조 카운트 정리, AI 도우미 멀티 P 컨텍스트·교차 P 타임스탬프 이동, 토큰 자동 갱신·Geetest4 인증, SponsorBlock AIGC 분류/노드 목록/ms 스킵, 검색형 선택기, 인기 페이지 제한, 라이브룸 TCP 보호·길게 눌러 좋아요·복사, CDN·볼륨 부스트 및 데스크톱 수정(캐시 유지).
- **3.11.5** — 긴급 핫픽스: `LoginAccountAdapter`의 Hive 필드 수 불일치(`writeByte(6)` → `writeByte(5)`)로 인한 콜드 스타트 흰 화면을 수정하고, 무손실 `account.hive` 자가 복구 및 엄격한 프리릴리즈 업데이트 필터를 추가(캐시 유지).
- **3.12.0** — 대규모 Material You(M3 Expressive) 버블 UI 및 전역 모션 개편(기존 Material You 색상 체계·모든 기능 유지): 기본 켜짐 플로팅 버블 하단 바에 포물선 '보이지 않는 벽' 바운스 접기/펼치기, 단일 레이어 1:1 연속 모핑 및 정규화 인덱스 고정 인디케이터 적용. '설정 → 레이아웃 스타일 및 모션'(PiliBabel/PiliPlus 기본 스타일, 전체/간소화/끄기, 미리보기)과 첫 설치 저사양 자동 간소화 버블 팝업, `Pref.videoTitleFull` 연동 번역 텍스트 확장 및 잘림 수정, 모바일/태블릿/데스크톱 플로팅 사이드바·반응형 적응, `LoginAccountAdapter` 복구·홈 검색창 수정 포함(캐시 유지).
- **3.12.1** — 업데이트 확인기 근본 수정: API에 `?per_page=10`(약 26 KB gzip) 및 `10s` 타임아웃 적용, 시작 10초 재확인 시 기존 업데이트 팝업이 닫히는 경쟁 상태 제거(중복 방지), `HTTP 403/429` 제한 시 즉시 중단 및 `/releases/latest` 리디렉션 폴백 추가, 포그라운드 재확인 간격 `15분` 단축 및 SemVer 프리릴리즈 비교 지원(캐시 유지).
- **3.12.2** — UI 번역 스케줄러·처리량·캐시 위생·리치 텍스트 병합·탄막 파이프라인 전면 개편(P0–P3): 700ms 후행 디바운스를 `250ms` 주기 스로틀로 교체하고 4단계 유계 LIFO 큐(제목/UI > 닉네임 > 프리캐시 최대 3워커)와 연속 파이프라인 워커 풀을 도입했습니다. `auto` 실시간 UI는 빠른 `Index-Translate-2B`를 직접 사용(`10s` 타임아웃, `4s` 전체 문장 프로브, 첫 오류 즉시 `2B` 복구)하며 내장 마이크로배치 JSON(6/8건)과 자동 폴백을 추가했습니다. `RcmdController`/`HotController`에 하단 및 다음 페이지 제목 사전 번역을 연동하고, 전체 201곳의 동적 보간 `uiTx`를 `uiTxP`로 이전했으며 dirty 플래그 `4s` 디바운스 + 백그라운드 저장으로 전환했습니다. 댓글/동적 피드의 플레이스홀더 병합 번역(`RichTextTranslationMerger`), `interactive`(12)/`background`(6) HTTP 풀 분리, `AsyncSemaphore` 동시성 제한, `txCachedOnly` 실시간 탄막 조회, `3s` 간격 선행 번역, 증분 세그먼트 사전 번역을 추가했습니다(캐시 유지).
- **3.12.3** — 잔여 마무리 및 보조 화면 확장 완료: 남은 여러 줄 동적 보간 `uiTx` 3곳을 `uiTxP`로 이전(`lib/` 내 0건), `_pumpWorkers()` 예열 배치 제수를 `_effectivePrecacheBatchSize`로 수정, 검색(전체/영상/아티클)·업로더 영상·관련 영상·동적 피드에 저우선순위 제목 예열 추가, 리포스트 목록과 아티클 본문(코드/LaTeX 제외)에 `RichTextTranslationMerger` 확장 및 45개 언어 README 기술 아키텍처 설명 동기화(`promptRevision = 11` 유지).
- **3.12.4** — UI 다듬기, 전환 애니메이션 개선 및 무화이트리스트 이중 레이어 Android 라이브 업데이트 지원: '테마와 색상' 하단의 구버전 `NavigationBar` 제거, `PiliBabel ⇄ PiliPlus` 양방향 전환 부드럽게 개선(`alwaysAnimate`+테마 지연 적용+카드 모핑), '레이아웃 및 모션' 아이콘을 `Icons.dashboard_customize_outlined`로 교체, 홈 당겨서 새로고침 고속 버블 팝 및 기존 카드 하강 애니메이션(추가 지연 없음) 추가, 네트워크 저하 화질 하향 팝업을 통합 Material You 플로팅 버블로 개편, `MediaSession` 메타데이터/JPG 커버/배속 동기화 및 Android 16+ 네이티브 `Notification.ProgressStyle`(다운로드/자막 진행률, 토글 지원, 구버전 자동 폴백) 구현(`promptRevision = 11` 유지).
- **3.12.5** — AI 영상 요약 통합(방안 A): Bilibili 공식 무료 AI 요약과 사용자 지정 OpenAI 호환 AI 대화를 기본 활성화 단일 `AI` 버튼으로 통합하고 `BubbleSegmentedControl`(공식 요약/AI 대화) 전환을 추가. 미설정 시 무료 공식 요약을 자동 표시하며 `summary`/`title`/`content`의 `uiTx` 다국어 번역, 타임스탬프 이동, 복사/새로고침, 로그인·설정 안내 카드를 제공하고 설정 항목을 하나로 정리(`promptRevision = 11` 유지).
- **3.13.0** — 전 플랫폼 브랜드 아이콘 전면 교체(`C5-5D`): 기존 탑 및 초록 `P` 아이콘을 `#000000 → #3A6DA2` 그라디언트 위 순백 5층 예리한 초승달 나선 바벨탑으로 통일했습니다. 런처 아이콘, Android 적응형 벡터 및 상태표시줄/라이브 업데이트 알림 아이콘, Android/iOS 스플래시 화면, Windows `.ico`, macOS/Linux 트레이 및 패키지, 다이내믹 좌상단 '전체' 아바타, 정보 화면, 저장 배지, 45개 언어 README 전체 적용(`promptRevision = 11` 캐시 유지).
- **3.13.1** — 홈 추천 피드의 '여기까지 봄, 탭하여 새로고침' 공백을 얇은 가로형 버블 구분선(`RcmdLastSeenDivider`/`SliverMainAxisGroup`)으로 바꾸고 반응형 `uiTx` 번역 및 프리워밍을 연동했습니다. 영/중/일 대표 스크린샷 9장도 최신 버전으로 교체했습니다(`promptRevision = 11` 캐시 유지).
- **3.13.2** — 스펙트럼 기반 '색상 자동 순환'(기본 ON, 콜드 시작/복귀 시 자동 전환, 1~100단계 주기, '중복 없음' 모드, 색상 재탭 시작점 초기화)을 추가하고, Android 태블릿·Windows·Linux 와이드 화면을 PiliBabel 통합 버블 UI로 개편했습니다(상단 왼쪽 원형 버튼 그룹, 하단 중앙 가변 너비 플로팅 버블, 6열 피드, 데스크톱 마우스 휠 포물선 접힘/정지 펼침; `promptRevision = 11` 캐시 유지).
- **3.13.3** — Android 태블릿·Windows·Linux 와이드 화면 왼쪽 상단 원형 버튼 위치와 알림 벨 중앙 정렬을 수정하고, 프리페치 이어받기·와이드 첫 페이지 병렬 로드·Windows WebView2 지연 초기화로 초기 홈 로딩을 가속했습니다. 동적 색상/자동 순환 전환 및 다중 동시 애니메이션 버벅임을 개선하고(`AppTransitionScheduler`, 즉시 스위치 반영, `RepaintBoundary` 격리), 자막·탄막 번역도 2B 고속 레인·초반 8줄 마이크로 청크·부분 JSON 복구·대화형 풀 우선으로 가속했습니다(`promptRevision = 11` 유지).
- **3.13.4** — UP 프로필 탭 중복 번역(`홈`/`피드`/`업로드` 10개 언어 고정 단역 및 `MemberPage`·`UserInfoCard` 반응형 갱신)을 수정하고, 최근 버전의 미번역 문자열을 17개 이상 파일에서 전수 점검해 AI 번역에 연결했습니다. Android 스마트폰 가로 모드 전면 대응(기본 활성화 및 1회 마이그레이션, `52px` 컴팩트 하단 바·`36px` 상단 열·마이페이지 좌우 배치)과 함께 모든 플랫폼에서 상단 검색/알림/아바타와 하단 버블의 포물선 접힘/펼침을 완전히 동기화했습니다(`promptRevision = 11` 유지).
- **3.13.5** — 온디맨드 다운로드 방식의 라틴 위구르어(`ug-Latn`, ULY 2008·LTR·대소문자 규칙)를 추가하고, 전통 몽골어(`mn-Mong` 사전 및 `Noto Sans Mongolian` 글꼴, 약 689 KB 절감)도 온디맨드 패키지로 전환했습니다. 선택 즉시 부드러운 진행률 대화상자(멀티 CDN·SHA-256 검증)로 자동 다운로드하며 설정 하단에서 미사용 시에만 삭제할 수 있습니다. 또한 프로스트 글래스 1–2단계(`GlassSurface`, 3단계 강도, OLED 대응, `BackdropGroup`)를 홈/5개 탭/내비/동적/내 정보/검색/업로더 페이지에 적용했습니다(`promptRevision = 11` 유지).
- **3.13.6** — 프로스트 글래스 3–5단계 완료: 오버레이(`GlassAppBar`, 강도 연동 다이얼로그/시트, Toast, 메뉴, 세그먼트), 설정/하위 페이지(`extendBodyBehindAppBar` 및 상단 여백), 미디어 몰입 HUD(숨김 시 블러 생략 `AppBarAni`, 통합 `QualityDowngradeBubble`, 앨범 배경 블러 `AudioPage`, 캡슐 `GalleryViewer` 표시기; `promptRevision = 11` 유지).
- **3.13.7** — 홈 상단 바를 '검색창 원형 축소 → 3개 버튼 중앙 병합 → 함께 축소' 3단계 모션으로 개편(펼침은 정확한 역재생)하고, 프로스트 글래스를 실제로 투명하게 빛이 투과되도록 전면 조정(불투명도 대폭 완화·블러 강화·내비/Toast/메뉴/HUD 개선)했습니다. 또한 온디맨드 영어(쇼 알파벳 `en-Shaw`) 순수 Dart 변환기와 동적 로드 `Noto Sans Shavian` 글꼴(`en_shaw_pack.zip`, SHA-256 검증, 하단 삭제 관리)을 추가했습니다(`promptRevision = 11` 유지).
- **3.13.8** — 검색 화면 `SearchPage`에서 검색창이 사라지고 입력 내용이 보이지 않던 치명적 버그를 수정(`GlassAppBar` 높이 제한 및 텍스트/힌트 스타일 명시)하고, 홈 상단 바 접기/펼치기 애니메이션을 매끄러운 연속 3단계 중첩 모션으로 전면 개편(540/580ms, 역방향 꺾임 없는 대칭 축소, 아바타 이중 튕김 제거, 불변 위젯 트리+`RepaintBoundary`+`Visibility` 유지, 와이드 화면 즉시 반응)했습니다(`promptRevision = 11` 유지).
- **3.13.9** — 홈 상단 바 접기/펼치기를 단일 연속 동시 모션으로 통합(`540/580ms` 전체 시간 창을 활용해 검색창을 `easeInOutSine`으로 부드럽게 축소하며 오른쪽에 밀착된 알림/아바타와 함께 왼쪽 위로 대각선 이동·축소·상승, 펼침은 정확히 역동기)하고, 홈에서 `SearchPage` 진입 직후 빈 입력창에 커서가 보이지 않던 Hero `TextField` 복제 충돌 버그를 정적 `flightShuttleBuilder`와 전환 후 지연 포커스로 수정했습니다(`promptRevision = 11` 유지).
- **3.13.10** — 홈 화면의 로그인된 아바타 외곽 흰색 유리 테두리를 제거하고 옆 알림 버튼과 완전히 같은 크기로 확대(세로 `42×42`/태블릿·데스크톱 `38×38`/가로 폰 `36×36`)했으며, 상단 바 접기/펼치기 속도를 높여(`280/300ms`, 약화 `150/165ms`) 하단 3버튼 버블(`360/390ms`)보다 먼저 완료되도록 조정했습니다(`promptRevision = 11` 유지).
- **3.13.11** — 전 플랫폼·방향(Windows/Linux/Android 태블릿/폰 세로·가로) 홈 상단 바에 하단 버블과 동일한 비대칭 포물선 중력 곡선을 적용(`280/300ms`)하고, 프로스트 글래스를 3세대 초투명 크리스털 질감(투명도 `0.10–0.22`, 선명한 유리 테두리, 내비/Toast/HUD 투과 강화)으로 업그레이드했으며, 아바타와 알림 버튼 크기가 정확히 같음(`42/38/36`)을 확인했습니다(`promptRevision = 11` 유지).
- **3.13.12** — 전역 프로스트 글래스 감사를 통해 원래 투명했던 오버레이(영상 플레이어 상·하단 바 `AppBarAni`, `GalleryViewer` 표시기, 오디오 컨트롤·배경 블러, 다이나믹·마이 페이지 상단 바, 다이얼로그 딤 블러)를 모두 투명으로 복원하고 원래 불투명한 요소에만 크리스털 글래스를 유지했습니다. 또한 Android 휴대전화의 `Pref.horizontalScreen` 강제 활성화를 롤백해 영상/라이브 화면의 가로 자동 전체화면 동작을 복원했습니다(`promptRevision = 11` 유지).
- **3.13.13** — Android 휴대전화 탐색 페이지(홈/다이나믹/마이)의 가로 회전 불가 문제(5가지 방향 잠금 원인)를 수정하고 영상·라이브의 원래 가로 자동 전체화면을 유지했습니다. 불투명 상단 바(`DynamicsPage`, `MinePage`)의 크리스털 글래스를 복원하고(원래 투명한 오버레이는 투명 유지) Release Note를 영어로 복구했습니다(`promptRevision = 11` 유지).
- **3.13.14** — 가로/와이드 화면(Android 폰 가로/태블릿 가로/Windows/Linux) 홈 상단 탭 바가 좌측 상단 버튼 3개 축소 시 정중앙으로 부드럽게 슬라이드하고 복원 시 제자리로 이동하도록 개선했습니다(`layoutWideTopBar`). 또한 '오디오로 듣기'의 백업 회선 전환 후 진행바 멈춤/재생·일시정지 무반응과 우측 하단 총 길이 영구 사라짐 버그를 수정했습니다(`promptRevision = 11` 유지).
- **3.13.15** — 이미지 그리드 썸네일(`ImageGridView`)의 '긴 이미지' 배지를 오른쪽 하단에서 오른쪽 상단으로 이동하고 너비 제한 및 한 줄 말줄임을 추가해 번역된 긴 라벨이 왼쪽 하단 `CoverTranslateButton`과 겹치지 않도록 수정했습니다(`promptRevision = 11` 유지).
- **3.13.16** — PiliNara/PiliPlus 상류의 A등급 안정성·호환성 수정 24건을 모두 통합했습니다: Akamai 제한 Range 스트리밍(403 해결), UPOS 명시적 포트 URL 지원, WBI 실패/만료 캐시 수정, 토큰 갱신 시 `csrf` 동기화, `onCloseAll`/`exitDesktopPip` 안전 종료, Linux `xdg-open` 분리 실행 및 Wayland 복귀 수정, 플레이어 null 안전/지연 URL 무시, 다운로드 재시작, 무한 페이지네이션 방지, 첫 추천 재시도, `replyCast` `memberV2` 보완 등(`promptRevision = 11` 유지).
- **3.13.17** — PiliPlus 상류 B1·B2·C1·C2 배치(24건) 통합: 모달 후 `playOwner` 복구, `isPipMode` 필수화, 라이브 이모티콘 권한 표시, 이미지 뷰어 진행률 설정, 검색 종료일 제한 해제, 방영 공유 URL 개선, `app_logo.png` 커버 보호, 라이브 팬단 버튼, iOS `PingFang SC` 폴백, 코인 번개 위치 수정, 접근성·제스처 개선, gRPC `UpdateAck`/`GetTotalUnread`, `dimension` 필수화, 19개 파일 리로드 상단 복귀, `dlna_dart 0.1.4`, Linux AppStream, `PlayerBar` 리팩터링(구 `skip` 마이그레이션) 및 42개 파일 `ThemeExt.bold` 정렬(`promptRevision = 11` 유지).
- **3.13.18** — 오디오 모드 이중 재생·재생/일시정지 무반응·강제 예비 회선 전환 근본 수정: `/audio` 활성 중 `PlPlayerController` 완전 일시중지, `MediaProxy` `video`/`audio` 스코프 분리, `BiliDroid`/`noReferer` 오인 `Referer` 주입 제거, `stream-lavf-o`를 `setProperty`로 이동(Akamai `request_size=4194304`), 옵션 파싱 오류 필터링 및 `playOrPause()` 명시적 `play()`/`pause()` 전환(`promptRevision = 11` 유지).
- **3.13.19** — GitHub Issue #19(Windows 데스크톱 검색 페이지) 수정: `SimpleScaffold` `appBar` 높이 제한으로 클릭 가로채기 방지, 프레임리스 창 상단 `24px` `padding`/`viewPadding` 확보로 `DragToMoveArea` 겹침 제거, 검색 캡슐 전체 클릭 포커스 및 `Ctrl+K`(macOS `Cmd+K`) 빠른 검색 추가(`promptRevision = 11` 유지).
- **3.13.20** — 영상 검은 화면 토스트/화질 안내 버블 및 탄막 전송 로딩 스피너 대비 수정(다크 글래스+흰색 텍스트+밝은 스피너), '특정 용어 통일 번역' 설정(기본 켜짐, `IP 위치` 등 통일) 추가 및 IP 위치 국가/지역 약칭화(홍콩·마카오·대만·미국·영국 등, `promptRevision = 11` 유지).
- **3.13.21** — 전체 159개 언어 문장부호 전면 개편: 라틴 위구르어(`ug-Latn`) 아포스트로피/쉼표 전각 표시 수정(ASCII 반각 `'` 및 반각 문장부호, `uey_to_uly_pack.json.gz` 재빌드), 159개 언어 대응 `punctuation_normalizer.dart` 추가, 기존 캐시 자동 복구(`promptRevision = 11` 유지) 및 UI 고정 전각 문장부호 제거.
- **3.13.22** — 업데이트 팝업 오류 수정: 설명 아래 불필요한 commit 링크 제거, 302 폴백(`assets` 비어 있음) 시 우하단 `Github` 버튼 무반응 수정(Release 페이지로 항상 이동) 및 할당량 없는 릴리스 노트 조회 추가(`promptRevision = 11` 유지).
- **3.13.23** — UP主 프로필 헤더가 번역 후 일부 가려지는 문제 수정: 번역문이 비동기로 도착해 헤더가 높아져도 pinned 헤더가 펼침 높이를 재측정하지 않아 하단의 충전/대항해 행이 탭 바에 일부 가려졌습니다. 이제 delegate 재구축 시 펼침 높이를 재측정하고 번역 리비전을 구독합니다(`promptRevision = 11` 유지).
- **3.13.24** — 내장 셰이비언 문자(`en-Shaw`) 음역 엔진을 shavian-transliteratar v1.0.0에 맞춰 전면 업그레이드: 미국식 철자(r 색채 합자 `car` → 𐑒𐑸, LOT 모음 𐑪, `and` 약자 𐑯)를 수정하고 ReadLex(기본)와 General American 두 표준을 모두 지원합니다. AI 번역 설정에서 영어(Shavian)를 선택했을 때만 앱 언어 항목 아래에 ReadLex / General American 슬라이더가 부드럽게 펼쳐지고 접힙니다(`promptRevision = 11` 유지).
- **3.13.25** — 색상 자동 순환 중 드물게 배경색이 멈춰 버리는 문제를 수정했습니다. 라이트 모드에서 메인 프레임 최하단 배경이 특정 테마색(예: 진한 초록색)으로 변해 다음 색상 변경까지 복구되지 않을 수 있었습니다. 최하단 배경을 단색 불투명 레이어로 그리고, 배경색과 순환 세대에 따라 키가 바뀌는 독립 RepaintBoundary로 감싸 색이 바뀔 때마다 새 레이어를 만들도록 했습니다. 남겨둔 투명 Material로 잉크 효과도 그대로 유지됩니다.
- **3.13.26** — 자막 번역이 코드 환각이나 무한 반복 루프로 무너지는 문제 수정: 통합 퇴화 감지(붙은 반복, 코드 환각 점수, 길이 폭증), 스트림 조기 중단 및 `9B` 재시도 추가, 마이크로배치 JSON 불량 슬롯 거부, `verifierVersion`을 `3`으로 올려 캐시된 VTT 재검증(`promptRevision = 11` 유지).
- **3.13.27** — 전체 이미지·커버 HDR 및 라이브 포토 호환 추가(좌상단 통합 마이크로 배지, 회색→주황 탭 재생 토글, Android 14+ 하드웨어 HDR 렌더링, 업로드 원본 보존, 외관 설정 내 감지 모드 기본값 뷰어 전용) 및 유리 흐림 강도 연동 Material You 미읽음 버블과 QQ 스타일 드래그 버스트·위에서 아래로 순차 읽음 처리 추가(`promptRevision = 11` 유지).
- **3.13.28** — 드래그 가능한 Material You 유리 흐림 미읽음 버블 개선: 점·1~2자리·`99+` 모두 정원형으로 변경하고 간결한 질감으로 다듬음. 알림 벨 중앙을 가리지 않는 우상단 배치 및 원형 셸 잘림 수정, 지연 없는 1:1 추적 드래그·스프링 복원·QQ 스타일 경쾌한 팝 버스트(플래시·얇은 파문·구름 퍼프·미세 방울) 업그레이드(`promptRevision = 11` 유지).
- **3.13.29** — Android·Windows·Linux 3개 플랫폼 공식 Bilibili 캐시 마이그레이션 추가(Android 시작 시 Shizuku 권한 자동 요청, SAF/공용 폴더 대체, 데스크톱 무권한 감지 및 9바이트 헤더 제거·UWP 지원, 선택형 미리보기 목록, 온라인 재연결 및 삭제된 콘텐츠 오프라인 보관·탄막 XML→PB 변환·3단계 커버 보존). 원형 미읽음 배지를 알림·메시지 분류 원형 버튼 내부 아이콘 우상단으로 조정(`promptRevision = 11` 유지).

## 상속된 기능 목록 (PiliNara / PiliPlus 출처)

아래는 모두 PiliNara(그리고 거슬러 올라가 PiliPlus)에서 물려받은 것입니다. PiliBabel은 그 위에 AI 번역 계층을 더했습니다.

**인터페이스와 플랫폼 적응**
- [x] 플랫폼별로 앱 이름을 바꿔 여러 클라이언트 공존 가능(PiliBabel은 PiliNara와 나란히 설치됩니다)
- [x] Xiaomi HyperOS 미니 창에서의 Flutter 렌더링 문제 수정([#161086](https://github.com/flutter/flutter/issues/161086), [venera#467](https://github.com/venera-app/venera/pull/467) 경유); Android 예측형 뒤로 가기 애니메이션
- [x] "내 정보" 카드 순서·개수 사용자 지정; 기록 카드 미리보기와 "나중에 볼" 섹션
- [x] 사이드바 자동 전환과 트리거 너비 조정; 길게 누르기 / 오른쪽 클릭으로 이미지 복사; MD3E 스타일 대규모 개편

**글꼴 시스템** — 콘텐츠 해시로 중복을 제거하는 통합 가져오기 풀, 탄막 글꼴도 같은 풀에 통합, ttc를 지원하는 `loadFontFromList`, 순수 ASCII 해시 글꼴 패밀리 이름.

**재생·미니 창·화질** — 앱 내 미니 창(드래그, 크기 조절, SponsorBlock 건너뛰기, 시스템 PIP 자동 전환, 라이브 자구제 바), 동시 오디오 재생, 앱 내 볼륨 최대 200%, 사용자 지정 영상 CDN 도메인과 지역 노드 선택(지연 측정 포함), 반화면 / 전체 화면 별도 기본 화질, 위로 밀어 속도 잠금, 태블릿 키보드 제어, 라이브 SuperChat 시각 표시, 라이브 팬 친밀도 하트비트.

**자막·AI·오프라인** — 이중 언어 자막(보조 자막 스타일 독립), AI 자막 분석(사용자 지정 OpenAI 호환 엔드포인트, 타임스탬프 이동, 템플릿, 대화 영속화, 자막 없음 소프트 폴백), WEBVTT/SRT 내보내기, 오프라인 캐시 이중 보기(폴더 관리와 메타데이터 영속화), 다운로드를 공용 Download 폴더로 내보내기(Android).

**탄막과 차단** — 병합 탄막 확대 개선([Pakku.js](https://github.com/xmcp/pakku.js) 스타일), 목록형 시각적 정규식 차단(가져오기 / 내보내기 지원), SponsorBlock 구간 내부 건너뛰기, 가우시안 커널 고에너지 진행 바.

**추천 / 동적 / 댓글 필터링** — 제목 / UP / 채널 키워드, 길이, 재생 수, 좋아요 비율, 팔로우한 UP 예외, 미인증 / 유료 전용 필터, 공유 화이트리스트, 상업 / 미인증 동적, UP 본인 댓글과 고정 댓글 예외, App + Web 통합 피드 모드.

**동적·검색·사용자 정보** — UP 메모, 메모로 닉네임 대체(13개 이름 슬롯), 중첩 답글 독립 정렬, 로컬 키워드 검색 필터, b23.tv 단축 링크 이동, 유료 전용 배지, 추천 이유 숨기기 스위치, 코인 경험치 표시.

**라이브 개선** — 팬 메달 착용 패널, DLNA 캐스팅의 HLS 우선, SuperChat 시각 표시, 미니 창 하단 자구제 컨트롤 바.

**시스템 통합·데스크톱** — Windows SMTC, Linux MPRIS(`audio_service_mpris`), 오디오 포커스 처리 재작성.

<details>
<summary>원래 기능 체크리스트 전문(PiliNara에서 그대로, 눌러서 펼치기)</summary>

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

## 면책 조항

PiliBabel은 개인적 흥미로 만든 프로젝트이며 **학습과 테스트 용도로만** 제공됩니다. 다운로드 후 **24시간 이내**에 삭제해 주세요.

- PiliBabel은 **비공식 서드파티** 클라이언트이며 **bilibili와 제휴·보증·후원 관계가 없습니다**.
- 모든 API는 공식 공개 엔드포인트에서 가져왔고, **크랙·과도한 권한·유료 장벽 우회 콘텐츠는 제공하지 않습니다**.
- **AI 번역은 서드파티 모델 엔드포인트에서 실행됩니다.** 기본값은 bilibili 자체의 무료 공개 Index-Translate 서비스이고, 자체 API로 바꾸면 당신이 설정한 엔드포인트입니다. 번역 품질과 규정 준수는 사용자와 선택한 모델 제공자의 책임입니다. 이 프로젝트는 **어떤 모델도 호스팅하지 않으며 API 키도 제공하지 않습니다**.
- 저작권과 bilibili 이용약관을 존중하고 책임 있게 사용해 주세요.

오픈소스에 헌신한 원작자와 상위 프로젝트 저자들에게 존경을 표합니다:
- [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX)
- [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- [Starfallan/PiliNara](https://github.com/Starfallan/PiliNara) — PiliBabel의 직계 상위 프로젝트
- [bilibili/Index-Translate](https://github.com/bilibili/Index-Translate) — 내장 엔진이 호출하는 오픈소스 번역 모델 패밀리

권리를 침해하는 내용이 있다면 알려 주시면 삭제하겠습니다.

<br/>

## 라이선스

PiliBabel은 **GNU General Public License v3.0(GPL-3.0)** 으로 배포됩니다 — PiliNara, PiliPlus, PiliPala와 같은 라이선스입니다. 파생 저작물이므로 **PiliBabel 역시 GPL-3.0으로 배포되어야 합니다**. 동일한 라이선스, 저작권 고지, 그리고 이 라이선스 전문을 유지하는 한 자유롭게 사용·연구·공유·수정할 수 있습니다. [`LICENSE`](./LICENSE)를 참고하세요.

서드파티 구성 요소(각종 Flutter 패키지, [`bilibili-API-collect`](https://github.com/SocialSisterYi/bilibili-API-collect), [`media-kit`](https://github.com/media-kit/media-kit), [`flutter_meedu_videoplayer`](https://github.com/zezo357/flutter_meedu_videoplayer), [`dio`](https://pub.dev/packages/dio) 등)는 각자의 라이선스를 따릅니다.

내장된 **霞鹜文楷**은 별도로 **SIL Open Font License 1.1** 라이선스를 따르며, 라이선스 전문은 `assets/fonts/LXGWWenKai-OFL.txt` 로 함께 배포됩니다.

<br/>

## 감사의 말

- [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect)
- [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)
- [media-kit](https://github.com/media-kit/media-kit)
- [dio](https://pub.dev/packages/dio)
- [Index-Translate](https://github.com/bilibili/Index-Translate) — bilibili가 오픈소스로 공개한 번역 모델 패밀리이자, 내장 엔진 뒤에 있는 무료 공개 엔드포인트
- [LXGW WenKai](https://github.com/lxgw/LxgwWenKai)(霞鹜文楷) — 앱에 내장된 오픈소스 중국어 글꼴. SIL Open Font License 1.1
- 그리고 더 많은 프로젝트
- bilibili 공식 "AI 인터페이스 번역"에서 영감을 받았습니다.
<br/>

---

> **문서 언어 안내.** 이 README와 번역본은 AI 번역 도구의 도움을 받아 작성·유지됩니다. 표현이 서로 어긋나 보이면 영어판을 기준으로 합니다.
