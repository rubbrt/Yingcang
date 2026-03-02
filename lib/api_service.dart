import 'dart:convert';
import 'package:dio/dio.dart';
import 'movie_export_for_ai.dart'; // 导入之前的导出工具
import 'package:yingcang/data/app_database.dart';

/// GLM-4.7-Flash API服务类
class GLMApiService {
  // 智谱AI API基础配置
  static const String _baseUrl =
      "https://open.bigmodel.cn/api/paas/v4/chat/completions";
  final String _apiKey;
  final Dio _dio;

  // 构造函数
  GLMApiService({required String apiKey}) : _apiKey = apiKey, _dio = Dio() {
    // 配置Dio
    _dio.options.headers = {
      "Authorization": "Bearer $_apiKey",
      "Content-Type": "application/json",
      "Accept": "application/json", //请求头，告诉服务器希望接收JSON格式的响应
    };
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
  }

  /// 核心方法：发送电影数据给GLM，获取观影人格分析
  Future<GLMResponse> getMoviePersonalityAnalysis() async {
    try {
      // 1. 导出电影数据
      final db = AppDatabase.instance;
      final exporter = MovieExporterForGLM(db);
      final movieData = await exporter.exportForGLM();
      // 注意：不要关闭 db，因为 AppDatabase.instance 是全局单例
      // 关闭后无法重新打开，应用退出时会自动关闭

      // 2. 构建GLM请求消息
      final messages = [
        // 系统提示词：定义模型的角色和输出格式
        {
          "role": "system",
          "content": """
你是一位专业的观影偏好分析师，需要基于用户收藏的高分电影数据，生成两类内容：
1. 观影人格标签：5-8个精准、简洁的标签（如「经典剧情片爱好者」「高评分偏执型」等），用中文逗号分隔；
2. 观影者印象评价文段：150-200字的流畅文段，从电影类型、评分偏好、影评特征等维度，面向用户直接使用第二人称"你"来描述其观影品味、性格倾向、审美偏好。
输出格式要求：
{
  "人格标签": "标签1,标签2,标签3,...",
  "印象评价": "完整的评价文段"
}
只返回JSON格式，不要额外解释或说明。
""",
        },
        // 用户消息：发送电影数据
        {
          "role": "user",
          "content": "请分析以下我的收藏的高分电影数据，生成观影人格标签和印象评价：\n$movieData",
        },
      ];

      // 3. 构建请求体
      final requestData = {
        "model": "glm-4-flash", // GLM-4.7-Flash的模型名称
        "messages": messages,
        "temperature": 0.7, // 创意度，0-1之间，越低越精准
        "max_tokens": 1000, // 最大生成字符数
        "top_p": 0.8,
        "stream": false, // 非流式输出
        "stop": null,
      };

      // 4. 发送请求
      final response = await _dio.post(
        _baseUrl,
        data: json.encode(requestData),
      );

      // 5. 解析响应
      if (response.statusCode == 200) {
        final responseData = response.data;
        final content = responseData['choices'][0]['message']['content'];

        // 解析模型返回的JSON
        final jsonContent = json.decode(content);
        return GLMResponse(
          personalityTags: jsonContent['人格标签'],
          impressionEvaluation: jsonContent['印象评价'],
          isSuccess: true,
        );
      } else {
        return GLMResponse(
          personalityTags: "",
          impressionEvaluation: "",
          isSuccess: false,
          errorMessage: "请求失败：${response.statusCode}",
        );
      }
    } catch (e) {
      return GLMResponse(
        personalityTags: "",
        impressionEvaluation: "",
        isSuccess: false,
        errorMessage: "请求异常：$e",
      );
    }
  }
}

/// GLM响应数据模型
class GLMResponse {
  final String personalityTags; // 观影人格标签
  final String impressionEvaluation; // 印象评价文段
  final bool isSuccess; // 请求是否成功
  final String? errorMessage; // 错误信息

  GLMResponse({
    required this.personalityTags,
    required this.impressionEvaluation,
    required this.isSuccess,
    this.errorMessage,
  });
}

// ========== 使用示例 ==========
Future<void> exampleGLMApiCall() async {
  // 替换为你的真实API Key
  const apiKey = "你的智谱AI API Key";

  // 初始化API服务
  final glmService = GLMApiService(apiKey: apiKey);

  // 调用API获取分析结果
  final result = await glmService.getMoviePersonalityAnalysis();

  if (result.isSuccess) {
    print("===== 观影人格标签 =====");
    print(result.personalityTags);
    print("\n===== 观影者印象评价 =====");
    print(result.impressionEvaluation);
  } else {
    print("请求失败：${result.errorMessage}");
  }
}
