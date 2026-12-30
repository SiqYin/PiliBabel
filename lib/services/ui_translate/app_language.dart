import 'package:PiliPlus/utils/zh_search_compat.dart';

/// 应用/翻译目标语言模型。
///
/// [name] 用该语言的“自称/原语写法”显示在界面上（如 English、日本語、粵語）；
/// [toModel] 是发给翻译模型的提示词（含书写系统、地区用字规范等“只让 AI 知道、
/// 不显示给用户”的说明）；[chineseFamily] 标记该语言属于中文家族（简繁、粤、吴、
/// 闽南等）。它**不只是展示标记**：字幕校验据它决定「译文里出现汉字算不算正常」
/// （`SubtitleTranslationOutput.targetUsesHan`），所以「用罗马字书写、一个汉字都
/// 不许有」的白话字台湾闽南语刻意不标。
///
/// **注意**：是否跳过翻译只看 `UiTranslateService.isSourceLanguage`，也就是
/// **只有简体中文**（B 站原文语言）跳过；繁体中文、粤语、吴语、闽南语虽然
/// chineseFamily 也是 true，但它们不是原文，仍然要调用 API 翻译。
class AppLanguage {
  const AppLanguage(
    this.code,
    this.name,
    this.toModel, {
    this.chineseFamily = false,
    this.script,
    this.nativeScript,
    this.official = true,
    this.variantOf,
  });

  final String code;
  final String name;
  final String toModel;
  final bool chineseFamily;

  /// 字形规范：`'Hans'`（简体）/ `'Hant'`（繁體）/ `null`（非中文家族，不限字形）。
  ///
  /// 只管「字形」，不管方言——粤语 / 吴语 / 闽南语各自都有 Hans 与 Hant 两档。
  final String? script;

  /// B 站官方 Index-Translate 清单是否覆盖本语言。
  ///
  /// **只影响界面提示，不影响「能不能选」** —— 两个引擎共用同一份清单。
  /// 官方清单外的只有我们自己加的那几种（繁體中文、吴语、闽南语、壮语）。
  final bool official;

  /// 是否为**从右到左书写的语言**（界面需要镜像适配）。
  ///
  /// 判据（3.7.9）：
  /// * 主代码是 `ar`（阿拉伯语）、`he`（希伯来语）、`ug`（维吾尔——我国规范
  ///   用阿拉伯字母书写，从右向左）；
  /// * 扩展代码的文字系统后缀是 `arab` / `hebr` / `thaa` / `syrc`。
  ///   注意 `urd-latn` 这类**拉丁转写**不是 RTL——后缀判定天然排除。
  bool get isRtl {
    final c = code.toLowerCase();
    if (c == 'ar' || c == 'he' || c == 'ug') return true;
    final parts = c.split('-');
    if (parts.length < 2) return false;
    return const {'arab', 'hebr', 'thaa', 'syrc'}.contains(parts.last);
  }

  /// 变体所属的组，值是**基准条目的 [name]**。
  ///
  /// 官方自己就把地区 / 字形变体拆成了独立条目（阿拉伯语 5 条、库尔德语 3 条、
  /// 塞尔维亚语 2 条…）。语言选择器据此把它们折叠进一组，既守住「从分不从合」，
  /// 又不至于把列表撑得没法看。基准条目本身留空。
  final String? variantOf;

  /// 该语言的「专属文字」标识（见 [looksLikeNativeScript]）。
  ///
  /// 用来判断一段文本**本来就用目标语言书写**，从而跳过翻译。只给
  /// 文字与语言一一对应的语言配；拉丁 / 西里尔 / 阿拉伯字母被多个语言共用，
  /// 一律不配。
  final String? nativeScript;

  /// 是否要求译文**一个汉字都不能有**（纯罗马字目标，目前只有白话字台湾闽南语）。
  ///
  /// 它不只是提示词层面的约定：界面翻译拿到译文后会据此复核，出现汉字即判
  /// 「没翻好」并重发一次（见 `UiTranslateService._builtinTranslate`），
  /// 避免简体/繁体原文被整段或半段照抄进译文。
  bool get latinOnly => code == 'nan-TW-latn';

  /// 是否要求译文严格使用**传统蒙文**（回鹘体蒙古文 Unicode U+1800–U+18AF）。
  ///
  /// 模型在遇到 `mn-Mong` 时常退化成西里尔蒙文或保留汉字原文，
  /// 界面与字幕翻译拿到译文后会据此复核并重发纠正一次。
  bool get mongolianScriptOnly => code == 'mn-Mong';

  /// 是否为**拉丁维文（ULY 2008）**目标语言（LTR 从左向右显示，经按需转写器自传统维文转写）。
  bool get uyghurLatinScriptOnly => code == 'ug-Latn';

  /// 是否为**英文（肖伯纳字母）**目标语言（Unicode U+10450–U+1047F，经按需转写器自英文转写）。
  bool get shavianScriptOnly => code == 'en-Shaw';

  /// 追加到系统提示词里的**字形硬约束**，用目标字形本身书写。
  ///
  /// 为什么要单独写一段：系统提示词通篇是简体，翻繁體目标时会把模型带偏，
  /// 输出里就夹杂简体字（反之亦然）。用目标字形把约束再说一遍，并给出高频
  /// 易错字的对照表——模型对「具体字符」的约束比对「请用繁体」敏感得多。
  String get scriptRule => switch (script) {
    'Hans' => hansScriptRule,
    'Hant' => hantScriptRule,
    _ => '',
  };
}

/// 简体目标的字形硬约束（**用简体书写**，避免提示词自身把模型带向繁體）。
///
/// 只列代表性易错字做示范；真正的兜底是 [normalizeScript] 的确定性替换。
const String hansScriptRule =
    '【字形硬约束·最高优先级】全文只能使用简体中文字形，一个繁体字形都不能出现。'
    '例如「這、個、們、說、時、會、來、為、國、學、對、開、關、無、與、書、長、門、'
    '問、間、見、觀、頭、電、話、車、東、語、譯、試、請、謝、讓、記、認、識、該、'
    '樂、師、體、點、麼、樣、過、還、進、邊、嗎、應、處、實、現、義、議、論、設、'
    '備、員、團、圖、標、風、魚、鳥、機、極、計、節、經、舉、劇、覺、軍、類、龍」'
    '都必须写成对应的简体字形'
    '（这、个、们、说、时、会、来、为、国、学、对、开、关、无、与、书、长、门、问、'
    '间、见、观、头、电、话、车、东、语、译、试、请、谢、让、记、认、识、该、乐、'
    '师、体、点、么、样、过、还、进、边、吗、应、处、实、现、义、议、论、设、备、'
    '员、团、图、标、风、鱼、鸟、机、极、计、节、经、举、剧、觉、军、类、龙）。'
    '输出前逐字自查一遍：只要发现一个繁体字形，就改成对应的简体字形。';

/// 繁體目标的字形硬约束（**用繁體书写**，避免提示词自身把模型带向简体）。
const String hantScriptRule =
    '【字形硬約束·最高優先級】全文只能使用繁體中文字形，一個簡體字形都不能出現。'
    '例如「这、个、们、说、时、会、来、为、国、学、对、开、关、无、与、书、长、门、'
    '问、间、见、观、头、电、话、车、东、语、译、试、请、谢、让、记、认、识、该、'
    '乐、师、体、点、么、样、过、还、进、边、吗、应、处、实、现、义、议、论、设、'
    '备、员、团、图、标、风、鱼、鸟、机、极、计、节、经、举、剧、觉、军、类、龙」'
    '都必須寫成對應的繁體字形'
    '（這、個、們、說、時、會、來、為、國、學、對、開、關、無、與、書、長、門、問、'
    '間、見、觀、頭、電、話、車、東、語、譯、試、請、謝、讓、記、認、識、該、樂、'
    '師、體、點、麼、樣、過、還、進、邊、嗎、應、處、實、現、義、議、論、設、備、'
    '員、團、圖、標、風、魚、鳥、機、極、計、節、經、舉、劇、覺、軍、類、龍）。'
    '輸出前逐字自查一遍：只要發現一個簡體字形，就改成對應的繁體字形。';

/// 「简体 -> 繁體」高频字对照表。
///
/// **只收一对一、无歧义的字。** 刻意不收「发/發髮」「里/裡」「面/麵」「干/乾幹」
/// 「只/隻」「台/臺」「云/雲」「后/後」这类一对多或依上下文变化的字——
/// 字符级替换会把「头发」错改成「頭發」、把「人云亦云」错改成「人雲亦雲」，
/// 那种"修"比不修更糟。宁可少改，不能改错。
const Map<String, String> _hansToHant = <String, String>{
  '这': '這', '个': '個', '们': '們', '说': '說', '时': '時', '会': '會',
  '来': '來', '为': '為', '国': '國', '学': '學', '对': '對', '开': '開',
  '关': '關', '无': '無', '与': '與', '书': '書', '长': '長', '门': '門',
  '问': '問', '间': '間', '见': '見', '观': '觀', '头': '頭', '电': '電',
  '话': '話', '车': '車', '东': '東', '语': '語', '译': '譯', '试': '試',
  '请': '請', '谢': '謝', '让': '讓', '记': '記', '认': '認', '识': '識',
  '该': '該', '乐': '樂', '师': '師', '体': '體', '点': '點', '么': '麼',
  '样': '樣', '过': '過', '还': '還', '进': '進', '边': '邊', '吗': '嗎',
  '应': '應', '处': '處', '实': '實', '现': '現', '义': '義', '议': '議',
  '论': '論', '设': '設', '备': '備', '员': '員', '团': '團', '图': '圖',
  '标': '標', '风': '風', '鱼': '魚', '鸟': '鳥', '机': '機', '极': '極',
  '计': '計', '节': '節', '结': '結', '经': '經', '举': '舉', '剧': '劇',
  '觉': '覺', '军': '軍', '类': '類', '联': '聯', '练': '練', '领': '領',
  '龙': '龍', '录': '錄', '乱': '亂', '罗': '羅', '马': '馬', '买': '買',
  '卖': '賣', '满': '滿', '难': '難', '农': '農', '气': '氣', '钱': '錢',
  '亲': '親', '轻': '輕', '区': '區', '权': '權', '万': '萬', '网': '網',
  '务': '務', '习': '習', '线': '線', '乡': '鄉', '写': '寫', '许': '許',
  '选': '選', '压': '壓', '药': '藥', '业': '業', '亿': '億', '艺': '藝',
  '营': '營', '优': '優', '邮': '郵', '预': '預', '远': '遠', '愿': '願',
  '约': '約', '运': '運', '杂': '雜', '责': '責', '战': '戰', '张': '張',
  '争': '爭', '证': '證', '职': '職', '种': '種', '专': '專', '转': '轉',
  '装': '裝', '总': '總', '组': '組', '党': '黨', '灯': '燈', '敌': '敵',
  '递': '遞', '独': '獨', '断': '斷', '队': '隊', '儿': '兒', '妇': '婦',
  '刚': '剛', '钢': '鋼', '给': '給', '汉': '漢', '号': '號', '护': '護',
  '华': '華', '画': '畫', '怀': '懷', '欢': '歡', '环': '環', '击': '擊',
  '济': '濟', '价': '價', '艰': '艱', '检': '檢', '简': '簡', '将': '將',
  '奖': '獎', '讲': '講', '胶': '膠', '较': '較', '阶': '階', '紧': '緊',
  '惊': '驚', '竞': '競', '据': '據', '块': '塊', '矿': '礦', '没': '沒',
  '脑': '腦', '拟': '擬', '齐': '齊', '岂': '豈', '迁': '遷', '浅': '淺',
  '抢': '搶', '桥': '橋', '庆': '慶', '穷': '窮', '劝': '勸', '荣': '榮',
  '伤': '傷', '绍': '紹', '声': '聲', '胜': '勝', '势': '勢', '术': '術',
  '树': '樹', '数': '數', '帅': '帥', '顺': '順', '虽': '雖', '岁': '歲',
  '孙': '孫', '条': '條', '听': '聽', '铁': '鐵', '统': '統', '卫': '衛',
  '温': '溫', '闻': '聞', '稳': '穩', '误': '誤', '牺': '犧', '戏': '戲',
  '鲜': '鮮', '险': '險', '献': '獻', '响': '響', '项': '項', '协': '協',
  '兴': '興', '续': '續', '严': '嚴', '阳': '陽', '养': '養', '医': '醫',
  '仪': '儀', '阴': '陰', '银': '銀', '拥': '擁', '犹': '猶', '渔': '漁',
  '屿': '嶼', '圆': '圓', '缘': '緣', '跃': '躍', '灾': '災', '则': '則',
  '泽': '澤', '赠': '贈', '赵': '趙', '针': '針', '诊': '診', '阵': '陣',
  '郑': '鄭', '织': '織', '执': '執', '纸': '紙', '质': '質', '终': '終',
  '众': '眾', '昼': '晝', '猪': '豬', '诸': '諸', '嘱': '囑', '筑': '築',
  '庄': '莊', '壮': '壯', '状': '狀', '资': '資', '纵': '縱', '钻': '鑽',
  '测': '測', '词': '詞', '读': '讀', '谁': '誰', '课': '課', '谈': '談',
  '调': '調', '产': '產', '亚': '亞', '爱': '愛', '办': '辦', '报': '報',
  '变': '變', '补': '補', '财': '財', '参': '參', '层': '層', '场': '場',
  '陈': '陳', '称': '稱', '迟': '遲', '齿': '齒', '虫': '蟲', '触': '觸',
  '传': '傳', '创': '創', '纯': '純', '从': '從', '达': '達', '带': '帶',
  '单': '單', '担': '擔', '胆': '膽', '弹': '彈', '档': '檔', '岛': '島',
  '导': '導', '盗': '盜', '顶': '頂', '订': '訂', '动': '動', '冻': '凍',
  '夺': '奪', '鹅': '鵝', '额': '額', '罚': '罰', '烦': '煩', '贩': '販',
  '饭': '飯', '访': '訪', '纺': '紡', '飞': '飛', '废': '廢', '费': '費',
  '纷': '紛', '奋': '奮', '愤': '憤', '丰': '豐', '疯': '瘋', '凤': '鳳',
  '肤': '膚', '抚': '撫', '辅': '輔', '赋': '賦', '负': '負', '盖': '蓋',
  '赶': '趕', '纲': '綱', '岗': '崗', '沟': '溝', '构': '構', '购': '購',
  '够': '夠', '顾': '顧', '馆': '館', '惯': '慣', '广': '廣', '归': '歸',
  '规': '規', '柜': '櫃', '贵': '貴', '挥': '揮', '辉': '輝', '货': '貨',
  '鸡': '雞', '积': '積', '际': '際', '剂': '劑', '继': '繼', '纪': '紀',
  '夹': '夾', '监': '監', '坚': '堅', '荐': '薦', '剑': '劍', '舰': '艦',
  '渐': '漸', '践': '踐', '鉴': '鑑', '键': '鍵', '酱': '醬', '娇': '嬌',
  '骄': '驕', '缴': '繳', '洁': '潔', '谨': '謹', '劲': '勁', '旧': '舊',
  '惧': '懼', '绝': '絕', '凯': '凱', '颗': '顆', '库': '庫', '夸': '誇',
  '亏': '虧', '扩': '擴', '兰': '蘭', '拦': '攔', '栏': '欄', '烂': '爛',
  '劳': '勞', '垒': '壘', '泪': '淚', '离': '離', '礼': '禮', '丽': '麗',
  '厉': '厲', '励': '勵', '莲': '蓮', '连': '連', '怜': '憐', '炼': '煉',
  '粮': '糧', '两': '兩', '辆': '輛', '疗': '療', '猎': '獵', '邻': '鄰',
  '灵': '靈', '岭': '嶺', '笼': '籠', '卢': '盧', '芦': '蘆', '炉': '爐',
  '陆': '陸', '滤': '濾', '络': '絡', '妈': '媽', '骂': '罵', '迈': '邁',
  '麦': '麥', '猫': '貓', '贸': '貿', '闷': '悶', '梦': '夢', '谜': '謎',
  '绵': '綿', '灭': '滅', '鸣': '鳴', '谋': '謀', '亩': '畝', '纳': '納',
  '挠': '撓', '闹': '鬧', '浓': '濃', '诺': '諾', '欧': '歐', '盘': '盤',
  '庞': '龐', '赔': '賠', '喷': '噴', '鹏': '鵬', '骗': '騙', '飘': '飄',
  '贫': '貧', '频': '頻', '评': '評', '苹': '蘋', '泼': '潑', '扑': '撲',
  '铺': '鋪', '谱': '譜', '骑': '騎', '启': '啟', '弃': '棄', '枪': '槍',
  '墙': '牆', '倾': '傾', '琼': '瓊', '驱': '驅', '趋': '趨', '却': '卻',
  '确': '確', '扰': '擾', '热': '熱', '绒': '絨', '软': '軟', '锐': '銳',
  '洒': '灑', '伞': '傘', '丧': '喪', '扫': '掃', '涩': '澀', '杀': '殺',
  '纱': '紗', '晒': '曬', '闪': '閃', '陕': '陝', '赏': '賞', '烧': '燒',
  '摄': '攝', '审': '審', '肾': '腎', '绳': '繩', '圣': '聖', '诗': '詩',
  '湿': '濕', '蚀': '蝕', '驶': '駛', '适': '適', '释': '釋', '饰': '飾',
  '视': '視', '寿': '壽', '兽': '獸', '竖': '豎', '双': '雙', '丝': '絲',
  '饲': '飼', '诉': '訴', '随': '隨', '损': '損', '缩': '縮', '锁': '鎖',
  '态': '態', '摊': '攤', '滩': '灘', '坛': '壇', '叹': '嘆', '汤': '湯',
  '烫': '燙', '涛': '濤', '讨': '討', '腾': '騰', '题': '題', '厅': '廳',
  '铜': '銅', '驼': '駝', '袜': '襪', '弯': '彎', '韦': '韋', '违': '違',
  '围': '圍', '维': '維', '伟': '偉', '纬': '緯', '呜': '嗚', '雾': '霧',
  '细': '細', '虾': '蝦', '峡': '峽', '狭': '狹', '吓': '嚇', '闲': '閒',
  '贤': '賢', '显': '顯', '县': '縣', '宪': '憲', '详': '詳', '萧': '蕭',
  '销': '銷', '晓': '曉', '携': '攜', '泻': '瀉', '虚': '虛', '绪': '緒',
  '轩': '軒', '悬': '懸', '寻': '尋', '询': '詢', '训': '訓', '讯': '訊',
  '逊': '遜', '鸦': '鴉', '讶': '訝', '颜': '顏', '阎': '閻', '厌': '厭',
  '验': '驗', '杨': '楊', '扬': '揚', '谣': '謠', '爷': '爺', '页': '頁',
  '叶': '葉', '遗': '遺', '忆': '憶', '异': '異', '樱': '櫻', '婴': '嬰',
  '鹰': '鷹', '蝇': '蠅', '赢': '贏', '颖': '穎', '佣': '傭', '忧': '憂',
  '誉': '譽', '渊': '淵', '园': '園', '钥': '鑰', '阅': '閱', '韵': '韻',
  '暂': '暫', '择': '擇', '贼': '賊', '诈': '詐', '债': '債', '斩': '斬',
  '栈': '棧', '涨': '漲', '账': '賬', '贞': '貞', '侦': '偵', '挣': '掙',
  '睁': '睜', '挚': '摯', '掷': '擲', '帜': '幟', '滞': '滯', '皱': '皺',
  '烛': '燭', '铸': '鑄', '驻': '駐', '赚': '賺', '锥': '錐', '坠': '墜',
  '综': '綜', '邹': '鄒', '诅': '詛',
};

/// 「繁體 -> 简体」对照表：由 [_hansToHant] 取逆得到。
///
/// 取逆成立的前提是 [_hansToHant] 的值两两不同（都是不同的繁體字形），
/// 所以反查不会有歧义。这样两张表永远同步，不会改一边忘一边。
final Map<String, String> _hantToHans = <String, String>{
  for (final entry in _hansToHant.entries) entry.value: entry.key,
};

/// 只读暴露「繁體 → 简体」一对一映射表，供 [GlossaryMatcher] 构建 O(1) 查表数组。
Map<String, String> get hantToHansTable => _hantToHans;

/// 按目标字形做一次确定性归一化，压掉模型偶发的串字形。
///
/// [script] 为 `'Hans'` / `'Hant'` 之外的任何值（含 null）时原样返回，
/// 所以非中文家族的语言完全不受影响。只替换 [_hansToHant] 里那些
/// 一对一、无歧义的字，宁可少改也不改错。
String normalizeScript(String text, String? script) {
  if (text.isEmpty) return text;
  final Map<String, String>? table = switch (script) {
    'Hans' => _hantToHans,
    'Hant' => _hansToHant,
    _ => null,
  };
  if (table == null) return text;
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(table[char] ?? char);
  }
  return buffer.toString();
}

/// 只出现在日文里的汉字字形（新字体与国字）：既不是简体的规范字形，
/// 也不是繁体的规范字形。命中任意一个，就说明这段文字不是简体中文。
const Set<String> _jaOnlyKanji = <String>{
  '検', '験', '権', '続', '読', '売', '実', '応', '円', '図', '帰', '済',
  '発', '変', '経', '総', '戦', '単', '団', '対', '帯', '広', '庁', '戸',
  '掲', '拡', '拠', '摂', '挙', '収', '沢', '択', '訳', '駅', '桜', '塩',
  '壊', '斉', '剤', '剣', '圏', '塁', '増', '髪', '齢', '徳', '恵', '篤',
  '辺', '弁', '亜', '悪', '圧', '囲', '稲', '絵', '蛍', '軽', '継', '剰',
  '壌', '嬢', '錠', '穣', '醸', '荘', '捜', '挿', '巣', '曽', '痩', '蔵',
  '贈', '臓', '滝', '弾', '遅', '鋳', '徴', '聴', '懲', '勅', '鎮', '塚',
  '逓', '鉄', '転', '伝', '闘', '弐', '悩', '脳', '覇', '拝', '廃', '抜',
  '浜', '払', '仏', '歩', '豊', '満', '黙', '薬', '様', '謡', '覧', '竜',
  '両', '緑', '隣', '涙', '戻', '霊', '隷', '暦', '錬', '労', '録',
};

/// 繁体专属字形：[_hansToHant] 的取值里，自己不是简体字的那些字形。
final Set<String> _hantOnlyKanji = <String>{
  for (final v in _hansToHant.values)
    if (!_hansToHant.containsKey(v)) v,
};

bool _isHanRune(int rune) =>
    (rune >= 0x4E00 && rune <= 0x9FFF) ||
    (rune >= 0x3400 && rune <= 0x4DBF) ||
    (rune >= 0xF900 && rune <= 0xFAFF) ||
    (rune >= 0x20000 && rune <= 0x2FA1F);

/// 文本里是否出现任何汉字（简体、繁体、扩展区都算）。
///
/// 与 [looksLikeSimplifiedChinese] 的区别：这里只问「有没有汉字」，
/// 不判断是简体还是繁体——白话字目标据此复核译文是否掺了汉字。
bool containsHan(String text) {
  for (final rune in text.runes) {
    if (_isHanRune(rune)) return true;
  }
  return false;
}

/// 文本里是否出现肖伯纳字母（Unicode U+10450–U+1047F）。
bool containsShavianScript(String text) {
  for (final rune in text.runes) {
    if (rune >= 0x10450 && rune <= 0x1047F) return true;
  }
  return false;
}

/// 文本里是否出现传统蒙文字母（Unicode U+1820–U+18AA / 扩展区 U+11660–U+1167F）。
bool containsMongolianScript(String text) {
  for (final rune in text.runes) {
    if ((rune >= 0x1820 && rune <= 0x18AA) ||
        (rune >= 0x11660 && rune <= 0x1167F)) {
      return true;
    }
  }
  return false;
}

/// 文本里是否出现西里尔字母（U+0400–U+04FF）。
bool containsCyrillic(String text) {
  for (final rune in text.runes) {
    if (rune >= 0x0400 && rune <= 0x04FF) return true;
  }
  return false;
}

/// 文本里是否出现阿拉伯/维吾尔字母（含扩展区与表现形式，不含纯标点/数字）。
bool containsArabicScript(String text) {
  for (final rune in text.runes) {
    if ((rune >= 0x0620 && rune <= 0x064A) ||
        (rune >= 0x066E && rune <= 0x06D3) ||
        (rune >= 0x06D5 && rune <= 0x06FF) ||
        (rune >= 0x0750 && rune <= 0x077F) ||
        (rune >= 0x08A0 && rune <= 0x08FF) ||
        (rune >= 0xFB50 && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFC)) {
      return true;
    }
  }
  return false;
}

/// 判断文本是不是简体中文写的。
///
/// 口径：含汉字，且不含日文假名或韩文谚文，也不含繁体专属字形或日文汉字
/// 新字体——也就是每个汉字都必须是简体字或繁简共享的传承字。
///
/// 只按字形判、不看词义，所以极个别纯汉字的日文（恰好每个字都是传承字）
/// 会漏判成中文；但那种情况在中文里的写法基本一致，搜出来的结果差不多，
/// 不用特意去处理。
/// 判断文本是否用**中文脚本**书写（简体或繁體字形都算）。
///
/// 与 [looksLikeSimplifiedChinese] 的区别：这里接受繁體专属字形——
/// 搜索词是繁體时它同样就是接口要的"中文原文"（B 站内容简繁并存），
/// 不能当成外语送去 AI 回译；简繁兼容由检索侧的确定性变体（zhSearchVariants）
/// 处理。日文独有字/假名/谚文仍然排除：日文汉字搜索词依旧要走翻译。
bool looksLikeChineseScript(String text) {
  var hasHan = false;
  for (final rune in text.runes) {
    // 日文假名（含半角片假名）、韩文谚文：直接排除
    if ((rune >= 0x3040 && rune <= 0x30FF) ||
        (rune >= 0xFF66 && rune <= 0xFF9D) ||
        (rune >= 0xAC00 && rune <= 0xD7AF) ||
        (rune >= 0x1100 && rune <= 0x11FF) ||
        (rune >= 0x3130 && rune <= 0x318F)) {
      return false;
    }
    if (!_isHanRune(rune)) continue;
    hasHan = true;
    final ch = String.fromCharCode(rune);
    if (_jaOnlyKanji.contains(ch)) {
      return false;
    }
  }
  return hasHan;
}

bool looksLikeSimplifiedChinese(String text) {
  var hasHan = false;
  for (final rune in text.runes) {
    // 日文假名（含半角片假名）、韩文谚文：直接排除
    if ((rune >= 0x3040 && rune <= 0x30FF) ||
        (rune >= 0xFF66 && rune <= 0xFF9D) ||
        (rune >= 0xAC00 && rune <= 0xD7AF) ||
        (rune >= 0x1100 && rune <= 0x11FF) ||
        (rune >= 0x3130 && rune <= 0x318F)) {
      return false;
    }
    if (!_isHanRune(rune)) continue;
    hasHan = true;
    final ch = String.fromCharCode(rune);
    if (_hantOnlyKanji.contains(ch) || _jaOnlyKanji.contains(ch)) {
      return false;
    }
  }
  return hasHan;
}

/// 判断文本是否**本来就用目标语言书写**（据此跳过翻译）。
///
/// 只收录「文字 ↔ 语言一一对应」的：日文假名、韩文谚文、泰文、藏文、希伯来文。
/// 拉丁字母 / 西里尔字母 / 阿拉伯字母被多个语言共用（英法德西、俄乌蒙、
/// 阿拉伯与维吾尔），一概不收——否则会把「法语标题」误判成「已经是英语」
/// 而不翻，那是实打实的回归。
///
/// 典型场景：日语界面里，一个**通篇**日语的视频标题（含假名）不需要翻译，
/// 原样显示即可，既省 token，也避免模型把专有名词译歪。
bool looksLikeNativeScript(String text, String? nativeScript) {
  if (text.isEmpty || nativeScript == null) return false;
  // 只出现**一个**目标文字的字，不能说明整条就是该语言写的。
  // 中英混杂的标题、一半中文一半日语的标题，只要混进一个假名就会被判成「已是日语」
  // 而整条跳过翻译 —— 用户要的是「即使一部分本身就是目标语言，也照样全文翻译」。
  // 因此按**占比**判：目标文字占全部有效字符的六成以上才算「本来就用该语言书写」。
  var matched = 0;
  var total = 0;
  for (final rune in text.runes) {
    final matchedFlag = switch (nativeScript) {
      // 平假名 + 片假名 + 半角片假名
      'kana' =>
        (rune >= 0x3040 && rune <= 0x30FF) ||
            (rune >= 0xFF66 && rune <= 0xFF9D),
      // 谚文音节 + 字母 + 兼容字母
      'hangul' =>
        (rune >= 0xAC00 && rune <= 0xD7AF) ||
            (rune >= 0x1100 && rune <= 0x11FF) ||
            (rune >= 0x3130 && rune <= 0x318F),
      'thai' => rune >= 0x0E00 && rune <= 0x0E7F,
      'tibetan' => rune >= 0x0F00 && rune <= 0x0FFF,
      'hebrew' => rune >= 0x0590 && rune <= 0x05FF,
      'mongolian' =>
        (rune >= 0x1820 && rune <= 0x18AA) ||
            (rune >= 0x11660 && rune <= 0x1167F),
      'shavian' => rune >= 0x10450 && rune <= 0x1047F,
      _ => false,
    };
    final ch = String.fromCharCode(rune);
    // 空白与常见标点不计入分母，否则「Hello, 世界!」这类会被标点稀释
    final isBlank = ch.trim().isEmpty ||
        (rune >= 0x1800 && rune <= 0x180F) ||
        '，。！？、；：（）「」『』【】《》…—～·.,!?;:()[]{}"\'`~-'.contains(ch);
    if (!isBlank) total++;
    if (matchedFlag) matched++;
  }
  if (total == 0) return false;
  return matched * 100 >= total * 60;
}

/// 排序：置顶组按固定顺序（简中、繁中、英、日、韩、粵語、简吴、繁吴、
/// Tâi-gí、臺灣閩南語）；其余语言按其英文名首字母 A–Z 排序（界面显示各自原语）。
///
/// **变体分组（`variantOf`）我们自己的条目也要标**，不能只标官方那几组：
/// 简体中文↔繁體中文、简体吴语↔繁體吳語、Tâi-gí↔臺灣閩南語
/// 都是「同一语种、不同字形或地区」，与官方拆阿拉伯语 / 塞尔维亚语变体是同一回事，
/// 选择器里应当成组显示（基准条目的 name 即组键，基准条目本身无需标注）。
const List<AppLanguage> appLanguages = <AppLanguage>[
  // ===== 置顶组（固定顺序）=====
  AppLanguage(
    'zh-CN',
    '简体中文',
    '简体中文（中国大陆用语规范；与原文一致，直接显示原文，不调用翻译 API）',
    chineseFamily: true,
    script: 'Hans',
  ),
  AppLanguage(
    'zh-TW',
    '繁體中文',
    '中國台灣地區繁體中文。請將中國大陸簡體中文原文轉換為中國台灣地區繁體中文；嚴格遵循中國台灣地區教育部門《國字標準字體表》及辭典的正體字形、用字和詞彙。使用當地慣用詞；不得輸出簡體字，不得混入粵語、吳語或閩南語詞彙。',
    chineseFamily: true,
    script: 'Hant',
    official: false,
    variantOf: '简体中文',
  ),
  AppLanguage('en', 'English', 'English'),
  AppLanguage(
    'en-Shaw',
    'English (Shavian)',
    'English',
    nativeScript: 'shavian',
    official: false,
    variantOf: 'English',
  ),
  AppLanguage('ja', '日本語', '日本語', nativeScript: 'kana'),
  AppLanguage('ko', '한국어', '한국어', nativeScript: 'hangul'),
  AppLanguage(
    'yue-Hant',
    '粵語',
    '香港粵語口語。請將中國大陸簡體中文原文改寫為自然地道的香港粵語書面白話，採用香港繁體字形及香港常用詞彙、語氣助詞與表達；**必須用繁體字書寫，不得出現簡體字**。遵循香港繁體中文用字習慣，不採用中國台灣地區專用詞彙；不得混入上海話/吳語或閩南語詞彙，也不要逐字硬譯成普通話句式。若原文為閩南語或吳語，仍須翻譯成香港粵語，不得將兩種方言內容接續混寫。',
    chineseFamily: true,
    script: 'Hant',
  ),
  AppLanguage(
    'wuu-Hans',
    '简体吴语',
    '目标语言是以上海话为基础的吴语，**必须用简体字书写，不得出现繁体字**。请把中国大陆简体中文原文翻译／改写成自然、连贯的上海话书面表达；以上海话为准，参考苏州话的词汇与语感，仅在上海话缺少自然说法时借鉴苏州话。每一条输出都必须是同一种连贯的上海吴语，不得混入闽南语、粤语或普通话句式；严禁把上海话和闽南语拼接成混合文本。输出前自查方言一致性与字形：不确定的词优先采用上海话常用说法，不要自行拼接其他方言；出现繁体字形一律改成简体。',
    chineseFamily: true,
    script: 'Hans',
    official: false,
  ),
  AppLanguage(
    'wuu-Hant',
    '繁體吳語',
    '目標語言是以上海話為基底的吳語，**必須用繁體字書寫，不得出現簡體字**。請把中國大陸簡體中文原文翻譯／改寫成自然、連貫的上海話書面表達；以上海話為準，參考蘇州話的詞彙與語感，僅在上海話缺少自然說法時借鑑蘇州話。繁體字形一律採用《古籍表繁體》（古籍表標準）規定的字形，不採用中國台灣地區教育部門字形標準。每條輸出都必須是同一種連貫的上海吳語，不得混入閩南語、粵語或普通話句式；嚴禁把上海話和閩南語拼接成混合文本。輸出前自查方言一致性與字形：出現簡體字形一律改成繁體。',
    chineseFamily: true,
    script: 'Hant',
    official: false,
    variantOf: '简体吴语',
  ),
  // 台湾闽南语（白话字）：系统内置名「台湾闽南语（白话字）」，界面显示自称 Tâi-gí，
  // 英文名 Taiwanese。与下面的 `nan-TW` 是同一语种的不同书写系统 —— 那条用汉字，
  // 这条**只用白话字（POJ）罗马字**，一个汉字都不许出现。
  //
  // **刻意不标 `chineseFamily`**：那个标记的真实作用是「译文里出现汉字算正常」
  // （见 `SubtitleTranslationOutput.targetUsesHan` 与照抄判定豁免）。POJ 目标一旦
  // 被当成中文家族，模型偷懒照抄中文也会被放行，正好违背这条语言的唯一硬要求。
  // 不标之后：`targetUsesHan` 返回 false，译文里出现任何汉字都会被判成「没翻」
  // 并重试，字幕轨也会被拒挂 —— 这才是我们要的。
  AppLanguage(
    'nan-TW-latn',
    'Tâi-gí',
    '中國台灣地區閩南語，以白話字（Pe̍h-ōe-jī，POJ）書寫，英文名 Taiwanese。'
    '請把原文完整翻譯成以 POJ 書寫的中國台灣地區閩南語。'
    '【硬約束·最高優先級】譯文只能由拉丁字母、聲調附加符號、連字號（-）與標點組成：'
    '一個漢字都不能出現 —— 簡體漢字、繁體漢字、日文漢字一律不許；'
    '不得漢羅夾用，不得在括號、引號或註釋裡附上漢字，也不得原樣保留原文的任何漢字。'
    '原文的人名、地名、作品名、專有名詞一律按閩南語讀音轉寫成 POJ，不得保留漢字原形。'
    '【必須逐句翻譯】原文是漢語、譯文必須是 POJ：不得整條不譯、不得只翻一部分、'
    '不得把原文的句子或詞組原樣抄進譯文。原文裡每一句都要有對應的 POJ 譯文。'
    '【詞彙與語法基準】用詞、語法與用字採中國台灣地區教育部《臺灣閩南語常用詞辭典》'
    '的通行說法，保持前後人稱與語氣一致。'
    '【代詞與所有格】必須這樣寫：我＝guá，你／妳＝lí，他／她／它＝i，'
    '我們＝lán（含聽者）或 gún（不含聽者），你們＝lín，他們＝in；'
    '所有格＝代詞＋ê，例如「我的」＝guá ê、「你的」＝lí ê、「他的」＝i ê、'
    '「我們的」＝lán ê、「你們的」＝lín ê。'
    '絕對不可以把「我的」寫成「Tâi-gí ê」這種拿語言名稱頂替人稱代詞的形態。'
    '【語言名稱不是譯文】「Tâi-gí」只是這個語言的名稱，不是任何詞語的譯法：'
    '除非原文本身就在說「台語／閩南語」這個概念，譯文中不得出現 Tâi-gí、Taiwanese、'
    '臺語、閩南語這類語言名稱。'
    '【聲調與連寫】聲調符號依 POJ 規範標在主要元音上（例：Tâi-gí、lí hó、'
    'chia̍h-pá--bē、guá ê）；同一個詞的音節之間用連字號連接，輕聲用雙連字號（--）。'
    '用詞與語法採中國台灣地區閩南語通行說法，不得混入華語、粵語或吳語詞彙。'
    '輸出前逐字自查：只要出現任何一個漢字、任何原樣保留的漢語片段，'
    '或任何語言名稱被當成譯文，就改寫成對應的 POJ 再輸出。',
    official: false,
    variantOf: '臺灣閩南語',
  ),

  AppLanguage(
    'nan-TW',
    '臺灣閩南語',
    '目標語言是中國台灣地區閩南語，**必須用繁體字書寫，不得出現簡體字**。請把中國大陸簡體中文原文翻譯／改寫成自然的中國台灣地區閩南語表達；嚴格採用中國台灣地區教育部門《臺灣閩南語常用詞辭典》及《國字標準字體表》的用字、正體字形與詞彙標準。保持一致的台灣閩南語，不得混入上海話/吳語或粵語詞彙；不確定的詞優先採用辭典規範，不要自行拼接其他方言。輸出前自查字形：出現簡體字形一律改成繁體。',
    chineseFamily: true,
    script: 'Hant',
    official: false,
  ),
  // ===== 其余语言（按英文名 A–Z）=====
  AppLanguage('ar', 'العربية', 'العربية (Arabic)'),
  AppLanguage('fil', 'Filipino', 'Filipino (Tagalog)'),
  AppLanguage('fr', 'Français', 'Français'),
  AppLanguage('de', 'Deutsch', 'Deutsch'),
  AppLanguage('he', 'עברית', 'עברית (Hebrew)', nativeScript: 'hebrew'),
  AppLanguage('hmn', 'Hmong', 'Hmong'),
  AppLanguage('id', 'Bahasa Indonesia', 'Bahasa Indonesia'),
  AppLanguage('it', 'Italiano', 'Italiano'),
  AppLanguage('ms', 'Bahasa Melayu', 'Bahasa Melayu'),
  AppLanguage('mn', 'Монгол', 'Монгол (Кириллица)'),
  AppLanguage(
    'mn-Mong',
    'ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ',
    '传统蒙文（回鹘体蒙古文 / ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ，Unicode U+1800–U+18AF）。'
        '【文字硬约束·最高优先级】全文只能使用传统蒙文字母（Unicode U+1800–U+18AF），'
        '按现代书面传统蒙文拼写从左到右横排输出；'
        '绝不可输出西里尔蒙文（如 Кирилл 字母 А–Я/Ө/Ү），也绝不可保留汉字或汉语拼音。',
    nativeScript: 'mongolian',
    official: false,
    variantOf: 'Монгол',
  ),
  AppLanguage('ru', 'Русский', 'Русский'),
  AppLanguage('es', 'Español', 'Español'),
  AppLanguage('th', 'ไทย', 'ไทย', nativeScript: 'thai'),
  AppLanguage('bo', 'བོད་སྐད་', 'བོད་སྐད་ (Tibetan)', nativeScript: 'tibetan'),
  AppLanguage('tr', 'Türkçe', 'Türkçe'),
  AppLanguage('ug', 'ئۇيغۇرچە', 'ئۇيغۇرچە (Uyghur)'),
  AppLanguage(
    'ug-Latn',
    'Uyghurche (Latin)',
    'ئۇيغۇرچە (Uyghur)',
    official: false,
    variantOf: 'ئۇيغۇرچە',
  ),
  AppLanguage('vi', 'Tiếng Việt', 'Tiếng Việt'),
  AppLanguage('za', 'Vahcuengh', 'Vahcuengh (Zhuang)', official: false),

  // ===== B 站官方 Index-Translate 清单补齐（由调研脚本从技术报告 Appendix C 生成，勿手改）=====
  // 官方拆出的地区/字形变体各自独立成条（`variantOf` 标出它属于哪一组），
  // 这是刻意的「从分不从合」。
  AppLanguage('pt', 'Português', 'Portuguese'),
  AppLanguage('nl', 'Nederlands', 'Dutch'),
  AppLanguage('pl', 'Polski', 'Polish'),
  AppLanguage('ro', 'Română', 'Romanian'),
  AppLanguage('sv', 'Svenska', 'Swedish'),
  AppLanguage('hi', 'हिन्दी', 'Hindi'),
  AppLanguage('ukr-cyrl', 'Українська', 'Ukrainian'),
  AppLanguage('fas-arab', 'فارسی', 'Persian'),
  AppLanguage('ces-latn', 'Čeština', 'Czech'),
  AppLanguage('ell-grek', 'Ελληνικά', 'Greek'),
  AppLanguage('dan-latn', 'Dansk', 'Danish'),
  AppLanguage('hun-latn', 'Magyar', 'Hungarian'),
  AppLanguage('fin-latn', 'Suomi', 'Finnish'),
  AppLanguage('nob-latn', 'Norsk bokmål', 'Norwegian Bokmål'),
  AppLanguage('slk-latn', 'Slovenčina', 'Slovak'),
  AppLanguage('bul-cyrl', 'Български', 'Bulgarian'),
  AppLanguage('bos-latn', 'Bosanski', 'Bosnian'),
  AppLanguage('cat-latn', 'Català', 'Catalan'),
  AppLanguage('ben-beng', 'বাংলা', 'Bengali'),
  AppLanguage('lit-latn', 'Lietuvių', 'Lithuanian'),
  AppLanguage('slv-latn', 'Slovenščina', 'Slovenian'),
  AppLanguage('ekk-latn', 'Eesti', 'Estonian'),
  AppLanguage('als-latn', 'Shqip', 'Albanian'),
  AppLanguage('lvs-latn', 'Latviešu', 'Latvian'),
  AppLanguage('azj-latn', 'Azərbaycanca', 'Azerbaijani'),
  AppLanguage('hrv-latn', 'Hrvatski', 'Croatian'),
  AppLanguage('tam-taml', 'தமிழ்', 'Tamil'),
  AppLanguage('npi-deva', 'नेपाली', 'Nepali'),
  AppLanguage('urd-arab', 'اردو', 'Urdu (Arabic script)'),
  AppLanguage('mkd-cyrl', 'Македонски', 'Macedonian'),
  AppLanguage('srp-cyrl', 'Српски', 'Serbian (Cyrillic)'),
  AppLanguage('mar-deva', 'मराठी', 'Marathi'),
  AppLanguage('kat-geor', 'ქართული', 'Georgian'),
  AppLanguage('mal-mlym', 'മലയാളം', 'Malayalam'),
  AppLanguage('kaz-cyrl', 'Қазақша', 'Kazakh'),
  AppLanguage('isl-latn', 'Íslenska', 'Icelandic'),
  AppLanguage('glg-latn', 'Galego', 'Galician'),
  AppLanguage('kan-knda', 'ಕನ್ನಡ', 'Kannada'),
  AppLanguage('ary-arab', 'العربية المغربية', 'Moroccan Arabic', variantOf: 'العربية'),
  AppLanguage('guj-gujr', 'ગુજરાતી', 'Gujarati'),
  AppLanguage('bel-cyrl', 'Беларуская', 'Belarusian'),
  AppLanguage('afr-latn', 'Afrikaans', 'Afrikaans'),
  AppLanguage('hye-armn', 'Հայերեն', 'Armenian'),
  AppLanguage('khm-khmr', 'ខ្មែរ', 'Khmer'),
  AppLanguage('eus-latn', 'Euskara', 'Basque'),
  AppLanguage('mya-mymr', 'မြန်မာ', 'Burmese'),
  AppLanguage('lat-latn', 'Latina', 'Latin'),
  AppLanguage('uzn-cyrl', 'Ўзбекча', 'Uzbek (Cyrillic)', variantOf: 'Oʻzbekcha'),
  AppLanguage('tel-telu', 'తెలుగు', 'Telugu'),
  AppLanguage('ory-orya', 'ଓଡ଼ିଆ', 'Odia'),
  AppLanguage('nno-latn', 'Nynorsk', 'Norwegian Nynorsk', variantOf: 'Norsk bokmål'),
  AppLanguage('uzn-latn', 'Oʻzbekcha', 'Uzbek (Latin)'),
  AppLanguage('swh-latn', 'Kiswahili', 'Swahili'),
  AppLanguage('sin-sinh', 'සිංහල', 'Sinhala'),
  AppLanguage('kir-cyrl', 'Кыргызча', 'Kyrgyz'),
  AppLanguage('som-latn', 'Soomaali', 'Somali'),
  AppLanguage('pan-guru', 'ਪੰਜਾਬੀ', 'Punjabi'),
  AppLanguage('arz-arab', 'العربية المصرية', 'Egyptian Arabic', variantOf: 'العربية'),
  AppLanguage('cym-latn', 'Cymraeg', 'Welsh'),
  AppLanguage('nrm-latn', 'Nouormand', 'Norman'),
  AppLanguage('pbt-arab', 'پښتو', 'Pashto'),
  AppLanguage('gle-latn', 'Gaeilge', 'Irish'),
  AppLanguage('srp-latn', 'Srpski', 'Serbian (Latin)', variantOf: 'Српски'),
  AppLanguage('hau-latn', 'Hausa', 'Hausa'),
  AppLanguage('ckb-arab', 'کوردیی ناوەندی', 'Central Kurdish', variantOf: 'Kurdî'),
  AppLanguage('mlt-latn', 'Malti', 'Maltese'),
  AppLanguage('tgk-cyrl', 'Тоҷикӣ', 'Tajik'),
  AppLanguage('kmr-latn', 'Kurdî', 'Northern Kurdish'),
  AppLanguage('bew-latn', 'Basa Betawi', 'Betawi'),
  AppLanguage('amh-ethi', 'አማርኛ', 'Amharic'),
  AppLanguage('lao-laoo', 'ລາວ', 'Lao'),
  AppLanguage('ltz-latn', 'Lëtzebuergesch', 'Luxembourgish'),
  AppLanguage('fry-latn', 'Frysk', 'Frisian'),
  AppLanguage('div-thaa', 'ދިވެހި', 'Dhivehi'),
  AppLanguage('epo-latn', 'Esperanto', 'Esperanto'),
  AppLanguage('kin-latn', 'Ikinyarwanda', 'Kinyarwanda'),
  AppLanguage('ars-arab', 'العربية النجدية', 'Najdi Arabic', variantOf: 'العربية'),
  AppLanguage('fao-latn', 'Føroyskt', 'Faroese'),
  AppLanguage('plt-latn', 'Malagasy', 'Malagasy'),
  AppLanguage('asm-beng', 'অসমীয়া', 'Assamese'),
  AppLanguage('snd-arab', 'سنڌي', 'Sindhi'),
  AppLanguage('xho-latn', 'isiXhosa', 'Xhosa'),
  AppLanguage('tuk-latn', 'Türkmençe', 'Turkmen'),
  AppLanguage('hat-latn', 'Kreyòl ayisyen', 'Haitian Creole'),
  AppLanguage('gla-latn', 'Gàidhlig', 'Scottish Gaelic'),
  AppLanguage('ceb-latn', 'Cebuano', 'Cebuano'),
  AppLanguage('ydd-hebr', 'ייִדיש', 'Yiddish'),
  AppLanguage('jav-latn', 'Basa Jawa', 'Javanese'),
  AppLanguage('bak-cyrl', 'Башҡортса', 'Bashkir'),
  AppLanguage('pap-latn', 'Papiamentu', 'Papiamento'),
  AppLanguage('mri-latn', 'Māori', 'Māori'),
  AppLanguage('tat-cyrl', 'Татарча', 'Tatar'),
  AppLanguage('hyw-armn', 'Հայերեն (արեւմտահայերեն)', 'Western Armenian'),
  AppLanguage('yor-latn', 'Yorùbá', 'Yoruba'),
  AppLanguage('zul-latn', 'isiZulu', 'Zulu'),
  AppLanguage('sdh-arab', 'کوردی خوارگ', 'Southern Kurdish', variantOf: 'Kurdî'),
  AppLanguage('smo-latn', 'Gagana Samoa', 'Samoan'),
  AppLanguage('cos-latn', 'Corsu', 'Corsican'),
  AppLanguage('hif-latn', 'Fiji Hindi', 'Fiji Hindi'),
  AppLanguage('sun-latn', 'Basa Sunda', 'Sundanese'),
  AppLanguage('nya-latn', 'Chichewa', 'Chichewa'),
  AppLanguage('ibo-latn', 'Igbo', 'Igbo'),
  AppLanguage('haw-latn', 'ʻŌlelo Hawaiʻi', 'Hawaiian'),
  AppLanguage('sot-latn', 'Sesotho', 'Sesotho'),
  AppLanguage('lus-latn', 'Mizo ṭawng', 'Mizo'),
  AppLanguage('sna-latn', 'chiShona', 'Shona'),
  AppLanguage('chv-cyrl', 'Чӑвашла', 'Chuvash'),
  AppLanguage('azb-arab', 'آذربایجان دیلی', 'South Azerbaijani'),
  AppLanguage('roh-latn', 'Rumantsch', 'Romansh'),
  AppLanguage('run-latn', 'Ikirundi', 'Kirundi'),
  AppLanguage('hin-latn', 'Hindi (Latin)', 'Hindi (Latin)', variantOf: 'हिन्दी'),
  AppLanguage('sah-cyrl', 'Саха тыла', 'Yakut'),
  AppLanguage('tir-ethi', 'ትግርኛ', 'Tigrinya'),
  AppLanguage('ast-latn', 'Asturianu', 'Asturian'),
  AppLanguage('oci-latn', 'Occitan', 'Occitan'),
  AppLanguage('cnh-latn', 'Hakha Chin', 'Hakha Chin'),
  AppLanguage('sme-latn', 'Davvisámegiella', 'Northern Sami'),
  AppLanguage('nds-latn', 'Plattdüütsch', 'Low German'),
  AppLanguage('oss-cyrl', 'Ирон', 'Ossetian'),
  AppLanguage('urd-latn', 'Urdu (Latin)', 'Urdu (Latin)', variantOf: 'اردو'),
  AppLanguage('gsw-latn', 'Schwiizerdütsch', 'Swiss German'),
  AppLanguage('anp-deva', 'अंगिका', 'Angika'),
  AppLanguage('apc-arab', 'العربية الشامية', 'Levantine Arabic', variantOf: 'العربية'),
  AppLanguage('gaz-latn', 'Afaan Oromoo', 'Oromo'),
  AppLanguage('nap-latn', 'Napulitano', 'Neapolitan'),
  AppLanguage('hsb-latn', 'Hornjoserbšćina', 'Upper Sorbian'),
  AppLanguage('hil-latn', 'Hiligaynon', 'Hiligaynon'),
  AppLanguage('kal-latn', 'Kalaallisut', 'Greenlandic'),
];

/// 默认应用语言：简体中文。
const AppLanguage defaultAppLanguage = AppLanguage(
  'zh-CN',
  '简体中文',
  '简体中文（中国大陆用语规范）',
  chineseFamily: true,
);

/// 语言搜索别名（3.8.1）：自称名是非拉丁文字（阿拉伯/希伯来/天城体等）时，
/// 用英文/中文别名也能搜到——维吾尔语的自称 'ئۇيغۇرچە' 没法用普通键盘直接打出。
/// 键一律小写；匹配走 contains。
///
/// **新增语言的固定清单（3.8.9）**：往 [appLanguages] 里加一条时，必须同时
/// 给它补别名，否则用户根本搜不到。特别是：
/// 1. 自称名带附加符号（如 `Tâi-gí`）时，普通键盘打不出来 → 要补**去调号**
///    的 ASCII 拼法（`tai-gi` / `taigi`）与英文名（`Taiwanese`）、书写系统名；
/// 2. 自称名是非拉丁文字时，至少补一个 ASCII 别名；
/// 3. 别名里放常见中文称呼，方便中文用户按中文搜。
/// `language_search_test.dart` 里有一条测试会对 [kAliasRequiredCodes] 里
/// 的每一条强制检查「至少有一个纯 ASCII 别名」，漏了会直接测试失败。
///
/// 为什么用白名单而不是「所有非 ASCII 自称名」：历史清单里日本語 / 한국어 /
/// Русский 等一大批自称名都没有别名（当年是逐个补的），一刀切会把上百条
/// 历史条目判死。新增语言时**把它的代码加进下面这个集合**即可。
const Set<String> kAliasRequiredCodes = <String>{
  'nan-TW-latn', // Tâi-gí：â / í 带调号，普通键盘打不出来
  'mn-Mong', // 传统蒙文：ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ 普通键盘打不出来
  'ug-Latn', // 拉丁维文（ULY）
  'en-Shaw', // 英文（肖伯纳字母）
};
const Map<String, List<String>> kLanguageSearchAliases = {
  'en-Shaw': [
    'english shavian',
    'shavian',
    'shaw',
    'shaw alphabet',
    '肖伯纳',
    '萧伯纳',
    '肖伯纳字母',
    '萧伯纳字母',
    '英文肖伯纳',
    '英语肖伯纳',
  ],
  'mn': ['mongolian', 'cyrillic mongolian', 'khalkha', '蒙古语', '西里尔蒙文', '蒙语'],
  'mn-Mong': [
    'traditional mongolian',
    'mongolian script',
    'mongolian',
    'hudum',
    'bichig',
    'mongol bichig',
    '传统蒙文',
    '传统蒙古文',
    '回鹘蒙文',
    '蒙文',
    '蒙古语',
  ],
  'ar': ['arabic', 'arabiya', '阿拉伯语', '阿拉伯'],
  'he': ['hebrew', '希伯来语', '希伯来'],
  'ug': ['uyghur', 'uighur', 'uyghurche', '维吾尔语', '维吾尔'],
  'ug-Latn': [
    'uyghur latin',
    'uly',
    'uyghurche',
    'uyghur',
    'uighur',
    '拉丁维文',
    '维吾尔语拉丁',
    '维文拉丁',
  ],
  'fas-arab': ['persian', 'farsi', '波斯语', '波斯'],
  'urd-arab': ['urdu', '乌尔都语'],
  'urd-latn': ['urdu', '乌尔都语'],
  'ckb-arab': ['kurdish', 'sorani', 'kurd', '库尔德语', '库尔德'],
  'kmr-latn': ['kurdish', 'kurmanji', '库尔德语'],
  'sdh-arab': ['kurdish', 'sorani', '库尔德语'],
  'pbt-arab': ['pashto', 'pushto', '普什图语'],
  'ary-arab': ['arabic', 'moroccan arabic', '摩洛哥阿拉伯语'],
  'arz-arab': ['arabic', 'egyptian arabic', '埃及阿拉伯语'],
  'ars-arab': ['arabic', 'najdi arabic', '内志阿拉伯语'],
  'apc-arab': ['arabic', 'levantine arabic', '黎凡特阿拉伯语'],
  'snd-arab': ['sindhi', '信德语'],
  'azb-arab': ['south azerbaijani', '南阿塞拜疆语'],
  'ydd-hebr': ['yiddish', '意第绪语'],
  'div-thaa': ['divehi', 'dhivehi', '迪维希语'],
  'bo': ['tibetan', '藏语', '藏文'],
  'th': ['thai', '泰语'],
  // 台湾闽南语（白话字）：自称 Tâi-gí 带 POJ 声调符号，普通键盘打不出来，
  // 所以「照着念的名字」（tâi-gí）、去调号的拼法（tai-gi / taigi）、英文名
  // （Taiwanese）、书写系统名（POJ / 白话字）与「闽南语」都要能搜到。
  'nan-TW-latn': [
    'tâi-gí',
    'tai-gi',
    'taigi',
    'tâi-uân-gí',
    'tai-uân-gi',
    'tai-oan-gi',
    'taiwanese',
    'poj',
    'pe̍h-ōe-jī',
    'peh-oe-ji',
    'hokkien',
    'holo',
    '台灣閩南語',
    '台湾闽南语',
    '台語',
    '閩南語',
  ],
  'mya-mymr': ['burmese', 'myanmar', '缅甸语'],
  'khm-khmr': ['khmer', 'cambodian', '高棉语'],
  'kat-geor': ['georgian', '格鲁吉亚语'],
  'hye-armn': ['armenian', '亚美尼亚语'],
  'hyw-armn': ['armenian', '西亚美尼亚语'],
  'amh-ethi': ['amharic', '阿姆哈拉语'],
  'tir-ethi': ['tigrinya', '提格雷尼亚语'],
  'ben-beng': ['bengali', 'bangla', '孟加拉语'],
  'asm-beng': ['assamese', '阿萨姆语'],
  'npi-deva': ['nepali', '尼泊尔语'],
  'mar-deva': ['marathi', '马拉地语'],
  'tam-taml': ['tamil', '泰米尔语'],
  'tel-telu': ['telugu', '泰卢固语'],
  'kan-knda': ['kannada', '卡纳达语'],
  'mal-mlym': ['malayalam', '马拉雅拉姆语'],
  'guj-gujr': ['gujarati', '古吉拉特语'],
  'pan-guru': ['punjabi', '旁遮普语'],
  'sin-sinh': ['sinhala', '僧伽罗语'],
  'ory-orya': ['odia', 'oriya', '奥里亚语'],
  'lao-laoo': ['lao', '老挝语'],
  'ukr-cyrl': ['ukrainian', '乌克兰语'],
  'bel-cyrl': ['belarusian', '白俄罗斯语'],
  'bul-cyrl': ['bulgarian', '保加利亚语'],
  'srp-cyrl': ['serbian', '塞尔维亚语'],
  'ell-grek': ['greek', '希腊语'],
  'hun-latn': ['hungarian', '匈牙利语'],
  'ces-latn': ['czech', '捷克语'],
};

/// 搜索折叠：小写 + 阿拉伯文字母变体归一。
///
/// 阿拉伯/维吾尔/波斯文字的同形异码字母（ي/ى/ی 三形 Yeh、ك/ک 两形 Kaf、
/// ه/ة/ە 三形 Heh、ؤ/ئ/ء Hamza）在不同键盘布局下产出不同码点，
/// 自称名逐码点比对会因此搜不到——归一后 contains 才稳定。
String foldLanguageSearch(String value) {
  var s = value.trim().toLowerCase();
  // 剥离不可见字符（3.8.2）：复制来的自称名常混入双向控制符/零宽字符
  // （RLM/LRM U+200F/U+200E、bidi isolates U+2066-2069、ZWSP、BOM、软连字符），
  // 肉眼不可见却让 contains 失配——「照着自称名打也搜不到」的主因之一。
  s = s.replaceAll(
    RegExp('[​-‏‪-‮⁦-⁩﻿­]'),
    '',
  );
  const folded = {
    'ي': 'ي', 'ى': 'ي', 'ی': 'ي', // ي ى ی
    'ك': 'ك', // ك
    'ة': 'ه', 'ه': 'ه', 'ە': 'ه', // ة ه ە
    'ؤ': 'ء', 'ئ': 'ء', 'ء': 'ء', // ؤ ئ ء
  };
  s = s.replaceAllMapped(
    RegExp('[يىیكةهەؤئء]'),
    (m) => folded[m.group(0)] ?? m.group(0)!,
  );
  // 简繁字形归一（3.9.5）：语言名里简繁并存（简体中文/繁體中文、吴语/吳語），
  // 用户用哪种字形打字都得能搜到——两侧同归到简体形再比对。
  return zhToHans(s);
}

/// 首强方向字符检测（3.8.2）：字符串首个强方向字符是否为 RTL。
/// 跳过中性字符（标点/数字/空格/不可见符号）；无强方向字符返回 false。
bool firstStrongIsRtl(String value) {
  for (final ch in value.runes) {
    // 强 RTL：希伯来/阿拉伯/叙利亚/狄维希等区块 + RLM。
    if ((ch >= 0x0590 && ch <= 0x05FF) || // Hebrew
        (ch >= 0x0600 && ch <= 0x06FF) || // Arabic
        (ch >= 0x0700 && ch <= 0x074F) || // Syriac
        (ch >= 0x0750 && ch <= 0x077F) || // Arabic Supplement
        (ch >= 0x08A0 && ch <= 0x08FF) || // Arabic Extended-A
        (ch >= 0xFB50 && ch <= 0xFDFF) || // Arabic Presentation A
        (ch >= 0xFE70 && ch <= 0xFEFF) || // Arabic Presentation B
        (ch == 0x200F)) {
      return true;
    }
    // 强 LTR：拉丁/希腊/西里尔/亚美尼亚/格鲁吉亚/CJK/假名/谚文 + LRM。
    // 注意空格、数字、标点是**中性**字符——继续向后看，不能提前返回。
    if ((ch >= 0x41 && ch <= 0x5A) ||
        (ch >= 0x61 && ch <= 0x7A) ||
        (ch >= 0x0370 && ch <= 0x03FF) || // Greek
        (ch >= 0x0400 && ch <= 0x04FF) || // Cyrillic
        (ch >= 0x0530 && ch <= 0x058F) || // Armenian
        (ch >= 0x10A0 && ch <= 0x10FF) || // Georgian
        (ch >= 0x4E00 && ch <= 0x9FFF) || // CJK
        (ch >= 0x3040 && ch <= 0x30FF) || // Kana
        (ch >= 0xAC00 && ch <= 0xD7AF) || // Hangul
        (ch >= 0x1800 && ch <= 0x18AF) || // Mongolian (horizontal LTR)
        (ch == 0x200E)) {
      return false;
    }
  }
  return false;
}

/// 已下线的语言代码 → 现行代码（3.8.10）。
///
/// 3.8.10 起语言清单只保留「粵語 / Tâi-gí / 臺灣閩南語」三种中文方言：
/// 「简体粤语」与「大陆闽南语」两条下线。用户此前选过这两条时，本地存的是
/// 它们的代码，直接按现行清单查会落到默认值（简体中文），等于**悄悄关掉了
/// 翻译**；这里把它们迁到同语种的现行条目上（简体粤语 → 粵語，
/// 大陆闽南语 → 臺灣閩南語），行为可预期且不需要用户重新选。
const Map<String, String> _retiredLanguageCodes = <String, String>{
  'yue-Hans': 'yue-Hant',
  'nan-CN': 'nan-TW',
};

AppLanguage appLanguageByCode(String code) {
  final resolved = _retiredLanguageCodes[code] ?? code;
  for (final l in appLanguages) {
    if (l.code == resolved) return l;
  }
  return defaultAppLanguage;
}

/// 系统语言匹配不到应用语言清单时的兜底（英语）。
const String onboardingFallbackLanguageCode = 'en';

/// 从 locale 串推断应用语言代码（纯函数，[detectSystemLanguageCode] 的本体）。
///
/// [localeName] 形如 `vi_VN` / `ja_JP` / `zh_CN` / `en_US`（macOS/桌面端可能带
/// 文字子标签，如 `zh_Hant_TW`）。取主语言子标签后按优先级匹配：
///   1. 精确匹配（`vi` → `vi`）
///   2. 中文变体：`zh_TW` / `zh_HK` / `zh_MO` / 带 `Hant` 文字标签的 → `zh-TW`，
///      其余 `zh_*` → `zh-CN`
///   3. 粤语变体：`yue` → `yue-Hant`（简体粤语 3.8.10 起已下线，一律归繁）
///   4. 闽南语变体：`nan_TW` → `nan-TW`，其余 `nan_*` 归臺灣閩南语（`nan-TW`）
///   5. 吴语变体：`wuu` → `wuu-Hans`，带 `Hant` 文字标签的 → `wuu-Hant`
///   6. 都匹配不到 → [onboardingFallbackLanguageCode]
///
/// 映射结果最后统一过一遍现行清单：3.8.10 下线的代码按 [_retiredLanguageCodes]
/// 迁移表归位；清单里真没有的退回英语兜底，**绝不把清单外代码写进偏好**——
/// 否则界面显示会落到默认语言，与这里算出的代码对不上。
String languageCodeFromLocale(String localeName) {
  final parts = localeName.split(RegExp(r'[_-]'));
  final lang = parts.isNotEmpty ? parts.first.toLowerCase() : '';
  final region = parts.length > 1 ? parts[1].toUpperCase() : '';

  // 传统蒙文（如 mn_Mong / mn-Mong / mn_Mong_CN）：优先于纯 lang=='mn' 精确匹配，
  // 否则会被吞进西里尔蒙文 'mn'。
  if (lang == 'mn' && parts.skip(1).any((p) => p.toUpperCase() == 'MONG')) {
    return 'mn-Mong';
  }
  if (lang == 'en' && parts.skip(1).any((p) => p.toUpperCase() == 'SHAW')) {
    return 'en-Shaw';
  }

  // 精确匹配
  if (appLanguages.any((l) => l.code == lang)) return lang;

  String? mapped;
  // 中文变体
  if (lang == 'zh') {
    if (region == 'TW' ||
        region == 'HK' ||
        region == 'MO' ||
        region == 'HANT') {
      mapped = 'zh-TW';
    } else {
      mapped = 'zh-CN';
    }
  }
  // 粤语（简体变体已下线，统一归繁體粵語）
  if (lang == 'yue') mapped = 'yue-Hant';
  // 闽南语（大陆闽南语已下线，统一归臺灣閩南语）
  if (lang == 'nan') mapped = 'nan-TW';
  // 吴语
  if (lang == 'wuu') {
    mapped = region == 'HANT' ? 'wuu-Hant' : 'wuu-Hans';
  }

  if (mapped == null) return onboardingFallbackLanguageCode;
  final resolved = _retiredLanguageCodes[mapped] ?? mapped;
  if (appLanguages.any((l) => l.code == resolved)) return resolved;
  return onboardingFallbackLanguageCode;
}
