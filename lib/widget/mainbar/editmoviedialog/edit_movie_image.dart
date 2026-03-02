import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yingcang/models/image_source_type.dart';
import 'edit_movie_util.dart';

//两个图片类型按钮
Widget buildImageTypeRadio({
  required ImageSourceType selectedType,
  required Function(ImageSourceType) onChanged,
}) {
  return Row(
    children: [
      const Text('图片类型：', style: TextStyle(fontSize: 16)),
      const SizedBox(width: 10),
      Radio<ImageSourceType>(
        value: ImageSourceType.file,
        groupValue: selectedType,
        onChanged: (v) => onChanged(v!),
      ),
      const Text('本地图片文件'),
      const SizedBox(width: 20),
      Radio<ImageSourceType>(
        value: ImageSourceType.base64,
        groupValue: selectedType,
        onChanged: (v) => onChanged(v!),
      ),
      const Text('Base64/链接'),
    ],
  );
}

//带清空按钮的图片输入行
Widget buildImageInputRow({
  required ObscuredTextController controller,
  required ImageSourceType selectedType,
  required bool showImageData,
  required VoidCallback onToggleShow,
  required VoidCallback onClear, // 新增清空回调参数
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: TextFormField(
          controller: controller, //来读取数据，处理放在外面
          decoration: InputDecoration(
            labelText: selectedType == ImageSourceType.file
                ? '图片文件路径'
                : 'Base64/图片链接',
            border: const OutlineInputBorder(),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            //可见性切换按钮
            suffixIcon: IconButton(
              icon: Icon(
                showImageData ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey,
              ),
              onPressed: onToggleShow,
            ),
          ),
          obscureText: false,
          maxLines: 1,
          validator: (v) => controller.realText.isEmpty ? '请填写图片相关数据' : null,
        ),
      ),
      const SizedBox(width: 8),
      // 选择/粘贴按钮
      ElevatedButton(
        onPressed: () {
          if (selectedType == ImageSourceType.file) {
            pickImageFile(controller);
          } else {
            pasteFromClipboard(controller);
          }
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
        child: Text(selectedType == ImageSourceType.file ? '选择文件' : '粘贴'),
      ),
      const SizedBox(width: 8),
      // 新增清空按钮
      ElevatedButton(
        onPressed: onClear,
        style: ElevatedButton.styleFrom(
          // backgroundColor: Colors.grey[200],
          // foregroundColor: Colors.grey[800],
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
        child: const Text('清空'),
      ),
    ],
  );
}
// import 'package:flutter/material.dart';
// import 'package:yingcang/models/image_source_type.dart';
// import 'edit_movie_util.dart';

// Widget buildImageTypeRadio({
//   required ImageSourceType selectedType,
//   required Function(ImageSourceType) onChanged,
// }) {
//   return Row(
//     children: [
//       const Text('图片类型：', style: TextStyle(fontSize: 16)),
//       const SizedBox(width: 10),
//       Radio<ImageSourceType>(
//         value: ImageSourceType.file,
//         groupValue: selectedType,
//         onChanged: (v) => onChanged(v!),
//       ),
//       const Text('本地图片文件'),
//       const SizedBox(width: 20),
//       Radio<ImageSourceType>(
//         value: ImageSourceType.base64,
//         groupValue: selectedType,
//         onChanged: (v) => onChanged(v!),
//       ),
//       const Text('Base64/链接'),
//     ],
//   );
// }

// Widget buildImageInputRow({
//   required TextEditingController controller,
//   required ImageSourceType selectedType,
//   required bool showImageData,
//   required VoidCallback onToggleShow,
// }) {
//   return Row(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       Expanded(
//         child: TextFormField(
//           controller: controller,
//           decoration: InputDecoration(
//             labelText: selectedType == ImageSourceType.file
//                 ? '图片文件路径'
//                 : 'Base64/图片链接',
//             border: const OutlineInputBorder(),
//             isDense: true,
//             contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 showImageData ? Icons.visibility : Icons.visibility_off,
//                 color: Colors.grey,
//               ),
//               onPressed: onToggleShow,
//             ),
//           ),
//           obscureText: !showImageData,
//           obscuringCharacter: '●',
//           maxLines: 1,
//           validator: (v) => v?.isEmpty ?? true ? '请填写图片相关数据' : null,
//         ),
//       ),
//       const SizedBox(width: 8),
//       ElevatedButton(
//         onPressed: () {
//           if (selectedType == ImageSourceType.file) {
//             pickImageFile(controller);
//           } else {
//             pasteFromClipboard(controller);
//           }
//         },
//         style: ElevatedButton.styleFrom(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
//           shape: const RoundedRectangleBorder(
//             borderRadius: BorderRadius.all(Radius.circular(4)),
//           ),
//         ),
//         child: Text(selectedType == ImageSourceType.file ? '选择文件' : '粘贴'),
//       ),
//     ],
//   );
// }
