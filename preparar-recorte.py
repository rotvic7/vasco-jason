"""Stage the print-area change in the readable decoration table for this build."""
import shutil
import struct
import sys
import zlib
from pathlib import Path

import zopfli.zlib

# camisa: (nome da peca, posicao em data.rpf, tamanho, registro, id, campos)
PECAS = {
    "branca": ("Vintage V-Rock", 0x1AE87E80, 7981, 37860, 0x603CE4FC,
               {28: (1.03989, 1), 48: (3.414298, 1), 60: (-.009511, 0), 64: (-1.503317, 0)}),
    "preta": ("Faded Flamingos", 0x1AE8DE10, 7957, 7012, 0xC55DE1A2,
              {28: (1.934236, 1), 48: (1.934236, 1), 60: (.038, 0), 64: (-.738, 0)}),
}


def same_length_zlib(raw, LENGTH):
    for passes in (2, 4, 8, 15, 30, 60, 100):
        packed = zopfli.zlib.compress(raw, numiterations=passes)
        gap = LENGTH - len(packed)
        if gap == 0:
            return packed
        for count in range(16):
            bits = ([0, 1, 0] + [0] * 7) * count + [0, 0, 0]
            bits += [0] * (-len(bits) % 8)
            prefix = bytes(sum(bits[i+j] << j for j in range(8)) for i in range(0,len(bits),8))
            prefix += b"\0\0\xff\xff"
            if gap >= len(prefix) and (gap - len(prefix)) % 5 == 0:
                empty = b"\0\0\0\xff\xff" * ((gap - len(prefix)) // 5)
                return packed[:2] + empty + prefix + packed[2:]
    raise ValueError("O registro recomprimido não cabe no espaço original.")


def stage(source, target, camisa):
    PECA, OFFSET, LENGTH, RECORD, ID, FIELDS = PECAS[camisa]
    with source.open("rb") as src:
        src.seek(OFFSET)
        block = src.read(LENGTH)
        original = zlib.decompress(block)
        if len(original) != 65536 or struct.unpack_from("<I", original, RECORD)[0] != ID:
            raise ValueError(f"Registro da {PECA} incompatível.")
        revised = bytearray(original)
        for field,(before,after) in FIELDS.items():
            p=RECORD+field
            current=struct.unpack_from("<f",original,p)[0]
            if abs(current-before)>1e-5 and abs(current-after)>1e-5:
                raise ValueError(f"Recorte incompatível no campo {field}.")
            struct.pack_into("<f",revised,p,after)
        result=block if revised==original else same_length_zlib(bytes(revised), LENGTH)
        reader=zlib.decompressobj()
        if len(result)!=LENGTH or reader.decompress(result)!=revised or not reader.eof or reader.unused_data:
            raise ValueError("Falha ao verificar o registro preparado.")
        src.seek(0)
        with target.open("xb") as dst:
            shutil.copyfileobj(src,dst,1024*1024)
    with target.open("r+b") as dst:
        dst.seek(OFFSET)
        dst.write(result)
    print(f"Recorte da {PECA} preparado e verificado.")


if __name__=="__main__":
    if len(sys.argv)!=4 or sys.argv[3] not in PECAS:
        raise SystemExit("Uso: python preparar-recorte.py data.rpf arquivo-saida.rpf preta|branca")
    stage(Path(sys.argv[1]),Path(sys.argv[2]),sys.argv[3])
