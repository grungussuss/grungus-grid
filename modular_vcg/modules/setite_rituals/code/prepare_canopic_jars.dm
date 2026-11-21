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
		can_hold = subtypesof(/obj/item),\
	)

/obj/structure/statue/canopic_jars/north/check_requirement_fulfilled()
	for(var/obj/item/food_sacrifice in contents)
		var/datum/component/edible/our_comp = food_sacrifice.GetComponent(/datum/component/edible) // this is the best way to do this trust.

		if(!our_comp)
			continue

		if(our_comp.bitecount > 0)
			return TRUE

/obj/structure/statue/canopic_jars/south
	name = "south jar"
	desc = "A sandstone urn carved in the likeness of a person. Its inscriptions depict the vessel being filled with a human stomach."

/obj/structure/statue/canopic_jars/south/Initialize(mapload)
	. = ..()
	create_storage(\
		max_slots = 1,\
		can_hold = subtypesof(/obj/item/organ/stomach),\
	)

/obj/structure/statue/canopic_jars/south/check_requirement_fulfilled()
	for(var/obj/item/organ/stomach/sacrifice in contents)
		if(istype(sacrifice))
			return TRUE

/obj/structure/statue/canopic_jars/west
	name = "west jar"
	desc = "A sandstone urn carved in the likeness of a hawk. Its inscriptions depict the vessel being filled with wine and pulverized leaves."

/obj/structure/statue/canopic_jars/west/Initialize(mapload)
	. = ..()
	create_storage(\
		max_slots = 2,\
		can_hold = subtypesof(/obj/item),\
	)

/obj/structure/statue/canopic_jars/west/check_requirement_fulfilled()
	var/drugs_requirement_fulfilled = FALSE
	var/alcohol_requirement_fulfilled = FALSE

	for(var/obj/item/sacrifice in contents)
		for(var/datum/reagent/possible_reagent as anything in sacrifice.reagents.reagent_list)
			if(istype(possible_reagent, /datum/reagent/ethanol))
				alcohol_requirement_fulfilled = TRUE
			var/list/subtypes = subtypesof(/datum/reagent/drug)
			var/list/undesired_subtypes = subtypesof(/datum/reagent/drug/nicotine)
			subtypes -= undesired_subtypes
			if(possible_reagent.type in subtypes)
				drugs_requirement_fulfilled = TRUE

	if(drugs_requirement_fulfilled && alcohol_requirement_fulfilled)
		return TRUE

/obj/structure/statue/canopic_jars/east
	name = "east jar"
	desc = "A sandstone urn carved in the likeness of a jackal. Its inscriptions depict the vessel being filled with blood."

/obj/structure/statue/canopic_jars/east/Initialize(mapload)
	. = ..()
	create_storage(\
		max_slots = 1,\
		can_hold = subtypesof(/obj/item),\
	)

/obj/structure/statue/canopic_jars/east/proc/find_human_from_blood()
	for(var/mob/living/carbon/human/human in GLOB.mob_list)
		var/list/human_blood_dna = human.get_blood_dna_list()
		for(var/obj/item/blood_sample in contents)
			for(var/datum/reagent/blood/blood_reagent as anything in blood_sample.reagents?.reagent_list)
				var/blood_dna = blood_reagent.data?[BLOOD_DATA_DNA]
				if(blood_dna && human_blood_dna[blood_dna])
					return human

/obj/structure/statue/canopic_jars/east/check_requirement_fulfilled()
	return !!find_human_from_blood()

/obj/structure/statue/incense
	name = "incense"
	var/list/obj/structure/statue/canopic_jars/jar_refs = list()
	var/jar_cleanup_started = FALSE

/obj/structure/statue/incense/proc/store_jar_refs(list/jars)
	for(var/obj/structure/statue/canopic_jars/jar as anything in jars)
		jar_refs += jar
		RegisterSignal(jar, COMSIG_QDELETING, PROC_REF(on_jar_deleting))

/obj/structure/statue/incense/proc/on_jar_deleting(obj/structure/statue/canopic_jars/deleting_jar, force)
	if(jar_cleanup_started)
		return

	jar_cleanup_started = TRUE
	for(var/obj/structure/statue/canopic_jars/jar as anything in jar_refs)
		if(jar != deleting_jar && !QDELETED(jar))
			qdel(jar)
	jar_refs = null

/obj/structure/statue/incense/Destroy()
	jar_cleanup_started = TRUE
	for(var/obj/structure/statue/canopic_jars/jar as anything in jar_refs)
		if(!QDELETED(jar))
			qdel(jar)
	jar_refs = null
	return ..()

/obj/structure/statue/incense/proc/check_requirements_completed()
	var/list/feedback_list = list()
	for(var/obj/structure/statue/canopic_jars/jar as anything in jar_refs)
		if(!jar.check_requirement_fulfilled())
			feedback_list += "The [jar.name] has not met its requirements."
	return feedback_list

/obj/structure/statue/incense/proc/light_incense(mob/user)


/obj/structure/statue/incense/attack_hand(mob/living/user, list/modifiers)
	. = ..()

	if(.)
		return

	var/feedback_list = check_requirements_completed()

	if(feedback_list.len)
		var/feedback = make_feedback(feedback_list)
		to_chat(user, span_warning(feedback))
		return TRUE

	light_incense(user)

	return TRUE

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
			var/turf/checked_turf = locate(top_left_x + i, top_left_y + j, top_left_z)
			if(!checked_turf || checked_turf?.is_blocked_turf)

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

	incense.store_jar_refs(list(north_jar, south_jar, west_jar, east_jar))
