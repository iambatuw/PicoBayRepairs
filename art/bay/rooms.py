"""Architecture and furnished interiors for the studio and store."""
from math import cos, radians, sin
from random import Random

from kit import Group, O
from props import (
    ALU, BEECH, BLUE, CREAM, FOAM, HONEY, ICE, INK, JADE, LEAF, LIME, MELON, MILK, MINT,
    OAK, PINK, POPPY, RUSSET, STEEL, SUN, TANGERINE, TEAL, VIOLET, WALNUT,
    books, device, mug, open_mail, pencil_cup, plant, postage, speakers,
    task_lamp, tool, wall_clock,
)


def roof(room, shop):
    """The eaves and attic enter the shot when the player rotates the phone."""
    g = room.sub("Attic", (0, 12.49, -3.69))
    tile = TEAL if shop else "D6473D"
    edge = JADE if shop else "FD7950"
    for side in (-1, 1):
        # Two opposed triangular wall halves. The gable has no back slope,
        # so sunlight continues to reach the set through the open ceiling.
        g.box("Gable", (5.49*side, 1.83, 0), (.56, 3.68, 11.01), CREAM,
              (0, -90*side, 0), shape=3, shadow=False)
        g.box("Rafter", (5.529*side, 1.924, .046), (11.993, .425, 1.96),
              tile, (0, 0, -18.43*side), shadow=False)
        g.box("Eaves", (5.529*side, 1.998, 1.045), (12.061, .216, .164),
              edge, (0, 0, -18.43*side), shadow=False)
        g.box("Soffit", (5.508*side, 1.659, .542), (11.68, .151, .451),
              OAK, (0, 0, -18.43*side), shadow=False)
        for i in range(9):
            x = i*1.214+.742
            g.disk("Pantile", (x*side, 3.62-x/3, 1.073), .193, .273,
                   tile, "z", shadow=False)
        for x in (2.674, 5.444, 8.237):
            g.box("Brace", (x*side, 1.739-x/6, .381), (.137, 3.411-x/3, .136),
                  BEECH, shadow=False)
    g.box("Molding", (0, -.139, .232), (22.327, .246, .52), OAK, shadow=False)
    g.disk("Vent rim", (0, 1.382, .358), 1.351, .268, TEAL, "z", shadow=False)
    g.disk("Vent inset", (0, 1.382, .511), 1.13, .109, MINT, "z", shadow=False)
    g.disk("Sun", (0, 1.644, .599), .675, .096, SUN, "z", shadow=False)
    for i in range(4):
        g.box("Louver", (0, 1.394-i*.259, .695), (2.3-i*i*.059, .126, .21),
              MILK, (-14, 0, 0), shadow=False)
    # A little weather vane with a gull watching the ferry.
    gull = g.sub("Tern", (2.824, 3.161, .431), (0, 29, 0))
    for side in (-1, 1):
        gull.rod("Leg", (.093, .031, .133*side), (.017, .292, .133*side), .034,
                 TANGERINE, shadow=False)
    gull.ball("Breast", (0, .556, 0), (1.126, .714, .569), MILK, shadow=False)
    gull.ball("Wing", (.07, .615, .221), (.84, .466, .235), ALU, shadow=False)
    gull.ball("Head", (-.4, .882, 0), .603, FOAM, shadow=False)
    gull.ball("Eye", (-.478, .923, .268), .115, INK, shadow=False)
    gull.ball("Bill", (-.74, .805, 0), (.487, .171, .207), TANGERINE, shadow=False)
    gull.box("Tail", (.541, .661, 0), (.424, .11, .417), INK, (0, 0, 31), shadow=False)


def packing_table(room, shop):
    """Shipping supplies and the next box of parts, below the desktop crop."""
    g = room.sub("Packing desk", (.562, 0, 13.925))
    timber = "D58C4D" if not shop else "20827C"
    g.box("Timber", (0, 2.416, .002), (11.8, .422, 4.79), timber)
    g.box("Cap", (0, 2.637, .002), (11.904, .121, 4.912), BEECH, mat="wood")
    g.box("Apron", (0, 1.701, .002), (11.48, 1.132, 4.343), timber)
    for side in (-1, 1):
        g.box("Leg", (5.309*side, 1.17, 0), (.393, 2.34, 4.06), OAK)
    g.box("Cutting mat", (.286, 2.741, .005), (5.812, .083, 3.907), TEAL)
    g.box("Lining", (.286, 2.791, .005), (5.626, .043, 3.728), JADE)
    for i in range(22):
        g.box("Tick", (-2.21+i*.231, 2.829, -1.695), (.031, .025, .212 if i%5==0 else .106), ICE)
    roll = g.sub("Tape", (2.497, 2.845, -.927))
    roll.disk("Kraft tape", O, .447, .378, HONEY)
    roll.disk("Core", (0, .19, 0), .302, .032, CREAM)
    roll.disk("Inset", (0, .213, 0), .24, .032, TEAL)
    open_mail(g, (-1.644, 2.887, -.772), 1.131, (-90, 16, 0))
    open_mail(g, (-1.515, 2.966, -.656), 1.167, (-90, -8, 0))
    parcel(g, (.436, 2.816, .091), (2.122, .795, 1.756), -12)
    g.box("Manifest", (.094, 3.653, .297), (.82, .045, .851), MILK, (0, -12, 0))
    for i in range(3):
        g.box("Address", (.122-i*.039, 3.685, .067+i*.114), (.637-i*.069, .018, .044),
              STEEL, (0, -12, 0))
    g.box("Mailed", (3.683, 3.037, .561), (.127, .716, 2.956), POPPY)
    g.box("Tray", (4.614, 2.811, .561), (2.006, .221, 2.956), POPPY)
    g.box("Outer rim", (5.54, 3.037, .561), (.127, .716, 2.956), POPPY)
    for side in (-1, 1):
        g.box("Rim", (4.614, 3.037, .56+1.398*side), (1.784, .716, .139), POPPY)
    for i in range(4):
        open_mail(g, (4.57, 3.426, -.427+i*.604), 1.497, (-42, 0, 0))
    books(g, (-3.164, 2.699, .546), 5, 9, 1.778, True)
    mug(g, (-4.051, 2.699, -.973), MELON)
    pencil_cup(g, (-5.181, 2.699, -.251), SUN)


def architecture(room, shop):
    roof(room, shop)
    packing_table(room, shop)
    wall = "FFE7BD" if not shop else "FDF2D3"
    wood = BEECH if not shop else "5EC6B3"
    lower = "91D3BA" if not shop else "279996"
    g = room.sub("Street wall")
    # One full-height open portal. The low sill keeps the harbor visible
    # above the desk. The returns extend past the widest phone ratio.
    g.box("Piers", (-15.45, 6.25, -3.7), (10.9, 12.5, .56), wall)
    g.box("Half wall", (-5.75, 1.54, -3.7), (8.5, 3.08, .56), lower)
    g.box("Work wall", (.85, 6.25, -3.7), (4.7, 12.5, .56), wall)
    g.box("Hall wall", (16.425, 6.25, -3.7), (15.45, 12.5, .56), wall)
    g.box("Lintel", (-5.75, 11.12, -3.7), (8.5, 2.76, .56), wall)
    g.box("Overdoor", (5.95, 10.66, -3.7), (5.5, 3.68, .56), wall)
    g.box("Crown", (0, 11.49, -3.29), (36, .64, .53), wood)
    for a, b in ((-10.7, 3.12), (8.78, 22)):
        w = b-a
        x = (a+b)/2
        g.box("Dado", (x, 1.52, -3.39), (w, 3.04, .21), lower)
        g.box("Plinth", (x, .123, -3.232), (w, .24, .13), TEAL)
        g.box("Rail", (x, 3.09, -3.249), (w, .148, .23), wood)
    side = room.sub("Side wall", (-11.16, 0, 0), (0, 90, 0))
    side.box("Plaster", (-7.85, 6.25, 0), (22.86, 12.5, .5), wall)
    side.box("Panel", (-7.9, 1.54, .339), (22.4, 3.08, .18), lower)
    side.box("Rail", (-7.9, 3.09, .462), (22.4, .148, .124), wood)
    side.box("Plinth", (-7.9, .152, .45), (22.4, .304, .15), TEAL)
    side.box("Corner", (3.18, 5.32, .287), (.309, 10.64, .373), wood)
    side.box("Crown", (-7.85, 11.49, .3), (22.86, .64, .515), wood)
    return side


def harbor_window(room, shop):
    g = room.sub("Panoramic window", (-5.75, 3.08, -3.47))
    for x in (-4.19, 4.19):
        g.box("Frame", (x, 3.345, .012), (.259, 6.9, .67), JADE)
        g.box("Facing", (x, 3.335, .379), (.3, 6.73, .11), "36D2BE")
    for y in (0, 6.648):
        g.box("Frame", (0, y, 0), (8.72, .207, .75), TEAL)
    g.box("Sill", (0, .142, .249), (8.813, .184, 1.26), HONEY)
    g.box("Beading", (0, .247, .26), (8.836, .111, 1.27), BEECH)
    for x in (-2.49, 2.49):
        g.box("Mullion", (x, 3.3, -.08), (.113, 6.55, .185), JADE)
        g.box("Trim", (x, 3.3, .024), (.079, 6.55, .024), "39CABA")
    g.box("Transom", (0, 5.18, -.031), (8.18, .142, .22), JADE)
    if not shop:
        g.disk("Blind reel", (0, 6.82, .55), .155, 8.94, OAK, "x")
        g.box("Backing", (0, 6.286, .468), (8.643, .853, .045), HONEY)
        for i in range(6):
            g.box("Woven blind", (0, 6.638-i*.14, .57), (8.69, .154, .087), BEECH, (18, 0, 0))
        for x in (-3.29, 3.29):
            g.box("Binding", (x, 6.27, .665), (.091, .928, .022), HONEY)
        g.rod("Pull cord", (3.91, 6.21, .68), (3.91, 4.28, .68), .026, CREAM)
        g.ball("Weight", (3.91, 4.24, .68), (.12, .237, .12), OAK)
    plant(g, (-3.59, .301, .43), .56, MILK, flower=True)


def entry(room, shop):
    g = room.sub("Welcome", (5.95, 0, -3.39))
    trim = TEAL if shop else OAK
    edge = JADE if shop else BEECH
    for i in (-1, 1):
        x = 2.757*i
        g.box("Jamb", (x, 4.475, 0), (.334, 8.95, 1.02), trim)
        g.box("Reveal", (2.644*i, 4.423, .563), (.161, 8.84, .149), edge)
        g.box("Hinge", (2.867*i, 1.31, .582), (.127, .47, .089), WALNUT)
    g.box("Lintel", (0, 8.787, .136), (5.94, .381, 1.32), trim)
    g.box("Doorstep", (0, -.037, -.113), (5.51, .077, .878), BEECH)
    g.box("Brass", (0, .011, .14), (5.54, .021, .047), SUN, shadow=False)
    # A small shop curtain with one deep split in the middle and a printed
    # half sun spanning the two panels.
    if not shop:
        g.disk("Curtain rod", (0, 8.463, .734), .077, 6.042, WALNUT, "x")
        for sign in (-1, 1):
            x = sign*1.27
            for offset in (-.928, .928):
                g.box("Tab", (x+offset, 8.36, .738), (.268, .41, .177), MELON)
            g.box("Noren", (x, 7.594, .744), (2.452, 1.289, .064), POPPY)
            g.box("Hem", (x, 7.058, .785), (2.427, .047, .021), CREAM)
            g.box("Seam", (x+sign*.923, 7.622, .78), (.033, 1.214, .04), MELON)
            for i in range(3):
                g.box("Ripples", (x, 7.344+i*.079, .797), (1.31-i*.151, .033, .016), CREAM)
            g.disk("Morning sun", (x, 7.765, .789), .275, .034, CREAM, "z")
            g.box("Waterline", (x, 7.549, .831), (.631, .093, .021), POPPY)
    # A brass wind bell catches the light at the edge of the entry.
    g.rod("Thread", (2.117, 8.533, 1.08), (2.117, 6.736, 1.08), .017, INK)
    bell = g.sub("Breeze", (2.117, 6.65, 1.08))
    bell.ball("Glass bell", O, .532, MINT)
    bell.disk("Brass", (0, -.17, 0), .266, .071, SUN)
    bell.rod("Clapper", (0, -.23, 0), (0, -.494, 0), .015, INK)
    bell.box("Wish", (0, -.876, 0), (.21, .81, .035), MELON)
    bell.box("Tail", (0, -1.173, .021), (.21, .108, .022), SUN)
    # Sliding doors stay open for the visitor path.
    for i in range(3):
        x = (-2.19+i*.184)
        g.box("Door rails", (x, 3.46, -.24), (.066, 6.899, .082), trim)
    g.box("Lower panel", (-2.174, 1.386, -.253), (.594, 2.8, .072), trim)
    g.box("Crossbar", (-2.174, 6.843, -.253), (.594, .142, .089), trim)
    g.box("Brass handle", (-1.956, 3.48, -.16), (.059, .481, .136), SUN)


def floor(room, shop):
    g = room.sub("Floor")
    rng = Random(55)
    if shop:
        g.box("Grout", (4, -.208, 7), (43, .369, 21.1), "D7AB7A")
        for i in range(16):
            for j in range(11):
                g.box("Terrazzo", (-10.11+i*2.12, -.048, -2.399+j*2.12),
                      (2.095, .096, 2.095), ("FBD5A1", "FFE8BA")[(i+j)%2], shadow=False)
    else:
        g.box("Underlay", (4, -.245, 7), (42, .355, 21.1), "EDAB68")
        for i in range(26):
            z = -3.031+i*.881
            x = -12
            for j in range(5):
                length = (rng.uniform(4, 8.2) if j == 0 else rng.uniform(7.1, 9.61))
                shade = rng.choice(("F0A861", "F2B56A", "F8BA73", "F4AE67", "F5B368"))
                g.box("Maple plank", (x+length/2, -.038, z), (length, .076, .881), shade,
                      mat="wood", shadow=False)
                x += length
    # Mats remain shallow so customer and pet feet touch the weave.
    m = g.sub("Entry mat", (5.92, 0, .585))
    m.box("Binding", (0, .012, 0), (4.215, .04, 3.07), TEAL, shadow=False)
    m.box("Weave", (0, .035, 0), (3.973, .026, 2.83), JADE, shadow=False)
    for side in (-1, 1):
        for i in range(3):
            m.box("Pinstripe", (0, .053, side*(.978+i*.121)), (3.975, .012, .04), ICE, shadow=False)
        for i in range(10):
            m.box("Fringe", (side*2.174, .017, -1.35+i*.3), (.236, .028, .099), CREAM, shadow=False)
    rug = g.sub("Rag rug", (-3.088, 0, 3.87))
    for i, c in enumerate(([TEAL, JADE, ICE, TEAL, JADE] if shop else [RUSSET, POPPY, CREAM, MELON, POPPY])):
        rug.box("Band", (0, .014+i*.009, 0), (9.24-i*.293, .032, 4.035-i*.275), c, shadow=False)
    for i in (-1, 1):
        for j in range(11):
            rug.box("Tassel", (i*4.69, .029, j*.34), (.249, .045, .124), CREAM, shadow=False)
        for j in range(3):
            rug.box("Stripe", (i*(3.251+j*.18), .077, 0), (.057, .02, 2.922), CREAM, shadow=False)
    for i in range(8):
        x = -2.63+i*.75
        for sign in (-1, 1):
            rug.box("Stitch", (x, .079, sign*.941), (.327, .019, .112), MELON if not shop else MINT,
                    (0, 28*sign, 0), shadow=False)


def computer(parent, pos, rot=O, shop=False):
    g = parent.sub("Pico desktop", pos, rot)
    g.disk("Foot", (0, .056, 0), .79, .113, TEAL)
    g.disk("Pedestal", (0, .25, 0), .29, .41, JADE)
    g.box("Neck", (0, .619, -.196), (.636, .612, .223), ALU)
    display = g.sub("Lemon monitor", (0, 1.558, -.159), (-6, 0, 0))
    display.tablet("Enamel", O, (3.68, 2.387, .442), .226, MILK)
    display.tablet("Bezel", (0, .087, .226), (3.408, 1.956, .06), .143, INK)
    display.box("Panel", (0, .087, .265), (3.23, 1.791, .045), "46D5D6")
    display.box("Sea", (0, -.372, .299), (3.228, .838, .029), "237FA7")
    display.disk("Sun", (.878, .471, .313), .319, .029, SUN, "z")
    display.ball("Spit", (.799, .037, .325), (1.472, .279, .061), TEAL)
    for i in range(3):
        display.box("Wake", (.8+(-1)**i*.097, -.163-i*.14, .34), (.63-.165*i, .041, .018), ICE)
    # The mail tile doubles as a recognizable affordance for the UI.
    display.tablet("Mail tile", (-.43, .122, .337), (1.373, 1.16, .063), .14, BLUE)
    open_mail(display, (-.45, .093, .391), .91)
    display.disk("Unread", (.157, .619, .406), .186, .052, MELON, "z")
    display.disk("Dot", (.157, .619, .452), .077, .044, MILK, "z")
    display.box("Dock", (0, -.667, .322), (1.505, .183, .034), INK)
    for i, c in enumerate((MINT, MELON, SUN, VIOLET, ICE, TANGERINE)):
        display.box("App", (-.59+i*.232, -.666, .347), (.126, .126, .032), c)
    for i in range(6):
        display.box("Vent", (-1.416+i*.132, -1.013, .225), (.047, .116, .022), ALU)
    display.disk("Power", (1.476, -1.005, .241), .069, .03, JADE, "z", mat="glow")
    display.box("Tag", (0, -1.014, .237), (.611, .169, .034), MILK).sign("PICO", TEAL, aspect=3.5)
    if not shop:
        display.box("Memo", (-1.428, -.94, .362), (.504, .544, .047), SUN, (0, 0, -9))
        display.box("Tape", (-1.387, -.681, .403), (.29, .094, .024), CREAM, (0, 0, -9))
        for i in range(2):
            display.box("Line", (-1.44, -.895-i*.104, .393), (.322-.068*i, .034, .015), OAK, (0, 0, -9))
    keys = g.sub("Keyboard", (0, .113, 1.25), (8, 0, 0))
    keys.box("Shell", O, (2.816, .139, .862), CREAM)
    keys.box("Plate", (0, .071, 0), (2.716, .04, .772), TEAL)
    for row in range(4):
        for i in range(13):
            if row==3 and 3<=i<=9:
                continue
            color = MELON if i==0 and row==0 or i==12 and row==2 else (MINT if i>9 else MILK)
            keys.box("Key", ((i-6)*.202, .108, (row-1.5)*.184), (.181, .079, .159), color)
    keys.box("Space", (0, .108, .276), (1.404, .079, .156), SUN)
    g.box("Felt pad", (1.954, .025, 1.036), (.871, .047, 1.061), JADE)
    g.ball("Mouse", (1.955, .138, 1.039), (.508, .319, .729), MILK)
    g.box("Wheel", (1.955, .288, .912), (.058, .062, .151), TEAL)
    g.cable("Cord", [(1.956, .118, .713), (1.94, .067, .271), (1.773, .061, .061),
                     (1.612, .05, -.466), (.359, .047, -.61)], .019, INK)
    return g


def pegboard(parent, pos):
    g = parent.sub("Tool wall", pos)
    g.box("Frame", O, (4.024, 4.618, .198), OAK)
    g.box("Board", (0, 0, .129), (3.79, 4.402, .1), BEECH)
    for i in range(9):
        for j in range(10):
            if j not in (0, 2, 6, 9) and i not in (0, 4, 8):
                continue
            g.disk("Hole", (-1.567+i*.392, 1.859-j*.414, .181), .037, .019, OAK, "z")
    g.box("Rail", (0, .851, .257), (3.641, .225, .182), TEAL)
    for i, c in enumerate((MELON, JADE, SUN, BLUE)):
        tool(g, (-1.435+i*.382, .638, .418), paint=c, length=1.75-i*.178)
    for x, c in ((.467, TANGERINE), (1.268, MINT)):
        g.disk("Tape", (x, 1.059, .449), .356, .358, c, "z")
        g.disk("Cardboard", (x, 1.059, .63), .236, .023, MILK, "z")
        g.disk("Inset", (x, 1.059, .648), .174, .019, OAK, "z")
        g.disk("Pin", (x, 1.112, .671), .046, .08, STEEL, "z")
    pliers = g.sub("Needle nose pliers", (1.024, -.158, .385), (0, 0, -14))
    for side in (-1, 1):
        pliers.rod("Rubber handle", (.265*side, -.675, 0), (.039*side, -.071, 0), .103, POPPY)
        pliers.rod("Jaw", (.038*side, -.117, 0), (-.099*side, .313, 0), .066, STEEL)
        pliers.rod("Tip", (-.099*side, .313, 0), (-.049*side, .62, 0), .044, ALU)
    pliers.disk("Pin", O, .124, .21, INK, "z")
    for i, c in enumerate((TEAL, JADE, BLUE)):
        x = -1.177+i*1.177
        g.box("Bin", (x, -1.625, .436), (1.077, .688, .559), c)
        g.box("Lip", (x, -1.289, .447), (1.114, .084, .623), ICE)
        g.box("Label", (x, -1.596, .721), (.571, .203, .034), CREAM)
        for j in range(3):
            g.disk("Screw", (x-.242+j*.242, -1.204, .492), .104, .234, ALU)


def workstation(g, pos):
    station = g.sub("Solder station", pos)
    station.box("Base", (0, .376, 0), (1.182, .752, .89), BLUE)
    station.box("Fascia", (0, .364, .449), (1.108, .666, .04), INK)
    station.box("Readout", (-.191, .444, .487), (.57, .217, .049), MINT)
    station.disk("Knob", (.299, .325, .5), .174, .183, MELON, "z")
    for i in range(2):
        station.disk("Jack", (-.391+i*.251, .177, .486), .062, .071, ALU, "z")
    station.box("Tray", (.958, .064, 0), (.619, .123, .891), STEEL)
    station.box("Sponge", (.961, .146, .209), (.482, .079, .367), SUN)
    for i in range(6):
        station.disk("Stand", (.961, .194+i*.059, -.023-i*.059), .145, .047,
                     ALU, rot=(-42, 0, 0))
    station.rod("Grip", (.963, .449, -.285), (.963, .894, -.731), .099, TANGERINE)
    station.cable("Lead", [(.963, .884, -.722), (.665, .767, -.968),
                           (.417, .289, -.97), (0, .121, -.442)], .027, INK)


def bench(g, pos, shop=False):
    pad = g.sub("Repair mat", pos)
    pad.box("Rubber", (0, .031, 0), (3.864 if not shop else 2.613, .062, 2.127 if not shop else 1.166), TEAL)
    pad.box("Silicone", (0, .067, 0), (3.763 if not shop else 2.524, .026, 2.031 if not shop else 1.068), MINT)
    if not shop:
        pad.box("Center", (0, .082, .184), (3.394, .025, 1.603), JADE)
        for i in range(9):
            pad.box("Well", (-1.571+i*.396, .081, -.827), (.324, .045, .234), JADE)
        for i in range(4):
            pad.disk("Bolt", (-1.568+i*.396, .105, -.827), .067, .035, ALU)
        device(pad, (.107, .151, .193), (-90, -12, 0), finish=CREAM)
        tool(pad, (-.944, .186, .234), (90, -16, 0), MELON, 1.364)
        tool(pad, (1.078, .181, .271), (90, 9, 0), SUN, 1.21)
        pad.disk("Pick", (1.387, .148, -.181), .144, .078, BLUE)


def drawer_chest(parent, pos, width, height, depth, count=3, paint=BEECH, front=HONEY):
    g = parent.sub("Drawers", pos)
    g.box("Case", (0, height/2, 0), (width, height, depth), paint)
    h = (height-.203)/count
    for i in range(count):
        y = .118+h*(i+.5)
        g.box("Face", (0, y, depth/2+.008), (width-.196, h-.056, .114), front)
        g.box("Pull", (0, y, depth/2+.127), (width*.359, .113, .151), WALNUT)
    return g


def parcel(parent, pos, size, angle):
    g = parent.sub("Parts delivery", pos, (0, angle, 0))
    w, h, d = size
    g.box("Cardboard", (0, h/2, 0), size, "DA9753")
    g.box("Tape", (0, h, 0), (.187*w, .032, d+.011), "E9C78B")
    g.box("Tab", (0, h-.173, d/2), (.187*w, .349, .018), "E9C78B")
    g.box("Label", (-.238*w, .443*h, d/2+.014), (.397*w, .342*h, .022), CREAM)
    for i in range(3):
        g.box("Shipping", (-.251*w, h*(.522-i*.08), d/2+.027), (.274*w-i*.041, .027, .021), STEEL)
    for side in (-1, 1):
        g.box("Grip", (side*w/2, .694*h, 0), (.023, .131*h, .34*d), RUSSET)


def workshop(room):
    g = room.sub("Home workbench")
    # The wood grain runs continuously from the keyboard to the repair mat.
    g.box("Maple slab", (-3.852, 2.672, -.799), (12.526, .296, 3.879), BEECH, mat="wood")
    g.box("Contact shade", (-3.85, .009, -.812), (12.296, .013, 3.926), WALNUT,
          alpha=.80, shadow=False)
    g.box("Inner shade", (-3.85, .019, -1.05), (11.494, .012, 3.268), WALNUT,
          alpha=.78, shadow=False)
    g.box("Cherry edge", (-3.852, 2.546, 1.141), (12.536, .129, .102), OAK)
    g.box("Apron", (-3.852, 2.347, -.223), (12.023, .398, .182), HONEY)
    g.box("Stretcher", (-3.852, .534, -2.256), (11.584, .346, .128), OAK)
    for x in (-9.587, 1.918):
        for z in (-2.211, .677):
            g.box("Leg", (x, 1.301, z), (.344, 2.601, .343), OAK)
            g.box("Foot", (x, .114, z), (.359, .224, .358), WALNUT)
    drawer_chest(g, (-8.077, .07, -.872), 2.388, 2.455, 3.22)
    drawer_chest(g, (0, .06, -.872), 2.927, 2.459, 3.21, 4, TEAL, JADE)
    computer(g, (-5.68, 2.819, -1.034), (0, 8, 0))
    pencil_cup(g, (-8.197, 2.82, -.639))
    mug(g, (-8.385, 2.82, .477))
    books(g, (-9.614, 2.82, -.762), 3, 5)
    task_lamp(g, (-8.932, 2.82, -1.553), (0, 31, 0), MELON)
    open_mail(g, (-2.928, 2.864, .529), .914, (-90, 15, 0))
    open_mail(g, (-2.798, 2.927, .389), .883, (-90, -7, 0))
    pencil_cup(g, (-2.62, 2.82, -1.138), MINT, .84)
    task_lamp(g, (1.76, 2.82, -1.864), (0, 173, 0))
    workstation(g, (-.564, 2.82, -1.968))
    g.disk("Solder reel", (-1.638, 3.154, -1.921), .34, .252, ALU, "z")
    g.disk("Spool", (-1.638, 3.154, -1.782), .205, .051, INK, "z")
    g.disk("Hub", (-1.638, 3.154, -1.747), .077, .042, CREAM, "z")
    bench(g, (-.013, 2.82, -.079))
    pegboard(g, (.814, 5.952, -3.242))
    # A swivel stool tucked at the desk leaves access to the drawers.
    stool = g.sub("Swivel stool", (-5.49, .064, 2.202))
    stool.disk("Shade", (0, .032, 0), 1.097, .011, WALNUT, alpha=.76, shadow=False)
    stool.disk("Piston", (0, .873, 0), .149, 1.274, ALU)
    stool.disk("Foot rest", (0, .633, 0), .626, .083, STEEL)
    stool.disk("Seat pan", (0, 1.397, 0), .856, .255, TEAL)
    stool.ball("Cushion", (0, 1.553, 0), (1.903, .537, 1.903), JADE)
    for i in range(5):
        leg = stool.sub("Caster", O, (0, 72*i+19, 0))
        leg.rod("Arm", (0, .361, 0), (.912, .191, 0), .093, STEEL)
        leg.disk("Wheel", (.892, .121, 0), .133, .173, INK, "z")
    g.cable("Power cord", [(-3.122, 2.481, -2.339), (-3.506, .806, -2.327),
                           (-3.865, .341, -2.327), (-4.544, .23, -2.484),
                           (-4.737, .76, -3.239)], .036, INK)


def home():
    room = Group("Home")
    side = architecture(room, False)
    harbor_window(room, False)
    entry(room, False)
    floor(room, False)
    workshop(room)
    wall_clock(side, (-2.429, 7.566, .53), TEAL)
    postage(side, (-5.137, 6.479, .387), 2.268, 3.316)
    side.box("Shelf", (.155, 5.533, .855), (3.545, .191, 1.22), HONEY)
    books(side, (-1.394, 5.628, .912), 8, 18, 1.459)
    plant(side, (1.154, 5.628, .943), .661, PINK)
    cart = room.sub("Sideboard", (-9.777, 0, 4.163), (0, 90, 0))
    drawer_chest(cart, O, 4.874, 2.456, 2.025, 3, OAK, HONEY)
    cart.box("Top", (0, 2.506, 0), (4.974, .147, 2.136), BEECH)
    speakers(cart, (-.26, 2.579, .076))
    books(cart, (1, 2.579, .142), 5, 1, 1.316)
    plant(cart, (-1.752, 2.579, .155), .718, TEAL)
    plant(room, (-8.135, 0, 7.194), 1.399, CREAM, 72, True)
    plant(room, (8.759, 0, -1.117), 1.226, MELON, 45, True)
    parcel(room, (9.719, 0, 1.556), (2.187, 1.695, 1.902), -11)
    parcel(room, (9.667, 1.716, 1.594), (1.663, 1.153, 1.323), 8)
    parcel(room, (8.135, 0, 3.179), (1.446, .897, 1.234), 12)
    postage(room, (10.965, 6.019, -3.235), 3.181, 4.026, (0, 0, -3))
    for x, z, r in ((9.74, 1.71, 1.464), (8.135, 3.179, .961), (8.759, -1.117, .944)):
        room.disk("Shade", (x, .011, z), r, .013, WALNUT, alpha=.79, shadow=False)
    # Tiny hooks, cap, and a canvas bag by the entry.
    rack = room.sub("Hooks", (13.921, 5.911, -3.242))
    rack.box("Board", O, (2.459, .327, .215), BEECH)
    for x in (-.786, 0, .786):
        rack.disk("Pegs", (x, 0, .24), .081, .364, OAK, "z")
    rack.ball("Cap", (-.786, -.257, .493), (.963, .742, .931), BLUE)
    rack.ball("Bill", (-.856, -.509, .823), (1.165, .122, 1.036), BLUE)
    rack.rod("Handle", (.786, 0, .332), (.257, -1.076, .332), .052, CREAM)
    rack.rod("Handle", (.786, 0, .332), (1.264, -1.076, .332), .052, CREAM)
    rack.box("Tote", (.779, -1.921, .305), (1.424, 1.838, .471), CREAM)
    rack.disk("Dot", (.779, -1.74, .553), .395, .03, MELON, "z")
    return room
