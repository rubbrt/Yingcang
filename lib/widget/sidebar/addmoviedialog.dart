import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_selector/file_selector.dart';
import 'package:yingcang/data/movie_dao.dart';
import 'package:yingcang/models/image_source_type.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'dart:io';

class AddMovieDialog extends StatefulWidget {
  final MovieDao movieDao;

  const AddMovieDialog({super.key, required this.movieDao});

  @override
  State<AddMovieDialog> createState() => _AddMovieDialogState();
}

class _AddMovieDialogState extends State<AddMovieDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _ratingController = TextEditingController();
  final _reviewController = TextEditingController();
  final _imageDataController = TextEditingController();

  ImageSourceType _selectedImageType = ImageSourceType.base64;
  Widget? _previewImage; // 海报预览组件

  // 从剪贴板粘贴内容
  Future<void> _pasteFromClipboard() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    if (clipboardData != null &&
        clipboardData.text != null &&
        clipboardData.text!.isNotEmpty) {
      setState(() {
        _imageDataController.text = clipboardData.text!;
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('剪贴板为空！')));
      }
    }
  }

  // 选择本地图片文件
  Future<void> _pickFileFromExplorer() async {
    try {
      const XTypeGroup imageTypeGroup = XTypeGroup(
        label: '图片文件',
        extensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp'],
      );

      final XFile? file = await openFile(
        acceptedTypeGroups: [imageTypeGroup],
        initialDirectory: 'C:/Users',
      );

      if (file != null) {
        setState(() {
          _imageDataController.text = file.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('选择文件失败：$e')));
      }
    }
  }

  // 构建空海报占位框（未粘贴/选择图片时显示）
  Widget _buildEmptyPosterFrame() {
    return Container(
      width: 120, // 海报宽度，留出输入区域空间
      height: 160, // 海报高度，符合电影海报比例
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.circular(4),
        color: Colors.grey[200],
      ),
      child: const Center(
        child: Icon(Icons.image, size: 40, color: Colors.grey),
      ),
    );
  }

  // 更新海报预览图
  Future<void> _updatePreviewImage(String imageData) async {
    if (imageData.isEmpty) {
      setState(() => _previewImage = _buildEmptyPosterFrame());
      return;
    }

    Widget? previewWidget;
    try {
      if (_selectedImageType == ImageSourceType.file) {
        // 本地文件预览
        previewWidget = Image.file(
          File(imageData),
          fit: BoxFit.cover,
          width: 120,
          height: 160,
          errorBuilder: (context, error, stackTrace) =>
              _buildEmptyPosterFrame(),
        );
      } else {
        // 网络链接/Base64预览
        if (imageData.startsWith('http')) {
          previewWidget = Image.network(
            imageData,
            fit: BoxFit.cover,
            width: 120,
            height: 160,
            errorBuilder: (context, error, stackTrace) =>
                _buildEmptyPosterFrame(),
          );
        } else {
          // 处理Base64字符串
          String pureBase64 = imageData;
          if (pureBase64.contains(';base64,')) {
            pureBase64 = pureBase64.split(';base64,').last;
          }
          pureBase64 = pureBase64.replaceAll(RegExp(r'\s'), '');
          int paddingLength = (4 - (pureBase64.length % 4)) % 4;
          if (paddingLength > 0) {
            pureBase64 += '=' * paddingLength;
          }
          Uint8List bytes = base64.decode(pureBase64);
          previewWidget = Image.memory(
            bytes,
            fit: BoxFit.cover,
            width: 120,
            height: 160,
          );
        }
      }
    } catch (e) {
      debugPrint('海报加载失败：$e');
      previewWidget = _buildEmptyPosterFrame();
    }

    setState(() => _previewImage = previewWidget);
  }

  // 提交表单
  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        await widget.movieDao.insertMovie(
          title: _titleController.text,
          rating: double.parse(_ratingController.text),
          imageSourceType: _selectedImageType,
          imageData: _imageDataController.text,
          review: _reviewController.text,
        );
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('添加失败：$e')));
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // 初始化显示空海报框
    _previewImage = _buildEmptyPosterFrame();
    // 监听图片输入框变化，实时更新预览
    _imageDataController.addListener(() {
      _updatePreviewImage(_imageDataController.text);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _ratingController.dispose();
    _reviewController.dispose();
    _imageDataController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Center(child: Text('添加新电影')),
      // 适配窗口宽度，留出足够空间
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        // 整体可滚动，防止内容溢出
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),

                // 核心布局：海报 + 第一行（链接）+ 第二行（标题+评分） 并排
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 右侧：输入区域（占剩余宽度）
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              const Text(
                                '图片类型：',
                                style: TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 10),
                              Radio<ImageSourceType>(
                                value: ImageSourceType.file,
                                groupValue: _selectedImageType,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedImageType = value!;
                                    _imageDataController.clear();
                                  });
                                },
                              ),
                              const Text('本地图片文件'),
                              const SizedBox(width: 20),
                              Radio<ImageSourceType>(
                                value: ImageSourceType.base64,
                                groupValue: _selectedImageType,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedImageType = value!;
                                    _imageDataController.clear();
                                  });
                                },
                              ),
                              const Text('Base64字符串/图片链接'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // 第一行：图片链接/路径输入（缩小宽度，适配海报）
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _imageDataController,
                                  decoration: InputDecoration(
                                    labelText:
                                        _selectedImageType ==
                                            ImageSourceType.file
                                        ? '图片文件路径'
                                        : 'Base64字符串/图片链接',
                                    border: const OutlineInputBorder(),
                                    isDense: true, // 缩小输入框高度
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                  ),
                                  maxLines: 2,
                                  validator: (v) =>
                                      v?.isEmpty ?? true ? '请填写图片相关数据' : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed:
                                    _selectedImageType == ImageSourceType.file
                                    ? _pickFileFromExplorer
                                    : _pasteFromClipboard,
                                style: ElevatedButton.styleFrom(
                                  // 设置内边距来增加按钮高度，垂直方向设为较大值实现两行高效果
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12, // 水平内边距保持不变
                                    vertical: 24, // 垂直内边距增大，实现两行文字高度（可根据需要调整）
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(4),
                                    ), // 匹配输入框圆角
                                  ),
                                ),

                                // ElevatedButton.styleFrom(
                                //   padding: const EdgeInsets.symmetric(
                                //     horizontal: 12,
                                //     vertical: 8,
                                //   ),
                                child: Text(
                                  _selectedImageType == ImageSourceType.file
                                      ? '选择文件'
                                      : '粘贴',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // 第二行：电影标题 + 评分 并列（缩小宽度）
                          Row(
                            children: [
                              // 电影标题（占比2/3）
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _titleController,
                                  decoration: const InputDecoration(
                                    labelText: '电影标题',
                                    border: const OutlineInputBorder(),
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 15,
                                    ),
                                  ),
                                  validator: (v) =>
                                      v?.isEmpty ?? true ? '请输入标题' : null,
                                ),
                              ),
                              const SizedBox(width: 15),
                              // 评分（占比1/3）
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _ratingController,
                                  decoration: const InputDecoration(
                                    labelText: '评分（0-10）',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 15,
                                    ),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    if (v?.isEmpty ?? true) return '请输入评分';
                                    final rating = double.tryParse(v!);
                                    if (rating == null ||
                                        rating < 0 ||
                                        rating > 10) {
                                      return '请输入0-10的数字';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // 左侧：海报预览区（固定宽度，不挤压输入区域）
                    const SizedBox(width: 16),
                    Container(
                      margin: const EdgeInsets.only(right: 16),
                      child: _previewImage,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 影评输入框（长文案，可上下滚动）
                TextFormField(
                  controller: _reviewController,
                  decoration: const InputDecoration(
                    labelText: '电影影评',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true, // 标签对齐输入框顶部
                  ),
                  maxLines: null, // 取消最大行数限制，支持自动换行
                  minLines: 6, // 初始显示6行，适配长文案
                  maxLength: 2000, // 可选：限制最大输入长度
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline, // 支持换行
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        ElevatedButton(onPressed: _submitForm, child: const Text('添加')),
      ],
    );
  }
}
