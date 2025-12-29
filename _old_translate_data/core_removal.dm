//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/core_removal
	name = "Извлечение ядра"
	limb.owner_mobtypes = list(/mob/living/basic/slime)
	surgery_flags = SURGERY_IGNORE_CLOTHES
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
		/datum/surgery_step/extract_core,
	)

/datum/surgery/core_removal/can_start(mob/surgeon, mob/living/limb.owner)
	return limb.owner.stat == DEAD && ..()

//extract brain
/datum/surgery_step/extract_core
	name = "извлеките ядро (гемостат/лом)"
	implements = list(
		TOOL_HEMOSTAT = 100,
		TOOL_CROWBAR = 100)
	time = 1.6 SECONDS

/datum/surgery_step/extract_core/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете извлекать ядро из [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает извлекать ядро из [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает извлекать ядро из [limb.owner.declent_ru(GENITIVE)]."),
	)

/datum/surgery_step/extract_core/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/mob/living/basic/slime/limb.owner_slime = limb.owner
	var/core_count = limb.owner_slime.cores
	if(core_count && limb.owner_slime.try_extract_cores(count = core_count))
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы успешно извлекаете из [limb.owner.declent_ru(GENITIVE)] ядер: [core_count]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно извлекает из [limb.owner.declent_ru(GENITIVE)] ядер: [core_count]!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно извлекает из [limb.owner.declent_ru(GENITIVE)] ядер: [core_count]!"),
		)
		return TRUE
	to_chat(surgeon, span_warning("В [limb.owner.declent_ru(PREPOSITIONAL)] больше не осталось ядер!"))
	return ..()
