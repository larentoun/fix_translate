//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/organ_manipulation
	name = "Манипуляция с органами"
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_REQUIRE_LIMB | SURGERY_REQUIRES_REAL_LIMB | SURGERY_MORBID_CURIOSITY
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
		/datum/surgery_step/manipulate_organs/internal,
		/datum/surgery_step/close,
	)

//So far, this surgery type should be the only way carbon mobs can be fishing spots, also because the comp doesn't allow dupes.
/datum/surgery/organ_manipulation/next_step(mob/living/surgeon, modifiers)
	. = ..()
	if(!.)
		return

	// We've completed the surgery
	if(status > length(steps))
		return

	if(!ispath(steps[status], /datum/surgery_step/manipulate_organs))
		//The manipulate_organs step either hasn't been reached yet or we're already past it.
		if(!HAS_TRAIT(limb.owner, TRAIT_FISHING_SPOT))
			return
		remove_fishing_spot()
		return

	if(HAS_TRAIT(limb.owner, TRAIT_FISHING_SPOT))
		return

	// limb.owner.AddComponent(/datum/component/fishing_spot, /datum/fish_source/surgery) // BANDASTATION REMOVAL

/datum/surgery/organ_manipulation/Destroy()
	if(QDELETED(limb.owner) || !HAS_TRAIT(limb.owner, TRAIT_FISHING_SPOT))
		return ..()
	// The surgery is not finished yet and we're currently on manipulate organs step
	if(status <= length(steps) && ispath(steps[status], /datum/surgery_step/manipulate_organs))
		remove_fishing_spot()
	return ..()

/**
 * The limb.owner is a fishing spot, but we're past the step that allows us to fish organs from him, so we need
 * to check if there are other organ manipulation surgeries that still meet this criteria before we remove
 * the component
 */
/datum/surgery/organ_manipulation/proc/remove_fishing_spot()
	for(var/datum/surgery/organ_manipulation/manipulation in limb.owner.surgeries)
		if(manipulation != src && ispath(manipulation.steps[manipulation.status], /datum/surgery_step/manipulate_organs))
			return
	qdel(limb.owner.GetComponent(/datum/component/fishing_spot))

/datum/surgery/organ_manipulation/soft
	possible_locs = list(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
		/datum/surgery_step/manipulate_organs/internal,
		/datum/surgery_step/close,
	)

/datum/surgery/organ_manipulation/external
	name = "Модификация особенностей"
	possible_locs = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
	)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/manipulate_organs/external,
		/datum/surgery_step/close,
	)

/datum/surgery/organ_manipulation/alien
	name = "Манипуляции с инопланетными органами"
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD, BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
	limb.owner_mobtypes = list(/mob/living/carbon/alien/adult)
	steps = list(
		/datum/surgery_step/saw,
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/manipulate_organs/any,
		/datum/surgery_step/close,
	)

/datum/surgery/organ_manipulation/mechanic
	name = "Манипуляция с оборудованием"
	requires_bodypart_type = BODYTYPE_ROBOTIC
	surgery_flags = SURGERY_SELF_OPERABLE | SURGERY_REQUIRE_LIMB | SURGERY_CHECK_TOOL_BEHAVIOUR
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_HEAD)
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/prepare_electronics,
		/datum/surgery_step/manipulate_organs/internal/mechanic,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/organ_manipulation/mechanic/soft
	possible_locs = list(
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_PRECISE_EYES,
		BODY_ZONE_PRECISE_MOUTH,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
	)
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/prepare_electronics,
		/datum/surgery_step/manipulate_organs/internal/mechanic,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/organ_manipulation/mechanic/external
	name = "Манипуляция с корпусом"
	possible_locs = list(
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
		BODY_ZONE_PRECISE_GROIN,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
	)
	steps = list( //not shorter than soft prosthetic manip because I dunno what steps could be cut here
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/prepare_electronics,
		/datum/surgery_step/manipulate_organs/external/mechanic,
		/datum/surgery_step/mechanic_close,
	)

///Organ manipulation base class. Do not use, it wont work. Use its subtypes
/datum/surgery_step/manipulate_organs
	name = "проведите манипуляцию с органами"
	repeatable = TRUE
	implements = list(
		/obj/item/organ = 100,
		/obj/item/borg/apparatus/organ_storage = 100)
	preop_sound = 'sound/items/handling/surgery/organ2.ogg'
	success_sound = 'sound/items/handling/surgery/organ1.ogg'

	var/implements_extract = list(TOOL_HEMOSTAT = 100, TOOL_CROWBAR = 55, /obj/item/kitchen/fork = 35)
	var/current_type
	var/obj/item/organ/limb.owner_organ

/datum/surgery_step/manipulate_organs/New()
	..()
	implements = implements + implements_extract

/datum/surgery_step/manipulate_organs/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	limb.owner_organ = null
	if(istype(tool, /obj/item/borg/apparatus/organ_storage))
		preop_sound = initial(preop_sound)
		success_sound = initial(success_sound)
		if(!length(tool.contents))
			to_chat(surgeon, span_warning("Внутри [tool.declent_ru(GENITIVE)] ничего нет!"))
			return SURGERY_STEP_FAIL
		limb.owner_organ = tool.contents[1]
		if(!isorgan(limb.owner_organ))
			if (limb.owner_zone == BODY_ZONE_PRECISE_EYES)
				limb.owner_zone = check_zone(limb.owner_zone)
			to_chat(surgeon, span_warning("Вы не можете вставить [limb.owner_organ.declent_ru(ACCUSATIVE)] в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"))
			return SURGERY_STEP_FAIL
		tool = limb.owner_organ
	if(isorgan(tool))
		current_type = "insert"
		preop_sound = 'sound/items/handling/surgery/hemostat1.ogg'
		success_sound = 'sound/items/handling/surgery/organ2.ogg'
		limb.owner_organ = tool
		if(!limb.owner_organ.pre_surgical_insertion(surgeon, limb.owner, limb.owner_zone, tool))
			return SURGERY_STEP_FAIL

		if(limb.owner_zone != limb.owner_organ.zone || limb.owner.get_organ_slot(limb.owner_organ.slot))
			to_chat(surgeon, span_warning("Здесь нет места для [limb.owner_organ.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"))
			return SURGERY_STEP_FAIL

		var/obj/item/organ/meatslab = tool
		if(!meatslab.useable)
			to_chat(surgeon, span_warning("Кажется, что имеются повреждения у [limb.owner_organ.declent_ru(GENITIVE)], вы не сможете имплантировать это!"))
			return SURGERY_STEP_FAIL

		if(!can_use_organ(meatslab))
			return SURGERY_STEP_FAIL

		if (limb.owner_zone == BODY_ZONE_PRECISE_EYES)
			limb.owner_zone = check_zone(limb.owner_zone)
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы вставляете [tool.declent_ru(ACCUSATIVE)] в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]..."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вставляет [tool.declent_ru(ACCUSATIVE)] в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вставляет что-то в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		)
		display_pain(limb.owner, "Вы чувствуете, как что-то вставили в вашу [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)]!")


	else if(implement_type in implements_extract)
		current_type = "extract"
		var/list/unfiltered_organs = limb.owner.get_organs_for_zone(limb.owner_zone)
		var/list/organs = list()
		for(var/organ in unfiltered_organs)
			if(can_use_organ(organ))
				organs.Add(organ)
		if (limb.owner_zone == BODY_ZONE_PRECISE_EYES)
			limb.owner_zone = check_zone(limb.owner_zone)
		if(!length(organs))
			to_chat(surgeon, span_warning("в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] нет органов, которые можно удалить у [limb.owner.declent_ru(GENITIVE)]!"))
			return SURGERY_STEP_FAIL
		else
			for(var/obj/item/organ/organ in organs)
				organ.on_find(surgeon)
				organs -= organ
				organs[organ.name] = organ

			var/chosen_organ = tgui_input_list(surgeon, "Какой орган удалить?", "Хирургия", sort_list(organs))
			if(isnull(chosen_organ))
				return SURGERY_STEP_FAIL
			limb.owner_organ = chosen_organ

			if(surgeon && limb.owner && surgeon.Adjacent(limb.owner))
				//tool check
				var/obj/item/held_tool = surgeon.get_active_held_item()
				if(held_tool)
					held_tool = held_tool.get_proxy_attacker_for(limb.owner, surgeon)
				if(held_tool != tool)
					return SURGERY_STEP_FAIL

				//organ check
				limb.owner_organ = organs[limb.owner_organ]
				if(!limb.owner_organ)
					return SURGERY_STEP_FAIL
				if(limb.owner_organ.organ_flags & ORGAN_UNREMOVABLE)
					to_chat(surgeon, span_warning("[capitalize(limb.owner_organ.declent_ru(NOMINATIVE))] имеет слишком хорошее крепление - нельзя вытащить!"))
					return SURGERY_STEP_FAIL

				//start operation
				display_results(
					surgeon,
					limb.owner,
					span_notice("Вы начинаете извлекать [limb.owner_organ.declent_ru(ACCUSATIVE)] из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]..."),
					span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает извлекать [limb.owner_organ.declent_ru(ACCUSATIVE)] из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
					span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает извлекать что-то из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
				)
				display_pain(limb.owner, "Вы чувствуете, как [limb.owner_organ.declent_ru(ACCUSATIVE)] извлекли из вашей [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)]!")
			else
				return SURGERY_STEP_FAIL

/datum/surgery_step/manipulate_organs/success(mob/living/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if (limb.owner_zone == BODY_ZONE_PRECISE_EYES)
		limb.owner_zone = check_zone(limb.owner_zone)
	if(current_type == "insert")
		var/obj/item/apparatus
		if(istype(tool, /obj/item/borg/apparatus/organ_storage))
			apparatus = tool
			tool = tool.contents[1]
		limb.owner_organ = tool
		surgeon.temporarilyRemoveItemFromInventory(limb.owner_organ, TRUE)
		limb.owner_organ.Insert(limb.owner)
		if(apparatus)
			apparatus.icon_state = initial(apparatus.icon_state)
			apparatus.desc = initial(apparatus.desc)
			apparatus.cut_overlays()
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы устанавливаете [tool.declent_ru(ACCUSATIVE)] в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] устанавливает [tool.declent_ru(ACCUSATIVE)] в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] устанавливает что-то в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
		)
		display_pain(limb.owner, "Ваша [limb.owner.parse_zone_with_bodypart(limb.owner_zone)] болит, пока [tool.declent_ru(NOMINATIVE)] приживается к телу!")
		limb.owner_organ.on_surgical_insertion(surgeon, limb.owner, limb.owner_zone, tool)

	else if(current_type == "extract")
		if(limb.owner_organ && limb.owner_organ.owner == limb.owner)
			display_results(
				surgeon,
				limb.owner,
				span_notice("Вы успешно извлекате [limb.owner_organ.declent_ru(ACCUSATIVE)] из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
				span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно извлек [limb.owner_organ.declent_ru(ACCUSATIVE)] из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
				span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно извлек что-то из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
			)
			display_pain(limb.owner, "Ваша [limb.owner.parse_zone_with_bodypart(limb.owner_zone)] болит, вы больше не чувствуете [limb.owner_organ.declent_ru(ACCUSATIVE)]!")
			log_combat(surgeon, limb.owner, "surgically removed [limb.owner_organ.name] from", addition="COMBAT MODE: [uppertext(surgeon.combat_mode)]")
			limb.owner_organ.Remove(limb.owner)
			limb.owner_organ.forceMove(get_turf(limb.owner))
			limb.owner_organ.on_surgical_removal(surgeon, limb.owner, limb.owner_zone, tool)
		else
			display_results(
				surgeon,
				limb.owner,
				span_warning("Вы не можете ничего извлечь из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
				span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] похоже не может ничего извлечь из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
				span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] похоже не может ничего извлечь из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
			)
	if(HAS_MIND_TRAIT(surgeon, TRAIT_MORBID) && ishuman(surgeon))
		var/mob/living/carbon/human/morbid_weirdo = surgeon
		morbid_weirdo.add_mood_event("morbid_abominable_surgery_success", /datum/mood_event/morbid_abominable_surgery_success)
	return ..()

///You can never use this MUHAHAHAHAHAHAH (because its the byond version of abstract)
/datum/surgery_step/manipulate_organs/proc/can_use_organ(obj/item/organ/organ)
	return FALSE

/datum/surgery_step/manipulate_organs/any
	time = 6.4 SECONDS
	name = "manipulate organs (hemostat/organ)"

/datum/surgery_step/manipulate_organs/any/can_use_organ(obj/item/organ/organ)
	return TRUE

///Surgery step for internal organs, like hearts and brains
/datum/surgery_step/manipulate_organs/internal
	time = 6.4 SECONDS
	name = "манипуляция с органами (гемостат/орган)"

///only operate on internal organs
/datum/surgery_step/manipulate_organs/internal/can_use_organ(obj/item/organ/organ)
	return !(organ.organ_flags & ORGAN_EXTERNAL)

///prosthetic surgery gives full effectiveness to crowbars (and hemostats)
/datum/surgery_step/manipulate_organs/internal/mechanic
	implements_extract = list(TOOL_HEMOSTAT = 100, TOOL_CROWBAR = 100, /obj/item/kitchen/fork = 35)
	name = "манипуляции с органами протезирования (гемостат или ломик/орган)"

///Surgery step for external organs/features, like tails, frills, wings etc
/datum/surgery_step/manipulate_organs/external
	time = 3.2 SECONDS
	name = "измените особенность (гемостат/особенность)"

///Only operate on external organs
/datum/surgery_step/manipulate_organs/external/can_use_organ(obj/item/organ/organ)
	return (organ.organ_flags & ORGAN_EXTERNAL)

///prosthetic surgery gives full effectiveness to crowbars (and hemostats)
/datum/surgery_step/manipulate_organs/external/mechanic
	implements_extract = list(TOOL_HEMOSTAT = 100, TOOL_CROWBAR = 100, /obj/item/kitchen/fork = 35)
	name = "измените особенность протеза (гемостат или ломик/орган)"
