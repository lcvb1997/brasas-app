import 'package:flutter/material.dart';

import 'comuns.dart';

import '../estado_jogo.dart';

/// Habilidade especial do herói + regra geral das casas especiais.
class CartaoHabilidade extends StatelessWidget {
  const CartaoHabilidade({
    super.key,
    required this.heroi,
    this.progressoTexto = 1,
    this.progressoRegra = 1,
  });

  final Heroi heroi;

  /// 0..1: quanto do texto da habilidade já foi "digitado".
  final double progressoTexto;

  /// 0..1: quanto da descrição geral (regra das casas especiais) já foi "digitado".
  final double progressoRegra;

  /// O texto inteiro é sempre desenhado (letras ainda não digitadas ficam
  /// transparentes), para o cartão não mudar de tamanho enquanto "digita".
  static Widget _digitado(String t, double progresso, TextStyle estilo) {
    final n = (t.length * progresso.clamp(0.0, 1.0)).floor();
    return Text.rich(
      TextSpan(
        style: estilo,
        children: [
          TextSpan(text: t.substring(0, n)),
          TextSpan(text: t.substring(n), style: const TextStyle(color: Colors.transparent)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: heroi.cor.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Emblema da classe; os PNGs (640x480) têm margem, então recorta o centro.
              SizedBox(
                width: 26,
                height: 26,
                child: FittedBox(
                  child: ClipRect(
                    child: Align(
                      widthFactor: 0.65,
                      heightFactor: 0.8,
                      child: Image.asset(heroi.emblema),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text('Habilidade especial',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          _digitado(heroi.habilidade, progressoTexto,
              const TextStyle(fontSize: 14, height: 1.35)),
          const SizedBox(height: 10),
          _digitado(
            regraCasaEspecial,
            progressoRegra,
            TextStyle(
                fontSize: 12, color: Cores.claro.withValues(alpha: 0.7), height: 1.3),
          ),
        ],
      ),
    );
  }
}
