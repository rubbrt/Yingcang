// Data Access Object（数据访问对象）
import 'package:drift/drift.dart';
import 'package:yingcang/models/image_source_type.dart';
import 'app_database.dart';
import 'database_tables.dart';
import 'package:yingcang/models/movie.dart';
part 'movie_dao.g.dart';

@DriftAccessor(tables: [Movies])
class MovieDao extends DatabaseAccessor<AppDatabase> with _$MovieDaoMixin {
  MovieDao(AppDatabase db) : super(db);

  // ========== Movies 相关操作 ==========

  /// 查询：获取所有电影，按创建时间倒序（最新在前）
  Stream<List<Movie>> watchAllByCreatedTime() {
    // 创建查询构建器并配置排序；
    // 调用 watch() 生成 Stream 对象，经过 map 转换后返回；
    //select是drift自动生成的查询构建器
    final query = select(movies)
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdTime, mode: OrderingMode.desc),
      ]);
    //..是级联操作 对上一行的主体query进行操作，添加排序条件
    // map 转换为 Movie 模型列表，返回 Stream
    return query.watch().map(
      (rows) => rows.map((row) => Movie.fromData(row)).toList(),
    );
  }
  //stream加streamBuilder配合使用 更新ui

  /// 查询：获取所有电影，按评分倒序（高分在前）
  Stream<List<Movie>> watchAllByRating() {
    final query = select(movies)
      ..orderBy([
        (t) => OrderingTerm(expression: t.rating, mode: OrderingMode.desc),
      ]);
    return query.watch().map(
      (rows) => rows.map((row) => Movie.fromData(row)).toList(),
    );
  }

  /// 查询：获取所有电影，按标题字母顺序排序（升序）
  Stream<List<Movie>> watchAllByTitle() {
    final query = select(movies)
      ..orderBy([
        (t) => OrderingTerm(expression: t.title, mode: OrderingMode.asc),
      ]);
    return query.watch().map(
      (rows) => rows.map((row) => Movie.fromData(row)).toList(),
    );
  }

  /// 新增电影记录
  Future<int> insertMovie({
    required String title,
    required double rating,
    required ImageSourceType imageSourceType,
    required String imageData,
    String review = '', // 默认为空字符串
  }) {
    return into(movies).insert(
      MoviesCompanion.insert(
        title: title,
        rating: rating,
        review: review,
        imageSourceType: imageSourceType.name, // 枚举转字符串
        imageData: imageData,
        // 如果你的 Table 定义 createdTime 是 IntColumn:
        createdTime: DateTime.now().millisecondsSinceEpoch,
        // 如果你改成了 DateTimeColumn，则直接传: DateTime.now()
      ),
    );
  }

  /// 更新电影信息（可选添加）
  Future<bool> updateMovie(Movie movie) {
    return update(movies).replace(movie.toCompanion());
  }

  /// 删除电影
  Future<int> deleteMovie(int id) {
    return (delete(movies)..where((t) => t.id.equals(id))).go();
  }

  Future<List<Movie>> getTop50ByRating() async {
    final query = select(movies)
      ..orderBy([
        (t) => OrderingTerm(expression: t.rating, mode: OrderingMode.desc),
      ])
      ..limit(50);
    final rows = await query.get();
    return rows.map((row) => Movie.fromData(row)).toList();
  }
}
