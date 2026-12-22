class_name Calendar
## The world's year: twelve months named for the old gods, of three ten-day weeks each. A run starts
## on the first day of the year, Estrao 1st. Run keeps the clock (Run.day, Run.watch).

const MONTHS: Array[String] = ["Estrao", "Azrey", "Taashu", "Idalia", "Boax", "Klipoa",
	"Ubraks", "Osrux", "Iphreah", "Raesig", "Brutus", "Pucdes"]
const MONTH_DAYS := 30


## "Estrao 3rd"
static func date(day: int) -> String:
	var month := MONTHS[((day - 1) / MONTH_DAYS) % MONTHS.size()]
	var n := (day - 1) % MONTH_DAYS + 1
	return "%s %d%s" % [month, n, _suffix(n)]


## "Day 3, Estrao 3rd"
static func long_date(day: int) -> String:
	return "Day %d, %s" % [day, date(day)]


static func _suffix(n: int) -> String:
	if n % 100 in [11, 12, 13]:
		return "th"
	return ["th", "st", "nd", "rd", "th", "th", "th", "th", "th", "th"][n % 10]
