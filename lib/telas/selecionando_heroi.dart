import 'dart:async';

import 'package:flutter/material.dart';

import '../estado_jogo.dart';
import '../widgets/brasas_caindo.dart';
import '../widgets/transicoes.dart';
import '../widgets/comuns.dart';
import 'principal.dart';

/// Tela de feedback entre escolher o herói e abrir o jogo (~2,5 s).
/// O herói só é reservado quando a espera termina.
class TelaSelecionandoHeroi extends StatefulWidget {
  const TelaSelecionandoHeroi({super.key, required this.heroi});

  final Heroi heroi;

  @override
  State<TelaSelecionandoHeroi> createState() => _TelaSelecionandoHeroiState();
}

class _TelaSelecionandoHeroiState extends State<TelaSelecionandoHeroi>
    with TickerProviderStateMixin {
  // A logo "se completa" da esquerda para a direita em 3 s, com pausas em
  // 50% e 75% (pesos em milissegundos: 1000+300+600+300+800 = 3000).
  late final AnimationController _controle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..addStatusListener((s) {
      if (s == AnimationStatus.completed) _sair();
    });

  // Saída: 1ª metade a logo e o texto somem; 2ª metade as brasas somem.
  late final AnimationController _saida = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final Animation<double> _somaConteudo = ReverseAnimation(CurvedAnimation(
      parent: _saida, curve: const Interval(0, 0.5, curve: Curves.easeInOut)));
  late final Animation<double> _somaBrasas = ReverseAnimation(CurvedAnimation(
      parent: _saida, curve: const Interval(0.5, 1, curve: Curves.easeInOut)));

  late final Animation<double> _progresso = TweenSequence<double>([
    _trecho(0, 0.5, 1000),
    _pausa(0.5, 300),
    _trecho(0.5, 0.75, 600),
    _pausa(0.75, 300),
    _trecho(0.75, 1, 800),
  ]).animate(_controle);

  static TweenSequenceItem<double> _trecho(double de, double ate, double ms) =>
      TweenSequenceItem(
        tween: Tween(begin: de, end: ate).chain(CurveTween(curve: Curves.easeInOut)),
        weight: ms,
      );

  static TweenSequenceItem<double> _pausa(double valor, double ms) =>
      TweenSequenceItem(tween: ConstantTween(valor), weight: ms);

  Timer? _espera;

  // Só começa a "carregar" quando a transição de entrada (fade para o preto)
  // termina. Não dá para usar ModalRoute.animation: enquanto a rota está
  // "offstage" ele vale "sempre completo" e o carregamento começaria cedo.
  @override
  void initState() {
    super.initState();
    _espera = Timer(duracaoFadeEscuro, () => _controle.forward());
  }

  /// Fim do carregamento: some a logo, depois as brasas, e abre o jogo.
  Future<void> _sair() async {
    await _saida.forward();
    _abrirJogo();
  }

  void _abrirJogo() {
    if (!mounted) return;
    EstadoJogo.i.escolherHeroi(widget.heroi);
    Navigator.of(context).pushAndRemoveUntil(
      rotaFadeIn((_) => const TelaPrincipal()),
      (rota) => rota.isFirst,
    );
  }

  @override
  void dispose() {
    _espera?.cancel();
    _controle.dispose();
    _saida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // sem voltar durante a espera
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Mesmas brasas da tela inicial (relógio global, sem "pulo").
            FadeTransition(
              opacity: _somaBrasas,
              child: const BrasasCaindo(),
            ),
            FadeTransition(
              opacity: _somaConteudo,
              child: SafeArea(
              child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.7,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: AnimatedBuilder(
                        animation: _progresso,
                        builder: (context, _) => _LogoCarregando(
                          progresso: _progresso.value,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Selecionando seu herói',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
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

/// Logo escura ao fundo; a versão colorida aparece da esquerda para a direita.
/// Usa recorte (ClipRect) em vez de máscara com shader, que não funciona em
/// todos os navegadores/GPUs.
class _LogoCarregando extends StatelessWidget {
  const _LogoCarregando({required this.progresso});

  final double progresso;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => Stack(
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.mode(Cores.superficie, BlendMode.srcIn),
            child: Image.asset('assets/images/logo.png'),
          ),
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: progresso.clamp(0.0, 1.0).toDouble(),
              child: SizedBox(
                width: c.maxWidth,
                child: Image.asset('assets/images/logo.png'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
