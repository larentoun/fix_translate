//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/coronary_bypass
	name = "Коронарное шунтирование"
	organ_to_manipulate = ORGAN_SLOT_HEART
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise_heart,
		/datum/surgery_step/coronary_bypass,
		/datum/surgery_step/close,
	)

/datum/surgery/coronary_bypass/mechanic
	name = "Engine Diagnostic"
	requires_bodypart_type = BODYTYPE_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/incise_heart/mechanic,
		/datum/surgery_step/coronary_bypass/mechanic,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/coronary_bypass/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	var/obj/item/organ/heart/limb.owner_heart = limb.owner.get_organ_slot(ORGAN_SLOT_HEART)
	if(isnull(limb.owner_heart) || limb.owner_heart.damage < 60 || limb.owner_heart.operated)
		return FALSE
	return ..()


//an incision but with greater bleed, and a 90% base success chance
/datum/surgery_step/incise_heart
	name = "надрежьте сердце (скальпель)"
	implements = list(
		TOOL_SCALPEL = 90,
		/obj/item/melee/energy/sword = 45,
		/obj/item/knife = 45,
		/obj/item/shard = 25)
	time = 1.6 SECONDS
	preop_sound = 'sound/items/handling/surgery/scalpel1.ogg'
	success_sound = 'sound/items/handling/surgery/scalpel2.ogg'
	failure_sound = 'sound/items/handling/surgery/organ2.ogg'
	surgery_effects_mood = TRUE

/datum/surgery_step/incise_heart/mechanic
	name = "получите доступ к двигателю (скальпель или лом)"
	implements = list(
		TOOL_SCALPEL = 95,
		TOOL_CROWBAR = 95,
		/obj/item/melee/energy/sword = 65,
		/obj/item/knife = 45,
		/obj/item/shard = 35)
	preop_sound = 'sound/items/tools/ratchet.ogg'
	success_sound = 'sound/machines/airlock/doorclick.ogg'

/datum/surgery_step/incise_heart/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете делать надрез сердца у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез сердца у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез сердца у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете ужасную боль в сердце. Вы близки к тому, чтобы потерять сознание!")

/datum/surgery_step/incise_heart/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/limb.owner_human = limb.owner
		if (limb.owner_human.can_bleed())
			var/blood_name = limb.owner_human.get_bloodtype()?.get_blood_name() || "Blood"
			display_results(
				surgeon,
				limb.owner,
				span_notice("Вокруг сердца у [limb.owner_human.declent_ru(GENITIVE)] образуется лужа [blood_name]."),
				span_notice("Вокруг сердца у [limb.owner_human.declent_ru(GENITIVE)] образуется лужа [blood_name]."),
				span_notice("Вокруг сердца у [limb.owner_human.declent_ru(GENITIVE)] образуется лужа [blood_name]."),
			)
			var/obj/item/bodypart/limb.owner_bodypart = limb.owner_human.get_bodypart(limb.owner_zone)
			limb.owner_bodypart.adjustBleedStacks(10)
			limb.owner_human.adjust_brute_loss(10)
	return ..()

/datum/surgery_step/incise_heart/failure(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/limb.owner_human = limb.owner
		var/blood_name = LOWER_TEXT(limb.owner_human.get_bloodtype()?.get_blood_name()) || "blood"
		display_results(
			surgeon,
			limb.owner,
			span_warning("Вы ошибаетесь, совершив слишком глубокий надрез сердца!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается, в результате чего из груди [limb.owner_human.declent_ru(GENITIVE)] выплескивается [blood_name]!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается, в результате чего из груди [limb.owner_human.declent_ru(GENITIVE)] выплескивается [blood_name]!"),
		)
		var/obj/item/bodypart/limb.owner_bodypart = limb.owner_human.get_bodypart(limb.owner_zone)
		limb.owner_bodypart.adjustBleedStacks(10)
		limb.owner_human.adjust_organ_loss(ORGAN_SLOT_HEART, 10)
		limb.owner_human.adjust_brute_loss(10)

//grafts a coronary bypass onto the individual's heart, success chance is 90% base again
/datum/surgery_step/coronary_bypass
	name = "проведите коронарное шунтирование (гемостат)"
	implements = list(
		TOOL_HEMOSTAT = 90,
		TOOL_WIRECUTTER = 35,
		/obj/item/stack/package_wrap = 15,
		/obj/item/stack/cable_coil = 5)
	time = 9 SECONDS
	preop_sound = 'sound/items/handling/surgery/hemostat1.ogg'
	success_sound = 'sound/items/handling/surgery/hemostat1.ogg'
	failure_sound = 'sound/items/handling/surgery/organ2.ogg'

/datum/surgery_step/coronary_bypass/mechanic
	name = "проведите обслуживание (гемостат или ключ)"
	implements = list(
		TOOL_HEMOSTAT = 90,
		TOOL_WRENCH = 90,
		TOOL_WIRECUTTER = 35,
		/obj/item/stack/package_wrap = 15,
		/obj/item/stack/cable_coil = 5)
	preop_sound = 'sound/items/tools/ratchet.ogg'
	success_sound = 'sound/machines/airlock/doorclick.ogg'

/datum/surgery_step/coronary_bypass/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете шунтирование сердца у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает шунтирование сердца у [limb.owner.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает шунтирование сердца у [limb.owner.declent_ru(GENITIVE)]!"),
	)
	display_pain(limb.owner, "Боль в груди невыносима! Вы едва можете это вытерпеть!")

/datum/surgery_step/coronary_bypass/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	limb.owner.set_organ_loss(ORGAN_SLOT_HEART, 60)
	var/obj/item/organ/heart/limb.owner_heart = limb.owner.get_organ_slot(ORGAN_SLOT_HEART)
	if(limb.owner_heart) //slightly worrying if we lost our heart mid-operation, but that's life
		limb.owner_heart.operated = TRUE
		if(limb.owner_heart.organ_flags & ORGAN_EMP) //If our organ is failing due to an EMP, fix that
			limb.owner_heart.organ_flags &= ~ORGAN_EMP
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы успешно проводите шунтирование сердца у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно проводит шунтирование сердца у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно проводит шунтирование сердца у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Боль в груди не отступает, но сердце чувствует себя как никогда хорошо!")
	return ..()

/datum/surgery_step/coronary_bypass/failure(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(ishuman(limb.owner))
		var/mob/living/carbon/human/limb.owner_human = limb.owner
		display_results(
			surgeon,
			limb.owner,
			span_warning("Вы ошибаетесь при шунтировании сердца и повредили часть сердца!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается, в результате чего из груди [limb.owner_human.declent_ru(GENITIVE)] обильно хлещет кровь!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается, в результате чего из груди [limb.owner_human.declent_ru(GENITIVE)] обильно хлещет кровь!"),
		)
		display_pain(limb.owner, "В груди все горит; вам кажется, что вы сходите с ума!")
		limb.owner_human.adjust_organ_loss(ORGAN_SLOT_HEART, 20)
		var/obj/item/bodypart/limb.owner_bodypart = limb.owner_human.get_bodypart(limb.owner_zone)
		limb.owner_bodypart.adjustBleedStacks(30)
	return FALSE
