import 'package:flutter/material.dart';
import 'package:yingcang/models/movie.dart';
import 'image_utils.dart';

/// 电影卡片图片组件
/// 使用 ImageUtils 统一处理多种图片来源
class ImageWidget extends StatefulWidget {
  final Movie movie;
  final BoxFit fit;
  final double? width;
  final double? height;

  const ImageWidget({
    super.key,
    required this.movie,
    required this.fit,
    this.width,
    this.height,
  });

  @override
  State<ImageWidget> createState() => _ImageWidgetState();
}

class _ImageWidgetState extends State<ImageWidget> {
  ImageProvider? _imageProvider;

  @override
  void initState() {
    super.initState();
    _initImage();
  }

  @override
  void didUpdateWidget(covariant ImageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.movie.imageData != widget.movie.imageData) {
      _initImage();
    }
  }

  void _initImage() {
    _imageProvider = ImageUtils.createImageProvider(
      type: widget.movie.imageSourceType,
      imageData: widget.movie.imageData,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_imageProvider == null) {
      return _buildErrorPlaceholder();
    }

    return Image(
      image: _imageProvider!,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.movie_creation_outlined,
              size: 40,
              color: Colors.grey[500],
            ),
            const SizedBox(height: 8),
            Text(
              '图片加载失败',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
