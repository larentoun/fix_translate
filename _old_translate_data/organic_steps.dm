//MODULAR_TODO: TRANSFER TRANSLATE

//make incision
/datum/surgery_step/incise
	name = "сделайте надрез (скальпель)"
	implements = list(
		TOOL_SCALPEL = 100,
		/obj/item/melee/energy/sword = 75,
		/obj/item/knife = 65,
		/obj/item/shard = 45,
		/obj/item = 30) // 30% success with any sharp item.
	time = 1.6 SECONDS
	preop_sound = 'sound/items/handling/surgery/scalpel1.ogg'
	success_sound = 'sound/items/handling/surgery/scalpel2.ogg'
	surgery_effects_mood = TRUE

/datum/surgery_step/incise/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете делать надрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать надрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете колющую боль в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)].")

/datum/surgery_step/incise/tool_check(mob/surgeon, obj/item/tool)
	if(implement_type == /obj/item && !tool.get_sharpness())
		return FALSE

	return TRUE

/datum/surgery_step/incise/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if ishuman(limb.owner)
		var/mob/living/carbon/human/human_limb.owner = limb.owner
		if (human_limb.owner.can_bleed())
			var/blood_name = human_limb.owner.get_bloodtype()?.get_blood_name() || "Blood"
			display_results(
				surgeon,
				limb.owner,
				span_notice("Вокруг [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [human_limb.owner.declent_ru(GENITIVE)] образуется лужа [blood_name]."),
				span_notice("Вокруг [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [human_limb.owner.declent_ru(GENITIVE)] образуется лужа [blood_name]."),
				span_notice("Вокруг [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)] у [human_limb.owner.declent_ru(GENITIVE)] образуется лужа [blood_name]."),
			)
			var/obj/item/bodypart/limb.owner_bodypart = limb.owner.get_bodypart(limb.owner_zone)
			if(limb.owner_bodypart)
				limb.owner_bodypart.adjustBleedStacks(10)
	return ..()

/datum/surgery_step/incise/nobleed/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете <i>осторожно</i> делать надрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает <i>осторожно</i> делать надрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает <i>осторожно</i> делать надрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете <i>осторожный</i> колющий удар в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)].")

//clamp bleeders
/datum/surgery_step/clamp_bleeders
	name = "зажмите кровеносные сосуды (гемостат)"
	implements = list(
		TOOL_HEMOSTAT = 100,
		TOOL_WIRECUTTER = 60,
		/obj/item/stack/package_wrap = 35,
		/obj/item/stack/cable_coil = 15)
	time = 2.4 SECONDS
	preop_sound = 'sound/items/handling/surgery/hemostat1.ogg'

/datum/surgery_step/clamp_bleeders/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете зажимать кровеносные сосуды в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает зажимать кровеносные сосуды в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает зажимать кровеносные сосуды в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете укол, после чего кровотечение в вашей [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] замедляется.")

/datum/surgery_step/clamp_bleeders/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results)
	if(locate(/datum/surgery_step/saw) in surgery.steps)
		limb.owner.heal_bodypart_damage(20, 0, limb.owner_zone = limb.owner_zone)
	if (ishuman(limb.owner))
		var/mob/living/carbon/human/human_limb.owner = limb.owner
		var/obj/item/bodypart/limb.owner_bodypart = human_limb.owner.get_bodypart(limb.owner_zone)
		if(limb.owner_bodypart)
			limb.owner_bodypart.adjustBleedStacks(-3)
	return ..()

//retract skin
/datum/surgery_step/retract_skin
	name = "раздвиньте кожу (ретрактор)"
	implements = list(
		TOOL_RETRACTOR = 100,
		TOOL_SCREWDRIVER = 45,
		TOOL_WIRECUTTER = 35,
		/obj/item/stack/rods = 35)
	time = 2.4 SECONDS
	preop_sound = 'sound/items/handling/surgery/retractor1.ogg'
	success_sound = 'sound/items/handling/surgery/retractor2.ogg'

/datum/surgery_step/retract_skin/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете раздвигать кожу в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинаете раздвигать кожу в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинаете раздвигать кожу в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете сильную жгучую боль, распространяющуюся везде по [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = DATIVE)], по мере того, как кожа возвращается в прежнее состояние!")

//close incision
/datum/surgery_step/close
	name = "закройте разрез (каутеризатор)"
	implements = list(
		TOOL_CAUTERY = 100,
		/obj/item/gun/energy/laser = 90,
		TOOL_WELDER = 70,
		/obj/item = 30) // 30% success with any hot item.
	time = 2.4 SECONDS
	preop_sound = 'sound/items/handling/surgery/cautery1.ogg'
	success_sound = 'sound/items/handling/surgery/cautery2.ogg'

/datum/surgery_step/close/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете обрабатывать разрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает обрабатывать разрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает обрабатывать разрез в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Ваша [limb.owner.parse_zone_with_bodypart(limb.owner_zone)] прижигается!")

/datum/surgery_step/close/tool_check(mob/surgeon, obj/item/tool)
	if(implement_type == TOOL_WELDER || implement_type == /obj/item)
		return tool.get_temperature()

	return TRUE

/datum/surgery_step/close/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results)
	if(locate(/datum/surgery_step/saw) in surgery.steps)
		limb.owner.heal_bodypart_damage(45, 0, limb.owner_zone = limb.owner_zone)
	if (ishuman(limb.owner))
		var/mob/living/carbon/human/human_limb.owner = limb.owner
		var/obj/item/bodypart/limb.owner_bodypart = human_limb.owner.get_bodypart(limb.owner_zone)
		if(limb.owner_bodypart)
			limb.owner_bodypart.adjustBleedStacks(-3)
	return ..()



//saw bone
/datum/surgery_step/saw
	name = "распилите кость (циркулярная пила)"
	implements = list(
		TOOL_SAW = 100,
		/obj/item/shovel/serrated = 75,
		/obj/item/melee/arm_blade = 75,
		/obj/item/fireaxe = 50,
		/obj/item/hatchet = 35,
		/obj/item/knife/butcher = 35,
		/obj/item = 25) //20% success (sort of) with any sharp item with a force >= 10
	time = 5.4 SECONDS
	preop_sound = list(
		/obj/item/circular_saw = 'sound/items/handling/surgery/saw.ogg',
		/obj/item/melee/arm_blade = 'sound/items/handling/surgery/scalpel1.ogg',
		/obj/item/fireaxe = 'sound/items/handling/surgery/scalpel1.ogg',
		/obj/item/hatchet = 'sound/items/handling/surgery/scalpel1.ogg',
		/obj/item/knife/butcher = 'sound/items/handling/surgery/scalpel1.ogg',
		/obj/item = 'sound/items/handling/surgery/scalpel1.ogg',
	)
	success_sound = 'sound/items/handling/surgery/organ2.ogg'
	surgery_effects_mood = TRUE

/datum/surgery_step/saw/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете распиливать кость в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает распиливать кость в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает распиливать кость в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете ужасную боль внутри [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = GENITIVE)]!")

/datum/surgery_step/saw/tool_check(mob/surgeon, obj/item/tool)
	if(implement_type == /obj/item && !(tool.get_sharpness() && (tool.force >= 10)))
		return FALSE
	return TRUE

/datum/surgery_step/saw/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results)
	limb.owner.apply_damage(50, BRUTE, "[limb.owner_zone]", wound_bonus=CANT_WOUND)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы вскрываете [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вскрывает [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вскрывает [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
	)
	display_pain(limb.owner, "Такое ощущение, что в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] что-то сломано!")
	return ..()

//drill bone
/datum/surgery_step/drill
	name = "просверлите кость (хирургическая дрель)"
	implements = list(
		TOOL_DRILL = 100,
		/obj/item/screwdriver/power = 80,
		/obj/item/pickaxe/drill = 60,
		TOOL_SCREWDRIVER = 25,
		/obj/item/kitchen/spoon = 20)
	time = 3 SECONDS

/datum/surgery_step/drill/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете сверлить прямо в кости в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает сверлить прямо в кости в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает сверлить прямо в кости в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Вы чувствуете ужасную пронзительную боль в [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)]!")

/datum/surgery_step/drill/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы просверлили [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] просверливает [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] просверливает [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
	)
	return ..()
