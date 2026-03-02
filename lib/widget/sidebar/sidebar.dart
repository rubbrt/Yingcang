import 'package:flutter/material.dart';
import 'package:yingcang/models/sort_type.dart';
import 'package:yingcang/widget/sidebar/sortbutton.dart';
import 'package:yingcang/widget/sidebar/addbutton.dart';
import 'package:yingcang/data/movie_dao.dart';
import 'package:yingcang/widget/sidebar/addmoviedialog.dart';
import 'package:yingcang/widget/sidebar/leetcode_button.dart';

class Sidebar extends StatelessWidget {
  final SortType currentSort;
  final ValueChanged<SortType> onSortSelected;
  final MovieDao movieDao; // 新增：接收 DAO 实例

  const Sidebar({
    super.key,
    required this.currentSort,
    required this.onSortSelected,
    required this.movieDao, // 新增参数
  });

  // 打开添加电影弹窗
  void _openAddMovieDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AddMovieDialog(movieDao: movieDao),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: Colors.grey[50],
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ClipRRect(
          //   borderRadius: BorderRadius.circular(20), // 圆角半径
          //   // 如果要做圆形 Logo，使用 ClipOval 包裹
          //   // ClipOval(
          //   //   child: Image.asset(...),
          //   // )
          //   child: Image.asset(
          //     'assets/app_logo.png',
          //     width: 120,
          //     height: 120,
          //     fit: BoxFit.cover,
          //   ),
          // ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 圆形Logo
              ClipOval(
                child: Image.asset(
                  'assets/app_logo.png',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              // 图片和文字之间的间距
              const SizedBox(width: 16),
              // App名称
              Text(
                '影藏',
                style: TextStyle(
                  fontSize: 24, // 字体大小
                  fontWeight: FontWeight.bold, // 加粗
                  color: const Color.fromARGB(255, 0, 0, 0), // 字体颜色
                ),
              ),
            ],
          ),
          const SizedBox(height: 24.0),

          // 排序选项整体卡片
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x0D000000),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 标题
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    "排序选项",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                // 三个排序按钮
                SortButton(
                  icon: Icons.access_time_filled,
                  text: "按创建时间排序",
                  selected: currentSort == SortType.createdTime,
                  sortType: SortType.createdTime,
                  onTap: onSortSelected,
                  isFirst: true,
                ),
                SortButton(
                  icon: Icons.star_rate_rounded,
                  text: "按评分排序",
                  selected: currentSort == SortType.rating,
                  sortType: SortType.rating,
                  onTap: onSortSelected,
                ),
                SortButton(
                  icon: Icons.title_rounded,
                  text: "按标题排序",
                  selected: currentSort == SortType.title,
                  sortType: SortType.title,
                  onTap: onSortSelected,
                  isLast: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32.0), // 加大间距区分功能区
          // 改造 AddButton：移除无关参数，绑定添加逻辑
          AddButton(
            icon: Icons.add,
            text: "添加电影",
            onTap: () => _openAddMovieDialog(context), // 点击打开添加弹窗
          ),

          const SizedBox(height: 16.0),

          // 力扣刷题日历按钮
          LeetCodeButton(movieDao: movieDao),
        ],
      ),
    );
  }
}
