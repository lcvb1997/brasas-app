import 'dart:math';

import 'package:flutter/material.dart';

import 'comuns.dart';

/// Brasas em pixel levadas pelo vento: caem na diagonal, da esquerda para a
/// direita, sem passar das bordas da tela, e piscam.
/// Ocupa o espaço do pai (use dentro de um Stack) e ignora toques.
class BrasasCaindo extends StatefulWidget {
  const BrasasCaindo({super.key, this.quantidade = 60, this.pixel = 3});

  final int quantidade;

  /// Lado de cada "pixel" em pixels lógicos.
  final double pixel;

  @override
  State<BrasasCaindo> createState() => _BrasasCaindoState();
}

/// Relógio global: todas as instâncias de [BrasasCaindo] mostram as brasas
/// nas mesmas posições, então dá para trocar de tela sem as brasas "pularem".
final Stopwatch _relogio = Stopwatch()..start();

class _BrasasCaindoState extends State<BrasasCaindo>
    with SingleTickerProviderStateMixin {
  // O ciclo é de 60 s e todos os movimentos têm um número inteiro de voltas
  // nele, então o laço não "pula".
  late final AnimationController _controle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..repeat();

  late final List<_Brasa> _brasas = () {
    final r = Random(7);
    return List.generate(widget.quantidade, (_) => _Brasa.sortear(r));
  }();

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _BrasasPainter(_controle, _brasas, widget.pixel),
        ),
      ),
    );
  }
}

class _Brasa {
  _Brasa(this.x, this.deriva, this.fase, this.voltas, this.balanco, this.ondas, this.tamanho,
      this.cor, this.piscadas);

  final double x; // 0..1: ponto de partida na faixa livre da largura
  final double deriva; // quanto o vento leva para a direita (fração da largura)
  final double fase; // 0..1 da altura
  final int voltas; // quedas completas por ciclo
  final double balanco; // amplitude lateral (em fração da largura)
  final int ondas; // oscilações laterais por ciclo
  final int tamanho; // em "pixels"
  final Color cor;
  final int piscadas; // piscadas por ciclo

  static const _cores = [
    Cores.laranja,
    Cores.laranja,
    Cores.laranja,
    Color(0xFFFF9A62), // laranja mais claro, para o brilho
    Cores.vinho,
    Cores.claro,
  ];

  static _Brasa sortear(Random r) => _Brasa(
        r.nextDouble(),
        0.5 + r.nextDouble() * 0.4,
        r.nextDouble(),
        3 + r.nextInt(5), // 3..7 quedas por minuto
        0.005 + r.nextDouble() * 0.015,
        3 + r.nextInt(6),
        r.nextDouble() < 0.25 ? 2 : 1,
        _cores[r.nextInt(_cores.length)],
        60 + r.nextInt(120),
      );
}

class _BrasasPainter extends CustomPainter {
  _BrasasPainter(this.anim, this.brasas, this.pixel) : super(repaint: anim);

  final Animation<double> anim;
  final List<_Brasa> brasas;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) {
    // 0..1 no ciclo, a partir do relógio global (anim só dispara o redesenho).
    final v = (_relogio.elapsedMicroseconds / 60000000.0) % 1.0;
    final paint = Paint();
    for (final b in brasas) {
      final queda = (b.fase + v * b.voltas) % 1.0;
      final lado = sin((v * b.ondas + b.fase) * 2 * pi) * b.balanco;

      // Some ao entrar e ao sair da tela; pisca em degraus (efeito pixel).
      final borda = min(queda / 0.1, (1 - queda) / 0.25).clamp(0.0, 1.0).toDouble();
      final brilho = 0.55 + 0.45 * sin((v * b.piscadas + b.fase * 3) * 2 * pi);
      final alfa = ((borda * brilho * 4).round() / 4).clamp(0.0, 1.0).toDouble();

      // Encaixa na grade de pixels.
      final lado1 = pixel * b.tamanho;
      // O vento leva a brasa da esquerda para a direita enquanto ela cai. Ela
      // parte de [-deriva, 1] da largura, então em qualquer altura as brasas
      // se espalham pela tela toda; entra pela esquerda ou pelo topo e some
      // (nunca é desenhada) ao chegar na borda direita.
      final xRel = -b.deriva + b.x * (1 + b.deriva) + queda * b.deriva + lado;
      final px0 = xRel * size.width;
      if (px0 < 0 || px0 > size.width - lado1) continue;
      final px = (px0 / pixel).floorToDouble() * pixel;
      final py = ((queda * (size.height + lado1)) / pixel).floorToDouble() * pixel - lado1;

      // Suaviza perto das bordas laterais para não "estourar" na tela.
      final lateral = min(px0 / (size.width * 0.06), (size.width - lado1 - px0) / (size.width * 0.06)).clamp(0.0, 1.0).toDouble();
      final a = (alfa * lateral);
      if (a <= 0) continue;
      paint.color = b.cor.withValues(alpha: a);
      canvas.drawRect(Rect.fromLTWH(px, py, lado1, lado1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BrasasPainter old) => false;
}
