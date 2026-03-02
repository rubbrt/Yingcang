import 'package:flutter/material.dart';
import "../../models/movie.dart";
import 'imagewidget.dart';
import '../../data/movie_dao.dart';
import 'editmoviedialog/editmoviedialog.dart';

class MovieCard extends StatefulWidget {
  final Movie movie;
  final MovieDao movieDao;

  const MovieCard({super.key, required this.movie, required this.movieDao});

  @override
  State<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<MovieCard> {
  bool _isHovering = false;

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('是否删除${widget.movie.title}？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () async {
              if (widget.movie.id != null) {
                await widget.movieDao.deleteMovie(widget.movie.id!);
                Navigator.pop(ctx);
              }
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _openEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) =>
          EditMovieDialog(movie: widget.movie, movieDao: widget.movieDao),
    );
  }

  Widget _buildPoster() {
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: ImageWidget(movie: widget.movie, fit: BoxFit.cover),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.star, size: 16, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                widget.movie.rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.movie.review,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                onPressed: () => _confirmDelete(context),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedScale(
        scale: _isHovering ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: Card(
            elevation: _isHovering ? 8 : 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openEditDialog(context),
              hoverColor: Colors.transparent,
              child: SizedBox(
                height: 160,
                child: Row(
                  children: [
                    Expanded(flex: 4, child: _buildPoster()),
                    Expanded(flex: 6, child: _buildInfo(context)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import "../../models/movie.dart";
// import 'imagewidget.dart';
// import '../../data/movie_dao.dart';
// import 'editmoviedialog/editmoviedialog.dart';

// // 电影卡片（新增操作按钮）
// class MovieCard extends StatelessWidget {
//   final Movie movie;
//   final MovieDao movieDao;

//   const MovieCard({super.key, required this.movie, required this.movieDao});

//   // 删除电影确认
//   void _confirmDelete(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('确认删除'),
//         content: Text('是否删除${movie.title}？'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('取消'),
//           ),

//           TextButton(
//             style: TextButton.styleFrom(foregroundColor: Colors.red),
//             onPressed: () async {
//               if (movie.id != null) {
//                 await movieDao.deleteMovie(movie.id!);
//                 Navigator.pop(ctx);
//               }
//             },
//             child: const Text('删除'),
//           ),
//         ],
//       ),
//     );
//   }

//   // 打开编辑弹窗
//   void _openEditDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (ctx) => EditMovieDialog(movie: movie, movieDao: movieDao),
//     );
//   }

//   //
//   // 左侧图片（自适应）
//   Widget _buildPoster() {
//     return AspectRatio(
//       // 图片宽高比固定，高度自适应父容器
//       aspectRatio: 2 / 3, // 电影海报常用比例
//       child: ImageWidget(movie: movie, fit: BoxFit.cover),
//     );
//   }

//   // 右侧信息（自适应）
//   Widget _buildInfo(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildTitle(),
//           const SizedBox(height: 6),
//           _buildRating(),
//           const SizedBox(height: 8),
//           _buildReview(),
//           const Spacer(),
//           // 操作按钮
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               IconButton(
//                 icon: const Icon(
//                   Icons.mode_edit_outlined,
//                   size: 16,
//                   color: Colors.blue,
//                 ),
//                 onPressed: () => _openEditDialog(context),
//                 padding: EdgeInsets.zero,
//               ),
//               IconButton(
//                 icon: const Icon(Icons.close, size: 16, color: Colors.grey),
//                 onPressed: () => _confirmDelete(context),
//                 padding: EdgeInsets.zero,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTitle() {
//     return Text(
//       movie.title,
//       maxLines: 1,
//       overflow: TextOverflow.ellipsis,
//       style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//     );
//   }

//   Widget _buildRating() {
//     return Row(
//       children: [
//         const Icon(Icons.star, size: 16, color: Colors.amber),
//         const SizedBox(width: 4),
//         Text(
//           movie.rating.toStringAsFixed(1),
//           style: const TextStyle(fontSize: 14),
//         ),
//       ],
//     );
//   }

//   Widget _buildReview() {
//     return Text(
//       movie.review,
//       maxLines: 2,
//       overflow: TextOverflow.ellipsis,
//       style: const TextStyle(fontSize: 13, color: Colors.grey),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       clipBehavior: Clip.antiAlias,
//       child: SizedBox(
//         height: 160,
//         child: Row(
//           children: [
//             Expanded(flex: 4, child: _buildPoster()),
//             Expanded(flex: 6, child: _buildInfo(context)),
//           ],
//         ),
//       ),
//     );
//   }
// }
