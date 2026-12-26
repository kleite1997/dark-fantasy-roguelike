"""
SERIS VAUN   /   THE LANTERN WARDEN   /   HERO PORTRAIT
Blender 4.x | Scripting > New > paste > Run Script. Start with a fresh file.
Clears the scene. Uses no external textures, fonts or add-ons.
Default portrait: 1440 px high with transparent background and Freestyle ink.
Set GAME_LOD = True for the reduced mesh before running. Run in a new file.
Frame 1 is the hero pose. The rest position remains 1.70 m tall.
Idle 1-40, attack 41-84, scythe at 56. Vigil's custom property is Reap.
The amber eyes and complexion are generated and packed into the blend.
Save the blend after running to keep the scene and generated paint.

Read from the supplied rear portrait and five-view turnaround
* Dusty ash-rose hair #D1B9B3, heavy swept left fringe and long gathered waves.
* Amber eyes #E4A347, crossed scar on her right cheek, bell and wine bow.
* Oxblood coat #782F40, upright collar, brass piping and stepped, torn tails.
* Warm ivory #F0DBCB underblouse, knot, twin tassels and distressed tabard.
* Soot-black right shoulder bell #463A40, aged brass #DAA05D rims and chimes.
* Closed lid over a flame on the pauldron, tabard and chain-draped back.
* Dark leather #503B3B boots and straps, blue-green lantern on anatomical LEFT.
* Vigil in her right hand, bell guard over a narrow, curved single blade.
The scythe is not pictured. The same blade swings out as the haft telescopes.
"""
import bpy, bmesh, tempfile
from math import sin, cos, pi, radians
from mathutils import Vector as V, Matrix
from pathlib import Path
import numpy as np
from collections import Counter

# 01 | Scene and user settings. +Z up, -Y front, character left is +X.
RENDER = True
PREVIEW_DIR = ""   # Empty uses the saved blend's folder or your home folder.
PREVIEW_SIZE = 1440
GAME_LOD = False   # True selects the economical mesh. Same rig and materials.
INK_PASS = True   # Freestyle at render time. Hull outlines remain in the viewport.
AUTO_UV = True
HEAT_BIND = True
ctx, data, ops = bpy.context, bpy.data, bpy.ops
sc = ctx.scene
if ctx.object and ctx.object.mode != 'OBJECT':
    ops.object.mode_set(mode='OBJECT')
for o in list(sc.objects):
    if len(o.users_scene)>1:
        for c in list(o.users_collection):
            if c==sc.collection or c in list(sc.collection.children_recursive):
                c.objects.unlink(o)
    else:
        data.objects.remove(o, do_unlink=True)
for marker in list(sc.timeline_markers):
    sc.timeline_markers.remove(marker)
for c in list(sc.collection.children):
    if c.name.startswith("SV |") and not c.all_objects:
        sc.collection.children.unlink(c)
sc.unit_settings.system='METRIC'
sc.unit_settings.scale_length=1
sc.unit_settings.length_unit='METERS'
sc.render.engine='BLENDER_EEVEE_NEXT' if (4,2,0)<=bpy.app.version<(5,0,0) else 'BLENDER_EEVEE'
sc.view_settings.view_transform='Standard'
sc.view_settings.look='None'
sc.view_settings.exposure=0
sc.view_settings.gamma=1
sc.render.use_compositing=sc.render.use_sequencer=sc.render.use_border=False
sc.render.film_transparent=True
sc.render.fps=24
sc.render.fps_base=1
sc.frame_start,sc.frame_end=1,84
sc.frame_set(1)
groups={}
for k in ('Body','Portrait','Hair','Coat','Leather','Insignia','Bells','Lantern','Vigil','Rig','Studio'):
    c=data.collections.new("SV | "+k)
    sc.collection.children.link(c)
    groups[k]=c
def select(objs,active):
    ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    ctx.view_layer.objects.active=active

# 02 | Eevee cel shader. Palette entries use display sRGB.
def rgb(h):
    def linear(c):
        return c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4
    return tuple(linear(int(h[i:i+2],16)/255) for i in (0,2,4))+(1.,)
M={}
def color(name,hi,mid=None,lo=None,edge='D8AB91'):
    m=M[name]=data.materials.new('SV / '+name)
    m.diffuse_color=rgb(hi)
    m.use_nodes=True
    nt=m.node_tree
    nt.nodes.clear()
    def node(t,x,y):
        n=nt.nodes.new('ShaderNode'+t)
        n.location=x,y
        return n
    link=nt.links.new
    out=node('OutputMaterial',700,0)
    em=node('Emission',490,0)
    link(em.outputs[0],out.inputs[0])
    em.inputs[0].default_value=rgb(hi)
    if mid:
        # Keep the albedo swatches. Purple in occlusion, peach key on the
        # light-facing side. A narrow, controlled two-value terminator.
        hair=name in {'Ash','Curl','Silk'}
        cloth=name in {'Wine','Velvet','Ivory','Lining','Edge','Pants','Belt','Hide'}
        metal=name in {'Brass','Iron','Steel','Braid'}
        def blend(x,y,f):
            return tuple(i*(1-f)+j*f for i,j in zip(x,y))
        def curve(socket,stops,x,y):
            node0=node('ValToRGB',x,y)
            ramp=node0.color_ramp
            ramp.interpolation='LINEAR'
            for i,(p,c) in enumerate(stops):
                el=ramp.elements[i] if i<2 else ramp.elements.new(p)
                el.position=p
                el.color=rgb(c) if isinstance(c,str) else c
            link(socket,node0.inputs[0])
            return node0.outputs[0]
        def fx(source,other,op,f,x,y):
            n=node('MixRGB',x,y)
            n.blend_type=op
            if isinstance(f,(float,int)):
                n.inputs[0].default_value=f
            else:
                link(f,n.inputs[0])
            link(source,n.inputs[1])
            if isinstance(other,tuple):
                n.inputs[2].default_value=other
            else:
                link(other,n.inputs[2])
            return n.outputs[0]
        tc=node('TexCoord',-1300,620)
        geom=node('NewGeometry',-1320,310)
        d=node('BsdfDiffuse',-740,80)
        d.inputs[0].default_value=(1,1,1,1)
        toon=node('ShaderToRGB',-520,80)
        link(d.outputs[0],toon.inputs[0])
        # Diffuse irradiance establishes the cel break. No stochastic cast
        # shadows on the key. Retain the normal and light response of folds.
        night=blend(rgb(lo),rgb('6F405D' if hair or name=='Skin' else '3A1836'),.23)
        shade=blend(rgb(mid),rgb('865173' if hair or name=='Skin' else '492343'),.26)
        key=rgb(hi)
        hit=.635 if hair else (.58 if cloth else .53)
        shade_lo=blend(night,shade,.32)
        base=curve(toon.outputs[0],[(.13,shade_lo),(hit-.012,shade),(hit,key),
                       (.97,tuple(v*1.31 for v in key[:3])+(1,))],-215,170)
        xyz=node('SeparateXYZ',-984,660)
        link(tc.outputs['Object'],xyz.inputs[0])
        fres=node('LayerWeight',-620,-190)
        if cloth:
            gradient=curve(xyz.outputs['Z'],[(.09,'E6C1D5'),(.41,'DDA7C1'),
                     (.74,'FFE6E1'),(1.0,'C698C2')],-585,690)
            base=fx(base,gradient,'MULTIPLY',.41,80,330)
            # Quiet hand-wash variation on broad areas of woven fabric.
            grain=node('TexNoise',-550,1060)
            grain.inputs['Scale'].default_value=9
            grain.inputs['Detail'].default_value=3
            link(tc.outputs['Object'],grain.inputs['Vector'])
            base=fx(base,grain.outputs[0],'OVERLAY',.18,308,380)
        if name=='Skin':
            # Cast edge of the chin on the throat, independent of noisy
            # screen-space contact shadows on the fringe and eyelids.
            neckZ=node('Math',-800,910)
            neckZ.operation='MULTIPLY'
            neckZ.inputs[1].default_value=.5
            link(xyz.outputs['Z'],neckZ.inputs[0])
            under=curve(neckZ.outputs[0],[(.63,'FFFFFF'),(.716,'FFFFFF'),(.719,'CF8191'),
                       (.735,'B3586E'),(.75,'F7D6C8')],-322,755)
            base=fx(base,under,'MULTIPLY',.85,214,220)
        if metal:
            black='000000'
            light='FFF0BB' if name in {'Brass','Braid'} else 'CEC4D4'
            band=curve(fres.outputs['Facing'],[(0,black),(.10,black),(.152,light),
                       (.19,'B08470' if name=='Brass' else '776174'),(.216,black),
                       (.54,black),(.59,'624854'),(.61,black)],-160,-230)
            base=fx(base,band,'ADD',.51 if name=='Brass' else .25,155,0)
        if hair:
            # Painted shine ribbon on the head in bind coordinates, curved
            # around the crown. The normal term breaks it into separate gleams.
            bias=node('Math',-780,670)
            bias.operation='MULTIPLY'
            link(xyz.outputs['X'],bias.inputs[0])
            link(xyz.outputs['X'],bias.inputs[1])
            arc=node('Math',-550,610)
            arc.operation='MULTIPLY_ADD'
            link(bias.outputs[0],arc.inputs[0])
            arc.inputs[1].default_value=2.15
            link(xyz.outputs['Z'],arc.inputs[2])
            norm=node('VectorMath',-960,320)
            norm.operation='DOT_PRODUCT'
            norm.inputs[1].default_value=(-.63,-.69,.36)
            link(geom.outputs['Normal'],norm.inputs[0])
            wave=node('Math',-332,590)
            wave.operation='MULTIPLY_ADD'
            link(norm.outputs['Value'],wave.inputs[0])
            wave.inputs[1].default_value=.014
            link(arc.outputs[0],wave.inputs[2])
            frac=node('Math',-139,604)
            frac.operation='MULTIPLY'
            frac.inputs[1].default_value=.5
            link(wave.outputs[0],frac.inputs[0])
            band=curve(frac.outputs[0],[(.79,'000000'),(.8105,'000000'),(.814,'AC786F'),
                    (.815,'FFEAC5'),(.819,'FAD5BA'),(.8198,'704451'),(.824,'000000')],70,600)
            mask=node('MapRange',-203,1000)
            link(norm.outputs['Value'],mask.inputs[0])
            mask.inputs['From Min'].default_value=.26
            mask.inputs['From Max'].default_value=.99
            mask.inputs['To Max'].default_value=.48
            base=fx(base,band,'ADD',mask.outputs[0],400,480)
        # Cool rim on the dark side. Gold light at the top edges.
        rim=curve(fres.outputs['Facing'],[(.61,'000000'),(.74,'40253B'),
                    (.81,'FDAC8A'),(.96,'FFEDD6')],90,-420)
        base=fx(base,rim,'ADD',.43 if hair else (.31 if metal else .16),648,170)
        # Turquoise contact light with a finite falloff in world space.
        if cloth or metal or name in {'Rope','Skin'}:
            lamp=node('TexCoord',82,-800)
            lamp.label='Lantern reference'
            dist=node('VectorMath',284,-745)
            dist.operation='LENGTH'
            link(lamp.outputs['Object'],dist.inputs[0])
            spill=curve(dist.outputs['Value'],[(0,'64FFEC'),(.061,'36B8AB'),
                   (.116,'165F6B'),(.20,'000000')],540,-620)
            base=fx(base,spill,'ADD',.33,854,0)
        em.location=1110,50
        out.location=1330,50
        link(base,em.inputs[0])
    return m
for entry in """Skin F9D6C7 E9AC9C B87571
Ash D1B9B3 B09595 765659
Curl BFA6A2 9A7B7B 67474F
Silk E7D3CB D1B9B3 9A7A7A
Wine 782F40 5C2232 371522
Velvet 632535 4C1B29 32161D
Lining 481B28 371320 260F17
Edge 995564 773A4A 5D2337
Ivory F0DBCB D4B8AC AB8B85
Rope EACDAB CDAE90 966D55
Brass DAA05D B47740 63361F FFE8B6
Braid E9B87A C48F55 9F6643
Iron 51434A 372D33 231C26
Pants 493639 392931 241A20
Hide 503B3B 39282C 24191D
Belt 634C49 4E3837 302125
Steel BAB3BA 847A86 48404D
EdgeLight F5E3D8
Ink 261419
Hull 381D26
Scar B76761
Amber E4A347
Pale FFF8ED
Enamel 285A5A 163B3B 12222A
Glass 37C7B5
Fire A0FFF2
Flare EBFFFF""".splitlines():
    color(*entry.split())
M['Hull'].use_backface_culling=True
# 03 | Primitives in bind space. 'bind' holds a socket or skinning chain.
mount, budget, parts = {}, {}, []
def mesh(label,verts,faces,mat,bind,group=None,line=0,smooth=True,
         solid=0,mirror=False,sub=0,orient=True,indices=None):
    g=group or section
    name=g+' | '+label
    me=data.meshes.new(name)
    me.from_pydata(verts,[],faces)
    me.update()
    o=data.objects.new(name,me)
    groups[g].objects.link(o)
    parts.append(o)
    mount[o]=bind
    budget[o]=g
    for key in ([mat] if isinstance(mat,str) else mat):
        me.materials.append(M[key])
    for i,p in enumerate(me.polygons):
        p.use_smooth=smooth
        if indices is not None:
            p.material_index=indices[i]
    if orient:
        bm=bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(me)
        bm.free()
    if mirror:
        mod=o.modifiers.new('Bilateral seam','MIRROR')
        mod.use_clip=True
        mod.merge_threshold=.00005
    if sub:
        mod=o.modifiers.new('Quad refinement','SUBSURF')
        mod.levels=mod.render_levels=sub
    if solid:
        mod=o.modifiers.new('Cloth gauge','SOLIDIFY')
        mod.thickness=solid
        mod.offset=-1
        if label.startswith(('Cape coat',)):
            me.materials.append(M['Lining'])
            mod.material_offset=len(me.materials)-1
            mod.material_offset_rim=1
    if line and (not GAME_LOD or g in {'Bells','Vigil'}):
        me.materials.append(M['Hull'])
        mod=o.modifiers.new('Ink | inverted hull','SOLIDIFY')
        mod.thickness=line*.64
        mod.offset=1
        mod.use_flip_normals=True
        mod.use_rim=False
        mod.material_offset=len(me.materials)-1
    return o
def bridge(a,b,closed=True):
    return [(a[i],a[(i+1)%len(a)],b[(i+1)%len(a)],b[i])
            for i in range(len(a)-int(not closed))]
def strip(label,rows,mat,bind,closed=False,caps=False,**kw):
    verts,faces,last=[],[],[]
    for row in rows:
        cur=list(range(len(verts),len(verts)+len(row)))
        if last:
            faces.extend(bridge(last,cur,closed))
        elif caps:
            faces.append(cur[::-1])
        verts+=row
        last=cur
    if caps:
        faces.append(last)
    return mesh(label,verts,faces,mat,bind,**kw)

# Sectioned cylinder with quad end caps. Profiles run from foot to crown.
def barrel(label,profile,mat,bind,n=12,half=False,**kw):
    verts,faces=[],[]
    cols=n//2+1 if half else n
    for j,(z,x,y,w,d) in enumerate(profile):
        for i in range(cols):
            a=2*pi*i/n
            verts.append((x+w*sin(a),y-d*cos(a),z))
        if j:
            faces+=bridge(list(range((j-1)*cols,j*cols)),
                          list(range(j*cols,(j+1)*cols)),not half)
    for start in [0,len(verts)-cols]:
        ring=list(range(start,start+cols))
        if half and cols%2:
            ring.append(len(verts))
            verts.append((V(verts[start])+V(verts[start+cols-1]))*.5)
        while len(ring)>4 and len(ring)%2==0:
            faces.append([ring[-1],ring[0],ring[1],ring[2]])
            ring=ring[2:]
        faces.append(ring)
    return mesh(label,verts,faces,mat,bind,mirror=half,**kw)
def bead(label,p,r,mat,bind,n=8,**kw):
    x,y,z=p
    a,b,c=r
    return barrel(label,[(z+c*sin(t),x,y,a*cos(t),b*cos(t))
                  for t in (-1.32,-.53,.32,1.26)],mat,bind,n,**kw)
def rod(label,a,b,r,mat,bind,n=6,**kw):
    a,b=V(a),V(b)
    axis=(b-a).normalized()
    u=axis.orthogonal().normalized()
    v=axis.cross(u)
    rings=[[p+r*(u*cos(i*2*pi/n)+v*sin(i*2*pi/n)) for i in range(n)] for p in (a,b)]
    return strip(label,rings,mat,bind,True,True,**kw)
def badge(label,p,w,h,depth,mat,bind,**kw):
    x,y,z=p
    verts=[(x-w,y,z),(x,y,z-h),(x+w,y,z),(x,y,z+h),(x,y-depth,z),(x,y+depth*.45,z)]
    return mesh(label,verts,[(i,(i+1)%4,j) for i in range(4) for j in (4,5)],
                mat,bind,smooth=False,**kw)
def stroke(label,pts,width,mat,bind,**kw):
    rows=[]
    for i,p in enumerate(pts):
        tangent=V(pts[min(i+1,len(pts)-1)])-V(pts[max(0,i-1)])
        d=V((-tangent.z,0,tangent.x)).normalized()
        r=width[i] if isinstance(width,list) else width
        rows.append([V(p)-d*r,V(p)+d*r])
    return strip(label,rows,mat,bind,orient=False,**kw)
sides=[(1,'.L'),(-1,'.R')]
head='spine.006'
neck='spine.004'
chest='spine.003'
trunk=['spine','spine.001','spine.002',chest]

# 04 | Mirrored skull. Two rectangular holes are bridged into orbital and lip loops.
section='Body'
profile=[
 (1.473,.014,-.065,-.048),(1.485,.037,-.040,.049),
 (1.494,.05,-.026,.064),(1.502,.060,-.015,.076),
 (1.511,.067,-.007,.099),(1.521,.073,.001,.114),
 (1.531,.079,.006,.118),(1.543,.083,.009,.120),
 (1.556,.086,.011,.121),(1.569,.087,.011,.121),
 (1.582,.088,.011,.121),(1.611,.090,.013,.118),
 (1.648,.081,.013,.096),(1.676,.053,.015,.057),
 (1.687,.019,.016,.034)]
vs,fs,grid=[],[],{}
def point(p):
    vs.append(tuple(p))
    return len(vs)-1
def face_y(x,z):
    return -.091+2.85*x*x+.85*(z-1.552)**2
for j,(z,w,y,back) in enumerate(profile):
    for i in range(13):
        if (1<i<5 and 6<j<10) or (i<3 and 1<j<5):
            continue
        a=i*pi/12
        if i<=6:
            x=w*[0,.10,.26,.45,.65,.82,1][i]
            front=[-.082,-.089,-.09,-.091,-.091,-.092,-.092,-.092,
                   -.091,-.091,-.091,-.088,-.070,-.039,-.005][j]
            t=x/w
            depth=front+(y-front)*(.21*t*t+.79*t**8)
            if i==0 and j in [5,6,7,8]:
                depth-={5:.002,6:.007,7:.003,8:.001}[j]
        else:
            x=w*sin(a)
            depth=y-(back-y)*cos(a)
        grid[i,j]=point((x,depth,z))
for i in range(12):
    for j in range(len(profile)-1):
        ids=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
        if all(k in grid for k in ids):
            fs.append([grid[k] for k in ids])
for j in [0,len(profile)-1]:
    mid=point((0,profile[j][2],profile[j][0]))
    for i in range(0,12,2):
        fs.append([mid,grid[i,j],grid[i+1,j],grid[i+2,j]])
eye=[grid[k] for k in [(5,8),(5,9),(5,10),(4,10),(3,10),(2,10),(1,10),(1,9),
                        (1,8),(1,7),(1,6),(2,6),(3,6),(4,6),(5,6),(5,7)]]
def orbit(t,size=1):
    return .038+size*.023*cos(t),1.554+size*(.013*sin(t)+.003*cos(t))
for scale,offset in [(1.15,-.001),(1,-.002),(.86,.0005)]:
    loop=[]
    for i in range(16):
        x,z=orbit(i*pi/8,scale)
        loop.append(point((x,face_y(x,z)+offset,z)))
    fs+=bridge(eye,loop)
    eye=loop
def patch(loop,n,m):
    q={}
    ij=([(i,0) for i in range(n)]+[(n,j) for j in range(m)]+
        [(i,m) for i in range(n,0,-1)]+[(0,j) for j in range(m,0,-1)])
    q.update(zip(ij,loop))
    for j in range(1,m):
        for i in range(1,n):
            q[i,j]=point(V(vs[q[0,j]]).lerp(V(vs[q[n,j]]),i/n))
    for j in range(m):
        for i in range(n):
            fs.append([q[i,j],q[i+1,j],q[i+1,j+1],q[i,j+1]])
patch(eye[10:]+eye[:10],4,4)
lip=[grid[k] for k in [(0,1),(1,1),(2,1),(3,1),(3,2),(3,3),(3,4),(3,5),(2,5),(1,5),(0,5)]]
for size,off in [(1.28,.001),(1,.0026),(.78,.0014)]:
    loop=[]
    for i in range(11):
        t=(i-5)*pi/10
        x=.014*size*cos(t)
        z=1.503+.003*size*sin(t)+.0015*cos(t)**2
        loop.append(point((x,-.091-off+3*x*x,z)))
    fs+=bridge(lip,loop,False)
    lip=loop
patch(lip+[point((0,-.093,1.503))],4,2)
face=mesh('Face | orbital and lip loops',vs,fs,'Skin',head,mirror=True,sub=1)



# 05 | Surface detail tools, brass castings and traced insignia.
def filled(name,pts,key,bone,**kw):
    return mesh(name,pts,[tuple(range(len(pts)))],key,bone,orient=False,**kw)
def tube(name,pts,r,key,bone,n=5,loop=False,**kw):
    pts=list(map(V,pts))
    rows=[]
    u=None
    for i,p in enumerate(pts):
        f=pts[(i+1)%len(pts)] if loop or i+1<len(pts) else p
        b=pts[i-1] if loop or i else p
        t=(f-b).normalized()
        if u is None:
            u=t.orthogonal()
        u=(u-t*u.dot(t)).normalized()
        v=t.cross(u)
        rows.append([p+r*(u*cos(2*pi*j/n)+v*sin(2*pi*j/n)) for j in range(n)])
    if loop:
        return mesh(name,sum(rows,[]),[(i*n+j,i*n+(j+1)%n,((i+1)%len(pts))*n+(j+1)%n,
                   ((i+1)%len(pts))*n+j) for i in range(len(pts)) for j in range(n)],key,bone,**kw)
    return strip(name,rows,key,bone,True,True,**kw)
def linkring(name,center,w,h,wire,bone,angle=0,key='Brass',n=8):
    u=V((cos(angle),sin(angle),0))
    return tube(name,[V(center)+w*cos(t*2*pi/n)*u+V((0,0,h*sin(t*2*pi/n))) for t in range(n)],
                wire,key,bone,3,True)
def lathe(name,p,profile,keys,bone,n=10,axis=(0,0,1),bands=None,**kw):
    d=V(axis).normalized()
    x=d.orthogonal().normalized()
    y=d.cross(x)
    rows=[[V(p)+z*d+r*(x*cos(2*pi*j/n)+y*sin(2*pi*j/n)) for j in range(n)] for z,r in profile]
    ids=[0]+[k for k in bands for _ in range(n)]+[0] if bands else None
    return strip(name,rows,keys,bone,True,True,indices=ids,**kw)
def bell(label,p,r,bone,axis=(0,0,1),n=7):
    # p is the suspension point. Thin flared skirt and recessed dark mouth.
    profile=[(-2.15,.77),(-2.22,1),(-1.96,.98),(-1.78,.78),
             (-.81,.61),(-.49,.40),(-.40,.17),(-.17,.23),(0,.14)]
    return lathe(label,p,[(z*r,w*r) for z,w in profile],
                 ['Iron','Brass','Braid'],bone,n,axis,[0,2,1,1,1,2,1,1],group='Bells')
def eye_flame(name,p,w,h,key,bone,normal=(0,-1,0),radius=0):
    # Template in a local tangent plane. The optional radius wraps the plate.
    u=V((-normal[1],normal[0],0)).normalized()
    v=V(normal).normalized()
    def world(x,z):
        return V(p)+u*x*w+V((0,0,z*h))-v*(x*w)**2*radius
    verts,faces=[],[]
    def poly(pts):
        first=len(verts)
        verts.extend(world(x,z) for x,z in pts)
        faces.append(list(range(first,len(verts))))
    rim=[(-.54,.48),(-.39,.38),(-.19,.33),(0,.315),(.19,.33),(.39,.38),(.54,.48)]
    for (x,z),(a,b) in zip(rim,rim[1:]):
        poly([(x,z),(a,b),(a,b-.06),(x,z-.06)])
    for i in range(-2,3):
        x=i*.194
        z=.269+.40*x*x
        poly([(x-.043,z+.012),(x+.043,z+.012),(x*1.25,z-.083),(x*1.25-.047,z-.062)])
    # Two curling tongues preserve the garment colour in the flame's negative space.
    poly([(-.05,.145),(-.058,.061),(.04,-.026),(.132,-.095),(.185,-.19),
          (.158,-.252),(.096,-.292),(.105,-.188),(.03,-.249),(-.008,-.347),
          (.043,-.47),(.20,-.402),(.329,-.293),(.36,-.18),(.30,-.084),
          (.165,.022),(.156,-.051),(.062,.035)])
    poly([(-.064,-.048),(-.134,-.156),(-.13,-.08),(-.25,-.158),(-.335,-.28),
          (-.274,-.39),(-.069,-.481),(-.132,-.351),(-.105,-.271),(-.04,-.186)])
    return mesh(name,verts,faces,key,bone,group='Insignia',orient=False)
def buckle(name,p,w,h,bone,angle=0):
    x=V((cos(angle),sin(angle),0))*w
    z=V((0,0,h))
    return tube(name,[V(p)+a*x+b*z for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)]],
                .0032,'Brass',bone,4,True)

# Anime portrait. The eyes are curved, separate surfaces. The packed maps
# are generated in Blender and sample local bind coordinates. Smart UV packing
# and subsequent rig motion therefore cannot move the eye paint.
def paint_image(name,arr):
    h,w=arr.shape[:2]
    buf=np.ones((h,w,4),dtype=np.float32)
    buf[:,:,:3]=np.clip(arr,0,1)
    im=data.images.new('SV | '+name,w,h,alpha=True,float_buffer=False)
    im.colorspace_settings.name='sRGB'
    im.pixels.foreach_set(buf.ravel())
    im.update()
    im.pack()
    return im

def paint_material(name,im,x0,z0,w,h):
    m=color(name,'FFFFFF')
    nt=m.node_tree
    def add(typ,x,y):
        n=nt.nodes.new('ShaderNode'+typ)
        n.location=x,y
        return n
    link=nt.links.new
    tc=add('TexCoord',-1200,0)
    split=add('SeparateXYZ',-980,0)
    link(tc.outputs['Object'],split.inputs[0])
    combine=add('CombineXYZ',-790,0)
    for i,k in enumerate('XZ'):
        link(split.outputs[k],combine.inputs[i])
    scale=add('VectorMath',-600,0)
    scale.operation='MULTIPLY_ADD'
    scale.inputs[1].default_value=(1/w,1/h,1)
    scale.inputs[2].default_value=(-x0/w,-z0/h,0)
    link(combine.outputs[0],scale.inputs[0])
    paint=add('TexImage',-380,0)
    paint.image=im
    paint.extension='EXTEND'
    link(scale.outputs[0],paint.inputs[0])
    em=next(n for n in nt.nodes if n.type=='EMISSION')
    link(paint.outputs[0],em.inputs[0])
    return m,add,link,tc,em,paint

def swatch(h):
    return np.array([int(h[i:i+2],16)/255 for i in (0,2,4)])
def tint(a,b,f):
    f=np.clip(f,0,1)[...,None]
    return a*(1-f)+b*f
def oval(x,y,cx,cy,dx,dy):
    return np.exp(-((x-cx)/dx)**2-((y-cy)/dy)**2)
def paint_face():
    z,x=np.mgrid[1.46:1.67:512j,-.11:.11:512j]
    c=tint(swatch('F9D6C7'),swatch('FFE6D5'),.7*oval(x,z,0,1.539,.073,.064))
    c=tint(c,swatch('ED8788'),.35*oval(abs(x),z,.047,1.533,.023,.012))
    c=tint(c,swatch('E9807D'),.36*oval(x,z,0,1.527,.009,.006))
    c=tint(c,swatch('FFF9D1'),.91*oval(x,z,-.002,1.532,.003,.0015))
    c=tint(c,swatch('C15362'),.32*oval(x,z,0,1.502,.014,.0027))
    c=tint(c,swatch('B96C74'),.32*oval(abs(x),z,.04,1.567,.028,.007))
    # A deliberately drawn fringe shadow. The crown and neck remain independent.
    f=np.interp(x,[-.11,-.066,-.055,-.015,.002,.025,.052,.11],
                [1.50,1.545,1.572,1.613,1.581,1.545,1.525,1.524])
    c=tint(c,swatch('C3767A'),np.clip((z-f)*720,0,.43))
    m,add,link,tc,em,paint=paint_material('Complexion',paint_image('Cheek glaze',c),-.11,1.46,.22,.21)
    # Analytic ellipsoid normals prevent the socket, lips, nose and eyelash
    # meshes from casting broken shadow shapes across the face.
    def vec(op,a,b,y):
        n=add('VectorMath',-970+y,450)
        n.operation=op
        link(a,n.inputs[0])
        if b is not None:
            n.inputs[1].default_value=b
        return n.outputs[0]
    p=vec('SUBTRACT',tc.outputs['Object'],(0,.042,1.546),0)
    p=vec('MULTIPLY',p,(1.17,1,1.16),180)
    n=vec('NORMALIZE',p,None,360)
    dot=add('VectorMath',-234,450)
    dot.operation='DOT_PRODUCT'
    dot.inputs[1].default_value=(-.38,-.88,.27)
    link(n,dot.inputs[0])
    r=add('ValToRGB',-36,445)
    r.color_ramp.elements[0].position=.58
    r.color_ramp.elements[0].color=rgb('F7C4C8')
    r.color_ramp.elements[1].position=.61
    link(dot.outputs['Value'],r.inputs[0])
    mix=add('MixRGB',256,150)
    mix.blend_type='MULTIPLY'
    mix.inputs[0].default_value=.86
    link(paint.outputs[0],mix.inputs[1])
    link(r.outputs[0],mix.inputs[2])
    link(mix.outputs[0],em.inputs[0])
    face.data.materials[0]=m
paint_face()

def paint_iris(s,suf):
    z,x=np.mgrid[1.537:1.573:320j,.009:.068:512j]
    u=(x-.036+.003*s)/.0136
    v=(z-1.554)/.0147
    r=np.sqrt(u*u+v*v)
    th=np.arctan2(v,u)
    white=tint(swatch('FFF9F2'),swatch('CA9FAE'),(z-1.555)*85)
    c=tint(swatch('FFC45C'),swatch('793638'),.59+.67*v)
    c=tint(c,swatch('FFE493'),.8*oval(u,v,0,-.68,.7,.21))
    c=tint(c,swatch('FFDB74'),(.13+.14*np.sin(29*th+3*r))*np.exp(-((r-.7)/.2)**2))
    c=tint(c,swatch('441C2A'),(r-.80)*9)
    c=tint(c,swatch('301628'),(v-.21)*1.6)
    c=tint(c,swatch('291221'),(.39-np.hypot(u,v*.7))*55)
    c=tint(white,c,(1-r)*100)
    for a,b,w,h in [(-.42*s,.35,.195,.184),(.36*s,-.42,.093,.069),(-.67*s,.07,.054,.047)]:
        c=tint(c,swatch('FFFEF1'),(1-np.hypot((u-a)/w,(v-b)/h))*14)
    name='Amber eye'+suf
    paint_material(name,paint_image(name,c),s*.009,1.537,s*.059,.036)
    return name

section='Portrait'
for s,suf in sides:
    bead('Ear'+suf,(s*.084,.002,1.539),(.014,.019,.027),'Skin',head,6)
    def fp(x,z,d=.004):
        return (s*x,face_y(x,z)-d,z)
    def mark(name,pts,width,key='Ink',dep=.0056):
        stroke(name+suf,[fp(x,z,dep) for x,z in pts],width,key,head)
    top,bot,rows=[],[],[]
    for i in range(19):
        t=i/18
        x=.011+.054*t
        z=1.550+.007*t
        f=sin(pi*t)**.81
        top.append((x,z+.012*f))
        bot.append((x,z-.010*f))
        rows.append([fp(x,bot[-1][1]-.00008),fp(x,top[-1][1]+.00008)])
    strip('Painted eye'+suf,rows,paint_iris(s,suf),head,orient=False)
    mark('Upper lash',top+[(.073,1.566)],[.0005+.0027*sin(i*pi/27)**.8 for i in range(19)]+[.00005])
    mark('Wing',[(.054,1.561),(.064,1.557),(.068,1.562)],[.0014,.002,.00005])
    mark('Lash flick',[(.057,1.562),(.066,1.57)],[.0013,.00004])
    mark('Fan',[(.052,1.564),(.059,1.565),(.064,1.57)],[.0014,.001,.00011])
    mark('Lower lid',bot,[.00015+.0007*(i/18)**3 for i in range(19)],'Ink')
    mark('Eyelid fold',[(.014,1.562),(.03,1.569),(.046,1.571),(.058,1.567)],
          [.0001,.00052,.0005,.0001],'Scar',.0036)
    mark('Brow',[(.011,1.568),(.024,1.572),(.047,1.581),(.064,1.578)],
         [.0007,.0022,.0017,.0002],'Hide',.0036)
    if s<0:
        mark('Cheek scar',[(.021,1.54),(.038,1.533),(.059,1.519)],[.00021,.0012,.00015],'Scar',.003)
        for i in range(2):
            x=.039+.009*i
            z=1.531-.005*i
            mark('Cross stitch %d'%i,[(x-.005,z-.005),(x,z),(x+.004,z+.005)],
                 [.00015,.00088,.0001],'Scar',.0033)
stroke('Mouth',[(-.012,-.094,1.504),(-.006,-.094,1.503),(.003,-.094,1.5034),
                (.009,-.094,1.503),(.012,-.094,1.502)],[.0001,.00071,.00076,.0005,.0001],'Ink',head)
stroke('Lower lip',[(-.004,-.094,1.499),(.002,-.094,1.499)],.00052,'Pale',head)
stroke('Nostril',[(-.002,-.099,1.527),(.0006,-.099,1.5274)],.00043,'Scar',head)

# 06 | Quad body cages. Garments replace hidden surfaces to save triangles.
section='Body'
hips='spine'
waist='spine.001'
barrel('Neck',[(1.36,0,.01,.054,.047),(1.425,0,.009,.043,.041),
        (1.477,0,.006,.040,.043),(1.51,0,.005,.045,.045)],
        'Skin',[chest,neck,'spine.005',head],10)
barrel('Torso',[(.875,0,0,.107,.068),(.92,0,.012,.154,.10),
        (.985,0,.009,.148,.096),(1.12,0,0,.096,.068),
        (1.23,0,0,.125,.076),(1.33,0,0,.148,.083),
        (1.38,0,0,.16,.069),(1.408,0,.004,.046,.039)],'Pants',trunk,12,half=True)
for s,suf in sides:
    arm,fore,hand=['upper_arm'+suf,'forearm'+suf,'hand'+suf]
    thigh,shin,foot=['thigh'+suf,'shin'+suf,'foot'+suf]
    def sidepart(name,rows,key,bone,n=10,**kw):
        return barrel(name+suf,[(z,x*s,y,r,d) for z,x,y,r,d in rows],key,bone,n,**kw)
    sidepart('Trouser leg',[(.09,.104,.001,.026,.03),(.316,.10,.01,.043,.05),
        (.405,.099,.003,.045,.047),(.453,.099,-.003,.049,.053),
        (.474,.098,-.012,.051,.056),(.495,.098,-.014,.055,.059),
        (.521,.096,-.013,.051,.056),(.552,.095,-.011,.058,.063),
        (.571,.094,-.008,.055,.061),(.672,.09,-.003,.065,.075),
        (.814,.082,.003,.076,.085),(.913,.076,.008,.08,.091),
        (.959,.074,.009,.071,.082)],'Pants',[thigh,shin],10)
    sidepart('Arm',[(.917,.275,-.075,.023,.027),(.956,.261,-.059,.024,.029),
        (1.07,.221,-.018,.034,.036),(1.113,.209,0,.03,.032),
        (1.148,.201,.003,.03,.031),(1.265,.18,0,.045,.046),
        (1.367,.152,.003,.046,.047),(1.394,.144,.003,.026,.032)],
        'Skin',[arm,fore],8)
    sidepart('Hand',[(.844,.285,-.092,.016,.028),(.86,.286,-.091,.025,.037),
        (.899,.278,-.083,.026,.036),(.935,.268,-.067,.023,.028)],'Skin',hand,8,line=.001,sub=0 if GAME_LOD else 1)
    for i in range(4):
        y=-.126+.018*i
        end=(.812 if s<0 else .787)+.009*abs(i-1)
        if s>0:
            end+=[.0005,0,.004,.004][i]
            x=.254+.018*i
            finger=[(end,x,y-.003,.004,.004),(end+.006,x+.003,y-.004,.007,.007),
                    (end+.019,x+.008,y-.004,.008,.008),
                    (.838,.268+.012*i,y,.009,.009),(.855,.271+.009*i,y,.01,.009),
                    (.873,.278+.005*i,y,.009,.009)]
        else:
            finger=[(end,.27,y,.006,.006),(end+.013,.289,y,.009,.009),
                    (.848,.304,y,.009,.009),(.873,.295,y,.01,.009)]
        sidepart('Finger %d'%(i+1),finger,'Skin',hand,6 if GAME_LOD else 8)
    sidepart('Thumb',[(.837,.262 if s<0 else .237,-.12,.008,.008),(.852,.257 if s<0 else .241,-.121,.011,.013),
            (.88,.258,-.107,.013,.014),(.901,.267,-.098,.013,.014)],'Skin',hand,6)
    section='Leather'
    sidepart('Stacked sole',[(.0,.104,-.055,.052,.115),(.022,.104,-.055,.056,.118),
             (.033,.104,-.056,.055,.118)],'Hide',foot,12)
    sidepart('Riding boot vamp',[(.028,.104,-.056,.056,.118),(.054,.104,-.058,.055,.115),
        (.075,.104,-.045,.051,.101),(.102,.104,-.012,.046,.073),
        (.143,.104,.001,.041,.046)],'Hide',foot,12,line=.0017)
    sidepart('Toe welt',[(.024,.104,-.057,.057,.118),(.034,.104,-.057,.057,.119)],'Brass',foot,12)
    sidepart('Boot shaft',[(.085,.104,0,.045,.056),(.124,.104,0,.047,.052),
        (.145,.103,.006,.041,.048),(.175,.103,.003,.045,.05),
        (.26,.102,.008,.049,.057),(.316,.10,.009,.059,.067),
        (.342,.10,.008,.057,.065),(.416,.099,.002,.055,.059),
        (.465,.099,-.004,.058,.062)],'Hide',shin,10,line=.0018)
    for j,(z,x,y,w,d) in enumerate([(.245,.102,.006,.055,.063),(.41,.099,.002,.059,.065)]):
        sidepart('Calf strap %d'%j,[(z,x,y,w,d),(z+.038,x,y,w+.003,d+.003)],'Belt',shin)
        buckle('Boot clasp %d'%j+suf,(s*(x+.021),y-d-.002,z+.019),.020,.021,shin,s*.31)
    for j in [-1,1]:
        stroke('Ankle cross %d'%j+suf,[(s*.104-j*.043,-.065,.104),
            (s*.104,-.069,.128),(s*.104+j*.039,-.035,.152)],[.004,.009,.006],'Brass',foot)
    sidepart('Ankle fold',[(.152,.104,.002,.046,.053),(.164,.104,.002,.047,.055),
             (.178,.104,.004,.046,.052)],'Belt',shin,8)
    stroke('Instep strap'+suf,[(s*.061,-.099,.074),(s*.104,-.14,.085),(s*.147,-.103,.074)],
           .012,'Belt',foot)
    buckle('Vamp clasp'+suf,(s*.104,-.144,.082),.015,.010,foot)
    if s<0:
        for i,z in enumerate([.80,.852]):
            sidepart('Thigh strap %d'%i,[(z,.081,.003,.079,.089),(z+.027,.081,.004,.082,.092)],'Belt',thigh)
            buckle('Thigh clasp %d'%i,(-.108,-.082,z+.013),.013,.014,thigh,-.2)
    section='Body'


# 07 | High-collared coat. The flared mantle is cut into hanging side
# panels and a distressed split back. Gold hems use inset bands of faces.
section='Coat'
def centred(label,rows,key,bone,n=16,**kw):
    return barrel(label,[(z,0,y,w,d) for z,y,w,d in rows],key,bone,n,**kw)
centred('Blouse',[(1.115,0,.112,.076),(1.2,-.004,.126,.089),
        (1.25,-.01,.147,.105),(1.3,-.013,.152,.113),(1.35,-.003,.155,.091),
        (1.388,.003,.138,.074),(1.416,.004,.058,.052)],'Ivory',trunk)
centred('Leather stays',[(1.107,0,.117,.086),(1.18,-.004,.124,.092),
        (1.226,-.005,.148,.106)],'Hide',trunk)
centred('Stays band',[(1.173,-.006,.129,.097),(1.193,-.006,.135,.101)],'Belt',trunk)
stroke('Blouse placket',[(0,-.116,1.219),(0,-.132,1.295),(0,-.108,1.349)],
       .010,'Hide',trunk)
buckle('Chest clasp',(0,-.117,1.332),.012,.011,chest)
for s,suf in sides:
    arm,fore=['upper_arm'+suf,'forearm'+suf]
    stroke('Neck binding'+suf,[(0,-.111,1.339),(s*.039,-.093,1.355),
           (s*.066,-.060,1.397)],.008,'Hide',chest)
    # Centre front follows the bust. The two halves meet on the spine.
    rows=[]
    for z,w,d,y,a in [(1.112,.126,.097,0,.52),(1.157,.126,.104,0,.46),
              (1.22,.15,.116,-.005,.44),(1.293,.163,.126,-.013,.47),
              (1.34,.174,.108,-.004,.59),(1.368,.176,.09,0,.41),
              (1.399,.13,.078,.003,.75)]:
        row=[]
        for i in [0,.24,1,2,3,4,5,6,7,8,9,10]:
            t=a+(pi-a)*i/10
            row.append((s*w*sin(t),y-d*cos(t),z))
        rows.append(row)
    strip('Fitted jacket'+suf,rows,['Wine','Braid'],trunk,solid=.003,
          indices=([1]+[0]*10)*6)
    for i,j in enumerate([2,3,4]):
        p=V(rows[j][2]).lerp(V(rows[j][0]),.50)
        p.y-=.009
        badge('Button %d'%i+suf,p,.0065,.007,.004,'Brass',trunk)
    # Slashed collar fans away from the face.
    rows=[]
    for z,w,d,y in [(1.356,.126,.103,0),(1.392,.119,.099,.009),
                   (1.485,.153,.143,.009),(1.495,.155,.145,.009)]:
        row=[]
        for i in [0,.25,1,2,3,4,5,6,7,8]:
            a=.68+(pi-.68)*i/8
            row.append((s*w*sin(a),y-d*cos(a),z-.023*cos(a)))
        rows.append(row)
    strip('Standing collar'+suf,rows,['Velvet','Braid'],chest,
          solid=.005,indices=([1]+[0]*8)*2+[1]*9)
    sidepart('Cuff linen',[(.929,.269,-.064,.034,.039),(.978,.255,-.051,.039,.043),
             (1.012,.244,-.04,.036,.038)],'Ivory',fore,10,line=.001)
    # The sleeve bell opens toward the hand. Its rim is tilted along the forearm.
    rows=[]
    for z,x,y,w,d,tilt in [(.972,.258,-.053,.066,.073,.40),(.985,.254,-.05,.065,.072,.40),
        (1.05,.233,-.03,.049,.054,.25),(1.108,.211,-.003,.051,.056,.14),
        (1.14,.201,.003,.05,.053,.12),(1.19,.194,.004,.048,.052,.10),
        (1.31,.172,0,.053,.059,0),(1.368,.155,0,.062,.063,0),
        (1.398,.147,.001,.042,.044,0),(1.409,.141,.003,.018,.021,0)]:
        rows.append([(s*(x+(w+.004*sin(3*a+28*z))*sin(a)),y-(d+.006*cos(4*a+26*z))*cos(a),z+tilt*w*sin(a)) for a in [i*pi/6 for i in range(12)]])
    if not GAME_LOD:
        for i in (5,4,3,2):
            # Closely spaced loops give the elbow a soft roll and a pinched fold.
            extra=[]
            for j,(p,q) in enumerate(zip(rows[i],rows[i+1])):
                a=j*pi/6
                r=.0045*cos(3*a+i*.85)+(.005 if i==3 else -.002)
                extra.append(V(p).lerp(V(q),.48)+V((s*r*sin(a),-r*cos(a),.002*sin(2*a))))
            rows.insert(i+1,extra)
    strip('Flared sleeve'+suf,rows,['Wine','Braid'],[arm,fore],True,True,line=.0017,
          indices=[0]+[1]*12+[0]*(12*(len(rows)-2))+[0])
    filled('Cuff scroll'+suf,[(s*(.25+x),-.124,z+.37*x) for x,z in
        [(-.032,.984),(-.016,.995),(-.011,.991),(0,1.018),(.01,.993),(.022,.997),(.035,.984)]],
        'Braid',fore)
    # Front to side: raised edge, short bell, low side bell, long ragged point.
    angles=[.26,.32,.54,.75,.98,1.21,1.45,1.7,1.93,2.13,2.33,2.38,2.70,2.85,3.00,pi]
    hems=[.57,.553,.546,.54,.51,.464,.407,.47,.425,.33,.222,.28,.521,.55,.544,.562]
    rows=[]
    for j,f in enumerate([0,.12,.26,.45,.68,.85,.98,1]):
        row=[]
        for i,(angle,zmin) in enumerate(zip(angles,hems)):
            a=angle+(.28*min(1,f*3))*(1-i/15)
            z=1.137-(1.137-zmin)*f
            k=1.137-z
            w=.138+.221*k+.027*min(k/.16,1)+.016*sin(7*a)*f
            d=.101+.118*k+.024*min(k/.16,1)+.021*cos(10*a)*f
            x=w*sin(a)
            if i==15:
                x=.013*f**6
            row.append((x*s,.011+.042*k-d*cos(a),z))
        rows.append(row)
    # Turn the gold band toward the back and raise the layers at each fold.
    for j,row in enumerate(rows):
        f=j/7
        for i in [9,10,11,12,13,14,15]:
            x,y,z=row[i]
            offset=[.01,.021,.022,.03,.021,.014,0][i-9]*f**3
            row[i]=(x,y+offset,z+(.032 if i in (10,11) else 0)*f**5)
    idx=[int(i==0 or (j==6 and i<10) or (i==10 and j<6))
         for j in range(7) for i in range(15)]
    # Interpolate each sewing line and build folded fabric across the bias.
    # Preserve the trim IDs at subdivision boundaries to keep the piping sharp.
    def mids(row):
        out=[]
        for i in range(len(row)-1):
            a,b,c,d=[V(row[max(0,min(i+k,len(row)-1))]) for k in (-1,0,1,2)]
            out.extend((b,(9*(b+c)-a-d)/16))
        return out+[V(row[-1])]
    fine=list(zip(*[mids(col) for col in zip(*[mids(r) for r in rows])]))
    folds=[]
    for j,row in enumerate(fine):
        line=[]
        for i,p in enumerate(row):
            t=i/30
            v=j/14
            ang=.45+2.67*t
            fluting=.021*sin(27*t+1.6*v)+.009*sin(48*t-1.6*v)
            relief=fluting*min(1,v*2.7)*sin(pi*t)**.54
            p=p+V((s*sin(ang),-cos(ang),.25))*relief
            line.append(p)
        folds.append(line)
    matidx=[idx[(j//2)*15+i//2] for j in range(14) for i in range(30)]
    if GAME_LOD:
        folds=rows
        matidx=idx
    if s>0:
        ncols=len(folds[0])-1
        folds=[row[::-1] for row in folds]
        matidx=sum([matidx[i:i+ncols][::-1] for i in range(0,len(matidx),ncols)],[])
    strip('Cape coat tail'+suf,folds,['Wine','Braid'],hips,solid=.008,indices=matidx,orient=False)
    # Small triangular spandrels above the hem follow the panel curvature.
    for i in range(1,6):
        base=V(rows[-2][i])
        end=V(rows[-2][i+1])
        offset=V((.004*s,-.006,0))
        h=V((0,0,.026 if i in (1,4) else .013))
        filled('Hem scroll %d'%i+suf,[base+offset,base.lerp(end,.36)+offset+h*.33,
             base.lerp(end,.45)+offset+h,base.lerp(end,.62)+offset+h*.4,end+offset],
             'Braid',hips)
    for k,i in enumerate((6,)):
        bell('Tail chime %d'%k+suf,rows[-1][i],.023,hips)
    # Gold-edged turned-back side fold, with an intermediate chime.
    path=[(.282,-.064,.54),(.303,-.047,.504),(.324,-.022,.457),
          (.338,.008,.406),(.334,.017,.363),(.313,.011,.321),(.292,-.002,.289)]
    strip('Turnback'+suf,[[(s*x,y,z),(s*(x-.009),y-.005,z),
           (s*(x-.052),y+.015,z+.056)] for x,y,z in path],
           ['Braid','Velvet'],hips,solid=.006,indices=[0,1]*6)
    bell('Fold chime'+suf,(s*.292,-.002,.289),.023,hips)
    # Frayed inner tails at the centre back, visible between outer folds.
    rags=[]
    for t in (0,.4,.85,.96,1):
        row=[]
        for i in range(15):
            u=i/14
            z=.97-t*(.455-.069*u+.045*sin(6*u+s*.46)+(.026*(i%2)+.044*(i==2))*t**16)
            x=(.001+.153*u)*(.65+.35*t)
            row.append((x*s,.121+.18*t-.033*u+.008*sin(9*u)*t,z))
        rags.append(row)
    strip('Worn rear pennant'+suf,rags,['Wine','Edge'],hips,solid=.005,indices=[0]*42+[1]*14)

    # The long outside flap hangs from the outer turnback, taking the lowest chime.
    path=[(.316,.053,.432),(.309,.067,.384),(.291,.07,.339),
          (.276,.085,.299),(.275,.091,.253),(.283,.091,.196)]
    strip('Pendant fold'+suf,[[(s*x,y,z),(s*(x-.008),y-.003,z),
           (s*(x-.039*(1-i/5.15)),y+.033,z+.038)] for i,(x,y,z) in enumerate(path)],
           ['Braid','Wine'],hips,solid=.006,indices=[0,1]*5)
    bell('Lowest chime'+suf,(s*.283,.091,.196),.024,hips)
# Ivory hanging stole, offset slightly toward her left, with a notched hem.
rag=[.664,.61,.648,.55,.593,.526,.55,.485,.431,.505,.527,.57,.534,.584,.631,.602,.705]
rows=[]
for j,(z,w,y,x) in enumerate([(1.107,.101,-.104,.007),(.99,.102,-.121,.01),
           (.893,.101,-.129,.021),(.765,.078,-.127,.038),(.64,.073,-.123,.042),
           (.54,.066,-.119,.043)]):
    row=[]
    for i in range(17):
        u=(i-8)/8
        row.append((x+u*w,y+.016*u*u+.003*cos(9*u),rag[i] if j==5 else
                    (.70+abs(u)*.032 if j==4 else z)))
    rows.append(row)
strip('Torn ivory tabard',list(zip(*[mids(col) for col in zip(*rows)])),'Ivory',hips,solid=.006)
eye_flame('Tabard | closed eye and flame',(.041,-.132,.714),.075,.152,'Velvet',hips)

# The right pauldron is a cast bell with overlapping lames and three chimes.
section='Bells'
arm='upper_arm.R'
rows=[]
for z,x,w,d in [(1.235,.193,.10,.102),(1.249,.191,.099,.102),
        (1.269,.189,.09,.093),(1.341,.17,.078,.084),(1.36,.163,.083,.086),
        (1.371,.16,.084,.085),(1.39,.153,.078,.08),(1.415,.146,.069,.069),
        (1.424,.143,.066,.065),(1.435,.138,.04,.043)]:
    rows.append([(-x+w*sin(a),-d*cos(a),z-.235*w*sin(a)) for a in [i*pi/7 for i in range(14)]])
strip('Bell pauldron.R',rows,['Iron','Brass'],arm,True,True,line=.002,
      indices=[0]+[k for k in (1,0,0,0,1,0,0,1,0) for i in range(14)]+[0])
eye_flame('Pauldron | closed eye and flame',(-.216,-.087,1.30),.069,.093,
          'Braid',arm,(-.37,-.93,0),4.0)
for i in range(3):
    p=V(rows[0][i-2])
    bell('Shoulder chime %d'%i,p,.019,arm)
# On the back a brass chain traces a U under the same device.
eye_flame('Back | closed eye and flame',(0,.122,1.29),.105,.125,'Braid',chest,(0,1,0),2.6)
for s,suf in sides:
    pts=[]
    for i in range(13):
        t=i/12
        p=(s*.111*cos(t*pi/2),.068+.072*sin(t*pi/2),1.392-.191*sin(t*pi/2))
        pts.append(p)
    tube('Back chain'+suf,pts,.005,'Brass',chest,5)
    for i in range(0,12,2):
        linkring('Back link %02d'%i+suf,pts[i],.006,.012,.0028,chest,s*.58,n=6)
    for k in (4,8):
        bell('Back chime %d'%k+suf,pts[k],.019,chest)
bell('Back keystone',(0,.14,1.201),.020,chest)


# Give the coat, side drapes and attached bells a shared sweep.
# Bells retain rigid proportions. Do not bend the lettering of the eye sigil.
def fall(p):
    x,y,z=p
    k=min(1.,max(0.,(1.105-z)/.83))
    f=min(1,max(0,(x+.135)/.27))
    return V((x+(.50*f-.121)*k**1.6,
              y+.125*k*k-.032*k*cos(17*x),z+(.189*f+.031)*k*k))
def stole(p):
    x,y,z=p
    t=max(0,(1.06-z)/.65)
    a=(x-.033)*39
    return V((x+.178*t**2,y-.085*t+.014*t*cos(a+2*t)+.014*t*t*sin(2*a),
              z+.045*t*t+.008*t*sin(a)))
for o in parts:
    short=o.name.split(' | ',1)[1]
    if short.startswith(('Cape coat tail','Turnback','Pendant fold','Worn rear pennant','Hem scroll')):
        for v in o.data.vertices:
            v.co=fall(v.co)
    elif short.startswith(('Tail chime','Fold chime','Lowest chime')):
        p=max(o.data.vertices,key=lambda v:v.co.z).co.copy()
        delta=fall(p)-p
        for v in o.data.vertices:
            v.co+=delta
    elif short.startswith(('Torn ivory','Tabard')):
        for v in o.data.vertices:
            v.co=stole(v.co)
            if short.startswith('Tabard'):
                v.co.y-=.005

# 08 | Leather baldric, rope knot, tassels and lantern (anatomical left).
section='Leather'
centred('Waist belt',[(1.063,.004,.152,.117),(1.105,.004,.141,.11)],'Hide',hips)
stroke('Slash belt',[(-.143,-.06,1.036),(-.082,-.115,1.053),(0,-.134,1.076),
        (.082,-.119,1.092),(.138,-.074,1.108)],.017,'Belt',hips)
stroke('Diagonal belt',[(0,-.138,1.07),(.06,-.141,1.021),(.118,-.132,.978),
       (.161,-.088,.96)],.017,'Hide',hips)
buckle('Waist tongue',(.083,-.146,1.004),.015,.021,hips,.23)
buckle('Belt tongue',(-.088,-.13,1.056),.018,.021,hips,-.18)
stitches=[]
for j in range(2):
    # Twisted cord shoulders share one elliptical path.
    pts=[]
    for i in range(36):
        t=i*pi/18
        pts.append((.137*sin(t),-.119*cos(t),1.142-.016*cos(t)-.026*j+.0025*sin(13*t+j*pi)))
    tube('Rope winding %d'%j,pts,.015,'Rope',hips,6,True)
    # Diagonal stitches on the exposed front and back faces of the braided cord.
    for k in range(32):
        a=k*pi/16
        points=[]
        for da,dz in [(-.042,.011),(.005,0),(.052,-.011)]:
            t=a+da
            points.append((.153*sin(t),-.135*cos(t),1.142-.016*cos(t)-.026*j+dz))
        for p in points:
            stitches.extend([V(p)+V((.0013,0,.0007)),V(p)-V((.0013,0,.0007))])
mesh('Belt cord | stitches',stitches,[(k,k+1,k+3,k+2) for k in range(0,len(stitches),2)
     if k%6!=4],'Braid',hips,orient=False)
bead('Square knot',(-.018,-.133,1.106),(.041,.032,.036),'Rope',hips)
tube('Knot wrap',[(-.045,-.141,1.09),(-.042,-.16,1.118),(-.018,-.164,1.13),(.008,-.15,1.103)],
     .013,'Ivory',hips,6)
for i,(x,z) in enumerate([(-.047,.847),(.0,.934)]):
    tube('Cord drop %d'%i,[(-.018,-.149,1.108),(x,-.161,1.03),(x-.004,-.163,z+.038),
         (x,-.164,z)],.0125,'Rope',hips,7)
    lathe('Tassel %d'%i,(x,-.164,z),[(-.099,.022),(-.092,.022),(-.02,.012),
          (-.013,.018),(-.002,.018),(.012,.012)],['Rope','Brass'],hips,9,
          bands=[0,0,1,1,0],smooth=False)
    for k in (-1,0,1):
        stroke('Tassel pleat %d %d'%(i,k),[(x+k*.006,-.177,z-.025),(x+k*.012,-.186,z-.097)],
               [.0004,.0014],'Braid',hips)
# The strap on the right hip doubles back into a small rectangular pouch.
barrel('Hip pouch.R',[(.94,-.147,-.058,.039,.037),(.95,-.15,-.06,.046,.039),
       (1.021,-.139,-.055,.046,.039),(1.037,-.139,-.052,.04,.033)],'Hide',hips,6)
stroke('Pouch flap',[(-.181,-.078,1.014),(-.151,-.099,1.016),(-.106,-.09,1.024)],
       .013,'Belt',hips)
buckle('Pouch buckle',(-.149,-.1,1.014),.012,.013,hips,-.44)

section='Lantern'
lp=V((.218,-.158,.851))
for i in range(10):
    t=i/9
    p=V((.130,-.073,1.123)).lerp(lp+V((0,0,.108)),t)
    linkring('Suspension %02d.L'%i,p,.011,.016,.0047,hips,(-.22 if i%2 else 1.06),n=7)
linkring('Lantern bail.L',lp+V((0,0,.101)),.019,.025,.005,hips)
for s,name in [(1,'Dome'),(-1,'Foot')]:
    lathe(name+'.L',lp,[(.048,.043),(.055,.05),(.062,.049),(.076,.036),
           (.085,.032),(.098,.011)],['Brass','Iron','Braid'],hips,10,
           axis=(0,0,s),bands=[2,0,1,0,0])
    for j in range(5):
        a,b=[(j+q)*pi/5-.4 for q in (0,1)]
        rod('Filigree %s %d'%(name,j),lp+V((.049*cos(a),-.049*sin(a),.061*s)),
            lp+V((.038*cos(b),-.038*sin(b),.076*s)),.0024,'Braid',hips,4)
lathe('Turquoise glass.L',lp,[(-.051,.039),(-.031,.044),(.018,.035),(.052,.036)],
      'Enamel',hips,10)
for j in range(6):
    a=j*pi/3+.5
    tube('Frame upright %d'%j,[lp+V((r*cos(a),r*sin(a),z)) for r,z in
       [(.044,-.054),(.048,-.029),(.037,.013),(.04,.053)]],.0032,'Brass',hips,4)
# Emissive wisp is mounted on the front and back faces of the dark panes.
for s,suf in sides:
    glassRot=Matrix.Rotation(-.68,3,'Z')
    ctr=lp+glassRot@V((0,.046*s,0))
    def flamepts(coords,y):
        return [ctr+glassRot@V((x,y*s,z)) for x,z in coords]
    filled('Glow'+suf,flamepts([(-.018,-.039),(-.03,-.022),(-.026,-.004),(-.008,.012),
        (-.011,.033),(.009,.02),(.017,.041),(.025,.01),(.021,-.006),
        (.032,-.023),(.014,-.041)],0),'Glass',hips)
    stroke('Soul fire'+suf,flamepts([(.014,.036),(.004,.016),(.01,.002),(-.009,-.014),
         (-.009,-.026),(.004,-.034),(.016,-.024),(.005,-.014)],.002),
         [.0002,.004,.006,.008,.009,.007,.004,.0002],'Fire',hips)
    badge('Ember'+suf,ctr+V((-.016,s*.004,.02)),.003,.005,.002,'Flare',hips)
for k,power in [('Fire',2.4),('Flare',3),('Glass',1.45)]:
    next(n for n in M[k].node_tree.nodes if n.type=='EMISSION').inputs[1].default_value=power


# 09 | Ash-rose hair. Each tapered lock has two raised ridges, one ventral
# edge, and its own editable section rings. Card edges follow the sweep.
section='Hair'
cap=[]
for j in range(8):
    row=[]
    for i in range(20):
        a=i*pi/10
        t=.054+(1.71-.72*cos(a))*(j/7)
        row.append((.105*sin(t)*sin(a),.017-.124*sin(t)*cos(a),
                    1.700 if j==0 else 1.578+.122*cos(t)))
    cap.append(row)
strip('Crown',cap,'Ash',head,True,True)
def lock(name,path,widths,key='Ash',view=(0,-1,0),thick=.59,steps=2,ridge=True):
    # Rounded sections, fine tips and a stable side vector on tight bends.
    fine=name.startswith(('Flyaway','Filament','Wisp','Loose end'))
    if GAME_LOD and (name.startswith(('Filament','Crown sweep')) or name in ('Loose spiral 2','Loose spiral 3')):
        return
    if not fine:
        steps=4 if name.startswith(('Gathered','Veil','Loose','Cheek')) else 3
    if GAME_LOD:
        steps=3 if name.startswith('Gathered') else (2 if name.startswith(('Veil','Loose','Cheek','Part','Swept section')) else 1)
    samples=[V((*p,w)) for p,w in zip(path,widths)]
    spline=[]
    for i in range(len(samples)-1):
        a,b,c,d=[samples[max(0,min(i+j,len(samples)-1))] for j in (-1,0,1,2)]
        for j in range(steps):
            t=j/steps
            spline.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    spline.append(samples[-1])
    rows=[]
    prev=None
    for i,p in enumerate(spline):
        tangent=(spline[min(i+1,len(spline)-1)].xyz-spline[max(i-1,0)].xyz).normalized()
        u=tangent.cross(V(view)).normalized()
        if prev is not None and u.dot(prev)<0:
            u=-u
        prev=u
        v=u.cross(tangent).normalized()
        shape=([(-1,0),(0,1),(1,0),(0,-.8)] if fine else
              [(-1,0),(-.78,.65),(-.24,.98),(.43,.88),(.86,.5),(1,0),(0,-.85)])
        if GAME_LOD and not fine:
            shape=[(-1,0),(-.32,.93),(.44,.77),(1,0),(0,-.96)]
        row=[p.xyz+max(p.w,.00014)*(u*x+v*y*thick) for x,y in shape]
        for q in row:
            q.z=min(q.z,1.6997)
        rows.append(row)
    strip(name,rows,key,head,True,True)
    # A thin, tapering painted streak on the raised strand. It is embedded
    # right at the contour. Keep it separate to art-direct individual locks.
    if ridge and not fine and not GAME_LOD:
        streak=[]
        for i,r in enumerate(rows[1:-1]):
            t=(i+1)/(len(rows)-1)
            w=.14*sin(pi*t)**.85+.007
            d=V(view)*.00044
            streak.append([r[2].lerp(r[3],.09)+d,r[2].lerp(r[3],.09+w)+d])
        strip(name+' | filament',streak,'Silk',head)
# Side sections sweep over the ears and converge at the nape.
for s,suf in sides:
    # Crown ribbons meet along a shallow curved part.
    for j in range(3):
        lock('Crown sweep %d'%j+suf,[(.003*s,-.035+j*.034,1.687),
             (.04*s,-.042+j*.038,1.679-j*.001),(.073*s,-.025+j*.044,1.656-j*.004),
             (.091*s,.015+j*.036,1.622-.012*j),(.069*s,.087+j*.011,1.589-.016*j)],
             [.005,.023,.024,.021,.003],'Ash' if j!=1 else 'Silk',
             (s*.50,.18,1),.42,2,False)
    for j in range(4):
        lock('Swept section %d'%j+suf,[(s*.012,-.041,1.682-.015*j),
            (s*.057,-.054,1.661-.023*j),(s*.095,-.012,1.63-.025*j),
            (s*.093,.055,1.615-.025*j),(s*.062,.106,1.619-.026*j),
            (s*.008,.133,1.594-.02*j)],[.01,.028,.029,.029,.021,.005],
            'Ash' if j%2==0 else 'Curl',(s,.19,0),.55,ridge=j%2==0)
    # From the part down to the high collar.
    lock('Cheek tendril'+suf,[(s*.043,-.063,1.65),(s*.079,-.075,1.59),
        (s*.085,-.082,1.54),(s*.069,-.145,1.489),
        (s*.084,-.151,1.433),(s*.056,-.144,1.372),(s*.028,-.135,1.346)],
        [.013,.019,.016,.012,.014,.009,.0005],'Curl',(s*.35,-1,0))
    lock('Cheek wisp'+suf,[(s*.077,-.047,1.56),(s*.074,-.068,1.518),
        (s*.087,-.085,1.473),(s*.084,-.095,1.452)],[.008,.009,.006,.0004],
        'Silk',ridge=False)
    lock('Wisp | cheek'+suf,[(s*.066,-.071,1.586),(s*.074,-.092,1.534),
         (s*.068,-.142,1.49),(s*.083,-.158,1.423),(s*.05,-.146,1.381),
         (s*.037,-.146,1.361)],[.00022,.003,.006,.005,.003,.00018],'Silk',steps=4,ridge=False)
# The heavy fringe veils the LEFT eye. The scar and right iris stay clear.
for j,(end,z) in enumerate([(.054,1.494),(.083,1.464),(.109,1.494),(.105,1.537)]):
    lock('Veil %d.L'%j,[(-.018+.012*j,-.02,1.689),(-.015+.018*j,-.075,1.648),
         (.008+.023*j,-.111+.006*j,1.597+.009*j),
         (.04+.02*j,-.116+.007*j,1.546+.012*j),
         (end+.012,-.104+.006*j,z+.039),(end,-.101+.006*j,z)],
         [.006,.024,.027,.022,.012,.00035],['Ash','Silk','Ash','Curl'][j],(.31,-1,0),.46)
for j in range(4):
    lock('Wisp | fringe %d'%j,[(-.014+j*.009,-.079,1.659),(.001+j*.016,-.13,1.603),
        (.029+.018*j,-.13+.006*j,1.555+j*.006),(.055+.018*j,-.124+.006*j,1.522+.005*j),
        (.042+.025*j,-.115+.005*j,1.49-.012*sin(j))],
        [.0004,.0032,.005,.0035,.00018],'Ash' if j%2==0 else 'Silk',steps=4,ridge=False)
lock('Part.R',[(-.012,-.032,1.686),(-.032,-.078,1.637),(-.06,-.096,1.592),
     (-.084,-.084,1.544),(-.069,-.094,1.506)],[.01,.022,.018,.012,.0003],
     'Ash',(-.3,-1,0),.5)
lock('Brow sweep.R',[(-.003,-.04,1.68),(-.038,-.092,1.624),(-.067,-.095,1.578),
     (-.072,-.095,1.546)],[.007,.014,.008,.0003],'Silk',ridge=False)
# Each S-curve begins under the original bell. Vary the phase and length
# through the bundle so that it separates toward the ends in the hero pose.
for i in range(9):
    u=(i-4)/4
    k=sin(i*2.39)
    m=cos(i*2.39)
    z=.845+.11*abs(u)+.045*k
    x=.077*u
    path=[(-.058+x*.43,.097,1.589),(-.116+x*.71,.138+.028*k,1.525),
          (-.197+x,.172+.039*k,1.463+.026*u),
          (-.274+x,.196+.046*k,1.396+.038*u),
          (-.259+x+.027*m,.215+.046*k,1.31+.024*u),
          (-.33+x+.038*m,.23+.055*k,1.234+.026*u),
          (-.387+x+.039*m,.226+.078*k,1.135+.049*u),
          (-.334+x+.043*m,.247+.078*k,1.026+.04*u),
          (-.333+x+.062*m,.255+.048*k,z+.084),
          (-.449+x+.069*m,.245+.025*k,z+.009)]
    lock('Gathered wave %02d'%i,path,[.014,.028,.04,.043,.043,.046,.046,.035,.017,.00029],
         ('Curl','Ash','Ash','Silk','Ash','Curl','Ash','Ash','Curl')[i],(.14,1,0),.82,3,False)
    if i%2==0:
        lock('Filament %d'%i,[(x-.016*(1+j/6),y-.043,z+.012*sin(i+j)) for j,(x,y,z) in enumerate(path)],
        [.003,.005,.009,.009,.012,.01,.009,.007,.004,.0002],'Silk' if i in (0,6) else 'Curl',
        (-.1,-1,0),.69,3,False)
# Secondary locks leave negative space around the silhouette.
for i in range(4):
    k=i/3
    lock('Loose spiral %d'%i,[(-.095,.128,1.505),(-.185-.046*k,.128,1.47),
         (-.345-.038*k,.125+.066*k,1.402-.05*k),(-.327-.054*k,.137,1.305-.037*k),
         (-.41-.053*k,.144,1.219-.045*k),(-.465+.034*k,.177,1.138-.083*k),
         (-.46-.042*k,.168,1.075-.066*k),(-.519-.049*k,.15,1.035-.087*k)],
         [.006,.018,.021,.022,.024,.016,.009,.0003],
         ['Ash','Silk','Curl','Ash'][i],(-.2,-1,0),.64,3,i==1)
# Fine arcs follow the leading edge and turn back into the larger clumps.
for j in range(3):
    u=j/2
    lock('Flyaway %d'%j,[(-.12,.126,1.51),(-.26,.184,1.478-.07*u),
         (-.389-.03*u,.144,1.37-.1*u),(-.37-.054*u,.132,1.29-.13*u),
         (-.47-.029*u,.111,1.205-.14*u),(-.506-.028*u,.098,1.099-.12*u),
         (-.559-.03*u,.097,1.05-.135*u)],[.0003,.0025,.003,.003,.003,.002,.00008],
         'Silk' if j%2==0 else 'Ash',steps=5,ridge=False)
if not GAME_LOD:
    for j in range(2):
        lock('Filament | winding %d'%j,[(-.203,.107,1.423),(-.273-.022*j,.094,1.346),
             (-.323-.019*j,.091,1.263),(-.357-.033*j,.099,1.189),(-.347-.029*j,.108,1.121),
             (-.328-.028*j,.112,1.056),(-.363-.038*j,.135,.985),(-.423-.047*j,.146,.947)],
             [.0001,.006,.008,.01,.009,.006,.003,.0001],
             'Ash' if j==0 else 'Silk',(-.4,-1,0),.57,3,False)
# The hair ornament sits behind her right ear.
for j in range(2):
    pts=[(-.104,.036,1.601),(-.134-.028*j,.07,1.564),(-.163+.021*j,.105,1.49),
         (-.146-.04*j,.117,1.431+.032*j)]
    strip('Bow tail %d'%j,[[V(p)+V((w,0,w*.45)),V(p)-V((w,0,w*.45))]
          for p,w in zip(pts,[.009,.026,.025,.02])],'Wine',head,solid=.003)
    # Folded open bow loop behind the hair bell.
    loop=[]
    for dx,dy,dz,w in [(0,0,0,.009),(.022,.008,-.012,.024),
          (.053,.026,-.031,.034),(.064,.046,-.037,.028),
          (.046,.051,-.031,.022),(.004,.012,-.008,.007)]:
        c=V((-.111-dx*(1-j*.8),.043+dy+j*dx,1.599+dz-j*.016))
        axis=V((.28,.34,1))
        loop.append([c-axis*w,c+axis*w])
    strip('Bow loop %d'%j,loop,'Wine',head,solid=.003)
bell('Hair bell.R',(-.113,.036,1.632),.026,head,(.43,.31,.85),10)
bead('Hair pin',(-.113,.036,1.633),(.012,.012,.012),'Brass',head,6)

# 10 | Vigil. A single tapered, curved blade with a broad bevel.
# The pommel and leather haft remain in the palm. The sliding upper haft
# carries a bell-shaped guard and a transverse hinge just below the lip.
section='Vigil'
grip=V((-.277,-.108,.848))
hinge=V((-.302,-.128,.726))
weapon=rod('Vigil | Reap control',grip+V((0,.012,.087)),hinge,.015,'Hide','hand.R',10)
weapon['Reap']=0.
weapon.id_properties_ui('Reap').update(min=0.,max=1.,description='0 Vigil sword, 1 reaper scythe')
rod('Pommel',grip+V((0,.012,.065)),grip+V((0,.015,.086)),.019,'Brass',weapon,8)
# The three nested upper tubes are animated in world-aligned local space.
slides=[]
for i in range(3):
    o=rod('Telescopic haft %d'%i,hinge+V((0,0,.03)),hinge+V((0,0,.13)),
          .0115-i*.002,'Iron' if i!=1 else 'Brass',weapon,8)
    slides.append(o)
guard=bell('Vigil | bell guard',hinge+V((.001,.008,.115)),.052,weapon,(.012,.077,1),12)
budget[guard]='Vigil'
groups['Vigil'].objects.link(guard)
groups['Bells'].objects.unlink(guard)
rod('Guard axle',hinge+V((0,-.027,0)),hinge+V((0,.024,0)),.023,'Brass',guard,10)
bead('Axle boss',hinge+V((0,-.031,0)),(.013,.006,.013),'Iron',guard,8)
badge('Guard incision',hinge+V((0,-.035,.059)),.008,.012,.003,'Iron',guard)
blade=[]
for t in [0,.08,.23,.42,.59,.72,.83,.9,.95,1]:
    p=hinge+V((.01*t+.054*t**3,-.056*t-.055*sin(t*pi),-.656*t))
    width=.021*(1-.38*t)*max(.025,min(1,(1-t)*6))
    blade.append([p+V((width*a,width*b,0)) for a,b in
                  [(-1,0),(-.69,-.22),(.26,-.32),(1,0),(.26,.32),(-.69,.22)]])
edge=strip('Vigil | blade pivot',blade,['Steel','EdgeLight','Iron'],guard,True,True,
      smooth=False,indices=[2]+[2,0,1,1,0,2]*9+[0],line=.0012)
def origin(o,p):
    for v in o.data.vertices:
        v.co-=p
    o.location=p
origin(weapon,grip)
origin(edge,hinge)
origin(guard,hinge)
for o in slides:
    origin(o,hinge)
ctx.view_layer.update()

# 11a | Pack a starter UV atlas on the editable cages.
# Mirrored seams intentionally share UVs. Repack after final symmetry edits.
if AUTO_UV:
    select(parts,face)
    ops.object.mode_set(mode='EDIT')
    ops.mesh.select_all(action='SELECT')
    ops.uv.smart_project(angle_limit=radians(62),island_margin=.0015,correct_aspect=False)
    ops.object.mode_set(mode='OBJECT')

# 11b | FK deform skeleton with Rigify human metarig bone names.
# No Rigify add-on or operators required. The root is a non-deforming control.
armdata=data.armatures.new('Seris | human skeleton')
rig=data.objects.new('Seris | FK rig',armdata)
groups['Rig'].objects.link(rig)
rig.show_in_front=False
armdata.display_type='OCTAHEDRAL'
select([rig],rig)
ops.object.mode_set(mode='EDIT')
def bone(name,a,b,parent=None,connect=False):
    eb=armdata.edit_bones.new(name)
    eb.head=a
    eb.tail=b
    if parent:
        eb.parent=armdata.edit_bones[parent]
        eb.use_connect=connect
    return eb
bone('root',(0,0,0),(0,-.18,0)).use_deform=False
spine=trunk+[neck,'spine.005',head]
levels=[.887,1.005,1.104,1.247,1.387,1.435,1.493,1.68]
for i,name in enumerate(spine):
    bone(name,(0,.008,levels[i]),(0,.008,levels[i+1]),spine[i-1] if i else 'root',i>0)
for s,suf in sides:
    bone('shoulder'+suf,(.035*s,.008,1.354),(.155*s,0,1.372),chest)
    def chain(names,coords,parent):
        for i,k in enumerate(names):
            v=[(s*x,y,z) for x,y,z in coords[i:i+2]]
            bone(k+suf,*v,parent,i>0)
            parent=k+suf
    chain(['upper_arm','forearm','hand'],[(.155,0,1.372),(.206,0,1.122),
          (.269,-.066,.935),(.286,-.103,.828)],'shoulder'+suf)
    chain(['thigh','shin','foot','toe'],[(.082,.01,.916),(.098,-.015,.494),
          (.104,0,.1),(.104,-.10,.038),(.104,-.151,.03)],'spine')
ops.object.mode_set(mode='OBJECT')
ctx.view_layer.update()

# 11c | Blender automatic heat weights on closed body cages. A constrained
# distance pass repairs zeros and prevents leakage between armour layers.
# Thin cloth uses the same automatic chain projection without a volume solve.
heat_targets=[o for o in parts if isinstance(mount[o],list) and budget[o]=='Body']
if HEAT_BIND:
    select(heat_targets+[rig],rig)
    try:
        ops.object.parent_set(type='ARMATURE_AUTO')
    except RuntimeError as err:
        print('Heat solver fallback:',err)
def smoothstep(t):
    t=min(1.,max(0.,t))
    return t*t*(3-2*t)
def local_weights(p,chain):
    # All chains are monotonic in rest Z. Crossfade at joints.
    sign=1 if armdata.bones[chain[0]].tail_local.z>armdata.bones[chain[0]].head_local.z else -1
    for i,k in enumerate(chain[:-1]):
        b=armdata.bones[k]
        width=min(.074,.36*min(b.length,armdata.bones[chain[i+1]].length))
        z=(p.z-b.tail_local.z)*sign
        if z<=-width:
            return {k:1.}
        if z<width:
            t=smoothstep(.5+.5*z/width)
            return {k:1-t,chain[i+1]:t}
    return {chain[-1]:1.}
def skin(o,chain):
    heat=[]
    for v in o.data.vertices:
        heat.append({o.vertex_groups[x.group].name:x.weight for x in v.groups
                    if o.vertex_groups[x.group].name in chain and x.weight>.001})
    o.vertex_groups.clear()
    vg={k:o.vertex_groups.new(name=k) for k in chain}
    used=0
    for v,raw in zip(o.data.vertices,heat):
        weights=local_weights(v.co,chain)
        raw={k:w for k,w in raw.items() if k in weights}
        norm=sum(raw.values())
        if norm>.01:
            used+=1
            weights={k:.40*w+.60*raw.get(k,0)/norm for k,w in weights.items()}
        for k,w in weights.items():
            vg[k].add([v.index],w,'REPLACE')
    o['Heat vertices']=used
    o.parent=rig
    mod=next((m for m in o.modifiers if m.type=='ARMATURE'),None)
    if mod is None:
        mod=o.modifiers.new('Skin | FK','ARMATURE')
    mod.object=rig
    mod.use_deform_preserve_volume=True
    # Keep deformation ahead of subdivision, cloth and contour generation.
    idx=1 if any(m.type=='MIRROR' for m in o.modifiers) else 0
    if o.modifiers.find(mod.name)!=idx:
        select([o],o)
        ops.object.modifier_move_to_index(modifier=mod.name,index=idx)
def attach(o,parent,socket=None):
    world=o.matrix_world.copy()
    o.parent=parent
    if socket:
        o.parent_type='BONE'
        o.parent_bone=socket
    # Bone-parented objects track the tail in Blender's default relative mode.
    mat=parent.matrix_world.copy()
    if socket:
        from mathutils import Matrix
        pb=parent.pose.bones[socket]
        mat=mat@pb.matrix@Matrix.Translation((0,pb.bone.length,0))
    o.matrix_parent_inverse=mat.inverted_safe()
    o.matrix_basis=world
for o in parts:
    target=mount[o]
    if isinstance(target,list):
        skin(o,target)
    elif isinstance(target,str):
        attach(o,rig,target)
    else:
        attach(o,target)
ctx.view_layer.update()
print('Heat coverage:',[(o.name,o['Heat vertices'],len(o.data.vertices)) for o in heat_targets])


# 11d | Reap is the only transformation channel. The telescoping tubes
# overlap at full extension. Blade children follow the moving bell axle.
def driven(o,prop,idx,expr):
    dr=o.driver_add(prop,idx).driver
    dr.type='SCRIPTED'
    var=dr.variables.new()
    var.name='reap'
    var.targets[0].id=weapon
    var.targets[0].data_path='["Reap"]'
    dr.expression=expr
for j,o in enumerate(slides):
    driven(o,'location',2,'0.726 - %.6f*reap'%(.19*(j+1)))
    driven(o,'scale',2,'1.0 + 1.60*reap')
driven(guard,'location',2,'0.726 - 0.57*reap')
driven(edge,'rotation_euler',1,'%.8f*reap'%radians(-98))

# The single blade opens into a deeper curve rather than spawning a second blade.
edge.shape_key_add(name='Basis')
hook=edge.shape_key_add(name='Reaper profile')
for v in hook.data:
    t=-v.co.z/.656
    v.co.x=(v.co.x-.01*t-.054*t**3)*(1.8-.65*t)+.21*t**3-.044*sin(pi*t)
    v.co.y*=.44
drv=hook.driver_add('value').driver
drv.type='AVERAGE'
var=drv.variables.new()
var.name='reap'
var.targets[0].id=weapon
var.targets[0].data_path='["Reap"]'

# 11e | Weight-bearing right leg, relaxed forward left leg and a raised sword.
# Solve two-link rotations in bind space. Preserve ankle plants in the idle.
def plant(s,suf):
    root=rig.pose.bones['spine']
    shift=V((-.066,0,-.022))
    lean=Euler((0,radians(4),radians(10)),'XYZ').to_quaternion()
    rest=root.bone.matrix_local.to_quaternion()
    root.rotation_mode='QUATERNION'
    root.rotation_quaternion=rest.inverted()@lean@rest
    root.location=rest.inverted()@shift
    thigh,shin,foot=[rig.pose.bones[n+suf] for n in ('thigh','shin','foot')]
    hip=root.bone.head_local+shift+lean@(thigh.bone.head_local-root.bone.head_local)
    target=V((-.133,.138,.10) if s<0 else (.138,-.124,.1))
    axis=(target-hip).normalized()
    pole=V((s*.30,-1.,0.))
    pole=(pole-axis*axis.dot(pole)).normalized()
    a,b=thigh.length,shin.length
    d=(target-hip).length
    run=(a*a-b*b+d*d)/(2*d)
    knee=hip+axis*run+pole*sqrt(max(0,a*a-run*run))
    q1=(thigh.bone.tail_local-thigh.bone.head_local).rotation_difference(knee-hip)
    q2=(shin.bone.tail_local-shin.bone.head_local).rotation_difference(target-knee)
    for pb,q in [(thigh,lean.inverted()@q1),(shin,q1.inverted()@q2),
                 (foot,q2.inverted()@Quaternion((0,0,1),(.25 if s>0 else -.29)))]:
        rest=pb.bone.matrix_local.to_quaternion()
        pb.rotation_mode='QUATERNION'
        pb.rotation_quaternion=rest.inverted()@q@rest
        for t in (1,40,84):
            pb.keyframe_insert(data_path='rotation_quaternion',frame=t,group=pb.name)
    for t in (1,40,84):
        root.keyframe_insert(data_path='rotation_quaternion',frame=t,group='spine')
        root.keyframe_insert(data_path='location',frame=t,group='spine')
from mathutils import Euler, Quaternion
from math import sqrt
for s,suf in sides:
    plant(s,suf)

# 11f | Breathing loop and single sweeping strike. Convert rest-space
# angles into bone space to keep the action independent of bone roll.

def animate(name,frame,angles):
    stance={'spine.002':(-2,3,0),chest:(0,-12,-6),head:(8,1,-29),
            'upper_arm.R':(-2,18,-2),'forearm.R':(-37,3,1),'hand.R':(36,37,-4),
            'upper_arm.L':(6,-26,1),'forearm.L':(-34,-14,-6),'hand.L':(-5,25,-24)}
    f={1:1,20:1,40:1,48:.32,56:0,61:0,67:0,75:.45,84:1}[frame]
    angles=[a+f*b for a,b in zip(angles,stance.get(name,(0,0,0)))]
    pb=rig.pose.bones[name]
    basis=pb.bone.matrix_local.to_quaternion()
    q=Euler(tuple(radians(x) for x in angles),'XYZ').to_quaternion()
    pb.rotation_mode='QUATERNION'
    pb.rotation_quaternion=basis.inverted()@q@basis
    pb.keyframe_insert(data_path='rotation_quaternion',frame=frame,group=name)
for frame,breath,turn,lift,sweep,elbow,wrist,opening in [
    (1,0,0,0,0,0,0,0),(20,1,0,0,0,0,0,0),(40,0,0,0,0,0,0,0),
    (48,0,5,-12,39,-10,14,.2),(56,0,-6,-4,86,-7,42,1),
    (61,0,31,-28,54,-26,33,1),(67,0,28,-48,5,-21,-8,.82),
    (75,0,9,-17,0,-16,3,.18),(84,0,0,0,0,0,0,0)]:
    animate('spine.002',frame,(breath*1.25,0,turn*.6))
    animate(chest,frame,(breath*.75,0,turn*.4))
    animate(head,frame,(-breath*1.6,-breath*1.3,-turn*.65+breath*2))
    animate('upper_arm.R',frame,(lift,sweep+breath*1.5,0))
    animate('forearm.R',frame,(elbow-breath*1.6,0,0))
    animate('hand.R',frame,(0,wrist,0))
    animate('upper_arm.L',frame,(-lift*.26,-breath*2-abs(turn)*.7,0))
    animate('hand.L',frame,(0,0,0))
    animate('forearm.L',frame,(-abs(turn)*.65-breath*2,0,0))
    weapon['Reap']=float(opening)
    weapon.keyframe_insert(data_path='["Reap"]',frame=frame)
rig.animation_data.action.name='Lantern Warden | Idle and attack'
weapon.animation_data.action.name='Vigil | Reaper transformation'
for frame,label in [(1,'Idle'),(40,'Loop end'),(41,'Attack'),(56,'Scythe'),
                    (61,'Strike'),(67,'Follow through'),(84,'Rest')]:
    sc.timeline_markers.new(label,frame=frame)
sc.frame_set(1)
select([rig],rig)
# 12 | Low three-quarter orthographic studio. Transparent hero plate.
section='Studio'
def studio(name,d,p,aim):
    obj=data.objects.new(name,d)
    groups['Studio'].objects.link(obj)
    obj.location=p
    obj.rotation_euler=(V(aim)-V(p)).to_track_quat('-Z','Y').to_euler()
    return obj
world=sc.world=data.worlds.new('SV | Mist')
world.use_nodes=True
wn=world.node_tree
bg=wn.nodes.get('Background')
bg.inputs[0].default_value=rgb('CEDAEC')
bg.inputs[1].default_value=.21
cam_bg=wn.nodes.new('ShaderNodeBackground')
cam_bg.inputs[0].default_value=rgb('E8E2DF')
mix=wn.nodes.new('ShaderNodeMixShader')
path=wn.nodes.new('ShaderNodeLightPath')
wn.links.new(path.outputs['Is Camera Ray'],mix.inputs[0])
wn.links.new(bg.outputs[0],mix.inputs[1])
wn.links.new(cam_bg.outputs[0],mix.inputs[2])
wn.links.new(mix.outputs[0],wn.nodes.get('World Output').inputs[0])
for name,pos,power,size,tint in [('Key',(-2.75,-3.3,4.2),189,2.1,'FFE2C2'),
        ('Fill',(3,-2,2),68,3,'E1C1FF'),('Rim',(1,2.5,3.4),270,2,'FFD3BD')]:
    d=data.lights.new(name,'AREA')
    d.energy,d.shape,d.size,d.color=power,'DISK',size,rgb(tint)[:3]
    d.use_shadow=False
    studio(name,d,pos,(0,0,1.0))
# Position the cyan fill in front of the glass, in the same bone space.
d=data.lights.new('Wick | turquoise','POINT')
d.color=rgb('48FFDF')[:3]
d.energy=.25
d.shadow_soft_size=.105
d.use_shadow=False
sc.frame_set(1)
lamp=studio('Lantern pool.L',d,lp+V((-.016,-.046,.009)),lp)
ctx.view_layer.update()
lamp.parent=rig
lamp.parent_type='BONE'
lamp.parent_bone=hips
lamp.matrix_parent_inverse=(armdata.bones[hips].matrix_local@Matrix.Translation((0,armdata.bones[hips].length,0))).inverted()
for m in M.values():
    for n in m.node_tree.nodes:
        if n.label=='Lantern reference':
            n.object=lamp
# Small transparent radial veil. It stays in the rig and renders in Eevee
# with independent alpha, so light survives compositing over a dark plate.
def wick_glow():
    m=color('Light veil','69FDE4')
    if hasattr(m,'surface_render_method'):
        m.surface_render_method='BLENDED'
    else:
        m.blend_method='BLEND'
    nt=m.node_tree
    nt.nodes.clear()
    def make(kind,x,y):
        nd=nt.nodes.new('ShaderNode'+kind)
        nd.location=x,y
        return nd
    link=nt.links.new
    tc=make('TexCoord',-905,0)
    d=make('VectorMath',-700,0)
    d.operation='DISTANCE'
    d.inputs[1].default_value=(.5,.5,.5)
    link(tc.outputs['Generated'],d.inputs[0])
    r=make('ValToRGB',-480,0)
    ramp=r.color_ramp
    ramp.elements[0].color=(.38,.38,.38,1)
    ramp.elements[1].position=.495
    ramp.elements[1].color=(0,0,0,1)
    for p,b in [(.09,.268),(.16,.115),(.28,.035),(.415,.006)]:
        ramp.elements.new(p).color=(b,b,b,1)
    link(d.outputs['Value'],r.inputs[0])
    em=make('Emission',-240,-190)
    em.inputs[0].default_value=rgb('3EFFE1')
    em.inputs[1].default_value=1.65
    # Reduce the radiance as well as alpha toward the outer edge.
    power=make('Math',-228,-410)
    power.operation='MULTIPLY'
    power.inputs[1].default_value=5.6
    link(r.outputs[0],power.inputs[0])
    link(power.outputs[0],em.inputs[1])
    clear=make('BsdfTransparent',-226,-46)
    mix=make('MixShader',8,20)
    link(r.outputs[0],mix.inputs[0])
    link(clear.outputs[0],mix.inputs[1])
    link(em.outputs[0],mix.inputs[2])
    link(mix.outputs[0],make('OutputMaterial',220,10).inputs[0])
    geo=data.meshes.new('Wick aura')
    # The veil faces the portrait camera and covers only the wick neighbourhood.
    geo.from_pydata([(-.158,-.158,0),(.158,-.158,0),(.158,.158,0),(-.158,.158,0)],[],[(0,1,2,3)])
    geo.materials.append(m)
    aura=data.objects.new('Wick aura | omit on export',geo)
    groups['Studio'].objects.link(aura)
    aura.location=lp+V((-.063,-.074,.003))
    aura.rotation_euler=V((-.58,-1,-.086)).to_track_quat('Z','Y').to_euler()
    aura.parent=rig
    aura.parent_type='BONE'
    aura.parent_bone=hips
    aura.matrix_parent_inverse=lamp.matrix_parent_inverse.copy()
    # Discard Z for a camera-facing two-dimensional gradient.
    flat=make('VectorMath',-724,260)
    flat.operation='MULTIPLY'
    flat.inputs[1].default_value=(1,1,0)
    link(tc.outputs['Generated'],flat.inputs[0])
    link(flat.outputs[0],d.inputs[0])
    d.inputs[1].default_value=(.5,.5,0)
    parts.append(aura)
    budget[aura]='Studio'
    return aura
aura=wick_glow()
cd=data.cameras.new('Portrait | ortho')
cd.type='ORTHO'
cd.ortho_scale=1.91
aim=V((-.082,0,.827))
sc.camera=studio('Seris | three quarter',cd,aim+V((-3.29,-5.7,-.49)),aim)
# Pull back during the slash so the blade tips stay in frame.
home=sc.camera.location.copy()
for frame,scale,dx,dz in [(1,1.91,0,0),(39,1.91,0,0),(48,2.4,-.17,.03),
                (54,2.65,-.42,.19),(57,2.65,-.42,.19),(62,3.35,-.28,.13),
                (68,3.15,.12,.02),(76,2.49,.02,0),(84,1.91,0,0)]:
    cd.ortho_scale=scale
    cd.keyframe_insert(data_path='ortho_scale',frame=frame)
    sc.camera.location=home+V((dx,0,dz))
    sc.camera.keyframe_insert(data_path='location',frame=frame)
sc.frame_set(1)
sc.render.resolution_x=int(PREVIEW_SIZE*.85)
sc.render.resolution_y=PREVIEW_SIZE
sc.render.image_settings.color_depth='8'
sc.render.resolution_percentage=100
sc.render.image_settings.file_format='PNG'
sc.render.image_settings.color_mode='RGBA'
sc.render.pixel_aspect_x=sc.render.pixel_aspect_y=1
if hasattr(sc,'eevee') and hasattr(sc.eevee,'taa_render_samples'):
    sc.eevee.taa_render_samples=48

# Fine internal creases and a stronger exterior stroke, both sepia.
sc.render.use_freestyle=INK_PASS and getattr(bpy.app.build_options,'freestyle',False)
if sc.render.use_freestyle:
    fs=ctx.view_layer.freestyle_settings
    fs.mode='EDITOR'
    fs.crease_angle=radians(99)
    while len(fs.linesets):
        fs.linesets.remove(fs.linesets[0])
    for name,pixels,opacity,tags in [
        ('Interior',.77,.76,('silhouette','crease','border')),
        ('Exterior',1.64,.96,('external_contour',))]:
        lines=fs.linesets.new(name)
        lines.select_by_edge_types=True
        for k in ('silhouette','crease','border','external_contour','contour',
                  'suggestive_contour','ridge_valley','material_boundary','edge_mark'):
            setattr(lines,'select_'+k,k in tags)
        lines.select_by_collection=True
        lines.collection=groups['Studio']
        lines.collection_negation='EXCLUSIVE'
        ink=lines.linestyle
        ink.color=rgb('421F28')[:3]
        ink.thickness=pixels*PREVIEW_SIZE/1440
        ink.alpha=opacity
        ink.caps='ROUND'

# 13 | Audit evaluated triangles, including all ink shells, cloth and weapon.
ctx.view_layer.update()
dg=ctx.evaluated_depsgraph_get()
counts=Counter()
zz=[]
for o in parts:
    ev=o.evaluated_get(dg)
    me=ev.data
    me.calc_loop_triangles()
    counts[budget[o]]+=len(me.loop_triangles)
    if budget[o] not in ('Vigil','Studio'):
        zz.extend((ev.matrix_world@v.co).z for v in me.vertices)
total=sum(counts.values())
sc['SV triangles']=total
sc['SV posed height']=max(zz)-min(zz)
sc['SV bind height']=1.70    # Posed height is reduced by the bent knee.
sc['SV mesh setting']='Game' if GAME_LOD else 'Hero'
sc['SV triangles by collection']=dict(counts)
print('SERIS',counts,total,min(zz),max(zz),flush=True)
if total>=(25000 if GAME_LOD else 40000):
    raise RuntimeError('Over budget: %d evaluated triangles'%total)
if RENDER:
    dest=Path(PREVIEW_DIR or (bpy.path.abspath('//') if data.filepath else Path.home()))
    for folder in (dest,Path(tempfile.gettempdir())):
        try:
            folder.mkdir(parents=True,exist_ok=True)
            stem='Seris_Game' if GAME_LOD else 'Seris_Hero'
            out=folder/(stem+'.png')
            if out.exists():
                for index in range(1,10000):
                    candidate=folder/(stem+'_%03d.png'%index)
                    if not candidate.exists():
                        out=candidate
                        break
                else:
                    continue
            sc.render.filepath=str(out)
            ops.render.render(write_still=True)
            if out.exists():
                print('Preview written to',out)
                break
        except (OSError,RuntimeError) as err:
            print(err)
    else:
        raise RuntimeError("Could not write PNG. Set PREVIEW_DIR to a writable folder.")


# 14 | Hand finishing in Blender
# 1. In Armature > Rest Position hide Hair and Portrait. Select Body | Face | orbital
#    and lip loops. In Edit Mode use Numpad 1 and 3, Alt-click each ring, then
#    O (Connected Only) and G to fit the eyelid, chin and lips. In Sculpt Mode
#    use Grab and Shift-Smooth without remeshing. Restore Portrait and reseat
#    the eye shells and scar. Refine the three embedded paintings using their
#    local projections, or bake to the reviewed UVs. The mouth is closed.
# 2. Isolate SV | Hair. Alt-click cross-sections on the veil and gathered waves
#    in Edit Mode. Use G/R/S with a small connected falloff to seat the bell,
#    reveal the right eye and keep the rear embroidery legible. Test frame 56.
# 3. Restore Pose Position. Enable In Front on the rig. Select rig, Shift-select mesh, enter Weight
#    Paint and switch on Auto Normalize. Scrub 48, 56, 61 and 67. Smooth elbow,
#    neck, shoulder and torso blends. Test both knees with a temporary bend.
#    Alt-R to reset test bends, then Weights > Normalize All and Limit Total 4.
# 4. Check the right fingers on Vigil and left cuff against the lantern. Trim
#    any clipping at the belts and hanging folds. Rigid items are bone-parented.
#    Add secondary motion for coat, waves, lantern and chimes if needed.
# 5. On an export copy review mirrored UVs, remove Studio, consolidate materials,
#    bake FK and Vigil drivers and recreate the Eevee ramps in the game engine.
#    Export idle 1-40 and attack 41-84. Recount triangles after edits.

