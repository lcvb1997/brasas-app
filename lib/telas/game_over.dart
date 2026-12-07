import 'package:flutter/material.dart';

import '../estado_jogo.dart';
import '../widgets/brasas_caindo.dart';
import '../widgets/comuns.dart';

/// Fim de jogo: tela preta com as cinzas passando e "VOCÊ MORREU" em vermelho.
/// Voltar libera o herói e leva ao início.
class TelaGameOver extends StatefulWidget {
  const TelaGameOver({super.key});

  @override
  State<TelaGameOver> createState() => _TelaGameOverState();
}

class _TelaGameOverState extends State<TelaGameOver>
    with SingleTickerProviderStateMixin {
  // O texto surge devagar; o botão só aparece depois de 3 s (3000/3800).
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  )..forward();
  late final Animation<double> _texto = CurvedAnimation(
      parent: _entrada, curve: const Interval(0, 0.5, curve: Curves.easeIn));
  late final Animation<double> _botao = CurvedAnimation(
      parent: _entrada, curve: const Interval(3000 / 3800, 1, curve: Curves.easeIn));

  @override
  void dispose() {
    _entrada.dispose();
    super.dispose();
  }

  void _voltar() {
    EstadoJogo.i.trocarHeroi(); // fim da partida: herói livre, progresso zerado
    Navigator.of(context).popUntil((rota) => rota.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const BrasasCaindo(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: _texto,
                        child: const Text(
                          'VOCÊ MORREU',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                            color: Color(0xFFC4162F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 48),
                      // Invisível e sem toque até aparecer.
                      AnimatedBuilder(
                        animation: _botao,
                        builder: (context, filho) =>
                            IgnorePointer(ignoring: _botao.value == 0, child: filho),
                        child: FadeTransition(
                        opacity: _botao,
                        child: SizedBox(
                          width: 220,
                          child: BotaoCinza(texto: 'Voltar', onPressed: _voltar),
                        ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
