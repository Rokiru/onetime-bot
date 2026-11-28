extends SceneTree
func _initialize():call_deferred("run")
func shot(path: String):
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(path)
func run():
 var data=root.get_node("Data");data.flush_writer();data.transient=true
 change_scene_to_file("res://boot.tscn")
 await process_frame
 while current_scene==null:await process_frame
 for n in range(22):await process_frame
 await shot("/workspace/onetime-bot/artifacts/launch35.png")
 for n in range(240):
  await process_frame
  if current_scene!=null and current_scene.scene_file_path=="res://main.tscn":break
 var game=current_scene
 if data.profile!="test":data.switch_profile()
 data.save.sound=false;data.save.music=false;data.save.tutorialDone=true;data.save.owned=data.vehicles.map(func(m):return m.id)
 game.selected=0;game.ridge_mode=false;game._hub()
 for n in range(6):await process_frame
 await shot("/workspace/onetime-bot/artifacts/hub35.png")
 game.tab="Гараж";game.garage_car="taiga";game._hub()
 for n in range(6):await process_frame
 await shot("/workspace/onetime-bot/artifacts/garage35.png")
 game.tab="Карьера";game._hub()
 for n in range(6):await process_frame
 await shot("/workspace/onetime-bot/artifacts/career35.png")
 game.ridge_mode=false;game.selected=48;data.save.vehicle="rover";game.begin_run()
 var touch=InputEventScreenTouch.new();touch.pressed=true;touch.index=0;touch.position=game.gas_rect.position+Vector2(100,95);game._input(touch)
 for n in range(180):await physics_frame
 await shot("/workspace/onetime-bot/artifacts/driving35.png")
 touch.pressed=false;game._input(touch);game.pause_game()
 for n in range(6):await process_frame
 await shot("/workspace/onetime-bot/artifacts/pause35.png")
 game.selected=49;data.save.vehicle="delta";game.begin_run();game.gas_level=.65
 for n in range(200):await physics_frame
 await shot("/workspace/onetime-bot/artifacts/liquid35.png")
 game.selected=58;data.save.vehicle="taiga";game.begin_run();game.gas_level=.65
 for n in range(200):await physics_frame
 await shot("/workspace/onetime-bot/artifacts/logs35.png")
 print("PASS capture35: animated launch, hub, garage, company career, physical bottom-edge touch drive")
 quit()
