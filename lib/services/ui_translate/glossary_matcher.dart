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

  /// 按首 UTF-16 代码单元分桶的句中匹配形态列表（桶内按长度降序）。
  static Map<int, List<String>>? _substringBuckets;

  /// 按首 UTF-16 代码单元分桶的片段表形态列表（长度 ≥ 3，桶内按长度降序）。
  static Map<int, List<String>>? _fragmentBuckets;

  /// 游戏信号词 → 对应游戏表 id（不含 `game|` 前缀）。
  static Map<String, Set<String>>? _gameSignalToIds;

  /// 按首 UTF-16 代码单元分桶的游戏信号词（桶内按长度降序）。
  static Map<int, List<String>>? _gameSignalBuckets;

  /// 每个归一化形态对应且去重后的非 `game` 表集合（用于判断是否独占单一游戏）。
  static Map<String, Set<String>>? _formToTables;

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
    _substringBuckets = null;
    _fragmentBuckets = null;
    _gameSignalToIds = null;
    _gameSignalBuckets = null;
    _formToTables = null;
    _build();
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

  static String _foldToHans(String s) {
    final base = normalizeScript(s, 'Hans');
    StringBuffer? buf;
    for (var i = 0; i < base.length; i++) {
      final ch = base[i];
      final mapped = _extraHantToHans[ch];
      if (mapped != null) {
        buf ??= StringBuffer(base.substring(0, i));
        buf.write(mapped);
      } else {
        buf?.write(ch);
      }
    }
    return buf?.toString() ?? base;
  }

  /// 归一化形态：trim + 小写 + 繁→简无歧义字形折叠 + 统一各类中点并收拢中点两侧空白。
  static String normalizeForm(String s) {
    final t = s.trim().toLowerCase();
    if (t.isEmpty) return '';
    return _foldToHans(t.replaceAll(_middleDotRe, '·'));
  }

  static final RegExp _middleDotRe = RegExp(r'\s*[·・•‧]\s*');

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
    final formSeenIds = <String, Set<String>>{};
    final formToTables = <String, Set<String>>{};
    final gameSignalToIds = <String, Set<String>>{};

    void addCandidate(String rawForm, String id) {
      if (!isTableEnabled(id)) return;
      final norm = normalizeForm(rawForm);
      if (norm.isEmpty) return;

      void insertKey(String key) {
        final seen = formSeenIds.putIfAbsent(key, () => <String>{});
        if (seen.add(id)) {
          (formToIds[key] ??= <String>[]).add(id);
          final table = _tableOf(id);
          if (table.isNotEmpty && table != 'game') {
            (formToTables[key] ??= <String>{}).add(table);
          }
        }
      }

      insertKey(norm);
      final stripped = stripOuterQuotes(rawForm);
      if (stripped != rawForm.trim()) {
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

    // 构建句中匹配分桶：
    // - len >= 3：全部入桶
    // - len == 2：所有非纯标点形态均入桶，运行期再按专名集 / 守卫表 / activeGames 过滤
    // - len == 1：仅 CJK 且存在 kGlossarySingleCharCharacterIds 候选的形态入桶
    final subBuckets = <int, List<String>>{};
    formToIds.forEach((form, ids) {
      final len = form.length;
      if (len >= 3) {
        (subBuckets[form.codeUnitAt(0)] ??= <String>[]).add(form);
      } else if (len == 2) {
        if (_hasWordOrCjk(form)) {
          (subBuckets[form.codeUnitAt(0)] ??= <String>[]).add(form);
        }
      } else if (len == 1) {
        final cu = form.codeUnitAt(0);
        if (_isCjkCodeUnit(cu) &&
            ids.any(kGlossarySingleCharCharacterIds.contains)) {
          (subBuckets[cu] ??= <String>[]).add(form);
        }
      }
    });
    subBuckets.forEach((_, list) {
      list.sort((a, b) => b.length.compareTo(a.length));
    });

    // 构建片段表分桶（仅 len >= 3 且不在日常词守卫表内，作为未覆盖区域的兜底）
    final fragBuckets = <int, List<String>>{};
    kGlossaryFragmentIndex.forEach((form, _) {
      final norm = normalizeForm(form);
      if (norm.length < 3 || kCommonNonGameWords.contains(norm)) return;
      (fragBuckets[norm.codeUnitAt(0)] ??= <String>[]).add(norm);
    });
    fragBuckets.forEach((_, list) {
      list.sort((a, b) => b.length.compareTo(a.length));
    });

    // 游戏信号分桶
    final sigBuckets = <int, List<String>>{};
    gameSignalToIds.forEach((form, _) {
      (sigBuckets[form.codeUnitAt(0)] ??= <String>[]).add(form);
    });
    sigBuckets.forEach((_, list) {
      list.sort((a, b) => b.length.compareTo(a.length));
    });

    _formToIds = formToIds;
    _formToTables = formToTables;
    _substringBuckets = subBuckets;
    _fragmentBuckets = fragBuckets;
    _gameSignalToIds = gameSignalToIds;
    _gameSignalBuckets = sigBuckets;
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

  /// 识别文本集合中明确提及的游戏表 ID（仅统计已启用词表）。
  static Set<String> detectActiveGames(Iterable<String> texts) {
    final sigBuckets = _gameSignalBuckets;
    final sigMap = _gameSignalToIds;
    final subBuckets = _substringBuckets;
    final formToTables = _formToTables;
    if (sigBuckets == null || sigMap == null) return const {};

    final games = <String>{};
    for (final raw in texts) {
      if (raw.isEmpty || raw.length > 2000) continue;
      final norm = normalizeForm(raw);
      if (norm.isEmpty) continue;
      final seenUnits = <int>{};
      for (var i = 0; i < norm.length; i++) {
        seenUnits.add(norm.codeUnitAt(i));
      }

      // 1) 显式游戏名 / 社区简称信号
      for (final cu in seenUnits) {
        final forms = sigBuckets[cu];
        if (forms == null) continue;
        for (final form in forms) {
          final isAscii = _isAsciiForm(form);
          var idx = norm.indexOf(form);
          while (idx >= 0) {
            final end = idx + form.length;
            final ok = !isAscii || _hasAsciiWordAt(norm, idx, end);
            if (ok) {
              final owners = sigMap[form];
              if (owners != null) games.addAll(owners);
              break;
            }
            idx = norm.indexOf(form, idx + 1);
          }
        }
      }

      // 2) 独占单一游戏的 ≥3 字非日常专名信号（补充未写游戏名的标题/语境）
      if (subBuckets != null && formToTables != null) {
        for (final cu in seenUnits) {
          final forms = subBuckets[cu];
          if (forms == null) continue;
          for (final form in forms) {
            if (form.length < 3) break; // 桶内长度降序
            if (kCommonNonGameWords.contains(form)) continue;
            final tables = formToTables[form];
            if (tables == null || tables.length != 1) continue;
            final isAscii = _isAsciiForm(form);
            var idx = norm.indexOf(form);
            while (idx >= 0) {
              final end = idx + form.length;
              final ok = !isAscii || _hasAsciiWordAt(norm, idx, end);
              if (ok) {
                games.add(tables.first);
                break;
              }
              idx = norm.indexOf(form, idx + 1);
            }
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
    final fragIdx = kGlossaryFragmentIndex[key];
    if (fragIdx != null && !kCommonNonGameWords.contains(key)) {
      final frag = kGlossaryFragments[fragIdx][langCode];
      if (frag != null && frag.isNotEmpty) return frag;
    }

    return null;
  }

  /// 批量翻译前的术语提示词注入（最长不重叠跨度匹配 + 游戏语境消歧）。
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
    if (_formToIds == null || _substringBuckets == null) return '';

    final buckets = _substringBuckets!;
    final fragBuckets = _fragmentBuckets;
    final formToIds = _formToIds!;

    final contextTexts = <String>[
      ...contextLines,
      if (contextHint != null && contextHint.isNotEmpty) contextHint,
      if (sharedBatchContext) ...sources,
    ];
    final contextGames =
        contextTexts.isEmpty ? const <String>{} : detectActiveGames(contextTexts);

    final maxHits = sources.length <= 1 ? 20 : (sources.length * 4).clamp(20, 60);
    final perLineMax = sources.length <= 1 ? maxHits : 15;
    final hits = <String, String>{};
    final hitKeys = <String>{};

    for (final src in sources) {
      if (src.isEmpty || src.length > 2000) continue;
      if (hits.length >= maxHits) break;

      final srcWidth = widths?[src] ?? width;
      final activeGames = <String>{
        ...contextGames,
        ...detectActiveGames([src]),
      };

      final normed = _normalizeWithMap(src);
      final norm = normed.text;
      if (norm.isEmpty) continue;

      final seenUnits = <int>{};
      for (var i = 0; i < norm.length; i++) {
        seenUnits.add(norm.codeUnitAt(i));
      }

      final candidates = <_SpanHit>[];
      for (final cu in seenUnits) {
        final forms = buckets[cu];
        if (forms == null) continue;
        for (final form in forms) {
          final isAscii = _isAsciiForm(form);
          final ids = formToIds[form];
          if (ids == null || ids.isEmpty) continue;

          // 按长度分级准入
          if (!_isFormEligibleForSubstring(form, ids, activeGames, isAscii)) {
            continue;
          }

          var idx = norm.indexOf(form);
          while (idx >= 0) {
            final end = idx + form.length;
            var ok = true;
            if (isAscii) {
              ok = _hasAsciiWordAt(norm, idx, end);
            } else if (form.length == 1) {
              ok = _hasNonCjkBoundaries(norm, idx, end);
            }
            if (ok) {
              final chosen = resolve(
                form,
                langCode,
                srcWidth,
                activeGames: activeGames,
              );
              final surface = src.substring(
                normed.origStarts[idx],
                normed.origEnds[end - 1],
              );
              final isEmit = chosen != null &&
                  chosen.isNotEmpty &&
                  surface.trim().toLowerCase() != chosen.toLowerCase();
              // 即使该长词在目标语言缺译文或与原文同形，只要它本身是已命中的
              // 合法词条，就必须占据 [idx, end) 跨度，防止短词从长词内部误拆
              // （如「阿芙洛狄忒」在缺 ja 时仍挡住「阿芙 → フウ」）。
              // 注意：若某词因跨游戏冲突或日常词守卫被拦截（chosen == null 且
              // 并非缺译文），仅当确实存在该形态的已启用词条时阻挡较短子串。
              final hasAnyEnabledId = ids.any(isTableEnabled);
              if (isEmit || (hasAnyEnabledId && !kCommonNonGameWords.contains(form))) {
                candidates.add(
                  _SpanHit(
                    start: idx,
                    end: end,
                    surface: surface,
                    target: isEmit ? chosen : '',
                    formKey: form,
                  ),
                );
              }
            }
            idx = norm.indexOf(form, idx + 1);
          }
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

      // 未覆盖区域尝试片段表兜底（仅 len >= 3）
      if (fragBuckets != null && hits.length < maxHits && lineHits < perLineMax) {
        final fragCandidates = <_SpanHit>[];
        for (final cu in seenUnits) {
          final forms = fragBuckets[cu];
          if (forms == null) continue;
          for (final form in forms) {
            final fragIdx = kGlossaryFragmentIndex[form];
            if (fragIdx == null) continue;
            final target = kGlossaryFragments[fragIdx][langCode];
            if (target == null || target.isEmpty) continue;
            final isAscii = _isAsciiForm(form);
            var idx = norm.indexOf(form);
            while (idx >= 0) {
              final end = idx + form.length;
              if (!isAscii || _hasAsciiWordAt(norm, idx, end)) {
                var overlaps = false;
                for (var k = idx; k < end; k++) {
                  if (covered[k]) {
                    overlaps = true;
                    break;
                  }
                }
                if (!overlaps) {
                  final surface = src.substring(
                    normed.origStarts[idx],
                    normed.origEnds[end - 1],
                  );
                  if (surface.trim().toLowerCase() != target.toLowerCase()) {
                    fragCandidates.add(
                      _SpanHit(
                        start: idx,
                        end: end,
                        surface: surface,
                        target: target,
                        formKey: 'frag:$form',
                      ),
                    );
                  }
                }
              }
              idx = norm.indexOf(form, idx + 1);
            }
          }
        }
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

  /// 带原文索引映射的归一化：保留匹配跨度回溯原始子串的能力。
  static _NormResult _normalizeWithMap(String src) {
    final buf = StringBuffer();
    final starts = <int>[];
    final ends = <int>[];
    var i = 0;
    final n = src.length;
    while (i < n) {
      final cu = src.codeUnitAt(i);
      if (_isMiddleDotUnit(cu)) {
        // 吞掉中点前已经写入的紧邻空白
        final cur = buf.toString();
        var trimEnd = cur.length;
        while (trimEnd > 0 && _isSpaceUnit(cur.codeUnitAt(trimEnd - 1))) {
          trimEnd--;
        }
        var dotStart = i;
        if (trimEnd < cur.length) {
          dotStart = starts[trimEnd];
          buf
            ..clear()
            ..write(cur.substring(0, trimEnd));
          starts.length = trimEnd;
          ends.length = trimEnd;
        }
        var j = i + 1;
        while (j < n && _isSpaceUnit(src.codeUnitAt(j))) {
          j++;
        }
        buf.write('·');
        starts.add(dotStart);
        ends.add(j);
        i = j;
        continue;
      }
      final ch = _foldToHans(src[i].toLowerCase());
      if (ch.length == 1) {
        buf.write(ch);
        starts.add(i);
        ends.add(i + 1);
      } else {
        for (var k = 0; k < ch.length; k++) {
          buf.write(ch[k]);
          starts.add(i);
          ends.add(i + 1);
        }
      }
      i++;
    }
    return _NormResult(buf.toString(), starts, ends);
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

  static bool _hasAsciiWordAt(String hay, int start, int end) {
    final beforeOk = start == 0 || !_isWordChar(hay.codeUnitAt(start - 1));
    final afterOk = end >= hay.length || !_isWordChar(hay.codeUnitAt(end));
    return beforeOk && afterOk;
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
