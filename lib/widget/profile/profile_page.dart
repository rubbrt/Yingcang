import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'dart:io';
import '../../data/user_settings_dao.dart';
import '../../api_service.dart';
import 'models/personality_tag.dart';
import 'services/personality_service.dart';
import 'widgets/personality_tags_widget.dart';

/// 个人主页
/// 包含用户身份信息和 AI 观影人格分析
///
/// 模块化结构：
/// - models/personality_tag.dart: 观影人格标签数据模型
/// - services/personality_service.dart: 观影人格分析业务逻辑
/// - widgets/personality_tags_widget.dart: 观影人格分析 UI 组件
class ProfilePage extends StatefulWidget {
  final String? avatarUrl;
  final String? nickname;
  final int? daysSinceRegister;

  const ProfilePage({
    super.key,
    this.avatarUrl,
    this.nickname,
    this.daysSinceRegister,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nicknameController;
  bool _isEditingNickname = false;
  String? _localAvatarPath;
  final UserSettingsService _userSettingsService = UserSettingsService();
  int _daysSinceRegister = 0;
  bool _isGenerating = false;
  String _analysisText = '';
  late final PersonalityService _personalityService;
  final List<PersonalityTag> _personalityTags = [];

  @override
  void initState() {
    super.initState();
    _personalityService = PersonalityService(_userSettingsService);
    _initUserData();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  /// 初始化用户数据
  Future<void> _initUserData() async {
    await _userSettingsService.init();

    final latestNickname = _userSettingsService.getNickname() ?? '影藏用户';
    _nicknameController = TextEditingController(text: latestNickname);

    final latestAvatarPath =
        _userSettingsService.getAvatarPath() ?? widget.avatarUrl;
    _localAvatarPath = latestAvatarPath;

    _daysSinceRegister = _userSettingsService.getDaysSinceRegister() ?? 0;

    _loadSavedPersonalityData();

    setState(() {});
  }

  /// 加载已保存的观影人格数据
  void _loadSavedPersonalityData() {
    final personalityData = _personalityService.loadPersonalityData();
    if (personalityData != null) {
      setState(() {
        _analysisText = personalityData['evaluation']!;
        _personalityTags.clear();
        _personalityTags.addAll(
          _personalityService.parseTagsFromString(personalityData['tags']!),
        );
      });
    } else {
      setState(() {
        _analysisText = _personalityService.getDefaultEvaluationText();
      });
    }
  }

  void _toggleTagHighlight(int index) {
    setState(() {
      _personalityTags[index].isHighlighted =
          !_personalityTags[index].isHighlighted;
    });
  }

  void _startEditingNickname() {
    setState(() {
      _isEditingNickname = true;
    });
  }

  void _saveNickname() async {
    setState(() {
      _isEditingNickname = false;
    });
    await _userSettingsService.setNickname(_nicknameController.text);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('昵称保存成功')));
    }
  }

  Future<void> _pickAvatarImage() async {
    const group = XTypeGroup(
      label: '图片',
      extensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp'],
    );
    final file = await openFile(acceptedTypeGroups: [group]);
    if (file != null) {
      setState(() {
        _localAvatarPath = file.path;
      });
      await _userSettingsService.setAvatarPath(file.path);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('头像保存成功')));
      }
    }
  }

  String? get _currentAvatarUrl {
    return _localAvatarPath ?? widget.avatarUrl;
  }

  Future<void> _generatePersonalityAnalysis() async {
    String? apiKey = _userSettingsService.getGLMApiKey();

    if (apiKey == null || apiKey.isEmpty) {
      apiKey = await _showApiKeyInputDialog();
      if (apiKey == null || apiKey.isEmpty) return;
      await _userSettingsService.setGLMApiKey(apiKey);
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final glmService = GLMApiService(apiKey: apiKey);
      final result = await glmService.getMoviePersonalityAnalysis();

      if (result.isSuccess) {
        final tags = _personalityService.parseTagsFromString(
          result.personalityTags,
        );

        setState(() {
          _personalityTags.clear();
          _personalityTags.addAll(tags);
          _analysisText = result.impressionEvaluation;
        });

        await _personalityService.savePersonalityData(
          result.personalityTags,
          result.impressionEvaluation,
        );

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('观影人格分析生成成功！')));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('生成失败：${result.errorMessage}')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('发生错误：$e')));
      }
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<String?> _showApiKeyInputDialog() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('输入智谱 AI API Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '首次使用需要配置智谱 AI 的 API Key。您可以在 https://open.bigmodel.cn 获取。',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: '请输入 API Key',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  ImageProvider _getImageProvider(String url) {
    if (url.startsWith('http')) {
      return NetworkImage(url);
    }
    if (url.contains('\\') || url.contains('/')) {
      return FileImage(File(url));
    }
    return AssetImage(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '个人主页',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========== 用户身份信息区 ==========
            _buildUserIdentitySection(),

            const SizedBox(height: 32),

            // ========== AI 观影人格分析区 ==========
            PersonalityTagsWidget(
              tags: _personalityTags,
              analysisText: _analysisText,
              isGenerating: _isGenerating,
              onGenerate: _generatePersonalityAnalysis,
              onTagTap: _toggleTagHighlight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserIdentitySection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final avatarSize = screenWidth / 6;
    final avatarPath = _currentAvatarUrl;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: _pickAvatarImage,
          child: Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE0E0E0),
              image: avatarPath != null
                  ? DecorationImage(
                      image: _getImageProvider(avatarPath),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: avatarPath == null
                ? const Icon(Icons.movie_filter, color: Colors.white, size: 40)
                : null,
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNicknameRow(),

              const SizedBox(height: 8),

              Text(
                '影藏 $_daysSinceRegister 天用户',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNicknameRow() {
    if (_isEditingNickname) {
      return Row(
        children: [
          Expanded(
            child: TextField(
              controller: _nicknameController,
              autofocus: true,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              onSubmitted: (_) => _saveNickname(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.check, color: Color(0xFF4CAF50)),
            onPressed: _saveNickname,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      );
    }

    return Row(
      children: [
        Text(
          _nicknameController.text,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _startEditingNickname,
          child: Icon(Icons.edit, color: Colors.grey[400], size: 20),
        ),
      ],
    );
  }
}
