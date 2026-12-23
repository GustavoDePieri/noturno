# Noturno

Uma área de trabalho azul-noite para o KDE Plasma 6: barra fina em cima, dock de vidro flutuante com lupa e alguns widgets discretos.

*[Read in English](README.md)*

![Área de trabalho](screenshots/1-desktop.jpg)
![Janelas organizadas com Meta+O](screenshots/2-windows.jpg)
![Painel, menu de som e lupa da dock](screenshots/3-details.jpg)

Também na loja do KDE: [Noturno](https://store.kde.org/p/2385097) (só o visual, sem os widgets).

## O que vem

- **Visual:** cores, estilo do Plasma, barra de título, tema do Kvantum, tela de carregamento e papel de parede (3840×2160).
- **Lupa da dock:** os ícones crescem perto do mouse e pulam quando um programa abre. Fica no widget da lixeira; clique nela com o botão direito para mudar o tamanho ou desligar.
- **Meta+O:** arruma as janelas do monitor onde está o mouse, com folga, sem grudar a dock na borda.
- **Widgets:** relógio grande, painel de CPU/GPU/memória, temperaturas, música tocando, menu de som, qualidade da internet.
- **Idiomas:** inglês e português do Brasil.

## Instalar

Tudo vai para a sua pasta de usuário. Não precisa de senha de administrador.

```sh
git clone https://github.com/GustavoDePieri/noturno
cd noturno
./install.sh            # cores, estilo, ícones, bordas e papel de parede; mantém seus painéis
./install.sh --layout   # o mesmo, mais a barra e a dock (troca seus painéis)
```

No fim, saia da conta e entre de novo. Para voltar: `./uninstall.sh --panels`. O instalador guarda os ajustes de antes e o desinstalador devolve.

Feito e testado no Plasma 6.8 (Wayland). Outras versões do Plasma 6 devem funcionar, mas não foram testadas.

## Opcionais, para ficar igual às fotos

Kvantum, ícones e cursor WhiteSur, fonte Inter, widget Audio Visualizer e o efeito KDE-Rounded-Corners. O instalador usa os que já existem no computador e lista os que faltam. Os links estão no [README em inglês](README.md#optional-for-the-exact-look-of-the-pictures).

## Bom saber

- O widget de internet manda 6 pings pequenos para `1.1.1.1` e `8.8.8.8` a cada 20 segundos, e nada mais. Para parar, remova o widget.
- O painel mostra só os sensores que o seu computador tem.

## Licença e créditos

GPL-3.0; papel de parede CC-BY-SA-4.0. O estilo do Plasma, a barra de título, o tema do Kvantum e as cores são baseados no [MacVentura](https://github.com/vinceliuice/MacVentura-kde), de Vince Liuice. Detalhes em [CREDITS.md](CREDITS.md).
