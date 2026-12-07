import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Efeitos sonoros do jogo (chiptune em assets/sounds).
///
/// Cada tipo de som tem o seu próprio player ("canal"): tocar de novo um som
/// do mesmo canal reinicia o anterior (é assim que os grunhidos se
/// interrompem), e sons de canais diferentes tocam juntos (plim + chama,
/// dano + grunhido). Falhas de áudio nunca derrubam o app.
class Som {
  Som._();
  static final Som i = Som._();

  static const _classes = ['piratas', 'gigantes', 'fadas', 'androides', 'povocinza'];

  /// Duração do plim: a chama entra logo depois dele.
  static const _duracaoPlim = Duration(milliseconds: 480);

  final Map<String, AudioPlayer> _canais = {};

  /// Pré-carrega os arquivos para o primeiro toque não atrasar.
  Future<void> preparar() async {
    try {
      await AudioCache.instance.loadAll([
        'sounds/plim.wav',
        'sounds/chama.wav',
        'sounds/wush.wav',
        'sounds/dano.wav',
        'sounds/espada.wav',
        'sounds/estilhaco.wav',
        'sounds/gulp.wav',
        'sounds/morte.wav',
        for (final c in _classes) 'sounds/grunhido_$c.wav',
        for (final c in _classes) 'sounds/selection/$c.wav',
      ]);
    } catch (e) {
      debugPrint('Som.preparar falhou: $e');
    }
  }

  Future<void> _tocar(String canal, String arquivo, {double volume = 1}) async {
    try {
      final player = _canais.putIfAbsent(canal, AudioPlayer.new);
      await player.stop(); // reinicia se já estiver tocando
      await player.play(AssetSource(arquivo), volume: volume);
    } catch (e) {
      debugPrint('Som "$arquivo" falhou: $e');
    }
  }

  /// Botão "Entrar": plim e, logo depois, as chamas.
  Future<void> entrar() async {
    _tocar('plim', 'sounds/plim.wav');
    await Future<void>.delayed(_duracaoPlim);
    await _tocar('chama', 'sounds/chama.wav', volume: 0.8);
  }

  /// Passar de um personagem para o outro na seleção.
  void wush() => _tocar('wush', 'sounds/wush.wav', volume: 0.85);

  /// Personagem selecionado ([chave] = "piratas", "gigantes", ...).
  void selecao(String chave) => _tocar('selecao', 'sounds/selection/$chave.wav');

  /// Duração do dano.wav: o grunhido entra logo depois dele.
  static const duracaoDano = Duration(milliseconds: 300);

  /// Impacto do dano.
  void dano() => _tocar('dano', 'sounds/dano.wav');

  int _golpe = 0;

  /// Perda de vida: o dano toca primeiro e, quando termina, o grunhido do
  /// herói. Um novo golpe reinicia tudo (o grunhido pendente é descartado).
  Future<void> golpe(String chave) async {
    final meu = ++_golpe;
    dano();
    await Future<void>.delayed(duracaoDano);
    if (meu == _golpe) grunhido(chave);
  }

  /// Grunhido do personagem a cada ponto de vida perdido; um interrompe o outro.
  void grunhido(String chave) => _tocar('grunhido', 'sounds/grunhido_$chave.wav');

  /// Dano aumentou: espada sendo desembainhada.
  void espada() => _tocar('ferro', 'sounds/espada.wav');

  /// Dano diminuiu: ferro se estilhaçando.
  void estilhaco() => _tocar('ferro', 'sounds/estilhaco.wav');

  /// Ganhou vida (cura).
  void gulp() => _tocar('gulp', 'sounds/gulp.wav');

  /// Vida chegou a zero.
  void morte() => _tocar('morte', 'sounds/morte.wav');
}
