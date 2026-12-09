import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.permissionService});

  final PermissionService? permissionService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion de permisos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        useMaterial3: true,
      ),
      home: PermissionsPage(
        permissionService:
            permissionService ?? const PermissionHandlerService(),
      ),
    );
  }
}

abstract class PermissionService {
  Future<PermissionStatus> status(Permission permission);
  Future<PermissionStatus> request(Permission permission);
  Future<bool> openSettings();
}

class PermissionHandlerService implements PermissionService {
  const PermissionHandlerService();

  @override
  Future<PermissionStatus> status(Permission permission) => permission.status;

  @override
  Future<PermissionStatus> request(Permission permission) =>
      permission.request();

  @override
  Future<bool> openSettings() => openAppSettings();
}

class PermissionItem {
  const PermissionItem({
    required this.permission,
    required this.title,
    required this.description,
    required this.alternative,
    required this.icon,
  });

  final Permission permission;
  final String title;
  final String description;
  final String alternative;
  final IconData icon;
}

const _permissionItems = [
  PermissionItem(
    permission: Permission.camera,
    title: 'Camara',
    description: 'Capturar imagenes o escanear codigos.',
    alternative: 'Puedes ingresar el dato manualmente.',
    icon: Icons.photo_camera_outlined,
  ),
  PermissionItem(
    permission: Permission.location,
    title: 'Ubicacion',
    description: 'Obtener coordenadas precisas.',
    alternative: 'Puedes escribir la direccion o ciudad.',
    icon: Icons.location_on_outlined,
  ),
  PermissionItem(
    permission: Permission.photos,
    title: 'Fotos',
    description: 'Seleccionar imagenes existentes.',
    alternative: 'Puedes continuar sin adjuntar una foto.',
    icon: Icons.photo_library_outlined,
  ),
  PermissionItem(
    permission: Permission.microphone,
    title: 'Microfono',
    description: 'Grabar observaciones por voz.',
    alternative: 'Puedes escribir una nota de texto.',
    icon: Icons.mic_outlined,
  ),
];

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key, required this.permissionService});

  final PermissionService permissionService;

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage>
    with WidgetsBindingObserver {
  final Map<Permission, PermissionStatus> _statuses = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatuses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshStatuses();
    }
  }

  Future<void> _refreshStatuses() async {
    if (!mounted) return;

    final nextStatuses = <Permission, PermissionStatus>{
      for (final item in _permissionItems)
        item.permission: PermissionStatus.denied,
    };
    setState(() {
      _statuses
        ..clear()
        ..addAll(nextStatuses);
      _loading = false;
    });

    for (final item in _permissionItems) {
      try {
        final status = await widget.permissionService
            .status(item.permission)
            .timeout(const Duration(seconds: 2));
        if (!mounted) return;
        setState(() => _statuses[item.permission] = status);
      } catch (_) {
        if (!mounted) return;
        setState(() => _statuses[item.permission] = PermissionStatus.denied);
      }
    }
  }

  Future<void> _requestPermission(PermissionItem item) async {
    final current = _statuses[item.permission] ?? PermissionStatus.denied;
    if (current.isPermanentlyDenied || current.isRestricted) {
      await _showSettingsDialog(item);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(item.icon),
        title: Text('Permitir ${item.title.toLowerCase()}'),
        content: Text(
          '${item.description} Se solicita solo para esta funcionalidad.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ahora no'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Permitir'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await widget.permissionService.request(item.permission);
    if (!mounted) return;
    setState(() => _statuses[item.permission] = result);

    if (result.isPermanentlyDenied) {
      await _showSettingsDialog(item);
    } else if (!result.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Permiso no concedido. ${item.alternative}')),
      );
    }
  }

  Future<void> _showSettingsDialog(PermissionItem item) async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.settings_outlined),
        title: const Text('Permiso bloqueado'),
        content: Text(
          'Debes habilitar ${item.title.toLowerCase()} en Ajustes '
          'o puedes continuar con esta alternativa: ${item.alternative}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continuar sin permiso'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Abrir Ajustes'),
          ),
        ],
      ),
    );
    if (open == true) {
      await widget.permissionService.openSettings();
    }
  }

  String _statusText(PermissionStatus status) {
    if (status.isGranted) return 'Concedido';
    if (status.isRestricted) return 'Restringido';
    if (status.isPermanentlyDenied) return 'Denegado permanentemente';
    if (status.isLimited) return 'Acceso limitado';
    if (status.isDenied) return 'Denegado';
    return 'Pendiente';
  }

  Color _statusColor(PermissionStatus status) {
    if (status.isGranted) return const Color(0xFF2E7D32);
    if (status.isPermanentlyDenied || status.isRestricted) {
      return const Color(0xFFC62828);
    }
    return const Color(0xFF616161);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion de permisos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar estados',
            onPressed: _refreshStatuses,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Permisos moviles',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Cada permiso se solicita solo al usar su funcion.',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final item in _permissionItems)
                    _PermissionTile(
                      item: item,
                      status:
                          _statuses[item.permission] ?? PermissionStatus.denied,
                      statusText: _statusText,
                      statusColor: _statusColor,
                      onPressed: () => _requestPermission(item),
                    ),
                ],
              ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.item,
    required this.status,
    required this.statusText,
    required this.statusColor,
    required this.onPressed,
  });

  final PermissionItem item;
  final PermissionStatus status;
  final String Function(PermissionStatus) statusText;
  final Color Function(PermissionStatus) statusColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isGranted = status.isGranted;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: statusColor(status).withValues(alpha: 0.12),
          foregroundColor: statusColor(status),
          child: Icon(item.icon),
        ),
        title: Text(item.title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.description),
              const SizedBox(height: 4),
              Text(
                'Estado: ${statusText(status)}',
                style: TextStyle(
                  color: statusColor(status),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        trailing: FilledButton(
          onPressed: onPressed,
          child: Text(isGranted ? 'Verificado' : 'Solicitar'),
        ),
      ),
    );
  }
}
