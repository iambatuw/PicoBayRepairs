"""The storefront, display stock and purchasable shop fittings."""
from kit import Group, O
from props import (
    ALU, BEECH, BLUE, CREAM, FOAM, HONEY, ICE, INK, JADE, LEAF, LIME, MELON, MILK, MINT,
    OAK, PINK, POPPY, RUSSET, STEEL, SUN, TANGERINE, TEAL, VIOLET, WALNUT, books, device,
    mug, open_mail, pencil_cup, plant, postage, speakers, task_lamp, tool, wall_clock,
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
    t = g.sub("Checkout", (1.983, 2.666, 2.682))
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
    g.box("Staff riser", (.55, .332, -.142), (6.149, .664, 2.421), OAK, mat="wood")
    g.box("Standing mat", (.55, .671, -.142), (6.134, .058, 2.399), TEAL)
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
    # Keep the staff work strips at z=1.16..1.94 and x=staff +/-0.5 clear.
    bench(g, (-1.253, 2.667, 2.581), True)
    tool(g, (-2.118, 2.855, 2.685), (90, -11, 0), MELON, .833)
    tool(g, (-1.813, 2.853, 2.635), (90, -8, 0), SUN, .879)
    device(g, (-.753, 2.797, 2.62), (-90, 70, 0), CREAM, INK, .847)
    pencil_cup(g, (.536, 2.662, 1.557), POPPY)
    open_mail(g, (.553, 2.704, 2.46), .934, (-90, -21, 0))
    till(g)
    # Counter bell.
    s = g.sub("Service bell", (3.43, 2.668, 2.751))
    s.disk("Base", (0, .065, 0), .297, .124, INK)
    s.ball("Dome", (0, .194, 0), (.525, .343, .525), SUN)
    s.disk("Bell top", (0, .374, 0), .032, .137, STEEL)
    s.disk("Pin", (0, .44, 0), .079, .053, SUN)


def window_seat(g):
    g.box("Frame", (-6.809, 1.28, -.472), (7.313, 2.432, 3.812), TEAL)
    g.box("Cap", (-6.806, 2.58, -.477), (7.527, .27, 4.041), BEECH)
    g.box("Inlay", (-6.816, 2.555, 1.542), (7.376, .114, .073), MILK)
    for i in range(4):
        x = -9.425+i*1.759
        g.box("Door", (x, 1.319, 1.466), (1.73, 2.126, .122), JADE)
        g.box("Panel", (x, 1.273, 1.537), (1.482, 1.859, .069), MINT)
        g.disk("Pull", (x+.569*(-1)**i, 1.93, 1.592), .078, .091, SUN, "z")
    computer(g, (-6.441, 2.721, -.568), (0, 12, 0), True)
    pencil_cup(g, (-8.794, 2.721, .607), MELON)
    mug(g, (-9.666, 2.721, .638), TEAL)
    plant(g, (-9.602, 2.721, -.911), .968, MILK, 79, False, True)
    workstation(g, (-3.975, 2.721, -1.423))
    open_mail(g, (-3.931, 2.762, .923), .962, (-90, 13, 0))


def signboard(g):
    board = g.sub("Sidewalk sign", (8.502, 0, 1.344), (0, -17, 0))
    for x in (-1.089, 1.089):
        for i in (-1, 1):
            board.rod("Frame", (x, 0, .711*i), (x, 3.134, 0), .072, OAK, rect=True)
    sign = board.sub("Chalkboard", (0, 1.919, .277), (-12.8, 0, 0))
    sign.box("Edge", O, (2.326, 2.599, .192), BEECH)
    sign.box("Board", (0, 0, .119), (2.057, 2.338, .097), TEAL)
    sign.box("Today", (0, .177, .175), (1.912, .526, .045), TEAL).sign("OPEN", CREAM, aspect=3.67)
    sign.disk("Sun", (0, .748, .184), .243, .041, SUN, "z")
    for i in range(3):
        sign.box("Hours", (0, -.287-i*.213, .194), (1.564-i*.273, .063, .037), CREAM)
    sign.disk("Hinge", (-1.148, .982, .026), .113, .131, INK, "x")


def store():
    g = Group("Shop")
    side = architecture(g, True)
    harbor_window(g, True)
    entry(g, True)
    floor(g, True)
    awning(g)
    brand(g, (.776, 6.741, -3.235))
    # Grooved walnut wainscot under the enamel sign.
    for i in range(14):
        g.box("Walnut slat", (-1.29+i*.313, 4.241, -3.28), (.249, 2.09, .191), HONEY)
    g.box("Rail", (.756, 5.335, -3.248), (4.41, .105, .269), OAK)
    wall_clock(side, (-1.752, 7.373, .608), POPPY)
    postage(side, (-5.317, 6.57, .443), 2.334, 3.607)
    window_seat(g)
    front_counter(g)
    signboard(g)
    # The waiting nook and a table of current issues.
    seat = g.sub("Waiting nook", (-9.388, .052, 4.581), (0, 90, 0))
    seat.tablet("Oak plinth", O, (4.836, 2.067, .218), .165, OAK, (-90, 0, 0))
    seat.tablet("Bench", (0, .623, 0), (4.69, 1.988, 1.107), .186, BEECH, (-90, 0, 0))
    for i in (-1, 1):
        seat.tablet("Cushion", (1.152*i, 1.304, 0), (2.249, 2.116, .449), .238, MELON, (-90, 0, 0))
        seat.ball("Piping", (1.15*i, 1.479, 0), (2.26, .28, 2.102), MELON)
    seat.tablet("Back", (0, 2.019, -1.026), (4.83, 1.92, .326), .237, POPPY, (-8, 0, 0))
    for x in (-1.493, 0, 1.493):
        seat.disk("Button", (x, 2.344, -.891), .062, .136, CREAM, "z")
    plant(g, (-8.05, 0, 7.581), 1.426, TEAL, 71, True)
    plant(g, (9.136, 0, -1.658), 1.073, POPPY, 27, True)
    g.box("Pin board", (11.068, 5.811, -3.28), (3.814, 3.962, .201), OAK)
    g.box("Cork", (11.068, 5.811, -3.168), (3.592, 3.74, .144), HONEY)
    for i, c in enumerate((MILK, MINT, PINK, SUN)):
        note = g.sub("Flyer", (10.256+i%2*1.669, 6.569-i//2*1.578, -3.061), (0, 0, (i%2*2-1)*9))
        note.box("Paper", O, (1.307, 1.399, .057), c)
        note.disk("Pin", (0, .541, .061), .092, .074, POPPY, "z")
        for j in range(3):
            note.box("Line", (-.057*j, .208-j*.248, .048), (.926-j*.129, .074, .018), INK)
    return g


def shelves():
    g = Group("Shelves")
    # Glass-fronted case below the window and a stocked shelf on the right.
    stand = g.sub("New arrivals", (-5.807, .076, 2.902), (0, 8, 0))
    stand.tablet("Base", (0, .233, 0), (3.941, 1.714, .455), .154, TEAL, (-90, 0, 0))
    stand.box("Tray", (0, .558, 0), (3.824, .2, 1.618), BEECH)
    stand.box("Back", (0, 1.663, -.715), (3.699, 2.086, .131), TEAL)
    for side in (-1, 1):
        stand.box("Corner", (1.826*side, 1.708, 0), (.098, 2.239, 1.691), HONEY)
    for i in range(2):
        y = .691+i*1.03
        stand.box("Shelf", (0, y, 0), (3.772, .115, 1.677), CREAM)
        for j in range(4):
            x = -1.257+j*.841
            stand.box("Stand", (x, y+.107, .294), (.541, .108, .632), ICE, shadow=False)
            case = stand.sub("Case", (x, y+.483, .398), (-13, 0, 0))
            c = (MELON, VIOLET, JADE, SUN, BLUE, PINK, TANGERINE, MINT)[4*i+j]
            case.tablet("Cover", O, (.489, .774, .098), .065, c, shadow=False)
            case.disk("Camera opening", (.121, .264, .061), .078, .026, INK, "z")
            case.disk("Seal", (.003, -.063, .059), .105, .029, MILK, "z")
    stand.box("Top", (0, 2.823, 0), (3.964, .159, 1.832), BEECH, shadow=False)
    stand.box("Label", (0, .273, .871), (2.244, .338, .044), TEAL).sign("CASES", CREAM, aspect=6.4)
    stand.box("Window", (0, 1.701, .763), (3.577, 2.123, .055), ICE, alpha=.865)
    small = g.sub("Cases", (10.91, .036, 2.034), (0, -27, 0))
    small.box("Back", (0, 1.876, -.539), (2.218, 3.612, .184), TEAL)
    for side in (-1,1):
        small.box("End", (1.083*side, 1.865, 0), (.15, 3.73, 1.368), HONEY)
    for i in range(4):
        y = .086+1.189*i
        small.box("Shelf", (0, y, 0), (2.296, .139, 1.443), BEECH)
        if i<3:
            for j in range(3):
                x = -.624+j*.636
                c = (MELON, VIOLET, MINT, SUN)[(i+j)%4]
                small.box("Case", (x, y+.551, 0), (.503, .956, .454), c)
                small.box("Window", (x, y+.587, .231), (.421, .678, .028), MILK)
                small.disk("Seal", (x, y+.663, .254), .127, .027, c, "z")
    plant(small, (0, 3.737, -.078), .707, MILK)
    return g


def lights():
    g = Group("Lights")
    for x in (-8.306, -5.16, -2.014):
        lamp = g.sub("Pendant", (x, 7.665, 1.544))
        lamp.disk("Flex", (0, 2.16, 0), .031, 4.329, TEAL)
        lamp.disk("Socket", (0, 0, 0), .136, .327, STEEL)
        lamp.ball("Shade", (0, -.391, 0), (1.136, .863, 1.136), SUN)
        lamp.disk("Rim", (0, -.671, 0), .657, .207, TANGERINE)
        lamp.disk("Glow", (0, -.794, 0), .559, .05, MILK, mat="glow")
        lamp.ball("Bulb", (0, -.819, 0), .374, CREAM, mat="glow").bulb(power=.62, radius=8)
    task_lamp(g, (-2.464, 2.667, 1.389), (0, -69, 0), TEAL)
    return g


def clerk():
    g = Group("Clerk")
    mail = g.sub("Outbound mail", (3.326, 2.665, 1.663), (0, 9, 0))
    mail.box("File", (0, .228, 0), (.973, .455, .65), JADE)
    mail.box("Label", (0, .219, .331), (.673, .238, .025), CREAM).sign("OUT", TEAL, aspect=2.5)
    for i in range(3):
        open_mail(mail, ((i-1)*.082, .473-i*.039, -.194+i*.188), .682, (-9, 0, 3-i*11))
    return g


def tech():
    g = Group("Tech")
    # The staff member's open kit.
    b = g.sub("Mobile caddy", (-5.353, .027, 7.193), (0, -21, 0))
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
