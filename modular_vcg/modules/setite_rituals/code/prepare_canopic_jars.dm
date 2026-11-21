/obj/structure/statue/canopic_jars
	name = "jar"

/obj/structure/statue/canopic_jars/proc/check_requirement_fulfilled()
	return FALSE

/obj/structure/statue/canopic_jars/north
	name = "north jar"
	desc = "A sandstone urn carved in the likeness of a baboon. Its inscriptions depict the vessel being filled with a half-eaten apple."

/obj/structure/statue/canopic_jars/north/Initialize(mapload)
	. = ..()
	create_storage(\
		max_slots = 1,\
		can_hold = subtypesof(/obj/item/food/)
	)

/obj/structure/statue/canopic_jars/north/check_requirement_fulfilled()



/obj/structure/statue/canopic_jars/south
	name = "south jar"
	desc = "A sandstone urn carved in the likeness of a person. Its inscriptions depict the vessel being filled with a human stomach."

/obj/structure/statue/canopic_jars/west
	name = "west jar"
	desc = "A sandstone urn carved in the likeness of a hawk. Its inscriptions depict the vessel being filled with wine and pulverized leaves."

/obj/structure/statue/canopic_jars/east
	name = "east jar"
	desc = "A sandstone urn carved in the likeness of a jackal. Its inscriptions depict the vessel being filled with blood."

/obj/structure/statue/incense
	name = "incense"

/obj/ritual_rune/setite/akhu/prepare_canopic_jars
	name = "prepare canopic jars"

	sacrifices = list(\
		/obj/item/stack/sheet/mineral/sandstone = 20,\
		//incense
	)

	reagent_sacrifices = list(\
		/datum/reagent/blood/vitae = 200,\
	)

/obj/ritual_rune/setite/akhu/prepare_canopic_jars/ritual_checks(mob/user)

	var/list/turfs_to_check = list()

	var/turf/center_turf = get_turf(src)

	var/top_left_x = center_turf.x - 2
	var/top_left_y = center_turf.y + 2
	var/top_left_z = center_turf.z

	for(var/i in 0 to 4)
		for(var/j in 0 to 4)
			if(is_blocked_turf(locate(top_left_x + i, top_left_y + j, top_left_z)))
				var/feedback = make_feedback("There is not enough space for the ritual!")

				to_chat(user, span_warning(feedback))

				return FALSE

	. = ..()

/obj/ritual_rune/setite/akhu/prepare_canopic_jars/ritual_success(mob/user)
	. = ..()

	var/turf/center_turf = get_turf(src)

	var/obj/structure/statue/incense/incense = new(center_turf)

	var/obj/structure/statue/canopic_jars/north/north_jar = new(get_step(get_step(center_turf, NORTH), NORTH))

	var/obj/structure/statue/canopic_jars/south/south_jar = new(get_step(get_step(center_turf, SOUTH), SOUTH))

	var/obj/structure/statue/canopic_jars/west/west_jar = new(get_step(get_step(center_turf, WEST), WEST))

	var/obj/structure/statue/canopic_jars/east/east_jar = new(get_step(get_step(center_turf, EAST), EAST))
