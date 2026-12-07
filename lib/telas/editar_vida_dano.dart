import 'package:flutter/material.dart';

import '../estado_jogo.dart';
import '../widgets/comuns.dart';
import '../widgets/contador.dart';

/// Edita vida e dano atuais do jogador (menu "Editar vida e dano").
class TelaEditarVidaDano extends StatefulWidget {
  const TelaEditarVidaDano({super.key});

  @override
  State<TelaEditarVidaDano> createState() => _TelaEditarVidaDanoState();
}

class _TelaEditarVidaDanoState extends State<TelaEditarVidaDano> {
  final _jogo = EstadoJogo.i;
  late int _vida = _jogo.vida;
  late int _dano = _jogo.dano;
  int _passoVida = 1, _passoDano = 1;

  void _confirmar() {
    // O dano (ataque) vale na hora; a vida muda com som depois que a tela
    // anterior reaparece: perda cai de 1 em 1 com grunhidos, ganho toca o gulp.
    _jogo.setDano(_dano);
    _jogo.mudarVida(_vida, atraso: const Duration(milliseconds: 450));
    final aviso = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    aviso
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Vida e dano atualizados')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Editar vida e dano',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  children: [
                    const Text(
                      'Ajuste a vida e o dano a partir dos valores atuais.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Cores.claro),
                    ),
                    const SizedBox(height: 20),
                    Contador(
                      icone: Icons.favorite,
                      rotulo: 'Vida',
                      valor: _vida,
                      passo: _passoVida,
                      onMudar: (d) => setState(() => _vida = (_vida + d).clamp(0, 99999)),
                      onPasso: (p) => setState(() => _passoVida = p),
                    ),
                    const SizedBox(height: 16),
                    Contador(
                      icone: Icons.colorize,
                      rotulo: 'Dano',
                      valor: _dano,
                      passo: _passoDano,
                      onMudar: (d) => setState(() => _dano = (_dano + d).clamp(0, 99999)),
                      onPasso: (p) => setState(() => _passoDano = p),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: BotaoCinza(texto: 'Salvar', onPressed: _confirmar),
            ),
          ],
        ),
      ),
    );
  }
}
