import 'dart:math';

import 'package:dio/dio.dart';

import '../models/todo.dart';

final _dio = Dio(BaseOptions(baseUrl: 'https://jsonplaceholder.typicode.com'));

Future<List<Todo>> fetchTodosWithLogs(Function(String) onLog) async {
  for (var i = 0; ; i++) {
    try {
      final res = await _dio.get('/nope');
      final raw = res.data as List<dynamic>;
      return raw.map((j) => Todo.fromJson(j as Map<String, dynamic>)).toList();
    } catch (e) {
      if (i == 4) {
        onLog('Attempt 5: failed, giving up');
        rethrow;
      }
      final b = 400 * (1 << i);
      final delay = b + Random().nextInt(b);
      onLog('Attempt ${i + 1}: failed, retrying in $delay ms');
      await Future.delayed(Duration(milliseconds: delay));
    }
  }
}
