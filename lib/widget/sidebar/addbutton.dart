import 'package:flutter/material.dart';

class AddButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap; // 改为无参回调

  const AddButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(200.0, 60.0), // 调整高度更合理
        backgroundColor: Colors.green[50],
        foregroundColor: Colors.green[800],
        side: BorderSide(color: Colors.green[300]!, width: 1.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      ),
      onPressed: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18.0),
          const SizedBox(width: 8.0),
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
          ),
        ],
      ),
    );
  }
}
// class AddButton extends StatelessWidget {
//   final IconData icon;
//   final String text;
//   final bool selected;
//   final SortType sortType;
//   final ValueChanged<SortType> onTap;

//   const AddButton({
//     super.key,
//     required this.icon,
//     required this.text,
//     required this.selected,
//     required this.sortType,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     void _handleTap() {
//       //add
//     }

//     return ElevatedButton(
//       //elevatedbutton 被点击触发ontap
//       style: ElevatedButton.styleFrom(
//         minimumSize: const Size(200.0, 200.0), // width:200, height:60，可按需调整
//         backgroundColor: selected ? Colors.blueAccent : Colors.grey[200],
//         foregroundColor: selected ? Colors.white : Colors.black87,
//         side: BorderSide(
//           color: selected ? Colors.blueAccent : Colors.grey[300]!,
//           width: 1.0,
//         ),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//       ),
//       onPressed: _handleTap,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             icon,
//             size: 18.0,
//             color: selected ? Colors.white : Colors.black87,
//           ),
//           const SizedBox(width: 8.0),
//           Text(
//             text,
//             style: TextStyle(
//               fontWeight: selected ? FontWeight.bold : FontWeight.normal,
//               fontSize: 14.0,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
