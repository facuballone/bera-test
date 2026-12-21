extends RefCounted

const PEOPLE = [
	{"name":"FACU","alias":"THE DEVELOPER","height":560.0,"speed":10.2,"jump":30.5,"health":1000,"moves":["jab","cross","snap","kick","ray","boost","error"]},
	{"name":"JOACO","alias":"EL EBRIO","height":592.0,"speed":8.1,"jump":29.8,"health":1110,"moves":["jab","cross","snap","kick","ball","drink","patience"]}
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
		"ray":["Rayo digital",16,1,32,92,1360,278,22,63,17,20,0,30],
		"boost":["Sobrecarga",32,1,13,0,0,0,40,630,0,0,300,0],
		"error":["Error 404",24,5,34,30,386,330,55,540,120,3,120,0]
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
	}
]
const FIELDS=["title","start","active","end","damage","reach","high","cost","cool","stun","push","duration","speed"]
const LOW_INPUT={"snap":"sweep","kick":"reap","cross":"upper"}
const SWEEPS=["sweep","reap"]
const COUNTERABLE=["jab","cross","snap","kick","upper","air"]
const CHAINS={"jab":["snap","cross","ray"],"snap":["cross","kick"],"cross":["kick","ray"]}
const POWER=1.25
const ARMOR=[0.82,0.60]

static func catalog(id:int)->Dictionary:
	var out={}
	for key in MOVES[id]:
		out[key]={}
		for i in FIELDS.size():
			out[key][FIELDS[i]]=MOVES[id][key][i]
	return out
