# Camisas do Vasco para GTA VI

| Preta, T. MENDES 23 | Branca, SOSA 5 |
|---|---|
| ![Camisa preta do Vasco, frente e costas](camisa-preta.png) | ![Camisa branca do Vasco, frente e costas](camisa-branca.png) |
| [**Baixar a preta**](https://github.com/rotvic7/vasco-jason/releases/download/v2.4/Camisa-Vasco-preta.zip) | [**Baixar a branca**](https://github.com/rotvic7/vasco-jason/releases/download/v2.4/Camisa-Vasco-branca.zip) |

As duas são para o Jason.

## Do que você precisa

- GTA VI para PC na build **1.0.2.1**. Em outra build o instalador para sem mexer em nada.
- [ViceLine Studio](https://github.com/Bentley734/ViceLine-Studio/releases). O instalador usa o `wardrobe.exe`, que fica na pasta `Editor`.
- [Python 3](https://www.python.org/downloads/). Ao instalar, marque **Add python.exe to PATH**.

## Como instalar

1. Feche o jogo e o launcher.
2. Baixe o zip da camisa que você quer e extraia em uma pasta.
3. Abra a pasta extraída, clique na barra de endereço, digite `powershell` e aperte Enter.
4. Rode uma vez, para instalar o que falta no Python:

```powershell
python -m pip install zopfli==0.4.3
```

5. Rode o instalador, trocando os dois caminhos pelos do seu PC. `-Jogo` é a pasta que tem o arquivo `data.rpf`:

```powershell
powershell -ExecutionPolicy Bypass -File ".\Instalar Vasco.ps1" -Jogo "D:\GTA VI" -WardrobeExe "D:\ViceLineStudio\Editor\wardrobe.exe"
```

6. Espere a mensagem "Camisa ... do Vasco instalada" e abra o jogo.

## Onde achar no jogo

Com o Jason, vista:

- **Preta:** Faded Flamingos T-Shirt (Stained White Heather Melange)
- **Branca:** Vintage V-Rock T-Shirt (Faded Black)

Cada camisa usa uma peça diferente, então dá para ter as duas ao mesmo tempo. Instale uma de cada vez.

## Como desfazer

O instalador guarda os arquivos de antes em `data\ttdb\peds`, em uma pasta com nome `Vasco-Jason-...`.

1. Feche o jogo e o launcher.
2. Copie `decorations_2_3.ttpf.original` para `data\ttdb\peds`, no lugar de `decorations_2_3.ttpf` (preta), ou `decorations_3_3.ttpf.original` para `data\ttdb\peds`, no lugar de `decorations_3_3.ttpf` (branca).
3. Copie `data.rpf.original` para a pasta do jogo, no lugar de `data.rpf`.

Se você instalou as duas camisas, desfaça primeiro a última que instalou.
