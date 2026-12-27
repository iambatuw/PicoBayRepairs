"""A small, deterministic writer for hand-authored Roblox Part models.

All positions are in studs, Y up, front towards +Z. Rotations are local
degrees. Keeping the source in this coordinate space makes artist changes
and Studio measurements directly comparable. No asset uploads required.
"""
from math import cos, sin, radians, sqrt
from pathlib import Path
from xml.sax.saxutils import escape

EXPORT = Path(__file__).resolve().parents[2] / "src" / "bay"
MAT = {"paint": 272, "wood": 512, "glow": 288}
I = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
O = (0, 0, 0)


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def scale(a, s):
    return tuple(x * s for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return (y * w - z * v, z * u - x * w, x * v - y * u)


def unit(a):
    return scale(a, 1 / sqrt(dot(a, a)))


def mv(m, v):
    return tuple(dot(row, v) for row in m)


def mm(a, b):
    return tuple(tuple(dot(row, col) for col in zip(*b)) for row in a)


def rotation(degrees):
    if isinstance(degrees[0], tuple):
        return degrees
    x, y, z = map(radians, degrees)
    rx = ((1, 0, 0), (0, cos(x), -sin(x)), (0, sin(x), cos(x)))
    ry = ((cos(y), 0, sin(y)), (0, 1, 0), (-sin(y), 0, cos(y)))
    rz = ((cos(z), -sin(z), 0), (sin(z), cos(z), 0), (0, 0, 1))
    return mm(ry, mm(rx, rz))


def n(x):
    return f"{x:.6f}".rstrip("0").rstrip(".") if abs(x) >= 0.0000005 else "0"


def xyz(v):
    return "".join(f"<{k}>{n(x)}</{k}>" for k, x in zip("XYZ", v))


def color(hex_code):
    return 0xff000000 + int(hex_code, 16)


def rgb(hex_code):
    return "".join(f"<{k}>{n(int(hex_code[i:i+2],16) / 255)}</{k}>" for k, i in zip("RGB", (0, 2, 4)))


class Node:
    def __init__(self, name, kind="Model", fields=""):
        self.name = name
        self.kind = kind
        self.fields = fields
        self.children = []

    def child(self, child):
        self.children.append(child)
        return child

    def write(self, file, ids):
        i = next(ids)
        file.write(f'<Item class="{self.kind}" referent="RBX{i}"><Properties><string name="Name">{escape(self.name)}</string>{self.fields}</Properties>\n')
        for child in self.children:
            child.write(file, ids)
        file.write("</Item>\n")

    def export(self):
        EXPORT.mkdir(parents=True, exist_ok=True)
        target = EXPORT / (self.name + ".rbxmx")
        ids = iter(range(100_000))
        with target.open("w", encoding="utf-8", newline="\n") as file:
            file.write('<roblox version="4">\n')
            self.write(file, ids)
            file.write('</roblox>\n')
        print(f"{self.name:<12}{next(ids):>5} instances  {target.stat().st_size // 1024:>5} KiB")

    def sign(self, text, ink, font="FredokaOne", face=2, aspect=4, weight=400):
        """Typeset a local sign on the +Z face. No image or external font IDs."""
        surface = self.child(Node("Enamel", "SurfaceGui", (
            f'<token name="Face">{face}</token><token name="SizingMode">0</token>'
            f'<Vector2 name="CanvasSize"><X>{round(120 * aspect)}</X><Y>120</Y></Vector2>'
            '<float name="LightInfluence">0.15</float><float name="MaxDistance">90</float>'
            '<bool name="AlwaysOnTop">false</bool><bool name="Active">false</bool>'
        )))
        surface.child(Node("Lettering", "TextLabel", (
            '<UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2>'
            '<float name="BackgroundTransparency">1</float>'
            f'<Color3 name="TextColor3">{rgb(ink)}</Color3><string name="Text">{escape(text)}</string>'
            '<bool name="TextScaled">true</bool><bool name="AutoLocalize">false</bool>'
            f'<Font name="FontFace"><Family><url>rbxasset://fonts/families/{font}.json</url></Family>'
            f'<Weight>{weight}</Weight><Style>Normal</Style></Font>'
        )))
        return self

    def bulb(self, tint="ffde91", power=0.8, radius=8):
        self.child(Node("Warm light", "PointLight", (
            f'<Color3 name="Color">{rgb(tint)}</Color3><float name="Brightness">{power}</float>'
            f'<float name="Range">{radius}</float><bool name="Shadows">false</bool>'
        )))
        return self


class Group(Node):
    def __init__(self, name, pos=O, rot=I):
        super().__init__(name)
        self.pos, self.rot = pos, rot

    def world(self, pos):
        return add(self.pos, mv(self.rot, pos))

    def sub(self, name, pos=O, rot=O):
        return self.child(Group(name, self.world(pos), mm(self.rot, rotation(rot))))

    def box(self, name, pos, size, paint, rot=O, mat="paint", alpha=0, shadow=None, shape=1):
        assert min(size) >= 0.001 and max(size) < 2048, (name, size)
        cf = mm(self.rot, rotation(rot))
        matrix = "".join(f"<R{i}{j}>{n(cf[i][j])}</R{i}{j}>" for i in range(3) for j in range(3))
        if shadow is None:
            a, b, c = sorted(size)
            shadow = b * c >= 0.24 and alpha == 0 and mat != "glow"
        props = (
            f'<CoordinateFrame name="CFrame">{xyz(self.world(pos))}{matrix}</CoordinateFrame>'
            f'<Vector3 name="size">{xyz(size)}</Vector3>'
            f'<Color3uint8 name="Color3uint8">{color(paint)}</Color3uint8>'
            f'<token name="Material">{MAT[mat]}</token><token name="shape">{shape}</token>'
            '<bool name="Anchored">true</bool><bool name="CanCollide">false</bool>'
            '<bool name="CanTouch">false</bool><bool name="CanQuery">false</bool>'
            '<token name="TopSurface">0</token><token name="BottomSurface">0</token>'
            f'<bool name="CastShadow">{str(shadow).lower()}</bool>'
        )
        if alpha:
            props += f'<float name="Transparency">{alpha}</float>'
        return self.child(Node(name, "Part", props))

    def ball(self, name, pos, size, paint, rot=O, **kwargs):
        if isinstance(size, (float, int)):
            size = (size,) * 3
        if min(size) == max(size):
            return self.box(name, pos, size, paint, rot, shape=0, **kwargs)
        # Sphere meshes, unlike native balls, support nonuniform dimensions.
        part = self.box(name, pos, size, paint, rot, **kwargs)
        part.child(Node("Shape", "SpecialMesh", '<token name="MeshType">3</token>'))
        return part

    def disk(self, name, pos, radius, depth, paint, axis="y", rot=O, **kwargs):
        # Native Roblox cylinders extend along their local X axis.
        orient = {"x": O, "y": (0, 0, 90), "z": (0, -90, 0)}[axis]
        return self.box(name, pos, (depth, 2 * radius, 2 * radius), paint,
                        mm(rotation(rot), rotation(orient)), shape=2, **kwargs)

    def rod(self, name, a, b, radius, paint, rect=False, **kwargs):
        ray = add(b, scale(a, -1))
        x = unit(ray)
        up = (0, 1, 0) if abs(x[1]) < 0.99 else (0, 0, 1)
        z = unit(cross(x, up))
        y = cross(z, x)
        mat = tuple(zip(x, y, z))
        dims = radius if isinstance(radius, tuple) else (2 * radius, 2 * radius)
        return self.box(name, scale(add(a, b), 0.5), (sqrt(dot(ray, ray)), *dims),
                        paint, mat, shape=1 if rect else 2, **kwargs)

    def cable(self, name, points, radius, paint, **kwargs):
        for a, b in zip(points, points[1:]):
            self.rod(name, a, b, radius, paint, **kwargs)

    def tablet(self, name, pos, size, radius, paint, rot=O, **kwargs):
        """Rounded rectangle in XY. A 90 degree pitch lays it on a table."""
        g = self.sub(name, pos, rot)
        w, h, d = size
        assert min(w, h) >= radius * 2
        x, y = w / 2 - radius, h / 2 - radius
        if x > 0.001:
            g.box("Spine", O, (x * 2, h, d), paint, **kwargs)
        if y > 0.001:
            for side in (-1, 1) if x > 0.001 else (0,):
                g.box("Edge", (side * (x + radius / 2), 0, 0),
                      (radius if x > 0.001 else 2 * radius, y * 2, d), paint, **kwargs)
        for i in ((-1, 1) if x > 0.001 else (0,)):
            for j in ((-1, 1) if y > 0.001 else (0,)):
                g.disk("Corner", (i * x, j * y, 0), radius, d - 0.001, paint, "z", **kwargs)
        return g
