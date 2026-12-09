import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:permissos_moviles/main.dart';

class FakePermissionService implements PermissionService {
  @override
  Future<bool> openSettings() async => true;

  @override
  Future<PermissionStatus> request(Permission permission) async =>
      PermissionStatus.granted;

  @override
  Future<PermissionStatus> status(Permission permission) async =>
      PermissionStatus.denied;
}

void main() {
  testWidgets('muestra permisos y estados sin solicitar al inicio', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(permissionService: FakePermissionService()));
    await tester.pumpAndSettle();

    expect(find.text('Gestion de permisos'), findsOneWidget);
    expect(find.text('Camara'), findsOneWidget);
    expect(find.text('Ubicacion'), findsOneWidget);
    expect(find.text('Fotos'), findsOneWidget);
    expect(find.text('Microfono'), findsOneWidget);
    expect(find.textContaining('Estado:'), findsNWidgets(4));
  });

  testWidgets('muestra dialogo educativo antes de solicitar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(permissionService: FakePermissionService()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Solicitar').first);
    await tester.pumpAndSettle();

    expect(find.text('Permitir camara'), findsOneWidget);
    expect(find.text('Ahora no'), findsOneWidget);
    expect(find.text('Permitir'), findsOneWidget);
  });
}
