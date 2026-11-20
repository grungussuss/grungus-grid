#define RITUAL_SUCCESS "ritual_success"
#define RITUAL_BOTCH "ritual_botch"
#define RITUAL_FAIL "ritual_fail"

/obj/ritual_rune/setite
	name = "setite rune"
	/// assoc list of k = item typepath, v = amount
	sacrifices = list() //for clarity
	/// assoc list of reagents sacrifices required for the ritual, k = reagent typepath, v = amount.
	var/list/reagent_sacrifices = list()
	/// list of items required as catalysts, these are not used.
	var/list/catalysts = list()

/obj/ritual_rune/setite/akhu
	name = "akhu rune"
	desc = ""
	color = rgb(143, 143, 143)
	word = "placeholder"
	required_discipline = /datum/discipline/serpentis
	activation_color = rgb(255, 255, 255)

/obj/ritual_rune/setite/attack_hand(mob/user)
	//. = ..() //so it really sucks that I gotta override this, but there is no other way to make this modular, so I guess we're living without fingerprints.
	if(activated)
		return

	return ritual_procedures(user)

/obj/ritual_rune/setite/proc/before_ritual_checks(mob/user)
	return ritual_checks(user)

/obj/ritual_rune/setite/proc/before_ritual_actions(mob/user)
	return TRUE

/obj/ritual_rune/setite/proc/ritual_actions(mob/user)
	if(isliving(user))
		var/mob/living/living_user = user
		living_user.say(word)

	last_activator = user
	if(activation_color)
		animate(src, color = activation_color, time = 10)
	return TRUE

/obj/ritual_rune/setite/proc/ritual_roll(mob/user)

	if(!ritual_roll_datum)
		ritual_roll_datum = new()
		ritual_roll_datum.difficulty = difficulty

	var/roll_result = ritual_roll_datum.st_roll(last_activator, last_activator)
	last_sucess_amount = roll_result
	switch(roll_result)
		if(1 to INFINITY)
			return RITUAL_SUCCESS
		if(0)
			return RITUAL_FAIL
		if(-INFINITY to -1)
			return RITUAL_BOTCH

/obj/ritual_rune/setite/complete() // don't use this for when ritual succeeds, use ritual_success instead.
	return

// new naming convention to be consistent with botch and fail
/obj/ritual_rune/setite/proc/ritual_success()
	if(last_activator)
		last_activator.log_message("has successfully completed casting the ritual '[name]'.", LOG_GAME)
	else
		log_game("someone has successfully completed casting the ritual '[name]'.")

	return TRUE

/obj/ritual_rune/setite/proc/consume_sacrifices(list/to_be_sacrificed, list/to_be_sacrificed_reagent)
	var/list/to_check_for_qdeleted = list()

	for(var/list/params as anything in to_be_sacrificed_reagent)
		to_check_for_qdeleted += params["reagent_ref"]
		to_check_for_qdeleted += params["reagent_container_ref"]

	for(var/obj/possible_qdeleted as anything in to_be_sacrificed)
		to_check_for_qdeleted += possible_qdeleted

	for(var/datum/possibly_being_deleted as anything in to_check_for_qdeleted)
		if(QDELETED(possibly_being_deleted))
			return FALSE

	for(var/list/params as anything in to_be_sacrificed_reagent)
		var/datum/reagent/sacrificed_reagent = params["reagent_ref"]
		var/obj/item/reagent_containers/container = params["reagent_container_ref"]
		var/volume_to_eat = params["volume"]

		sacrificed_reagent.volume -= volume_to_eat
		container.reagents.update_total()

	for(var/obj/item/sacrifice as anything in to_be_sacrificed)
		if(istype(sacrifice, /obj/item/stack))
			var/obj/item/stack/stack_sacrifice = sacrifice
			var/obj/item/stack/split_sacrificed_stack = stack_sacrifice.split_stack(to_be_sacrificed[sacrifice])
			qdel(split_sacrificed_stack)
		else
			qdel(sacrifice)

	return TRUE

/obj/ritual_rune/setite/proc/ritual_checks(mob/user)
	var/list/sacrifices_left = sacrifices.Copy()
	var/list/reagent_sacrifices_left = reagent_sacrifices.Copy()
	var/list/catalysts_left = catalysts.Copy()

	var/list/to_be_sacrificed = list()
	var/list/to_be_sacrificed_reagent = list()

	for(var/obj/item/possible_sacrifice as anything in get_turf(src))

		if(is_reagent_container(possible_sacrifice) && reagent_sacrifices_left.len >= 1)  // check reagents first

			var/obj/item/reagent_containers/possible_reagent_sacrifice_container = possible_sacrifice

			for(var/datum/reagent/possible_reagent_sacrifice as anything in possible_reagent_sacrifice_container.reagents.reagent_list)
				for(var/reagent_requirement as anything in reagent_sacrifices_left)

					if(istype(possible_reagent_sacrifice, reagent_requirement))
						var/datum/reagent/reagent_sacrifice = possible_reagent_sacrifice
						var/volume_to_eat = min(reagent_sacrifices_left[reagent_requirement], reagent_sacrifice.volume)
						reagent_sacrifices_left[reagent_requirement] -= volume_to_eat
						to_be_sacrificed_reagent += list(alist("reagent_ref" = reagent_sacrifice, "reagent_container_ref" = possible_reagent_sacrifice_container, "volume" = volume_to_eat))

					if(reagent_sacrifices_left[reagent_requirement] <= 0) // remove it if it's 0 or less
						reagent_sacrifices_left -= reagent_requirement

		for(var/sacrifice_requirement as anything in sacrifices_left)
			if(istype(possible_sacrifice, sacrifice_requirement))

				if(istype(possible_sacrifice, /obj/item/stack)) // stacks need special handling
					var/obj/item/stack/stack_sacrifice = possible_sacrifice
					var/amount_to_take = min(stack_sacrifice.amount, sacrifices_left[sacrifice_requirement])
					sacrifices_left[sacrifice_requirement] -= amount_to_take
					to_be_sacrificed += stack_sacrifice
					to_be_sacrificed[stack_sacrifice] = amount_to_take
				else
					sacrifices_left[sacrifice_requirement] -= 1
					to_be_sacrificed += possible_sacrifice

			if(sacrifices_left[sacrifice_requirement] <= 0) // remove if 0 or less
				sacrifices_left -= sacrifice_requirement

		for(var/catalyst_requirement as anything in catalysts_left)
			if(istype(possible_sacrifice, catalyst_requirement))
				catalysts_left -= catalyst_requirement

	if(sacrifices_left.len || reagent_sacrifices_left.len || catalysts_left.len)

	// generate feedback for what's missing
		var/list/form_string = list()

		if(reagent_sacrifices_left.len)
			form_string += "------------------------------------"
			form_string += "Not enough reagents: "
			for(var/datum/reagent/reagent_sacrifice as anything in reagent_sacrifices_left)
				form_string += "- [reagent_sacrifices_left[reagent_sacrifice]] units of [reagent_sacrifice.name]"
		if(sacrifices_left.len)
			form_string += "------------------------------------"
			form_string += "Not enough material sacrifices: "
			for(var/obj/sacrifice as anything in sacrifices_left)
				form_string += "- [sacrifices_left[sacrifice]] of [sacrifice.name]"
		if(catalysts_left.len)
			form_string += "------------------------------------"
			form_string += "Catalysts missing: "
			for(var/obj/catalyst as anything in catalysts_left)
				form_string += "- [catalyst.name]"

		form_string += "------------------------------------"
		form_string += "\n"

		var/final_string = ""

		for(var/str as anything in form_string)
			final_string += span_warning(str)
			final_string += "\n"

		to_chat(user, final_string)

		return FALSE

	var/list/list_of_yummies_to_return = list()

	list_of_yummies_to_return += list(to_be_sacrificed)

	list_of_yummies_to_return += list(to_be_sacrificed_reagent)

	return list_of_yummies_to_return

// shouldn't ever override this
/obj/ritual_rune/setite/proc/ritual_procedures(mob/user)
	var/mob/living/living_user = astype(user)
	if(!living_user || (required_discipline && !living_user.get_discipline(required_discipline)))
		return FALSE

	if(!before_ritual_checks(user))
		return FALSE

	if(!before_ritual_actions(user))
		return FALSE

	var/list/list_of_yummies = ritual_checks(user)
	if(list_of_yummies == FALSE) // checks failed
		return FALSE

	if(!consume_sacrifices(list_of_yummies[1], list_of_yummies[2]))
		return FALSE

	if(!ritual_actions(user))
		return FALSE

	var/ritual_roll = ritual_roll(user)

	switch(ritual_roll)
		if(RITUAL_SUCCESS)
			ritual_success()
		if(RITUAL_FAIL)
			ritual_failure()
		if(RITUAL_BOTCH)
			ritual_botch()

	return TRUE

/obj/ritual_rune/setite/check_and_consume_sacrifices(mob/user) // overriding this because I want a framework for using liquids, but don't want to touch non modular files.

	return ritual_procedures(user)

/obj/item/typhon_wort
	name = "typhon wort"
	desc = "Unfermented beer. To finish the process, pour this inside a wooden barrel."
	icon = 'icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "grapes"
	color = "#8f0388"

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
	catalysts = list(
		/obj/item/stack/sheet/mineral/sandstone,\
	)

/obj/ritual_rune/setite/akhu/typhon_brew/ritual_success()
	. = ..()
	for(var/i in 1 to 4)
		var/obj/item/typhon_wort/wort = new(get_turf(src))
		wort.pixel_w += rand(-10, 10)
		wort.pixel_z += rand(-10, 10)

#undef RITUAL_SUCCESS
#undef RITUAL_BOTCH
#undef RITUAL_FAIL
