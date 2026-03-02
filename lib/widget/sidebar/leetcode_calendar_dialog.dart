import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:yingcang/data/movie_dao.dart';
import 'package:yingcang/models/movie.dart';

/// 观影记录日历弹窗
/// 显示热力图风格的观影记录
class LeetCodeCalendarDialog extends StatefulWidget {
  final MovieDao movieDao;
  const LeetCodeCalendarDialog({super.key, required this.movieDao});

  @override
  State<LeetCodeCalendarDialog> createState() => _LeetCodeCalendarDialogState();
}

class _LeetCodeCalendarDialogState extends State<LeetCodeCalendarDialog> {
  // 当前显示的月份（默认本月）
  DateTime _currentMonth = DateTime.now();

  // 新增：存储当前悬浮的日期，用于实现悬浮特效
  DateTime? _hoveredDate;

  // 热力图颜色等级（从浅到深）- Logo 粉红渐变风格
  final List<Color> _heatColors = [
    const Color(0xFFEEEEEE), // 0部 - 灰色
    const Color.fromARGB(255, 236, 147, 147), // 1-2部 - 浅粉
    const Color.fromARGB(255, 222, 111, 111), // 3-5部 - 中粉
    const Color.fromARGB(255, 226, 72, 72), // 6-9部 - 深粉
    const Color.fromARGB(255, 227, 4, 23), // 10+部 - 最深红
  ];

  /// 将电影列表转换为日期统计 Map
  Map<DateTime, int> _convertToDateMap(List<Movie> movies) {
    final map = <DateTime, int>{};
    for (final movie in movies) {
      final date = DateTime(
        movie.createdTime.year,
        movie.createdTime.month,
        movie.createdTime.day,
      );
      map[date] = (map[date] ?? 0) + 1;
    }
    return map;
  }

  /// 获取某天的观影部数
  int _getMovieCount(DateTime date, Map<DateTime, int> movieData) {
    final key = DateTime(date.year, date.month, date.day);
    return movieData[key] ?? 0;
  }

  /// 根据观影部数获取颜色
  Color _getHeatColor(int count) {
    if (count == 0) return _heatColors[0];
    if (count <= 2) return _heatColors[1]; // 修正：原逻辑1-2部对应索引1，之前写错成1和2分开
    if (count <= 5) return _heatColors[2]; // 3-5部对应索引2
    if (count <= 9) return _heatColors[3]; // 6-9部对应索引3
    return _heatColors[4]; // 10+部对应索引4
  }

  /// 切换到上个月
  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  /// 切换到下个月
  void _nextMonth() {
    final next = DateTime(_currentMonth.year, _currentMonth.month + 1);
    if (next.isBefore(DateTime.now().add(const Duration(days: 1)))) {
      setState(() {
        _currentMonth = next;
      });
    }
  }

  /// 计算连续观影天数
  int _calculateStreak(Map<DateTime, int> movieData) {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final date = DateTime(now.year, now.month, now.day - i);
      if (_getMovieCount(date, movieData) > 0) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    return streak;
  }

  /// 计算总观影部数
  int _calculateTotal(Map<DateTime, int> movieData) {
    return movieData.values.fold(0, (sum, count) => sum + count);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Movie>>(
      stream: widget.movieDao.watchAllByCreatedTime(),
      builder: (context, snapshot) {
        final movies = snapshot.data ?? [];
        final movieData = _convertToDateMap(movies);
        final streak = _calculateStreak(movieData);
        final total = _calculateTotal(movieData);

        return _buildDialog(movieData, streak, total);
      },
    );
  }

  Widget _buildDialog(Map<DateTime, int> movieData, int streak, int total) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 480,
        padding: const EdgeInsets.all(24),
        // 关键修改1：用Semantics包裹弹窗内容，统一管理无障碍节点
        child: Semantics(
          label: '观影日历弹窗',
          container: true,
          excludeSemantics: true, // 阻止子节点生成多余无障碍节点
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题栏
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '观影记录',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                    // 关键优化：给按钮添加明确的无障碍标签
                    tooltip: '关闭弹窗',
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 统计信息
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard(
                    '连续观影',
                    streak.toString(),
                    Icons.local_fire_department,
                    const Color(0xFFFF6B6B),
                  ),
                  _buildStatCard(
                    '总观影',
                    '$total部',
                    Icons.movie,
                    const Color(0xFFFF4757),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 月份导航
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _previousMonth,
                    tooltip: '上个月',
                  ),
                  Text(
                    '${_currentMonth.year}年${_currentMonth.month}月',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _nextMonth,
                    tooltip: '下个月',
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 日历网格
              _buildCalendarGrid(movieData),

              const SizedBox(height: 16),

              // 图例
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '少 ',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  ..._heatColors.map(
                    (color) => Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const Text(
                    ' 多',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 构建统计卡片
  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        // 修复：withValues不是Color的方法，替换为withOpacity
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  /// 构建日历网格
  Widget _buildCalendarGrid(Map<DateTime, int> movieData) {
    final firstDayOfMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month,
      1,
    );
    final daysInMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + 1,
      0,
    ).day;
    final firstWeekday = firstDayOfMonth.weekday % 7; // 0 = 周日

    return Column(
      children: [
        // 星期标题
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const ['日', '一', '二', '三', '四', '五', '六']
              .map(
                (day) => SizedBox(
                  width: 48,
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        // 日期网格
        Wrap(
          alignment: WrapAlignment.start,
          children: [
            // 前置空白
            ...List.generate(
              firstWeekday,
              (_) => const SizedBox(width: 48, height: 48),
            ),
            // 日期
            ...List.generate(daysInMonth, (index) {
              final day = index + 1;
              final date = DateTime(
                _currentMonth.year,
                _currentMonth.month,
                day,
              );
              final count = _getMovieCount(date, movieData);
              final isToday =
                  DateTime.now().year == date.year &&
                  DateTime.now().month == date.month &&
                  DateTime.now().day == day;
              // 判断当前格子是否被悬浮
              final isHovered = _hoveredDate == date;

              return Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(4),
                child: ExcludeSemantics(
                  child: Tooltip(
                    message: count > 0 ? '$day日: 观影$count部' : '$day日: 无观影',
                    // 整合：MouseRegion监听悬浮 + InkWell水波纹 + AnimatedContainer动画
                    child: MouseRegion(
                      // 鼠标悬浮显示手型
                      cursor: SystemMouseCursors.click,
                      // 监听悬浮进入/离开
                      onEnter: (_) => setState(() => _hoveredDate = date),
                      onExit: (_) => setState(() => _hoveredDate = null),
                      child: InkWell(
                        // 水波纹颜色适配
                        splashColor: count > 0
                            ? Colors.white12
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(6),
                        // 点击事件
                        onTap: () {
                          print(
                            '点击了${_currentMonth.year}年${_currentMonth.month}月$day日，观影$count部',
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: double.infinity,
                          height: double.infinity,
                          // 缩放特效：悬浮时放大1.1倍
                          transform: isHovered
                              ? (Matrix4.identity()..scale(1.1))
                              : Matrix4.identity(),
                          transformAlignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _getHeatColor(count),
                            borderRadius: BorderRadius.circular(6),
                            // 高亮边框：今日红框优先，悬浮白框次之
                            border: isToday
                                ? Border.all(
                                    color: const Color(0xFFFF4757),
                                    width: 2,
                                  )
                                : isHovered
                                ? Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                    strokeAlign: BorderSide.strokeAlignOutside,
                                  )
                                : null,
                            // 高亮阴影：悬浮时添加
                            boxShadow: isHovered
                                ? [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 6,
                                      offset: const Offset(1, 2),
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              day.toString(),
                              style: TextStyle(
                                fontSize: 12,
                                // 悬浮/今日 文字加粗
                                fontWeight: isToday || isHovered
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: count > 0
                                    ? Colors.white
                                    : Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}
