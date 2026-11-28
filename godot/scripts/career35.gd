class_name DustrivoCareer35
extends RefCounted
# Offline, once-only goals based on completed contracts, careful cargo and actual vehicles.
const MILESTONES=[
 {"id":"routes3","target":3,"reward":160,"title":"Своя служба доставки"},
 {"id":"routes9","target":9,"reward":320,"title":"Первая большая смена"},
 {"id":"routes18","target":18,"reward":500,"title":"Между районами"},
 {"id":"routes30","target":30,"reward":700,"title":"Дальний рейс"},
 {"id":"routes48","target":48,"reward":900,"title":"Северные дороги"},
 {"id":"routes60","target":60,"reward":1200,"title":"За большой рекой"},
 {"id":"routes72","target":72,"reward":2000,"title":"Весь край на связи"}]
static func regions(save: Dictionary,catalog: Dictionary) -> Array:
 var result=[]
 for i in range(catalog.regions.size()):result.append({"id":i,"name":catalog.regions[i],"roads":0,"wins":0,"stars":0,"next":-1})
 for r in catalog.roads:
  var region=result[int(r.region)];var stat=save.stats[int(r.id)]
  region.roads+=1;region.wins+=1 if int(stat.get("wins",0))>0 else 0;region.stars+=clampi(int(stat.get("stars",0)),0,3)
 # Follow the real career order when selecting the next job.
 for id in catalog.sequence:
  var r=catalog.roads[int(id)];var region=result[int(r.region)]
  if region.next<0 and int(save.stats[int(id)].get("stars",0))<3:region.next=int(id)
 return result
static func goals(save: Dictionary,catalog: Dictionary) -> Array:
 var completed=0
 for road in catalog.roads:completed+=1 if int(save.stats[int(road.id)].get("wins",0))>0 else 0
 var rows=[]
 for milestone in MILESTONES:
  var row=milestone.duplicate();row.current=completed;rows.append(row)
 for region in regions(save,catalog):
  var target=int(region.roads)*2
  rows.append({"id":"region"+str(region.id),"title":"Знак мастера · "+region.name,"current":int(region.stars),"target":target,"reward":250+int(region.id)*50,"eligible":int(region.wins)==int(region.roads),"extra":str(region.wins)+" / "+str(region.roads)+" дорог; звёзды за сохранность и чистые участки"})
 var mastered=0
 for job in save.get("vehicleJobs35",{}).values():mastered+=1 if job.get("cleanRoads",[]).size()>=3 else 0
 for amount in [4,16]:rows.append({"id":"fleet"+str(amount),"title":"Освоить "+str(amount)+" машины" if amount==4 else "Освоить весь автопарк","current":mastered,"target":amount,"reward":300 if amount==4 else 1400,"extra":"Три бережные доставки по разным дорогам на каждой машине"})
 return rows
static func available(save: Dictionary,catalog: Dictionary) -> int:
 var amount=0
 for row in goals(save,catalog):
  if row.current>=row.target and row.get("eligible",true) and not save.get("career35Awards",[]).has(row.id):amount+=int(row.reward)
 return amount
static func settle(save: Dictionary,catalog: Dictionary) -> Dictionary:
 if not save.has("career35Awards"):save.career35Awards=[]
 var amount=0;var titles=[]
 for row in goals(save,catalog):
  if row.current<row.target or not row.get("eligible",true) or save.career35Awards.has(row.id):continue
  save.career35Awards.append(row.id);amount+=int(row.reward);titles.append(row.title)
 save.wallet=int(save.wallet)+amount;save.earned=int(save.earned)+amount
 return {"amount":amount,"titles":titles}
static func record_vehicle(save: Dictionary,id: String,clean: bool,road: int):
 if not save.has("vehicleJobs35"):save.vehicleJobs35={}
 var job=save.vehicleJobs35.get(id,{"deliveries":0,"clean":0,"cleanRoads":[]})
 job.deliveries=int(job.deliveries)+1
 if not job.has("cleanRoads"):job.cleanRoads=[]
 if clean:
  job.clean=int(job.clean)+1
  if not job.cleanRoads.any(func(value):return int(value)==road):job.cleanRoads.append(road)
 save.vehicleJobs35[id]=job
