import 'package:flutter/material.dart';
import 'package:yingcang/models/sort_type.dart';

/// 排序按钮（整合卡片内部样式）
class SortButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool selected;
  final SortType sortType;
  final ValueChanged<SortType> onTap;
  final bool isFirst;
  final bool isLast;

  const SortButton({
    super.key,
    required this.icon,
    required this.text,
    required this.selected,
    required this.sortType,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(sortType),
      child: Container(
        height: 48,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE8F4FD) : Colors.white,
          borderRadius: BorderRadius.vertical(
            top: isFirst ? const Radius.circular(8) : Radius.zero,
            bottom: isLast ? const Radius.circular(8) : Radius.zero,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? const Color(0xFF2196F3) : Colors.grey[500],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? const Color(0xFF2196F3) : Colors.grey[700],
                ),
              ),
            ),
            // if (selected)
            //   const Icon(
            //     Icons.check,
            //     size: 18,
            //     color: Color(0xFF2196F3),
            //   ),
          ],
        ),
      ),
    );
  }
}
