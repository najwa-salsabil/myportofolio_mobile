import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  Future<void> _handleTap(BuildContext context) async {
    // Ambil objek yang butuh context sebelum ada await.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final authState = context.read<AuthState>();

    if (item.name != "Logout") {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text("Kamu telah menekan tombol ${item.name}!")),
        );
    }

    switch (item.name) {
      case "Lihat Proyek":
        navigator.push(
          MaterialPageRoute(builder: (context) => const ProjectListScreen()),
        );
      case "Tambah Proyek":
        final loggedIn = await ensureLoggedIn(context);
        if (!loggedIn) return;
        navigator.push(
          MaterialPageRoute(builder: (context) => const ProjectFormPage()),
        );
      case "Lihat Edukasi":
        navigator.push(
          MaterialPageRoute(builder: (context) => const EducationListScreen()),
        );
      case "Tambah Edukasi":
        final loggedIn = await ensureLoggedIn(context);
        if (!loggedIn) return;
        navigator.push(
          MaterialPageRoute(builder: (context) => const EducationFormPage()),
        );
      case "Logout":
        if (authState.isLoggedIn) {
          await authState.logout();
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Berhasil logout!')));
        } else {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Kamu belum login.')));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => _handleTap(context),
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30.0),
                const Padding(padding: EdgeInsets.all(3)),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
