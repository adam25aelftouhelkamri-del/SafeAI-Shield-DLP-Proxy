import 'package:material_ui/material_ui.dart';
import 'package:safeai_core/safeai_core.dart';
import 'package:safeai_desktop/screens/login_screen.dart';
import 'package:safeai_desktop/views/alerts_view.dart';
import 'package:safeai_desktop/views/rules_view.dart';
import 'package:safeai_desktop/views/users_view.dart';
import 'package:safeai_desktop/views/audit_view.dart';

// Pantalla principal del administrador: menú lateral + vista central
class DashboardScreen extends StatefulWidget {
  final String username;

  const DashboardScreen({super.key, required this.username});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // 0 = Alertas, 1 = Reglas, 2 = Usuarios, 3 = Auditoría
  int selectedIndex = 0;

  // mismo orden que los botones del menú
  final List<Widget> views = [
    const AlertsView(),
    const RulesView(),
    const UsersView(),
    const AuditView(),
  ];

  final AuthService authService = AuthService();

  // borra los tokens y vuelve al login (sin poder volver atrás)
  void _onLogoutPressed() async {
    await authService.logout();

    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SafeAI Shield — Bienvenido, ${widget.username}'),
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.notifications),
                label: Text('Alertas'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.rule),
                label: Text('Reglas'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.people),
                label: Text('Usuarios'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.shield),
                label: Text('Auditoría'),
              ),
            ],
            trailing: IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Cerrar sesión',
              onPressed: _onLogoutPressed,
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: views[selectedIndex]),
        ],
      ),
    );
  }
}