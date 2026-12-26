# Usage: lowercase-font.py in.ttf out.ttf  (run by lowercase-font.nix)
import sys
from fontTools.ttLib import TTFont

font = TTFont(sys.argv[1])

# Point every capital at the glyph of its lowercase letter
for table in font["cmap"].tables:
    if not table.isUnicode():
        continue
    for code in list(table.cmap):
        low = chr(code).lower()
        if len(low) == 1 and ord(low) != code and ord(low) in table.cmap:
            table.cmap[code] = table.cmap[ord(low)]

# Own family name, so only fuzzel picks it
names = {
    1: "JetBrainsMono Lowercase",
    2: "Regular",
    3: "JetBrainsMono Lowercase Regular",
    4: "JetBrainsMono Lowercase",
    6: "JetBrainsMonoLowercase-Regular",
}
table = font["name"]
table.names = [n for n in table.names if n.nameID not in (*names, 16, 17, 21, 22)]
for name_id, text in names.items():
    table.setName(text, name_id, 3, 1, 0x409)

font.save(sys.argv[2])
