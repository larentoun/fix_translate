//MODULAR_TODO: TRANSFER TRANSLATE

/////AUGMENTATION SURGERIES//////


//SURGERY STEPS

/datum/surgery_step/replace_limb
	name = "замените конечность"
	implements = list(
		/obj/item/bodypart = 100,
		/obj/item/borg/apparatus/organ_storage = 100)
	time = 3.2 SECONDS
	var/obj/item/bodypart/limb.owner_limb


/datum/surgery_step/replace_limb/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(HAS_TRAIT(limb.owner, TRAIT_NO_AUGMENTS))
		to_chat(surgeon, span_warning("[capitalize(limb.owner.declent_ru(NOMINATIVE))] не может быть проаугментирован!"))
		return SURGERY_STEP_FAIL
	if(istype(tool, /obj/item/borg/apparatus/organ_storage) && istype(tool.contents[1], /obj/item/bodypart))
		tool = tool.contents[1]
	var/obj/item/bodypart/aug = tool
	if(IS_ORGANIC_LIMB(aug))
		to_chat(surgeon, span_warning("Это не аугментат, дурак!"))
		return SURGERY_STEP_FAIL
	if(aug.body_zone != limb.owner_zone)
		to_chat(surgeon, span_warning("Для [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] не подходит [tool.declent_ru(NOMINATIVE)]."))
		return SURGERY_STEP_FAIL
	limb.owner_limb = surgery.operated_bodypart
	if(limb.owner_limb)
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы начинаете аугментировать [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]..."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает аугментировать [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] с помощью [aug.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает аугментировать [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		)
		display_pain(limb.owner, "Вы чувствуете ужасную боль в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]!")
	else
		surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] ищет у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]."), span_notice("Вы ищете у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]..."))


//ACTUAL SURGERIES

/datum/surgery/augmentation
	name = "Аугментация"
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_REQUIRE_LIMB | SURGERY_REQUIRES_REAL_LIMB
	possible_locs = list(
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG,
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
	)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/replace_limb,
	)

//SURGERY STEP SUCCESSES

/datum/surgery_step/replace_limb/success(mob/living/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/bodypart/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(limb.owner_limb)
		if(istype(tool, /obj/item/borg/apparatus/organ_storage))
			tool.icon_state = initial(tool.icon_state)
			tool.desc = initial(tool.desc)
			tool.cut_overlays()
			tool = tool.contents[1]
		if(istype(tool) && surgeon.temporarilyRemoveItemFromInventory(tool))
			if(!tool.replace_limb(limb.owner))
				display_results(
					surgeon,
					limb.owner,
					span_warning("Вам не удается аугментировать [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]! Тело отвергает [tool.declent_ru(ACCUSATIVE)]!"),
					span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] не удается аугментировать [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
					span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] не удается аугментировать [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
				)
				tool.forceMove(limb.owner.loc)
				return
		if(tool.check_for_frankenstein(limb.owner))
			tool.bodypart_flags |= BODYPART_IMPLANTED
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы успешно заменяете [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно заменяет [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] на [tool.declent_ru(ACCUSATIVE)]!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно заменяет [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
		)
		display_pain(limb.owner, "Ваша [limb.owner.parse_zone_with_bodypart(limb.owner_zone)] наполняется синтетическими ощущениями!", mechanical_surgery = TRUE)
		log_combat(surgeon, limb.owner, "augmented", addition="by giving him new [limb.owner.parse_zone_with_bodypart(limb.owner_zone)] COMBAT MODE: [uppertext(surgeon.combat_mode)]")
	else
		to_chat(surgeon, span_warning("У [limb.owner.declent_ru(GENITIVE)] [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = NOMINATIVE)] не из органики!"))
	return ..()
