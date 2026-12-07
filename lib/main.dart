import 'package:flutter/material.dart';

import 'audio.dart';
import 'estado_jogo.dart';
import 'telas/game_over.dart';
import 'telas/inicio.dart';
import 'telas/principal.dart';
import 'widgets/comuns.dart';
import 'widgets/transicoes.dart';

final _navegador = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EstadoJogo.i.carregar();
  EstadoJogo.i.aoMorrer = () => _navegador.currentState?.push(
      rotaFadeIn((_) => const TelaGameOver(), duracao: const Duration(milliseconds: 2500)));
  runApp(const BrasasApp());
  Som.i.preparar(); // pré-carrega os sons, sem bloquear a abertura
}

class BrasasApp extends StatelessWidget {
  const BrasasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navegador,
      title: 'Brasas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: Cores.laranja,
          primary: Cores.laranja,
          secondary: Cores.verde,
          error: Cores.vinho,
          surface: Cores.escuro,
          onSurface: Cores.claro,
        ),
        scaffoldBackgroundColor: Cores.escuro,
        dialogTheme: const DialogThemeData(backgroundColor: Cores.superficie),
        appBarTheme: const AppBarTheme(
          backgroundColor: Cores.escuro,
          surfaceTintColor: Colors.transparent,
          foregroundColor: Cores.claro,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Cores.escuro,
          surfaceTintColor: Colors.transparent,
          indicatorColor: Cores.laranja.withValues(alpha: 0.25),
        ),
      ),
      // No navegador, limita a largura para parecer um celular.
      builder: (context, child) => ColoredBox(
        color: Colors.black,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: child,
          ),
        ),
      ),
      // `home` não pode coexistir com onGenerateInitialRoutes (assert do
      // Flutter), mas sem home/routes/onGenerateRoute o Navigator não é criado
      // e a tela fica vazia. Por isso o onGenerateRoute.
      onGenerateRoute: (_) =>
          MaterialPageRoute(builder: (_) => const TelaInicio()),
      // Com partida salva, abre direto no jogo; a tela inicial fica por baixo.
      onGenerateInitialRoutes: (_) => [
        MaterialPageRoute(builder: (_) => const TelaInicio()),
        if (EstadoJogo.i.heroi != null)
          MaterialPageRoute(builder: (_) => const TelaPrincipal()),
      ],
    );
  }
}
