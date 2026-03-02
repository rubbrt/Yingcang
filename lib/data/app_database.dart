import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_tables.dart';

// 必须有 part，build_runner 会生成 _$AppDatabase、
// flutter pub run build_runner build 生成对应的代码文件
part 'app_database.g.dart';

@DriftDatabase(tables: [Movies])
// Drift 的核心注解，唯一作用就是指定当前数据库要管理的数据表：
class AppDatabase extends _$AppDatabase {
  // 全局单例（和你以前的 DatabaseHelper 类似）
  // static 表示：这个东西属于“类本身”，不是属于某一个对象。final 表示：这个变量一旦被赋值，就不能再改了,执行初始化列表
  static final AppDatabase instance = AppDatabase._internal();

  //定义了构造函数
  AppDatabase._internal() : super(_openConnection());

  // 数据库版本号
  @override
  int get schemaVersion => 1;

  // 数据库创建 / 升级策略 第一次安装打开（数据库文件还不存在时）触发的回调
  @override
  MigrationStrategy get migrationStrategy => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
  );
} //get是一个只读属性 取名为migrationStrategy 箭头后面是要实现的功能:创建数据库时调用migrator的createAll方法

// 打开数据库连接（Windows / 桌面平台适配）
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'movies_drift.db'));

    return NativeDatabase(
      file,
      logStatements: true, // 调试阶段建议开启
    );
  });
}
