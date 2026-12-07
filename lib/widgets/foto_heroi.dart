import 'package:flutter/material.dart';

import '../estado_jogo.dart';
import 'comuns.dart';

/// "Foto de perfil" do herói: recorte circular da arte do personagem,
/// centrado na cabeça, sobre a bandeira da classe.
class FotoHeroi extends StatelessWidget {
  const FotoHeroi({super.key, required this.heroi, this.tamanho = 88});

  final Heroi heroi;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    // A arte é desenhada com `rostoLargura` da sua largura visível no círculo.
    final largura = tamanho / heroi.rostoLargura;
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: heroi.cor,
        border: Border.all(color: Cores.verde, width: 2),
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(heroi.bandeira, fit: BoxFit.cover),
            // Mesmo tratamento do carrossel: escurece a bandeira...
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99211B2A), Color(0xD9211B2A)],
                ),
              ),
            ),
            // ...e aplica a vinheta; o personagem fica à frente.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.85,
                  colors: [Color(0x00211B2A), Color(0xF2211B2A)],
                  stops: [0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              left: tamanho / 2 - heroi.rostoX * largura,
              top: tamanho / 2 - heroi.rostoY * largura,
              width: largura,
              child: Image.asset(heroi.personagem, fit: BoxFit.fitWidth),
            ),
          ],
        ),
      ),
    );
  }
}
