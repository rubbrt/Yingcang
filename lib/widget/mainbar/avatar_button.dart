import 'package:flutter/material.dart';
import 'dart:io'; // 新增：处理本地文件路径
import '../profile/profile_page.dart';
import '../../data/user_settings_dao.dart';

/// 头像按钮组件
/// 显示在搜索栏右侧，点击跳转到个人主页
// 关键修改1：从 StatelessWidget 改为 StatefulWidget
class AvatarButton extends StatefulWidget {
  const AvatarButton({super.key});

  @override
  State<AvatarButton> createState() => _AvatarButtonState();
}

class _AvatarButtonState extends State<AvatarButton> {
  // 关键修改2：本地维护头像/昵称/注册天数，支持刷新
  String? _avatarPath;
  String _nickname = '';
  int _daysSinceRegister = 0;

  //程序一启动就加载数据
  @override
  void initState() {
    super.initState();
    // 初始化时读取最新数据
    _loadUserData();
  }

  //从个人页返回时刷新数据
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 每次页面依赖变化时（比如从个人页返回），重新读取数据
    _loadUserData();
  }

  /// 从 SharedPreferences 加载最新的用户数据
  Future<void> _loadUserData() async {
    final service = UserSettingsService();
    await service.init();
    setState(() {
      _avatarPath = service.getAvatarPath();
      _nickname = service.getNickname();
      _daysSinceRegister = service.getDaysSinceRegister();
    });
  }

  //跳转到个人页并传最新数据
  void _navigateToProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          avatarUrl: _avatarPath,
          nickname: _nickname,
          daysSinceRegister: _daysSinceRegister,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _navigateToProfile(context),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFE0E0E0), // 浅灰色默认背景
          image: _avatarPath != null
              ? DecorationImage(
                  image: _getImageProvider(_avatarPath!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: _avatarPath == null
            ? const Icon(
                Icons.movie_filter, // 电影胶片图标
                color: Colors.white,
                size: 24,
              )
            : null,
      ),
    );
  }

  /// 根据路径获取图片提供者（关键修改3：支持本地文件路径）
  ImageProvider _getImageProvider(String url) {
    // 1. 网络图片（http/https 开头）
    if (url.startsWith('http')) {
      return NetworkImage(url);
    }
    // 2. 本地文件路径（包含 / 或 \）
    if (url.contains('/') || url.contains('\\')) {
      return FileImage(File(url));
    }
    // 3. 项目内资源图片（比如 assets/avatar.png）
    return AssetImage(url);
  }
}
