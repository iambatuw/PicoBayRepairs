"""The storefront, display stock and purchasable shop fittings."""
from harbor import sailboat
from kit import Group, O
from props import (
    ALU, BEECH, BLUE, CREAM, HONEY, ICE, INK, JADE, MELON, MILK, MINT,
    OAK, PINK, POPPY, RUSSET, STEEL, SUN, TANGERINE, TEAL, VIOLET,
    books, device, mug, open_mail, pencil_cup, plant, postage, task_lamp, tool, wall_clock,
)
from rooms import (
    architecture, bench, computer, drawer_chest, entry, floor, harbor_window,
    parcel, pegboard, workstation,
)


def awning(g):
    a = g.sub("Canvas awning", (5.957, 8.95, -3.216))
    for i in range(8):
        x = (i-3.5)*.826
        c = (POPPY, CREAM)[i%2]
        a.box("Canvas", (x, -.463, .948), (.83, .122, 2.266), c, (24, 0, 0))
        a.box("Valance", (x, -1.114, 1.961), (.828, .476, .131), c)
        a.disk("Scallop", (x, -1.327, 1.959), .414, .128, c, "z")
    for side in (-1, 1):
        a.rod("Brace", (2.873*side, -.942, .013), (2.873*side, -1.194, 1.806), .067, TEAL)
    a.box("Rail", (0, -.029, -.124), (6.79, .216, .267), TEAL)


def brand(g, pos):
    logo = g.sub("Enamel sign", pos)
    logo.tablet("Rebate", O, (4.268, 2.468, .234), .313, TEAL)
    logo.tablet("Enamel", (0, .046, .125), (4.113, 2.258, .246), .252, MILK)
    logo.box("Pico Bay", (0, .235, .255), (3.625, .891, .039), MILK).sign("Pico Bay", POPPY, aspect=4.09)
    logo.box("Repairs", (0, -.543, .262), (2.717, .509, .047), TEAL).sign("REPAIRS", MILK, aspect=5.334)
    for side in (-1, 1):
        logo.disk("Bolt", (side*1.712, -.549, .278), .078, .046, SUN, "z")


def till(g):
    t = g.sub("Checkout", (1.361, 2.666, 2.776))
    t.tablet("Base", (0, .181, 0), (1.627, .895, .341), .083, MILK, (-90, 0, 0))
    t.box("Drawer", (0, .19, .453), (1.464, .246, .041), TEAL)
    t.disk("Lock", (0, .179, .484), .067, .022, SUN, "z")
    t.box("Keypad", (-.081, .431, -.212), (1.328, .181, .456), INK)
    for i in range(5):
        t.box("Buttons", (-.562+i*.236, .524, -.214), (.188, .076, .302),
              (CREAM, CREAM, SUN, MELON, MINT)[i])
    t.disk("Pole", (.289, .567, .225), .066, .372, ALU)
    t.tablet("Terminal", (-.131, .786, .233), (1.329, .572, .219), .089, TEAL, (-13, 0, 0))
    t.box("Readout", (-.124, .806, .348), (1.166, .404, .054), INK, (-13, 0, 0)).sign("HELLO", ICE, aspect=3)
    t.disk("Receipt", (.609, .645, .264), .121, .203, MILK, "x")
    t.box("Paper", (.609, .516, .343), (.202, .277, .083), MILK)


def front_counter(g):
    t = g.sub("Sales counter", (0, 0, 2.183))
    t.tablet("Foot", (.523, .112, 0), (6.754, 2.048, .196), .243, INK, (-90, 0, 0))
    t.tablet("Kiosk", (.523, 1.295, 0), (6.584, 1.926, 2.216), .264, TEAL, (-90, 0, 0))
    for i in range(26):
        t.box("Flute", (-2.372+i*.232, 1.291, .973), (.115, 2.086, .056), JADE)
    t.tablet("Top", (.523, 2.515, 0), (6.87, 2.274, .29), .245, BEECH, (-90, 0, 0))
    t.box("Lip", (.523, 2.421, 1.135), (6.412, .082, .052), HONEY)
    t.tablet("Stripe", (.493, 1.314, 1.039), (3.949, 1.397, .127), .196, MILK)
    t.box("Wordmark", (.86, 1.332, 1.113), (2.465, .871, .052), MILK).sign("Pico Bay", TEAL, aspect=3.1)
    t.disk("Sun", (-.823, 1.398, 1.127), .401, .11, MELON, "z")
    for i in range(3):
        t.box("Ripple", (-.823, 1.252-.111*i, 1.183), (.883, .061, .057), CREAM)


def signboard(g):
    board = g.sub("Sidewalk sign", (8.236, 0, 4.556), (0, -17, 0))
    for x in (-.792, .792):
        for i in (-1, 1):
            board.rod("Frame", (x, 0, .566*i), (x, 2.123, 0), .072, OAK, rect=True)
    sign = board.sub("Chalkboard", (0, 1.334, .219), (-12.8, 0, 0))
    sign.box("Edge", O, (1.717, 1.813, .192), BEECH)
    sign.box("Board", (0, 0, .119), (1.547, 1.667, .097), TEAL)
    sign.box("Today", (0, .177, .175), (1.395, .407, .045), TEAL).sign("OPEN", CREAM, aspect=3.67)
    sign.disk("Sun", (0, .557, .184), .152, .041, SUN, "z")
    for i in range(3):
        sign.box("Hours", (0, -.217-i*.164, .194), (1.564-i*.273, .063, .037), CREAM)
    sign.disk("Hinge", (-.813, .713, .026), .113, .131, INK, "x")


# Each room has its own sightline. Only the lower showroom opens onto the street.
STUDIO = (-10, 19, -8)
LAB = (70, 0, 0)
CLERK = (-.72, 0, .19)
TECH = (70, 0, -.17)


def boards(g, tint):
    g.box("Floor", (0, -.22, 8), (56, .364, 26), OAK, shadow=False)
    for i in range(22):
        g.box("Plank", (0, -.038, -4.43+i*1.18), (56, .076, 1.163), tint[i%3], shadow=False)


def rug(g, x, z, w, d, edge, fill):
    for i, c in enumerate((edge, CREAM, fill)):
        g.tablet("Woven rug", (x, .016+i*.017, z), (w-.28*i, d-.28*i, .03), .5, c,
                 (90, 0, 0), shadow=False)
    for side in (-1, 1):
        for i in range(2):
            g.box("Band", (x+side*(w*.5-.64-i*.18), .069, z), (.06, .016, d-.54), MILK, shadow=False)


def studio(parent):
    sailboat(parent, (-21.47, -1.65, -90.24), 19, MELON)
    g = parent.sub("Upstairs studio", STUDIO)
    boards(g, ("F2CB96", "F1C28D", "F9CF9E"))
    rug(g, .4, 2.35, 11.82, 5.96, TEAL, "379F96")
    # Tall picture window facing the harbor. Keep the central stretch mullion-free.
    for x in (-18, 18):
        g.box("Plaster", (x, 8, -4.51), (20, 16, .47), "FFF1CF", shadow=False)
        g.box("Trim", (x, 1.19, -4.199), (20, 2.38, .26), JADE, shadow=False)
        g.box("Rail", (x, 2.44, -4.104), (20, .184, .42), TEAL, shadow=False)
    g.box("Apron", (0, .692, -4.48), (16, 1.384, .4), TEAL, shadow=False)
    g.box("Window seat", (0, 1.438, -4.24), (16.53, .24, 1.16), BEECH, shadow=False)
    g.box("Lintel", (0, 12.94, -4.51), (16, 5.92, .4), CREAM, shadow=False)
    for x in (-8, -6.63, 6.63, 8):
        g.box("Frame", (x, 5.74, -4.33), (.224, 8.69, .34), TEAL, shadow=False)
    for y in (8.55, 10):
        g.box("Transom", (0, y, -4.33), (16.18, .228, .36), TEAL, shadow=False)
    for side in (-1, 1):
        for i in range(4):
            g.disk("Drape", (side*(7.42+i*.38), 5.82, -3.86), .272, 8.37, (MINT, "5FC6BC")[i%2],
                   shadow=False)
    plant(g, (6.16, 1.561, -4.13), .82, MILK, 79, False, True)
    wall_clock(g, (10, 6.09, -4.21), POPPY)
    postage(g, (-10.36, 6, -4.21), 2.61, 3.74)
    plant(g, (-7.62, .01, -.45), 1.465, TEAL, 71, True)
    plant(g, (7.16, .01, -1.63), 1.196, MELON, 27, True)
    # One continuous writing surface, with a recessed knee space beneath the mat.
    g.tablet("Maple slab", (0, 2.605, .36), (11.74, 4.07, .328), .396, BEECH, (-90, 0, 0))
    g.box("Apron", (0, 2.322, .31), (11.12, .31, 3.61), TEAL)
    for x in (-4.25, 4.25):
        drawer_chest(g, (x, 0, .24), 2.51, 2.17, 3.42, 3, TEAL, "36AEA2")
    computer(g, (-3.551, 2.775, -.59), (0, 10, 0), True)
    bench(g, (1.199, 2.775, .91))
    mug(g, (4.658, 2.775, 1.47), POPPY)
    pencil_cup(g, (3.91, 2.775, -.726), TEAL)
    open_mail(g, (1.79, 2.813, -.892), .91, (-90, 11, 0))
    g.box("Nameplate", (1.02, 2.325, 2.128), (1.97, .287, .04), TEAL).sign("Pico Bay", MILK, aspect=6)


def showroom(parent):
    g = parent.sub("Harbor showroom")
    side = architecture(g, True)
    harbor_window(g, True)
    entry(g, True)
    floor(g, True)
    awning(g)
    brand(g, (.776, 6.741, -3.235))
    for i in range(14):
        g.box("Walnut slat", (-1.29+i*.313, 4.241, -3.28), (.249, 2.09, .191), HONEY)
    g.box("Rail", (.756, 5.335, -3.248), (4.41, .105, .269), OAK)
    wall_clock(side, (-1.752, 7.373, .608), POPPY)
    desk = g.sub("Pickup", CLERK)
    desk.box("Staff riser", (0, .332, -.088), (5.74, .664, 2.19), OAK)
    desk.box("Standing mat", (0, .671, -.088), (5.706, .058, 2.15), TEAL)
    front_counter(desk)
    till(desk)
    bell = desk.sub("Service bell", (2.931, 2.669, 2.596))
    bell.disk("Foot", (0, .047, 0), .287, .094, INK)
    bell.ball("Dome", (0, .17, 0), (.51, .348, .51), SUN)
    bell.disk("Button", (0, .363, 0), .079, .076, STEEL)
    plant(desk, (-2.104, 2.666, 1.866), .733, MILK, 79, False, True)
    open_mail(desk, (-1.274, 2.704, 2.751), .941, (-90, -21, 0))
    signboard(g)
    plant(g, (9.647, 0, -.82), 1.372, POPPY, 27, True)
    plant(g, (-9.48, 0, 4.127), 1.24, TEAL, 71, True)
    parcel(g, (-5.429, 0, -1.87), (1.973, 1.066, 1.292), 7)
    parcel(g, (-5.38, 1.093, -1.867), (1.58, .721, 1.087), -7)
    # A window plinth for working display phones, independent of the case upgrade.
    demo = g.sub("Try a handset", (-6.779, 0, 3.226), (0, 29, 0))
    demo.tablet("Base", (0, .92, 0), (3.519, 1.73, 1.84), .348, MILK, (-90, 0, 0))
    demo.tablet("Lip", (0, 1.882, 0), (3.716, 1.918, .117), .366, TEAL, (-90, 0, 0))
    for i, tint in enumerate((SUN, MELON, MINT)):
        demo.box("Stand", (i-1, 2.013, 0), (.657, .137, .52), CREAM)
        device(demo, (i-1, 2.621, -.028), (-15, 0, 0), tint, BLUE, .946, True)
    demo.box("Label", (0, 1.125, .878), (2.427, .468, .038), MILK).sign("TRY ME", TEAL, aspect=5)


def shelves():
    g = Group("Shelves")
    rack = g.sub("Case wall", (-8.127, 0, -1.321), (0, 26, 0))
    rack.tablet("Frame", (0, 3.445, 0), (4.37, 6.89, .47), .41, TEAL)
    rack.tablet("Lining", (0, 3.312, .227), (4.07, 5.15, .183), .204, MILK)
    rack.box("Header", (0, 6.342, .271), (3.53, .725, .083), TEAL).sign("CASES", CREAM, aspect=5)
    drawer_chest(rack, (0, 0, .49), 4.241, 1.292, 1.421, 2, OAK, BEECH)
    for row in range(3):
        y = 1.361+row*1.454
        rack.box("Shelf", (0, y, .704), (4.212, .137, .939), BEECH)
        rack.rod("Rounded nosing", (-2.1, y, 1.175), (2.1, y, 1.175), .069, OAK, mat="wood")
        rack.box("Light", (0, y-.087, 1.074), (3.884, .058, .099), MILK, mat="glow")
        for j in range(4):
            case = rack.sub("Case", ((j-1.5)*.956, y+.736, .781), (-12, 0, 0))
            c = (MELON, POPPY, PINK, SUN, MINT, JADE, TEAL, BLUE, VIOLET, BLUE, TANGERINE, MELON)[4*row+j]
            case.tablet("Cover", O, (.702, 1.215, .144), .126, c, shadow=False)
            case.disk("Raised bezel", (.166, .365, .083), .145, .035, CREAM, "z")
            case.disk("Camera opening", (.166, .365, .103), .115, .029, INK, "z")
            case.disk("Seal", (0, -.063, .088), .176, .031, MILK, "z")
    return g


def lights():
    g = Group("Lights", STUDIO)
    for x in (-6.75, 6.83):
        lamp = g.sub("Pendant", (x, 7.665, 1.544))
        lamp.disk("Flex", (0, 2.16, 0), .031, 4.329, TEAL)
        lamp.disk("Socket", (0, 0, 0), .136, .327, STEEL)
        lamp.ball("Shade", (0, -.391, 0), (1.136, .863, 1.136), SUN)
        lamp.disk("Rim", (0, -.671, 0), .657, .207, TANGERINE)
        lamp.disk("Glow", (0, -.794, 0), .559, .05, MILK, mat="glow")
        lamp.ball("Bulb", (0, -.819, 0), .374, CREAM, mat="glow").bulb(power=.62, radius=8)
    task_lamp(g, (5.168, 2.775, -.812), (0, 166, 0), TEAL)
    return g


def clerk():
    g = Group("Clerk")
    desk = g.sub("Dispatch", CLERK)
    mail = desk.sub("Outbound mail", (2.914, 2.665, 1.639), (0, 9, 0))
    mail.box("File", (0, .228, 0), (.973, .455, .65), JADE)
    mail.box("Label", (0, .219, .331), (.673, .238, .025), CREAM).sign("OUT", TEAL, aspect=2.5)
    for i in range(3):
        open_mail(mail, ((i-1)*.082, .473-i*.039, -.194+i*.188), .682, (-9, 0, 3-i*11))
    return g


def tech():
    g = Group("Tech")
    desk = g.sub("Precision bench", TECH)
    desk.box("Mat", (0, 2.678, 1.714), (1.784, .032, 1.34), TEAL)
    for j, tint in enumerate((SUN, MELON, JADE)):
        tool(desk, (-1.381+j*.216, 2.753, 1.74), (90, 0, 0), tint, .776)
    desk.disk("Spool", (1.225, 2.875, 1.691), .256, .427, STEEL)
    for y in (2.722, 3.064):
        desk.disk("Rim", (1.225, y, 1.691), .32, .094, SUN)
    # The staff member's open kit.
    b = g.sub("Mobile caddy", (64.779, .027, 3.31), (0, 21, 0))
    for x in (-.691, .691):
        for z in (-.423, .423):
            b.disk("Wheel", (x, .12, z), .136, .134, INK, "z")
    drawer_chest(b, (0, .231, 0), 1.751, 1.105, 1.039, 2, RUSSET, MELON)
    b.box("Tray", (0, 1.396, 0), (1.898, .152, 1.12), POPPY)
    b.disk("Fastener tin", (-.527, 1.613, 0), .271, .329, MINT)
    b.disk("Lid", (-.527, 1.812, 0), .299, .105, CREAM)
    tool(b, (.319, 1.594, -.18), (0, 0, -90), TEAL, .877)
    tool(b, (.289, 1.599, .234), (0, 0, -90), SUN, .903)
    return g


def microscope(g, pos):
    m = g.sub("Inspection scope", pos, (0, -26, 0))
    m.tablet("Foot", O, (1.422, 1.124, .184), .197, INK, (-90, 0, 0))
    m.disk("Column", (-.434, .969, -.301), .118, 1.89, ALU)
    m.box("Arm", (-.066, 1.56, -.249), (1.027, .331, .431), MILK)
    m.disk("Knob", (-.457, 1.55, .029), .193, .225, TEAL, "z")
    m.disk("Body", (.25, 1.36, .05), .378, .844, MILK)
    m.disk("Optics", (.25, .899, .05), .238, .303, INK)
    m.disk("Ring light", (.25, .735, .05), .294, .062, MINT, mat="glow")
    for x in (.061, .448):
        m.rod("Eyepiece", (x, 1.742, 0), (x, 2.185, -.365), .14, INK)
        m.disk("Eyecup", (x, 2.196, -.362), .174, .136, TEAL, rot=(-38, 0, 0))
    m.box("Slide", (.25, .148, .081), (.692, .086, .828), JADE)
    m.box("Chip", (.25, .212, .081), (.289, .063, .288), INK)


def lab(parent):
    g = parent.sub("Electronics lab", LAB)
    boards(g, ("A9CBCD", "B6DADC", "BBDADF"))
    rug(g, 0, 2.581, 10.334, 4.96, BLUE, TEAL)
    g.box("Wall", (0, 7, -4.083), (54, 18, .42), "DEEFE6")
    g.box("Tile", (0, 1.42, -3.794), (54, 2.84, .138), TEAL)
    g.box("Rail", (0, 2.902, -3.741), (54, .183, .241), JADE)
    pegboard(g, (-5.04, 5.699, -3.686))
    wall_clock(g, (-.39, 6.973, -3.733), TEAL)
    rack = g.sub("Component bins", (5.019, 0, -2.774))
    rack.box("Cabinet", (0, 3.134, 0), (4.728, 6.268, 1.982), INK)
    for row, label in enumerate(("CABLES", "GLASS", "LENSES", "PORTS", "CHIPS")):
        y = .771+row*1.143
        for j in range(3):
            x = 1.505*(j-1)
            rack.box("Tray", (x, y, 1.064), (1.436, 1.068, .323), (TEAL, JADE, BLUE, MELON, TEAL)[row])
            rack.box("Handle", (x, y+.19, 1.26), (.722, .107, .177), INK)
            rack.box("Label", (x, y-.165, 1.25), (1.02, .263, .058), MILK).sign(label, INK, aspect=4)
    parcel(rack, (.27, 6.27, 0), (1.932, .921, 1.409), -12)
    books(rack, (-2.084, 6.27, 0), 4, 4, 1.174)
    drawer_chest(g, (-5.032, 0, -2.601), 4.453, 2.867, 1.925, 4, TEAL, JADE)
    plant(g, (-6.46, 2.871, -2.506), .712, MILK)
    parcel(g, (-4.043, 2.871, -2.52), (1.511, .765, 1.261), 4)
    b = g.sub("Service bench", (0, 0, -.17))
    b.box("Riser", (0, .341, -.131), (3.146, .682, 2.176), OAK)
    b.box("Standing mat", (0, .687, -.131), (3.127, .026, 2.15), TEAL)
    b.tablet("Maple", (0, 2.504, 2.189), (8.444, 2.472, .312), .22, BEECH, (-90, 0, 0))
    b.box("Frame", (0, 2.175, 2.147), (7.913, .419, 1.962), INK)
    for x in (-2.905, 2.905):
        drawer_chest(b, (x, 0, 2.145), 2.007, 2.098, 2.173, 3, TEAL, JADE)
    microscope(b, (-2.892, 2.767, 2.171))
    workstation(b, (2.48, 2.669, 2.036))
    for i, tint in enumerate((TEAL, BLUE, MELON)):
        x = -.96+i*.96
        b.box("Parts bin", (x, 2.797, 2.926), (.847, .268, .571), tint)
        b.box("Inset", (x, 2.936, 2.926), (.735, .037, .418), INK)
        for j in range(3):
            b.disk("Fastener", (x-.224+j*.224, 3.006, 2.922), .079, .151, ALU)
    for x in (1.84, 2.89):
        b.box("PCB", (x, 2.718, 2.943), (.807, .084, .644), JADE)
        b.box("Processor", (x, 2.803, 2.971), (.341, .093, .28), INK)
        for j in range(4):
            b.box("Contact", (x-.23+j*.151, 2.779, 3.191), (.082, .045, .121), SUN)
    g.box("Task light", (0, 8.907, 1.875), (6.41, .356, .82), INK)
    g.box("Diffuser", (0, 8.714, 1.875), (6.057, .086, .678), ICE, mat="glow").bulb("E5FFFF", .55, 8)
    for x in (-2.762, 2.762):
        g.disk("Wire", (x, 11.693, 1.875), .047, 5.406, INK)


def store():
    g = Group("Shop")
    studio(g)
    showroom(g)
    lab(g)
    return g
