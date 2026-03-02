import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:yingcang/models/image_source_type.dart';

/// 图片加载工具类 - 统一处理多种图片来源
/// 支持：本地文件、网络链接、Base64 Data URL、纯 Base64 字符串
class ImageUtils {
  /// 根据图片类型和数据，返回对应的 ImageProvider
  /// 用于 ImageWidget 等组件
  static ImageProvider? createImageProvider({
    required ImageSourceType type,
    required String imageData,
  }) {
    try {
      switch (type) {
        case ImageSourceType.file:
          final file = File(imageData);
          if (!file.existsSync()) {
            return null;
          }
          return FileImage(file);

        case ImageSourceType.base64:
          // 网络链接
          if (imageData.startsWith('http://') || imageData.startsWith('https://')) {
            return NetworkImage(imageData);
          }
          // Base64 Data URL (如: data:image/jpeg;base64,xxx)
          else if (imageData.contains(',')) {
            final parts = imageData.split(',');
            if (parts.length >= 2) {
              final bytes = base64Decode(parts.last);
              return MemoryImage(bytes);
            }
            return null;
          }
          // 纯 Base64 字符串
          else {
            final bytes = base64Decode(imageData);
            return MemoryImage(bytes);
          }
      }
    } catch (e) {
      debugPrint('图片加载失败: $e, type: $type, data: ${imageData.substring(0, 100)}');
      return null;
    }
  }

  /// 根据图片类型和数据，返回对应的 Widget
  /// 用于预览组件（如编辑对话框中的海报预览）
  static Widget createImageWidget({
    required ImageSourceType type,
    required String imageData,
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    Widget Function()? onLoading,
    Widget Function()? onError,
  }) {
    final imageProvider = createImageProvider(type: type, imageData: imageData);

    if (imageProvider == null) {
      return onError?.call() ?? _buildEmptyPlaceholder(width: width, height: height);
    }

    return Image(
      image: imageProvider,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => onError?.call() ?? _buildEmptyPlaceholder(width: width, height: height),
    );
  }

  /// 构建空的图片占位符
  static Widget _buildEmptyPlaceholder({double? width, double? height}) {
    return Container(
      width: width ?? 120,
      height: height ?? 160,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 2),
        borderRadius: BorderRadius.circular(4),
        color: Colors.grey[200],
      ),
      child: const Center(child: Icon(Icons.image, size: 40, color: Colors.grey)),
    );
  }
}
