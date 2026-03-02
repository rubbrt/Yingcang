import 'dart:convert';
import 'package:yingcang/data/app_database.dart';
import 'package:yingcang/data/movie_dao.dart';

/// 优化版：仅导出模型需要的核心观影数据
class MovieExporterForGLM {
  final MovieDao _movieDao;

  MovieExporterForGLM(AppDatabase db) : _movieDao = MovieDao(db); //构造函数加初始化列表

  Future<String> exportForGLM() async {
    //  1. 查询评分最高的50部电影
    final movies = await _movieDao.getTop50ByRating();
    try {
      // 仅保留核心字段（剔除图片、评分等级等冗余数据），map类型是字典
      final List<Map<String, dynamic>> coreMovieData = movies.map((movie) {
        return {
          "电影名称": movie.title,
          "评分": movie.rating,
          "影评": movie.review.isNotEmpty ? movie.review : "无影评",
          "添加时间": movie.createdTime.toString().split(" ")[0], // 简化为日期
          // 已移除："评分等级": _getRatingLevel(movie.rating)
        };
      }).toList();

      // 封装成模型易理解的格式，最终要输出的结果 未完成json转换版本
      final glmData = {
        "数据说明": "该用户收藏的评分最高的50部电影（按评分降序）",
        "电影总数": coreMovieData.length,
        "电影列表": coreMovieData,
      };

      // 方案一：原生工具实现格式化JSON（带缩进+保留中文）
      final encoder = JsonEncoder.withIndent("  "); // 2个空格缩进
      return encoder.convert(glmData);
    } catch (e) {
      // 异常处理也用格式化JSON
      final errorEncoder = JsonEncoder.withIndent("  ");
      return errorEncoder.convert({"错误": "数据导出失败：$e"});
    }
  }
}

// 使用示例
Future<void> exportDataForGLM() async {
  final db = AppDatabase.instance;
  final exporter = MovieExporterForGLM(db);
  final glmData = await exporter.exportForGLM();

  // 打印/复制该字符串，粘贴到GLM-4.7-Flash对话框
  print("===== 供GLM使用的电影数据 =====");
  print(glmData);

  await db.close();
}
