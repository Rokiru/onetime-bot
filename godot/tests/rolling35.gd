extends SceneTree
func _initialize():call_deferred("run")
func run():
 await process_frame
 var data=root.get_node("Data");data.flush_writer();data.transient=true
 if data.profile!="test":data.switch_profile()
 data.save.vehicle="rover";data.save.levels=[0,0,0];data.save.builds31.rover=data.config("rover",true);data.save.setups.rover="standard";data.save.sound=false;data.save.music=false;data.save.tutorialDone=true
 var game=load("res://main.tscn").instantiate();root.add_child(game);await process_frame
 var rows=[]
 for radius in [1.,.015]:
  for gas in [.15,.577,1.]:
   game.selected=48;game.ridge_mode=false;game.begin_run()
   PhysicsServer2D.space_set_param(game.get_world_2d().space,PhysicsServer2D.SPACE_PARAM_CONTACT_RECYCLE_RADIUS,radius)
   for n in range(90):await physics_frame
   var x=game.rig.position.x;game.gas_level=gas
   for n in range(180):await physics_frame
   rows.append({"radius":radius,"gas":gas,"distance":game.rig.position.x-x,"kmh":game.rig.linear_velocity.x*10.8})
   game._destroy_run();await process_frame
 print("ROLLING ",JSON.stringify(rows));quit()
