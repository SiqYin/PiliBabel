/// 特定術語統一翻譯與 IP 屬地國家／地區簡稱歸一化（純 Dart 模組，零 Flutter／GetX 依賴）。
///
/// 解決兩類高頻問題：
/// 1. 同一介面批次下「IP属地」有時被模型譯成「IP所在地」、有時譯成「IP属地」等口徑漂移；
/// 2. IP 屬地中的國家／地區出現冗長官方全稱，或為香港／澳門／台灣加上冗餘前綴。
class ParsedIpLocation {
  const ParsedIpLocation({
    required this.label,
    required this.separator,
    required this.rawRegion,
    required this.normalizedRegion,
  });

  final String label;
  final String separator;
  final String rawRegion;
  final String normalizedRegion;
}

final RegExp _ipLocationPattern = RegExp(
  r'^(IP\s*属地)\s*([：:])\s*(.+?)\s*$',
);

/// 冗長國家／地區全稱或帶前綴寫法 → 簡潔中文簡稱。
const Map<String, String> _kRegionAliasMap = {
  // 港澳台統一簡稱（去除「中国」「特别行政区」「省」）
  '中国香港': '香港',
  '中国香港特别行政区': '香港',
  '香港特别行政区': '香港',
  '中国澳门': '澳门',
  '中国澳门特别行政区': '澳门',
  '澳门特别行政区': '澳门',
  '中国台湾': '台湾',
  '中国台湾省': '台湾',
  '台湾省': '台湾',
  // 常見國家／地區正式全稱 → 簡稱
  '中华人民共和国': '中国',
  '中国大陆': '中国',
  '美利坚合众国': '美国',
  '大不列颠及北爱尔兰联合王国': '英国',
  '联合王国': '英国',
  '大韩民国': '韩国',
  '朝鲜民主主义人民共和国': '朝鲜',
  '俄罗斯联邦': '俄罗斯',
  '阿拉伯联合酋长国': '阿联酋',
  '沙特阿拉伯': '沙特',
  '法兰西共和国': '法国',
  '德意志联邦共和国': '德国',
  '印度尼西亚': '印尼',
  '新加坡共和国': '新加坡',
  '马来西亚联邦': '马来西亚',
  '波斯尼亚和黑塞哥维那': '波黑',
  '巴布亚新几内亚': '巴新',
  '刚果民主共和国': '刚果(金)',
  '刚果共和国': '刚果(布)',
  '澳大利亚联邦': '澳大利亚',
  '新西兰': '新西兰',
  '加拿大': '加拿大',
  '瑞士联邦': '瑞士',
  '意大利共和国': '意大利',
  '西班牙王国': '西班牙',
  '荷兰王国': '荷兰',
  '比利时王国': '比利时',
  '瑞典王国': '瑞典',
  '挪威王国': '挪威',
  '丹麦王国': '丹麦',
  '芬兰共和国': '芬兰',
  '波兰共和国': '波兰',
  '乌克兰': '乌克兰',
  '土耳其共和国': '土耳其',
  '巴西联邦共和国': '巴西',
  '墨西哥合众国': '墨西哥',
  '阿根廷共和国': '阿根廷',
  '印度共和国': '印度',
  '南非共和国': '南非',
  '埃及阿拉伯共和国': '埃及',
  '泰王国': '泰国',
  '越南社会主义共和国': '越南',
  '菲律宾共和国': '菲律宾',
  '哈萨克斯坦共和国': '哈萨克斯坦',
  '老挝人民民主共和国': '老挝',
  '蒙古国': '蒙古',
};

/// 歸一化 IP 屬地中的地區名稱（去除多餘空白與冗長前綴／正式國名）。
String normalizeIpRegion(String rawRegion) {
  final trimmed = rawRegion.trim();
  if (trimmed.isEmpty) return trimmed;
  final exact = _kRegionAliasMap[trimmed];
  if (exact != null) return exact;
  // 防呆處理空白變體（如「中国 香港」「中国 台湾」）
  final compact = trimmed.replaceAll(RegExp(r'\s+'), '');
  final compactHit = _kRegionAliasMap[compact];
  if (compactHit != null) return compactHit;
  return trimmed;
}

/// 解析「IP属地：XX」或「IP属地: XX」格式字串。
ParsedIpLocation? parseIpLocation(String src) {
  final match = _ipLocationPattern.firstMatch(src);
  if (match == null) return null;
  final label = match.group(1)!.replaceAll(RegExp(r'\s+'), '');
  final separator = match.group(2)!;
  final rawRegion = match.group(3)!;
  return ParsedIpLocation(
    label: label,
    separator: separator,
    rawRegion: rawRegion,
    normalizedRegion: normalizeIpRegion(rawRegion),
  );
}

/// 將「IP属地：中国香港」等源串歸一化為簡稱形式「IP属地：香港」；非 IP 屬地原樣返回。
String normalizeIpLocationSource(String src) {
  final parsed = parseIpLocation(src);
  if (parsed == null) return src;
  return 'IP属地：${parsed.normalizedRegion}';
}

/// 開啟「特定术语统一翻译」時使用的固定介面術語表。
const Map<String, Map<String, String>> kUnifiedUiTerms = {
  'IP属地': {
    'zh-TW': 'IP屬地',
    'yue-Hant': 'IP屬地',
    'wuu-Hans': 'IP屬地',
    'wuu-Hant': 'IP屬地',
    'nan-TW': 'IP屬地',
    'ja': 'IP所在地',
    'ko': 'IP 위치',
    'en': 'IP Location',
    'fr': 'Localisation IP',
    'de': 'IP-Standort',
    'es': 'Ubicación IP',
    'pt': 'Localização IP',
    'it': 'Posizione IP',
    'ru': 'IP-локация',
    'ukr-cyrl': 'IP-локація',
    'vi': 'Vị trí IP',
    'th': 'ตำแหน่ง IP',
    'id': 'Lokasi IP',
    'ms': 'Lokasi IP',
    'tr': 'IP Konumu',
    'ar': 'موقع IP',
    'nl': 'IP-locatie',
    'pl': 'Lokalizacja IP',
    'sv': 'IP-plats',
    'hi': 'IP स्थान',
  },
  // 高頻 B 站介面術語（防止同批／跨批譯法飄移）
  '弹幕': {
    'zh-TW': '彈幕',
    'ja': '弾幕',
    'ko': '탄막',
    'en': 'Danmaku',
  },
  '投币': {
    'zh-TW': '投幣',
    'ja': 'コイン',
    'ko': '코인',
    'en': 'Coin',
  },
  '一键三连': {
    'zh-TW': '一鍵三連',
    'ja': '三連',
    'ko': '3연속 응원',
    'en': 'Triple Action',
  },
  '稍后再看': {
    'zh-TW': '稍後再看',
    'ja': '後で見る',
    'ko': '나중에 보기',
    'en': 'Watch Later',
  },
  '合集': {
    'zh-TW': '合集',
    'ja': 'シリーズ',
    'ko': '모음집',
    'en': 'Collection',
  },
  '充电': {
    'zh-TW': '充電',
    'ja': '応援',
    'ko': '후원',
    'en': 'Charge',
  },
  '番剧': {
    'zh-TW': '番劇',
    'ja': 'アニメ',
    'ko': '애니',
    'en': 'Anime',
  },
  '国创': {
    'zh-TW': '國創',
    'ja': '中国アニメ',
    'ko': '중국 애니',
    'en': 'Donghua',
  },
};

/// IP 屬地國家／地區與中國 31 省級行政區簡稱表（港澳台絕不帶「中国／China」前綴）。
const Map<String, Map<String, String>> kIpShortRegions = {
  // 港澳台
  '香港': {
    'zh-TW': '香港',
    'yue-Hant': '香港',
    'wuu-Hans': '香港',
    'wuu-Hant': '香港',
    'nan-TW': '香港',
    'ja': '香港',
    'ko': '홍콩',
    'en': 'Hong Kong',
    'fr': 'Hong Kong',
    'de': 'Hongkong',
    'es': 'Hong Kong',
    'pt': 'Hong Kong',
    'it': 'Hong Kong',
    'ru': 'Гонконг',
    'ukr-cyrl': 'Гонконг',
    'vi': 'Hồng Kông',
    'th': 'ฮ่องกง',
    'id': 'Hong Kong',
    'ms': 'Hong Kong',
    'tr': 'Hong Kong',
    'ar': 'هونغ كونغ',
    'nl': 'Hongkong',
    'pl': 'Hongkong',
    'sv': 'Hongkong',
    'hi': 'हांगकांग',
  },
  '澳门': {
    'zh-TW': '澳門',
    'yue-Hant': '澳門',
    'wuu-Hans': '澳门',
    'wuu-Hant': '澳門',
    'nan-TW': '澳門',
    'ja': 'マカオ',
    'ko': '마카오',
    'en': 'Macau',
    'fr': 'Macao',
    'de': 'Macau',
    'es': 'Macao',
    'pt': 'Macau',
    'it': 'Macao',
    'ru': 'Макао',
    'ukr-cyrl': 'Макао',
    'vi': 'Ma Cao',
    'th': 'มาเก๊า',
    'id': 'Makau',
    'ms': 'Makau',
    'tr': 'Makao',
    'ar': 'ماكاو',
    'nl': 'Macau',
    'pl': 'Makau',
    'sv': 'Macao',
    'hi': 'मकाऊ',
  },
  '台湾': {
    'zh-TW': '台灣',
    'yue-Hant': '台灣',
    'wuu-Hans': '台湾',
    'wuu-Hant': '台灣',
    'nan-TW': '臺灣',
    'ja': '台湾',
    'ko': '대만',
    'en': 'Taiwan',
    'fr': 'Taïwan',
    'de': 'Taiwan',
    'es': 'Taiwán',
    'pt': 'Taiwan',
    'it': 'Taiwan',
    'ru': 'Тайвань',
    'ukr-cyrl': 'Тайвань',
    'vi': 'Đài Loan',
    'th': 'ไต้หวัน',
    'id': 'Taiwan',
    'ms': 'Taiwan',
    'tr': 'Tayvan',
    'ar': 'تايوان',
    'nl': 'Taiwan',
    'pl': 'Tajwan',
    'sv': 'Taiwan',
    'hi': 'ताइवान',
  },
  // 常見國家／地區簡稱
  '中国': {
    'zh-TW': '中國',
    'yue-Hant': '中國',
    'ja': '中国',
    'ko': '중국',
    'en': 'China',
    'fr': 'Chine',
    'de': 'China',
    'es': 'China',
    'pt': 'China',
    'it': 'Cina',
    'ru': 'Китай',
    'ukr-cyrl': 'Китай',
    'vi': 'Trung Quốc',
    'th': 'จีน',
    'id': 'Tiongkok',
    'ms': 'China',
    'tr': 'Çin',
    'ar': 'الصين',
    'nl': 'China',
    'pl': 'Chiny',
    'sv': 'Kina',
    'hi': 'चीन',
  },
  '美国': {
    'zh-TW': '美國',
    'yue-Hant': '美國',
    'ja': 'アメリカ',
    'ko': '미국',
    'en': 'US',
    'fr': 'USA',
    'de': 'USA',
    'es': 'EE. UU.',
    'pt': 'EUA',
    'it': 'USA',
    'ru': 'США',
    'ukr-cyrl': 'США',
    'vi': 'Mỹ',
    'th': 'สหรัฐฯ',
    'id': 'AS',
    'ms': 'AS',
    'tr': 'ABD',
    'ar': 'أمريكا',
    'nl': 'VS',
    'pl': 'USA',
    'sv': 'USA',
    'hi': 'अमेरिका',
  },
  '英国': {
    'zh-TW': '英國',
    'yue-Hant': '英國',
    'ja': 'イギリス',
    'ko': '영국',
    'en': 'UK',
    'fr': 'Royaume-Uni',
    'de': 'UK',
    'es': 'Reino Unido',
    'pt': 'Reino Unido',
    'it': 'Regno Unito',
    'ru': 'Британия',
    'ukr-cyrl': 'Британія',
    'vi': 'Anh',
    'th': 'สหราชอาณาจักร',
    'id': 'Inggris',
    'ms': 'UK',
    'tr': 'Birleşik Krallık',
    'ar': 'بريطانيا',
    'nl': 'VK',
    'pl': 'Wielka Brytania',
    'sv': 'Storbritannien',
    'hi': 'ब्रिटेन',
  },
  '日本': {
    'zh-TW': '日本',
    'yue-Hant': '日本',
    'ja': '日本',
    'ko': '일본',
    'en': 'Japan',
    'fr': 'Japon',
    'de': 'Japan',
    'es': 'Japón',
    'pt': 'Japão',
    'it': 'Giappone',
    'ru': 'Япония',
    'ukr-cyrl': 'Японія',
    'vi': 'Nhật Bản',
    'th': 'ญี่ปุ่น',
    'id': 'Jepang',
    'ms': 'Jepun',
    'tr': 'Japonya',
    'ar': 'اليابان',
    'nl': 'Japan',
    'pl': 'Japonia',
    'sv': 'Japan',
    'hi': 'जापान',
  },
  '韩国': {
    'zh-TW': '韓國',
    'yue-Hant': '韓國',
    'ja': '韓国',
    'ko': '한국',
    'en': 'South Korea',
    'fr': 'Corée du Sud',
    'de': 'Südkorea',
    'es': 'Corea del Sur',
    'pt': 'Coreia do Sul',
    'it': 'Corea del Sud',
    'ru': 'Юж. Корея',
    'ukr-cyrl': 'Пд. Корея',
    'vi': 'Hàn Quốc',
    'th': 'เกาหลีใต้',
    'id': 'Korsel',
    'ms': 'Korea Selatan',
    'tr': 'Güney Kore',
    'ar': 'كوريا الجنوبية',
    'nl': 'Zuid-Korea',
    'pl': 'Korea Płd.',
    'sv': 'Sydkorea',
    'hi': 'द. कोरिया',
  },
  '阿联酋': {
    'zh-TW': '阿聯酋',
    'yue-Hant': '阿聯酋',
    'ja': 'UAE',
    'ko': 'UAE',
    'en': 'UAE',
    'fr': 'ÉAU',
    'de': 'VAE',
    'es': 'EAU',
    'pt': 'EAU',
    'it': 'EAU',
    'ru': 'ОАЭ',
    'ukr-cyrl': 'ОАЕ',
    'vi': 'UAE',
    'th': 'ยูเออี',
    'id': 'UEA',
    'ms': 'UAE',
    'tr': 'BAE',
    'ar': 'الإمارات',
    'nl': 'VAE',
    'pl': 'ZEA',
    'sv': 'UAE',
    'hi': 'यूएई',
  },
  '俄罗斯': {
    'zh-TW': '俄羅斯',
    'yue-Hant': '俄羅斯',
    'ja': 'ロシア',
    'ko': '러시아',
    'en': 'Russia',
    'fr': 'Russie',
    'de': 'Russland',
    'es': 'Rusia',
    'pt': 'Rússia',
    'it': 'Russia',
    'ru': 'Россия',
    'ukr-cyrl': 'Росія',
    'vi': 'Nga',
    'th': 'รัสเซีย',
    'id': 'Rusia',
    'ms': 'Rusia',
    'tr': 'Rusya',
    'ar': 'روسيا',
    'nl': 'Rusland',
    'pl': 'Rosja',
    'sv': 'Ryssland',
    'hi': 'रूस',
  },
  '加拿大': {
    'zh-TW': '加拿大',
    'yue-Hant': '加拿大',
    'ja': 'カナダ',
    'ko': '캐나다',
    'en': 'Canada',
  },
  '澳大利亚': {
    'zh-TW': '澳洲',
    'yue-Hant': '澳洲',
    'ja': 'オーストラリア',
    'ko': '호주',
    'en': 'Australia',
  },
  '新西兰': {
    'zh-TW': '紐西蘭',
    'yue-Hant': '紐西蘭',
    'ja': 'ニュージーランド',
    'ko': '뉴질랜드',
    'en': 'New Zealand',
  },
  '德国': {
    'zh-TW': '德國',
    'yue-Hant': '德國',
    'ja': 'ドイツ',
    'ko': '독일',
    'en': 'Germany',
  },
  '法国': {
    'zh-TW': '法國',
    'yue-Hant': '法國',
    'ja': 'フランス',
    'ko': '프랑스',
    'en': 'France',
  },
  '意大利': {
    'zh-TW': '義大利',
    'yue-Hant': '意大利',
    'ja': 'イタリア',
    'ko': '이탈리아',
    'en': 'Italy',
  },
  '西班牙': {
    'zh-TW': '西班牙',
    'yue-Hant': '西班牙',
    'ja': 'スペイン',
    'ko': '스페인',
    'en': 'Spain',
  },
  '荷兰': {
    'zh-TW': '荷蘭',
    'yue-Hant': '荷蘭',
    'ja': 'オランダ',
    'ko': '네덜란드',
    'en': 'Netherlands',
  },
  '比利时': {
    'zh-TW': '比利時',
    'yue-Hant': '比利時',
    'ja': 'ベルギー',
    'ko': '벨기에',
    'en': 'Belgium',
  },
  '瑞士': {
    'zh-TW': '瑞士',
    'yue-Hant': '瑞士',
    'ja': 'スイス',
    'ko': '스위스',
    'en': 'Switzerland',
  },
  '瑞典': {
    'zh-TW': '瑞典',
    'yue-Hant': '瑞典',
    'ja': 'スウェーデン',
    'ko': '스웨덴',
    'en': 'Sweden',
  },
  '挪威': {
    'zh-TW': '挪威',
    'yue-Hant': '挪威',
    'ja': 'ノルウェー',
    'ko': '노르웨이',
    'en': 'Norway',
  },
  '丹麦': {
    'zh-TW': '丹麥',
    'yue-Hant': '丹麥',
    'ja': 'デンマーク',
    'ko': '덴마크',
    'en': 'Denmark',
  },
  '芬兰': {
    'zh-TW': '芬蘭',
    'yue-Hant': '芬蘭',
    'ja': 'フィンランド',
    'ko': '핀란드',
    'en': 'Finland',
  },
  '波兰': {
    'zh-TW': '波蘭',
    'yue-Hant': '波蘭',
    'ja': 'ポーランド',
    'ko': '폴란드',
    'en': 'Poland',
  },
  '乌克兰': {
    'zh-TW': '烏克蘭',
    'yue-Hant': '烏克蘭',
    'ja': 'ウクライナ',
    'ko': '우크라이나',
    'en': 'Ukraine',
  },
  '土耳其': {
    'zh-TW': '土耳其',
    'yue-Hant': '土耳其',
    'ja': 'トルコ',
    'ko': '튀르키예',
    'en': 'Turkey',
  },
  '新加坡': {
    'zh-TW': '新加坡',
    'yue-Hant': '新加坡',
    'ja': 'シンガポール',
    'ko': '싱가포르',
    'en': 'Singapore',
  },
  '马来西亚': {
    'zh-TW': '馬來西亞',
    'yue-Hant': '馬來西亞',
    'ja': 'マレーシア',
    'ko': '말레이시아',
    'en': 'Malaysia',
  },
  '泰国': {
    'zh-TW': '泰國',
    'yue-Hant': '泰國',
    'ja': 'タイ',
    'ko': '태국',
    'en': 'Thailand',
  },
  '越南': {
    'zh-TW': '越南',
    'yue-Hant': '越南',
    'ja': 'ベトナム',
    'ko': '베트남',
    'en': 'Vietnam',
  },
  '印尼': {
    'zh-TW': '印尼',
    'yue-Hant': '印尼',
    'ja': 'インドネシア',
    'ko': '인도네시아',
    'en': 'Indonesia',
  },
  '菲律宾': {
    'zh-TW': '菲律賓',
    'yue-Hant': '菲律賓',
    'ja': 'フィリピン',
    'ko': '필리핀',
    'en': 'Philippines',
  },
  '印度': {
    'zh-TW': '印度',
    'yue-Hant': '印度',
    'ja': 'インド',
    'ko': '인도',
    'en': 'India',
  },
  '巴西': {
    'zh-TW': '巴西',
    'yue-Hant': '巴西',
    'ja': 'ブラジル',
    'ko': '브라질',
    'en': 'Brazil',
  },
  '墨西哥': {
    'zh-TW': '墨西哥',
    'yue-Hant': '墨西哥',
    'ja': 'メキシコ',
    'ko': '멕시코',
    'en': 'Mexico',
  },
  '阿根廷': {
    'zh-TW': '阿根廷',
    'yue-Hant': '阿根廷',
    'ja': 'アルゼンチン',
    'ko': '아르헨티나',
    'en': 'Argentina',
  },
  '沙特': {
    'zh-TW': '沙烏地',
    'yue-Hant': '沙特',
    'ja': 'サウジアラビア',
    'ko': '사우디',
    'en': 'Saudi Arabia',
  },
  '南非': {
    'zh-TW': '南非',
    'yue-Hant': '南非',
    'ja': '南アフリカ',
    'ko': '남아공',
    'en': 'South Africa',
  },
  '埃及': {
    'zh-TW': '埃及',
    'yue-Hant': '埃及',
    'ja': 'エジプト',
    'ko': '이집트',
    'en': 'Egypt',
  },
  '朝鲜': {
    'zh-TW': '北韓',
    'yue-Hant': '北韓',
    'ja': '北朝鮮',
    'ko': '북한',
    'en': 'North Korea',
  },
  '蒙古': {
    'zh-TW': '蒙古',
    'yue-Hant': '蒙古',
    'ja': 'モンゴル',
    'ko': '몽골',
    'en': 'Mongolia',
  },
  '哈萨克斯坦': {
    'zh-TW': '哈薩克',
    'yue-Hant': '哈薩克',
    'ja': 'カザフスタン',
    'ko': '카자흐스탄',
    'en': 'Kazakhstan',
  },
  '未知': {
    'zh-TW': '未知',
    'yue-Hant': '未知',
    'ja': '不明',
    'ko': '알 수 없음',
    'en': 'Unknown',
  },
  // 中國大陸 31 省／直轄市／自治區
  '北京': {'zh-TW': '北京', 'yue-Hant': '北京', 'ja': '北京', 'ko': '베이징', 'en': 'Beijing'},
  '上海': {'zh-TW': '上海', 'yue-Hant': '上海', 'ja': '上海', 'ko': '상하이', 'en': 'Shanghai'},
  '天津': {'zh-TW': '天津', 'yue-Hant': '天津', 'ja': '天津', 'ko': '톈진', 'en': 'Tianjin'},
  '重庆': {'zh-TW': '重慶', 'yue-Hant': '重慶', 'ja': '重慶', 'ko': '충칭', 'en': 'Chongqing'},
  '广东': {'zh-TW': '廣東', 'yue-Hant': '廣東', 'ja': '広東', 'ko': '광둥', 'en': 'Guangdong'},
  '江苏': {'zh-TW': '江蘇', 'yue-Hant': '江蘇', 'ja': '江蘇', 'ko': '장쑤', 'en': 'Jiangsu'},
  '浙江': {'zh-TW': '浙江', 'yue-Hant': '浙江', 'ja': '浙江', 'ko': '저장', 'en': 'Zhejiang'},
  '山东': {'zh-TW': '山東', 'yue-Hant': '山東', 'ja': '山東', 'ko': '산둥', 'en': 'Shandong'},
  '四川': {'zh-TW': '四川', 'yue-Hant': '四川', 'ja': '四川', 'ko': '쓰촨', 'en': 'Sichuan'},
  '湖北': {'zh-TW': '湖北', 'yue-Hant': '湖北', 'ja': '湖北', 'ko': '후베이', 'en': 'Hubei'},
  '湖南': {'zh-TW': '湖南', 'yue-Hant': '湖南', 'ja': '湖南', 'ko': '후난', 'en': 'Hunan'},
  '河南': {'zh-TW': '河南', 'yue-Hant': '河南', 'ja': '河南', 'ko': '허난', 'en': 'Henan'},
  '河北': {'zh-TW': '河北', 'yue-Hant': '河北', 'ja': '河北', 'ko': '허베이', 'en': 'Hebei'},
  '福建': {'zh-TW': '福建', 'yue-Hant': '福建', 'ja': '福建', 'ko': '푸젠', 'en': 'Fujian'},
  '安徽': {'zh-TW': '安徽', 'yue-Hant': '安徽', 'ja': '安徽', 'ko': '안후이', 'en': 'Anhui'},
  '陕西': {'zh-TW': '陝西', 'yue-Hant': '陝西', 'ja': '陝西', 'ko': '산시', 'en': 'Shaanxi'},
  '辽宁': {'zh-TW': '遼寧', 'yue-Hant': '遼寧', 'ja': '遼寧', 'ko': '랴오닝', 'en': 'Liaoning'},
  '黑龙江': {'zh-TW': '黑龍江', 'yue-Hant': '黑龍江', 'ja': '黒竜江', 'ko': '헤이룽장', 'en': 'Heilongjiang'},
  '吉林': {'zh-TW': '吉林', 'yue-Hant': '吉林', 'ja': '吉林', 'ko': '지린', 'en': 'Jilin'},
  '山西': {'zh-TW': '山西', 'yue-Hant': '山西', 'ja': '山西', 'ko': '산시(山西)', 'en': 'Shanxi'},
  '江西': {'zh-TW': '江西', 'yue-Hant': '江西', 'ja': '江西', 'ko': '장시', 'en': 'Jiangxi'},
  '广西': {'zh-TW': '廣西', 'yue-Hant': '廣西', 'ja': '広西', 'ko': '광시', 'en': 'Guangxi'},
  '云南': {'zh-TW': '雲南', 'yue-Hant': '雲南', 'ja': '雲南', 'ko': '윈난', 'en': 'Yunnan'},
  '贵州': {'zh-TW': '貴州', 'yue-Hant': '貴州', 'ja': '貴州', 'ko': '구이저우', 'en': 'Guizhou'},
  '甘肃': {'zh-TW': '甘肅', 'yue-Hant': '甘肅', 'ja': '甘粛', 'ko': '간쑤', 'en': 'Gansu'},
  '海南': {'zh-TW': '海南', 'yue-Hant': '海南', 'ja': '海南', 'ko': '하이난', 'en': 'Hainan'},
  '内蒙古': {'zh-TW': '內蒙古', 'yue-Hant': '內蒙古', 'ja': '内モンゴル', 'ko': '내몽골', 'en': 'Inner Mongolia'},
  '新疆': {'zh-TW': '新疆', 'yue-Hant': '新疆', 'ja': '新疆', 'ko': '신장', 'en': 'Xinjiang'},
  '西藏': {'zh-TW': '西藏', 'yue-Hant': '西藏', 'ja': 'チベット', 'ko': '티베트', 'en': 'Tibet'},
  '宁夏': {'zh-TW': '寧夏', 'yue-Hant': '寧夏', 'ja': '寧夏', 'ko': '닝샤', 'en': 'Ningxia'},
  '青海': {'zh-TW': '青海', 'yue-Hant': '青海', 'ja': '青海', 'ko': '칭하이', 'en': 'Qinghai'},
};

const Set<String> _kFullwidthColonLangs = {
  'zh-TW',
  'yue-Hant',
  'wuu-Hans',
  'wuu-Hant',
  'nan-TW',
  'ja',
};

/// 查詢固定統一介面術語（未命中返回 null）。
String? lookupUnifiedUiTerm(String src, String langCode) =>
    kUnifiedUiTerms[src]?[langCode];

/// 查詢 IP 屬地國家／地區簡稱（先歸一化再查表，未命中返回 null）。
String? lookupIpShortRegion(String rawRegion, String langCode) {
  final normalized = normalizeIpRegion(rawRegion);
  return kIpShortRegions[normalized]?[langCode];
}

/// 依目標語言慣例格式化 IP 屬地輸出字串。
String formatIpLocation(String label, String region, String langCode) {
  final sep = _kFullwidthColonLangs.contains(langCode) ? '：' : ': ';
  return '$label$sep$region';
}

/// 產生附加於翻譯 system prompt 的統一術語與 IP 屬地簡稱規則。
String buildUnifiedTermsPromptRule({
  required bool unifiedTermsEnabled,
  required bool hasIpLocation,
}) {
  if (!unifiedTermsEnabled && !hasIpLocation) return '';
  final parts = <String>[];
  if (unifiedTermsEnabled) {
    parts.add(
      '**特定术语统一**：同一批次及同一界面内反复出现的界面术语'
      '（如「IP属地」「弹幕」「投币」「一键三连」「稍后再看」「合集」「充电」等）'
      '必须使用完全一致的固定译法，严禁同批混用不同近义词'
      '（例如不能同一评论区有时译成「所在地」、有时译成「属地」）。',
    );
  }
  if (unifiedTermsEnabled || hasIpLocation) {
    parts.add(
      '**IP属地简称规则**：翻译 IP 属地中的国家或地区时，一律使用最简短的通用简称'
      '（如 US、UK、UAE、Hong Kong、Macau、Taiwan、アメリカ、イギリス、香港、マカオ、台湾），'
      '严禁使用冗长正式国名；中国香港、中国澳门、中国台湾一律简化译为香港、澳门、台湾'
      '（不要带「中国／China」前缀）。',
    );
  }
  return parts.join('\n');
}
