import 'dart:async';

import 'package:flutter/material.dart';

import '../estado_jogo.dart';
import '../widgets/cartao_habilidade.dart';
import '../widgets/comuns.dart';
import '../widgets/foto_heroi.dart';

/// Conteúdo da aba Estado: quem é o herói e quanto de vida e dano ele tem.
///
/// Ao entrar, vida e dano contam de 0 até o valor e, em seguida, o texto da
/// habilidade especial aparece letra por letra.
class PaginaEstado extends StatefulWidget {
  const PaginaEstado({super.key});

  @override
  State<PaginaEstado> createState() => _PaginaEstadoState();
}

class _PaginaEstadoState extends State<PaginaEstado> with TickerProviderStateMixin {
  static const _atraso = Duration(milliseconds: 900); // espera o fade in da tela
  static const _msPorLetra = 28;

  final _jogo = EstadoJogo.i;

  late final AnimationController _contagem = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final AnimationController _digitando = AnimationController(
    vsync: this,
    duration: Duration(
        milliseconds: (_jogo.heroi?.habilidade.length ?? 1) * _msPorLetra),
  );
  late final AnimationController _digitandoRegra = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: regraCasaEspecial.length * _msPorLetra),
  );
  late final Animation<double> _contagemSuave =
      CurvedAnimation(parent: _contagem, curve: Curves.easeOut);

  Timer? _espera;

  @override
  void initState() {
    super.initState();
    _contagem.addStatusListener((st) {
      if (st == AnimationStatus.completed) _digitando.forward();
    });
    // Depois do texto da habilidade, a descrição geral das casas especiais.
    _digitando.addStatusListener((st) {
      if (st == AnimationStatus.completed) _digitandoRegra.forward();
    });
    if (_jogo.introEstadoVista) {
      // Voltando de uma armadilha: tudo já aparece pronto, sem recontar.
      _contagem.value = 1;
      _digitando.value = 1;
      _digitandoRegra.value = 1;
    } else {
      _jogo.introEstadoVista = true;
      _espera = Timer(_atraso, () => _contagem.forward());
    }
  }

  @override
  void dispose() {
    _espera?.cancel();
    _contagem.dispose();
    _digitando.dispose();
    _digitandoRegra.dispose();
    super.dispose();
  }

  /// Valor mostrado: durante a contagem vai de 0 ao valor atual; depois,
  /// segue sempre o valor real (edições pelo menu aparecem na hora).
  int _contar(int valor) =>
      _contagem.isCompleted ? valor : (valor * _contagemSuave.value).round();

  @override
  Widget build(BuildContext context) {
    final jogo = _jogo;
    return ListenableBuilder(
      listenable: Listenable.merge([jogo, _contagem, _digitando, _digitandoRegra]),
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            children: [
              if (jogo.heroi != null)
                FotoHeroi(heroi: jogo.heroi!, tamanho: 96)
              else
                const CircleAvatar(radius: 48, child: Icon(Icons.person, size: 46)),
              const SizedBox(height: 12),
              Text(jogo.heroi?.nome ?? '',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text(jogo.heroi == null ? '' : '${jogo.heroi!.classe} · ${jogo.heroi!.regiao}',
                  style: const TextStyle(fontSize: 14, color: Cores.verde)),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                      child: _Valor(
                          icone: Icons.favorite,
                          rotulo: 'Vida',
                          valor: _contar(jogo.vida),
                          lido: jogo.vida,
                          aoMudar: _contagem.isCompleted ? jogo.ajustarVida : null)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: _Valor(
                          icone: Icons.colorize,
                          rotulo: 'Dano',
                          valor: _contar(jogo.dano),
                          lido: jogo.dano,
                          aoMudar: _contagem.isCompleted ? jogo.ajustarDano : null)),
                ],
              ),
              if (jogo.vida == 0 && _contagem.isCompleted) ...[
                const SizedBox(height: 16),
                const Text('Sua vida chegou a zero.',
                    style: TextStyle(fontWeight: FontWeight.w700, color: Cores.laranja)),
              ],
              if (jogo.heroi != null) ...[
                const SizedBox(height: 20),
                CartaoHabilidade(
                  heroi: jogo.heroi!,
                  // Letra por letra; depois de pronto, mostra tudo sempre.
                  progressoTexto: _digitando.isCompleted ? 1 : _digitando.value,
                  progressoRegra:
                      _digitandoRegra.isCompleted ? 1 : _digitandoRegra.value,
                ),
              ],
              const SizedBox(height: 28),
              const Text(
                'Use − e + para corrigir a vida ou o dano.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Cores.verde),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Valor extends StatelessWidget {
  const _Valor({
    required this.icone,
    required this.rotulo,
    required this.valor,
    required this.lido,
    required this.aoMudar,
  });

  final IconData icone;
  final String rotulo;
  final int valor; // mostrado (muda durante a contagem)
  final int lido; // valor real, para leitores de tela
  final void Function(int delta)? aoMudar; // null = botões desativados

  @override
  Widget build(BuildContext context) {
    final cartao = Semantics(
      label: '$rotulo: $lido',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: Cores.verde),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icone, size: 18),
                const SizedBox(width: 6),
                Text(rotulo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 8),
            Text('$valor', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
    return Column(
      children: [
        cartao,
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.outlined(
              tooltip: 'Diminuir ${rotulo.toLowerCase()}',
              onPressed: aoMudar == null ? null : () => aoMudar!(-1),
              icon: const Icon(Icons.remove),
              iconSize: 28,
            ),
            const SizedBox(width: 16),
            IconButton.outlined(
              tooltip: 'Aumentar ${rotulo.toLowerCase()}',
              onPressed: aoMudar == null ? null : () => aoMudar!(1),
              icon: const Icon(Icons.add),
              iconSize: 28,
            ),
          ],
        ),
      ],
    );
  }
}
