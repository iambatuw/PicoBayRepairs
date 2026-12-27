"""A little working harbor seen through the open door and sash."""
from math import cos, sin, radians
from random import Random

from kit import Group, O
from props import (
    ALU, BEECH, BLUE, CREAM, FOAM, HONEY, ICE, INK, JADE, LEAF, LIME, MELON, MILK, MINT,
    OAK, PINK, POPPY, RUSSET, STEEL, SUN, TANGERINE, TEAL, VIOLET, WALNUT, plant,
)


def waterfront(h):
    g = h.sub("Boardwalk")
    g.box("Slip", (0, -.55, -7), (77, 1.011, 7.621), "C49978")
    for i in range(-3, 7):
        for j in range(2):
            g.box("Pavers", (i*4.87, -.06, -5.073-j*3.58),
                  (4.825, .12, 3.548), ("EAC5A1", "F8D7AD")[(i+j)%2], shadow=False)
    g.box("Curb", (0, -.061, -10.667), (74, .254, .414), "FFF2C8")
    g.box("Coast road", (0, -.664, -14.04), (78, .855, 6.397), "818A9F")
    for i in range(-3, 6):
        g.box("Paint", (i*6.58, -.23, -14.039), (3.25, .021, .21), CREAM, shadow=False)
    for i in range(6):
        g.box("Crosswalk", (11.22, -.23, -11.729-i*.933), (2.274, .021, .574), MILK, shadow=False)
    g.box("Quay", (0, -.857, -19.483), (100, 1.812, 4.482), "F3BF81")
    for z in (-17.37, -21.648):
        g.box("Edging", (0, .014, z), (100, .227, .314), CREAM)
    for i in range(-7, 6):
        x = i*5.01 + 2.127
        g.disk("Post", (x, 1.05, -21.138), .14, 2.091, TEAL)
        g.disk("Reflector", (x, 1.773, -21.138), .143, .159, CREAM)
        g.disk("Foot", (x, .126, -21.138), .248, .177, INK)
        g.ball("Cap", (x, 2.064, -21.138), .311, TEAL)
    for y in (.691, 1.937):
        g.disk("Rail", (-4.004, y, -21.138), .068, 64.3, TEAL, "x")
    for x in (-35.784, -11.481, 17.122):
        pier = g.sub("Fishing pier", (x, 0, -28.654))
        pier.box("Girders", (0, -.444, 0), (3.73, .403, 14.528), WALNUT)
        for i in range(13):
            pier.box("Plank", (0, -.126, -6.53+i*1.081), (4.235, .23, 1.035),
                     (HONEY, "CC8248", "E2A064")[i%3], mat="wood", shadow=False)
        for side in (-1, 1):
            for z in (-6.6, -.7, 5.258):
                pier.disk("Pile", (side*1.818, -.326, z), .275, 2.941, OAK)
                pier.disk("Band", (side*1.818, .944, z), .285, .296, MILK)
    # Dock lantern and opening-hours banner are beside, never across, the path.
    g.disk("Mast", (11.71, 4.296, -18.502), .106, 8.51, TEAL)
    g.disk("Mooring", (11.71, .375, -18.502), .223, .721, INK)
    g.disk("Spar", (12.759, 8.186, -18.502), .079, 2.63, TEAL, "x")
    g.box("Banner", (12.994, 6.299, -18.501), (1.83, 3.683, .067), POPPY)
    g.disk("Sun", (12.99, 6.91, -18.452), .551, .044, CREAM, "z")
    for i in range(3):
        g.box("Wave", (12.995, 6.317-i*.317, -18.46), (1.822, .177, .049), CREAM)


def sea(h):
    g = h.sub("Shallows")
    g.box("Open sea", (0, -2.821, -255.88), (897, 2.01, 490), "21A6C6", shadow=False)
    g.box("Turquoise band", (0, -1.847, -26.775), (201, .223, 17.599), "40D4CB", shadow=False)
    g.box("Deep water", (0, -1.839, -54.399), (254, .228, 37.683), "289FBE", shadow=False)
    rng = Random(455)
    for i in range(78):
        x, z = rng.uniform(-68, 34), rng.uniform(-92, -22)
        w = rng.uniform(1.12, 10.18)
        c = rng.choice(("7CE0DB", "24B8CA", "52C9D1", "B3F7E9", "FDFBDA", "91F7F7"))
        g.ball("Whitecap", (x, -1.692+i*.0005, z), (w, .091, rng.uniform(.211, .644)), c, shadow=False)
    for i in range(8):
        x = (-20.8, -34.6, -36.3, -14.5, -26.7, 3.4, 11.9, 7.6)[i]
        z = (-47, -38, -60, -39, -33, -39, -54, -27)[i]
        glint = h.sub("Glint", (x, -1.577, z))
        glint.box("Reflection", O, (1.788, .052, .183), FOAM, shadow=False, mat="glow")
        glint.box("Flash", (.382, 0, -.288), (.881, .038, .069), FOAM, shadow=False, mat="glow")


def trawler(h, pos, yaw, boat=POPPY):
    g = h.sub("Trawler", pos, (0, yaw, 0))
    g.box("Lower hull", (-.62, .31, 0), (7.91, 1.531, 3.33), INK)
    g.box("Hull", (-.477, .82, 0), (8.507, 1.442, 3.72), boat)
    g.ball("Prow", (3.642, .794, 0), (4.746, 1.518, 3.713), boat)
    g.box("Gunwale", (-.44, 1.537, 0), (8.645, .264, 3.827), MILK)
    g.ball("Bow", (3.658, 1.531, 0), (4.786, .292, 3.846), MILK)
    g.box("Wheelhouse", (.67, 2.948, 0), (3.371, 2.822, 2.923), CREAM)
    g.box("Cab roof", (.672, 4.402, 0), (3.983, .325, 3.384), boat)
    for x in (-.065, 1.374):
        g.box("Window", (x, 3.446, 1.476), (1.221, 1.167, .123), BLUE)
        g.box("Glaze", (x-.231, 3.495, 1.543), (.123, .923, .032), MINT, (0, 0, -19))
    g.box("Front window", (2.389, 3.45, 0), (.09, 1.141, 2.331), BLUE)
    g.disk("Horn", (.942, 4.736, 0), .195, .414, SUN)
    # A visible rescue ring and tire bumpers are readable from the desk.
    g.disk("Ring", (-.917, 2.424, 1.618), .55, .255, TANGERINE, "z")
    g.disk("Hole", (-.917, 2.424, 1.761), .295, .044, CREAM, "z")
    for x in (-3.62, -.628, 2.85):
        g.disk("Fender", (x, 1.091, 1.947), .518, .245, INK, "z")
        g.disk("Inset", (x, 1.091, 2.074), .296, .044, STEEL, "z")
    g.disk("Rig", (-2.768, 4.974, 0), .095, 6.874, ALU)
    g.rod("Line", (-2.783, 7.913, 0), (4.951, 1.573, 0), .036, CREAM)
    g.box("Pennant", (-3.727, 7.821, 0), (1.893, 1.049, .059), SUN)
    g.box("Stripe", (-3.488, 7.821, .035), (.225, 1.051, .031), POPPY)
    g.ball("Wake", (.576, .069, 1.484), (11.29, .153, 1.372), MINT, shadow=False)
    g.ball("Foam", (-1.157, .08, 1.907), (7.501, .11, .592), FOAM, shadow=False)


def sailboat(h, pos, yaw, tint):
    g = h.sub("Sailboat", pos, (0, yaw, 0))
    g.ball("Hull", (.052, .347, 0), (7.19, 1.27, 2.082), tint)
    g.box("Deck", (.032, .869, 0), (6.358, .384, 1.747), MILK)
    g.disk("Mast", (0, 4.478, 0), .07, 8.645, STEEL)
    # Wedges rise towards +Z in their local frame.
    g.box("Sail", (-1.508, 4.838, 0), (.09, 6.313, 2.758), MILK, (0, 90, 0), shape=3)
    g.box("Jib", (1.283, 3.778, 0), (.092, 5.478, 2.377), tint, (0, -90, 0), shape=3)
    g.box("Pennant", (.618, 8.499, 0), (1.136, .627, .04), POPPY)
    g.ball("Foam", (.952, .072, .942), (8.101, .105, .569), "E0FEF8", shadow=False)


def lighthouse(h):
    g = h.sub("Breakwater light", (-39.169, -1.759, -69.485))
    for i, (x, z, d, c) in enumerate(((-4.8, -1.7, 7.226, "559F98"), (3.66, -.891, 6.435, "468789"),
                                       (0, .905, 11.311, "6E8F98"), (-1.71, 3.638, 4.441, "648089"))):
        g.ball("Rock", (x, .082, z), (d, d*.393, d*.733), c, (0, 57*i, 0))
    g.disk("Foundation", (0, 1.215, 0), 3.684, 1.724, TEAL)
    for i in range(4):
        g.disk("Paint", (0, 3.421+i*2.696, 0), 2.651-.148*i, 2.724, (MILK, POPPY)[i%2])
    g.disk("Gallery", (0, 12.974, 0), 3.016, .477, INK)
    g.disk("Lamp", (0, 14.76, 0), 1.925, 3.272, "FFE792", mat="glow")
    for i in range(6):
        a = radians(60*i)
        g.disk("Strut", (1.903*cos(a), 14.681, 1.903*sin(a)), .103, 3.261, TEAL)
    g.disk("Eaves", (0, 16.364, 0), 2.611, .453, POPPY)
    g.ball("Cupola", (0, 16.311, 0), (4.528, 3.878, 4.528), POPPY)
    g.disk("Finial", (0, 18.424, 0), .114, 2.292, INK)
    g.ball("Cap", (0, 19.471, 0), .586, SUN)
    for i in (0, 2):
        g.box("Window", (0, 3.536+i*2.71, 2.656-.149*i), (.796, 1.335, .18), BLUE)
        g.disk("Arch", (0, 4.204+i*2.71, 2.656-.149*i), .399, .162, BLUE, "z")
    g.disk("Wake", (0, .026, 0), 7.912, .12, MINT, shadow=False)


def tree(parent, pos, s, seed=2):
    g = parent.sub("Coastal pine", pos)
    g.disk("Trunk", (0, s*2.09, 0), s*.331, 4.2*s, OAK)
    for i in range(3):
        t = g.sub("Bough", (0, s*(1.863+i*.452), 0), (0, 130*i+seed*31, 0))
        t.rod("Branch", (0, 0, 0), (1.567*s, 1.692*s, 0), .16*s, OAK)
        t.ball("Needles", (1.594*s, 2.525*s, 0), (4.376*s, 3.009*s, 3.448*s), ("2BA57B", LEAF, "80BF42")[i])
    g.ball("Crown", (0, 6.028*s, 0), (5.211*s, 3.687*s, 4.473*s), "6DC449")
    g.ball("Tips", (.592*s, 6.857*s, .196*s), (3.455*s, 2.75*s, 3.682*s), "96D34D")


def village(h):
    g = h.sub("Across the bay")
    rng = Random(9102)
    for i in range(12):
        x = -216 + i*33
        y = rng.uniform(18, 51)
        g.ball("Blue hills", (x, -1.915, -193+rng.uniform(-20, 10)), (95, y, 64), ("80C7CE", "82CAD3", "93CDCC")[i%3], shadow=False)
    for i in range(11):
        x = -156 + i*23
        g.ball("Headland", (x, -2.053, -137+rng.uniform(-10, 10)), (62, rng.uniform(12.4, 33), 51),
               ("62B4AA", "78C2A4", "71B7A4")[i%3], shadow=False)
    for i in range(2):
        c = ("499E91", "5BA98C")[i]
        g.ball("Peninsula", (-101+i*133, -2.291, -85.4-i*18), (99, 11.019, 28.461), c, shadow=False)
    for i in range(14):
        x = -95 + i*7.7 if i<6 else 15+(i-8)*7.2
        z = -79+rng.uniform(-4, 1) if i<6 else -99+rng.uniform(-4, 2)
        y = rng.uniform(5, 10)
        house = g.sub("Tile roofs", (x, 0, z), (0, rng.uniform(-13, 9), 0))
        house.box("House", (0, y/2, 0), (6.917, y, 6.643), rng.choice(("FFF2CA", "FEE5B4", "FFD0AA", "FDF7D5")))
        roof = rng.choice(("DF7C55", "E2695B", "4F8E9C", "487695"))
        for sign in (-1, 1):
            house.box("Tiles", (0, y+.558, 1.869*sign), (7.38, .452, 4.337), roof, (sign*19, 0, 0))
            house.box("Window", (1.567*sign, y-2.023, 3.361), (1.67, 2.108, .132), "508F9D")
        if i%4==0:
            tree(g, (x-3.446, .2, z+2.017), 1.453, i)
    for i in range(6):
        x = -135+i*49
        y = rng.uniform(19, 45)
        for j in range(3):
            g.ball("Cloud", (x+j*7.775, y+j%2*3, -167), (24, 6+(j%2)*7, 11), FOAM, shadow=False)
    # Long sight lines in portrait and close-up shots.
    g.box("Sky", (0, 155, -426), (1298, 334, 2), "A8EAF7", shadow=False)
    for x, z, k, c in ((-28, -19, 10.43, MELON), (25, -15, 12.55, BLUE)):
        house = h.sub("Neighbor", (x, 0, z))
        house.box("Wall", (0, k/2, 0), (12.71, k, 9), CREAM)
        for side in (-1, 1):
            house.box("Tile roof", (0, k+.838, 2.51*side), (13.42, .511, 5.73), c, (side*21, 0, 0))
            house.box("Shutters", (side*3.182, k-3.371, 4.516), (3.869, 3.784, .452), TEAL)
            house.box("Glass", (side*3.182, k-3.371, 4.745), (3.332, 3.215, .119), BLUE)
    tree(h, (15.213, .081, -19.114), 1.418, 1)
    tree(h, (-16.896, .021, -18.8), 1.292, 0)


def harbor():
    h = Group("Harbor")
    waterfront(h)
    sea(h)
    trawler(h, (-18.935, -1.65, -40.603), -14)
    trawler(h, (24.597, -1.65, -55.603), 154, TEAL)
    sailboat(h, (3.349, -1.653, -50.41), -16, MELON)
    sailboat(h, (-47.375, -1.654, -48.21), 147, SUN)
    lighthouse(h)
    village(h)
    return h
