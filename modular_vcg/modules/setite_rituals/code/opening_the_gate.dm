/obj/structure/blasphemous_shrine
	name = "Blasphemous shrine"

/obj/ritual_rune/setite/akhu/opening_the_gate
	name = "opening the gate"
	sacrifices = list(\
		/obj/item/stack/sheet/mineral/sandstone = 10,\
		/obj/item/stack/sheet/cloth = 8,\
		/obj/item/stack/rods = 5,\
		/datum/reagent/consumable/salt = 20,\
		)

/obj/ritual_rune/setite/akhu/opening_the_gate/before_ritual_checks(mob/user)
	for(var/obj/structure/blasphemous_shrine/shrine in oview(12, src))
		if(istype(shrine))

			var/feedback = make_feedback(list("There is a blasphemous shrine too close!"))
			to_chat(user, span_warning(feedback))
			return FALSE

	. = ..()

/obj/ritual_rune/setite/akhu/opening_the_gate/ritual_checks(mob/user)
	. = ..()
	var/mob/living/carbon/human/human_sacrifice = locate(/mob/living/carbon/human in get_turf(src))
	if(!human_sacrifice || human_sacrifice?.stat != DEAD)
		var/list/form_string = list()


		var/feedback = make_feedback(list("Human sacrifice missing: "))

		to_chat(user, span_danger(feedback))

		return FALSE

/obj/ritual_rune/setite/akhu/opening_the_gate/before_ritual_actions(mob/user)
	if(!isliving(user))
		return
	var/mob/living/living_user = user
	living_user.say("Hear me. Set, Lord of the Storm has breached the boundaries of the Western Lands! Osiris knows of his coming, yet is powerless before him!")
	if(!do_after(living_user, 10 SECONDS, src))
		return FALSE

/obj/ritual_rune/setite/akhu/opening_the_gate/ritual_actions(mob/user)
	if(!isliving(user))
		return
	var/mob/living/living_user = user
	living_user.say("Let your profaned flesh nourish my Sorcery, and your desecration become a weapon against the enemies of Set!")

/obj/ritual_rune/setite/akhu/opening_the_gate/ritual_success(mob/user)
	var/obj/structure/blasphemous_shrine/shrine = new(get_turf(src))
