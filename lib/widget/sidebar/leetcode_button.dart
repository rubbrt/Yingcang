import 'package:flutter/material.dart';
import 'package:yingcang/widget/sidebar/leetcode_calendar_dialog.dart';

/// iOS风格的观影日历按钮
class LeetCodeButton extends StatelessWidget {
  final dynamic movieDao;

  const LeetCodeButton({super.key, required this.movieDao});

  void _openCalendar(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => LeetCodeCalendarDialog(movieDao: movieDao),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openCalendar(context),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFFF9500).withOpacity(0.1), // iOS系统橙色透明背景
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFF9500), width: 1),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month, size: 20, color: Color(0xFFFF9500)),
            SizedBox(width: 8),
            Text(
              '观影日历',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Color(0xFFFF9500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
