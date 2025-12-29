//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/advanced/viral_bonding
	name = "Вирусная связь"
	desc = "Хирургическая процедура, которая вызывает симбиотические отношения между вирусом и его хозяином. Пациенту необходимо ввести дозу спейсацилина, питательную среду и формальдегид."
	surgery_flags = SURGERY_MORBID_CURIOSITY
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
		/datum/surgery_step/viral_bond,
		/datum/surgery_step/close,
	)

/datum/surgery/advanced/viral_bonding/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	. = ..()
	if(!.)
		return FALSE
	if(!LAZYLEN(limb.owner.diseases))
		return FALSE
	return TRUE

/datum/surgery_step/viral_bond
	name = "вирусная связь (прижигатель)"
	implements = list(
		TOOL_CAUTERY = 100,
		TOOL_WELDER = 50,
		/obj/item = 30) // 30% success with any hot item.
	time = 10 SECONDS
	chems_needed = list(/datum/reagent/medicine/spaceacillin,/datum/reagent/consumable/virus_food,/datum/reagent/toxin/formaldehyde)

/datum/surgery_step/viral_bond/tool_check(mob/surgeon, obj/item/tool)
	if(implement_type == TOOL_WELDER || implement_type == /obj/item)
		return tool.get_temperature()

	return TRUE

/datum/surgery_step/viral_bond/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете нагревать костный мозг у [limb.owner.declent_ru(GENITIVE)] с помощью [tool.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает нагревать костный мозг у [limb.owner.declent_ru(GENITIVE)] с помощью [tool.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает нагревать что-то в груди у [limb.owner.declent_ru(GENITIVE)] с помощью [tool.declent_ru(GENITIVE)]..."),
	)
	display_pain(limb.owner, "Вы чувствуете, как жгучий жар распространяется по вашей груди!")

/datum/surgery_step/viral_bond/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Костный мозг у [limb.owner.declent_ru(GENITIVE)] начинает медленно пульсировать. Вирусная связь завершена."),
		span_notice("Костный мозг у [limb.owner.declent_ru(GENITIVE)] начинает медленно пульсировать."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] завершает операцию."),
	)
	display_pain(limb.owner, "Вы чувствуете легкую пульсацию в груди.")
	for(var/datum/disease/infected_disease as anything in limb.owner.diseases)
		if(infected_disease.severity != DISEASE_SEVERITY_UNCURABLE) //no curing quirks, sweaty
			infected_disease.carrier = TRUE
	return TRUE
