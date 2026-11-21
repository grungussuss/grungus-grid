/mob/living/basic/ghost/setite
	maxHealth = 1
	health = 1
	melee_damage_lower = 1
	melee_damage_upper = 1
	faction = list(VAMPIRE_CLAN_SETITE)
	icon = 'modular_darkpack/modules/npc/icons/necromancy_zombies.dmi'
	icon_state = "ghost_animated"
	icon_living = "ghost_animated"

/obj/item/amulet/setite/sokar
	name = "amulet of Sokar"

/obj/item/amulet/setite/wepwawet
	name = "amulet of Wepwawet"

/obj/item/amulet/setite/sobek
	name = "amulet of Sobek"

/obj/ritual_rune/setite/akhu/opening_the_mouth
	name = "opening the mouth"
	word = "Leave the western halls and return to your vessel. Rise up and speak."

	reagent_sacrifices = list(\
		/datum/reagent/water = 50,\
		/*
		/datum/reagent/salt = 20,\
		*/
	)
	/*
	catalysts = list(\
		/obj/item/amulet/setite/sokar,\
		/obj/item/amulet/setite/wepwawet,\
		/obj/item/amulet/setite/sobek,\
	)
	*/


/obj/ritual_rune/setite/akhu/opening_the_mouth/ritual_checks(mob/user)
	. = ..()
	var/mob/living/carbon/human/human_sacrifice = locate(/mob/living/carbon/human) in get_turf(src)
	if(!human_sacrifice || human_sacrifice?.stat != DEAD)

		feedback = make_feedback(list("Dead body missing"))

		to_chat(user, span_warning(final_string))

		return FALSE

	if(!human_sacrifice.get_ghost(ghosts_with_clients = TRUE))

		feedback = make_feedback(list("I couldn't get a hold of their spirit, it seems they are no longer in this realm."))

		to_chat(user, span_warning(final_string))

/obj/ritual_rune/setite/akhu/opening_the_mouth/ritual_success(mob/user)
	. = ..()

	var/mob/living/carbon/human/human_sacrifice = locate(/mob/living/carbon/human) in get_turf(src)
	if(!human_sacrifice)
		return // how?

	var/mob/dead/observer/dead_guy = human_sacrifice.get_ghost(ghosts_with_clients = TRUE)

	if(!dead_guy)
		return // bruh.

	var/mob/living/basic/ghost/setite/dead_guy_ghost = new(get_turf(src))
	dead_guy_ghost.key = dead_guy.key


	// todo


/*

/obj/ritual_rune/thaumaturgy/question/complete()
	. = ..()
	var/text_question = tgui_input_text(usr, "Enter your question to the Ancestors:", "Question to Ancestors")
	if(!text_question)
		return

	visible_message(span_notice("A call rings out to the dead from the [src.name] rune..."))

	var/mob/living/basic/ghost/tremere/TR = new(loc)

	TR.AddComponent(\
		/datum/component/ghost_direct_control,\
		poll_candidates = TRUE,\
		role_name = "an Ancestor Spirit",\
		poll_length = 30 SECONDS,\
		poll_question = "Do you wish to answer a question?\nThe question is: [text_question]",\
		assumed_control_message = "You are an Ancestor Spirit summoned to answer: [text_question]",\
		after_assumed_control = CALLBACK(src, PROC_REF(ghost_name_prompt), TR)\
	)

	qdel(src)

/obj/ritual_rune/thaumaturgy/question/proc/ghost_name_prompt(mob/living/basic/ghost/tremere/ghost_mob)
	message_admins("[key_name_admin(ghost_mob)] has become a Tremere Ghost.")

	var/choice = tgui_alert(ghost_mob, "Do you want to pick a new name as a Ghost?", "Ghost Choose Name", list("Yes", "No"), 10 SECONDS)
	if(choice == "Yes")
		var/chosen_ghost_name = tgui_input_text(ghost_mob, "What is your new name as a Ghost?", "Ghost Name Input")
		if(chosen_ghost_name)
			ghost_mob.real_name = chosen_ghost_name
			ghost_mob.name = chosen_ghost_name

	//poll_ignore_key = POLL_IGNORE_ANCESTOR_SPIRIT,

*/
