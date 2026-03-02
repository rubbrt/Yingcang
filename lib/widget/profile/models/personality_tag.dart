import 'package:flutter/material.dart';

/// 观影人格标签数据模型
/// 存储单个标签的显示属性
///
/// 使用方式：
/// ```dart
/// final tag = PersonalityTag(
///   name: '科幻迷',
///   backgroundColor: Color(0xFFE3F2FD),
///   textColor: Color(0xFF2196F3),
/// );
/// ```
class PersonalityTag {
  /// 标签显示名称
  final String name;

  /// 标签背景色
  final Color backgroundColor;

  /// 标签文字颜色
  final Color textColor;

  /// 是否处于高亮选中状态
  bool isHighlighted;

  /// 创建一个观影人格标签
  ///
  /// [name] 标签名称，必填
  /// [backgroundColor] 背景色，必填
  /// [textColor] 文字颜色，必填
  /// [isHighlighted] 是否高亮，默认为 false
  PersonalityTag({
    required this.name,
    required this.backgroundColor,
    required this.textColor,
    this.isHighlighted = false,
  });
}
