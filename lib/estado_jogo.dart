import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'audio.dart';

class Heroi {
  Heroi(this.nome, this.classe, this.titulo, this.cor, this.bandeira, this.personagem, this.emblema, this.vidaInicial, this.danoInicial, this.rostoX, this.rostoY, this.rostoLargura, this.habilidade, {this.emUso = false});

  /// Nome do personagem.
  final String nome;

  /// Classe/povo (também é a chave salva no aparelho).
  final String classe;
  final String titulo;
  final Color cor;
  /// Imagem da bandeira (assets/images/flags).
  final String bandeira;

  /// Arte do personagem (PNG transparente, assets/images/character).
  final String personagem;

  /// Emblema branco da classe (assets/images/icons).
  final String emblema;

  /// Vida e dano com que o herói começa a partida.
  final int vidaInicial, danoInicial;

  /// Onde fica a cabeça na arte do personagem, para a foto de perfil:
  /// centro X (fração da largura), centro Y (em larguras da imagem) e a
  /// largura do recorte (fração da largura).
  final double rostoX, rostoY, rostoLargura;

  /// Habilidade especial da classe (regras do tabuleiro).
  final String habilidade;
  bool emUso;

  /// Identificador usado nos arquivos de som ("piratas", "gigantes", ...),
  /// tirado do nome da imagem da bandeira.
  String get chave => bandeira.split('/').last.split('.').first;
}

/// Estado em memória da partida (sem backend).
/// Regra geral das casas especiais.
const regraCasaEspecial = 'Se um herói de outra classe cair numa casa especial que não é '
    'dele, nada acontece com ele; depende do atributo/passiva da classe da casa.';

class EstadoJogo extends ChangeNotifier {
  EstadoJogo._();
  static final EstadoJogo i = EstadoJogo._();

  static const vidaPadrao = 100;
  static const danoPadrao = 3;

  /// Classes fictícias inspiradas nas regiões do Brasil.
  final List<Heroi> herois = [
    Heroi('Capitão Ambrósio Ossuário', 'Piratas', 'Piratas da Areia', const Color(0xFF056C5B), 'assets/images/flags/piratas.png',
        'assets/images/character/piratas-hero.png',
        'assets/images/icons/piratas.png',
        28, 4,
        0.47, 0.32, 0.55,
        'Pode trocar de posição com outro jogador. Ao trocar, ativa o efeito da casa '
        'em que o oponente estava (menos com alguém que caiu na armadilha).'),
    Heroi('Raoni Garra-Vermelha', 'Gigantes', 'Gigantes-Guarás', const Color(0xFFC73607), 'assets/images/flags/gigantes.png',
        'assets/images/character/gigantes-hero.png',
        'assets/images/icons/gigantes.png',
        30, 3,
        0.45, 0.43, 0.45,
        'Pode chamar um jogador para a mesma casa e duelar com ele (menos com alguém '
        'que caiu na armadilha).'),
    Heroi('Tece-Sonhos Tarumã', 'Fadas', 'Fadas da Neblina', const Color(0xFFB5A130), 'assets/images/flags/fadas.png',
        'assets/images/character/fadas-hero.png',
        'assets/images/icons/fadas.png',
        25, 5,
        0.5, 0.26, 0.5,
        'Pode encantar o solo: o herói que passar por lá toma 2 de dano '
        '(não acumulativo).'),
    Heroi('Embaixador Lumifuso', 'Androides', 'Androides', const Color(0xFF011367), 'assets/images/flags/androides.png',
        'assets/images/character/androides-hero.png',
        'assets/images/icons/androides.png',
        28, 4,
        0.49, 0.24, 0.32,
        'Pode se curar em 1 de vida (não acumulativo).'),
    Heroi('Grã-Madre Nebeln', 'Povo Cinza', 'Povo Cinza', const Color(0xFF816F87), 'assets/images/flags/povocinza.png',
        'assets/images/character/povocinza-hero.png',
        'assets/images/icons/povocinza.png',
        27, 5,
        0.55, 0.3, 0.32,
        'Pode escolher uma das habilidades especiais dos outros heróis para a sua '
        'casa. Só pode escolher uma única vez, não pode trocar durante as rodadas.'),
  ];

  Heroi? heroi;

  int vida = vidaPadrao;
  int dano = danoPadrao;

  // --- Persistência: a partida sobrevive a recarregar a página ou fechar o app.
  static const _kHeroi = 'heroi', _kVida = 'vida', _kDano = 'dano';

  /// Restaura a partida salva (se houver). Chamar antes do `runApp`.
  Future<void> carregar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nome = prefs.getString(_kHeroi);
      final h = herois.where((e) => e.classe == nome).firstOrNull;
      if (h == null) return;
      heroi = h..emUso = true;
      vida = prefs.getInt(_kVida) ?? vidaPadrao;
      dano = prefs.getInt(_kDano) ?? danoPadrao;
    } catch (_) {
      // Sem armazenamento disponível: segue sem partida salva.
    }
  }

  Future<void> _salvar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (heroi == null) {
        await prefs.remove(_kHeroi);
        await prefs.remove(_kVida);
        await prefs.remove(_kDano);
      } else {
        await prefs.setString(_kHeroi, heroi!.classe);
        await prefs.setInt(_kVida, vida);
        await prefs.setInt(_kDano, dano);
      }
    } catch (_) {}
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _salvar();
  }

  /// A animação de entrada da aba Estado (contagem + texto) já rodou para este
  /// herói? Evita repeti-la ao voltar de uma armadilha.
  bool introEstadoVista = false;

  void escolherHeroi(Heroi h) {
    introEstadoVista = false;
    _animacaoVida++; // cancela qualquer queda de vida em andamento
    heroi = h..emUso = true;
    vida = h.vidaInicial;
    dano = h.danoInicial;
    notifyListeners();
  }

  /// Define a vida e o dano de uma vez, sem som nem animação.
  void definirVidaEDano(int novaVida, int novoDano) {
    _animacaoVida++;
    vida = novaVida < 0 ? 0 : novaVida;
    dano = novoDano < 0 ? 0 : novoDano;
    notifyListeners();
  }

  /// Chamado quando a vida chega a 0 por uma queda animada (abre o game over).
  VoidCallback? aoMorrer;

  int _animacaoVida = 0; // muda a cada nova alteração, para cancelar a anterior

  /// Muda a vida com som.
  /// - Perdeu vida: toca o dano e a vida cai de 1 em 1, com o grunhido do
  ///   herói a cada ponto (um interrompe o outro); se chegar a 0, toca a morte.
  /// - Ganhou vida: a vida sobe de uma vez e toca o gulp (cura).
  /// [atraso] espera antes de começar (por exemplo, a tela voltar a aparecer).
  Future<void> mudarVida(int novaVida, {Duration atraso = Duration.zero}) async {
    final alvo = novaVida < 0 ? 0 : novaVida;
    final minha = ++_animacaoVida;
    if (atraso > Duration.zero) await Future<void>.delayed(atraso);
    if (minha != _animacaoVida) return; // outra alteração assumiu
    final atual = vida;
    if (alvo == atual) return;

    if (alvo > atual) {
      vida = alvo;
      notifyListeners();
      Som.i.gulp();
      return;
    }

    // O dano toca primeiro; os grunhidos entram quando ele termina.
    Som.i.dano();
    await Future<void>.delayed(Som.duracaoDano);
    final passos = atual - alvo;
    // Poucos pontos: devagar; muitos pontos: mais rápido (no máximo ~3 s no total).
    final espera = Duration(milliseconds: (3000 / passos).clamp(140, 450).round());
    final quem = heroi;
    for (var i = 0; i < passos; i++) {
      if (minha != _animacaoVida) return;
      vida -= 1;
      notifyListeners();
      if (quem != null) Som.i.grunhido(quem.chave);
      if (vida == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (minha != _animacaoVida) return;
        Som.i.morte();
        // Deixa a melodia começar e então abre a tela de fim de jogo.
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        if (minha == _animacaoVida) aoMorrer?.call();
        return;
      }
      await Future<void>.delayed(espera);
    }
  }

  /// Ajuste direto de vida pelos botões − / + (muda na hora, com som).
  /// - Perder: dano e, depois, o grunhido do herói; ao chegar a 0, morte e fim de jogo.
  /// - Ganhar: gulp.
  void ajustarVida(int delta) {
    final nova = (vida + delta).clamp(0, 999);
    if (nova == vida) return;
    final minha = ++_animacaoVida; // cancela qualquer queda em andamento
    final perdeu = nova < vida;
    vida = nova;
    notifyListeners();
    if (!perdeu) {
      Som.i.gulp();
      return;
    }
    final quem = heroi;
    if (quem != null) Som.i.golpe(quem.chave); // dano e, em seguida, grunhido
    if (vida == 0) _morrer(minha);
  }

  Future<void> _morrer(int token) async {
    // Espera o dano e o início do grunhido antes da melodia de morte.
    await Future<void>.delayed(Som.duracaoDano + const Duration(milliseconds: 500));
    if (token != _animacaoVida) return;
    Som.i.morte();
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (token == _animacaoVida) aoMorrer?.call();
  }

  /// Ajuste direto do dano pelos botões − / +.
  void ajustarDano(int delta) {
    final novo = (dano + delta).clamp(0, 99);
    if (novo == dano) return;
    final subiu = novo > dano;
    dano = novo;
    notifyListeners();
    subiu ? Som.i.espada() : Som.i.estilhaco();
  }

  /// Trocar herói: perde o progresso e o herói antigo volta a ficar livre.
  void trocarHeroi() {
    introEstadoVista = false;
    _animacaoVida++; // cancela qualquer queda de vida em andamento
    heroi?.emUso = false;
    heroi = null;
    vida = vidaPadrao;
    dano = danoPadrao;
    notifyListeners();
  }

  /// Sair do jogo encerra a sessão (o herói também fica livre).
  void sair() => trocarHeroi();

  void setVida(int v) {
    vida = v < 0 ? 0 : v;
    notifyListeners();
  }

  void setDano(int v) {
    dano = v < 0 ? 0 : v;
    notifyListeners();
  }
}
