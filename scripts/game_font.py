"""Rebuild the bundled display font with Python and fontTools."""
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

# Original outlines on a 100-unit cap grid, measured down from the cap line.
paths = {
    " ": "",
    "A": "M0 98L29 1 71 0 101 99 68 101 64 84 36 85 32 100Z M42 62L59 62 50 29Z",
    "B": "M2 100L0 2 47 0Q89 -1 89 27Q89 42 76 48Q94 53 94 72Q94 99 56 99Z M32 40H45Q58 40 58 32Q58 24 45 24H32Z M33 76H49Q62 76 62 67Q62 59 49 59H33Z",
    "C": "M96 35L65 40Q62 26 50 26Q33 26 33 51Q33 75 50 75Q63 75 66 59L97 65Q90 102 49 102Q0 102 0 51Q0 -1 50 -1Q89 -1 96 35Z",
    "D": "M2 100L0 1 44 0Q98 0 98 49Q98 99 47 99Z M33 73H43Q65 73 65 49Q65 26 43 26H32Z",
    "E": "M3 100L0 4 85 -1 84 26 32 28 33 39 70 38 70 60 33 61 34 74 87 73 87 100Z",
    "F": "M3 101L0 2 84 0 83 28 32 29 33 44 72 43 72 69 34 70 35 100Z",
    "G": "M96 30L66 37Q62 25 51 25Q33 25 33 51Q33 77 52 77Q66 77 68 65H50V45L98 44V58Q98 102 51 102Q0 102 0 51Q0 -1 51 -1Q86 -1 96 30Z",
    "H": "M2 100L0 1 32 0 33 36 61 35 62 0 94 2 93 100 61 100 61 63 33 64 34 99Z",
    "I": "M2 101L0 2 33 0 34 99Z",
    "J": "M0 62L29 58Q29 76 40 76Q50 76 50 63L49 1 82 0V64Q82 102 40 102Q0 102 0 62Z",
    "K": "M2 100L0 2 31 0 32 37 59 0 96 2 60 48 98 98 60 101 32 61 33 100Z",
    "L": "M2 100L0 1 33 0 34 72 80 70 81 99Z",
    "M": "M0 100L2 1 40 0 58 42 76 1 114 0 116 100 85 100 84 51 68 88 47 89 31 51 30 101Z",
    "N": "M2 100L0 2 32 0 65 50 64 1 95 0 96 99 65 101 32 52 33 99Z",
    "O": "M0 50Q0 -1 51 -1Q102 -1 102 50Q102 102 51 102Q0 102 0 50Z M33 50Q33 75 51 75Q69 75 69 50Q69 26 51 26Q33 26 33 50Z",
    "P": "M2 101L0 1 49 0Q93 0 93 37Q93 72 50 72H34V99Z M33 47H46Q61 47 61 36Q61 25 46 25H32Z",
    "Q": "M0 50Q0 -1 51 -1Q102 -1 102 50Q102 71 91 83L104 97 82 112 69 100Q60 102 51 102Q0 102 0 50Z M33 50Q33 75 51 75Q69 75 69 50Q69 26 51 26Q33 26 33 50Z",
    "R": "M2 101L0 2 49 0Q93 0 93 35Q93 57 71 64L98 96 62 102 38 69 33 69 34 99Z M33 44H47Q61 44 61 34Q61 25 47 25H32Z",
    "S": "M0 69L31 67Q32 78 47 78Q59 78 59 71Q59 66 37 62Q2 56 2 31Q2 -1 45 -1Q86 -1 90 30L60 33Q59 23 46 23Q34 23 34 29Q34 34 55 38Q92 44 92 69Q92 102 46 102Q3 102 0 69Z",
    "T": "M0 3L97 0 96 29 65 29 67 100 34 101 33 30 1 31Z",
    "U": "M0 2L33 0 34 57Q34 74 49 74Q64 74 64 57V0L97 1V58Q97 102 49 102Q1 102 1 58Z",
    "V": "M0 2L35 0 52 65 69 0 103 2 72 99 32 101Z",
    "W": "M0 2L33 0 42 57 56 9 83 8 96 57 106 0 138 2 115 100 81 101 69 58 57 99 22 101Z",
    "X": "M0 1L37 0 51 26 66 0 102 2 71 49 103 99 65 101 50 73 35 100 0 99 31 50Z",
    "Y": "M0 2L36 0 52 34 69 0 104 1 68 61 69 99 36 101 36 62Z",
    "Z": "M0 75L45 28 1 29 0 2 88 0 89 25 45 73 91 72 91 99 1 100Z",
    "0": "M0 50Q0 -1 46 -1Q92 -1 92 50Q92 102 46 102Q0 102 0 50Z M32 50Q32 76 46 76Q60 76 60 50Q60 24 46 24Q32 24 32 50Z",
    "1": "M0 20L30 1 58 0 60 99 27 101 26 35 8 45Z",
    "2": "M1 34Q4 -1 46 -1Q88 -1 88 31Q88 51 61 65L45 74 89 72 90 99 2 100 1 76Q12 60 39 45Q56 36 56 30Q56 23 46 23Q33 23 32 37Z",
    "3": "M0 67L31 66Q32 78 46 78Q58 78 58 69Q58 60 43 60H33V40H44Q56 40 56 31Q56 23 45 23Q34 23 33 33L3 30Q7 -1 46 -1Q88 -1 88 27Q88 42 74 48Q91 54 91 71Q91 102 45 102Q3 102 0 67Z",
    "4": "M0 55L29 0 61 1 34 52 53 52 54 29 84 28 84 51 94 51 94 77 84 77 85 99 53 101 53 78 1 79Z",
    "5": "M0 71L31 68Q34 78 46 78Q59 78 59 66Q59 54 46 54Q36 54 32 61L4 57 9 2 85 0 86 26 35 27 34 38Q44 32 57 32Q91 32 91 66Q91 102 46 102Q7 102 0 71Z",
    "6": "M89 26L60 31Q57 22 47 22Q32 22 32 43Q40 35 57 35Q91 35 91 66Q91 102 47 102Q0 102 0 52Q0 -1 48 -1Q83 -1 89 26Z M33 68Q33 79 47 79Q60 79 60 68Q60 57 47 57Q33 57 33 68Z",
    "7": "M0 3L89 0 90 26 54 101 18 98 56 29 1 31Z",
    "8": "M16 48Q3 41 3 27Q3 -1 46 -1Q89 -1 89 27Q89 41 76 48Q92 55 92 71Q92 102 46 102Q0 102 0 71Q0 55 16 48Z M34 31Q34 40 46 40Q58 40 58 31Q58 22 46 22Q34 22 34 31Z M32 69Q32 79 46 79Q60 79 60 69Q60 59 46 59Q32 59 32 69Z",
    "9": "M3 75L32 70Q35 79 45 79Q60 79 60 58Q52 66 35 66Q1 66 1 35Q1 -1 45 -1Q92 -1 92 49Q92 102 44 102Q9 102 3 75Z M59 33Q59 22 45 22Q32 22 32 33Q32 44 45 44Q59 44 59 33Z",
    "?": "M0 32Q3 -1 42 -1Q83 -1 83 28Q83 43 67 52Q54 59 54 66H26Q25 49 41 39Q52 32 52 29Q52 22 42 22Q31 22 30 35Z M25 74H55V100H25Z",
}

font = FontBuilder(1000, isTTF=True)
glyphs, metrics, cmap = {}, {}, {}
for char, path in {None: "", **paths}.items():
    name = f"uni{ord(char):04X}" if char else ".notdef"
    if char:
        cmap[ord(char)] = name
    pen = TTGlyphPen(None)
    width = 400
    margin = 0
    if path:
        parse_path(path, TransformPen(pen, (7, 0, 0, -7, 0, 700)))
        extent = max(x for x, y in pen.points)
        width = 728 if char.isdigit() else extent + 84
        margin = (width - extent) // 2
        pen.points = [(x + margin, y) for x, y in pen.points]
    glyphs[name] = pen.glyph()
    metrics[name] = (width, margin)

font.setupGlyphOrder(list(glyphs))
font.setupCharacterMap(cmap)
font.setupGlyf(glyphs)
font.setupHorizontalMetrics(metrics)
font.setupHorizontalHeader(ascent=850, descent=-150)
font.setupNameTable(dict(familyName="Plum Arcade", styleName="Regular",
                         fullName="Plum Arcade", psName="PlumArcade-Regular"))
font.setupOS2(sTypoAscender=850, sTypoDescender=-150, usWinAscent=850,
              usWinDescent=150, sCapHeight=700)
font.setupPost()
font.font["head"].created = font.font["head"].modified = 3800000000
font.font.recalcTimestamp = False
font.save(Path(__file__).resolve().parents[1] / "iosApp/tetris/PlumArcade.ttf")
