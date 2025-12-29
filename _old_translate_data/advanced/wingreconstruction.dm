//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/advanced/wing_reconstruction
	name = "Реконструкция крыльев"
	desc = "Экспериментальная хирургическая процедура по восстановлению повреждённых крыльев молей. Требуется синтплоть."
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/wing_reconstruction,
	)

/datum/surgery/advanced/wing_reconstruction/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	if(!istype(limb.owner))
		return FALSE
	var/obj/item/organ/wings/moth/wings = limb.owner.get_organ_slot(ORGAN_SLOT_EXTERNAL_WINGS)
	if(!istype(wings, /obj/item/organ/wings/moth))
		return FALSE
	return ..() && wings?.burnt

/datum/surgery_step/wing_reconstruction
	name = "начать реконструкцию крыльев (гемостат)"
	implements = list(
		TOOL_HEMOSTAT = 85,
		TOOL_SCREWDRIVER = 35,
		/obj/item/pen = 15)
	time = 20 SECONDS
	chems_needed = list(/datum/reagent/medicine/c2/synthflesh)
	require_all_chems = FALSE

/datum/surgery_step/wing_reconstruction/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете восстанавливать обугленные мембраны крыльев [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает чинить обугленные мембраны крыльев [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает проводить операцию на обугленных мембранах крыльев [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Ваши крылья жжет, как в аду!")

/datum/surgery_step/wing_reconstruction/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/human_limb.owner = limb.owner
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вам удалось восстановить крылья [limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно восстанавливает крылья [limb.owner.declent_ru(GENITIVE)]!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] завершает операцию на крыльях [limb.owner.declent_ru(GENITIVE)]."),
		)
		display_pain(limb.owner, "Вы снова чувствуете свои крылья!")
		var/obj/item/organ/wings/moth/wings = limb.owner.get_organ_slot(ORGAN_SLOT_EXTERNAL_WINGS)
		if(istype(wings, /obj/item/organ/wings/moth)) //make sure we only heal moth wings.
			wings.heal_wings(surgeon, ALL)

		var/obj/item/organ/antennae/antennae = limb.owner.get_organ_slot(ORGAN_SLOT_EXTERNAL_ANTENNAE) //i mean we might aswell heal their antennae too
		antennae?.heal_antennae(surgeon, ALL)

		human_limb.owner.update_body_parts()
	return ..()
