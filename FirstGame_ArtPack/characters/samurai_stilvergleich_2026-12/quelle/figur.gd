extends Node3D
## Standalone render rig. One unit = one display pixel. Local +Z faces the viewer, -X is her right hand.
const HAIR = "38271e"
const LOCK = "493423"
const GOLD = "e9ad49"
const EDGE = "ffdf83"
const HIDE = "362334"
const PLATE = "503443"
const SHOES = "381e23"
const SKIN = "ffba89"
const SILK = "e71932"
const CORD = "9c1025"
const IRIS = "211626"
const STEEL = "c8daee"
const SHADE = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 dye : source_color;
uniform float metal;
uniform bool arcade;
void fragment() {
    vec3 n=normalize(NORMAL);
    float k=dot(n,normalize(vec3(-0.49,0.8,0.53)));
    float s=max(0.0,dot(n,normalize(vec3(-0.36,0.71,0.65))));
    float edge=max(0.0,dot(n,normalize(vec3(0.48,0.48,-0.43))));
    float rim=pow(1.0-max(0.0,n.z),3.0);
    float silk=pow(s,14.0);
    vec3 warm=vec3(1.0,0.73,0.36);
    vec3 col=dye.rgb*(vec3(.39,.30,.34)+vec3(.9,.84,.72)*max(k,0.0));
    col+=mix(vec3(.045,.03,.021),warm,metal)*silk;
    col+=vec3(.13,.16,.25)*pow(max(0.0,dot(n,normalize(vec3(.8,-.25,.25)))),8.0)*(.1+metal);
    col+=warm*(.06+.66*metal)*pow(edge,4.0)+rim*(warm*.23+.13*vec3(.33,.31,.52));
    if(arcade){
        float band=k<-.27?.24:(k<.32?.55:(k<.81?.99:1.26));
        col=dye.rgb*band;
        if((s>.95 && metal>.1) || (edge>.72 && metal>.08)) col=mix(col,vec3(1.,.61,.12),.66);
    }
    ALBEDO=col;
}
"""
var pixel: bool
var shader = Shader.new()
var mats = {}
var ball_mesh = SphereMesh.new()
var pivot: Node3D
var spine: Node3D
var head: Node3D
var tail: Node3D
var cape: Node3D
var weapon: Node3D
var eyes = []
var limbs = []
var grip: Node3D

func joint(parent, xyz=Vector3.ZERO):
    var n=Node3D.new()
    parent.add_child(n)
    n.position=xyz
    return n

func material(tint, spec):
    var key=tint+str(spec)
    if not mats.has(key):
        var mat=ShaderMaterial.new()
        mat.shader=shader
        var ink={HAIR:"302714",LOCK:"59461c",GOLD:"ffd049",EDGE:"fff47b",HIDE:"241933",PLATE:"44304b",SHOES:"28172d",SILK:"ff1027",CORD:"a6002a",SKIN:"ffbf83"}
        mat.set_shader_parameter("dye",Color(ink.get(tint,tint) if pixel else tint))
        mat.set_shader_parameter("metal",float(spec))
        mat.set_shader_parameter("arcade",pixel)
        mats[key]=mat
    return mats[key]

func mesh_node(parent, mesh, tint, spec):
    var n=MeshInstance3D.new()
    parent.add_child(n)
    n.mesh=mesh
    n.material_override=material(tint,spec)
    n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return n

func ball(parent, p, r, tint, spec=0.0, tilt=0.0):
    var n=mesh_node(parent,ball_mesh,tint,spec)
    n.transform=Transform3D(Basis(Vector3.FORWARD,tilt)*Basis.from_scale(r),p)
    return n

func free_mesh(parent, points, cols, rows, tint, spec, closed=true):
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for p in points: st.add_vertex(p)
    for j in rows-1:
        for i in (cols if closed else cols-1):
            var a=j*cols+i
            var b=j*cols+(i+1)%cols
            for index in [a,a+cols,b,b,a+cols,b+cols]: st.add_index(index)
    st.generate_normals()
    return mesh_node(parent,st.commit(),tint,spec)

## Tapered sweeping surfaces with a continuous local frame.
func sweep(parent, path, radii, tint, spec=0.0, oval=1.0, count=16):
    var pts=PackedVector3Array()
    var axis=Vector3.RIGHT
    for j in path.size():
        var t=(path[mini(path.size()-1,j+1)]-path[maxi(0,j-1)]).normalized()
        if abs(axis.dot(t))>0.98: axis=Vector3.UP
        var v=t.cross(axis).normalized()
        axis=v.cross(t).normalized()
        for i in count:
            var a=TAU*i/count
            pts.append(path[j]+radii[j]*(axis*cos(a)+v*sin(a)*oval))
    return free_mesh(parent,pts,count,path.size(),tint,spec)

func band(parent, y, top, r0, r1, oval, color, spec=0.2):
    return sweep(parent,[Vector3(0,y,0),Vector3(0,y+minf(.08,(top-y)*.25),0),Vector3(0,top-minf(.08,(top-y)*.25),0),Vector3(0,top,0)],[.05,r0,r1,.05],color,spec,oval,24)

func make_head():
    head=joint(spine,Vector3(0,49.5,2))
    var size=joint(head)
    size.scale=Vector3(1.16,1.09,1.16) if pixel else Vector3(1.12,1.04,1.12)
    ball(size,Vector3(0,-1,1),Vector3(24.4,23.7,23.8),SKIN)
    ball(size,Vector3(0,3,-4.5),Vector3(27.5,27.2,25.9),HAIR,.12)
    for side in [-1,1]:
        var e=joint(size,Vector3(side*10,-4,22.2))
        e.rotation.y=side*.38
        eyes.append(e)
        ball(e,Vector3.ZERO,Vector3(3.55,7,1.8),IRIS,.07)
        ball(e,Vector3(-.8,2.7,1.66),Vector3(1.05,1.25,.42),"fff4d8")
        ball(e,Vector3(side*1,7.8,-1.7),Vector3(4.3,.96,1.66),HAIR,0,-side*.21)
        ball(e,Vector3(side*4,-5.7,-1.6),Vector3(3.5,1.4,.85),"ee896e")
        ball(size,Vector3(side*23,-4,4),Vector3(4.2,6,4.5),SKIN)
        ball(size,Vector3(side*24,-9,6.8),Vector3(1.65,2.1,1.55),GOLD,.74)
        sweep(size,[Vector3(side*3,27,6),Vector3(side*15,20,11),Vector3(side*20,11,13),Vector3(side*20,0,14),Vector3(side*21,-10,11),Vector3(side*19,-15,11)],[4,9.3,7,4.8,2.4,.05],HAIR,.15)
        for t in [0,1,2]:
            var x=side*(11+t*5)
            sweep(size,[Vector3(x*.18,26,-18),Vector3(x*.93,22-t*3,-14),Vector3(x*1.1,12,-16+t*2),Vector3(x,0,-16+t*1.4),Vector3(x*.55,-13,-13)],[2.5,6.5,7,6,1],LOCK if t==1 else HAIR,.14)
    ball(size,Vector3(0,-12.1,21.5),Vector3(1.55,.55,.44),"9a433a")
    # Broad swept fringe. A loose tapered lock clears the nearer eye.
    for i in 3:
        var dx=10*i
        sweep(size,[Vector3(6,23,-12),Vector3(7,25,4),Vector3(6-dx*.33,21,14),Vector3(3-dx*.68,15,20-i*2),Vector3(-3-dx*.72,9,23-i*4),Vector3(-9-dx*.63,4-i*2,22-i*5)],[5,7,8,7.3-i,4,.09],LOCK if i==1 else HAIR,.18,.89)
    sweep(size,[Vector3(2,25,5),Vector3(13,20,13),Vector3(17,12,17),Vector3(20,5,16),Vector3(22,-2,14)],[6,8,5,3,.1],LOCK,.13)
    # Hair tie and curved ponytail.
    var tie=joint(size,Vector3(0,20,-20))
    tie.rotation.x=-.96
    band(tie,-9,4,10.8,9.9,1,SILK if pixel else GOLD,.6)
    band(tie,1.5,3,9,9,1,EDGE,.8)
    tail=joint(tie,Vector3(0,2,0))
    tail.rotation.x=.96
    var plume=joint(tail)
    for k in [-1,0,1]:
        var x=k*4.8
        sweep(plume,[Vector3.ZERO,Vector3(x*.52,6,-6),Vector3(x,7,-16),Vector3(x,1,-26),Vector3(x-1,-11,-30),Vector3(x-2,-22,-33),Vector3(x-3,-29,-38),Vector3(x*.6-6,-32,-44),Vector3(x*.18-8,-31,-49),Vector3(-10,-25,-54)],
            [5,9,11.8,12.9,12.2,11.3,9.1,6.6,3.8,.08],LOCK if k==0 else HAIR,.23,1.25)

func make_cape():
    cape=joint(spine,Vector3(0,27,-8))
    var path=PackedVector3Array()
    for j in 17:
        var t=j/16.0
        for i in 25:
            var u=i/12.0-1.0
            var y=-32*t+14*t*u+sin(t*TAU)*3.2+(abs(u)*3.7+sin(6*u)*1.5)*t
            var x=u*(13+19*t)+sin(4*t)*3.8
            var z=-39*t-7*sin(t*PI)+cos(u*8.6+.7*t)*(1.3+2*t)+u*u*3
            path.append(Vector3(x,y,z))
    free_mesh(cape,path,25,17,SILK,.23,false)
    for i in [-1,1]:
        var seam=[]
        var width=[]
        for j in 17:
            seam.append(path[j*25+(0 if i<0 else 24)])
            width.append(1.02)
        sweep(cape,seam,width,"ff4533",.16,1,7)
    band(spine,24,31,16,12,.87,SILK,.18)
    ball(spine,Vector3(0,25,-2),Vector3(15.7,5.5,12.6),SILK,.16)
    ball(spine,Vector3(0,24,10.5),Vector3(3.8,3.8,1.3),GOLD,.7)

func make_sword():
    weapon=joint(pivot)
    band(weapon,-10,5,1.65,1.65,1,HIDE)
    for j in 4: band(weapon,-8+j*3,-6.8+j*3,1.72,1.72,1,CORD)
    band(weapon,-11,-9,2,2,1,GOLD,.64)
    band(weapon,4.5,6.8,5.7,5.2,.92,GOLD,.8)
    band(weapon,6.7,10,2.2,2,.61,EDGE,.7)
    var faces=PackedVector3Array()
    for j in 18:
        var t=j/17.0
        var w=(3.4-1.08*t)*(1.0 if j<17 else .022)
        var center=Vector3(0,9+t*42,5*t*t)
        for pt in [Vector3(0,0,-w),Vector3(.88,0,-w*.22),Vector3(0,0,w),Vector3(-.88,0,-w*.22)]:
            faces.append(center+pt)
    free_mesh(weapon,faces,4,18,STEEL,.73)
    var edge=[]
    var widths=[]
    for j in 18:
        edge.append(faces[j*4+2])
        widths.append(.58)
    sweep(weapon,edge,widths,"fffff4",.9,1,6)
    # A narrow spine keeps the edge continuous when the camera sees the blade edge-on.
    sweep(weapon,[Vector3(0,8,0),Vector3(0,12,0),Vector3(0,31,1.3),Vector3(0,48,4.35),Vector3(0,51,5)],[1.35,1.45,1.32,1.13,.1],STEEL,.48,1,8)

func build(is_pixel):
    pixel=is_pixel
    shader.code=SHADE
    ball_mesh.radius=1
    ball_mesh.height=2
    ball_mesh.radial_segments=24
    ball_mesh.rings=14
    pivot=joint(self,Vector3.UP*30)
    spine=joint(pivot)
    ball(spine,Vector3(0,11,0),Vector3(12.8,16,10.8),HIDE)
    band(spine,7,21,12.4,15,.8,PLATE)
    for i in [8,20]: band(spine,i,i+1.4,13+i*.11,13+i*.11,.8,GOLD,.5)
    for i in 3:
        band(spine,-9+i*5,-3+i*5,18.3-i*1.4,15.9-i*1.4,.76,PLATE,.18)
        band(spine,-9+i*5,-7.7+i*5,18.6-i*1.4,18.1-i*1.4,.77,GOLD,.54)
    band(spine,4,9,14,14,.86,CORD)
    ball(spine,Vector3(0,6.5,12),Vector3(3.3,3,1.35),GOLD,.75)
    for side in [-1,1]:
        var thigh=joint(pivot)
        var shin=joint(pivot)
        var boot=joint(pivot)
        var upper=joint(pivot)
        var lower=joint(pivot)
        var hand=joint(pivot)
        if side==-1: grip=hand
        ball(thigh,Vector3(0,.52,0),Vector3(7.7,.78,7.5),HIDE)
        ball(shin,Vector3(0,.52,0),Vector3(6.6,.78,6),SHOES)
        band(shin,.18,1.12,5.3,6.5,.98,SHOES)
        band(shin,.88,1.06,6.8,6.8,.99,GOLD,.62)
        ball(boot,Vector3(0,-1,2.5),Vector3(7,6,9.8),SHOES,.13)
        ball(boot,Vector3(0,-4,2.6),Vector3(7.25,3,10),"211521")
        ball(upper,Vector3(0,.5,0),Vector3(5.4,.79,5.4),HIDE)
        for j in 3:
            band(upper,.3*j-.13,.31*j+.21,7.95-j*.33,7.2-j*.4,1,PLATE,.24)
            band(upper,.3*j+.1,.30*j+.22,7.8-j*.26,7.4-j*.24,1,GOLD,.57)
        ball(lower,Vector3(0,.5,0),Vector3(5.2,.75,5.1),HIDE)
        band(lower,.15,.93,6,4.6,1,PLATE)
        band(lower,.8,.99,5,4.8,1,GOLD,.67)
        ball(hand,Vector3.ZERO,Vector3(4.7,5.4,4.9),SKIN)
        ball(hand,Vector3(-side*2,2,2),Vector3(3.3,2.6,3.4),SKIN)
        limbs.append([thigh,shin,boot,upper,lower,hand])
    make_cape()
    make_head()
    make_sword()

# The y axis of every segment points at its distal joint.
func along(v, length_scale=true):
    var y=v.normalized()
    var x=y.cross(Vector3.BACK if abs(y.z)<.94 else Vector3.UP).normalized()
    return Basis(x,y*(v.length() if length_scale else 1.0),x.cross(y))

func bone(n,a,b):
    n.transform=Transform3D(along(b-a),a)

# Two-bone IK with a pole vector. Stylised shortening keeps the elbow on the correct side.
func middle(a,b,pole,radius):
    var v=b-a
    var u=v.normalized()
    var normal=(pole-u*pole.dot(u)).normalized()
    return a.lerp(b,.5)+normal*sqrt(maxf(3.0,radius*radius-v.length_squared()*.25))

# Per stroke: azimuth, elevation, torso turn, hand extension, drop. Positive azimuth sweeps to local +X.
const CUTS = {
  1:[[32,-32,7,0,0],[95,-6,32,1,3],[121,11,45,2,6],[12,-12,6,9,7],[-65,-17,-36,8,7],[-92,-23,-43,3,5],[-77,-36,-29,1,3],[-42,-37,-11,0,1]],
  2:[[-52,-32,0,0,1],[-32,-11,-20,-6,4],[-12,1,-34,-10,7],[0,2,15,16,6],[0,3,19,17,7],[2,0,16,13,6],[-20,-12,3,5,4],[-47,-26,0,0,1]],
  3:[[-66,-28,-12,0,1],[-93,14,-33,1,5],[-96,58,-43,1,7],[-16,11,0,12,8],[49,-28,30,8,10],[82,-31,39,5,8],[50,-36,24,1,4],[-28,-32,0,0,2]],
  4:[[25,-31,4,0,1],[105,-10,32,2,4],[133,0,62,4,6],[0,0,1,13,8],[-82,-4,-57,8,7],[-132,-10,-92,4,5],[-175,-12,-124,2,4],[-212,-14,-153,1,2]],
  5:[[-132,-14,-146,2,2],[-112,-20,-104,2,4],[-87,-15,-67,5,6],[0,0,0,12,7],[78,8,48,9,7],[133,14,92,7,6],[163,10,122,3,4],[189,0,154,2,2]],
  6:[[160,7,152,1,1],[150,13,118,2,2],[112,27,73,3,3],[5,4,0,11,6],[-72,-19,-54,8,9],[-106,-22,-73,5,9],[-83,-29,-48,3,6],[-54,-32,-12,1,2]],
  7:[[-58,-27,1,0,2],[-24,-16,-23,-2,7],[-4,-3,-35,-6,12],[0,12,17,17,9],[3,15,23,16,6],[22,23,30,10,5],[6,17,23,6,3],[-29,-8,1,0,1]],
  8:[[78,19,32,2,4],[109,26,58,4,7],[5,-5,3,12,8],[-98,-19,-55,8,10],[-5,1,-4,12,7],[90,24,47,8,5],[55,15,28,2,4],[-32,-11,2,1,1]],
  9:[[-50,-18,-10,1,2],[-93,-12,-42,0,6],[-129,-5,-69,-2,12],[-12,5,-2,13,10],[88,3,70,10,8],[171,-8,146,7,6],[253,-24,243,3,4],[308,-30,346,1,2]]
}

func pose(action, i, count, direction):
    var f=float(i)/maxi(1,count-1)
    var phase=TAU*i/count
    var bob=0.0
    var lean=0.0
    var turn=0.0
    var roll=0.0
    var tilt=0.0
    var step=0.0
    var speed=0.0
    var yaw=-47.0
    var pitch=-32.0
    var reach=0.0
    var lag=0.0
    var hip=30.0
    var azimuth=direction*45.0+90.0
    var sweep_pose=action.begins_with("hit") or action=="charge"
    var running=action in ["run","walk","spin_run"]
    var offset=0.0
    if sweep_pose:
        var cut=9 if action=="charge" else int(action.substr(3))
        var frame=2 if action=="charge" else i
        var q=CUTS[cut][frame]
        yaw=q[0];pitch=q[1];turn=q[2];reach=q[3];bob=-q[4]
        lag=clampf((turn-CUTS[cut][maxi(0,frame-1)][2])*.5,-45,45)
        lean=clampf(reach*.98+6.0,0,20)
        step=9.0*sin(PI*f)
        if action=="charge":
            pitch+=sin(phase)*4
            bob+=sin(phase)*1.3
            lag=sin(phase)*9
            step=7
        if cut in [4,5,6,9]:
            offset=turn*.67
    elif running:
        speed=1.0 if action!="walk" else .55
        step=sin(phase)*17*speed
        lean=speed*17
        bob=sin(phase*2-.5)*2*speed-2
        turn=sin(phase)*-17*speed
        yaw=-107-sin(phase+.5)*32*speed
        pitch=-10+cos(phase)*12*speed
        if action=="spin_run":
            turn+=phase*180/PI
            offset=turn*.81
            lag=12.0
            yaw=turn-61
            pitch=-4+sin(phase)*9
            lean=7
    elif action=="turn":
        azimuth+=(f-1)*45
        turn=(1-f)*32
        offset=-24*sin(PI*f)
        lag=-30*sin(f*PI)
        bob=-3*sin(f*PI)
    elif action=="dodge":
        roll=360*f
        bob=sin(PI*f)*13-3
        lean=18*sin(PI*f)
        yaw=-116
        pitch=-10-24*cos(phase)
        turn=-16*sin(phase)
    elif action=="death":
        var v=smoothstep(.05,.87,f)
        roll=85*v
        tilt=-14*sin(f*PI)
        hip=lerpf(30,16,v)
        yaw=-49-41*v
        pitch=-31+28*v
        turn=-14*v
    elif action=="hurt":
        tilt=-16*sin(f*PI+.5)
        lean=-23*cos(f*1.52)
        bob=-4*(1-f)
        yaw=-91+43*f
        pitch=21-53*f
    elif action=="slide":
        lean=-34+12*f
        bob=-17+4*f
        yaw=-103
        pitch=-9+5*sin(phase)
        speed=1.0
        step=17
    elif action=="jump_start" or action=="landing":
        var t=f if action=="jump_start" else 1-f
        bob=-14*t
        lean=25*t
        yaw=-51-48*t
        pitch=-29+15*t
    elif action in ["jump","fall","dive"]:
        var rising=action=="jump"
        var diving=action=="dive"
        lean=33+6*f if diving else lerpf(-7,12,f if rising else 1-f)
        bob=4*sin(PI*f)
        step=11
        yaw=-18 if diving else -78-35*f
        pitch=-61+5*f if diving else (38*f if rising else 27-44*f)
        turn=25 if diving else -19
        lag=35 if diving else (-16 if rising else 15)
    else:
        bob=sin(phase)*1.32
        turn=sin(phase+.3)*3
        pitch+=cos(phase)*2.5
    rotation.y=deg_to_rad(azimuth)
    pivot.position=Vector3(0,hip+bob,0)
    if action=="dodge":
        pivot.position+=Vector3.UP*30-Basis(Vector3.RIGHT,deg_to_rad(roll))*Vector3.UP*30
    pivot.rotation_degrees=Vector3(roll,0,tilt)
    spine.rotation_degrees=Vector3(lean,turn,0)
    head.rotation_degrees=Vector3(-lean*.48+2,-clampf(turn*.57,-35,35),-tilt*.3)
    for eye in eyes:
        eye.scale.y=.12 if (action=="idle" and i==6) or action=="death" and i>1 or action=="hurt" and i==0 else 1.0
    var motion=sin(phase-.85)
    tail.scale=Vector3.ONE
    tail.rotation_degrees=Vector3(55+speed*9+motion*(4+speed*6)+lag*.25,16+lag+motion*9,-11+motion*4)
    cape.rotation_degrees=Vector3(2+speed*9+motion*(5+speed*4)+abs(lag)*.3,lag+motion*8+23,4-motion*6)
    if action=="spin_run": tail.rotation_degrees.x-=24
    if action=="dodge":
        # The ponytail folds against the shoulder as the body rolls.
        var tuck=sin(PI*f)
        tail.rotation_degrees.x-=tuck*55
        tail.rotation_degrees.y+=tuck*40
        tail.scale=Vector3.ONE.lerp(Vector3(.85,.76,.62),tuck)
        cape.rotation_degrees.x+=tuck*28
    if action=="death":
        cape.rotation_degrees.x=-4-48*f
        tail.rotation_degrees.x=56-69*f
        tail.rotation_degrees.y=18+72*f
        tail.rotation_degrees.z=-11-24*f
    var dir=Vector3(sin(deg_to_rad(yaw))*cos(deg_to_rad(pitch)),sin(deg_to_rad(pitch)),cos(deg_to_rad(yaw))*cos(deg_to_rad(pitch)))
    var fist=Vector3.ZERO
    for j in 2:
        var side=j*2-1
        var leg=limbs[j]
        var phase_leg=phase+PI*j
        var base=Vector3(side*7,0,0)
        var foot=Vector3(side*(12+abs(step)*.16),6.8-hip-bob,-side*(8+step))
        if running:
            foot.z=step*-side
            foot.y+=maxf(0,cos(phase_leg))*12*speed
        if action in ["jump","fall","dive","dodge"]:
            foot.y= -11+side*5+sin(phase_leg)*3
            foot.z=-side*11
            if action=="dodge":
                foot=Vector3(12*side,-21,-8*side).lerp(Vector3(8*side,-6,-10),sin(PI*f))
        if action=="death": foot.y=lerpf(foot.y,-25,smoothstep(.1,.8,f))
        if action=="slide": foot.z=29 if j==0 else -8
        var feet_spin=Basis(Vector3.UP,deg_to_rad(offset))
        foot=feet_spin*foot
        base=feet_spin*base
        var knee=middle(base,foot,feet_spin*Vector3(side*.46,0,1),14.1)
        bone(leg[0],base,knee)
        bone(leg[1],foot,knee)
        leg[2].transform=Transform3D(feet_spin*Basis(Vector3.UP,side*.33)*Basis(Vector3.RIGHT,0.56*maxf(cos(phase_leg),0) if running else 0.0),foot)
        var shoulder=spine.transform*Vector3(side*13.8,20.5,0)
        var goal=spine.transform*Vector3(side*18.6,1,6)
        if running:
            goal=spine.transform*Vector3(side*18,5+5*cos(phase_leg),side*step+4)
        if action in ["jump","fall","dive"]: goal=spine.transform*Vector3(side*26,14+sin(phase_leg)*8,4)
        if action=="slide": goal=Vector3(side*21,-2,-10)
        if action=="dodge": goal=Vector3(side*12,18,23)
        if action=="death": goal=Vector3(side*(19+f*7),2,-2)
        if sweep_pose:
            if j==0:
                var delta=Vector3(dir.x*.57,dir.y*.68,dir.z*.57)*18
                goal=shoulder+delta+Vector3(0,-6,12+reach*.7)
                if absf(turn)>95: goal=shoulder+dir*17-Vector3.UP*7
                goal=shoulder+(goal-shoulder).limit_length(28)
                if action=="hit2" or action=="hit7":
                    goal=Vector3(-8,14,15+reach)
            else:
                goal=spine.transform*Vector3(18+abs(lag)*.1,10,-10-reach*.45)
                if action=="charge" or (action=="hit9" and i<4): goal=fist-dir*7
        if j==0: fist=goal
        var elbow=middle(shoulder,goal,spine.basis*Vector3(side*.55,-.42,-.8),13.3)
        bone(leg[3],shoulder,elbow)
        bone(leg[4],elbow,goal)
        leg[5].position=goal
    weapon.transform=Transform3D(along(dir,false),fist)
