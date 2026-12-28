"""Furniture, ceramics and hand tools shared by the two sets."""
from math import cos, radians, sin
from random import Random

from kit import Group, O

INK = "183555"
BLUE = "235884"
TEAL = "117577"
JADE = "1FA8A0"
MINT = "77DAD1"
ICE = "D4F2E9"
CREAM = "FFF0CF"
MILK = "FFF9E5"
MELON = "FF7457"
POPPY = "E64846"
TANGERINE = "F69433"
SUN = "FFC642"
HONEY = "E99752"
BEECH = "FAC47C"
OAK = "BA6E42"
RUSSET = "8C4939"
WALNUT = "613A35"
FOAM = "F4FFEF"
LEAF = "42985A"
LIME = "A9D953"
PINE = "16705D"
VIOLET = "8365AA"
ALU = "99B9C0"
STEEL = "526E7B"
PINK = "FFAF9D"


def plant(parent, pos, size, pot=MELON, seed=23, big=False, flower=False):
    rng = Random(seed)
    g = parent.sub("Potted plant", pos)
    s = size
    g.disk("Foot", (0, .035*s, 0), .56*s, .07*s, RUSSET)
    g.disk("Planter", (0, .49*s, 0), .58*s, .9*s, pot)
    g.disk("Slip", (0, .72*s, 0), .588*s, .11*s, CREAM)
    g.disk("Rolled lip", (0, .92*s, 0), .65*s, .19*s, pot)
    g.disk("Soil", (0, 1.02*s, 0), .53*s, .04*s, WALNUT, shadow=False)
    for i in range(12 if big else 7):
        # Brighter leaves at the crown make the silhouette readable in shade.
        f = i / (12 if big else 7)
        a = i * 137 + rng.uniform(-10, 10)
        base = rng.uniform(.95, 1.08)
        spread = (1.14 - f) * (1 if big else .74)
        y = base + (1.95 if big else .93) * f + .12
        leaf = g.sub("Sprig", O, (0, a, 0))
        if big:
            leaf.rod("Stem", (0, s, 0), (spread*s, y*s, 0), s*.035, PINE)
        tint = (PINE, LEAF, "65B743", "98CE42")[min(3, int(f * 4))]
        leaf.ball("Leaf", (spread*s, y*s, 0),
                  ((1.9 if big else 1.35)*s, .21*s, (.73 if big else .54)*s),
                  tint, (8, 0, -8 + f * 102))
    if flower:
        for x, z, y in ((-.51, .31, 2.04), (.46, .25, 1.95), (.06, .05, 2.35)):
            g.rod("Stem", (0, s, 0), (x*s, y*s, z*s), s*.025, PINE)
            fl = g.sub("Daisy", (x*s, y*s, z*s), (-27, x*35, 0))
            for j in range(5):
                a = radians(72 * j)
                fl.ball("Petal", (.2*s*cos(a), .2*s*sin(a), 0), (.3*s, .22*s, .13*s),
                        MILK, (0, 0, 72*j))
            fl.ball("Pollen", (0, 0, .09*s), .24*s, SUN)


def books(parent, pos, count, seed=42, height=1.0, flat=False):
    g = parent.sub("Manuals", pos, (0, 0, 90 if flat else 0))
    rng = Random(seed)
    x = 0
    for i in range(count):
        w = rng.uniform(.135, .23) * height
        h = rng.uniform(.78, 1) * height
        d = rng.uniform(.55, .72) * height
        c = (TEAL, TANGERINE, MELON, BLUE, JADE, SUN, PINK, ICE)[(i+seed) % 8]
        g.box("Book", (x + w/2, h/2, 0), (w, h, d), c)
        g.box("Pages", (x + w/2, h*.99, 0), (w*.74, .024, d*.91), CREAM)
        g.box("Spine label", (x + w/2, h*.74, d/2+.007), (w*.8, h*.108, .016), MILK)
        x += w+.012


def tool(parent, pos, rot=O, paint=JADE, length=1, name="Driver", bit="Philips"):
    g = parent.sub(name, pos, rot)
    s = length
    g.disk("Heel", (0, .45*s, 0), .105*s, .1*s, INK)
    g.disk("Rubber grip", (0, .22*s, 0), .09*s, .4*s, paint)
    g.disk("Grip stripe", (0, .32*s, 0), .093*s, .05*s, CREAM)
    g.disk("Collet", (0, 0, 0), .105*s, .075*s, INK)
    g.disk("Shank", (0, -.235*s, 0), .033*s, .43*s, ALU)
    g.box(bit, (0, -.47*s, 0), (.065*s, .086*s, .04*s), STEEL)


def device(parent, pos, rot=O, finish=BLUE, screen=INK, size=1, demo=False):
    g = parent.sub("Handset", pos, rot)
    s = size
    g.tablet("Case", O, (.63*s, 1.22*s, .095*s), .09*s, finish)
    g.box("Glass", (0, 0, .05*s), (.559*s, 1.105*s, .022*s), screen)
    g.box("Camera", (0, .522*s, .069*s), (.187*s, .044*s, .016*s), INK)
    if demo:
        g.disk("Sun", (.04*s, .13*s, .072*s), .181*s, .015*s, SUN, "z")
        g.box("Horizon", (0, -.235*s, .074*s), (.55*s, .55*s, .021*s), JADE)
        g.box("Wake", (.07*s, -.11*s, .088*s), (.25*s, .033*s, .012*s), CREAM)


def open_mail(g, pos, scale=1, rot=O):
    env = g.sub("Letter", pos, rot)
    s = scale
    env.box("Paper", O, (1*s, .68*s, .06*s), MILK)
    for side in (-1, 1):
        env.rod("Fold", (0, -.06*s, .04*s), (side*.48*s, .32*s, .04*s),
                (.046*s, .032*s), HONEY, rect=True)
    env.disk("Seal", (0, -.085*s, .066*s), .1*s, .034*s, POPPY, "z")


def mug(parent, pos, tint=POPPY):
    m = parent.sub("Coffee", pos, (0, -23, 0))
    m.disk("Coaster", (0, .03, 0), .44, .06, OAK)
    m.disk("Ceramic", (0, .38, 0), .308, .65, tint)
    m.disk("Rim", (0, .704, 0), .313, .035, MILK)
    m.disk("Brew", (0, .719, 0), .274, .023, WALNUT)
    m.disk("Stamp", (0, .376, .306), .137, .022, CREAM, "z")
    m.disk("Sun", (.009, .394, .324), .081, .021, SUN, "z")
    m.cable("Handle", [(.25, .575, 0), (.46, .575, 0), (.536, .49, 0),
                       (.536, .225, 0), (.46, .16, 0), (.24, .16, 0)], .051, tint)


def pencil_cup(parent, pos, tint=SUN, height=.69):
    p = parent.sub("Tool cup", pos)
    p.disk("Enamel", (0, height/2, 0), .25, height, tint)
    p.disk("Rim", (0, height, 0), .27, .05, MILK)
    p.disk("Inside", (0, height+.017, 0), .236, .03, STEEL)
    for i, c in enumerate((MELON, INK, TEAL, PINK, JADE)):
        x = -.16+i*.075
        z = .07*(-1)**i
        tip = (2.4*x, height + (.49,.68,.37,.53,.39)[i], 1.4*z)
        p.rod("Pen", (.5*x, .25, z), tip, .045, c)
        p.ball("Cap", tip, .098, MILK)


def speakers(parent, pos):
    g = parent.sub("Radio", pos)
    g.tablet("Bakelite", (0, .577, 0), (1.89, 1.12, .7), .12, MELON)
    g.disk("Speaker", (-.36, .56, .374), .4, .08, CREAM, "z")
    g.disk("Cone", (-.36, .56, .417), .321, .057, RUSSET, "z")
    g.disk("Dust cap", (-.36, .56, .451), .173, .038, WALNUT, "z")
    g.box("AM FM", (.452, .833, .36), (.72, .203, .04), INK)
    g.box("Needle", (.55, .833, .39), (.047, .186, .014), SUN)
    for x in (.27, .624):
        g.disk("Dial", (x, .406, .409), .143, .11, CREAM, "z")
    g.rod("Aerial", (-.52, 1.04, 0), (-1.08, 1.94, 0), .021, STEEL)
    g.ball("Tip", (-1.08, 1.94, 0), .078, INK)


def task_lamp(parent, pos, rot=O, tint=SUN, on=True):
    l = parent.sub("Anglepoise", pos, rot)
    l.disk("Rubber sole", (0, .021, 0), .405, .042, INK)
    l.disk("Foot", (0, .101, 0), .43, .118, STEEL)
    l.disk("Pivot", (0, .233, 0), .138, .17, INK)
    l.disk("Pad", (0, .173, 0), .371, .086, tint)
    for a, b in (((0, .11, 0), (-.46, 1.47, 0)), ((-.46, 1.47, 0), (.52, 2.33, 0))):
        for z in (-.074, .074):
            l.rod("Arm", (a[0], a[1], z), (b[0], b[1], z), .051, STEEL)
        l.disk("Rivet", b, .12, .26, INK, "z")
        l.disk("Cap", b, .065, .27, CREAM, "z")
    shade = l.sub("Shade", (.68, 2.246, 0), (16, 0, 36))
    shade.disk("Socket", (0, .042, 0), .17, .347, tint)
    shade.ball("Dome", (0, -.305, 0), (.908, .706, .908), tint)
    shade.disk("Flare", (0, -.45, 0), .48, .214, tint)
    shade.disk("Rim", (0, -.57, 0), .5, .06, CREAM)
    bulb = shade.ball("Light", (0, -.601, 0), (.54, .32, .54), MILK, mat="glow" if on else "paint")
    if on:
        bulb.bulb(power=.42, radius=5.6)


def wall_clock(parent, pos, rim=MELON):
    g = parent.sub("Wall clock", pos)
    g.disk("Case", O, 1.115, .285, rim, "z")
    g.disk("Dial", (0, 0, .155), .991, .05, MILK, "z")
    # Overlapping chords leave the dial below the rolled lip.
    for i in range(32):
        a = radians(i*11.25)
        g.box("Enamel lip", (1.024*sin(a), 1.024*cos(a), .207),
              (.208, .146, .146), rim, (0, 0, -i*11.25))
    g.disk("Spindle", (0, 0, .211), .112, .062, INK, "z")
    for i in range(12):
        a = radians(i * 30)
        g.box("Hour", (.804*sin(a), .804*cos(a), .186),
              (.069, .184 if i%3==0 else .089, .026), TEAL, (0, 0, -i*30))
    g.rod("Hour hand", (0, 0, .217), (-.399, .291, .217), .035, INK)
    g.rod("Minute hand", (0, 0, .228), (.39, .613, .228), .028, INK)
    g.box("Seconds", (0, .299, .253), (.036, .925, .018), POPPY)
    g.disk("Pin", (0, 0, .246), .088, .06, MELON, "z")


def postage(parent, pos, w, h, rot=O):
    g = parent.sub("Bay poster", pos, rot)
    g.box("Oak", O, (w+.163, h+.163, .185), OAK)
    g.box("Matting", (0, 0, .1), (w, h, .04), MILK)
    g.box("Sky", (0, .078*h, .136), (.88*w, .72*h, .027), MINT)
    g.disk("Sun", (.13*w, .199*h, .16), min(w,h)*.192, .028, MELON, "z")
    g.ball("Island", (-.14*w, .08*h, .185), (.59*w, .156*h, .035), TEAL)
    g.box("Bay", (0, -.105*h, .203), (.88*w, .36*h, .026), BLUE)
    for i in range(3):
        g.box("Ripple", (.107*w+.08*(-1)**i, .016*h-i*.077*h, .228),
              ((.25-i*.064)*w, .032*h, .021), ICE)
    word = g.box("Caption", (0, -.375*h, .145), (.796*w, .135*h, .023), MILK)
    word.sign("PICO BAY", INK, aspect=.796*w/(.135*h))
