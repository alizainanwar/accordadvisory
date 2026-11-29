import 'package:accordadvisory/controllers/site_controller.dart';
import 'package:accordadvisory/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('home screen shows the Accord Advisory hero',
      (tester) async {
    Get.put(SiteController());
    await tester.pumpWidget(const AccordApp());
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Clear advice for\ngrowing businesses.'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Send Message'), findsOneWidget);
  });
}
