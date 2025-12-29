//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/gastrectomy
	name = "Гастрэктомия"
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_REQUIRE_LIMB | SURGERY_REQUIRES_REAL_LIMB
	organ_to_manipulate = ORGAN_SLOT_STOMACH
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
		/datum/surgery_step/gastrectomy,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/close,
	)

/datum/surgery/gastrectomy/mechanic
	name = "Диагностика системы усвоения нутриментов"
	requires_bodypart_type = BODYTYPE_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/gastrectomy/mechanic,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/gastrectomy/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	var/obj/item/organ/stomach/limb.owner_stomach = limb.owner.get_organ_slot(ORGAN_SLOT_STOMACH)
	if(isnull(limb.owner_stomach) || limb.owner_stomach.damage < 50 || limb.owner_stomach.operated)
		return FALSE
	return ..()

////Gastrectomy, because we truly needed a way to repair stomachs.
//95% chance of success to be consistent with most organ-repairing surgeries.
/datum/surgery_step/gastrectomy
	name = "удалите часть желудочной стенки (скальпель)"
	implements = list(
		TOOL_SCALPEL = 95,
		/obj/item/melee/energy/sword = 65,
		/obj/item/knife = 45,
		/obj/item/shard = 35)
	time = 5.2 SECONDS
	preop_sound = 'sound/items/handling/surgery/scalpel1.ogg'
	success_sound = 'sound/items/handling/surgery/organ1.ogg'
	failure_sound = 'sound/items/handling/surgery/organ2.ogg'
	surgery_effects_mood = TRUE

/datum/surgery_step/gastrectomy/mechanic
	name = "проведите обслуживание (скальпель или ключ)"
	implements = list(
		TOOL_SCALPEL = 95,
		TOOL_WRENCH = 95,
		/obj/item/melee/energy/sword = 65,
		/obj/item/knife = 45,
		/obj/item/shard = 35)
	preop_sound = 'sound/items/tools/ratchet.ogg'
	success_sound = 'sound/machines/airlock/doorclick.ogg'

/datum/surgery_step/gastrectomy/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете вырезать поврежденную часть желудка у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете колющую боль в животе!")

/datum/surgery_step/gastrectomy/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/mob/living/carbon/human/limb.owner_human = limb.owner
	var/obj/item/organ/stomach/limb.owner_stomach = limb.owner.get_organ_slot(ORGAN_SLOT_STOMACH)
	limb.owner_human.set_organ_loss(ORGAN_SLOT_STOMACH, 20) // Stomachs have a threshold for being able to even digest food, so I might tweak this number
	if(limb.owner_stomach)
		limb.owner_stomach.operated = TRUE
		if(limb.owner_stomach.organ_flags & ORGAN_EMP) //If our organ is failing due to an EMP, fix that
			limb.owner_stomach.organ_flags &= ~ORGAN_EMP
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы успешно удаляете поврежденную часть желудка у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно удаляет поврежденную часть желудка у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно удаляет поврежденную часть желудка у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Боль в вашем животе утихает и проходит.")
	return ..()

/datum/surgery_step/gastrectomy/failure(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery)
	var/mob/living/carbon/human/limb.owner_human = limb.owner
	limb.owner_human.adjust_organ_loss(ORGAN_SLOT_STOMACH, 15)
	display_results(
		surgeon,
		limb.owner,
		span_warning("Вы удаляете не ту часть желудка у [limb.owner.declent_ru(GENITIVE)]!"),
		span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] удаляет не ту часть желудка у [limb.owner.declent_ru(GENITIVE)]!"),
		span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] удаляет не ту часть желудка у [limb.owner.declent_ru(GENITIVE)]!"),
	)
	display_pain(limb.owner, "У вас болит живот, и от этого не становится легче!")
