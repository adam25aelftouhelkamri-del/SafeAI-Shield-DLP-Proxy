import 'package:material_ui/material_ui.dart';

// TODO 1: import the 4 views, one line each:
import 'package:safeai_desktop/views/alerts_view.dart';
import 'package:safeai_desktop/views/users_view.dart';
import 'package:safeai_desktop/views/rules_view.dart';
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
  // TODO 2: an int selectedIndex, starting at 0 (0 = Alertas)
  int selectedIndex = 0;

  // TODO 3: a final List<Widget> views with the 4 views IN ORDER:
  //         AlertsView, RulesView, UsersView, AuditView  (each with const and ())
  final List<Widget> views = [
    const AlertsView(),
    const RulesView(),
    const UsersView(),
    const AuditView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // TODO 4: title → 'SafeAI Shield — Bienvenido, <username>'
        //         (remember: widget.username with ${ })
        title: Text('SafeAI Shield — Bienvenido, ${widget.username}'),
      ),
      // TODO 5: body → show the view at position selectedIndex in the list
      //         (replace the whole Center below with views[...])
      body: Row(
        children: [
          NavigationRail(
            // TODO 1: selectedIndex → your selectedIndex
            selectedIndex: selectedIndex,

            // TODO 2: onDestinationSelected → a function (int index) { ... }
            //         that does setState and puts index into selectedIndex
            onDestinationSelected: (int index) {
              setState(() {
                selectedIndex = index;
              });
            },

            // TODO 3: labelType → NavigationRailLabelType.all
            labelType: NavigationRailLabelType.all,

            // TODO 4: destinations → const [ ... ] with 4 NavigationRailDestination, SAME ORDER as views:
            //   Icons.notifications → 'Alertas'
            //   Icons.rule          → 'Reglas'
            //   Icons.people        → 'Usuarios'
            //   Icons.shield        → 'Auditoría'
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
          ),
          const VerticalDivider(width: 1),
          // TODO 5: Expanded with child: views[selectedIndex]
          Expanded(child: views[selectedIndex]),
        ],
      ),
    );
  }
}
