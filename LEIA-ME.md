# Camisa preta do Vasco para o Jason

Esta é a camisa preta que já está no jogo deste computador, com a faixa branca encostando no canto e o símbolo da Nike e a cruz um pouco mais altos. Serve para colocar a mesma camisa em outro computador.

Ela entra no lugar da camisa **Vintage V-Rock**, a preta desbotada, no guarda-roupa do Jason. A branca e a amarela não estão neste pacote.

## O que baixar

No outro computador, entre neste repositório logado na conta **rotvic7** e baixe o arquivo `Pacotes/Vasco-Jason-preta-v2.1.zip`. Ou baixe o repositório inteiro, porque o instalador está junto.

## Para instalar

1. Feche o jogo e o launcher.
2. Tenha o Python instalado e o programa ViceLine Studio (o arquivo `wardrobe.exe`).
3. Abra o PowerShell na pasta deste repositório e rode, trocando os dois caminhos pelos deste computador:

```powershell
python -m pip install zopfli==0.4.3
$jogo = 'D:\GTA VI'
$editor = 'D:\ViceLineStudio\Editor\wardrobe.exe'
& '.\Instalar Vasco.ps1' -Jogo $jogo -WardrobeExe $editor
```

O instalador confere se a camisa original está no lugar, grava a preta do Vasco e guarda uma cópia do que havia antes. A cópia fica dentro da pasta do jogo, em `data\ttdb\peds`, numa pasta que começa com `Vasco-Jason-`.

Se o jogo desse computador não for a mesma versão de arquivos (build 1.0.2.1), o instalador para e não mexe em nada.
