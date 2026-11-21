/mob/living/basic/mining/lobstrosity/setite_scorpion
	name = "scorpion"

/obj/ritual_rune/setite/akhu/scorpion_sending
	name = "scorpion sending"

	sacrifices = list(\
		/obj/item/food/honeycomb = 2,\
	)

/obj/ritual_rune/setite/akhu/scorpion_sending/ritual_success()
	. = ..()
	var/mob/living/basic/mining/lobstrosity/setite_scorpion/scorpy = new(get_turf(src))
