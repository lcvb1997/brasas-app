# Brasas

App **companion** do jogo de tabuleiro Brasas. Cada jogador usa o app no próprio
aparelho para acompanhar a vida e o dano do seu herói, consultar a habilidade da
classe e sortear as provações (armadilhas) durante a partida.

Trabalho feito na disciplina de Arquitetura da informação na Universidade Federal do Ceará, Campus Quixadá.

Equipe do trabalho: Cíntia Alves, Lucas de Castro, Lara Abreu, Luiza Delfino, Maria Tatiane, Mikaelly Vitória, José carlos e Yuri Gurgel.

**Jogar agora:** https://lcvb1997.github.io/brasas-app/

## O que o app faz

- **Tela inicial:** logo sobre a arte de fundo, com vinheta e brasas em pixel caindo na
  diagonal. O app usa **modo escuro** com a paleta Brasas (`#757C6C`, `#211B2A`,
  `#7E1125`, `#F35E27`, `#E8E6EC`).
- **Transições dramáticas:** *Entrar* escurece tudo até o preto (só as brasas ficam) e
  surge a seleção de herói; *Selecionar* leva a uma tela de carregamento em que a logo
  se completa da esquerda para a direita em 3 s (com pausas em 50% e 75%) antes de
  abrir o jogo.
- **Escolha do herói:** carrossel com a arte do personagem à frente da bandeira da
  classe (com overlay e vinheta). Cada herói já começa com vida e dano próprios, sem
  tela de estatísticas iniciais:

  | Classe | Herói | Vida | Dano |
  | --- | --- | --- | --- |
  | Piratas | Capitão Ambrósio Ossuário | 28 | 4 |
  | Gigantes | Raoni Garra-Vermelha | 30 | 3 |
  | Fadas | Tece-Sonhos Tarumã | 25 | 5 |
  | Povo Cinza | Grã-Madre Nebeln | 27 | 5 |
  | Androides | Embaixador Lumifuso | 28 | 4 |

- **Aba Estado:** foto de perfil circular (recorte da cabeça do herói), vida e dano
  contando de 0 até o valor, e em seguida a habilidade especial e a regra das casas
  especiais aparecendo letra por letra. Essa animação só roda uma vez por herói (não
  repete ao voltar de uma armadilha).
- **Vida e dano:** botões − e + embaixo de cada cartão na aba Estado, que mudam o valor
  na hora. Perder vida toca `dano` e, em seguida, o grunhido do herói; ganhar toca `gulp`; chegar a 0
  leva ao game over.
- **Game over:** quando a vida chega a 0, a tela some para uma tela preta com cinzas
  caindo e “VOCÊ MORREU” em vermelho. O botão *Voltar* aparece após 3 s, libera o
  herói e leva ao início.
- **Armadilhas:** uma roleta sorteia a provação (*Desvendar as escrituras* ou
  *Encontre a saída*). Cada tentativa errada nos minijogos custa 1 ponto de vida, que o
  app desconta sozinho.
- **Menu ⋮:** trocar de herói e sair do jogo (com confirmação).
  Trocar de herói e sair liberam o herói anterior.
- **Partida salva:** herói, vida e dano ficam guardados no navegador/aparelho, então a
  partida continua ao recarregar a página ou voltar de outro app. Só é apagada ao sair
  do jogo, trocar de herói ou no game over.

### Sons (chiptune 8-bit)

Efeitos em `assets/sounds/`, todos com fade in/out:

| Momento | Som |
| --- | --- |
| Tocar em *Entrar* | `plim` e, logo depois, `chama` |
| Passar de herói no carrossel | `wush` |
| Selecionar herói | som da classe em `assets/sounds/selection/` |
| Perder vida (botão −, ou erro em minijogo) | `dano` e, quando termina, o grunhido do herói (um interrompe o outro) (um interrompe o outro) |
| Ganhar vida (botão +) | `gulp` |
| Aumentar o dano | `espada` (lâmina sendo desembainhada) |
| Reduzir o dano | `estilhaco` (ferro se quebrando) |
| Vida chegando a 0 | `morte`, seguida da tela de game over |

> Navegadores só liberam som depois de um toque do usuário; o primeiro som sai ao tocar
> em *Entrar*.

> Cada aparelho guarda a sua própria partida. Não há servidor: os jogadores não se
> comunicam entre si, então dois jogadores podem escolher o mesmo herói.

## Instalar

### Web / iPhone / Android / PC (PWA)

Abra o link acima no navegador.

- **iPhone:** use o **Safari** → Compartilhar → *Adicionar à Tela de Início*.
- **Android:** Chrome → *Instalar app*.

### Android (APK)

O APK de teste está em [`dist/Brasas-1.0.0.apk`](dist/Brasas-1.0.0.apk). Ele é
assinado com a chave de debug (serve para instalar direto, não para a Play Store) e o
Android pede para liberar a instalação de fontes desconhecidas.

### iOS (app nativo)

Gerar o `.ipa` exige um Mac com Xcode e uma conta Apple Developer. A pasta `ios/` já
está pronta; em um Mac:

```bash
flutter build ipa
```

## Desenvolvimento

Requer o [Flutter](https://docs.flutter.dev/get-started/install) (stable).

```bash
flutter pub get             # necessário após mudar dependências (ex.: audioplayers)
flutter run -d chrome        # ou: flutter run -d web-server --web-port 8088
flutter analyze
```

Gerar as versões de distribuição:

```bash
flutter build apk --release                                # Android
flutter build web --release --base-href "/brasas-app/"     # Web (PWA)
```

> Sons, imagens e a nova dependência `audioplayers` exigem reiniciar o app (hot reload
> não carrega assets novos).

> No Windows, caminhos com acentos (como `Área de Trabalho`) quebram o analisador do
> Dart. Se acontecer, monte a pasta em uma letra de unidade com
> `subst Y: "caminho\do\projeto"` e rode os comandos por lá.

### Publicação

Todo push na branch `main` dispara o fluxo
[`.github/workflows/pages.yml`](.github/workflows/pages.yml), que gera a versão web e
publica no GitHub Pages (leva alguns minutos).

## Estrutura

```
lib/
  main.dart                 tema escuro e rotas iniciais (abre direto no jogo se houver partida salva)
  estado_jogo.dart          heróis, vida/dano, queda de vida animada e persistência
  audio.dart                efeitos sonoros (audioplayers)
  telas/
    inicio.dart             tela "Entrar" (arte, vinheta e brasas)
    selecao_heroi.dart      carrossel de heróis
    selecionando_heroi.dart carregamento (logo se completando)
    game_over.dart          tela "Você morreu"
    principal.dart          casca do jogo: abas Estado e Armadilhas, menu ⋮, voltar
    estado.dart             aba Estado
    armadilhas.dart         aba Armadilhas (roleta)
    caca_palavras.dart      minijogo "Desvendar as escrituras"
    jogo_memoria.dart       minijogo "Encontre a saída"
    resultado.dart          resultado da provação
  widgets/                  componentes (brasas caindo, foto do herói, transições...)
assets/                     images (logo, fundo, personagens, bandeiras, ícones) e sounds
```

## Pendências

- Entrada por código de acesso / QR code (hoje o app só tem o botão *Entrar*).
- Sincronizar o estado entre jogadores (exigiria um backend).
- Assinatura de release para a Play Store e publicação na App Store.
