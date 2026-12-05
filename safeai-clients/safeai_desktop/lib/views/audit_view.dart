import 'package:material_ui/material_ui.dart';

// Vista provisional de "Auditoría NIST": se completará con el módulo de auditoría (EP-07)
class AuditView extends StatelessWidget {
  const AuditView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Auditoría NIST', style: TextStyle(fontSize: 24)),
    );
  }
}