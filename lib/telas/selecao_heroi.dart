import 'package:flutter/material.dart';

import '../audio.dart';
import '../estado_jogo.dart';
import '../widgets/comuns.dart';
import '../widgets/transicoes.dart';
import 'selecionando_heroi.dart';
import '../widgets/cartao_habilidade.dart';

class TelaSelecaoHeroi extends StatefulWidget {
  const TelaSelecaoHeroi({super.key});

  @override
  State<TelaSelecaoHeroi> createState() => _TelaSelecaoHeroiState();
}

class _TelaSelecaoHeroiState extends State<TelaSelecaoHeroi> {
  final _jogo = EstadoJogo.i;
  late final PageController _pagina;
  int _atual = 0; // começa no primeiro herói (Capitão Ambrósio)

  @override
  void initState() {
    super.initState();
    _pagina = PageController(viewportFraction: 0.58, initialPage: _atual);
  }

  @override
  void dispose() {
    _pagina.dispose();
    super.dispose();
  }

  void _mover(int delta) {
    final alvo = (_atual + delta).clamp(0, _jogo.herois.length - 1);
    _pagina.animateToPage(alvo,
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _selecionar() {
    // Tela de feedback; o herói é reservado quando ela termina.
    final heroi = _jogo.herois[_atual];
    Som.i.selecao(heroi.chave); // risada/brado do personagem escolhido
    Navigator.of(context).push(
      rotaFadeEscuro((_) => TelaSelecionandoHeroi(heroi: heroi)),
    );
  }

  Widget _seta(IconData icone, int delta) {
    final habilitada = (_atual + delta) >= 0 && (_atual + delta) < _jogo.herois.length;
    return Material(
      color: Cores.cinzaClaro,
      child: InkWell(
        onTap: habilitada ? () => _mover(delta) : null,
        child: SizedBox(
          width: 38,
          height: 160,
          child: Icon(icone, color: habilitada ? Cores.claro : Cores.verde),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final heroi = _jogo.herois[_atual];
    return Moldura(
      // Cabe na tela sem rolar; só rola se a janela for muito baixa.
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: SizedBox(
            height: c.maxHeight < 640 ? 640 : c.maxHeight,
            child: Column(
              children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: Image.asset('assets/images/logo.png', height: 48),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(36, 6, 36, 12),
              child: Text(
                'Identificamos o seu jogo, agora escolha o seu herói para ter '
                'acesso ao perfil do personagem e as armadilhas pelo acesso digital',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _pagina,
                    itemCount: _jogo.herois.length,
                    onPageChanged: (p) {
                      setState(() => _atual = p);
                      Som.i.wush(); // passou de um personagem para o outro
                    },
                    itemBuilder: (_, i) {
                      final h = _jogo.herois[i];
                      final foco = i == _atual;
                      return AnimatedPadding(
                        duration: const Duration(milliseconds: 250),
                        padding: EdgeInsets.symmetric(
                            horizontal: 10, vertical: foco ? 0 : 36),
                        child: GestureDetector(
                          onTap: () => _mover(i - _atual),
                          child: Opacity(
                            opacity: h.emUso ? 0.3 : 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: h.cor,
                                border: Border.all(color: Cores.verde),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(h.bandeira, fit: BoxFit.cover),
                                  // Escurece a bandeira para dar ênfase ao personagem.
                                  const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0x59211B2A),
                                          Color(0x99211B2A),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Vinheta: bordas bem mais escuras.
                                  const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        radius: 0.85,
                                        colors: [
                                          Color(0x00211B2A),
                                          Color(0xF2211B2A),
                                        ],
                                        stops: [0.4, 1.0],
                                      ),
                                    ),
                                  ),
                                  // Personagem à frente da bandeira.
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Image.asset(h.personagem,
                                        fit: BoxFit.contain,
                                        alignment: Alignment.bottomCenter),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Align(alignment: Alignment.centerLeft, child: _seta(Icons.chevron_left, -1)),
                  Align(alignment: Alignment.centerRight, child: _seta(Icons.chevron_right, 1)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('herói selecionado:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(radius: 8, backgroundColor: heroi.cor),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(heroi.nome,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(36, 10, 36, 16),
              child: Column(
                children: [
                  CartaoHabilidade(heroi: heroi),
                  const SizedBox(height: 14),
                  if (heroi.emUso)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(10),
                      color: Cores.cinzaClaro,
                      child: const Text(
                        'O herói selecionado já está em uso, escolha outro',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  BotaoCinza(
                    texto: 'Selecionar',
                    onPressed: heroi.emUso ? null : _selecionar,
                  ),
                ],
              ),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}
