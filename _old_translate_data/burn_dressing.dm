//MODULAR_TODO: TRANSFER TRANSLATE

/////BURN FIXING SURGERIES//////

///// Debride burnt flesh
/datum/surgery/debride
	name = "Удаление обгоревшей плоти"
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_REQUIRE_LIMB | SURGERY_REQUIRES_REAL_LIMB
	limb.ownerable_wound = /datum/wound/burn/flesh
	possible_locs = list(
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG,
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
	)
	steps = list(
		/datum/surgery_step/debride,
		/datum/surgery_step/dress,
	)

/datum/surgery/debride/can_start(mob/living/surgeon, mob/living/carbon/limb.owner)
	. = ..()
	if(!.)
		return .

	var/datum/wound/burn/flesh/burn_wound = limb.owner.get_bodypart(surgeon.zone_selected).get_wound_type(limb.ownerable_wound)
	// Should be guaranteed to have the wound by this point
	ASSERT(burn_wound, "[type] on [limb.owner] has no burn wound when it should have been guaranteed to have one by can_start")
	return burn_wound.infection > 0

//SURGERY STEPS

///// Debride
/datum/surgery_step/debride
	name = "удалите инфекцию (гемостат)"
	implements = list(
		TOOL_HEMOSTAT = 100,
		TOOL_SCALPEL = 85,
		TOOL_SAW = 60,
		TOOL_WIRECUTTER = 40)
	time = 3 SECONDS
	repeatable = TRUE
	preop_sound = 'sound/items/handling/surgery/scalpel1.ogg'
	success_sound = 'sound/items/handling/surgery/retractor2.ogg'
	failure_sound = 'sound/items/handling/surgery/organ1.ogg'
	surgery_effects_mood = TRUE
	/// How much sanitization is added per step
	var/sanitization_added = 0.5
	/// How much infestation is removed per step (positive number)
	var/infestation_removed = 4

/// To give the surgeon a heads up how much work they have ahead of them
/datum/surgery_step/debride/proc/get_progress(mob/surgeon, mob/living/carbon/limb.owner, datum/wound/burn/flesh/burn_wound)
	if(!burn_wound?.infection || !infestation_removed)
		return
	var/estimated_remaining_steps = burn_wound.infection / infestation_removed
	var/progress_text

	switch(estimated_remaining_steps)
		if(-INFINITY to 1)
			return
		if(1 to 2)
			progress_text = ", подготавливаетесь к удалению последних остатков инфекции"
		if(2 to 4)
			progress_text = ", постепенно сокращаете оставшиеся очаги инфекции"
		if(5 to INFINITY)
			progress_text = ", вы понимаете, что многое еще предстоит удалить"

	return progress_text

/datum/surgery_step/debride/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(surgery.operated_wound)
		var/datum/wound/burn/flesh/burn_wound = surgery.operated_wound
		if(burn_wound.infection <= 0)
			to_chat(surgeon, span_notice("У [limb.owner.declent_ru(GENITIVE)] нет на [limb.owner.ru_p_theirs()] [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] зараженной плоти, которую нужно удалить!"))
			surgery.status++
			repeatable = FALSE
			return
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы начинаете удалять зараженную плоть из [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]..."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает удалять зараженную плоть из [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)] при помощи [tool.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает удалять зараженную плоть из [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		)
		display_pain(limb.owner, "Инфекция в вашей [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)] адски зудит! Такое ощущение, что тебя режут ножом!")
	else
		surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] ищет [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."), span_notice("Вы ищете [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]..."))

/datum/surgery_step/debride/success(mob/living/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/datum/wound/burn/flesh/burn_wound = surgery.operated_wound
	if(burn_wound)
		var/progress_text = get_progress(surgeon, limb.owner, burn_wound)
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы успешно удаляете часть зараженной плоти из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)][progress_text]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно удаляет часть зараженной плоти из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)] при помощи [tool.declent_ru(GENITIVE)]!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно удаляет часть зараженной плоти из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
		)
		log_combat(surgeon, limb.owner, "excised infected flesh in", addition="COMBAT MODE: [uppertext(surgeon.combat_mode)]")
		limb.owner.apply_damage(3, BRUTE, surgery.operated_bodypart, wound_bonus = CANT_WOUND, sharpness = SHARP_EDGED, attacking_item = tool)
		burn_wound.infection -= infestation_removed
		burn_wound.sanitization += sanitization_added
		if(burn_wound.infection <= 0)
			repeatable = FALSE
	else
		to_chat(surgeon, span_warning("У [limb.owner.declent_ru(GENITIVE)] нет на [limb.owner.ru_p_theirs()] [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] зараженной плоти!"))
	return ..()

/datum/surgery_step/debride/failure(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, fail_prob = 0)
	..()
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы срезаете часть здоровой плоти из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] срезает часть здоровой плоти из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)] при помощи [tool.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] срезает часть здоровой плоти из [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
	)
	limb.owner.apply_damage(rand(4, 8), BRUTE, surgery.operated_bodypart, sharpness = SHARP_EDGED, attacking_item = tool)

/datum/surgery_step/debride/initiate(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, try_to_fail = FALSE)
	if(!..())
		return
	var/datum/wound/burn/flesh/burn_wound = surgery.operated_wound
	while(burn_wound && burn_wound.infection > 0.25)
		if(!..())
			break

///// Dressing burns
/datum/surgery_step/dress
	name = "перебинтуйте ожоги (марля/хирургическая лента)"
	implements = list(
		/obj/item/stack/medical/gauze = 100,
		/obj/item/stack/sticky_tape/surgical = 100)
	time = 4 SECONDS
	/// How much sanitization is added
	var/sanitization_added = 3
	/// How much flesh healing is added
	var/flesh_healing_added = 5


/datum/surgery_step/dress/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	var/datum/wound/burn/flesh/burn_wound = surgery.operated_wound
	if(burn_wound)
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы начинаете обрабатывать ожоги на [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает обрабатывать ожоги на [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)] при помощи [tool.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает обрабатывать ожоги на [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		)
		display_pain(limb.owner, "Ожоги в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)] адски зудят!")
	else
		surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] ищет у [limb.owner.declent_ru(GENITIVE)] [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = ACCUSATIVE)]."), span_notice("Вы ищете [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] ..."))

/datum/surgery_step/dress/success(mob/living/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/datum/wound/burn/flesh/burn_wound = surgery.operated_wound
	if(burn_wound)
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы успешно перевязываете [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] при помощи [tool.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно перевязывает [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] при помощи [tool.declent_ru(GENITIVE)]!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно перевязывает [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
		)
		log_combat(surgeon, limb.owner, "dressed burns in", addition="COMBAT MODE: [uppertext(surgeon.combat_mode)]")
		burn_wound.sanitization += sanitization_added
		burn_wound.flesh_healing += flesh_healing_added
		var/obj/item/bodypart/the_part = limb.owner.get_bodypart(limb.owner_zone)
		the_part.apply_gauze(tool)
	else
		to_chat(surgeon, span_warning("У [limb.owner.declent_ru(GENITIVE)] нет на [limb.owner.ru_p_theirs()] [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] ожогов!"))
	return ..()

/datum/surgery_step/dress/failure(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, fail_prob = 0)
	..()
	if(isstack(tool))
		var/obj/item/stack/used_stack = tool
		used_stack.use(1)
