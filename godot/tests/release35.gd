extends SceneTree
const Career=preload("res://scripts/career35.gd")
var failures=[]
func check(ok,text):
 if not ok:failures.append(text);push_error(text)
func _initialize():call_deferred("run")
func run():
 await process_frame
 var data=root.get_node("Data");data.flush_writer()
 data.save.probe35=1;check(data.persist_async(),"Background save starts with a private snapshot")
 data.save.probe35=2;check(data.persist(),"Explicit save waits for older work")
 var disk=JSON.parse_string(FileAccess.get_file_as_string(data.FILE))
 check(int(disk.profiles[data.profile].probe35)==2,"An old worker cannot overwrite newer progress")
 data.save.erase("probe35");data.persist();data.transient=true
 var sample=data.normalize({},"career")
 for id in [0,3,4]:sample.stats[id]={"wins":1,"stars":2}
 var payout=Career.settle(sample,data.catalog)
 check(int(payout.amount)==160 and sample.wallet==160,"Three real roads award the first company goal")
 check(Career.settle(sample,data.catalog).amount==0 and sample.wallet==160,"Claiming or reopening cannot pay a milestone twice")
 var region=Career.regions(sample,data.catalog)[0]
 for r in data.roads:
  if int(r.region)==0:sample.stats[int(r.id)]={"wins":1,"stars":3}
 # Do not award a regional certificate if one of its roads remains undelivered.
 var missing=-1
 for r in data.roads:
  if int(r.region)==0:missing=int(r.id);break
 sample.stats[missing]={}
 var goals=Career.goals(sample,data.catalog)
 for goal in goals:
  if goal.id=="region0":check(not goal.eligible,"Regional mastery requires every road, not only enough accumulated stars")
 sample.vehicleJobs35={"rover":{"deliveries":2,"clean":2,"cleanRoads":[0.0,3.0]}}
 Career.record_vehicle(sample,"rover",true,3)
 check(sample.vehicleJobs35.rover.cleanRoads.size()==2,"Loading float JSON IDs cannot count the same road twice")
 Career.record_vehicle(sample,"rover",false,4)
 check(sample.vehicleJobs35.rover.cleanRoads.size()==2,"A damaged delivery cannot advance careful vehicle mastery")
 Career.record_vehicle(sample,"rover",true,4)
 check(sample.vehicleJobs35.rover.cleanRoads.size()==3,"Three distinct careful roads master a vehicle")
 var previous=data.save
 data.save=data.normalize({"wallet":500,"owned":["rover","rivet"],"vehicle":"rover"},"career")
 check(data.install("tires","mud","rivet"),"Equipment can be bought for the previewed owned car")
 check(data.save.builds31.rivet.tires=="mud" and data.save.builds31.rover.tires=="stock" and data.save.wallet==340,"Previewed car receives the part, selected car and exact wallet remain correct")
 check(data.upgrade("rivet",0) and data.upgrade("rivet",0),"Two upgrades use the actual garage purchase path")
 check(data.levels("rivet")[0]==2 and data.levels("rover")[0]==0 and data.save.wallet==60,"Upgrade prices are recomputed for each purchase")
 check(not data.upgrade("rivet",0) and data.save.wallet==60,"Insufficient funds cannot grant an upgrade or change the wallet")
 data.save=previous
 var game=load("res://main.tscn").instantiate();root.add_child(game);await process_frame
 if data.profile!="test":data.switch_profile()
 data.save.vehicle="rover";data.save.tutorialDone=true;data.save.sound=false;data.save.music=false
 game.selected=0;game.begin_run()
 check(game._can_recover(),"A new trip has a safe return point before the first hazard")
 var wallet_before=data.save.wallet;var attempt=game.run_id
 game.pause_game()
 check(not game.hud.visible and game.ui.visible,"A modal pause hides driving controls instead of drawing competing interfaces")
 game._settings();game._settings()
 check(game.ui.get_node_or_null("Modal")!=null,"Replacing a modal keeps a stable close target for Android Back")
 game._recover()
 check(game.recoveries==1 and game.penalty==40 and game.run_id==attempt and data.save.wallet==wallet_before,"Manual evacuation keeps the attempt and wallet, charges its declared result penalty")
 check(is_equal_approx(PhysicsServer2D.space_get_param(game.get_world_2d().space,PhysicsServer2D.SPACE_PARAM_CONTACT_RECYCLE_RADIUS),.015),"New contact cache matches metre-scale wheels")
 check(game.rig.center_of_mass_mode==RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM,"New runs use the chassis mass distribution")
 for f in [.05,.5,.95]:
  var touch=InputEventScreenTouch.new();touch.index=2;touch.pressed=true;touch.position=game.gas_rect.position+Vector2(50,game.gas_rect.size.y*f);game._input(touch)
  check(game.gas_level==1.,"Every pedal height supplies full throttle")
  var brake=InputEventScreenTouch.new();brake.index=3;brake.pressed=true;brake.position=game.brake_rect.get_center();game._input(brake)
  check(game.brake_pressed and game.gas_level==1.,"Two fingers control the pedals independently")
  touch.pressed=false;brake.pressed=false;game._input(touch);game._input(brake)
  check(not game.brake_pressed and game.gas_level==0.,"Releasing both contacts releases both pedals")
 for n in range(90):await physics_frame
 var before_health=game.rig.health;var before_cargo=game.rig.remaining()
 var retired=game.rig
 var old=game._snapshot();old.rules="godot34";game.begin_run(old)
 check(retired.collision_layer==0 and retired.freeze,"Retried vehicle stops interacting before deferred deletion")
 check(is_equal_approx(PhysicsServer2D.space_get_param(game.get_world_2d().space,PhysicsServer2D.SPACE_PARAM_CONTACT_RECYCLE_RADIUS),1.),"Old trip retains original contact cache")
 check(not game._can_recover(),"A return point from another physics marker is rejected")
 check(game.rig.center_of_mass_mode==RigidBody2D.CENTER_OF_MASS_MODE_AUTO and game._snapshot().rules=="godot34","Old native trip retains automatic mass distribution and rule marker")
 game.resume_game()
 for n in range(8):await physics_frame
 check(game.rig.remaining()==before_cargo and game.rig.health>=before_health-.1,"The first resumed ticks do not hit the retired vehicle")
 game._destroy_run();game.queue_free();await process_frame
 if failures.is_empty():print("PASS release35: once-only rewards, distinct mastery roads, full touch/multitouch, native rule compatibility")
 quit(0 if failures.is_empty() else 1)
