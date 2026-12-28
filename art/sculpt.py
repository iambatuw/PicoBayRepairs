"""Blender 5.x. Generate the reusable meshes in a new, isolated scene.
Run with blender -b -t 6 -P art/sculpt.py. No scene data is cleared.
"""
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector
from random import Random
from math import sin, cos, exp, atan2

root = Path(__file__).resolve().parents[1]
scene = bpy.data.scenes.new("Pico Bay • coastal forms")
output = ["-- Generated in Blender by art/sculpt.py. Coordinates in ten-thousandths.", "return {"]
def bake(key, bm, offset, colors):
    mesh = bpy.data.meshes.new(key)
    bmesh.ops.triangulate(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    assert not mesh.validate()
    mesh.update()
    ob = bpy.data.objects.new(key, mesh)
    scene.collection.objects.link(ob)
    ob.location = offset
    for index, color in enumerate(colors):
        mat=bpy.data.materials.new(key+str(index))
        mat.diffuse_color=(*color,1)
        mat.use_nodes=True
        mat.node_tree.nodes.get("Principled BSDF").inputs["Base Color"].default_value=(*color,1)
        mesh.materials.append(mat)
    coords=[]
    triangles=[]
    for vertex in mesh.vertices:
        x,y,z = vertex.co
        coords.extend([round(n*10000) for n in (x,z,-y)])
    for poly in mesh.polygons:
        poly.use_smooth=True
        triangles.extend(v+1 for v in poly.vertices)
        triangles.append(poly.material_index+1)
    output.append("\t"+key+" = {")
    for name, values, width in [("points",coords,30),("faces",triangles,32)]:
        output.append("\t\t"+name+" = [[")
        for i in range(0,len(values),width):
            output.append(" ".join(map(str,values[i:i+width])))
        output.append("]],")
    output.append("\t},")
    print(key, len(mesh.vertices),len(mesh.polygons))

# Retain attachment positions around the eyes and the lip line.
bm=bmesh.new()
bmesh.ops.create_uvsphere(bm,u_segments=48,v_segments=32,radius=1)
for vert in bm.verts:
    x,y,z=vert.co
    front=max(0,-y)
    def relief(cx,cz,rx,rz):
        return exp(-((abs(x)-cx)/rx)**2-((z-cz)/rz)**2)
    cheek=.033*relief(.53,-.24,.23,.18)
    brow=.024*relief(.39,.15,.24,.10)
    socket=.029*relief(.38,-.06,.19,.12)
    bridge=.042*relief(0,-.11,.066,.21)
    chin=.035*relief(0,-.61,.29,.15)
    vert.co=(x*(1-.15*max(0,-z-.26)**1.3),y-front*(cheek+brow+bridge+chin-socket),z)
bake("Face",bm,(-2.4,0,1),[(.77,.42,.23)])

# One spray of coastal leaves. The core and leaf tips overlap to
# preserve canopy mass as the tree recedes into the background.
rng=Random(53)
bm=bmesh.new()
bmesh.ops.create_icosphere(bm,subdivisions=2,radius=.84)
for v in bm.verts:
    v.co*=rng.uniform(.85,1.07)
for face in bm.faces:
    face.material_index=1 if face.calc_center_median().z>.2 else 0
for i in range(55):
    angle=i*2.39996
    z=1-2*(i+.5)/55
    side=(1-z*z)**.5
    n=Vector((side*cos(angle),side*sin(angle),z))
    tangent=Vector((-sin(angle),cos(angle),0))
    across=n.cross(tangent)
    spin=rng.uniform(-1.2,1.2)
    d=(.76*n+cos(spin)*tangent+sin(spin)*across+Vector((0,0,.21))).normalized()
    w=d.cross(n).normalized()
    start=n*rng.uniform(.56,.65)
    end=start+d*rng.uniform(.41,.71)
    mid=(start+end)*.5
    ridge=mid+n*.077
    span=rng.uniform(.10,.17)
    pts=[bm.verts.new(pt) for pt in (start,mid-d*.085+w*span,mid+d*.096+w*span*.76,
                                     end,mid+d*.08-w*span*.82,mid-d*.064-w*span,
                                     ridge,mid-n*.012)]
    shade=rng.choice((1,2,2,3)) if z>-.2 else rng.choice((0,1,1,2))
    for j in range(6):
        for cap in (6,7):
            face=bm.faces.new((pts[j],pts[(j+1)%6],pts[cap]))
            face.normal_update()
            if (face.normal.dot(n)<0)==(cap==6):
                face.normal_flip()
            face.material_index=shade if cap==6 else max(0,shade-1)
bake("Spray",bm,(.4,0,1),[(.034,.22,.079),(.063,.36,.115),(.153,.51,.123),(.34,.66,.163)])
# Tapered cloth with a gathered edge. Longitudinal folds relax over the joint.
bm=bmesh.new()
bmesh.ops.create_uvsphere(bm,u_segments=20,v_segments=16,radius=1)
for vert in bm.verts:
    x,y,z=vert.co
    angle=atan2(y,x)
    envelope=(1-z*z)**.25
    weight=(.89+.12*z+.044*sin(6*angle+z*1.3)+.029*cos(4*angle-z))
    fold=.08*exp(-((z+.67)/.13)**2)-.042*exp(-((z+.49)/.1)**2)
    crease=.068*sin(13*z+2*cos(angle))*exp(-((z-.32)/.27)**2)
    r=envelope*(weight+fold+crease)
    vert.co=(r*cos(angle),r*sin(angle),z)
bake("Cloth",bm,(2.6,0,1),[(.025,.31,.32)])
bm=bmesh.new()
bmesh.ops.create_uvsphere(bm,u_segments=16,v_segments=12,radius=1)
for vert in bm.verts:
    x,y,z=vert.co
    angle=atan2(y,x)
    r=(1-z*z)**.118*(.86-.21*z+.055*sin(5*angle+z*.5)+.031*cos(7*angle-z))
    vert.co=(z,r*sin(angle),r*cos(angle)+.12*(1-z*z))
# The transformed major axis runs along X in both Blender and Roblox.
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
bake("Bark",bm,(.2,0,3.2),[(.27,.105,.047)])
# Curved locks narrow towards the temple. Keep local +Z at the root.
bm=bmesh.new()
bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=12,radius=1)
for v in bm.verts:
    x,y,z=v.co
    v.co=(x*(.81+.36*z)+.29*(1-z*z), y-.19*(1-z*z), z)
bake("Lock",bm,(4,0,1),[(.13,.06,.03)])

# Concentric loops from the underside to the floor of a cross recess.
# Include the re-entrant corners exactly so the wings have parallel sides.
from math import pi
corner=atan2(.03,.119)
angles=[i*pi/2+a for i in range(4) for a in
        (0,corner,pi/8,pi/4,3*pi/8,pi/2-corner)]
for key,offset in (("Fastener",0),("Slotted",.5)):
    bm=bmesh.new()
    loops=[]
    for radius,height in ((.1645,-.05),(.1645,.018),(.157,.032),(.142,.05),(None,.05),(None,.018)):
        ring=[]
        for a in angles:
            x,y=cos(a),sin(a)
            r=radius or min(.119/max(abs(x),abs(y)),.03/max(.0001,min(abs(x),abs(y))))
            if not radius and key=="Slotted":
                r=min(.119/max(.0001,abs(x)),.03/max(.0001,abs(y)))
            ring.append(bm.verts.new((x*r,y*r,height)))
        if loops:
            prev=loops[-1]
            for j in range(len(ring)):
                bm.faces.new((prev[j-1],prev[j],ring[j],ring[j-1]))
        loops.append(ring)
    bm.faces.new(list(reversed(loops[0])))
    bm.faces.new(loops[-1])
    bake(key,bm,(0,offset,0),[(.56,.63,.72)])
output.append("}")
(root/"src/client/CoastalForms.luau").write_text("\n".join(output)+"\n",encoding="utf8")
(root/"build").mkdir(exist_ok=True)
bpy.context.window.scene = scene
bpy.ops.wm.save_as_mainfile(filepath=str(root/"build/CoastalForms.blend"), compress=True, copy=True)
