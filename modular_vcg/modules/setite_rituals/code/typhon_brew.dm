/obj/item/typhon_wort
	name = "typhon wort"
	desc = "Unfermented beer. To finish the process, pour this inside a wooden barrel."
	icon = 'icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "grapes"
	color = "#8f0388"

/obj/item/typhon_wort/grind_results()
	. = ..()
	return list(/datum/reagent/typhon_powder = 50)

/datum/chemical_reaction/drink/irishcarbomb
	results = list(/datum/reagent/consumable/ethanol/beer/typhon = 1)
	required_reagents = list(/datum/reagent/water = 1, /datum/reagent/typhon_powder = 1)

/datum/reagent/typhon_powder
	name = "typhon powder"
	description = "combine this with water to make typhon's brew."

/obj/ritual_rune/setite/akhu/typhon_brew
	name = "Typhon brew rune"
	desc = ""
	word = null
	sacrifices = list(\
		/obj/item/food/grown/grapes = 1,\
		)
	reagent_sacrifices = list(\
		/datum/reagent/consumable/ethanol/beer = 30,\
		/datum/reagent/blood/vitae = 100,\
		)

/obj/ritual_rune/setite/akhu/typhon_brew/ritual_success()
	. = ..()
	for(var/i in 1 to 4)
		var/obj/item/typhon_wort/wort = new(get_turf(src))
		wort.pixel_w += rand(-10, 10)
		wort.pixel_z += rand(-10, 10)
