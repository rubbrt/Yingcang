import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_selector/file_selector.dart';
import 'package:yingcang/models/image_source_type.dart';
import '../image_utils.dart';

/// 自定义控制器：隐藏模式下只显示固定数量的黑点
class ObscuredTextController extends TextEditingController {
  // 固定显示的黑点数量
  final int obscureLength;
  // 隐藏字符
  final String obscuringCharacter;
  // 是否隐藏内容
  bool isObscured;

  ObscuredTextController({
    String? text,
    this.obscureLength = 12,
    this.obscuringCharacter = '●',
    this.isObscured = true,
  }) : super(text: text);

  /// 获取真实的文本内容（不受隐藏影响）
  String get realText => super.text;

  /// 设置真实的文本内容
  set realText(String value) {
    super.text = value;
  }

  /// 重写文本获取逻辑：隐藏时返回固定黑点，显示时返回真实内容
  @override
  String get text {
    if (isObscured) {
      return obscuringCharacter * obscureLength;
    }
    return super.text;
  }

  /// 重写比较逻辑：基于真实文本比较
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ObscuredTextController) return false;
    return other.realText == realText &&
        other.isObscured == isObscured &&
        other.obscureLength == obscureLength;
  }

  @override
  int get hashCode => Object.hash(realText, isObscured, obscureLength);
}

Widget buildEmptyPosterFrame() {
  return Container(
    width: 120,
    height: 160,
    decoration: BoxDecoration(
      border: Border.all(color: Colors.grey, width: 2),
      borderRadius: BorderRadius.circular(4),
      color: Colors.grey[200],
    ),
    child: const Center(child: Icon(Icons.image, size: 40, color: Colors.grey)),
  );
}

/// 更新海报预览图
Future<void> updatePreviewImage(
  String imageData,
  ImageSourceType type,
  Function(Widget) onUpdated,
) async {
  if (imageData.isEmpty) {
    onUpdated(buildEmptyPosterFrame());
    return;
  }

  final preview = ImageUtils.createImageWidget(
    type: type,
    imageData: imageData,
    fit: BoxFit.cover,
    width: 120,
    height: 160,
    onError: buildEmptyPosterFrame,
  );

  onUpdated(preview);
}

Future<void> pasteFromClipboard(ObscuredTextController controller) async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  if (data?.text?.isNotEmpty ?? false) {
    controller.realText = data!.text!;
    controller.notifyListeners();
  }
}

Future<void> pickImageFile(ObscuredTextController controller) async {
  const group = XTypeGroup(
    label: '图片',
    extensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp'],
  );
  final file = await openFile(acceptedTypeGroups: [group]);
  if (file != null) {
    controller.realText = file.path;
    controller.notifyListeners();
  }
}
