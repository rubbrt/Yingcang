//负责把数据库里的数据“翻译”成 App 界面能看懂的对象。

import 'image_source_type.dart';
import 'package:yingcang/data/app_database.dart' as db;
import 'package:drift/drift.dart' as drift;

class Movie {
  final ImageSourceType imageSourceType;
  final String imageData;
  final String title;
  final double rating;
  final String review;
  final DateTime createdTime;
  // 新增：数据库自增id（和drift数据表主键对应，可选，用于后续修改/删除单条数据）
  final int? id;

  Movie({
    this.id, // 新增：数据库主键，非必填（新增数据时由数据库自增）
    required this.title,
    required this.rating,
    required this.review,
    required this.createdTime,
    required this.imageSourceType,
    required this.imageData,
  });

  /// 从数据库行数据创建 Movie 对象
  /// 当你从数据库查询出一条数据时，Drift 会给你一个 db.Movy 对象。这个方法把 db.Movy 转换成我们自定义的 Movie 对象。
  factory Movie.fromData(db.Movy row) {
    return Movie(
      id: row.id,
      title: row.title,
      rating: row.rating,
      review: row.review,
      imageSourceType: ImageSourceType.values.byName(row.imageSourceType),
      imageData: row.imageData,
      createdTime: DateTime.fromMillisecondsSinceEpoch(row.createdTime),
    );
  }
  //当你准备把一个 Movie 对象存入数据库或更新时，Drift 要求使用 Companion 对象。
  db.MoviesCompanion toCompanion() {
    return db.MoviesCompanion(
      id: id != null ? drift.Value(id!) : const drift.Value.absent(),
      title: drift.Value(title),
      rating: drift.Value(rating),
      review: drift.Value(review),
      createdTime: drift.Value(createdTime.millisecondsSinceEpoch),
      imageSourceType: drift.Value(imageSourceType.name),
      imageData: drift.Value(imageData),
    );
  }

  // 用于：写入本地数据库（适配drift，和原逻辑一致）
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'rating': rating,
      'review': review,
      'createdTime': createdTime.millisecondsSinceEpoch,
      'imageSourceType': imageSourceType.name,
      'imageData': imageData,
    };
  }

  // 用于：从本地数据库恢复 Movie 实例（适配drift，修复空安全兼容）
  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as int?,
      title: map['title'] as String,
      rating: (map['rating'] as num).toDouble(),
      review: map['review'] as String,
      createdTime: DateTime.fromMillisecondsSinceEpoch(
        map['createdTime'] as int,
      ),
      imageSourceType: ImageSourceType.values.firstWhere(
        (e) => e.name == map['imageSourceType'],
        orElse: () => ImageSourceType.values.first,
      ),

      imageData: map['imageData'] as String,
    );
  }

  // 排序辅助（保留你原有的所有排序方法）
  static int compareByCreatedTime(Movie a, Movie b) {
    return b.createdTime.compareTo(a.createdTime); // 新的在前
  }

  static int compareByRating(Movie a, Movie b) {
    return b.rating.compareTo(a.rating); // 高分在前
  }

  static int compareByTitle(Movie a, Movie b) {
    return a.title.compareTo(b.title); // A-Z
  }

  // 新增：方便调试（可选）
  @override
  String toString() {
    return 'Movie(id: $id, title: $title, rating: $rating)';
  }
}
