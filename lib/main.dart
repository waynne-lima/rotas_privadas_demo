import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isLoggedIn = false;

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final privateRoutes = {'/home', '/perfil'};
    final isPrivate = privateRoutes.contains(settings.name);

    if (isPrivate && !isLoggedIn) {
      return MaterialPageRoute(
        builder: (_) => LoginPage(
          onLogin: () => setState(() => isLoggedIn = true),
          redirectTo: settings.name,
          redirectArgs: settings.arguments,
        ),
        settings: const RouteSettings(name: '/login'),
      );
    }

    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(
          builder: (_) => LoginPage(
            onLogin: () => setState(() => isLoggedIn = true),
            redirectTo: '/home',
          ),
          settings: settings,
        );
      case '/home':
        return MaterialPageRoute(
          builder: (_) => HomePage(
            onLogout: (ctx) {
              setState(() => isLoggedIn = false);
              Navigator.pushNamedAndRemoveUntil(ctx, '/login', (_) => false);
            },
          ),
          settings: settings,
        );
      case '/perfil':
        final data = (settings.arguments as Map<String, dynamic>?) ??
            {
              'nome': 'Maria Oliveira',
              'dataNascimento': '1999-10-20',
              'telefone': '(62) 91234-5678',
            };
        return MaterialPageRoute(
          builder: (_) => PerfilPage(data: data),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('404')),
            body: Center(child: Text('Rota não encontrada: ${settings.name}')),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rotas Privadas Demo',
      debugShowCheckedModeBanner: false,
      initialRoute: '/home',           // força testar o guard
      onGenerateRoute: _onGenerateRoute,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
    );
  }
}

class LoginPage extends StatelessWidget {
  final VoidCallback onLogin;
  final String? redirectTo;
  final Object? redirectArgs;

  const LoginPage({
    super.key,
    required this.onLogin,
    this.redirectTo,
    this.redirectArgs,
  });

  void _handleLogin(BuildContext context) {
    onLogin();
    Navigator.pushReplacementNamed(
      context,
      redirectTo ?? '/home',
      arguments: redirectArgs,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login (pública)')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_open, size: 64),
                  const SizedBox(height: 12),
                  const Text(
                    'Faça login para acessar as rotas privadas',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Email (qualquer)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Senha (qualquer)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Entrar'),
                      onPressed: () => _handleLogin(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final void Function(BuildContext) onLogout;
  const HomePage({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('/home (privada)'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: () => onLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('Você está numa rota privada.'),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.person),
              label: const Text('Abrir /perfil COM DADOS (Map)'),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/perfil',
                  arguments: {
                    'nome': 'João da Silva',
                    'dataNascimento': '2000-01-15',
                    'telefone': '(64) 99999-1111',
                  },
                );
              },
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.person_outline),
              label: const Text('Abrir /perfil SEM passar dados'),
              onPressed: () {
                Navigator.pushNamed(context, '/perfil');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class PerfilPage extends StatelessWidget {
  final Map<String, dynamic> data;
  const PerfilPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final nome = data['nome']?.toString() ?? '—';
    final dn = data['dataNascimento']?.toString() ?? '—';
    final tel = data['telefone']?.toString() ?? '—';

    return Scaffold(
      appBar: AppBar(title: const Text('/perfil (privada)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(nome),
            subtitle: Text('Nascimento: $dn\nTelefone: $tel'),
          ),
        ),
      ),
    );
  }
}
