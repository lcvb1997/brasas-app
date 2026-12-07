import 'package:flutter/material.dart';

import 'brasas_caindo.dart';

/// Duração da transição [rotaFadeEscuro].
const duracaoFadeEscuro = Duration(milliseconds: 3400);

/// Transição dramática: a tela atual some para o preto (só as brasas
/// permanecem), segura um instante no escuro e então a nova tela surge
/// enquanto as brasas fazem fade out.
Route<T> rotaFadeEscuro<T>(WidgetBuilder builder,
    {Duration duracao = duracaoFadeEscuro}) {
  return PageRouteBuilder<T>(
    transitionDuration: duracao,
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, animacao, _, child) {
      // 0–40%: escurece | 40–50%: preto | 50–100%: nova tela surge.
      final escurecer = CurvedAnimation(
          parent: animacao, curve: const Interval(0, 0.4, curve: Curves.easeInOut));
      final aparecer = CurvedAnimation(
          parent: animacao, curve: const Interval(0.5, 1, curve: Curves.easeInOut));
      final brasas = ReverseAnimation(aparecer);
      return AnimatedBuilder(
        animation: animacao,
        builder: (context, _) => Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: escurecer,
              child: const ColoredBox(color: Colors.black),
            ),
            FadeTransition(opacity: aparecer, child: child),
            // Brasas por cima de tudo, até a nova tela aparecer por completo.
            if (!animacao.isCompleted)
              FadeTransition(
                opacity: brasas,
                child: const BrasasCaindo(),
              ),
          ],
        ),
      );
    },
  );
}

/// Nova tela surge do preto (fade in simples), sobre a tela anterior vazia.
Route<T> rotaFadeIn<T>(WidgetBuilder builder,
    {Duration duracao = const Duration(milliseconds: 1200)}) {
  return PageRouteBuilder<T>(
    transitionDuration: duracao,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, animacao, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animacao, curve: Curves.easeInOut),
      child: child,
    ),
  );
}
