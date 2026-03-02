import 'package:flutter/material.dart';
import 'package:yingcang/models/movie.dart';
import 'package:yingcang/models/sort_type.dart';
import 'package:yingcang/data/movie_dao.dart';
import 'movie_card.dart';
import 'searchbar.dart';
import 'avatar_button.dart';

// Mainbar 主组件（支持动态列数的自适应瀑布流）
class Mainbar extends StatefulWidget {
  final MovieDao movieDao;
  final SortType currentSort;

  Mainbar({super.key, required this.movieDao, required this.currentSort});

  @override
  State<Mainbar> createState() => _MainbarState();
}

class _MainbarState extends State<Mainbar> {
  final TextEditingController _searchController = TextEditingController();
  String _searchKeyword = ''; // 存储从搜索栏传递过来的关键词

  // 处理搜索关键词变化
  void _handleSearchChanged(String keyword) {
    setState(() {
      _searchKeyword = keyword;
    });
  }

  // // 获取对应排序的 Stream
  // Stream<List<Movie>> _getMovieStream() {
  //   switch (currentSort) {
  //     case SortType.rating:
  //       return movieDao.watchAllByRating();
  //     case SortType.title:
  //       return movieDao.watchAllByTitle();
  //     default:
  //       return movieDao.watchAllByCreatedTime();
  //   }
  // }

  Stream<List<Movie>> _getFilteredMovieStream() {
    // 1. 先获取基础排序的Stream
    Stream<List<Movie>> baseStream;
    switch (widget.currentSort) {
      case SortType.rating:
        baseStream = widget.movieDao.watchAllByRating();
        break;
      case SortType.title:
        baseStream = widget.movieDao.watchAllByTitle();
        break;
      default:
        baseStream = widget.movieDao.watchAllByCreatedTime();
    }

    // 2. 如果有搜索关键词，过滤电影名称
    if (_searchKeyword.isNotEmpty) {
      return baseStream.map(
        (movies) => movies
            .where(
              (movie) => movie.title.toLowerCase().contains(_searchKeyword),
            )
            .toList(),
      );
    }

    // 无搜索关键词时返回原始列表
    return baseStream;
  }

  // 顶部导航搜索栏
  Widget _buildTopBar() {
    return AppBar(
      title: Row(
        children: [
          // 搜索框
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextField(
                controller: _searchController,
                onChanged: _handleSearchChanged,
                decoration: InputDecoration(
                  hintText: '搜索电影...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              ),
            ),
          ),
          // 头像按钮
          const AvatarButton(),
        ],
      ),
      backgroundColor: Colors.white,
      elevation: 1,
    );
  }

  // 自适应瀑布流列表（动态列数版本）
  Widget _buildMovieWaterfall() {
    return StreamBuilder<List<Movie>>(
      stream: _getFilteredMovieStream(),
      builder: (context, snapshot) {
        // 加载中状态
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 错误处理
        if (snapshot.hasError) {
          return Center(
            child: Text(
              '加载失败：${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        // 无数据处理
        final movies = snapshot.data ?? [];
        if (movies.isEmpty) {
          return const Center(child: Text('暂无电影数据，点击左侧添加～'));
        }

        // 核心：LayoutBuilder 获取父容器尺寸，动态计算列数和卡片尺寸
        return LayoutBuilder(
          builder: (context, constraints) {
            // ========== 可自定义的配置项 ==========
            const double minItemWidth = 250; // 每列卡片的最小宽度（控制列数的核心）
            const double crossAxisSpacing = 16.0; // 列之间的间距
            const double mainAxisSpacing = 16.0; // 行之间的间距
            const double padding = 16.0; // 整体的左右内边距
            const double cardAspectRatio = 0.65; // 卡片宽高比（宽:高 = 1:1.2）
            // =====================================

            // 1. 计算可用宽度：总宽度 - 左右内边距
            final double availableWidth = constraints.maxWidth - (padding * 2);

            // 2. 动态计算列数：可用宽度 / (最小宽度 + 列间距)，向下取整，至少1列
            int crossAxisCount =
                (availableWidth / (minItemWidth + crossAxisSpacing)).floor();
            crossAxisCount = crossAxisCount < 1 ? 1 : crossAxisCount;

            // 3. 计算每列卡片的实际宽度：扣除列间距后均分
            final double totalSpacing = crossAxisSpacing * (crossAxisCount - 1);
            final double itemWidth =
                (availableWidth - totalSpacing) / crossAxisCount;

            // 4. 构建自适应 GridView
            return Padding(
              padding: const EdgeInsets.all(padding),
              child: GridView.builder(
                // 禁止GridView滚动时的回弹效果（更适配Windows）
                physics: const ClampingScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount, // 动态列数（不再固定2列）
                  crossAxisSpacing: crossAxisSpacing,
                  mainAxisSpacing: mainAxisSpacing,
                  childAspectRatio: 1 / cardAspectRatio, // 宽高比（高度=宽度*1.2）
                ),
                itemCount: movies.length,
                itemBuilder: (context, index) {
                  final movie = movies[index];
                  return MovieCard(
                    movie: movie,
                    movieDao: widget.movieDao, // 传递 DAO 给卡片（用于删改）
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 顶部导航搜索栏
          _buildTopBar(),
          // 瀑布流电影列表（占满剩余空间）
          Expanded(child: _buildMovieWaterfall()),
        ],
      ),
    );
  }
}
