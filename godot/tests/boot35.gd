extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://boot.tscn")
 await process_frame
 while current_scene==null:await process_frame
 for i in range(1200):
  OS.delay_msec(5);await process_frame
  if current_scene!=null and current_scene.scene_file_path=="res://main.tscn":
   print("PASS boot35: animated native launch reaches the real hub");quit();return
 push_error("Animated launch did not reach the hub");quit(1)
