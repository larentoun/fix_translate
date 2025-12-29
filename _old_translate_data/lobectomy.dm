//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/lobectomy
	name = "Лобэктомия" //not to be confused with lobotomy
	organ_to_manipulate = ORGAN_SLOT_LUNGS
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/lobectomy,
		/datum/surgery_step/close,
	)

/datum/surgery/lobectomy/mechanic
	name = "Диагностика воздушного фильтра"
	requires_bodypart_type = BODYTYPE_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/lobectomy/mechanic,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/lobectomy/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	var/obj/item/organ/lungs/limb.owner_lungs = limb.owner.get_organ_slot(ORGAN_SLOT_LUNGS)
	if(isnull(limb.owner_lungs) || limb.owner_lungs.damage < 60 || limb.owner_lungs.operated)
		return FALSE
	return ..()

//lobectomy, removes the most damaged lung lobe with a 95% base success chance
/datum/surgery_step/lobectomy
	name = "удалите поврежденный участок легкого (скальпель)"
	implements = list(
		TOOL_SCALPEL = 95,
		/obj/item/melee/energy/sword = 65,
		/obj/item/knife = 45,
		/obj/item/shard = 35)
	time = 4.2 SECONDS
	preop_sound = 'sound/items/handling/surgery/scalpel1.ogg'
	success_sound = 'sound/items/handling/surgery/organ1.ogg'
	failure_sound = 'sound/items/handling/surgery/organ2.ogg'
	surgery_effects_mood = TRUE

/datum/surgery_step/lobectomy/mechanic
	name = "проведите обслуживание (скальпель или ключ)"
	implements = list(
		TOOL_SCALPEL = 95,
		TOOL_WRENCH = 95,
		/obj/item/melee/energy/sword = 65,
		/obj/item/knife = 45,
		/obj/item/shard = 35)
	preop_sound = 'sound/items/tools/ratchet.ogg'
	success_sound = 'sound/machines/airlock/doorclick.ogg'

/datum/surgery_step/lobectomy/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете делать надрез на легких у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете колющую боль в груди!")

/datum/surgery_step/lobectomy/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/human_limb.owner = limb.owner
		var/obj/item/organ/lungs/limb.owner_lungs = human_limb.owner.get_organ_slot(ORGAN_SLOT_LUNGS)
		human_limb.owner.set_organ_loss(ORGAN_SLOT_LUNGS, 60)
		if(limb.owner_lungs)
			limb.owner_lungs.operated = TRUE
			if(limb.owner_lungs.organ_flags & ORGAN_EMP) //If our organ is failing due to an EMP, fix that
				limb.owner_lungs.organ_flags &= ~ORGAN_EMP
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы успешно вырезаете самую поврежденную долю у [human_limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно вырезает часть легких у [human_limb.owner.declent_ru(GENITIVE)]."),
			"",
		)
		display_pain(limb.owner, "Грудь адски болит, но дышать становится немного легче.")
	return ..()

/datum/surgery_step/lobectomy/failure(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/human_limb.owner = limb.owner
		display_results(
			surgeon,
			limb.owner,
			span_warning("Вы ошибаетесь, не сумев вырезать поврежденную долю у [human_limb.owner.declent_ru(GENITIVE)]!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается!"),
		)
		display_pain(limb.owner, "Вы чувствуете резкий удар в грудь; последний вздох выбивает из вас все силы, и вам больно дышать!")
		human_limb.owner.losebreath += 4
		human_limb.owner.adjust_organ_loss(ORGAN_SLOT_LUNGS, 10)
	return FALSE
