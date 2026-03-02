import 'package:shared_preferences/shared_preferences.dart';

//把操作用户数据的方法都放到一个类里面 然后设置唯一实例 限制唯一使用通道
//---------------------------------------------------------------

/// 用户设置服务 - 使用 SharedPreferences 存储
class UserSettingsService {
  static const String _nicknameKey = 'user_nickname';
  static const String _avatarPathKey = 'user_avatar_path';
  static const String _daysSinceRegisterKey = 'user_days_since_register';
  static const String _glmApiKeyKey = 'user_glm_api_key';
  static const String _personalityTagsKey = 'user_personality_tags';
  static const String _personalityEvaluationKey = 'user_personality_evaluation';

  static final UserSettingsService _instance =
      UserSettingsService._internal(); //instance是唯一实例
  factory UserSettingsService() =>
      _instance; //factory 工厂构造函数：外部调用 UserSettingsService() 时，不会新建对象，而是返回已有的 _instance。
  UserSettingsService._internal(); //直接构造了唯一实例，并且构造函数是私有的，外部无法访问。
  SharedPreferences? _prefs;

  /// 初始化
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance(); // 获取 SharedPreferences 实例
  }

  /// 获取昵称
  /// Future：翻译过来是 “未来”，相当于 App 给你的一个 “承诺书”，意思是：“我现在没法给你结果，但我保证，等存数据的活干完了，一定给你一个 bool 值”；
  String getNickname({String defaultValue = '影藏用户'}) {
    return _prefs?.getString(_nicknameKey) ?? defaultValue;
  }
  //key 就是本地存储里的 “标签 / 名字” —— 给你要存的数据贴个唯一的标签，后续取数据时，通过这个标签就能找到对应的值。
  //??：左边的值如果是 null，就用右边的默认值。

  /// 设置昵称
  Future<bool> setNickname(String nickname) async {
    if (_prefs == null) await init();
    return await _prefs!.setString(_nicknameKey, nickname);
  }
  //?.：安全访问—— 变量空就返回 null，非空就执行方法（防崩溃）；
  // !：强制断言—— 你保证变量非空，让 Dart 跳过空检查（用错会崩溃）；

  /// 获取头像路径
  String? getAvatarPath() {
    return _prefs?.getString(_avatarPathKey);
  }

  /// 设置头像路径
  Future<bool> setAvatarPath(String? path) async {
    if (_prefs == null) await init();
    if (path == null) {
      return await _prefs!.remove(_avatarPathKey);
    }
    return await _prefs!.setString(_avatarPathKey, path);
  }

  /// 获取注册天数
  int getDaysSinceRegister({int defaultValue = 0}) {
    return _prefs?.getInt(_daysSinceRegisterKey) ?? defaultValue;
  }

  /// 设置注册天数
  Future<bool> setDaysSinceRegister(int days) async {
    if (_prefs == null) await init();
    return await _prefs!.setInt(_daysSinceRegisterKey, days);
  }

  /// 清除所有设置
  Future<bool> clear() async {
    if (_prefs == null) await init();
    return await _prefs!.clear();
  }

  /// 获取 GLM API Key
  String? getGLMApiKey() {
    return _prefs?.getString(_glmApiKeyKey);
  }

  /// 设置 GLM API Key
  Future<bool> setGLMApiKey(String apiKey) async {
    if (_prefs == null) await init();
    return await _prefs!.setString(_glmApiKeyKey, apiKey);
  }

  /// 获取观影人格标签（逗号分隔的字符串）
  String? getPersonalityTags() {
    return _prefs?.getString(_personalityTagsKey);
  }

  /// 设置观影人格标签
  Future<bool> setPersonalityTags(String tags) async {
    if (_prefs == null) await init();
    return await _prefs!.setString(_personalityTagsKey, tags);
  }

  /// 获取观影人格评价
  String? getPersonalityEvaluation() {
    return _prefs?.getString(_personalityEvaluationKey);
  }

  /// 设置观影人格评价
  Future<bool> setPersonalityEvaluation(String evaluation) async {
    if (_prefs == null) await init();
    return await _prefs!.setString(_personalityEvaluationKey, evaluation);
  }
}
