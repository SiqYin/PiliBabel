import 'dart:typed_data';

import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/game_glossary.dart';
import 'package:PiliPlus/utils/storage_pref.dart';

/// 调用处能容纳的译文宽度层级，供术语表选择全称/简称。
///
/// 分层口径（窄 → 宽）：[tight] 列表标题/按钮/Tab；[normal] 卡片标题等默认
/// 界面位置；[wide] 详情正文。越窄越倾向官方简称（ゼンゼロ、ブルアカ…）。
enum UiTextWidth { tight, normal, wide }

class _NormResult {
  const _NormResult(this.text, this.origStarts, this.origEnds);

  final String text;
  final List<int> origStarts;
  final List<int> origEnds;
}

class _SpanHit {
  const _SpanHit({
    required this.start,
    required this.end,
    required this.surface,
    required this.target,
    required this.formKey,
  });

  final int start;
  final int end;
  final String surface;
  final String target;
  final String formKey;

  int get length => end - start;
}

/// 术语表运行时匹配与消歧引擎。
///
/// 相比旧版 `Map<String, String>`（先到先得、一刀切排除 1~2 字词），本引擎实现：
/// 1. **多候选索引**：同一归一化形态保留全部启用的候选词条 ID；
/// 2. **游戏语境消歧**：先从标题/上下文/句子本身识别涉及的游戏集合，
///    再优先选用属于当前游戏的词条；跨游戏冲突且无语境时拒绝强套；
/// 3. **缺译文回退**：若排前面的候选在目标语言无译文，自动回退到有译文的候选；
/// 4. **分级短词策略**：
///    - `len >= 3`：默认参与句中匹配（所有长度的纯 ASCII 形态均强制整词边界）；
///    - `len == 2` CJK 专有名词（`kGlossaryProperShortIds` 或游戏名，且不在日常词守卫表内）：
///      无游戏语境也可安全参与句中匹配（修复「阿芙 → フウ」等核心角色失配）；
///    - 其它 2 字词与日常词守卫表词条：仅在命中对应游戏语境时解锁；
///    - `len == 1` CJK 角色名（`kGlossarySingleCharCharacterIds`）：仅在命中对应游戏语境
///      且左右两侧均为非 CJK 字符时触发；
/// 5. **最长不重叠跨度匹配**：防止 `阿芙洛狄忒` 误拆出 `阿芙 → フウ`；
/// 6. **中点/外层引号归一化**与**片段表（`kGlossaryFragmentIndex`）句中兜底**。
abstract final class GlossaryMatcher {
  /// 运行时多候选索引：归一化形态 → 启用且按优先级排列的术语 ID 列表。
  static Map<String, List<String>>? _formToIds;

  /// 双码元前缀 + 长度位掩码（bit 0..51 对应长度 2..53；bit 52 表示 ≥54 的溢出长度）。
  /// 彻底替代旧版单字大桶 `indexOf` 扫描，将单行扫描复杂度降至严格 O(文本长度)。
  static const int _maxMaskLen = 53;
  static const int _overflowBit = 1 << 52;
  static const int _lenBitsMask = (1 << 52) - 1;

  /// 纯 ASCII 词条（len >= 2，仅在词首触发并先验词尾边界）前缀位掩码与溢出长度表。
  static Map<int, int>? _asciiPrefixMask;
  static Map<int, List<int>>? _asciiOverflowLens;

  /// 非 ASCII / 混合词条（len >= 2）前缀位掩码与溢出长度表。
  static Map<int, int>? _otherPrefixMask;
  static Map<int, List<int>>? _otherOverflowLens;

  /// 允许在游戏语境 + 非 CJK 边界触发的 1 字 CJK 角色码元集合。
  static Set<int>? _singleCharUnits;

  /// 片段表归一化索引（len >= 3 且不在日常词守卫表内）与前缀位掩码。
  static Map<String, int>? _fragMap;
  static Map<int, int>? _fragAsciiPrefixMask;
  static Map<int, List<int>>? _fragAsciiOverflowLens;
  static Map<int, int>? _fragOtherPrefixMask;
  static Map<int, List<int>>? _fragOtherOverflowLens;

  /// 游戏信号词 → 对应游戏表 id（不含 `game|` 前缀）及前缀位掩码。
  static Map<String, Set<String>>? _gameSignalToIds;
  static Map<int, int>? _sigAsciiPrefixMask;
  static Map<int, List<int>>? _sigAsciiOverflowLens;
  static Map<int, int>? _sigOtherPrefixMask;
  static Map<int, List<int>>? _sigOtherOverflowLens;

  /// 常用界面词 / 日常高频词守卫表：
  /// **无明确游戏语境时**拦截整串直译与句中注入；
  /// 一旦句子或上下文命中该词条所属的游戏，即自动解锁。
  static const Set<String> kCommonNonGameWords = {
    // 通用 UI 与战斗词
    '复制', '取消', '治疗', '技能', '闪避', '支援', '攻击', '防御',
    '生命', '速度', '护盾', '物理',
    // 常见日常名词 / 职业 / 自然物 / 抽象词
    '医生', '真理', '梦想', '美梦', '自由', '正义', '审判', '永恒',
    '希望', '命运', '记忆', '侦探', '妖怪', '天使', '太阳', '森林',
    '流星', '翡翠', '钻石', '水晶', '珊瑚', '琥珀', '玫瑰', '百合',
    '樱花', '苹果', '松果', '饼干', '杏仁', '芙蓉', '队长', '小姐',
    '先生', '老师', '博士', '骑士', '公主', '王子', '女王', '国王',
    '女仆', '管家', '记者', '秘书', '酒保', '爱宠',
    // 跨游戏高频多义的 2 字词
    '超导', '零度', '极温', '暗星', '流火', '凝霜', '迅雷', '辉光',
    '信风', '夜驰', '苍银', '重渊', '破幕', '点燃', '狂热', '侵蚀',
    '湮灭', '星火', '结晶', '海伦', '凯撒', '佩佩', '卢克', '威尔',
    '安娜', '大壮', '小春',
    // 单字日常词
    '火', '水', '冰', '风', '雷', '草', '岩', '光', '暗', '空',
    '糖', '星', '门', '冬',
    // 高频日常 2 字词（补防 kGlossaryProperShortIds 误劫持，命中对应游戏语境仍自动解锁）
    '皇帝', '魔王', '四月', '灰烬', '暴雨', '初雪', '泡泡', '布丁',
    '香草', '红豆', '白金', '极光', '微风', '号角', '风筝', '河流',
    '废墟', '骰子', '短剑', '宝箱', '石头', '砂糖', '少女', '富人',
    '木偶', '探长', '司令', '毒蛇', '豺狼', '可可', '薄荷', '枫糖',
    '白雪', '红云', '豆苗', '霜叶', '慕斯', '石英', '洋灰', '蜜蜡',
    '桑葚', '石棉', '风笛', '铃兰', '泥岩', '幻影', '断崖', '地灵',
    '斑点', '奇迹', '银剑', '大剑', '丑角', '散兵', '红莲', '海月',
    '极境', '惊蛰', '折光', '稀音', '刺玫', '火哨', '行箸', '蓝毒',
    // 常见英文通用词 / 高歧义英文词
    'skill', 'dodge', 'support', 'attack', 'cancel', 'fire', 'water',
    'ice', 'wind', 'sun', 'prince', 'queen', 'detective', 'sugar',
    'almond', 'strong', 'wheel', 'blade', 'amber', 'alice', 'robin',
    'clara', 'helen', 'rose', 'lily', 'iris', 'jade', 'ruby', 'pearl',
    'stone', 'light', 'night', 'frost', 'chaos', 'crown', 'sword',
    'shield', 'silver', 'doctor', 'knight', 'magic', 'angel', 'mirror',
    'dream', 'heart', 'memory', 'shadow', 'time', 'space', 'world',
    'order', 'event', 'trial', 'tower', 'stage', 'guide',
  };

  /// 社区高频游戏简称（补充 `schema.json` 未收录的常见中文称呼）。
  static const Map<String, String> _communityGameAliases = {
    '星铁': 'hsr',
    '崩铁': 'hsr',
    '崩三': 'hi3',
    '方舟': 'ak',
    '白银城': 'silverpalace',
    '白銀城': 'silverpalace',
  };

  /// 词表是否启用（[recordId] 形如 `zzz|Phoenix`，取竖线前的 id）。
  static bool isTableEnabled(String recordId) {
    final bar = recordId.indexOf('|');
    if (bar <= 0) return true;
    final table = recordId.substring(0, bar);
    if (table == 'game') return true;
    return !Pref.glossaryDisabledTables.contains(table);
  }

  static String _tableOf(String recordId) {
    final bar = recordId.indexOf('|');
    return bar <= 0 ? '' : recordId.substring(0, bar);
  }

  static bool get isReady => _formToIds != null;

  /// 构建或复用索引。
  static void ensureBuilt() {
    if (_formToIds != null) return;
    _build();
  }

  /// 作废并立即重建索引（用户切换术语集开关时调用，避免整库静默失效）。
  static void rebuild() {
    _formToIds = null;
    _asciiPrefixMask = null;
    _asciiOverflowLens = null;
    _otherPrefixMask = null;
    _otherOverflowLens = null;
    _singleCharUnits = null;
    _fragMap = null;
    _fragAsciiPrefixMask = null;
    _fragAsciiOverflowLens = null;
    _fragOtherPrefixMask = null;
    _fragOtherOverflowLens = null;
    _gameSignalToIds = null;
    _sigAsciiPrefixMask = null;
    _sigAsciiOverflowLens = null;
    _sigOtherPrefixMask = null;
    _sigOtherOverflowLens = null;
    _build();
  }

  static void _addPrefixLen(
    Map<int, int> masks,
    Map<int, List<int>> overflows,
    String form,
  ) {
    final len = form.length;
    if (len < 2) return;
    final pair = (form.codeUnitAt(0) << 16) | form.codeUnitAt(1);
    if (len <= _maxMaskLen) {
      masks[pair] = (masks[pair] ?? 0) | (1 << (len - 2));
    } else {
      masks[pair] = (masks[pair] ?? 0) | _overflowBit;
      final list = overflows[pair];
      if (list == null) {
        overflows[pair] = <int>[len];
      } else if (!list.contains(len)) {
        list.add(len);
      }
    }
  }

  @pragma('vm:prefer-inline')
  static void _forEachMaskLen(
    int mask,
    int pair,
    Map<int, List<int>> overflows,
    int maxAvail,
    void Function(int len) cb,
  ) {
    var m = mask & _lenBitsMask;
    while (m != 0) {
      final lsb = m & -m;
      final len = lsb.bitLength + 1; // bit = lsb.bitLength - 1; len = bit + 2
      if (len > maxAvail) break;
      cb(len);
      m ^= lsb;
    }
    if ((mask & _overflowBit) != 0) {
      final list = overflows[pair];
      if (list != null) {
        for (var k = 0; k < list.length; k++) {
          final len = list[k];
          if (len <= maxAvail) cb(len);
        }
      }
    }
  }

  /// 额外常见音译/专名繁→简折叠（多对一方向安全，仅用于源文本匹配，不改译文输出）。
  static const Map<String, String> _extraHantToHans = <String, String>{
    '爾': '尔',
    '瑪': '玛',
    '薩': '萨',
    '萊': '莱',
    '倫': '伦',
    '婭': '娅',
    '賽': '赛',
    '蘇': '苏',
    '傑': '杰',
    '奧': '奥',
    '溫': '温',
    '衛': '卫',
    '凱': '凯',
    '麥': '麦',
    '貝': '贝',
    '費': '费',
    '庫': '库',
    '盧': '卢',
    '魯': '鲁',
    '喬': '乔',
  };

  /// 懒构建的 BMP 繁→简 O(1) 查找表（0 表示保持不变；非 0 为目标简体码元）。
  static Uint16List? _hantCuTable;

  static Uint16List get _hantTable {
    final cached = _hantCuTable;
    if (cached != null) return cached;
    final tbl = Uint16List(0x10000);
    hantToHansTable.forEach((hant, hans) {
      if (hant.length == 1 && hans.length == 1) {
        tbl[hant.codeUnitAt(0)] = hans.codeUnitAt(0);
      }
    });
    _extraHantToHans.forEach((hant, hans) {
      if (hant.length == 1 && hans.length == 1) {
        tbl[hant.codeUnitAt(0)] = hans.codeUnitAt(0);
      }
    });
    _hantCuTable = tbl;
    return tbl;
  }

  /// 仅含 ASCII 可直接 `cu | 0x20` 小写；遇到非 ASCII 字母（如西里尔/拉丁扩展大写）
  /// 才回退到完整 `toLowerCase()`。
  static bool _needsUnicodeLower(int cu) =>
      cu >= 0x00C0 && cu <= 0x052F || cu >= 0x1E00 && cu <= 0x218F || cu >= 0xFF21 && cu <= 0xFF3A;

  /// 归一化形态：trim + 小写 + 繁→简无歧义字形折叠 + 统一各类中点并收拢中点两侧空白。
  ///
  /// 热路径零 RegExp、零多余分配：若字符串本身已归一化，直接原样返回 [s]。
  static String normalizeForm(String s) {
    final n = s.length;
    if (n == 0) return '';
    var start = 0;
    while (start < n && _isTrimSpace(s.codeUnitAt(start))) {
      start++;
    }
    if (start == n) return '';
    var end = n;
    while (end > start && _isTrimSpace(s.codeUnitAt(end - 1))) {
      end--;
    }

    final tbl = _hantTable;
    var needsTransform = start != 0 || end != n;
    var needsUniLower = false;
    for (var i = start; i < end; i++) {
      final cu = s.codeUnitAt(i);
      if (cu >= 0x41 && cu <= 0x5A) {
        needsTransform = true;
      } else if (_isMiddleDotUnit(cu)) {
        needsTransform = true;
      } else if (tbl[cu] != 0) {
        needsTransform = true;
      } else if (_needsUnicodeLower(cu)) {
        needsUniLower = true;
        needsTransform = true;
      }
    }
    if (!needsTransform) return s;

    final src = needsUniLower ? s.substring(start, end).toLowerCase() : s;
    final sStart = needsUniLower ? 0 : start;
    final sEnd = needsUniLower ? src.length : end;

    final out = Uint16List(sEnd - sStart);
    var outLen = 0;
    var i = sStart;
    while (i < sEnd) {
      final cu = src.codeUnitAt(i);
      if (_isMiddleDotUnit(cu)) {
        while (outLen > 0 && _isSpaceUnit(out[outLen - 1])) {
          outLen--;
        }
        var j = i + 1;
        while (j < sEnd && _isSpaceUnit(src.codeUnitAt(j))) {
          j++;
        }
        out[outLen++] = 0x00B7;
        i = j;
        continue;
      }
      if (cu >= 0x41 && cu <= 0x5A) {
        out[outLen++] = cu + 32;
      } else {
        final mapped = tbl[cu];
        out[outLen++] = mapped != 0 ? mapped : cu;
      }
      i++;
    }
    return String.fromCharCodes(out, 0, outLen);
  }

  static bool _isTrimSpace(int cu) =>
      cu == 0x20 || cu == 0x09 || cu == 0x0A || cu == 0x0D || cu == 0x3000 || cu == 0x00A0;

  /// 剥离成对的外层引号/书名号（内部长度至少 2 才剥离）。
  static String stripOuterQuotes(String s) {
    final t = s.trim();
    if (t.length < 4) return t;
    const pairs = <String, String>{
      '「': '」',
      '『': '』',
      '《': '》',
      '"': '"',
      "'": "'",
      '“': '”',
    };
    final close = pairs[t[0]];
    if (close != null && t.endsWith(close)) {
      final inner = t.substring(1, t.length - 1).trim();
      if (inner.length >= 2) return inner;
    }
    return t;
  }

  static void _build() {
    final formToIds = <String, List<String>>{};
    final gameSignalToIds = <String, Set<String>>{};

    void addCandidate(String rawForm, String id) {
      if (!isTableEnabled(id)) return;
      final norm = normalizeForm(rawForm);
      if (norm.isEmpty) return;

      void insertKey(String key) {
        final list = formToIds[key];
        if (list == null) {
          formToIds[key] = <String>[id];
        } else if (!list.contains(id)) {
          list.add(id);
        }
      }

      insertKey(norm);
      final stripped = stripOuterQuotes(rawForm);
      if (stripped.length != rawForm.trim().length) {
        final strippedNorm = normalizeForm(stripped);
        if (strippedNorm.length >= 2) {
          insertKey(strippedNorm);
        }
      }
    }

    void addGameSignal(String rawForm, String gameId) {
      final norm = normalizeForm(rawForm);
      if (norm.isEmpty) return;
      if (norm.length < 2) return;
      // 如果对应词表被用户关闭，不把它当作激活信号
      if (!isTableEnabled('$gameId|')) return;
      (gameSignalToIds[norm] ??= <String>{}).add(gameId);
    }

    void addMap(Map<String, Map<String, String>> table, {bool isGameSignal = false}) {
      table.forEach((id, names) {
        if (!isTableEnabled(id)) return;
        final isGameTitle = id.startsWith('game|');
        final gameId = isGameTitle
            ? id.substring(5).replaceFirst(RegExp(r'_bare$'), '')
            : '';
        for (final form in names.values) {
          addCandidate(form, id);
          if (isGameSignal && isGameTitle && gameId.isNotEmpty) {
            addGameSignal(form, gameId);
          }
        }
      });
    }

    addMap(kGlossaryNames, isGameSignal: true);
    kGlossaryAliasToId.forEach(addCandidate);
    addMap(kGlossaryShorts, isGameSignal: true);

    _communityGameAliases.forEach(addGameSignal);

    // 构建双码元前缀位掩码索引（彻底消除高频首字符大桶）
    final asciiMask = <int, int>{};
    final asciiOv = <int, List<int>>{};
    final otherMask = <int, int>{};
    final otherOv = <int, List<int>>{};
    final singleUnits = <int>{};

    formToIds.forEach((form, ids) {
      final len = form.length;
      if (len >= 2) {
        if (len == 2 && !_hasWordOrCjk(form)) return;
        if (_isAsciiForm(form)) {
          _addPrefixLen(asciiMask, asciiOv, form);
        } else {
          _addPrefixLen(otherMask, otherOv, form);
        }
      } else if (len == 1) {
        final cu = form.codeUnitAt(0);
        if (_isCjkCodeUnit(cu) &&
            ids.any(kGlossarySingleCharCharacterIds.contains)) {
          singleUnits.add(cu);
        }
      }
    });

    // 构建片段表归一化映射与前缀位掩码（仅 len >= 3 且不在日常词守卫表内）
    final fragMap = <String, int>{};
    final fragAsciiMask = <int, int>{};
    final fragAsciiOv = <int, List<int>>{};
    final fragOtherMask = <int, int>{};
    final fragOtherOv = <int, List<int>>{};
    kGlossaryFragmentIndex.forEach((form, idx) {
      final norm = normalizeForm(form);
      if (norm.length < 3 || kCommonNonGameWords.contains(norm)) return;
      fragMap[norm] = idx;
      if (_isAsciiForm(norm)) {
        _addPrefixLen(fragAsciiMask, fragAsciiOv, norm);
      } else {
        _addPrefixLen(fragOtherMask, fragOtherOv, norm);
      }
    });

    // 构建游戏信号词前缀位掩码
    final sigAsciiMask = <int, int>{};
    final sigAsciiOv = <int, List<int>>{};
    final sigOtherMask = <int, int>{};
    final sigOtherOv = <int, List<int>>{};
    gameSignalToIds.forEach((form, _) {
      if (_isAsciiForm(form)) {
        _addPrefixLen(sigAsciiMask, sigAsciiOv, form);
      } else {
        _addPrefixLen(sigOtherMask, sigOtherOv, form);
      }
    });

    _formToIds = formToIds;
    _asciiPrefixMask = asciiMask;
    _asciiOverflowLens = asciiOv;
    _otherPrefixMask = otherMask;
    _otherOverflowLens = otherOv;
    _singleCharUnits = singleUnits;
    _fragMap = fragMap;
    _fragAsciiPrefixMask = fragAsciiMask;
    _fragAsciiOverflowLens = fragAsciiOv;
    _fragOtherPrefixMask = fragOtherMask;
    _fragOtherOverflowLens = fragOtherOv;
    _gameSignalToIds = gameSignalToIds;
    _sigAsciiPrefixMask = sigAsciiMask;
    _sigAsciiOverflowLens = sigAsciiOv;
    _sigOtherPrefixMask = sigOtherMask;
    _sigOtherOverflowLens = sigOtherOv;
  }

  /// 按宽度层级选出该术语的目标语言形态（全称或通行简称）。
  static String? preferred(String id, String langCode, UiTextWidth width) {
    final full = kGlossaryNames[id]?[langCode];
    if (full == null || full.isEmpty) return null;
    final short = kGlossaryShorts[id]?[langCode];
    if (short == null || short.isEmpty || short == full) return full;
    final shortOnly = kGlossaryShortOnly.contains(id);
    final preferShort = switch (width) {
      UiTextWidth.tight => true,
      UiTextWidth.normal => shortOnly || _textWidth(full) > 12,
      UiTextWidth.wide => false,
    };
    return preferShort && _textWidth(short) < _textWidth(full) ? short : full;
  }

  /// 渲染宽度估算：全角字符（CJK/全角标点）按 2、其余按 1 计。
  static int _textWidth(String s) {
    var w = 0;
    for (final r in s.runes) {
      w += (r >= 0x1100 &&
              (r <= 0x115F ||
                  r == 0x2329 ||
                  r == 0x232A ||
                  (r >= 0x2E80 && r <= 0xA4CF && r != 0x303F) ||
                  (r >= 0xAC00 && r <= 0xD7A3) ||
                  (r >= 0xF900 && r <= 0xFAFF) ||
                  (r >= 0xFE30 && r <= 0xFE4F) ||
                  (r >= 0xFF00 && r <= 0xFF60) ||
                  (r >= 0xFFE0 && r <= 0xFFE6) ||
                  (r >= 0x20000 && r <= 0x3FFFD)))
          ? 2
          : 1;
    }
    return w;
  }

  /// 多候选消歧解析：
  /// 1. 先剔除在 [langCode] 下缺失译文的候选（修复胜出词条缺译文遮蔽后续有效词条）；
  /// 2. 若 [activeGames] 非空，优先筛选 `game` 或所属游戏在 [activeGames] 中的候选；
  /// 3. 无语境时：
  ///    - 命中 [kCommonNonGameWords] 直接返回 `null`；
  ///    - 所有候选译法一致则安全返回；
  ///    - 跨游戏译法冲突则返回 `null`（绝不强套排在前面的游戏）；
  ///    - 同游戏内冲突则按分类优先级返回首位。
  static String? resolve(
    String normalizedForm,
    String langCode,
    UiTextWidth width, {
    Set<String> activeGames = const {},
    bool bypassCommonGuard = false,
  }) {
    final formToIds = _formToIds;
    if (formToIds == null) return null;
    final ids = formToIds[normalizedForm];
    if (ids == null || ids.isEmpty) return null;

    // 零分配单候选快路径（覆盖 >95% 的词条）
    if (ids.length == 1) {
      final id = ids[0];
      if (!isTableEnabled(id)) return null;
      final target = preferred(id, langCode, width);
      if (target == null || target.isEmpty) return null;
      if (activeGames.isNotEmpty) {
        final table = _tableOf(id);
        if (table == 'game' || activeGames.contains(table)) {
          return target;
        }
      }
      if (!bypassCommonGuard && kCommonNonGameWords.contains(normalizedForm)) {
        return null;
      }
      return target;
    }

    // 只保留启用且在目标语言有非空译文的候选
    final valid = <({String id, String table, String target})>[];
    for (final id in ids) {
      if (!isTableEnabled(id)) continue;
      final target = preferred(id, langCode, width);
      if (target != null && target.isNotEmpty) {
        valid.add((id: id, table: _tableOf(id), target: target));
      }
    }
    if (valid.isEmpty) return null;

    if (activeGames.isNotEmpty) {
      final matched = <({String id, String table, String target})>[];
      for (final c in valid) {
        if (c.table == 'game' || activeGames.contains(c.table)) {
          matched.add(c);
        }
      }
      if (matched.isNotEmpty) {
        final targets = {for (final c in matched) c.target};
        if (targets.length == 1) return matched.first.target;
        // 多个候选同属活跃游戏时：优先 game| 標題，否则按既有优先级取首位
        final gameTitle = matched.where((c) => c.table == 'game');
        if (gameTitle.isNotEmpty) return gameTitle.first.target;
        return matched.first.target;
      }
    }

    // 无匹配游戏语境：拦截日常/UI 通用词
    if (!bypassCommonGuard && kCommonNonGameWords.contains(normalizedForm)) {
      return null;
    }

    // 无匹配游戏语境时：所有候选译法一致则直接返回
    final distinctTargets = {for (final c in valid) c.target};
    if (distinctTargets.length == 1) return valid.first.target;

    // 区分是否跨游戏冲突
    final nonGameTables = {
      for (final c in valid)
        if (c.table != 'game') c.table,
    };
    if (nonGameTables.length >= 2) {
      return null;
    }
    // 若仅含 game| 条目或单一游戏内多个分类，取最高优先级
    return valid.first.target;
  }

  /// 按需计算候选列表是否独占单一非 `game` 游戏表（替代构建期 18 万个临时 Set）。
  static String? _exclusiveTableOf(List<String> ids) {
    String? only;
    for (var i = 0; i < ids.length; i++) {
      final table = _tableOf(ids[i]);
      if (table.isEmpty || table == 'game') continue;
      if (only == null) {
        only = table;
      } else if (only != table) {
        return null;
      }
    }
    return only;
  }

  /// 识别文本集合中明确提及的游戏表 ID（严格 O(文本长度) 双码元前缀位掩码扫描）。
  static Set<String> detectActiveGames(Iterable<String> texts) {
    final sigMap = _gameSignalToIds;
    final sigAscii = _sigAsciiPrefixMask;
    final sigAsciiOv = _sigAsciiOverflowLens;
    final sigOther = _sigOtherPrefixMask;
    final sigOtherOv = _sigOtherOverflowLens;
    final asciiMask = _asciiPrefixMask;
    final asciiOv = _asciiOverflowLens;
    final otherMask = _otherPrefixMask;
    final otherOv = _otherOverflowLens;
    final formToIds = _formToIds;
    if (sigMap == null || sigAscii == null || sigOther == null) {
      return const {};
    }

    final games = <String>{};
    for (final raw in texts) {
      if (raw.isEmpty || raw.length > 2000) continue;
      final norm = normalizeForm(raw);
      final n = norm.length;
      if (n < 2) continue;

      for (var i = 0; i < n - 1; i++) {
        final maxAvail = n - i;
        final pair = (norm.codeUnitAt(i) << 16) | norm.codeUnitAt(i + 1);
        final atAsciiStart = i == 0 || !_isWordChar(norm.codeUnitAt(i - 1));

        // 1) 显式游戏名 / 社区简称信号
        if (atAsciiStart) {
          final sm = sigAscii[pair];
          if (sm != null) {
            _forEachMaskLen(sm, pair, sigAsciiOv!, maxAvail, (len) {
              final end = i + len;
              if (end < n && _isWordChar(norm.codeUnitAt(end))) return;
              final owners = sigMap[norm.substring(i, end)];
              if (owners != null) games.addAll(owners);
            });
          }
        }
        final som = sigOther[pair];
        if (som != null) {
          _forEachMaskLen(som, pair, sigOtherOv!, maxAvail, (len) {
            final owners = sigMap[norm.substring(i, i + len)];
            if (owners != null) games.addAll(owners);
          });
        }

        // 2) 独占单一游戏的 ≥3 字非日常专名信号
        if (formToIds != null && asciiMask != null && otherMask != null) {
          if (atAsciiStart) {
            final am = asciiMask[pair];
            if (am != null) {
              _forEachMaskLen(am, pair, asciiOv!, maxAvail, (len) {
                if (len < 3) return;
                final end = i + len;
                if (end < n && _isWordChar(norm.codeUnitAt(end))) return;
                final sub = norm.substring(i, end);
                if (kCommonNonGameWords.contains(sub)) return;
                final ids = formToIds[sub];
                if (ids == null) return;
                final ex = _exclusiveTableOf(ids);
                if (ex != null) games.add(ex);
              });
            }
          }
          final om = otherMask[pair];
          if (om != null) {
            _forEachMaskLen(om, pair, otherOv!, maxAvail, (len) {
              if (len < 3) return;
              final sub = norm.substring(i, i + len);
              if (kCommonNonGameWords.contains(sub)) return;
              final ids = formToIds[sub];
              if (ids == null) return;
              final ex = _exclusiveTableOf(ids);
              if (ex != null) games.add(ex);
            });
          }
        }
      }
    }
    return games;
  }

  /// 整串精确匹配（仅当索引已就绪时查表，避免在同步 build 里卡首帧）。
  static String? translateExact(
    String src,
    String langCode,
    UiTextWidth width, {
    Set<String> activeGames = const {},
  }) {
    if (_formToIds == null) return null;
    final key = normalizeForm(src);
    if (key.isEmpty) return null;

    final resolved = resolve(key, langCode, width, activeGames: activeGames);
    if (resolved != null) return resolved;

    // 尝试剥离外层引号后再查
    final stripped = stripOuterQuotes(src);
    if (stripped != src.trim()) {
      final sKey = normalizeForm(stripped);
      if (sKey.isNotEmpty) {
        final sResolved = resolve(
          sKey,
          langCode,
          width,
          activeGames: activeGames,
        );
        if (sResolved != null) return sResolved;
      }
    }

    // 整串是一个名字片段（姓氏/名字）
    final fragIdx = (_fragMap ?? kGlossaryFragmentIndex)[key];
    if (fragIdx != null && !kCommonNonGameWords.contains(key)) {
      final frag = kGlossaryFragments[fragIdx][langCode];
      if (frag != null && frag.isNotEmpty) return frag;
    }

    return null;
  }

  /// 单遍扫描结果：同时产出所有命中的原始跨度与本行识别出的游戏集合。
  static ({
    String src,
    _NormResult normed,
    List<({int start, int end, String form, List<String> ids, bool isAscii})>
    rawHits,
    Set<String> lineGames,
  }) _scanLine(String src) {
    final formToIds = _formToIds!;
    final asciiMask = _asciiPrefixMask!;
    final asciiOv = _asciiOverflowLens!;
    final otherMask = _otherPrefixMask!;
    final otherOv = _otherOverflowLens!;
    final singleUnits = _singleCharUnits!;
    final sigMap = _gameSignalToIds!;
    final sigAscii = _sigAsciiPrefixMask!;
    final sigAsciiOv = _sigAsciiOverflowLens!;
    final sigOther = _sigOtherPrefixMask!;
    final sigOtherOv = _sigOtherOverflowLens!;

    final normed = _normalizeWithMap(src);
    final norm = normed.text;
    final n = norm.length;
    final rawHits =
        <({int start, int end, String form, List<String> ids, bool isAscii})>[];
    final lineGames = <String>{};

    for (var i = 0; i < n; i++) {
      final cu0 = norm.codeUnitAt(i);
      // 1) 1 字 CJK 角色候选（要求左右均为非 CJK）
      if (singleUnits.contains(cu0) && _hasNonCjkBoundaries(norm, i, i + 1)) {
        final sub = norm.substring(i, i + 1);
        final ids = formToIds[sub];
        if (ids != null) {
          rawHits.add((
            start: i,
            end: i + 1,
            form: sub,
            ids: ids,
            isAscii: false,
          ));
        }
      }
      if (i + 1 >= n) continue;

      final maxAvail = n - i;
      final pair = (cu0 << 16) | norm.codeUnitAt(i + 1);
      final atAsciiStart = i == 0 || !_isWordChar(norm.codeUnitAt(i - 1));

      // 2) 游戏名 / 社区简称信号
      if (atAsciiStart) {
        final sm = sigAscii[pair];
        if (sm != null) {
          _forEachMaskLen(sm, pair, sigAsciiOv, maxAvail, (len) {
            final end = i + len;
            if (end < n && _isWordChar(norm.codeUnitAt(end))) return;
            final owners = sigMap[norm.substring(i, end)];
            if (owners != null) lineGames.addAll(owners);
          });
        }
      }
      final som = sigOther[pair];
      if (som != null) {
        _forEachMaskLen(som, pair, sigOtherOv, maxAvail, (len) {
          final owners = sigMap[norm.substring(i, i + len)];
          if (owners != null) lineGames.addAll(owners);
        });
      }

      // 3) 纯 ASCII 词条（len >= 2，仅在词首触发并先检查词尾边界）
      if (atAsciiStart) {
        final am = asciiMask[pair];
        if (am != null) {
          _forEachMaskLen(am, pair, asciiOv, maxAvail, (len) {
            final end = i + len;
            if (end < n && _isWordChar(norm.codeUnitAt(end))) return;
            final sub = norm.substring(i, end);
            final ids = formToIds[sub];
            if (ids == null) return;
            rawHits.add((
              start: i,
              end: end,
              form: sub,
              ids: ids,
              isAscii: true,
            ));
            if (len >= 3 && !kCommonNonGameWords.contains(sub)) {
              final ex = _exclusiveTableOf(ids);
              if (ex != null) lineGames.add(ex);
            }
          });
        }
      }

      // 4) 非 ASCII / 混合词条（len >= 2）
      final om = otherMask[pair];
      if (om != null) {
        _forEachMaskLen(om, pair, otherOv, maxAvail, (len) {
          final end = i + len;
          final sub = norm.substring(i, end);
          final ids = formToIds[sub];
          if (ids == null) return;
          rawHits.add((
            start: i,
            end: end,
            form: sub,
            ids: ids,
            isAscii: false,
          ));
          if (len >= 3 && !kCommonNonGameWords.contains(sub)) {
            final ex = _exclusiveTableOf(ids);
            if (ex != null) lineGames.add(ex);
          }
        });
      }
    }

    return (
      src: src,
      normed: normed,
      rawHits: rawHits,
      lineGames: lineGames,
    );
  }

  /// 批量翻译前的术语提示词注入（单遍 O(N) 双码元前缀位掩码 + 最长不重叠跨度 + 语境消歧）。
  static String promptHints(
    List<String> sources,
    String langCode, {
    UiTextWidth width = UiTextWidth.normal,
    Map<String, UiTextWidth>? widths,
    List<String> contextLines = const [],
    String? contextHint,
    bool sharedBatchContext = false,
  }) {
    if (sources.isEmpty) return '';
    if (_formToIds == null || _asciiPrefixMask == null) return '';

    final fragMap = _fragMap;
    final fragAscii = _fragAsciiPrefixMask;
    final fragAsciiOv = _fragAsciiOverflowLens;
    final fragOther = _fragOtherPrefixMask;
    final fragOtherOv = _fragOtherOverflowLens;

    // 仅从外部上下文提取游戏信号；sources 自身在 _scanLine 中单遍完成，绝不重复扫 2~3 遍。
    final contextTexts = <String>[
      ...contextLines,
      if (contextHint != null && contextHint.isNotEmpty) contextHint,
    ];
    final contextGames =
        contextTexts.isEmpty ? const <String>{} : detectActiveGames(contextTexts);

    final maxHits = sources.length <= 1 ? 20 : (sources.length * 4).clamp(20, 60);
    final perLineMax = sources.length <= 1 ? maxHits : 15;
    final hits = <String, String>{};
    final hitKeys = <String>{};

    void processScan(
      ({
        String src,
        _NormResult normed,
        List<({int start, int end, String form, List<String> ids, bool isAscii})>
        rawHits,
        Set<String> lineGames,
      }) scan,
      Set<String> activeGames,
    ) {
      if (hits.length >= maxHits) return;
      final src = scan.src;
      final normed = scan.normed;
      final norm = normed.text;
      if (norm.isEmpty) return;

      final srcWidth = widths?[src] ?? width;
      final candidates = <_SpanHit>[];

      for (var r = 0; r < scan.rawHits.length; r++) {
        final rh = scan.rawHits[r];
        if (!_isFormEligibleForSubstring(
          rh.form,
          rh.ids,
          activeGames,
          rh.isAscii,
        )) {
          continue;
        }
        final chosen = resolve(
          rh.form,
          langCode,
          srcWidth,
          activeGames: activeGames,
        );
        final surface = src.substring(
          normed.origStarts[rh.start],
          normed.origEnds[rh.end - 1],
        );
        final isEmit = chosen != null &&
            chosen.isNotEmpty &&
            surface.trim().toLowerCase() != chosen.toLowerCase();
        final hasAnyEnabledId = rh.ids.any(isTableEnabled);
        if (isEmit ||
            (hasAnyEnabledId && !kCommonNonGameWords.contains(rh.form))) {
          candidates.add(
            _SpanHit(
              start: rh.start,
              end: rh.end,
              surface: surface,
              target: isEmit ? chosen : '',
              formKey: rh.form,
            ),
          );
        }
      }

      // 最长不重叠贪心选择：先选长词，彻底杜绝「阿芙洛狄忒」拆出「阿芙」
      candidates.sort((a, b) {
        final lenCmp = b.length.compareTo(a.length);
        if (lenCmp != 0) return lenCmp;
        return a.start.compareTo(b.start);
      });

      final covered = List<bool>.filled(norm.length, false);
      var lineHits = 0;

      void accept(_SpanHit h) {
        for (var k = h.start; k < h.end; k++) {
          if (covered[k]) return;
        }
        for (var k = h.start; k < h.end; k++) {
          covered[k] = true;
        }
        if (h.target.isEmpty) return;
        if (hits.length >= maxHits || lineHits >= perLineMax) return;
        if (hitKeys.add(h.formKey)) {
          hits[h.surface] = h.target;
          lineHits++;
        }
      }

      for (final h in candidates) {
        accept(h);
        if (hits.length >= maxHits || lineHits >= perLineMax) break;
      }

      // 未覆盖区域尝试片段表兜底（双码元前缀位掩码，仅 len >= 3）
      if (fragMap != null &&
          fragAscii != null &&
          fragOther != null &&
          hits.length < maxHits &&
          lineHits < perLineMax) {
        final n = norm.length;
        final fragCandidates = <_SpanHit>[];
        for (var i = 0; i < n - 1; i++) {
          if (covered[i]) continue;
          final maxAvail = n - i;
          final pair = (norm.codeUnitAt(i) << 16) | norm.codeUnitAt(i + 1);
          final atAsciiStart = i == 0 || !_isWordChar(norm.codeUnitAt(i - 1));

          void checkFrag(int len) {
            final end = i + len;
            for (var k = i; k < end; k++) {
              if (covered[k]) return;
            }
            final sub = norm.substring(i, end);
            final fragIdx = fragMap[sub];
            if (fragIdx == null) return;
            final target = kGlossaryFragments[fragIdx][langCode];
            if (target == null || target.isEmpty) return;
            final surface = src.substring(
              normed.origStarts[i],
              normed.origEnds[end - 1],
            );
            if (surface.trim().toLowerCase() != target.toLowerCase()) {
              fragCandidates.add(
                _SpanHit(
                  start: i,
                  end: end,
                  surface: surface,
                  target: target,
                  formKey: 'frag:$sub',
                ),
              );
            }
          }

          if (atAsciiStart) {
            final fm = fragAscii[pair];
            if (fm != null) {
              _forEachMaskLen(fm, pair, fragAsciiOv!, maxAvail, (len) {
                final end = i + len;
                if (end < n && _isWordChar(norm.codeUnitAt(end))) return;
                checkFrag(len);
              });
            }
          }
          final fom = fragOther[pair];
          if (fom != null) {
            _forEachMaskLen(fom, pair, fragOtherOv!, maxAvail, checkFrag);
          }
        }
        if (fragCandidates.isNotEmpty) {
          fragCandidates.sort((a, b) {
            final lenCmp = b.length.compareTo(a.length);
            if (lenCmp != 0) return lenCmp;
            return a.start.compareTo(b.start);
          });
          for (final h in fragCandidates) {
            accept(h);
            if (hits.length >= maxHits || lineHits >= perLineMax) break;
          }
        }
      }
    }

    if (sharedBatchContext && sources.length > 1) {
      // 批内共享语境：先单遍扫描全部行收集游戏信号，再复用扫描结果做消歧（零二次扫描）
      final scans = <({
        String src,
        _NormResult normed,
        List<({int start, int end, String form, List<String> ids, bool isAscii})>
        rawHits,
        Set<String> lineGames,
      })>[];
      final sharedGames = <String>{...contextGames};
      for (final src in sources) {
        if (src.isEmpty || src.length > 2000) continue;
        final scan = _scanLine(src);
        sharedGames.addAll(scan.lineGames);
        scans.add(scan);
      }
      for (final scan in scans) {
        processScan(scan, sharedGames);
        if (hits.length >= maxHits) break;
      }
    } else {
      for (final src in sources) {
        if (src.isEmpty || src.length > 2000) continue;
        if (hits.length >= maxHits) break;
        final scan = _scanLine(src);
        final activeGames = scan.lineGames.isEmpty
            ? contextGames
            : contextGames.isEmpty
                ? scan.lineGames
                : <String>{...contextGames, ...scan.lineGames};
        processScan(scan, activeGames);
      }
    }

    if (hits.isEmpty) return '';
    final buf = StringBuffer('**术语译法**：下列对照为官方/社区通行译名，'
        '译文中出现的对应专有名词必须使用给出的译法（含其简称形式）：');
    hits.forEach((form, chosen) {
      buf.write('\n   - 「$form」→「$chosen」');
    });
    return buf.toString();
  }

  static bool _isFormEligibleForSubstring(
    String form,
    List<String> ids,
    Set<String> activeGames,
    bool isAscii,
  ) {
    final len = form.length;
    if (len >= 3) {
      if (kCommonNonGameWords.contains(form)) {
        if (activeGames.isEmpty) return false;
        return ids.any(
          (id) => id.startsWith('game|') || activeGames.contains(_tableOf(id)),
        );
      }
      return true;
    }

    if (len == 2) {
      // 纯 ASCII 的 2 字母简称（ba / ak / ...）：仅在游戏语境或作为 game| 且整词出现时匹配
      if (isAscii) {
        if (activeGames.isEmpty) return false;
        return ids.any(
          (id) => id.startsWith('game|') || activeGames.contains(_tableOf(id)),
        );
      }
      // 日常词守卫表中的 2 字词：必须命中对应游戏语境才解锁
      if (kCommonNonGameWords.contains(form)) {
        if (activeGames.isEmpty) return false;
        return ids.any(
          (id) => id.startsWith('game|') || activeGames.contains(_tableOf(id)),
        );
      }
      // 2 字游戏名或 2 字专有名词（角色/组织/地点/武器/圣遗物）：无语境也可参与句中匹配
      final isProper = ids.any(
        (id) => id.startsWith('game|') || kGlossaryProperShortIds.contains(id),
      );
      if (isProper) return true;
      // 其它 2 字词（如 term/item/concept）：仅在对应游戏语境下解锁
      if (activeGames.isEmpty) return false;
      return ids.any((id) => activeGames.contains(_tableOf(id)));
    }

    // len == 1：仅 1 字角色名且命中对应游戏语境
    if (activeGames.isEmpty) return false;
    return ids.any(
      (id) =>
          kGlossarySingleCharCharacterIds.contains(id) &&
          activeGames.contains(_tableOf(id)),
    );
  }

  /// 带原文索引映射的归一化：单遍 BMP 查表，保留匹配跨度回溯原始子串的能力。
  static _NormResult _normalizeWithMap(String src) {
    final n = src.length;
    if (n == 0) return const _NormResult('', <int>[], <int>[]);
    final tbl = _hantTable;
    final out = Uint16List(n);
    final starts = List<int>.filled(n, 0);
    final ends = List<int>.filled(n, 0);
    var outLen = 0;
    var i = 0;
    while (i < n) {
      final cu = src.codeUnitAt(i);
      if (_isMiddleDotUnit(cu)) {
        var dotStart = i;
        while (outLen > 0 && _isSpaceUnit(out[outLen - 1])) {
          outLen--;
          dotStart = starts[outLen];
        }
        var j = i + 1;
        while (j < n && _isSpaceUnit(src.codeUnitAt(j))) {
          j++;
        }
        out[outLen] = 0x00B7;
        starts[outLen] = dotStart;
        ends[outLen] = j;
        outLen++;
        i = j;
        continue;
      }
      int mapped;
      if (cu >= 0x41 && cu <= 0x5A) {
        mapped = cu + 32;
      } else {
        final f = tbl[cu];
        if (f != 0) {
          mapped = f;
        } else if (_needsUnicodeLower(cu)) {
          final low = src[i].toLowerCase();
          final lc = low.codeUnitAt(0);
          final lf = low.length == 1 ? tbl[lc] : 0;
          mapped = lf != 0 ? lf : lc;
          if (low.length > 1) {
            // 极罕见的 1->N 小写扩展（如 İ）
            return _normalizeWithMapSlow(src);
          }
        } else {
          mapped = cu;
        }
      }
      out[outLen] = mapped;
      starts[outLen] = i;
      ends[outLen] = i + 1;
      outLen++;
      i++;
    }
    return _NormResult(
      String.fromCharCodes(out, 0, outLen),
      outLen == n ? starts : starts.sublist(0, outLen),
      outLen == n ? ends : ends.sublist(0, outLen),
    );
  }

  static _NormResult _normalizeWithMapSlow(String src) {
    final tbl = _hantTable;
    final out = <int>[];
    final starts = <int>[];
    final ends = <int>[];
    var i = 0;
    final n = src.length;
    while (i < n) {
      final cu = src.codeUnitAt(i);
      if (_isMiddleDotUnit(cu)) {
        var dotStart = i;
        while (out.isNotEmpty && _isSpaceUnit(out.last)) {
          out.removeLast();
          dotStart = starts.removeLast();
          ends.removeLast();
        }
        var j = i + 1;
        while (j < n && _isSpaceUnit(src.codeUnitAt(j))) {
          j++;
        }
        out.add(0x00B7);
        starts.add(dotStart);
        ends.add(j);
        i = j;
        continue;
      }
      final low = src[i].toLowerCase();
      for (var k = 0; k < low.length; k++) {
        final lc = low.codeUnitAt(k);
        final lf = tbl[lc];
        out.add(lf != 0 ? lf : lc);
        starts.add(i);
        ends.add(i + 1);
      }
      i++;
    }
    return _NormResult(String.fromCharCodes(out), starts, ends);
  }

  static bool _isMiddleDotUnit(int cu) =>
      cu == 0x00B7 || cu == 0x30FB || cu == 0x2022 || cu == 0x2027;

  static bool _isSpaceUnit(int cu) =>
      cu == 0x20 || cu == 0x09 || cu == 0x3000;

  static bool _isAsciiForm(String form) {
    for (final r in form.codeUnits) {
      if (r > 0x7F) return false;
    }
    return true;
  }

  static bool _isWordChar(int r) =>
      (r >= 0x30 && r <= 0x39) ||
      (r >= 0x41 && r <= 0x5A) ||
      (r >= 0x61 && r <= 0x7A);

  static bool _isCjkCodeUnit(int cu) =>
      (cu >= 0x3400 && cu <= 0x4DBF) ||
      (cu >= 0x4E00 && cu <= 0x9FFF) ||
      (cu >= 0xF900 && cu <= 0xFAFF);

  static bool _hasWordOrCjk(String s) {
    for (final cu in s.codeUnits) {
      if (_isWordChar(cu) ||
          _isCjkCodeUnit(cu) ||
          (cu >= 0x3040 && cu <= 0x30FF) ||
          (cu >= 0xAC00 && cu <= 0xD7AF)) {
        return true;
      }
    }
    return false;
  }

  static bool _hasNonCjkBoundaries(String s, int start, int end) {
    final beforeOk = start == 0 || !_isCjkCodeUnit(s.codeUnitAt(start - 1));
    final afterOk = end >= s.length || !_isCjkCodeUnit(s.codeUnitAt(end));
    return beforeOk && afterOk;
  }
}
