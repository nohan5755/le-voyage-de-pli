import sys
from PIL import Image

f = sys.argv[2:]
n = int(sys.argv[1].split(",")[1])
I = [Image.open(x).convert("RGB") for x in f]
w, h = I[0].size
c = Image.new("RGB", (w * n, h * ((len(I) + n - 1) // n)))
for i, m in enumerate(I):
    c.paste(m.resize((w, h)), (w * (i % n), h * (i // n)))
o, _ = sys.argv[1].split(",")
c.thumbnail((2000, 2000))
c.save(o, quality=90)
