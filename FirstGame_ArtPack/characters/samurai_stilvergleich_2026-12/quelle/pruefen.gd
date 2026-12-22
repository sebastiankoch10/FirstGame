extends SceneTree
# Run in a test copy after importing all PNG + JSON pairs. Does not write into the game.
const ACTIONS = {
    "idle":8, "walk":8, "run":8, "turn":4, "jump_start":4,
    "jump":4, "fall":4, "dive":4, "landing":4, "slide":4, "dodge":8, "hurt":4,
    "hit1":8, "hit2":8, "hit3":8, "death":8, "hit4":8, "hit5":8, "hit6":8,
    "spin_run":8, "hit7":8, "hit8":8, "hit9":8, "charge":8
}
const SHOW = [["idle",1,0],["run",0,2],["dodge",7,3],["jump",5,2],["slide",0,2],
              ["hit1",0,3],["hit5",1,3],["hit8",7,4],["charge",6,2],["hit9",0,4]]
var failed=0
var folder=OS.get_environment("LOCALAPPDATA").path_join("FirstGame-Tests/godot/stilprobe/")

func _initialize():
    run.call_deferred()

func verify(ok, reason):
    if not ok:
        failed+=1
        if failed<10: print("FAIL ",reason)

func run():
    DirAccess.make_dir_recursive_absolute(folder)
    var scene=load("res://scenes/main.tscn").instantiate()
    root.add_child(scene)
    current_scene=scene
    var m=scene.sim
    var hero=m.hero
    var positions=[Vector2(135,14),Vector2(-177,-68),Vector2(231,-79)]
    for i in mini(m.horde.count,3):
        m.horde.x[i]=hero.x+positions[i].x
        m.horde.y[i]=hero.y+positions[i].y
    while scene.steps<15:
        await process_frame
    scene.process_mode=Node.PROCESS_MODE_DISABLED
    scene.world.hero_batch.hide()
    scene.world.hero_ghost.hide()
    var pos=U.to3(hero.x,hero.y,m.map.floor_h(hero.x,hero.y))
    var contact=Image.create(1600,1000,false,Image.FORMAT_RGB8)
    var row=0
    for style in ["arcade","diorama"]:
        var names=[]
        for suffix in ["a","b","c","d","e"]: names.append("samurai_"+style+"_"+suffix)
        var pages=FigurePages.new()
        var ghost=FigurePages.new()
        var pixel=style=="arcade"
        var k=1.0 if pixel else 0.5
        pages.setup(names,10,FigureBatch.SHADER if pixel else FigureBatch.PAINTED,k)
        ghost.setup(names,1,FigureBatch.GHOST,k)
        scene.world.add_child(pages)
        scene.world.add_child(ghost)
        var all={}
        for action in ACTIONS:
            verify(pages.page_of.has(action),action)
            for direction in 8:
                var c=pages.cells(action,direction)
                var key=action+"_"+U.DIR_NAMES[direction]
                var page=pages.pages[c[0]/FigurePages.PAGE]
                verify(page.anims.has(key),key)
                verify(not c[2] and c[1]==ACTIONS[action] and c==ghost.cells(action,direction),key)
                for i in c[1]:
                    var index=c[0]+i
                    verify(index%FigurePages.PAGE<256 and not all.has(index),str(index))
                    all[index]=true
        verify(all.size()==1280,style)
        for page in pages.pages:
            var texture=page.multimesh.mesh.material.get_shader_parameter("atlas")
            verify(texture!=null and texture.get_size()==Vector2(2048,1792)/k,style)
        for j in SHOW.size():
            var q=SHOW[j]
            var frame=pages.cells(q[0],q[1])[0]+q[2]
            for b in [pages,ghost]:
                b.begin()
                b.add(pos,frame,false)
                b.end()
            await RenderingServer.frame_post_draw
            var image=root.get_texture().get_image()
            image.convert(Image.FORMAT_RGB8)
            verify(image.get_size()==Vector2i(1920,1080),"Fenster")
            if j==0:
                verify(image.save_png(folder.path_join(style+"_tempel.png"))==OK,style)
            contact.blit_rect(image,Rect2i(800,362,320,250),Vector2i(j%5*320,(row+j/5)*250))
        pages.free()
        ghost.free()
        print(style," | ",ACTIONS.size()," actions | ",all.size()," frames")
        row+=2
    verify(contact.save_png(folder.path_join("Bewegungen.png"))==OK,"Kontakt")
    print("GODOT FIGUREPAGES ", "PASS" if failed==0 else "FAIL "+str(failed))
    quit(0 if failed==0 else 1)
