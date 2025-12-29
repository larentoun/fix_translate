//MODULAR_TODO: TRANSFER TRANSLATE
/datum/surgery/cavity_implant
	name = "Полостное имплантирование"
	possible_locs = list(BODY_ZONE_CHEST)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/incise,
		/datum/surgery_step/handle_cavity,
		/datum/surgery_step/close)

GLOBAL_LIST_INIT(heavy_cavity_implants, typecacheof(list(/obj/item/transfer_valve)))

//handle cavity
/datum/surgery_step/handle_cavity
	name = "вставьте предмет"
	accept_hand = 1
	implements = list(/obj/item = 100)
	repeatable = TRUE
	time = 3.2 SECONDS
	preop_sound = 'sound/items/handling/surgery/organ1.ogg'
	success_sound = 'sound/items/handling/surgery/organ2.ogg'
	var/obj/item/item_for_cavity

/datum/surgery_step/handle_cavity/tool_check(mob/surgeon, obj/item/tool)
	if(tool.tool_behaviour == TOOL_CAUTERY || istype(tool, /obj/item/gun/energy/laser))
		return FALSE
	return !tool.get_temperature()

/datum/surgery_step/handle_cavity/preop(mob/surgeon, mob/living/carbon/human/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/bodypart/chest/limb.owner_chest = limb.owner.get_bodypart(BODY_ZONE_CHEST)
	item_for_cavity = limb.owner_chest.cavity_item
	if(tool)
		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы начинаете вставлять [tool.declent_ru(ACCUSATIVE)] в [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]..."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает вставлять [tool.declent_ru(ACCUSATIVE)] в [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает вставлять [tool.w_class > WEIGHT_CLASS_SMALL ? tool.declent_ru(ACCUSATIVE) : "что-то"] в [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		)
		display_pain(limb.owner, "Вы чувствуете, как что-то вставляют в вашу [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)], это чертовски больно!")
		return

	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы проверяете на наличие предметов в [ru_parse_zone(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] проверяет на наличие предметов в [ru_parse_zone(limb.owner_zone, declent = PREPOSITIONAL)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] ищет что-то в [ru_parse_zone(limb.owner_zone, declent = PREPOSITIONAL)] [limb.owner.declent_ru(PREPOSITIONAL)]."),
	)

/datum/surgery_step/handle_cavity/success(mob/surgeon, mob/living/carbon/human/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery = FALSE)
	var/obj/item/bodypart/chest/limb.owner_chest = limb.owner.get_bodypart(BODY_ZONE_CHEST)
	if(tool)
		if(item_for_cavity || ((tool.w_class > WEIGHT_CLASS_NORMAL) && !is_type_in_typecache(tool, GLOB.heavy_cavity_implants)) || HAS_TRAIT(tool, TRAIT_NODROP) || (tool.item_flags & ABSTRACT) || isorgan(tool))
			to_chat(surgeon, span_warning("Кажется, вы не можете поместить [tool.declent_ru(ACCUSATIVE)] в [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"))
			return FALSE

		display_results(
			surgeon,
			limb.owner,
			span_notice("Вы помещаете [tool.declent_ru(ACCUSATIVE)] в [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] помещает [tool.declent_ru(ACCUSATIVE)] в [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] помещает [tool.w_class > WEIGHT_CLASS_SMALL ? tool.declent_ru(ACCUSATIVE) : "что-то"] в [ru_parse_zone(limb.owner_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		)

		if (!surgeon.transferItemToLoc(tool, limb.owner, TRUE))
			return FALSE

		limb.owner_chest.cavity_item = tool
		return ..()

	if(!item_for_cavity)
		to_chat(surgeon, span_warning("Вы ничего не находите у [limb.owner.declent_ru(GENITIVE)] в [ru_parse_zone(limb.owner_zone, GENITIVE)]."))
		return FALSE

	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы вытягиваете [item_for_cavity.declent_ru(ACCUSATIVE)] из [ru_parse_zone(limb.owner_zone, GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вытягивает [item_for_cavity.declent_ru(ACCUSATIVE)] из [ru_parse_zone(limb.owner_zone, GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] вытягивает [item_for_cavity.w_class > WEIGHT_CLASS_SMALL ? item_for_cavity.declent_ru(ACCUSATIVE) : "что-то"] из [ru_parse_zone(limb.owner_zone, GENITIVE)] у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Что-то вытягивают из вашей [ru_parse_zone(limb.owner_zone, declent = GENITIVE)]! Это чертовски больно!")
	surgeon.put_in_hands(item_for_cavity)
	limb.owner_chest.cavity_item = null
	return ..()
