import 'dart:math';

import 'package:flutter/material.dart';

import '../estado_jogo.dart';
import '../widgets/comuns.dart';
import 'resultado.dart';

class TelaCacaPalavras extends StatefulWidget {
  const TelaCacaPalavras({super.key});

  @override
  State<TelaCacaPalavras> createState() => _TelaCacaPalavrasState();
}

typedef _Cel = (int, int);

class _Achada {
  _Achada(this.inicio, this.fim, this.cor);
  final _Cel inicio, fim;
  final Color cor;
}

class _TelaCacaPalavrasState extends State<TelaCacaPalavras> {
  /// Banco de palavras: a cada teste são sorteadas [_qtdPalavras] delas.
  static const _banco = [
    'ORIGENS', 'VALORES', 'LAÇOS', 'FILHO', 'MÃE', 'LAR', //
    'PILHAR', 'ATACAR', 'DEFENDER', 'CORRER', 'FUGIR', //
    'FOSSO', 'PROTEÇÃO', 'LUZ', 'NÉVOA',
  ];
  static const _qtdPalavras = 8;
  static const _tamanho = 10;

  late final (List<String>, List<String>) _jogo = _gerarJogo();
  List<String> get _grade => _jogo.$1;
  List<String> get _palavras => _jogo.$2;
  static const _coresFaixa = [
    Cores.laranja,
    Cores.vinho,
    Cores.verde,
    Cores.laranja,
    Cores.vinho,
    Cores.verde,
  ];

  int get _n => _grade.length;

  static const _direcoes = [
    (0, 1), (1, 0), (1, 1), (-1, 1), (0, -1), (-1, 0), (-1, -1), (1, -1), //
  ];

  /// Sorteia as palavras e as posiciona aleatoriamente na grade, garantindo
  /// que cada uma apareça uma única vez (em qualquer direção).
  static (List<String>, List<String>) _gerarJogo() {
    final rnd = Random();
    const n = _tamanho;
    const preenchimento = 'ABCDEFGHIJLMNOPRSTUVZ';
    while (true) {
      final palavras = ([..._banco]..shuffle(rnd)).take(_qtdPalavras).toList();
      final g = List.generate(n, (_) => List<String?>.filled(n, null));
      var ok = true;
      // Palavras maiores primeiro: mais fácil de encaixar.
      for (final w in [...palavras]..sort((a, b) => b.length - a.length)) {
        final opcoes = <(int, int, int, int)>[];
        for (final (dr, dc) in _direcoes) {
          for (var i = 0; i < n; i++) {
            for (var j = 0; j < n; j++) {
              var cabe = true;
              for (var k = 0; k < w.length && cabe; k++) {
                final r = i + dr * k, c = j + dc * k;
                cabe = r >= 0 && r < n && c >= 0 && c < n &&
                    (g[r][c] == null || g[r][c] == w[k]);
              }
              if (cabe) opcoes.add((i, j, dr, dc));
            }
          }
        }
        if (opcoes.isEmpty) {
          ok = false;
          break;
        }
        final (i, j, dr, dc) = opcoes[rnd.nextInt(opcoes.length)];
        for (var k = 0; k < w.length; k++) {
          g[i + dr * k][j + dc * k] = w[k];
        }
      }
      if (!ok) continue;
      final grade = [
        for (final linha in g)
          linha.map((ch) => ch ?? preenchimento[rnd.nextInt(preenchimento.length)]).join(),
      ];
      if (palavras.every((w) => _ocorrencias(grade, w) == 1)) return (grade, palavras);
    }
  }

  static int _ocorrencias(List<String> grade, String w) {
    final n = grade.length;
    var total = 0;
    for (final (dr, dc) in _direcoes) {
      for (var i = 0; i < n; i++) {
        for (var j = 0; j < n; j++) {
          var achou = true;
          for (var k = 0; k < w.length && achou; k++) {
            final r = i + dr * k, c = j + dc * k;
            achou = r >= 0 && r < n && c >= 0 && c < n && grade[r][c] == w[k];
          }
          if (achou) total++;
        }
      }
    }
    // Palavras palíndromas seriam contadas duas vezes (ida e volta).
    final palindromo = w == w.split('').reversed.join();
    return palindromo ? total ~/ 2 : total;
  }

  final _relogio = Stopwatch()..start();
  final _vidaAntes = EstadoJogo.i.vida;
  final Map<String, _Achada> _achadas = {};
  _Cel? _inicio, _fim;
  int _falhas = 0;

  String _letra(_Cel c) => _grade[c.$1][c.$2];

  _Cel _celEm(Offset p, double lado) {
    final t = lado / _n;
    return ((p.dy / t).floor().clamp(0, _n - 1), (p.dx / t).floor().clamp(0, _n - 1));
  }

  /// Células entre início e fim, se estiverem em linha (horizontal, vertical ou diagonal).
  List<_Cel>? _linha(_Cel a, _Cel b) {
    final dr = b.$1 - a.$1, dc = b.$2 - a.$2;
    if (!(dr == 0 || dc == 0 || dr.abs() == dc.abs())) return null;
    final passos = dr.abs() > dc.abs() ? dr.abs() : dc.abs();
    final sr = dr.sign, sc = dc.sign;
    return [for (var k = 0; k <= passos; k++) (a.$1 + sr * k, a.$2 + sc * k)];
  }

  void _arrastar(Offset p, double lado) {
    final c = _celEm(p, lado);
    if (_inicio != null && _linha(_inicio!, c) != null) setState(() => _fim = c);
  }

  Future<void> _soltar() async {
    final a = _inicio, b = _fim;
    setState(() => _inicio = _fim = null);
    if (a == null || b == null || a == b) return;
    final cels = _linha(a, b)!;
    final texto = cels.map(_letra).join();
    final inverso = texto.split('').reversed.join();
    final palavra = _palavras.where((w) => w == texto || w == inverso).firstOrNull;

    if (palavra != null && !_achadas.containsKey(palavra)) {
      setState(() => _achadas[palavra] =
          _Achada(a, b, _coresFaixa[_achadas.length % _coresFaixa.length]));
      if (_achadas.length == _palavras.length) {
        _relogio.stop();
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => TelaResultado(
            icone: Icons.auto_stories,
            vidaAntes: _vidaAntes,
            falhas: _falhas,
            tempo: _relogio.elapsed,
          ),
        ));
      }
    } else if (palavra == null) {
      setState(() => _falhas++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          children: [
            const CabecalhoMinijogo(titulo: 'Desvende as escrituras'),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Explicacao(
                  texto: 'Arraste sobre as letras para encontrar as palavras '
                      'escondidas nas escrituras. Cada tentativa errada custa 1 ponto de vida.'),
            ),
            VidaPerdida(vida: _vidaAntes, falhas: _falhas),
            const SizedBox(height: 12),
            Expanded(
              child: LayoutBuilder(builder: (context, c) {
                final lado = c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight;
                return Center(
                  child: SizedBox.square(
                    dimension: lado,
                    child: GestureDetector(
                      onPanStart: (d) => setState(() {
                        _inicio = _fim = _celEm(d.localPosition, lado);
                      }),
                      onPanUpdate: (d) => _arrastar(d.localPosition, lado),
                      onPanEnd: (_) => _soltar(),
                      onPanCancel: () => setState(() => _inicio = _fim = null),
                      child: CustomPaint(
                        painter: _GradePainter(
                          grade: _grade,
                          achadas: _achadas.values.toList(),
                          selecao: _inicio == null ? null : (_inicio!, _fim!),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('tentativas falhas: $_falhas',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            _CartaoPalavras(palavras: _palavras, achadas: _achadas.keys.toSet()),
          ],
        ),
      ),
    );
  }
}

class _CartaoPalavras extends StatelessWidget {
  const _CartaoPalavras({required this.palavras, required this.achadas});
  final List<String> palavras;
  final Set<String> achadas;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Cores.laranja),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: Cores.laranja,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: const Text('ESCRITURAS',
                textAlign: TextAlign.center,
                style: TextStyle(color: Cores.claro, fontWeight: FontWeight.w800)),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 6,
              children: [
                for (final p in palavras)
                  Text(
                    p,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: achadas.contains(p) ? Cores.verde : Cores.claro,
                      decoration: achadas.contains(p) ? TextDecoration.lineThrough : null,
                      decorationThickness: 2,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GradePainter extends CustomPainter {
  _GradePainter({required this.grade, required this.achadas, required this.selecao});

  final List<String> grade;
  final List<_Achada> achadas;
  final (_Cel, _Cel)? selecao;

  @override
  void paint(Canvas canvas, Size size) {
    final n = grade.length;
    final t = size.width / n;
    Offset centro(_Cel c) => Offset((c.$2 + 0.5) * t, (c.$1 + 0.5) * t);

    canvas.drawRect(Offset.zero & size, Paint()..color = Cores.superficie);
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Cores.verde);

    void faixa(_Cel a, _Cel b, Color cor) => canvas.drawLine(
          centro(a),
          centro(b),
          Paint()
            ..color = cor
            ..strokeWidth = t * 0.78
            ..strokeCap = StrokeCap.round,
        );

    for (final a in achadas) {
      faixa(a.inicio, a.fim, a.cor.withValues(alpha: 0.75));
    }
    if (selecao != null) {
      faixa(selecao!.$1, selecao!.$2, Cores.verde.withValues(alpha: 0.45));
    }

    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        final tp = TextPainter(
          text: TextSpan(
            text: grade[r][c],
            style: TextStyle(
                fontSize: t * 0.48, fontWeight: FontWeight.w800, color: Cores.claro),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, centro((r, c)) - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GradePainter old) => true;
}
