// drift 框架：Flutter 生态中主流的本地数据库操作库，基于 SQLite 封装，
// 用 Dart 语法替代原生 SQL，支持便捷的增删改查，这里的Table、IntColumn、TextColumn等都是 drift 提供的列类型类，
// 用于定义数据库表的字段。
import 'package:drift/drift.dart';

// 列类型Column get 字段名 => 列类型().约束方法()();

/// 电影表 - 存储用户的电影记录
class Movies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  //无额外约束，允许为空
  RealColumn get rating => real()();
  // RealColumn：浮点型列，对应 SQLite 的REAL类型；
  TextColumn get review => text()();
  IntColumn get createdTime => integer()();
  TextColumn get imageSourceType => text()();
  TextColumn get imageData => text()();
}
