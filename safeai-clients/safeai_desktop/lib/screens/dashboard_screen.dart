import 'package:material_ui/material_ui.dart';
import 'package:safeai_core/safeai_core.dart';
import 'package:safeai_desktop/screens/login_screen.dart';
import 'package:safeai_desktop/views/alerts_view.dart';
import 'package:safeai_desktop/views/rules_view.dart';
import 'package:safeai_desktop/views/users_view.dart';
import 'package:safeai_desktop/views/audit_view.dart';

// The class with the data (username). It does not change.
class DashboardScreen extends StatefulWidget {
  final String username;

  const DashboardScreen({super.key, required this.username});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

// The State: what CAN change (which view is selected)
class _DashboardScreenState extends State<DashboardScreen> {
  // 0 = Alertas, 1 = Reglas, 2 = Usuarios, 3 = Auditoría
  int selectedIndex = 0;

  // same order as the menu buttons
  final List<Widget> views = [
    const AlertsView(),
    const RulesView(),
    const UsersView(),
    const AuditView(),
  ];

  // TODO 3: an AuthService field (same as in LoginScreen)
  final AuthService authService = AuthService();

  // logout: delete the tokens, then go back to the login screen
  void _onLogoutPressed() async {
    // TODO 4: await the logout() of authService
    await authService.logout();

    // TODO 5: if the screen is no longer mounted → return
    if (mounted != true) {
      return;
    }

    // TODO 6: Navigator.pushReplacement → MaterialPageRoute →
    //  builder returns const LoginScreen()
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
            // TODO 7: trailing → an IconButton with:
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
