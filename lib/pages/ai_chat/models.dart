/// 已载入到 AI 对话上下文中的单个分P元信息（只增不减，重置时清空）。
class LoadedPartContext {
  final int cid;
  final int page;
  final String title;
  final int? durationSeconds;
  final bool hasSubtitle;
  final int charCount;

  const LoadedPartContext({
    required this.cid,
    required this.page,
    required this.title,
    this.durationSeconds,
    required this.hasSubtitle,
    required this.charCount,
  });
}

class ChatMessage {
  final String role; // 'user' | 'assistant' | 'system'
  String content;
  bool isStreaming;
  String? templateName;
  final bool isDivider;

  /// 仅用于前端展示的本地提示消息（如无字幕提示），不出站发送给 API。
  final bool isLocalNotice;

  /// 分割线展示文案（为空时界面回退为「已载入视频上下文」）。
  final String? dividerText;

  /// 挂在上下文载入分割线上的分P字幕负载：不在界面渲染，
  /// 出站组装请求时合并附着到紧随其后的 user 消息正文开头。
  final String? contextPayload;

  /// 发送给 API 时的实际正文（如模板分析在多P下附加的聚焦范围提示）；
  /// 为空时直接使用 [content]，UI 展示始终使用 [templateName] / [content]。
  final String? apiContent;

  /// 多P场景下该助手消息的默认归属分P（当时间戳未显式标明分P且前文无线索时兜底）。
  final int? defaultPartPage;

  int _updateCount = 0;

  ChatMessage({
    required this.role,
    required this.content,
    this.isStreaming = false,
    this.templateName,
    this.isDivider = false,
    this.isLocalNotice = false,
    this.dividerText,
    this.contextPayload,
    this.apiContent,
    this.defaultPartPage,
  });

  /// Incremented on each content update during streaming, used as animation trigger
  int get updateCount => _updateCount;

  void appendContent(String token) {
    content += token;
    _updateCount++;
  }
}
