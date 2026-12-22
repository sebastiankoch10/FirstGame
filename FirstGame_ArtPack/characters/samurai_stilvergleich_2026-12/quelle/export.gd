extends SceneTree
# Launch instructions in README.md. The Godot project stays untouched.
const DIRS = ["right","up_right","up","up_left","left","down_left","down","down_right"]
const SETS = [
    {"idle":8,"walk":8,"run":8,"turn":4,"jump_start":4},
    {"jump":4,"fall":4,"dive":4,"landing":4,"slide":4,"dodge":8,"hurt":4},
    {"hit1":8,"hit2":8,"hit3":8,"death":8},
    {"hit4":8,"hit5":8,"hit6":8,"spin_run":8},
    {"hit7":8,"hit8":8,"hit9":8,"charge":8}
]
const CELL=Vector2i(256,224)
const ORIGIN=Vector2i(128,154)
var stage = SubViewport.new()
var sample = "probe" in OS.get_cmdline_user_args()
var out = OS.get_environment("LOCALAPPDATA").path_join("FirstGame-Tests/godot/stilprobe/")
var target = OS.get_environment("SAMURAI_DIR")
var model
var errors=0
var pixel = false

func _initialize():
    run.call_deferred()

func run():
    if target.is_empty(): target=get_script().resource_path.get_base_dir().get_base_dir()
    if not sample and not "build" in OS.get_cmdline_user_args():
        quit(2)
        return
    root.position=Vector2i(0,20000)
    root.add_child(stage)
    stage.transparent_bg=true
    stage.size=CELL*2
    stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    stage.msaa_3d=Viewport.MSAA_4X
    var camera=Camera3D.new()
    stage.add_child(camera)
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.size=CELL.y
    camera.far=1500
    var pitch=deg_to_rad(15.0)
    var center=Vector3.UP*(ORIGIN.y-CELL.y*.5)/cos(pitch)
    camera.position=center+Vector3(0,sin(pitch),cos(pitch))*440
    camera.look_at(center)
    DirAccess.make_dir_recursive_absolute(out)
    for name in ["diorama","arcade"]:
        pixel=name=="arcade"
        model=load(target.path_join("quelle/figur.gd")).new()
        stage.add_child(model)
        model.build(pixel)
        await RenderingServer.frame_post_draw
        if sample:
            await probe(name)
        else:
            await build(name)
        model.free()
    print("RENDER ", "PASS" if errors==0 else "FAIL "+str(errors))
    quit(0 if errors==0 else 1)

func photo(action, frame, length, direction):
    model.pose(action,frame,length,direction)
    if model.grip.global_position.distance_to(model.weapon.global_position)>.001:
        errors+=1
        print("GRIFF ",action," ",frame," ",direction)
    await RenderingServer.frame_post_draw
    var img=stage.get_texture().get_image()
    img.convert(Image.FORMAT_RGBA8)
    img.fix_alpha_edges()
    if pixel:
        img.resize(CELL.x/2,CELL.y/2,Image.INTERPOLATE_BILINEAR)
        var ink=Color("190f20")
        var copy=img.duplicate()
        for y in range(1,img.get_height()-1):
            for x in range(1,img.get_width()-1):
                var c=copy.get_pixel(x,y)
                if c.a<.5:
                    if maxf(maxf(copy.get_pixel(x-1,y).a,copy.get_pixel(x+1,y).a),maxf(copy.get_pixel(x,y-1).a,copy.get_pixel(x,y+1).a))>=.5:
                        img.set_pixel(x,y,ink)
                    else:
                        img.set_pixel(x,y,Color.TRANSPARENT)
                else:
                    c.a=1
                    img.set_pixel(x,y,c)
    else:
        img.resize(CELL.x,CELL.y,Image.INTERPOLATE_LANCZOS)
    return img

func probe(name):
    var sheet=Image.create(1440,1080,false,Image.FORMAT_RGBA8)
    sheet.fill(Color("776059"))
    var poses=[["idle",0],["run",2],["hit1",3],["charge",3],["dodge",4],["death",7]]
    for j in poses.size():
        for d in 8:
            var im=await photo(poses[j][0],poses[j][1],8,d)
            if pixel: im.resize(CELL.x,CELL.y,Image.INTERPOLATE_NEAREST)
            sheet.blend_rect(im,Rect2i(38,8,180,180),Vector2i(180*d,180*j))
    print("Probe ",name," ",error_string(sheet.save_png(out+name+".png")))

func build(name):
    var folder=target.path_join(name)
    DirAccess.make_dir_recursive_absolute(folder)
    var cell=CELL/2 if pixel else CELL
    var origin=ORIGIN/2 if pixel else ORIGIN
    var total=0
    for p in SETS.size():
        var page="samurai_"+name+"_"+"abcde"[p]
        var meta={"cell":[cell.x,cell.y],"origin":[origin.x,origin.y],"cols":16,"rows":16,"dirs":DIRS,"anims":{}}
        var sheet=Image.create(cell.x*16,cell.y*16,false,Image.FORMAT_RGBA8)
        var index=0
        for action in SETS[p]:
            var n=SETS[p][action]
            for d in 8:
                meta.anims[action+"_"+DIRS[d]]=[index,n]
                var hashes={}
                for i in n:
                    var im=await photo(action,i,n,d)
                    var box=im.get_used_rect()
                    if box.size.x<12 or box.size.y<12 or box.position.x<2 or box.position.y<2 or box.end.x>cell.x-2 or box.end.y>cell.y-2:
                        if errors<26: print("RAND ",page," ",action," ",d," ",i," ",box)
                        errors+=1
                    hashes[hash(im.get_data())]=true
                    sheet.blit_rect(im,Rect2i(Vector2i.ZERO,cell),Vector2i(index%16,index/16)*cell)
                    index+=1
                if hashes.size()<3:
                    print("STATIC ",action," ",d)
                    errors+=1
        var file=FileAccess.open(folder.path_join(page+".json"),FileAccess.WRITE)
        file.store_line(JSON.stringify(meta," ",false))
        file.close()
        if sheet.save_png(folder.path_join(page+".png"))!=OK or index!=256: errors+=1
        total+=index
        print("ATLAS ",page," ",index)
    print("BILDER ",name," ",total)
