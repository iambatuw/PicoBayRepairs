"""Build the Pico Bay travel diorama. Run python art/bay/island.py at the project root."""
from math import cos, radians, sin
from random import Random

from harbor import sailboat, swell, trawler, tree
from kit import Group, O
from props import (
    BEECH, BLUE, CREAM, FOAM, HONEY, ICE, INK, JADE, LEAF, LIME, MELON, MILK,
    MINT, OAK, PINK, POPPY, RUSSET, STEEL, SUN, TEAL, VIOLET, WALNUT,
)


def water(h):
    rng = Random(1508)
    g = h.sub("Channel")
    g.box("Deep water", (0, -1, 0), (450, 2, 450), "105679", mat="ice", shadow=False)
    # Slanted underwater shelves break up the contours around the two coves.
    for i, (x, z, w, d, yaw, tint) in enumerate((
        (3, -3, 106, 68, 9, "108CB6"), (-7, 3, 91, 57, -14, "139DC1"),
        (12, 0, 76, 45, 25, "1CB2C5"), (-13, 3, 57, 43, 13, "17B9C6"),
        (-14, 7, 42, 32, 16, "29CAC8"), (11, -2, 51, 36, -10, "28CEC7"),
        (17, 3, 31, 25, 17, "4EDCCD"), (-9, 3, 45, 32, 5, "55DECC"),
        (-11, 8, 28, 20, -8, "7DE8D3"), (19, 2, 20, 19, 0, "76E6CF"),
    )):
        g.ball("Reef", (x, .022+i*.016, z), (w, .035, d), tint, (0, yaw, 0), alpha=.72, shadow=False)
    g.box("Water skin", (0, .193, 0), (400, .054, 400), "15829B", mat="foil", alpha=.68, shadow=False)
    for i in range(111):
        x, z = rng.uniform(-51, 51), rng.uniform(-43, 29)
        if abs(x) < 22 and -12 < z < 10:
            continue
        g.ball("Ripples", (x, .24+i*.0006, z), (rng.uniform(.51, 4.4), .05, rng.uniform(.075, .26)),
               rng.choice(("5CD4E1", "87ECE5", "C8F8E5", "46C1D6")), (0, rng.uniform(-12, 8), 0), alpha=.33, shadow=False)
    for x, z, yaw, size in (
        (-11, 17.6, 177, .95), (-17, 15.7, 146, .76), (-3.9, 15.1, 215, .62),
        (1.4, 13.2, 183, .75), (18.4, 10.9, 202, .79), (25, 7.4, 226, .92),
        (-27, 6.6, 131, .96), (-30.5, -1, 90, .86), (29, 1.2, 250, .88),
        (-20, 21, 164, 1.22), (-7, 24, 184, 1.38), (5, 21, 177, .95),
        (19, 22, 196, 1.14), (29, 13, 203, .93), (-32, 12, 161, .99),
        (-31, -13, 24, 1.22), (23, -17, -20, .87), (10, -21, -13, 1.35),
    ):
        swell(h, x, .335, z, yaw, size)
    for x, z in ((-28, 11), (-33, -6), (24, 16), (8, 23), (-15, 18), (34, -13), (17, -23)):
        g = h.sub("Glint", (x, .38, z))
        for i in (0, 1):
            g.box("Sun", (0, 0, 0), (1.05, .09, .13), MILK, (0, i*90, 0), mat="glow")
        g.ball("Streak", (.7, 0, .5), (1.5, .06, .14), ICE, shadow=False)
    for x, z, y, s in ((-34, -22, 6, 1), (34, -17, 9, .83), (-13, -36, 6, .7),
                       (15, -32, 5, .86), (38, 6, 5, .7), (-39, 4, 4, .58)):
        g = h.sub("Cloud", (x, y, z))
        for i, d in enumerate((4, 6, 5, 3)):
            g.ball("Puff", ((i-1.5)*2.61*s, d*.19*s, 0), ((d+1)*s, d*.76*s, d*s),
                   FOAM, shadow=False)
    for x, z, y in ((-9, -14, 12), (-12, -12, 10), (26, 6, 6)):
        gull = h.sub("Gull", (x, y, z), (0, 15, 0))
        for sign in (-1, 1):
            gull.ball("Wing", (sign*.65, .19, 0), (1.53, .22, .44), FOAM, (0, 0, sign*17))


def coast(h):
    g = h.sub("Headland")
    # The northern ridge runs into two round coves on the waterfront.
    for i, (y, w, d, depth, c, mat) in enumerate((
        (.31, 55, 28, .11, "B4F9E7", "paint"), (.56, 54, 27, .65, "ECC27F", "sand"),
        (.93, 53, 26, .5, "FFE1A1", "sand"), (1.41, 51, 24, .74, "C6865B", "slate"),
        (1.91, 51.5, 24.5, .33, "92CF55", "grass"),
    )):
        g.tablet("Terrace", (0, y, -2), (w, d, depth), d*.435, c, (90, 0, 0), mat=mat)
        g.disk("Cove", (-10, y+.02, 6.1), d*.376, depth, c, mat=mat)
    g.disk("Green", (0, 1.15, -10), 7.44, 2, "70BE5F", mat="grass")
    rng = Random(773)
    for x, z, r in ((-24, 4, 2), (-19, 10, 1.7), (-21, 8, 1.12), (22, 7, 1.84),
                    (19, 9, 1.29), (-6, -15, 2), (7, -14, 2.4), (24, 6, 1.05),
                    (-15, 14.6, .91), (-4, 14.3, .79), (2, 10.9, .84), (27, -2, 1.41)):
        g.ball("Wash", (x, .346, z), (3.49*r, .14, 2.5*r), ICE, shadow=False)
        g.ball("Sea rock", (x, .74, z), (2*r, 1.32*r, 1.6*r), "637E88", (8, rng.randrange(90), 13))
        g.ball("Weathered stone", (x-.74*r, .69, z+.46*r), r*1.23, "8DA9A3", mat="slate")
        g.ball("Shingle", (x+.77*r, .51, z+.44*r), r*.86, "517785", mat="slate")
    # Scalloped beaches taper into the water between the outcrops.
    for x, z, w, d, yaw in ((-12, 14, 9, 5, -19), (-8, 14, 8, 5, 11), (0, 10, 9, 4, 4),
                             (17, 9, 8, 4, 24), (-25, 2, 5, 9, -25), (25, 2, 5, 10, 22)):
        g.ball("Swash", (x, .32, z), (w+.92, .16, d+.87), "D4FFF0", (0, yaw, 0), shadow=False)
        g.ball("Beach", (x, .32, z), (w, 1.66, d), "FDD392", (0, yaw, 0))
    g.tablet("Promenade", (0, 2.13, .78), (45, 6.6, .09), 3.25, "FFD898", (90, 0, 0))
    g.tablet("Coast road", (0, 2.2, .78), (42, 4.3, .1), 2.15, "71879B", (90, 0, 0))
    for x in range(-18, 19, 3):
        if x:
            g.box("Dash", (x, 2.26, .78), (1.32, .037, .14), CREAM, shadow=False)
    for j in range(6):
        g.box("Crossing", (0, 2.27, -.92+j*.68), (2.23, .042, .39), MILK, shadow=False)
    for x, z, w, d in ((0, -4.6, 3, 7), (-14.8, -4.4, 3, 6), (15, -4.7, 4, 7),
                       (-9, 8.65, 11, 10), (9.5, 6.5, 4, 6), (0, 6.8, 3, 7)):
        g.box("Footpath", (x, 2.12, z), (w, .094, d), "FFD898")
    for i, (x, z, s) in enumerate(((-21.6, -4.5, .88), (-8.5, -8.5, .99), (-6.5, -6, .73),
                                   (7, -7.5, .98), (21.7, -7, .94), (22.4, -3.8, .63),
                                   (-19, 4.7, .83), (18, 4.9, .77), (4, 6.5, .47))):
        tree(g, (x, 2, z), s, i)
    for i, (x, z) in enumerate(((-20, -2), (-10, -3), (-16, 7), (-16, 10), (-2.7, 6), (-4, -4),
                               (4, -4), (10, -3), (20, -2), (15, 6), (2.7, 8), (-5.1, 13.55))):
        for j, r in enumerate((1, 1.45, .85)):
            g.ball("Hedge", (x+j-1, 2.34, z), (1.73, r*1.46, 1.59), (LEAF, "5CBD52", LIME)[j])
            g.ball("Blossom", (x+j-1, 2.39+r*.58, z+.48), .46, (MILK, SUN, MELON, PINK)[(i+j)%4])


def beacon(h):
    g = h.sub("Pico Point", (0, 2.15, -10.25))
    for y, r, d, c in ((.36, 3.25, .83, TEAL), (.84, 2.69, .38, INK),
                       (10.92, 3, .44, INK), (11.18, 2.86, .14, MILK),
                       (13.85, 2.24, .37, POPPY), (15.61, .12, 1.41, INK)):
        g.disk("Trim", (0, y, 0), r, d, c)
    for i in range(4):
        g.disk("Stripe", (0, 2.22+i*2.45, 0), 2.54-i*.197, 2.46, (MILK, POPPY)[i%2])
    for i, a in enumerate((0, 34, -23, 4)):
        p = g.sub("Porthole", (0, 2.17+i*2.45, 0), (0, a, 0))
        p.disk("Frame", (0, 0, 2.5-i*.197), .57, .21, INK, "z")
        p.disk("Glass", (0, 0, 2.62-i*.197), .37, .09, MINT, "z")
        if i == 0:
            p.box("Door", (0, -.64, 2.52), (1.13, 1.29, .2), INK)
    g.disk("Lantern", (0, 12.44, 0), 1.73, 2.56, "FFDE71", mat="glow")
    for i in range(10):
        a = radians(i*36)
        g.disk("Strut", (1.74*cos(a), 12.44, 1.74*sin(a)), .108, 2.54, TEAL)
        g.disk("Rail", (2.7*cos(a), 11.73, 2.7*sin(a)), .066, 1, INK)
        b = a+radians(36)
        g.rod("Rim", (2.7*cos(a), 12.19, 2.7*sin(a)), (2.7*cos(b), 12.19, 2.7*sin(b)), .08, INK)
    g.ball("Cupola", (0, 13.98, 0), (4.13, 2.64, 4.13), POPPY)
    g.ball("Finial", (0, 16.27, 0), .54, SUN)
    g.box("Signal", (1.05, 15.77, 0), (2.16, .78, .09), SUN)
    h.ball("Lens", (0, 14.67, -8.45), .65, MILK, mat="glow").bulb("FFE18F", 1.2, 5)


def pin(h, group, key, height):
    x, y, z = group.world((0, height, 0))
    h.box(key, (x-h.pos[0], y, z), (.1, .1, .1), FOAM, alpha=1)


def awning(g, y, z, tint, n):
    for i in range(n):
        x = i-n//2
        c = (tint, MILK)[i%2]
        g.box("Canvas", (x, y, z), (1, .18, 1.48), c, (20, 0, 0))
        g.disk("Scallop", (x, y-.28, z+.67), .5, .17, c, "z")


def window(g, x, z, w=2.24):
    g.box("Trim", (x, 2.19, z), (w+.3, 2.71, .15), MILK)
    g.box("Glazing", (x, 2.19, z+.08), (w, 2.39, .15), BLUE)
    g.box("Reflection", (x-.26, 2.21, z+.16), (.29, 2.21, .05), JADE, (0, 0, -21))
    g.box("Mullion", (x, 2.19, z+.17), (.11, 2.37, .13), MILK)
    g.box("Sill", (x, .91, z+.15), (w+.51, .23, .47), TEAL)


def village(h):
    g = h.sub("Cottage", (-15, 2.09, -6.3), (0, 12, 0))
    pin(h, g, "home", 8.2)
    g.box("Clapboard", (0, 2.26, 0), (8.52, 4.5, 6.41), "FFE29D")
    g.box("Plinth", (0, .2, 0), (8.78, .4, 6.65), "DB8B50")
    for sign in (-1, 1):
        g.box("Gable", (sign*2.13, 5.66, 0), (6.4, 2.36, 4.26), CREAM,
              (0, -sign*90, 0), shape=3)
        g.box("Tiles", (sign*2.39, 5.69, 0), (5.65, .47, 7.63), TEAL, (0, 0, -sign*29))
        for i in range(5):
            g.box("Seam", (sign*2.49, 5.92, i*1.57-3.14), (5.58, .11, .14), JADE,
                  (0, 0, -sign*29))
        g.box("Fascia", (sign*2.39, 5.69, 3.84), (5.7, .5, .14), MILK, (0, 0, -sign*29))
        window(g, sign*2.69, 3.24, 1.83)
    g.disk("Ridge", (0, 7.06, 0), .33, 7.84, JADE, "z")
    g.box("Chimney", (-2.84, 6.56, -1.41), (1.17, 2.88, 1.09), MELON)
    g.box("Cap", (-2.84, 8.04, -1.41), (1.5, .42, 1.37), RUSSET)
    g.disk("Attic", (0, 5.24, 3.26), .71, .19, TEAL, "z")
    g.disk("Glass", (0, 5.24, 3.38), .49, .1, MINT, "z")
    g.box("Door", (0, 1.73, 3.31), (1.74, 3.4, .28), POPPY)
    g.box("Step", (0, .18, 3.93), (2.35, .36, 1.15), MILK)
    g.ball("Knob", (.51, 1.57, 3.51), .29, SUN)
    g.disk("Roundel", (0, 2.48, 3.47), .48, .15, MILK, "z")
    for side in (-1, 1):
        g.box("Fence", (side*3.44, .69, 4.52), (3.85, .29, .15), MILK)
        for j in range(6):
            g.box("Picket", (side*(1.73+j*.68), .76, 4.52), (.35, 1.46, .19), MILK)
    g = h.sub("Pico Bay Repairs", (14.79, 2.1, -6.38), (0, -12, 0))
    pin(h, g, "shop", 8)
    g.box("Facade", (0, 2.66, 0), (10.5, 5.31, 6.9), MELON)
    g.box("Skirt", (0, .35, 0), (10.7, .71, 7.09), TEAL)
    for x in (-3.05, 3.05):
        window(g, x, 3.5, 3)
    g.box("Door", (0, 1.89, 3.58), (1.94, 3.75, .3), TEAL)
    g.box("Glass", (0, 2.21, 3.76), (1.53, 2.57, .13), MINT)
    g.box("Push bar", (0, 1.59, 3.87), (1.7, .15, .13), MILK)
    awning(g, 4.09, 4.01, POPPY, 11)
    g.tablet("Cornice", (0, 5.32, 0), (11.35, 7.83, .5), .75, MILK, (90, 0, 0))
    g.tablet("Terracotta", (0, 5.73, 0), (11.31, 7.78, .47), .72, POPPY, (90, 0, 0))
    g.tablet("Sign", (0, 6.33, 3.37), (7.17, 2.29, .46), .71, TEAL, (-14, 0, 0))
    g.box("Letterboard", (0, 6.42, 3.62), (5.97, 1.72, .11), TEAL,
          (-14, 0, 0)).sign("Pico Bay", MILK, aspect=3.5)
    for x in (-3.89, 3.89):
        g.box("Skylight", (x, 6.07, -.87), (1.66, .27, 3.26), INK)
        for j in range(3):
            g.box("Pane", (x, 6.25, j-1.87), (1.35, .15, .81), MINT)


def market(h):
    g = h.sub("Supply market", (-9.44, 2.18, 9.66), (0, 14, 0))
    pin(h, g, "supplies", 5.98)
    for x in (-4.16, 4.16):
        for z in (-2, 2):
            g.disk("Pole", (x, 1.98, z), .15, 4.1, RUSSET)
    g.box("Stall", (0, .81, 2.03), (8.54, 1.62, 1.74), JADE)
    g.box("Counter", (0, 1.67, 2.03), (8.83, .23, 2), CREAM)
    g.box("Back", (0, 1.69, -2), (8.51, 3.32, .19), TEAL)
    for i, c in enumerate((MELON, BLUE, LIME, VIOLET, POPPY, MINT)):
        x = (i-2.5)*1.32
        g.box("Bin", (x, 2.03, 2.4), (1.21, .59, 1.03), c)
        g.box("Packets", (x, 2.53, 2.42), (.71, .72, .38), MILK, (13, 0, 0))
    for i in range(9):
        for sign in (-1, 1):
            g.box("Canopy", (i-4, 4.58, sign*1.14), (1, .17, 2.69), (SUN, MILK)[i%2],
                  (sign*28, 0, 0))
    awning(g, 3.77, 2.87, SUN, 9)
    for x, y, z in ((-4.95, .72, 1.54), (-4.25, .68, 2.98), (-4.65, 2.04, 2.38), (3.61, .72, 3.92)):
        g.box("Parcel", (x, y, z), (1.48, 1.33, 1.39), HONEY)
        g.box("Tape", (x, y, z), (.34, 1.35, 1.44), CREAM)


def cargo(g):
    # The jib reaches the trawler's open stern but leaves its rolling mast clear.
    jib = g.sub("Parcel hoist", (4.78, .03, 2.78), (0, -15, 0))
    jib.disk("Turntable", (0, .19, 0), .68, .38, INK)
    jib.disk("Pedestal", (0, 1.39, 0), .38, 2.53, SUN)
    for y in (.68, 1.07):
        jib.disk("Band", (0, y, 0), .39, .18, INK)
    jib.rod("Boom", (-.33, 2.17, 0), (3.51, 4.34, 0), (.41, .54), SUN, rect=True)
    jib.rod("Strut", (.12, 1.09, 0), (2.29, 3.63, 0), .15, TEAL)
    jib.disk("Winch", (0, 2.43, 0), .51, .86, INK, "z")
    jib.disk("Drum", (0, 2.43, .46), .32, .1, MELON, "z")
    jib.disk("Pulley", (3.43, 4.31, 0), .37, .66, TEAL, "z")
    jib.disk("Hub", (3.43, 4.31, .35), .17, .1, CREAM, "z")
    jib.disk("Line", (3.43, 3.58, 0), .066, 1.53, INK)
    jib.box("Parcel", (3.43, 1.59, 0), (1.61, 1.29, 1.22), HONEY)
    for x in (2.91, 3.95):
        jib.rod("Sling", (x, 2.25, 0), (3.43, 2.91, 0), .065, INK)
        jib.box("Packing strap", (x, 1.59, 0), (.15, 1.33, 1.25), TEAL)
    jib.box("Shipping label", (3.43, 1.69, .63), (.57, .42, .05), MILK)

    cart = g.sub("Trade-ins", (-2.81, .03, 5.09), (0, 11, 0))
    for x in (-.94, .94):
        cart.disk("Roller", (x, .26, 0), .26, 1.47, INK, "z")
        cart.disk("Hub", (x, .26, .74), .12, .05, MILK, "z")
    cart.box("Dolly", (0, .55, 0), (2.97, .23, 1.66), POPPY)
    cart.box("Tote", (0, .98, 0), (2.63, .67, 1.38), TEAL)
    cart.box("Lip", (0, 1.29, 0), (2.73, .14, 1.48), JADE)
    for x, color in ((-.82, MELON), (0, MINT), (.82, SUN)):
        cart.box("Case", (x, 1.74, 0), (.73, 1.26, .22), INK, (-21, 0, 0))
        cart.box("Display", (x, 1.81, .13), (.56, .88, .08), color, (-21, 0, 0))
    for z in (-.61, .61):
        cart.rod("Handle", (-1.37, .54, z), (-1.78, 1.87, z), .082, TEAL)
    cart.disk("Grip", (-1.78, 1.87, 0), .12, 1.35, INK, "z")


def under_sail(h, pos, yaw, tint, open_water=False):
    sailboat(h, pos, yaw, tint)
    # Foam stays on the surface as the hull rocks above it.
    g = h.sub("Stern wake", (pos[0], .38, pos[2]), (0, yaw, 0))
    foam = [(-3.9, 1.12, 3.25)]
    if open_water:
        foam.extend([(-6.71, 1.93, 1.81), (-8.56, 2.54, .94)])
    for side in (-1, 1):
        for i, (x, z, size) in enumerate(foam):
            g.ball("Wake", (x, 0, side*z), (size, .062, .25-i*.04), ICE,
                   (0, 16*side, 0), shadow=False)
    g.ball("Churn", (-4.45, .01, .12), (3.13, .06, .39), "9DF3E4", shadow=False)
    if open_water:
        g.ball("Bubble", (-6.54, 0, .34), (.57, .07, .24), MILK, shadow=False)


def pier(h):
    g = h.sub("Old pier", (9.31, 2.17, 12.46))
    g.box("Joists", (0, -.56, 0), (10.81, .56, 12.42), WALNUT)
    for j in range(13):
        g.box("Board", (0, -.12, j-6), (11.29, .29, .967), (HONEY, "F6AA61", "E38947")[j%3])
    for s in (-5.33, 5.33):
        for z in (-3.26, 1.5, 6):
            g.disk("Pile", (s, -.64, z), .35, 3.31, OAK)
            g.disk("Paint", (s, .77, z), .37, .35, MILK)
    pin(h, g, "resale", 6.5)
    g.box("Booth", (0, 1.96, -1), (7.14, 3.92, 4.71), "6F85C1")
    for x in (-3.31, 3.31):
        g.box("Corner", (x, 2.1, 1.46), (.33, 4.2, .38), MILK)
    g.box("Hatch", (0, 2.53, 1.49), (5.73, 2.19, .22), INK)
    g.box("Shelf", (0, 1.51, 1.92), (6.24, .29, 1.29), BEECH)
    for i, c in enumerate((MELON, MILK, MINT, SUN, VIOLET)):
        g.box("Phone", (i-2, 2.16, 2), (.66, 1.12, .19), c, (17, 0, 0))
        g.box("Screen", (i-2, 2.2, 2.12), (.48, .74, .08), BLUE, (17, 0, 0))
    for j, (w, d, c) in enumerate(((8.32, 6.15, INK), (8.44, 6.21, MILK), (7.6, 5.38, VIOLET),
                                   (6.8, 4.45, "584F95"))):
        g.box("Eaves", (0, 3.93+j*.32, -1), (w, .34, d), c)
    g.disk("Life preserver", (0, 5, 1.7), 1.15, .53, POPPY, "z")
    for a in range(0, 360, 90):
        g.box("Binding", (.91*sin(radians(a)), 5+.91*cos(radians(a)), 1.72), (.39, .5, .59),
              MILK, (0, 0, -a))
    g.disk("Center", (0, 5, 2.02), .62, .08, INK, "z")
    g.disk("Mast", (3.22, 5.42, -2), .12, 3.24, MILK)
    g.box("Flag", (4.25, 6.55, -2), (2, 1.05, .1), MELON)
    g.box("Stripe", (4.25, 6.55, -2), (2, .23, .15), MILK)
    for x in (-4.57, 4.57):
        g.disk("Post", (x, 1.88, 4.1), .09, 3.76, TEAL)
        g.ball("Cap", (x, 3.83, 4.1), .34, SUN)
    g.cable("String", [(-4.57, 3.8, 4.1), (0, 3.18, 4.1), (4.57, 3.8, 4.1)], .045, INK)
    for i in range(-4, 5):
        g.box("Bunting", (i, 2.91+abs(i)*.136, 4.1), (.53, .53, .09),
              (MELON, MILK, SUN, MINT)[i%4], (0, 0, 45))
    for x in (-3.8, 3.8):
        g.disk("Fender", (x, -.48, 6.61), .61, .24, INK, "z")
        g.disk("Inset", (x, -.48, 6.74), .32, .05, STEEL, "z")
    cargo(g)
    trawler(h, (21.19, .27, 15.85), -16)
    under_sail(h, (-24.26, .24, 16.66), 22, SUN, open_water=True)
    under_sail(h, (30.13, .24, -7.2), -25, MELON)


def van(h, x, z, yaw, color):
    g = h.sub("Delivery van", (x, 2.28, z), (0, yaw, 0))
    g.box("Body", (0, .79, 0), (4.32, .95, 1.84), color)
    g.box("Cab", (-.37, 1.57, 0), (3.37, 1.15, 1.81), MILK)
    g.box("Roof", (-.35, 2.19, 0), (3.58, .22, 1.9), color)
    g.box("Windshield", (1.32, 1.66, 0), (.12, .76, 1.68), BLUE)
    for sign in (-1, 1):
        g.box("Window", (.71, 1.68, sign*.91), (.98, .75, .09), BLUE)
        g.disk("Seal", (-.96, 1.63, sign*.91), .4, .09, color, "z")
        g.box("Headlamp", (2.16, .9, sign*.62), (.12, .31, .42), SUN, mat="glow")
        for k in (-1, 1):
            g.disk("Tire", (1.35*k, .44, sign*.86), .47, .32, INK, "z")
            g.disk("Hub", (1.35*k, .44, sign*1.05), .23, .09, MILK, "z")


def island():
    h = Group("Island", (640, 0, 0))
    water(h)
    coast(h)
    for x, z in ((-17.67, 3.51), (-2.96, -1.92), (2.86, 3.38), (18.83, 3.5)):
        g = h.sub("Street light", (x, 2.16, z))
        g.disk("Foot", (0, .32, 0), .24, .66, INK)
        g.disk("Pole", (0, 1.72, 0), .104, 3.44, TEAL)
        g.ball("Lantern", (0, 3.57, 0), .72, "FFE69B", mat="glow")
        g.disk("Shade", (0, 3.83, 0), .42, .15, TEAL)
    g = h.sub("Lookout", (0, 2.2, 8.6))
    for x in (-1.56, 1.56):
        g.box("Leg", (x, .39, 0), (.26, .77, .73), INK)
    for z in (-.32, .12, .56):
        g.box("Slat", (0, .79, z), (3.97, .19, .39), OAK)
    g.box("Backrest", (0, 1.37, -.47), (3.98, .98, .18), HONEY, (-9, 0, 0))
    beacon(h)
    village(h)
    market(h)
    pier(h)
    van(h, -6.5, 1.72, 0, MELON)
    van(h, 7, -.16, 180, SUN)
    return h


if __name__ == "__main__":
    island().export()
