"""The storefront, display stock and purchasable shop fittings."""
from kit import Group, O
from props import (
    ALU, BEECH, BLUE, CREAM, HONEY, ICE, INK, JADE, MELON, MILK, MINT,
    OAK, PINK, POPPY, RUSSET, STEEL, SUN, TANGERINE, TEAL, VIOLET,
    mug, open_mail, pencil_cup, plant, postage, task_lamp, tool, wall_clock,
)
from rooms import (
    architecture, bench, computer, drawer_chest, entry, floor, harbor_window,
    workstation,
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
    t = g.sub("Checkout", (.153, 2.666, 2.593))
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
    # A full-size player bench, with the tools against the far edge.
    bench(g, (.012, 2.664, 2.174))
    workstation(g, (2.522, 2.665, 1.711))
    pencil_cup(g, (-2.375, 2.665, 1.58), POPPY)
    mug(g, (-2.208, 2.665, 2.711), TEAL)
    open_mail(g, (2.585, 2.715, 2.791), .921, (-90, -14, 0))


# Staff centers match Bay:anchors. Their hands, ledger and handset move in
# desk-local space, so the two raised standing mats need identical heights.
TECH = (-8.76, 0, -.94)
CLERK = (9.65, 0, -.94)
CLERK_TURN = (0, -9, 0)


def station(g, label, paint, width):
    g.box("Staff riser", (0, .332, -.088), (width-.3, .664, 2.19), OAK, mat="wood")
    g.box("Standing mat", (0, .671, -.088), (width-.36, .058, 2.15), TEAL)
    g.tablet("Plinth", (0, .158, 2.08), (width-.27, 1.95, .27), .18, INK, (-90, 0, 0))
    g.tablet("Cabinet", (0, 1.357, 2.08), (width-.136, 2.02, 2.235), .21, paint, (-90, 0, 0))
    g.tablet("Countertop", (0, 2.515, 2.08), (width, 2.20, .29), .195, BEECH, (-90, 0, 0))
    g.tablet("Plaque", (0, 1.885, 3.134), (2.74, .71, .115), .174, MILK)
    g.box("Lettering", (0, 1.889, 3.199), (2.329, .478, .027), MILK).sign(label, TEAL, aspect=4.88)


def side_desks(g):
    left = g.sub("Parts desk", TECH)
    station(left, "PARTS", MELON, 3.45)
    drawer_chest(left, (0, .34, 2.96), 2.98, 1.064, .32, 2, RUSSET, HONEY)
    # Front bins stay clear of the screwdriver's two working positions.
    for i, tint in enumerate((TEAL, BLUE, SUN)):
        x = -.96+i*.95
        left.box("Parts bin", (x, 2.799, 2.756), (.86, .268, .542), tint)
        left.box("Inset", (x, 2.936, 2.756), (.735, .037, .418), INK)
        for j in range(3):
            left.disk("Fastener", (x-.224+j*.224, 3.006, 2.752), .079, .151, ALU)
    right = g.sub("Service desk", CLERK, CLERK_TURN)
    station(right, "PICKUP", JADE, 3.78)
    for j in range(9):
        right.box("Flute", (-1.314+j*.328, .865, 3.102), (.163, .947, .062), TEAL)
    till(right)
    right_bell = right.sub("Service bell", (-1.152, 2.669, 2.572))
    right_bell.disk("Foot", (0, .047, 0), .287, .094, INK)
    right_bell.ball("Dome", (0, .17, 0), (.51, .348, .51), SUN)
    right_bell.disk("Button", (0, .363, 0), .079, .076, STEEL)


def window_seat(g):
    # The window desk has its own knee space between two pedestals.
    g.box("Desktop", (-4.518, 2.58, -.645), (4.93, .27, 3.278), BEECH)
    g.box("Apron", (-4.518, 2.285, -.636), (4.746, .321, 3.027), TEAL)
    for x in (-6.345, -2.69):
        drawer_chest(g, (x, 0, -.626), 1.014, 2.169, 2.777, 3, TEAL, JADE)
    computer(g, (-4.73, 2.721, -.987), (0, 12, 0), True)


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
        sign.box("Hours", (0, -.287-i*.213, .194), (1.564-i*.273, .063, .037), CREAM)
    sign.disk("Hinge", (-.813, .713, .026), .113, .131, INK, "x")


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
    side_desks(g)
    front_counter(g)
    signboard(g)
    # The waiting nook and a table of current issues.
    seat = g.sub("Waiting nook", (-9.388, .052, 4.964), (0, 90, 0))
    seat.tablet("Oak plinth", O, (4.836, 2.067, .218), .165, OAK, (-90, 0, 0))
    seat.tablet("Bench", (0, .623, 0), (4.69, 1.988, 1.107), .186, BEECH, (-90, 0, 0))
    for i in (-1, 1):
        seat.tablet("Cushion", (1.152*i, 1.304, 0), (2.249, 2.116, .449), .238, MELON, (-90, 0, 0))
        seat.ball("Piping", (1.15*i, 1.479, 0), (2.26, .28, 2.102), MELON)
    seat.tablet("Back", (0, 2.019, -1.026), (4.83, 1.92, .326), .237, POPPY, (-8, 0, 0))
    for x in (-1.493, 0, 1.493):
        seat.disk("Button", (x, 2.344, -.891), .062, .136, CREAM, "z")
    plant(g, (-8.05, 0, 7.731), 1.223, TEAL, 71, True)
    plant(g, (12.474, 0, -1.651), 1.043, POPPY, 27, True)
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
    stand = g.sub("New arrivals", (-5.073, .076, 2.855), (0, 8, 0))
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
    small = g.sub("Cases", (11.041, .036, 3.854), (0, -27, 0))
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
    for x in (-8.647, -1.148, 9.268):
        lamp = g.sub("Pendant", (x, 7.665, 1.544))
        lamp.disk("Flex", (0, 2.16, 0), .031, 4.329, TEAL)
        lamp.disk("Socket", (0, 0, 0), .136, .327, STEEL)
        lamp.ball("Shade", (0, -.391, 0), (1.136, .863, 1.136), SUN)
        lamp.disk("Rim", (0, -.671, 0), .657, .207, TANGERINE)
        lamp.disk("Glow", (0, -.794, 0), .559, .05, MILK, mat="glow")
        lamp.ball("Bulb", (0, -.819, 0), .374, CREAM, mat="glow").bulb(power=.62, radius=8)
    task_lamp(g, (3.49, 2.667, 2.837), (0, 166, 0), TEAL)
    return g


def clerk():
    g = Group("Clerk")
    desk = g.sub("Dispatch", CLERK, CLERK_TURN)
    mail = desk.sub("Outbound mail", (1.185, 2.665, 1.626), (0, 9, 0))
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
