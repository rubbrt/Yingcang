import 'package:flutter/material.dart';
import '../../../data/user_settings_dao.dart';
import '../models/personality_tag.dart';

/// 观影人格分析服务
/// 处理人格标签的生成、解析、存储和加载
///
/// 使用方式：
/// ```dart
/// final service = PersonalityService(userSettingsService);
/// final tags = service.parseTagsFromString("标签1,标签2");
/// await service.savePersonalityData("标签", "评价");
/// ```
class PersonalityService {
  /// 用户设置服务，用于本地存储读写
  final UserSettingsService _settingsService;

  /// 标签颜色方案列表
  /// 为标签提供循环使用的配色方案
  final List<Map<String, Color>> colorSchemes = [
    {'bg': const Color(0xFFE8F5E9), 'text': const Color(0xFF4CAF50)},
    {'bg': const Color(0xFFE3F2FD), 'text': const Color(0xFF2196F3)},
    {'bg': const Color(0xFFFFF3E0), 'text': const Color(0xFFFF9800)},
    {'bg': const Color(0xFFF3E5F5), 'text': const Color(0xFF9C27B0)},
    {'bg': const Color(0xFFFCE4EC), 'text': const Color(0xFFE91E63)},
    {'bg': const Color(0xFFE0F2F1), 'text': const Color(0xFF009688)},
    {'bg': const Color(0xFFFFF9C4), 'text': const Color(0xFFFBC02D)},
    {'bg': const Color(0xFFE8EAF6), 'text': const Color(0xFF3F51B5)},
  ];

  /// 创建服务实例
  ///
  /// [settingsService] 用户设置服务，用于读写本地存储
  PersonalityService(this._settingsService);

  /// 从逗号分隔的标签字符串解析出标签列表
  /// 支持按逗号、顿号、空格等多种分隔符拆分
  ///
  /// [tagsString] AI返回的逗号分隔标签字符串，如 "标签1,标签2,标签3"
  /// 返回 PersonalityTag 对象列表
  List<PersonalityTag> parseTagsFromString(String tagsString) {
    final List<String> individualTags = [];

    // 按逗号、顿号、空格等分隔符拆分
    final parts = tagsString
        .split(RegExp(r'[,，、\s]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    individualTags.addAll(parts);

    // 为每个标签分配颜色
    return individualTags.asMap().entries.map((entry) {
      final index = entry.key;
      final name = entry.value;
      final colors = colorSchemes[index % colorSchemes.length];
      return PersonalityTag(
        name: name,
        backgroundColor: colors['bg']!,
        textColor: colors['text']!,
      );
    }).toList();
  }

  /// 从本地存储加载观影人格数据
  ///
  /// 返回包含 'tags' 和 'evaluation' 的 Map
  /// 如果没有保存过数据，返回 null
  Map<String, String>? loadPersonalityData() {
    final savedTags = _settingsService.getPersonalityTags();
    final savedEvaluation = _settingsService.getPersonalityEvaluation();

    if (savedTags == null ||
        savedTags.isEmpty ||
        savedEvaluation == null ||
        savedEvaluation.isEmpty) {
      return null;
    }

    return {
      'tags': savedTags,
      'evaluation': savedEvaluation,
    };
  }

  /// 保存观影人格数据到本地存储
  ///
  /// [tags] 逗号分隔的标签字符串
  /// [evaluation] 印象评价文本
  /// 返回保存是否成功
  Future<bool> savePersonalityData(String tags, String evaluation) async {
    final tagsResult = await _settingsService.setPersonalityTags(tags);
    final evalResult = await _settingsService.setPersonalityEvaluation(evaluation);
    return tagsResult && evalResult;
  }

  /// 获取默认的评价提示文本
  /// 用于未生成过评价时的初始显示
  String getDefaultEvaluationText() {
    return '点击右上角「生成」按钮，AI将根据您的观影记录生成个性化的观影人格标签和评价。';
  }
}
