import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/core/services/session_service.dart';

@RoutePage()
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});
  static const routePath = 'menu';

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _session = getIt<SessionService>();
  late final _authorized = _session.isAuthorized();
  bool _busy = false;

  Future<void> _openLogin(bool authorized) async {
    setState(() => _busy = true);
    try {
      if (authorized) await _session.signOut();
      if (mounted) context.router.root.replaceAll([const LoginRoute()]);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось выйти. Попробуйте ещё раз.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(30, 60, 30, 116),
      children: [
        const Text(
          'Меню',
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        FutureBuilder<bool>(
          future: _authorized,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Не удалось проверить сеанс');
            }
            if (!snapshot.hasData) return const LinearProgressIndicator();
            final authorized = snapshot.requireData;
            return ListTile(
              leading: Icon(authorized ? Icons.logout : Icons.login),
              title: Text(authorized ? 'Выйти' : 'Войти'),
              onTap: _busy ? null : () => _openLogin(authorized),
            );
          },
        ),
      ],
    ),
  );
}
