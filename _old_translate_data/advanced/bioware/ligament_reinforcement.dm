//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/advanced/bioware/ligament_reinforcement
	name = "Укрепление связок"
	desc = "Хирургическая процедура, в ходе которой вокруг соединений туловища и конечностей формируется защитная ткань и костный каркас, предотвращая расчленение. \
		Однако нервные связи в результате этого легче разрываются, что облегчает выведение конечностей из строя при их повреждении."
	surgery_flags = SURGERY_MORBID_CURIOSITY
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
		/datum/surgery_step/incise,
		/datum/surgery_step/apply_bioware/reinforce_ligaments,
		/datum/surgery_step/close,
	)

	status_effect_gained = /datum/status_effect/bioware/ligaments/reinforced

/datum/surgery/advanced/bioware/ligament_reinforcement/mechanic
	name = "Укрепление опорной точки"
	desc = "Хирургическая процедура, в ходе которой к телу пациента добавляются усиленные точки крепления конечностей, предотвращая расчленение. \
		Однако нервные связи в результате этого легче разрываются, что облегчает выведение конечностей из строя при их повреждении."
	requires_bodypart_type = BODYTYPE_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/prepare_electronics,
		/datum/surgery_step/prepare_electronics,
		/datum/surgery_step/apply_bioware/reinforce_ligaments,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery_step/apply_bioware/reinforce_ligaments
	name = "укрепить связки (рука)"

/datum/surgery_step/apply_bioware/reinforce_ligaments/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете укреплять связки [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает укреплять связки [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает манипулировать связками [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Ваши конечности горят от сильной боли!")

/datum/surgery_step/apply_bioware/reinforce_ligaments/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	. = ..()
	if(!.)
		return

	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы укрепляете связки [limb.owner.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] укрепляет связки [limb.owner.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] заканчивает манипулирование связками [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Ваши конечности чувствуют себя более защищенными, но также более хрупкими.")
