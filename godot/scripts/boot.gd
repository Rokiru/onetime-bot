extends Control
const Rig=preload("res://scripts/rig.gd")
const FONT=preload("res://assets/Display.ttf")
var art: DustrivoRig
var elapsed=0.0
var scene: PackedScene
var done=false
var title: Label
var status: Label
var skip: Button
var progress=[]
func _ready():
 process_mode=Node.PROCESS_MODE_ALWAYS;Engine.max_fps=60
 title=Label.new();title.text="DUSTRIVO";title.add_theme_font_override("font",FONT);title.add_theme_font_size_override("font_size",82);title.add_theme_color_override("font_color",Color("f1ab69"));title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;add_child(title)
 status=Label.new();status.add_theme_font_override("font",FONT);status.add_theme_font_size_override("font_size",24);status.add_theme_color_override("font_color",Color("d7d4bf"));status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;add_child(status)
 skip=Button.new();skip.text="ПРОПУСТИТЬ";skip.disabled=true;skip.pressed.connect(_enter);add_child(skip)
 art=Rig.new();art.ghost=true;art.freeze=true;art.collision_layer=0;art.collision_mask=0;art.spec=Data.vehicle("rover");art.kit=Data.config("rover",true);art.paint_color=Color("df8550");art.radius=float(art.spec.radius)
 for x in [-float(art.spec.base),float(art.spec.base)]:art.wheels.append({"x":x,"distance":.7,"spin":0.})
 art.scale=Vector2(75,75);art.rotation=-.035;add_child(art)
 ResourceLoader.load_threaded_request("res://main.tscn")
func _process(delta):
 elapsed+=delta
 var state=ResourceLoader.load_threaded_get_status("res://main.tscn",progress) if scene==null else ResourceLoader.THREAD_LOAD_LOADED
 if scene==null and state==ResourceLoader.THREAD_LOAD_LOADED:scene=ResourceLoader.load_threaded_get("res://main.tscn");skip.disabled=false
 if state in [ResourceLoader.THREAD_LOAD_FAILED,ResourceLoader.THREAD_LOAD_INVALID_RESOURCE]:status.text="Не удалось открыть игру. Перезапусти приложение."
 else:status.text="Северные дороги" if scene!=null else "Загружаем дорогу · "+str(int(float(progress[0])*100.))+"%" if not progress.is_empty() else "Загружаем дорогу"
 title.position=Vector2(0,size.y*.17+16.*(1.-clampf(elapsed*3.,0.,1.)));title.size=Vector2(size.x,110);title.modulate.a=clampf(elapsed*3.,0.,1.)
 status.position=Vector2(0,size.y*.17+110);status.size=Vector2(size.x,42)
 skip.position=Vector2(size.x-194,size.y-76);skip.size=Vector2(170,52)
 var t=1.-pow(1.-clampf(elapsed/.95,0.,1.),3.)
 art.position=Vector2(lerpf(-220.,size.x*.53,t),size.y*.79-54.+sin(elapsed*13.)*1.5)
 for wheel in art.wheels:wheel.spin=elapsed*7.
 art.queue_redraw();queue_redraw()
 if scene!=null and elapsed>=1.15:_enter()
func _enter():
 if scene==null or done:return
 done=true;get_tree().change_scene_to_packed(scene)
func _draw():
 draw_rect(Rect2(Vector2.ZERO,size),Color("152c38"))
 for layer in range(2):
  var points=PackedVector2Array([Vector2(0,size.y)])
  for n in range(15):points.append(Vector2(n*size.x/14.,size.y*(.58+layer*.08)-sin(n*.78+layer)*size.y*.075))
  points.append(Vector2(size.x,size.y));draw_colored_polygon(points,Color("426b75") if layer==0 else Color("28515e"))
 var road=size.y*.79
 draw_line(Vector2(0,road+35),Vector2(size.x,road+35),Color("b5a982"),6.)
 for n in range(12):
  var x=fposmod(n*size.x/10.-elapsed*110.,size.x+80.)-40.
  draw_line(Vector2(x,road+60),Vector2(x+22,road+60),Color("627c78"),3.)
 if art!=null:
  draw_set_transform(art.position,art.rotation,art.scale)
  draw_rect(Rect2(-1.65,-1.30,.9,.9),Color("aa8356"));draw_rect(Rect2(-1.60,-1.25,.8,.8),Color("dec18b"),false,.05)
  draw_line(Vector2(-1.60,-1.25),Vector2(-.80,-.45),Color("dec18b"),.05);draw_line(Vector2(-1.60,-.45),Vector2(-.80,-1.25),Color("dec18b"),.05)
  draw_set_transform(Vector2.ZERO)
