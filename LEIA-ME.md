# Camisa preta do Vasco para o Jason

![Camisa preta do Vasco, frente e costas](camisa.png)

Entra no lugar da camisa Vintage V-Rock, a preta desbotada, no guarda-roupa do Jason.

Baixe [Vasco-Jason-preta-v2.1.zip](https://github.com/rotvic7/vasco-jason/releases/download/v2.1/Vasco-Jason-preta-v2.1.zip).

No outro computador, feche o jogo e o launcher. Tenha o Python e o ViceLine Studio (`wardrobe.exe`). Abra o PowerShell nesta pasta e rode, trocando os caminhos:

```powershell
python -m pip install zopfli==0.4.3
$jogo = 'D:\GTA VI'
$editor = 'D:\ViceLineStudio\Editor\wardrobe.exe'
& '.\Instalar Vasco.ps1' -Jogo $jogo -WardrobeExe $editor
```
