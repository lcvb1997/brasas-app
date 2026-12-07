import 'package:flutter/material.dart';

import '../audio.dart';
import '../widgets/brasas_caindo.dart';
import '../widgets/comuns.dart';
import '../widgets/transicoes.dart';
import 'selecao_heroi.dart';

class TelaInicio extends StatelessWidget {
  const TelaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cores.escuro,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Imagem de fundo com opacidade reduzida.
          Opacity(
            opacity: 0.6,
            child: Image.asset('assets/images/fundo.jpg', fit: BoxFit.cover),
          ),
          // Escurecimento geral.
          const ColoredBox(color: Color(0x59211B2A)),
          // Bordas bem mais escuras (vinheta).
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.8,
                colors: [Color(0x00211B2A), Color(0xFF211B2A)],
                stops: [0.5, 1.0],
              ),
            ),
          ),
          // Brasas em pixel caindo (atrás da logo).
          const Positioned.fill(child: BrasasCaindo()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.8,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Image.asset('assets/images/logo.png'),
                      ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Cores.laranja,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        onPressed: () {
                          Som.i.entrar(); // plim e, logo depois, as chamas
                          Navigator.of(context).push(
                            rotaFadeEscuro((_) => const TelaSelecaoHeroi()),
                          );
                        },
                        child: const Text('Entrar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
