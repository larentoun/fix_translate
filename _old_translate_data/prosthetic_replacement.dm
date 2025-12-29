//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/prosthetic_replacement
	name = "Замена протеза"
	surgery_flags = NONE
	requires_bodypart_type = NONE
	possible_locs = list(
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_L_LEG,
		BODY_ZONE_R_LEG,
		BODY_ZONE_HEAD,
	)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/add_prosthetic,
	)

/datum/surgery/prosthetic_replacement/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	if(!..())
		return FALSE
	if(!iscarbon(limb.owner))
		return FALSE
	var/mob/living/carbon/carbon_limb.owner = limb.owner
	if(!carbon_limb.owner.get_bodypart(surgeon.zone_selected) && carbon_limb.owner.should_have_limb(surgeon.zone_selected)) //can only start if limb is missing
		return TRUE
	return FALSE



/datum/surgery_step/add_prosthetic
	name = "установите протез"
	implements = list(
		/obj/item/bodypart = 100,
		/obj/item/borg/apparatus/organ_storage = 100,
		/obj/item = 100,
	)
	time = 3.2 SECONDS
	/// Toxin damage incurred by the limb.owner if an organic limb is attached
	VAR_FINAL/organ_rejection_dam = 0
	/// List of items that are always allowed to be an arm replacement, even if they fail another requirement.
	var/list/always_accepted_prosthetics = list(
		/obj/item/chainsaw, // the OG, too large otherwise
		/obj/item/melee/synthetic_arm_blade, // also too large otherwise
		/obj/item/food/pizzaslice, // he's turning her into a papa john's
	)

/datum/surgery_step/add_prosthetic/tool_check(mob/surgeon, obj/item/tool)
	if(istype(tool, /obj/item/borg/apparatus/organ_storage))
		if(!length(tool.contents))
			return FALSE
		tool = tool.contents[1]
	if(tool.item_flags & (ABSTRACT|HAND_ITEM|DROPDEL))
		return FALSE
	if(isbodypart(tool))
		return TRUE // auto pass - "intended" use case
	if(is_type_in_list(tool, always_accepted_prosthetics))
		return TRUE // auto pass - soulful prosthetics
	if(tool.w_class < WEIGHT_CLASS_NORMAL || tool.w_class > WEIGHT_CLASS_BULKY)
		return FALSE // too large or too small items don't make sense as a limb replacement
	if(HAS_TRAIT(tool, TRAIT_WIELDED))
		return FALSE // prevents exploits from weird edge cases - either unwield or get out
	return TRUE

/datum/surgery_step/add_prosthetic/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(istype(tool, /obj/item/borg/apparatus/organ_storage))
		if(!tool.contents.len)
			to_chat(surgeon, span_warning("Внутри [tool.declent_ru(GENITIVE)] ничего нет!"))
			return SURGERY_STEP_FAIL
		var/obj/item/organ_storage_contents = tool.contents[1]
		if(!isbodypart(organ_storage_contents))
			to_chat(surgeon, span_warning("Нельзя прикрепить [organ_storage_contents.declent_ru(NOMINATIVE)]!"))
			return SURGERY_STEP_FAIL
		tool = organ_storage_contents
	if(isbodypart(tool))
		var/obj/item/bodypart/bodypart_to_attach = tool
		if(IS_ORGANIC_LIMB(bodypart_to_attach))
			organ_rejection_dam = 10
			if(ishuman(limb.owner))
				var/mob/living/carbon/human/human_limb.owner = limb.owner
				var/obj/item/bodypart/chest/limb.owner_chest = human_limb.owner.get_bodypart(BODY_ZONE_CHEST)
				if((!(bodypart_to_attach.bodyshape & limb.owner_chest.acceptable_bodyshape)) && (!(bodypart_to_attach.bodytype & limb.owner_chest.acceptable_bodytype)))
					to_chat(surgeon, span_warning("[capitalize(bodypart_to_attach.declent_ru(NOMINATIVE))] не соответствует патологии пациента."))
					return SURGERY_STEP_FAIL
				if(bodypart_to_attach.check_for_frankenstein(limb.owner))
					organ_rejection_dam = 30

		if(!bodypart_to_attach.can_attach_limb(limb.owner))
			limb.owner.balloon_alert(surgeon, "это не подходит к [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = DATIVE)]!")
			return SURGERY_STEP_FAIL

		if(limb.owner_zone == bodypart_to_attach.body_zone) //so we can't replace a leg with an arm, or a human arm with a monkey arm.
			display_results(
				surgeon,
				limb.owner,
				span_notice("Вы начинаете заменять [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] на [tool.declent_ru(ACCUSATIVE)]..."),
				span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает заменять [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] на [tool.declent_ru(ACCUSATIVE)]."),
				span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает заменять [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
			)
		else
			to_chat(surgeon, span_warning("[capitalize(tool.declent_ru(NOMINATIVE))] не подходит для [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)]."))
			return SURGERY_STEP_FAIL
	else if(limb.owner_zone == BODY_ZONE_L_ARM || limb.owner_zone == BODY_ZONE_R_ARM)
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы начинаете прикреплять [tool.declent_ru(ACCUSATIVE)] к [limb.owner.declent_ru(GENITIVE)]..."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает прикреплять [tool.declent_ru(ACCUSATIVE)] к [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = DATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает прикреплять что-то к [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = DATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		)
	else
		to_chat(surgeon, span_warning("[capitalize(tool.declent_ru(NOMINATIVE))] устанавливается только в руку."))
		return SURGERY_STEP_FAIL

/datum/surgery_step/add_prosthetic/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(istype(tool, /obj/item/borg/apparatus/organ_storage))
		tool.icon_state = initial(tool.icon_state)
		tool.desc = initial(tool.desc)
		tool.cut_overlays()
		tool = tool.contents[1]
	else if(!surgeon.temporarilyRemoveItemFromInventory(tool))
		to_chat(surgeon, span_warning("You can't seem to part with [tool]!"))
		return FALSE

	. = ..()
	if(isbodypart(tool))
		handle_bodypart(surgeon, limb.owner, tool, limb.owner_zone)
		return
	handle_arbitrary_prosthetic(surgeon, limb.owner, tool, limb.owner_zone)
	surgery.steps += /datum/surgery_step/secure_arbitrary_prosthetic

/datum/surgery_step/add_prosthetic/proc/handle_bodypart(mob/surgeon, mob/living/carbon/limb.owner, obj/item/bodypart/bodypart_to_attach, limb.owner_zone)
	bodypart_to_attach.try_attach_limb(limb.owner)
	if(bodypart_to_attach.check_for_frankenstein(limb.owner))
		bodypart_to_attach.bodypart_flags |= BODYPART_IMPLANTED
	if(organ_rejection_dam)
		limb.owner.adjust_tox_loss(organ_rejection_dam)
	display_results(
		surgeon, limb.owner,
		span_notice("Вы успешно заменяете [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно заменяет [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] на [bodypart_to_attach.declent_ru(ACCUSATIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно заменяет [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
	)
	display_pain(limb.owner, "Вы наполняетесь позитивными ощущениями, потому что вы снова чувствуете вашу [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)]!", TRUE)

/datum/surgery_step/add_prosthetic/proc/handle_arbitrary_prosthetic(mob/surgeon, mob/living/carbon/limb.owner, obj/item/thing_to_attach, limb.owner_zone)
	SSblackbox.record_feedback("tally", "arbitrary_prosthetic", 1, initial(thing_to_attach.name))
	limb.owner.make_item_prosthetic(thing_to_attach, limb.owner_zone, 80)
	display_results(
		surgeon, limb.owner,
		span_notice("Вы прикрепляете [thing_to_attach.declent_ru(ACCUSATIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] прикрепляет [thing_to_attach.declent_ru(ACCUSATIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] завершает операцию по прикреплению!"),
	)
	display_pain(limb.owner, "Вы испытываете странные ощущения от присоединения вашей [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)].", TRUE)

/datum/surgery_step/secure_arbitrary_prosthetic
	name = "secure prosthetic (suture/tape)"
	implements = list(
		/obj/item/stack/medical/suture = 100,
		/obj/item/stack/sticky_tape/surgical = 80,
		/obj/item/stack/sticky_tape = 50,
	)
	time = 4.8 SECONDS

/datum/surgery_step/secure_arbitrary_prosthetic/preop(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/limb = limb.owner.get_bodypart(limb.owner_zone)
	var/obj/item/stack/thing = tool
	display_results(
		surgeon, limb.owner,
		span_notice("You begin to [thing.singular_name] [limb] to [limb.owner]'s body."),
		span_notice("[surgeon] begins to [thing.singular_name] [limb] to [limb.owner]'s body."),
		span_notice("[surgeon] begins to [thing.singular_name] something to [limb.owner]'s body."),
	)
	display_pain(limb.owner, "[surgeon] begins to [thing.singular_name] [limb] to your body!", TRUE)

/datum/surgery_step/secure_arbitrary_prosthetic/success(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/obj/limb = limb.owner.get_bodypart(limb.owner_zone)
	var/obj/item/stack/thing = tool
	thing.use(1)
	limb.AddComponent(/datum/component/item_as_prosthetic_limb, null, 0) // updates drop probability to zero
	display_results(
		surgeon, limb.owner,
		span_notice("You [thing.singular_name] [limb] to [limb.owner]'s body."),
		span_notice("[surgeon] [thing.singular_name] [limb] to [limb.owner]'s body!"),
		span_notice("[surgeon] [thing.singular_name][plural_s(thing.singular_name)] something to [limb.owner]'s body!"),
	)
	display_pain(limb.owner, "[surgeon] [thing.singular_name][plural_s(thing.singular_name)] [limb] to your body!", TRUE)
	return TRUE
