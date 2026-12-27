"""La carte du carnet : ciel.py <photo détourée> <sortie.png> garde les îles entières, retire ce que le bord de l'image coupe"""

import sys
import numpy as np
from PIL import Image
from scipy.ndimage import label

i = Image.open(sys.argv[1]).convert("RGBA")
a = np.array(i)
l, _ = label(a[..., 3] > 20)
for k in set(l[0]) | set(l[-1]) | set(l[:, 0]) | set(l[:, -1]):
    if k:
        a[l == k] = 0
i = Image.fromarray(a)
print(sys.argv[2], i.size, i.getbbox())
i.save(sys.argv[2], optimize=True)
