# Camisas do Vasco para GTA VI

| Branca, SOSA 5 | Amarela, T. MENDES 23 | Preta |
|---|---|---|
| ![Camisa branca do Vasco, frente e costas](camisa-branca.png) | ![Camisa amarela do Vasco, frente e costas](camisa-amarela.png) | ![Camisa preta do Vasco, frente e costas](camisa.png) |
| [**Baixar a branca**](https://github.com/rotvic7/vasco-jason/releases/download/v2.2/Camisa-Vasco-branca.zip) | [**Baixar a amarela**](https://github.com/rotvic7/vasco-jason/releases/download/v2.2/Camisa-Vasco-amarela.zip) | [Como instalar a preta](LEIA-ME.md) |
| No lugar da Vintage V-Rock (Faded Black), do Jason | No lugar da camisa de flamingos e da de moedas | No lugar da Vintage V-Rock (Faded Black), do Jason |

A branca e a preta usam a mesma peça: fica só a última instalada.

## Instalar a branca ou a amarela

Precisa do ViceLine Studio (`wardrobe.exe`). A branca também precisa do Python.

1. Feche o jogo e o launcher.
2. Baixe o zip e extraia.
3. Abra o PowerShell na pasta extraída e rode, trocando os caminhos:

```powershell
powershell -ExecutionPolicy Bypass -File ".\Instalar Vasco.ps1" -Jogo "D:\GTA VI" -WardrobeExe "D:\ViceLineStudio\Editor\wardrobe.exe"
```

Só para a branca, antes do comando acima: `python -m pip install zopfli==0.4.3`

O instalador guarda uma cópia dos arquivos de antes.
