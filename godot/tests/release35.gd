extends SceneTree
const Career=preload("res://scripts/career35.gd")
var failures=[]
func check(ok,text):
 if not ok:failures.append(text);push_error(text)
func _initialize():call_deferred("run")
func run():
 await process_frame
 var data=root.get_node("Data");data.flush_writer();data.transient=true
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
 var game=load("res://main.tscn").instantiate();root.add_child(game);await process_frame
 if data.profile!="test":data.switch_profile()
 data.save.vehicle="rover";data.save.tutorialDone=true;data.save.sound=false;data.save.music=false
 game.selected=0;game.begin_run()
 check(game.rig.center_of_mass_mode==RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM,"New runs use the chassis mass distribution")
 for f in [.05,.5,.95]:
  var touch=InputEventScreenTouch.new();touch.index=2;touch.pressed=true;touch.position=game.gas_rect.position+Vector2(50,game.gas_rect.size.y*f);game._input(touch)
  check(game.gas_level==1.,"Every pedal height supplies full throttle")
  var brake=InputEventScreenTouch.new();brake.index=3;brake.pressed=true;brake.position=game.brake_rect.get_center();game._input(brake)
  check(game.brake_pressed and game.gas_level==1.,"Two fingers control the pedals independently")
  touch.pressed=false;brake.pressed=false;game._input(touch);game._input(brake)
  check(not game.brake_pressed and game.gas_level==0.,"Releasing both contacts releases both pedals")
 var old=game._snapshot();old.rules="godot34";game.begin_run(old)
 check(game.rig.center_of_mass_mode==RigidBody2D.CENTER_OF_MASS_MODE_AUTO and game._snapshot().rules=="godot34","Old native trip retains automatic mass distribution and rule marker")
 game._destroy_run();game.queue_free();await process_frame
 if failures.is_empty():print("PASS release35: once-only rewards, distinct mastery roads, full touch/multitouch, native rule compatibility")
 quit(0 if failures.is_empty() else 1)
