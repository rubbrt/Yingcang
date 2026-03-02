import 'package:flutter/material.dart';
import '../models/personality_tag.dart';

/// 观影人格分析区域组件
/// 展示用户的观影人格标签和综合分析评价
///
/// 使用方式：
/// ```dart
/// PersonalityTagsWidget(
///   tags: tagList,
///   analysisText: '这里是分析内容',
///   isGenerating: false,
///   onGenerate: () {},
///   onTagTap: (index) {},
/// )
/// ```
class PersonalityTagsWidget extends StatelessWidget {
  /// 观影人格标签列表
  final List<PersonalityTag> tags;

  /// 人格综合分析文本
  final String analysisText;

  /// 是否正在生成分析
  final bool isGenerating;

  /// 生成按钮回调
  final VoidCallback? onGenerate;

  /// 标签点击回调
  final Function(int index)? onTagTap;

  const PersonalityTagsWidget({
    super.key,
    required this.tags,
    required this.analysisText,
    this.isGenerating = false,
    this.onGenerate,
    this.onTagTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 模块标题 + 生成按钮
        _buildHeader(),

        const SizedBox(height: 10),

        // 观影人格标签栏
        _buildTags(),

        const SizedBox(height: 20),

        // 人格综合分析大卡片
        _buildAnalysisCard(),
      ],
    );
  }

  /// 构建标题栏（标题 + 生成按钮）
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          '我的观影人格',
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF666666),
            fontWeight: FontWeight.w500,
          ),
        ),
        // 生成按钮
        isGenerating
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : TextButton.icon(
                onPressed: onGenerate,
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: const Text('生成'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF2196F3),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
      ],
    );
  }

  /// 构建标签列表
  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: tags.asMap().entries.map((entry) {
        final index = entry.key;
        final tag = entry.value;
        return _PersonalityTagChip(
          tag: tag,
          onTap: () => onTagTap?.call(index),
        );
      }).toList(),
    );
  }

  /// 构建综合分析卡片
  Widget _buildAnalysisCard() {
    return _AnalysisCard(
      analysisText: analysisText,
    );
  }
}

/// 综合分析卡片组件 - 带悬停放大特效
class _AnalysisCard extends StatefulWidget {
  final String analysisText;

  const _AnalysisCard({
    required this.analysisText,
  });

  @override
  State<_AnalysisCard> createState() => _AnalysisCardState();
}

class _AnalysisCardState extends State<_AnalysisCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedScale(
        scale: _isHovering ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: Card(
            elevation: _isHovering ? 6 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.analysisText,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF666666),
                  height: 1.6,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 单个观影人格标签组件 - 带悬停放大特效
/// 内部使用，用于显示可点击的标签
class _PersonalityTagChip extends StatefulWidget {
  final PersonalityTag tag;
  final VoidCallback? onTap;

  const _PersonalityTagChip({
    required this.tag,
    this.onTap,
  });

  @override
  State<_PersonalityTagChip> createState() => _PersonalityTagChipState();
}

class _PersonalityTagChipState extends State<_PersonalityTagChip> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.tag.isHighlighted
        ? Color.lerp(widget.tag.backgroundColor, Colors.black, 0.1)!
        : widget.tag.backgroundColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedScale(
        scale: _isHovering ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: _isHovering
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              widget.tag.name,
              style: TextStyle(
                fontSize: 13,
                color: widget.tag.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
