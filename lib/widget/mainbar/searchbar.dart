// movie_search_bar.dart (建议新建文件，也可放在原文件顶部)
import 'package:flutter/material.dart';

/// 独立的电影搜索栏组件
class MovieSearchBar extends StatefulWidget {
  /// 搜索关键词变化时的回调
  final ValueChanged<String> onSearchChanged;

  /// 可选的初始搜索值
  final String? initialValue;

  const MovieSearchBar({
    super.key,
    required this.onSearchChanged,
    this.initialValue,
  });

  @override
  State<MovieSearchBar> createState() => _MovieSearchBarState();
}

class _MovieSearchBarState extends State<MovieSearchBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    // 初始化控制器，设置初始值
    _searchController = TextEditingController(text: widget.initialValue ?? '');

    // 监听输入变化，将关键词传递给父组件
    _searchController.addListener(() {
      final keyword = _searchController.text.trim().toLowerCase();
      widget.onSearchChanged(keyword);
    });
  }

  @override
  void dispose() {
    _searchController.dispose(); // 释放控制器
    super.dispose();
  }

  /// 清空搜索框
  void _clearSearch() {
    _searchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final currentKeyword = _searchController.text.trim();

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: '搜索电影...',
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            // 有内容时显示清空按钮
            suffixIcon: currentKeyword.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: _clearSearch,
                    tooltip: '清空搜索',
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[100],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          style: const TextStyle(fontSize: 14),
          // 按回车触发搜索（可选增强）
          onSubmitted: (value) =>
              widget.onSearchChanged(value.trim().toLowerCase()),
        ),
      ),
    );
  }
}
