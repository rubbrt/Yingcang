import 'package:flutter/material.dart';
import 'package:yingcang/widget/sidebar/sidebar.dart';
import 'package:yingcang/widget/mainbar/mainbar.dart';
import 'package:yingcang/models/sort_type.dart';
import 'package:yingcang/data/app_database.dart';
import 'package:yingcang/data/movie_dao.dart';

// 主页面，包含侧边栏和主内容区 二者的父组件
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  SortType currentSort = SortType.createdTime;

  // 父组件统一初始化 DAO（全局唯一，子组件共享）
  late final AppDatabase _db;
  late final MovieDao _movieDao;

  @override
  void initState() {
    super.initState();
    // 初始化数据库和 DAO（只执行一次）
    _db = AppDatabase.instance;
    _movieDao = MovieDao(_db);
  }

  void _onSortChanged(SortType sortType) {
    setState(() {
      currentSort = sortType;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Sidebar(
          currentSort: currentSort,
          onSortSelected: _onSortChanged,
          movieDao: _movieDao,
        ),
        Expanded(
          child: Mainbar(movieDao: _movieDao, currentSort: currentSort),
        ),
      ],
    );
  }
}
