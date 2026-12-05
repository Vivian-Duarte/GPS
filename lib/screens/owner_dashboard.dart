import 'package:material_ui/material_ui.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({
    required this.token,
    required this.onLogout,
    super.key,
  });

  final String token;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F0E6),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF153F35),
        foregroundColor: Colors.white,
        title: const Text('Painel do proprietário'),
        actions: [
          TextButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout, color: Colors.white),
            label: const Text('Sair', style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              color: Color(0xFF153F35),
              size: 64,
            ),
            SizedBox(height: 20),
            Text(
              'Bem-vindo ao painel administrativo!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text('Autenticação realizada com sucesso.'),
          ],
        ),
      ),
    );
  }
}
