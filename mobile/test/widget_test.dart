import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestion_activos_mobile/main.dart';

void main() {
  testWidgets('builds the asset management app', (WidgetTester tester) async {
    await tester.pumpWidget(const AssetManagementMobileApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Gestion de Activos');
  });
}
