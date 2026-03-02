# Yingcang - 电影收藏管理应用

一个基于 Flutter 开发的 Windows 桌面应用，用于管理个人电影收藏。

## 功能特点

- 添加、编辑、删除电影记录
- 连续打卡日历
- 观影人格报告
- 多类型方法电影排序 
- 数据本地存储（SQLite）
- 

## 环境要求

- Flutter SDK: ^3.12.0
- Dart SDK: ^3.12.0
- Windows 10/11

## 运行项目

1. 克隆仓库
```bash
git clone <仓库地址>
cd yingcang
```

2. 获取依赖
```bash
flutter pub get
```

3. 运行应用
```bash
flutter run -d windows
```

## 构建 Windows 可执行文件

```bash
flutter build windows --release
```

构建完成后，可执行文件位于：`build/windows/x64/runner/Release/yingcang.exe`

## 数据存储说明

- **用户数据**：所有电影数据存储在系统目录中
  - Windows: `%APPDATA%/com.example/yingcang/movies_drift.db`
  - 该目录在应用首次运行时自动创建

- **项目代码**：不包含任何用户数据或电影信息

## 项目结构

```
yingcang/
├── lib/
│   ├── data/              # 数据库相关
│   │   ├── app_database.dart      # 数据库配置
│   │   ├── app_database.g.dart    # 生成的代码
│   │   ├── database_tables.dart   # 数据表定义
│   │   └── movie_dao.dart         # 数据访问对象
│   ├── models/            # 数据模型
│   ├── widget/            # UI 组件
│   └── main.dart          # 应用入口
├── assets/                # 静态资源
├── windows/               # Windows 平台配置
└── pubspec.yaml          # 项目配置
```

## 依赖说明

主要依赖：
- `drift`: SQLite 数据库 ORM
- `file_picker`: 文件选择
- `shared_preferences`: 本地配置存储
- `dio`: 网络请求

## 许可证

MIT License
