import 'package:flutter/material.dart';
import 'package:yingcang/models/movie.dart';
import 'package:yingcang/data/movie_dao.dart';
import 'edit_movie_fields.dart';
import 'edit_movie_image.dart';
import 'edit_movie_util.dart';
import 'package:yingcang/models/image_source_type.dart';

// 这类属性是「响应式状态」，通过 setState 修改后会触发 UI 刷新：
// _selectedImageType：
// 初始化：从 widget.movie.imageSourceType 获取原有类型；
// 修改场景：用户切换图片类型单选框时，通过 setState 更新；
// 作用：决定 updatePreviewImage 用哪种方式加载图片（网络 / 本地）。

// _previewImage：
// 初始化：设为 buildEmptyPosterFrame()（空占位框）；
// 更新场景：初始化加载图片、用户修改图片数据、清空图片、切换图片类型时；
// 作用：渲染到界面右侧，显示图片预览。

// _showImageData：
// 初始化：false（默认隐藏图片数据）；
// 修改场景：用户点击 “显示 / 隐藏” 按钮时，通过 setState 切换；
// 作用：联动 _imageDataController.isObscured，控制输入框显示形式。

class EditMovieDialog extends StatefulWidget {
  final Movie movie;
  final MovieDao movieDao;

  const EditMovieDialog({
    super.key,
    required this.movie,
    required this.movieDao,
  });

  @override
  State<EditMovieDialog> createState() => _EditMovieDialogState();
}

class _EditMovieDialogState extends State<EditMovieDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _ratingController;
  late final TextEditingController _reviewController;
  late final ObscuredTextController _imageDataController; // 自定义图片数据控制器（带隐藏功能）

  late ImageSourceType _selectedImageType;
  Widget? _previewImage;
  bool _showImageData = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.movie.title);
    _ratingController = TextEditingController(
      text: widget.movie.rating.toStringAsFixed(1),
    );
    _reviewController = TextEditingController(text: widget.movie.review);

    // 初始化自定义控制器：固定12个黑点
    _imageDataController = ObscuredTextController(
      text: widget.movie.imageData,
      obscureLength: 24,
      isObscured: true,
    );
    _selectedImageType = widget.movie.imageSourceType;

    _previewImage = buildEmptyPosterFrame(); // 1.先初始为空占位框
    updatePreviewImage(
      //2.再初始化加载旧的数据，确保打开编辑弹窗时就能看到当前的海报预览（如果有的话）
      _imageDataController.realText,
      _selectedImageType,
      (img) => setState(() => _previewImage = img),
    );

    _imageDataController.addListener(() {
      //只要控制器的文本内容发生变化（比如用户输入、代码修改 realText），这个监听函数就会立刻执行
      updatePreviewImage(
        _imageDataController.realText,
        _selectedImageType,
        (img) => setState(() => _previewImage = img),
      );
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

  // 清空图片输入内容
  void _clearImageInput() {
    setState(() {
      _imageDataController.realText = '';
      _previewImage = buildEmptyPosterFrame();
    });
  }

  void _submitEdit() async {
    if (_formKey.currentState!.validate()) {
      try {
        final updatedMovie = Movie(
          id: widget.movie.id,
          title: _titleController.text,
          rating: double.parse(_ratingController.text),
          review: _reviewController.text,
          imageSourceType: _selectedImageType,
          imageData: _imageDataController.realText,
          createdTime: widget.movie.createdTime,
        );
        await widget.movieDao.updateMovie(updatedMovie);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('修改失败：$e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Center(child: Text('编辑电影信息')),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: SingleChildScrollView(
          //SingleChildScrollView 处理溢出
          child: Form(
            key: _formKey,
            child: Column(
              //column分四个部分：分别是 图片类型单选框、图片输入行、标题和评分行、影评输入框
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                //1. 核心布局：海报 + 第一行（链接）+ 第二行（标题+评分） 并排
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        //纵向的链接+电影图片输入
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          buildImageTypeRadio(
                            selectedType: _selectedImageType,
                            onChanged: (type) {
                              setState(() {
                                _selectedImageType = type;
                                _imageDataController.realText = '';
                                _previewImage = buildEmptyPosterFrame();
                              });
                            },
                          ),
                          const SizedBox(height: 10),
                          buildImageInputRow(
                            controller: _imageDataController,
                            selectedType: _selectedImageType,
                            showImageData: _showImageData,
                            onToggleShow: () {
                              setState(() {
                                _showImageData = !_showImageData;
                                _imageDataController.isObscured =
                                    !_showImageData;
                                _imageDataController.notifyListeners();
                              });
                            },
                            onClear: _clearImageInput, // 传递清空回调
                          ),
                          const SizedBox(height: 12),
                          buildTitleAndRatingRow(
                            titleController: _titleController,
                            ratingController: _ratingController,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      margin: const EdgeInsets.only(right: 16),
                      child: _previewImage,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                buildReviewField(_reviewController),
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
        ElevatedButton(onPressed: _submitEdit, child: const Text('保存')),
      ],
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:file_selector/file_selector.dart';
// import 'package:yingcang/models/movie.dart';
// import 'package:yingcang/data/movie_dao.dart';
// import 'package:yingcang/models/image_source_type.dart';
// import 'dart:typed_data';
// import 'dart:convert';
// import 'dart:io';

// // 编辑电影弹窗（复用AddMovieDialog的UI布局）
// class EditMovieDialog extends StatefulWidget {
//   final Movie movie;
//   final MovieDao movieDao;

//   const EditMovieDialog({
//     super.key,
//     required this.movie,
//     required this.movieDao,
//   });

//   @override
//   State<EditMovieDialog> createState() => _EditMovieDialogState();
// }

// class _EditMovieDialogState extends State<EditMovieDialog> {
//   final _formKey = GlobalKey<FormState>();
//   late final TextEditingController _titleController;
//   late final TextEditingController _ratingController;
//   late final TextEditingController _reviewController;
//   late final TextEditingController _imageDataController;

//   late ImageSourceType _selectedImageType;
//   Widget? _previewImage; // 海报预览组件

//   // 从剪贴板粘贴内容
//   Future<void> _pasteFromClipboard() async {
//     final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
//     if (clipboardData != null &&
//         clipboardData.text != null &&
//         clipboardData.text!.isNotEmpty) {
//       setState(() {
//         _imageDataController.text = clipboardData.text!;
//       });
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text('剪贴板为空！')));
//       }
//     }
//   }

//   // 选择本地图片文件
//   Future<void> _pickFileFromExplorer() async {
//     try {
//       const XTypeGroup imageTypeGroup = XTypeGroup(
//         label: '图片文件',
//         extensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp'],
//       );

//       final XFile? file = await openFile(
//         acceptedTypeGroups: [imageTypeGroup],
//         initialDirectory: 'C:/Users',
//       );

//       if (file != null) {
//         setState(() {
//           _imageDataController.text = file.path;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('选择文件失败：$e')));
//       }
//     }
//   }

//   // 构建空海报占位框（未粘贴/选择图片时显示）
//   Widget _buildEmptyPosterFrame() {
//     return Container(
//       width: 120, // 海报宽度，留出输入区域空间
//       height: 160, // 海报高度，符合电影海报比例
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey, width: 2),
//         borderRadius: BorderRadius.circular(4),
//         color: Colors.grey[200],
//       ),
//       child: const Center(
//         child: Icon(Icons.image, size: 40, color: Colors.grey),
//       ),
//     );
//   }

//   // 更新海报预览图
//   Future<void> _updatePreviewImage(String imageData) async {
//     if (imageData.isEmpty) {
//       setState(() => _previewImage = _buildEmptyPosterFrame());
//       return;
//     }

//     Widget? previewWidget;
//     try {
//       if (_selectedImageType == ImageSourceType.file) {
//         // 本地文件预览
//         previewWidget = Image.file(
//           File(imageData),
//           fit: BoxFit.cover,
//           width: 120,
//           height: 160,
//           errorBuilder: (context, error, stackTrace) =>
//               _buildEmptyPosterFrame(),
//         );
//       } else {
//         // 网络链接/Base64预览
//         if (imageData.startsWith('http')) {
//           previewWidget = Image.network(
//             imageData,
//             fit: BoxFit.cover,
//             width: 120,
//             height: 160,
//             errorBuilder: (context, error, stackTrace) =>
//                 _buildEmptyPosterFrame(),
//           );
//         } else {
//           // 处理Base64字符串
//           String pureBase64 = imageData;
//           if (pureBase64.contains(';base64,')) {
//             pureBase64 = pureBase64.split(';base64,').last;
//           }
//           pureBase64 = pureBase64.replaceAll(RegExp(r'\s'), '');
//           int paddingLength = (4 - (pureBase64.length % 4)) % 4;
//           if (paddingLength > 0) {
//             pureBase64 += '=' * paddingLength;
//           }
//           Uint8List bytes = base64.decode(pureBase64);
//           previewWidget = Image.memory(
//             bytes,
//             fit: BoxFit.cover,
//             width: 120,
//             height: 160,
//           );
//         }
//       }
//     } catch (e) {
//       debugPrint('海报加载失败：$e');
//       previewWidget = _buildEmptyPosterFrame();
//     }

//     setState(() => _previewImage = previewWidget);
//   }

//   // 提交编辑
//   void _submitEdit() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         // 构建更新后的电影对象
//         final updatedMovie = Movie(
//           id: widget.movie.id,
//           title: _titleController.text,
//           rating: double.parse(_ratingController.text),
//           review: _reviewController.text,
//           imageSourceType: _selectedImageType,
//           imageData: _imageDataController.text,
//           createdTime: widget.movie.createdTime,
//         );
//         // 调用 DAO 更新
//         await widget.movieDao.updateMovie(updatedMovie);
//         if (mounted) Navigator.pop(context);
//       } catch (e) {
//         if (mounted) {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text('修改失败：$e')));
//         }
//       }
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     // 初始化电影原有数据
//     _titleController = TextEditingController(text: widget.movie.title);
//     _ratingController = TextEditingController(
//       text: widget.movie.rating.toStringAsFixed(1),
//     );
//     _reviewController = TextEditingController(text: widget.movie.review);
//     _imageDataController = TextEditingController(text: widget.movie.imageData);
//     _selectedImageType = widget.movie.imageSourceType;

//     // 初始化海报预览
//     _previewImage = _buildEmptyPosterFrame();
//     _updatePreviewImage(widget.movie.imageData);

//     // 监听图片输入框变化，实时更新预览
//     _imageDataController.addListener(() {
//       _updatePreviewImage(_imageDataController.text);
//     });
//   }

//   @override
//   void dispose() {
//     _titleController.dispose();
//     _ratingController.dispose();
//     _reviewController.dispose();
//     _imageDataController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: const Center(child: Text('编辑电影信息')),
//       // 适配窗口宽度，留出足够空间
//       content: SizedBox(
//         width: MediaQuery.of(context).size.width * 0.85,
//         // 整体可滚动，防止内容溢出
//         child: SingleChildScrollView(
//           child: Form(
//             key: _formKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const SizedBox(height: 10),

//                 // 核心布局：海报 + 第一行（链接）+ 第二行（标题+评分） 并排
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // 右侧：输入区域（占剩余宽度）
//                     Expanded(
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Row(
//                             children: [
//                               const Text(
//                                 '图片类型：',
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                               const SizedBox(width: 10),
//                               Radio<ImageSourceType>(
//                                 value: ImageSourceType.file,
//                                 groupValue: _selectedImageType,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _selectedImageType = value!;
//                                     _imageDataController.clear();
//                                   });
//                                 },
//                               ),
//                               const Text('本地图片文件'),
//                               const SizedBox(width: 20),
//                               Radio<ImageSourceType>(
//                                 value: ImageSourceType.base64,
//                                 groupValue: _selectedImageType,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _selectedImageType = value!;
//                                     _imageDataController.clear();
//                                   });
//                                 },
//                               ),
//                               const Text('Base64字符串/图片链接'),
//                             ],
//                           ),
//                           const SizedBox(height: 10),
//                           // 第一行：图片链接/路径输入（缩小宽度，适配海报）
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Expanded(
//                                 child: TextFormField(
//                                   controller: _imageDataController,
//                                   decoration: InputDecoration(
//                                     labelText:
//                                         _selectedImageType ==
//                                             ImageSourceType.file
//                                         ? '图片文件路径'
//                                         : 'Base64字符串/图片链接',
//                                     border: const OutlineInputBorder(),
//                                     isDense: true, // 缩小输入框高度
//                                     contentPadding: const EdgeInsets.symmetric(
//                                       horizontal: 12,
//                                       vertical: 8,
//                                     ),
//                                   ),
//                                   maxLines: 2,
//                                   validator: (v) =>
//                                       v?.isEmpty ?? true ? '请填写图片相关数据' : null,
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               ElevatedButton(
//                                 onPressed:
//                                     _selectedImageType == ImageSourceType.file
//                                     ? _pickFileFromExplorer
//                                     : _pasteFromClipboard,
//                                 style: ElevatedButton.styleFrom(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 12,
//                                     vertical: 24,
//                                   ),
//                                   shape: const RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.all(
//                                       Radius.circular(4),
//                                     ),
//                                   ),
//                                 ),
//                                 child: Text(
//                                   _selectedImageType == ImageSourceType.file
//                                       ? '选择文件'
//                                       : '粘贴',
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),

//                           // 第二行：电影标题 + 评分 并列（缩小宽度）
//                           Row(
//                             children: [
//                               // 电影标题（占比2/3）
//                               Expanded(
//                                 flex: 2,
//                                 child: TextFormField(
//                                   controller: _titleController,
//                                   decoration: const InputDecoration(
//                                     labelText: '电影标题',
//                                     border: OutlineInputBorder(),
//                                     isDense: true,
//                                     contentPadding: EdgeInsets.symmetric(
//                                       horizontal: 12,
//                                       vertical: 15,
//                                     ),
//                                   ),
//                                   validator: (v) =>
//                                       v?.isEmpty ?? true ? '请输入标题' : null,
//                                 ),
//                               ),
//                               const SizedBox(width: 15),
//                               // 评分（占比1/3）
//                               Expanded(
//                                 flex: 2,
//                                 child: TextFormField(
//                                   controller: _ratingController,
//                                   decoration: const InputDecoration(
//                                     labelText: '评分（0-10）',
//                                     border: OutlineInputBorder(),
//                                     isDense: true,
//                                     contentPadding: EdgeInsets.symmetric(
//                                       horizontal: 12,
//                                       vertical: 15,
//                                     ),
//                                   ),
//                                   keyboardType: TextInputType.number,
//                                   validator: (v) {
//                                     if (v?.isEmpty ?? true) return '请输入评分';
//                                     final rating = double.tryParse(v!);
//                                     if (rating == null ||
//                                         rating < 0 ||
//                                         rating > 10) {
//                                       return '请输入0-10的数字';
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     // 左侧：海报预览区（固定宽度，不挤压输入区域）
//                     const SizedBox(width: 16),
//                     Container(
//                       margin: const EdgeInsets.only(right: 16),
//                       child: _previewImage,
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),

//                 // 影评输入框（长文案，可上下滚动）
//                 TextFormField(
//                   controller: _reviewController,
//                   decoration: const InputDecoration(
//                     labelText: '电影影评',
//                     border: OutlineInputBorder(),
//                     alignLabelWithHint: true, // 标签对齐输入框顶部
//                   ),
//                   maxLines: null, // 取消最大行数限制，支持自动换行
//                   minLines: 6, // 初始显示6行，适配长文案
//                   maxLength: 2000, // 可选：限制最大输入长度
//                   keyboardType: TextInputType.multiline,
//                   textInputAction: TextInputAction.newline, // 支持换行
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text('取消'),
//         ),
//         ElevatedButton(onPressed: _submitEdit, child: const Text('保存')),
//       ],
//     );
//   }
// }
