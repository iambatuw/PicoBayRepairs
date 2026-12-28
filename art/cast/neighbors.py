# Modeling proof from Cast.luau output. Coordinates map Roblox XYZ to Blender X,-Z,Y.
import bpy, bmesh, math, sys
from pathlib import Path
from mathutils import Matrix, Vector

folder = Path.cwd() / "art/cast"
proofs = {}
with (folder / "team.txt").open(encoding="utf-8-sig") as f:
    for line in f:
        row = line.split()
        if row[0] == "SCENE":
            scene = row[1]
            proofs[scene] = []
        elif row[0] == "SHAPE":
            kind, paint, alpha = row[1],row[2],float(row[3])
            dims = [float(x) for x in row[4:7]]
            pos = Vector([float(x) for x in row[7:10]])
            right = Vector([float(x) for x in row[10:13]])
            up = Vector([float(x) for x in row[13:16]])
            forward = Vector([float(x) for x in row[16:19]])
            basis = Matrix([right,up,forward]).transposed().to_4x4()
            scale = Matrix.Diagonal((*dims,1))
            mat = Matrix.Translation(pos) @ basis @ scale
            proofs[scene].append((kind,paint,alpha,mat," ".join(row[19:])))

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine='CYCLES'
sc.render.threads_mode='FIXED'
sc.render.threads=8
sc.cycles.samples=6 if "--final" in sys.argv else 2
sc.cycles.use_denoising="--no-denoise" not in sys.argv
if not sc.cycles.use_denoising:
    sc.cycles.samples=24
sc.cycles.max_bounces=2
sc.cycles.diffuse_bounces=1
sc.cycles.glossy_bounces=1
sc.render.resolution_percentage = 100
sc.view_settings.view_transform='Standard'
sc.world=bpy.data.worlds.new('Daylight')
sc.world.use_nodes=True
sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.71,.84,1,1)
sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.72
camera=bpy.data.cameras.new("Proof")
cam=bpy.data.objects.new('Camera',camera)
sc.collection.objects.link(cam)
camera.type='ORTHO'
sc.camera=cam
sunData=bpy.data.lights.new("Key",'SUN')
sun=bpy.data.objects.new("Southwest",sunData)
sc.collection.objects.link(sun)
sun.location=(-7,-12,11)
sun.rotation_euler=(-sun.location).to_track_quat('-Z','Y').to_euler()
sunData.energy=2.12
sunData.angle=.46
sunData.color=(1,.86,.711)
mats={}
def paintMat(hex):
    if hex not in mats:
        p=bpy.data.materials.new(hex)
        col=[(int(hex[j:j+2],16)/255)**2.2 for j in (0,2,4)]
        p.diffuse_color=(*col,1)
        p.use_nodes=True
        bs=p.node_tree.nodes.get("Principled BSDF")
        bs.inputs['Base Color'].default_value=(*col,1)
        bs.inputs['Roughness'].default_value=.528
        bs.inputs['Specular IOR Level'].default_value=.221
        mats[hex]=p
    return mats[hex]

meshes={}
def shape(kind):
    if kind not in meshes:
        tmp=bmesh.new()
        if kind=='ball':
            bmesh.ops.create_uvsphere(tmp,u_segments=24,v_segments=16,radius=.5)
            for f in tmp.faces: f.smooth=True
        elif kind=='tube':
            bmesh.ops.create_cone(tmp,cap_ends=True,cap_tris=False,segments=20,radius1=.5,radius2=.5,depth=1,matrix=Matrix.Rotation(math.pi/2,4,'Y'))
            for f in tmp.faces: f.smooth=len(f.verts)==4
        else:
            bmesh.ops.create_cube(tmp,size=1)
        data=bpy.data.meshes.new(kind)
        tmp.to_mesh(data)
        tmp.free()
        data.materials.append(paintMat('FFFFFF'))
        meshes[kind]=data
    return meshes[kind]

axis=Matrix.Rotation(math.pi/2,4,'X')

# Apply the same substitutions as Sculpt.luau. The mock exports native parts.
forms = {"Face":"Face", "Sweep":"Lock", "Sleeve":"Cloth", "Pants":"Cloth", "Trouser":"Cloth"}
if "--sculpt" in sys.argv:
    with bpy.data.libraries.load(str(Path.cwd()/"build/CoastalForms.blend")) as (source, target):
        target.meshes = sorted(set(forms.values()))
    for mesh in target.meshes:
        # Roblox fits each mesh's bounding box to the original part.
        mesh.transform(axis.inverted())
        low = Vector([min(v.co[i] for v in mesh.vertices) for i in range(3)])
        high = Vector([max(v.co[i] for v in mesh.vertices) for i in range(3)])
        mesh.transform(Matrix.Diagonal((*[1/d for d in high-low],1)) @ Matrix.Translation(-(low+high)/2))
        meshes[mesh.name] = mesh

# Pico Bay's display shelves, measured in studs.
def piece(name,shape_id,hex,transform):
    if "--sculpt" in sys.argv and shape_id=="ball" and name in forms:
        shape_id=forms[name]
    obj=bpy.data.objects.new(name,shape(shape_id))
    sc.collection.objects.link(obj)
    obj.matrix_world=transform
    obj.material_slots[0].link='OBJECT'
    obj.material_slots[0].material=paintMat(hex)
    return obj

def plank(x,y,z,w,d,h,color,bevel=.035):
    obj=piece("Shelf","box",color,Matrix.Translation((x,y,z)))
    obj.data=obj.data.copy()
    obj.data.transform(Matrix.Diagonal((w,d,h,1)))
    if bevel:
        mod=obj.modifiers.new("Roundover","BEVEL")
        mod.width=bevel
        mod.segments=4
        mod.harden_normals=True
    obj.visible_shadow=False
    return obj

font_path=Path("C:/Windows/Fonts/seguibl.ttf")
if not font_path.exists():
    font_path=Path("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf")
font=bpy.data.fonts.load(str(font_path))
def sign(name,x,z,color):
    curve=bpy.data.curves.new(name,'FONT')
    curve.body=name
    curve.font=font
    curve.align_x='CENTER'
    curve.align_y='CENTER'
    curve.extrude=.017
    curve.bevel_depth=.005
    curve.size=.91
    curve.space_character=1.035
    curve.materials.append(paintMat(color))
    obj=bpy.data.objects.new(name,curve)
    sc.collection.objects.link(obj)
    obj.location=(x,-1.615,z)
    obj.rotation_euler.x=math.pi/2

width=22.8
height=15
origin=-width/2
blue='103955'
cream='FFF5DC'
for j,(left,right,tiers,front,back) in enumerate([
        (-11.4,3.8,2,blue,'A2E1DC'),
        (3.8,7.6,2,'FFB532','FFE5AF'),
        (7.6,11.4,3,'116B70','ABE3F7')]):
    center=(left+right)/2
    span=right-left
    plank(center,2.65,7.5,span,.3,16,back)
    for t in range(tiers):
        z=height/tiers*t
        plank(center,-.1,z+.57,span,3,1.14,front,.07)
        plank(center,-.1,z+1.18,span,3,.12,cream)
        plank(center,-.1,z+1.075,span,3.02,.05,'FA8154',.01)
for x in (-11.35,3.8,7.6,11.35):
    plank(x,.55,7.95,.185,3.7,14,cream)
for n in range(38):
    plank(-11.1+n*.6,-1.55,15.36,.601,.21,1.14,cream if n%2 else 'FF6746',.1)

for i,(name,actor) in enumerate(proofs.items()):
    x=origin+(i%4+.5)*3.8 if i<8 else 5.7 if i<10 else 9.5
    z=(1-i//4)*7.5 if i<8 else (9-i)*7.5 if i<10 else (12-i)*5
    sign(name,x,z+.555,blue if 8<=i<=9 else cream)
    scale=(1.64,1.97,1.69)[i-10] if i>=10 else 1
    yaw=(.17,.13,-.11,-.22,.25,.12,-.12,-.12,-.19,.16,-.14,.18,-.19)[i]
    world=Matrix.Translation((x,0,z+1.24))@Matrix.Rotation(yaw,4,'Z')@Matrix.Scale(scale,4)@axis
    for kind,paint,alpha,mat,label in actor:
        if alpha>.5:
            piece(label,kind,paint,world@mat)

cam.location=(0,-30,10.1)
cam.rotation_euler=(Vector((0,-1,7.51))-cam.location).to_track_quat('-Z','Y').to_euler()
camera.ortho_scale=width
sc.render.resolution_x,sc.render.resolution_y=(1824,1200) if "--final" in sys.argv else (912,600)
for x in (-11.11,-7.6,-3.8,0,3.53,4.07,7.33,7.9,11.1):
    for t in range(3 if x>7.6 else 2):
        z=.541+t*(5 if x>7.6 else 7.5)
        piece('Brass','ball','EDAB43' if not 3.8<x<7.6 else 'AE581C',
              Matrix.Translation((x,-1.6,z))@Matrix.Diagonal((.188,.083,.188,1)))
        slot=plank(x,-1.642,z,.124,.011,.028,'914A2C',.003)
        slot.rotation_euler.y=x*2+z
rim=sun.copy()
rim.data=sun.data.copy()
sc.collection.objects.link(rim)
rim.location=(7,4,9)
rim.rotation_euler=(-rim.location).to_track_quat('-Z','Y').to_euler()
rim.data.color=(1,.88,.78)
rim.data.energy=.8
sc.render.filepath=str(Path.cwd()/('docs/neighbors.png' if "--final" in sys.argv else 'build/shelf.png'))
if "--sculpt" in sys.argv:
    bpy.ops.wm.save_as_mainfile(filepath=str(Path.cwd()/"build/Neighbors.blend"),compress=True)
bpy.ops.render.render(write_still=True)
