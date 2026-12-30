/// 应用字体的内置选项与存储取值约定。
///
/// 存储位置：[SettingBoxKey.appFont]（字符串或 null），取值只有三种含义：
///
/// * `null`                        —— 从未设置过（含旧版本升级上来的用户）。
///                                    解析为**内置字体**，即 1.1.0 起的新默认。
/// * [AppFont.systemSentinel]      —— 用户显式选择「系统默认」，解析为 `null`，
///                                    即交给平台默认字体。
/// * 其它字体族名                   —— 系统字体名或已导入字体的族名，原样使用。
///
/// 之所以把「未设置」与「显式选系统默认」区分开：1.1.0 内嵌了霞鹜文楷并希望
/// 老用户也能直接看到，但又要允许用户明确地退回系统字体。两者在旧数据里
/// 都是 `null`，无法区分，于是给「显式系统默认」单独一个哨兵值。
abstract final class AppFont {
  /// 内置字体（随安装包分发）的字体族名。
  ///
  /// 必须与 `pubspec.yaml` 中 `fonts:` 声明的 family 完全一致，
  /// 且该 family 与字体文件内部 name 表的 Family 名相同
  /// （霞鹜文楷 = `LXGW WenKai`），避免同名歧义。
  static const String bundledFamily = 'LXGW WenKai';

  /// 内置字体在界面上显示的名字（中文名，便于识别）
  static const String bundledLabel = '霞鹜文楷';

  /// 内置字体项目主页，用于致谢
  static const String bundledHomepage = 'https://github.com/lxgw/LxgwWenKai';

  /// 内置传统蒙文无衬线（黑体）回退字体族名：Noto Sans Mongolian (SIL OFL 1.1)。
  ///
  /// 传统蒙文（`mn-Mong`）默认使用无衬线黑体以保障横排识读清晰度，
  /// 作为 `fontFamilyFallback` 挂入主题、语言列表、弹幕与字幕。
  static const String bundledMongolianFamily = 'Noto Sans Mongolian';

  /// 内置传统蒙文字体在界面上显示的名字
  static const String bundledMongolianLabel = 'Noto Sans Mongolian';

  /// 内置传统蒙文字体项目主页，用于致谢
  static const String bundledMongolianHomepage =
      'https://github.com/notofonts/mongolian';

  /// 按需下载肖伯纳字母（`en-Shaw`）无衬线回退字体族名：Noto Sans Shavian (SIL OFL 1.1)。
  static const String bundledShavianFamily = 'Noto Sans Shavian';

  /// 按需下载肖伯纳字母字体在界面上显示的名字
  static const String bundledShavianLabel = 'Noto Sans Shavian';

  /// 按需下载肖伯纳字母字体项目主页，用于致谢
  static const String bundledShavianHomepage =
      'https://github.com/notofonts/shavian';

  /// 全局字体回退列表（含按需下载的传统蒙文与肖伯纳字母字体，确保无需依赖系统字体）。
  static const List<String> bundledFontFallback = <String>[
    bundledMongolianFamily,
    bundledShavianFamily,
  ];

  /// 「显式选择系统默认」的哨兵值。正常字体族名不会长成这个样子。
  static const String systemSentinel = '__system_default__';

  /// 该存储值是否指向内置字体（含未设置的情形）。
  static bool isBundled(String? stored) =>
      stored == null || stored == bundledFamily;

  /// 该存储值是否表示「系统默认」。未设置不算：3.9.1 起默认仍是霞鹜文楷。
  static bool isSystem(String? stored) => stored == systemSentinel;

  /// 把存储值解析成实际交给 Flutter 的 `fontFamily`：
  /// 系统默认返回 `null`（用平台默认），其余返回具体字体族名。
  ///
  /// 未设置时返回内置字体：默认就是霞鹜文楷（3.9.1 起恢复）。
  static String? resolve(String? stored) {
    if (isSystem(stored)) return null;
    return stored ?? bundledFamily;
  }
}
