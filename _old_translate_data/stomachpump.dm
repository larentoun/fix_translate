//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/stomach_pump
	name = "Очистка желудка"
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/incise,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/stomach_pump,
		/datum/surgery_step/close,
	)

/datum/surgery/stomach_pump/mechanic
	name = "Очистка обработчика нутриментов"
	requires_bodypart_type = BODYTYPE_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/stomach_pump,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/stomach_pump/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	var/obj/item/organ/stomach/limb.owner_stomach = limb.owner.get_organ_slot(ORGAN_SLOT_STOMACH)
	if(HAS_TRAIT(limb.owner, TRAIT_HUSK))
		return FALSE
	if(!limb.owner_stomach)
		return FALSE
	return ..()

//Working the stomach by hand in such a way that you induce vomiting.
/datum/surgery_step/stomach_pump
	name = "промойте желудок (рука)"
	accept_hand = TRUE
	repeatable = TRUE
	time = 2 SECONDS
	success_sound = 'sound/items/handling/surgery/organ2.ogg'

/datum/surgery_step/stomach_pump/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете промывать желудок у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает промывать желудок у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает нажимать на грудь [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете жуткое бурление в желудке! Вас сейчас вырвет!")

/datum/surgery_step/stomach_pump/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/limb.owner_human = limb.owner
		display_results(
			surgeon,
			limb.owner,
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вызывает рвоту у [limb.owner_human.declent_ru(GENITIVE)], избавляя желудок от некоторых химикатов!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вызывает рвоту у [limb.owner_human.declent_ru(GENITIVE)], избавляя желудок от некоторых химикатов!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вызывает рвоту у [limb.owner_human.declent_ru(GENITIVE)]!"),
		)
		limb.owner_human.vomit((MOB_VOMIT_MESSAGE | MOB_VOMIT_STUN), lost_nutrition = 20, purge_ratio = 0.67) //higher purge ratio than regular vomiting
	return ..()

/datum/surgery_step/stomach_pump/failure(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/limb.owner_human = limb.owner
		display_results(
			surgeon,
			limb.owner,
			span_warning("Вы ошибаетесь, оставляя ушиб на груди [limb.owner_human.declent_ru(GENITIVE)]!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается, оставляя ушиб на груди [limb.owner_human.declent_ru(GENITIVE)]!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается!"),
		)
		limb.owner_human.adjust_organ_loss(ORGAN_SLOT_STOMACH, 5)
		limb.owner_human.adjust_brute_loss(5)
