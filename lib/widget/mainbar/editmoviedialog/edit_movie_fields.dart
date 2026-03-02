import 'package:flutter/material.dart';

Widget buildTitleAndRatingRow({
  required TextEditingController titleController,
  required TextEditingController ratingController,
}) {
  return Row(
    children: [
      Expanded(
        flex: 2,
        child: TextFormField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: '电影标题',
            border: OutlineInputBorder(),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          ),
          validator: (v) => v?.isEmpty ?? true ? '请输入标题' : null,
        ),
      ),
      const SizedBox(width: 15),
      Expanded(
        flex: 2,
        child: TextFormField(
          controller: ratingController,
          decoration: const InputDecoration(
            labelText: '评分（0-10）',
            border: OutlineInputBorder(),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          ),
          keyboardType: TextInputType.number,
          validator: (v) {
            if (v?.isEmpty ?? true) return '请输入评分';
            final rating = double.tryParse(v!);
            if (rating == null || rating < 0 || rating > 10) {
              return '请输入0-10的数字';
            }
            return null;
          },
        ),
      ),
    ],
  );
}

Widget buildReviewField(TextEditingController controller) {
  return TextFormField(
    controller: controller,
    decoration: const InputDecoration(
      labelText: '电影影评',
      border: OutlineInputBorder(),
      alignLabelWithHint: true,
    ),
    maxLines: null,
    minLines: 6,
    maxLength: 2000,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
  );
}
// import 'package:flutter/material.dart';

// Widget buildTitleAndRatingRow({
//   required TextEditingController titleController,
//   required TextEditingController ratingController,
// }) {
//   return Row(
//     children: [
//       Expanded(
//         flex: 2,
//         child: TextFormField(
//           controller: titleController,
//           decoration: const InputDecoration(
//             labelText: '电影标题',
//             border: OutlineInputBorder(),
//             isDense: true,
//             contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
//           ),
//           validator: (v) => v?.isEmpty ?? true ? '请输入标题' : null,
//         ),
//       ),
//       const SizedBox(width: 15),
//       Expanded(
//         flex: 2,
//         child: TextFormField(
//           controller: ratingController,
//           decoration: const InputDecoration(
//             labelText: '评分（0-10）',
//             border: OutlineInputBorder(),
//             isDense: true,
//             contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
//           ),
//           keyboardType: TextInputType.number,
//           validator: (v) {
//             if (v?.isEmpty ?? true) return '请输入评分';
//             final rating = double.tryParse(v!);
//             if (rating == null || rating < 0 || rating > 10) {
//               return '请输入0-10的数字';
//             }
//             return null;
//           },
//         ),
//       ),
//     ],
//   );
// }

// Widget buildReviewField(TextEditingController controller) {
//   return TextFormField(
//     controller: controller,
//     decoration: const InputDecoration(
//       labelText: '电影影评',
//       border: OutlineInputBorder(),
//       alignLabelWithHint: true,
//     ),
//     maxLines: null,
//     minLines: 6,
//     maxLength: 2000,
//     keyboardType: TextInputType.multiline,
//     textInputAction: TextInputAction.newline,
//   );
// }
