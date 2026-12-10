import 'dart:math';

import 'package:flutter/material.dart';

import '../widgets/comuns.dart';
import 'caca_palavras.dart';
import 'jogo_memoria.dart';

class PaginaMasmorra extends StatefulWidget {
  const PaginaMasmorra({super.key});

  @override
  State<PaginaMasmorra> createState() => _PaginaMasmorraState();
}

class _PaginaMasmorraState extends State<PaginaMasmorra>
    with SingleTickerProviderStateMixin {
  late final AnimationController _giro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));
  final _aleatorio = Random();
  double _anguloInicial = 0, _anguloFinal = 0;
  bool? _caiuNaDireita; // direita = "Encontre a saída", esquerda = "Desvendar as escrituras"
  bool _voltouDaProvacao = false; // saiu do minijogo pelo "voltar" sem terminar

  double get _angulo =>
      _anguloInicial +
      (_anguloFinal - _anguloInicial) * Curves.easeOutCubic.transform(_giro.value);

  @override
  void dispose() {
    _giro.dispose();
    super.dispose();
  }

  Future<void> _abrirProvacao() => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) =>
            _caiuNaDireita! ? const TelaJogoMemoria() : const TelaCacaPalavras(),
      ));

  Future<void> _girar() async {
    // A roleta só pode ser girada uma vez por rodada.
    if (_giro.isAnimating || _caiuNaDireita != null) return;
    final atual = _angulo % (2 * pi);
    // Evita parar exatamente sobre a divisória.
    final destino = 0.15 + _aleatorio.nextDouble() * (2 * pi - 0.3);
    final ajuste = (destino - atual) % (2 * pi);
    setState(() {
      _caiuNaDireita = null;
      _anguloInicial = atual;
      _anguloFinal = atual + 4 * 2 * pi + ajuste;
    });
    await _giro.forward(from: 0);
    final final_ = _anguloFinal % (2 * pi);
    setState(() => _caiuNaDireita = final_ > 0 && final_ < pi);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await _abrirProvacao();
    if (mounted) setState(() => _voltouDaProvacao = true);
  }

  Widget _opcao(IconData icone, String texto, bool destaque) => AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: _caiuNaDireita == null || destaque ? 1 : 0.25,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 46),
            const SizedBox(height: 6),
            Text(texto,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
      child: Column(
        children: [
          const Text(
            'Gire a roleta para sortear a próxima provação.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Cores.claro),
          ),
          const SizedBox(height: 18),
          AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(builder: (context, c) {
              final d = c.maxWidth;
              return Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _RoletaPainter())),
                  Positioned(
                    left: d * 0.06,
                    width: d * 0.38,
                    top: d * 0.34,
                    child: _opcao(Icons.auto_stories, 'Desvendar as escrituras',
                        _caiuNaDireita == false),
                  ),
                  Positioned(
                    right: d * 0.06,
                    width: d * 0.38,
                    top: d * 0.34,
                    child: _opcao(Icons.door_front_door_outlined, 'Encontre a saída',
                        _caiuNaDireita == true),
                  ),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _giro,
                      builder: (_, _) => Transform.rotate(
                        angle: _angulo,
                        child: CustomPaint(painter: _PonteiroPainter()),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 22),
          if (_voltouDaProvacao)
            BotaoCinza(texto: 'Voltar à provação', onPressed: _abrirProvacao)
          else
            BotaoCinza(
              texto: _giro.isAnimating
                  ? 'Girando…'
                  : _caiuNaDireita != null
                      ? 'Desafio selecionado'
                      : 'Girar roleta',
              // Indisponível durante e depois do giro.
              onPressed: _giro.isAnimating || _caiuNaDireita != null ? null : _girar,
            ),
        ],
      ),
    );
  }
}

class _RoletaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 2;
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = Cores.claro;
    canvas.drawCircle(c, r, Paint()..color = Cores.superficie);
    canvas.drawCircle(c, r, traco);
    canvas.drawLine(c.translate(0, -r), c.translate(0, r), traco);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PonteiroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ponta = Path()
      ..moveTo(c.dx, c.dy - r * 0.86)
      ..lineTo(c.dx + r * 0.07, c.dy)
      ..lineTo(c.dx, c.dy + r * 0.25)
      ..lineTo(c.dx - r * 0.07, c.dy)
      ..close();
    canvas.drawPath(ponta, Paint()..color = Cores.vermelho);
    canvas.drawPath(
        ponta,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Cores.claro);
    canvas.drawCircle(c, r * 0.1, Paint()..color = Cores.claro);
    canvas.drawCircle(
        c,
        r * 0.1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Cores.claro);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
