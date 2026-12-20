import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_app_factory/services/failure_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(<String, Object>{});
  group('FailureAnalyzer: أخطاء بيئة الكمبيوتر لا تُنسب لحساب GitHub', () {
    test('وضع المطور', () {
      final r = FailureAnalyzer.analyze('⛔[Windows] ويندوز يطلب تفعيل «وضع المطور» (Developer Mode) على الكمبيوتر');
      expect(r.infra, isTrue);
      expect(r.title.contains('GitHub'), isFalse);
    });

    test('قفل ملفات فلاتر بواسطة برنامج آخر', () {
      final r = FailureAnalyzer.analyze('PathAccessException: Cannot delete file, errno = 32');
      expect(r.infra, isTrue);
      expect(r.title.contains('GitHub'), isFalse);
    });

    test('مشكلة حساب GitHub الحقيقية تبقى كما هي', () {
      final r = FailureAnalyzer.analyze('HTTP 403 Bad credentials');
      expect(r.infra, isTrue);
      expect(r.title.contains('GitHub'), isTrue);
    });

    test('خطأ كود عادي ليس infra', () {
      final r = FailureAnalyzer.analyze("lib/main.dart:10: Error: The method 'foo' isn't defined for the class 'Bar'.");
      expect(r.infra, isFalse);
      expect(r.category, 'dart');
    });
  });
}
