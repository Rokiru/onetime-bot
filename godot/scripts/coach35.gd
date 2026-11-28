class_name DustrivoCoach35
extends RefCounted
var stage=0
var start_x=6.
var coast=0.
var braking_from_speed=false
var next_hint=0.
func begin(save: Dictionary,x: float):
 stage=5 if save.get("tutorialDone",false) else int(save.get("coach35",0));start_x=x;coast=0.;braking_from_speed=false;next_hint=3.
func _advance(game,number: int,text: String):
 stage=number;game.get_node("/root/Data").save.coach35=number
 game.get_node("/root/Data").persist_async();game.message(text,5.)
func observe(game,delta: float,gas: float,brake: bool):
 if stage>=5 or game.ridge_mode:return
 var data=game.get_node("/root/Data")
 var speed=absf(game.rig.linear_velocity.x)
 if stage==0 and gas>.1 and game.rig.position.x>start_x+2.:
  _advance(game,1,"Машина тронулась. Отпусти газ перед вершиной — груз продолжит движение.")
 elif stage==1:
  coast=coast+delta if gas<.01 and speed>.8 and game.rig.grounded>0 else 0.
  if coast>.35:_advance(game,2,"Накат освоен. Тормози до спуска и остановись, не перевернув груз.")
 elif stage==2:
  if brake and speed>1.2:braking_from_speed=true
  if braking_from_speed and brake and speed<.45 and game.rig.grounded>0:_advance(game,3,"Остановился. Перед грязным подъёмом на малой скорости включай 4L.")
 elif stage==3 and game.rig.low and gas>.1 and speed>.6:
  _advance(game,4,"Пониженная даёт тягу. На базе держи тормоз до приёмки; после остановки он включает задний ход.")
 if game.run_time<next_hint:return
 next_hint=game.run_time+9.
 var x=game.rig.position.x
 var goal=game._next_goal();var dx=float(goal.x)-x
 var slope=(data.height_at(game.route,x+5.)-data.height_at(game.route,x+2.))/3.
 if dx<10. and dx>2.:game.message("Приёмка близко: сбавь ход заранее, в зоне держи тормоз.",4.)
 elif slope<-.20 and not game.rig.low and speed<3.5:game.message("Подъём впереди: на земле и малой скорости включи 4L.",4.)
 elif absf(slope)<.06 and game.rig.low and speed<3.5 and dx>15.:game.message("Ровная дорога: сбавь ход и включи 4H — она быстрее. 4L оставь для тяги.",4.)
 elif slope>.15 and gas>.3:game.message("Спуск впереди: отпусти газ до перегиба, береги груз.",4.)
