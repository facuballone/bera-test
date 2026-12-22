extends RefCounted

const FACU=0
const JOACO=1
const ARI=2
const NAHU=3
const PEOPLE = [
	{"name":"FACU","alias":"THE DEVELOPER","height":560.0,"speed":10.2,"jump":30.5,"health":1000,"moves":["jab","cross","snap","kick","magnet","dash","overclock"]},
	{"name":"JOACO","alias":"EL EBRIO","height":592.0,"speed":8.1,"jump":29.8,"health":1110,"moves":["jab","cross","snap","kick","ball","drink","patience"]},
	{"name":"ARI","alias":"EL RICOTERO","height":576.0,"speed":9.6,"jump":30.0,"health":1020,"moves":["jab","cross","snap","kick","riff","headbang","salame"]},
	{"name":"NAHU","alias":"¿QUÉ PASÓ, PEDRO?","height":576.0,"speed":9.3,"jump":30.2,"health":995,"moves":["jab","cross","snap","kick","rebaje","pedro","corte"]}
]

# Nombre, preparación, activo, retorno, daño, alcance, altura del impacto,
# coste, recarga, aturdimiento, empuje, duración del efecto, velocidad de proyectil
const MOVES = [
	{
		"jab":["Directo",5,3,10,43,258,380,0,0,15,9,0,0],
		"cross":["Cruzado",10,4,18,88,324,368,0,0,19,16,0,0],
		"snap":["Frontal",7,4,13,56,283,224,0,0,16,11,0,0],
		"kick":["Lateral",14,5,24,114,375,335,0,0,24,30,0,0],
		"air":["Patada aérea",6,12,12,75,310,112,0,0,17,17,0,0],
		"sweep":["Barrida corta",8,4,19,53,300,53,0,0,37,14,0,0],
		"reap":["Barrida larga",14,5,26,84,385,58,0,0,44,20,0,0],
		"upper":["Gancho ascendente",10,6,29,121,243,435,0,0,62,23,0,0],
		"magnet":["Puño electromagnético",16,5,28,116,535,347,25,150,44,62,0,0],
		"dash":["Glitch Dash",19,4,23,64,258,347,32,300,17,8,0,0],
		"overclock":["Overclock",28,1,12,0,0,0,40,630,0,0,300,0]
	},
	{
		"jab":["Manotazo",7,4,12,54,270,391,0,0,17,10,0,0],
		"cross":["Martillo",13,5,21,106,346,375,0,0,22,19,0,0],
		"snap":["Botinazo",9,4,16,66,307,220,0,0,18,12,0,0],
		"kick":["Demolición",17,6,26,136,389,340,0,0,29,34,0,0],
		"air":["Patada aérea",8,12,14,87,322,118,0,0,19,19,0,0],
		"sweep":["Barrida corta",10,4,21,62,320,53,0,0,39,15,0,0],
		"reap":["Barrida larga",16,6,29,98,399,58,0,0,46,23,0,0],
		"upper":["Gancho ascendente",13,6,32,143,254,450,0,0,64,26,0,0],
		"patience":["Se me acabó la paciencia",4,20,26,0,0,0,35,300,0,0,0,0],
		"shoulder":["Hombrazo",6,5,22,120,396,322,0,0,44,49,0,0],
		"ball":["Captura y patada",22,1,31,160,1040,265,42,300,28,23,86,23],
		"drink":["Trago de cerveza",44,1,16,0,0,0,32,540,0,0,270,0]
	},
	{
		"jab":["Gancho corto",5,3,11,43,227,378,0,0,14,6,0,0],
		"cross":["Volado",11,4,19,86,280,346,0,0,23,14,0,0],
		"snap":["Rodillazo",8,4,15,56,193,268,0,0,17,6,0,0],
		"kick":["Borcegazo",15,5,24,103,334,326,0,0,27,32,0,0],
		"air":["Patada voladora",8,13,14,85,325,123,0,0,17,24,0,0],
		"sweep":["Tobillazo",9,4,19,51,277,54,0,0,37,14,0,0],
		"reap":["Barrida de pogo",15,5,26,82,353,56,0,0,44,19,0,0],
		"upper":["Gancho de abajo",11,6,30,115,225,426,0,0,62,24,0,0],
		"riff":["Riff infernal",20,1,16,74,1150,265,25,180,22,10,0,24],
		"headbang":["Headbanging",12,3,29,144,194,422,36,300,36,28,38,0],
		"salame":["Salamazo",20,6,32,148,466,323,45,390,50,49,0,0]
	},
	{
		"jab":["Jab de distancia",6,3,11,39,269,390,0,0,15,5,0,0],
		"cross":["Revés",12,4,19,81,321,400,0,0,20,10,0,0],
		"snap":["Patada al muslo",8,4,15,51,299,172,0,0,17,5,0,0],
		"kick":["Patada lateral",15,5,25,110,386,323,0,0,27,36,0,0],
		"air":["Talón en el aire",8,12,13,80,323,125,0,0,18,20,0,0],
		"sweep":["Barrida corta",8,4,20,49,283,51,0,0,36,14,0,0],
		"reap":["Barrida larga",16,6,26,87,390,53,0,0,45,21,0,0],
		"upper":["Gancho ascendente",11,6,30,117,231,432,0,0,62,22,0,0],
		"rebaje":["Rebaje",1,1,28,0,0,0,22,165,0,0,0,0],
		"retorno":["Patada de vuelta",10,5,22,99,379,338,0,0,24,28,0,0],
		"pedro":["¿Qué pasó, Pedro?",14,4,19,77,341,81,30,210,17,19,0,0],
		"pedro_alto":["Pedro por arriba",26,5,26,121,333,440,0,0,30,32,0,0],
		"corte":["Al corte",53,6,33,163,314,285,46,420,54,42,0,0]
	}
]
const FIELDS=["title","start","active","end","damage","reach","high","cost","cool","stun","push","duration","speed"]
const LOW_INPUT={"snap":"sweep","kick":"reap","cross":"upper"}
const SWEEPS=["sweep","reap"]
const COUNTERABLE=["jab","cross","snap","kick","upper","air"]
const CHAINS={"jab":["snap","cross","magnet"],"snap":["cross","kick"],"cross":["kick","magnet"],"dash":["jab"]}
const ARI_CHAINS={"jab":["snap","cross"],"snap":["cross","headbang","kick"],"cross":["salame","riff"]}
const ARI_STEP={"jab":28.0,"cross":82.0,"snap":99.0,"kick":54.0,"headbang":38.0,"salame":45.0,"reap":32.0}
const HEAD_BEATS=[9,23,38]
const HEAD_WEIGHTS=[.25,.25,.50]
const NAHU_CHAINS={"jab":["snap","cross"],"snap":["cross","pedro"],"cross":["kick","pedro","rebaje"]}
const WIDTH=[82,102,88,84]
const LOW_HITS=["sweep","reap","pedro"]
const OVERHEADS=["pedro_alto","corte"]
const REBAJE_TURN=10
const REBAJE_LAST=25
const REBAJE_BACK=172.0
const REBAJE_FORWARD=206.0
const PEDRO_HOLD=10
const BIKE_MOUNT=18
const BIKE_JUMP=37
const BIKE_LAND=63
const BIKE_TRAVEL=820.0
const ARRIVAL=108
const REV_TICKS=54
const DASH_OUT=7
const DASH_IN=15
const DASH_RANGE=840
const DASH_GAP=242
const DASH_SHORT=600
const ECHO_DELAY=5
const ECHO_SCALE=0.30
const DRINK_ARMOR=0.60

static func catalog(id:int)->Dictionary:
	var out={}
	for key in MOVES[id]:
		out[key]={}
		for i in FIELDS.size():
			out[key][FIELDS[i]]=MOVES[id][key][i]
	return out
