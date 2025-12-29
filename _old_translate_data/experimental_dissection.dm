//MODULAR_TODO: TRANSFER TRANSLATE
///How many research points you gain from dissecting a Human.
#define BASE_HUMAN_REWARD 10

/datum/surgery/advanced/experimental_dissection
	name = "Экспериментальное препарирование"
	desc = "Хирургическая процедура, которая анализирует биологические особенности трупа и автоматически добавляет новые находки в базу данных исследований."
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/experimental_dissection,
		/datum/surgery_step/close,
	)
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_MORBID_CURIOSITY
	possible_locs = list(BODY_ZONE_CHEST)
	limb.owner_mobtypes = list(/mob/living)

/datum/surgery/advanced/experimental_dissection/can_start(mob/surgeon, mob/living/limb.owner)
	. = ..()
	if(!.)
		return .
	if(HAS_TRAIT_FROM(limb.owner, TRAIT_DISSECTED, EXPERIMENTAL_SURGERY_TRAIT))
		return FALSE
	if(limb.owner.stat != DEAD)
		return FALSE
	return .

/datum/surgery_step/experimental_dissection
	name = "препарируйте"
	implements = list(
		/obj/item/autopsy_scanner = 100,
		TOOL_SCALPEL = 60,
		TOOL_KNIFE = 20,
		/obj/item/shard = 10,
	)
	time = 12 SECONDS
	silicons_obey_prob = TRUE

/datum/surgery_step/experimental_dissection/preop(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает препарировать [limb.owner.declent_ru(ACCUSATIVE)]."), span_notice("Вы начинаете препарировать [limb.owner.declent_ru(ACCUSATIVE)]."))

/datum/surgery_step/experimental_dissection/success(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/points_earned = check_value(limb.owner)
	surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] препарирует [limb.owner.declent_ru(ACCUSATIVE)], обнаруживая [points_earned] очков исследований!"), span_notice("Вы препарируете [limb.owner.declent_ru(ACCUSATIVE)], обнаруживая [points_earned] очков исследований, вы также пишете несколько заметок."))

	var/obj/item/research_notes/the_dossier = new /obj/item/research_notes(surgeon.loc, points_earned, "biology")
	if(!surgeon.put_in_hands(the_dossier) && istype(surgeon.get_inactive_held_item(), /obj/item/research_notes))
		var/obj/item/research_notes/hand_dossier = surgeon.get_inactive_held_item()
		hand_dossier.merge(the_dossier)

	limb.owner.apply_damage(80, BRUTE, BODY_ZONE_CHEST)
	ADD_TRAIT(limb.owner, TRAIT_DISSECTED, EXPERIMENTAL_SURGERY_TRAIT)
	return ..()

/datum/surgery_step/experimental_dissection/failure(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	var/points_earned = round(check_value(limb.owner) * 0.01)
	surgeon.visible_message(
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] препариует [limb.owner.declent_ru(ACCUSATIVE)]!"),
		span_notice("Вы препарируете [limb.owner.declent_ru(ACCUSATIVE)], но не находите ничего особо интересного."),
	)

	var/obj/item/research_notes/the_dossier = new /obj/item/research_notes(surgeon.loc, points_earned, "biology")
	if(!surgeon.put_in_hands(the_dossier) && istype(surgeon.get_inactive_held_item(), /obj/item/research_notes))
		var/obj/item/research_notes/hand_dossier = surgeon.get_inactive_held_item()
		hand_dossier.merge(the_dossier)

	limb.owner.apply_damage(80, BRUTE, BODY_ZONE_CHEST)
	return TRUE

///Calculates how many research points dissecting 'limb.owner' is worth.
/datum/surgery_step/experimental_dissection/proc/check_value(mob/living/limb.owner)
	var/cost = BASE_HUMAN_REWARD

	if(ishuman(limb.owner))
		var/mob/living/carbon/human/human_limb.owner = limb.owner
		if(human_limb.owner.dna?.species)
			if(ismonkey(human_limb.owner))
				cost /= 5
			else if(isabductor(human_limb.owner))
				cost *= 4
			else if(isgolem(human_limb.owner) || iszombie(human_limb.owner))
				cost *= 3
			else if(isjellyperson(human_limb.owner) || ispodperson(human_limb.owner))
				cost *= 2
	else if(isalienroyal(limb.owner))
		cost *= 10
	else if(isalienadult(limb.owner))
		cost *= 5
	else
		cost /= 6

	return cost

#undef BASE_HUMAN_REWARD

/obj/item/research_notes
	name = "запись об исследовании"
	desc = "Ценные научные данные. Используйте их на сервере исследований, чтобы загрузить их."
	icon = 'icons/obj/service/bureaucracy.dmi'
	icon_state = "paper"
	w_class = WEIGHT_CLASS_SMALL
	///research points it holds
	var/value = 100
	///origin of the research
	var/origin_type = "debug"
	///if it ws merged with different origins to apply a bonus
	var/mixed = FALSE

/obj/item/research_notes/Initialize(mapload, value, origin_type)
	. = ..()
	if(value)
		src.value = value
	if(origin_type)
		src.origin_type = origin_type
	change_vol()

/obj/item/research_notes/examine(mob/surgeon)
	. = ..()
	. += span_notice("Это даст [value] очков исследований.")

/obj/item/research_notes/attackby(obj/item/attacking_item, mob/living/surgeon, list/modifiers, list/attack_modifiers)
	if(istype(attacking_item, /obj/item/research_notes))
		var/obj/item/research_notes/notes = attacking_item
		value = value + notes.value
		change_vol()
		qdel(notes)
		return
	return ..()

/// proc that changes name and icon depending on value
/obj/item/research_notes/proc/change_vol()
	if(value >= 10000)
		name = "революционное открытие в области [origin_type]"
		icon_state = "docs_verified"
	else if(value >= 2500)
		name = "эссе о [origin_type]"
		icon_state = "paper_words"
	else if(value >= 100)
		name = "заметки о [origin_type]"
		icon_state = "paperslip_words"
	else
		name = "частичные данные о [origin_type]"
		icon_state = "scrap"

///proc when you slap research notes into another one, it applies a bonus if they are of different origin (only applied once)
/obj/item/research_notes/proc/merge(obj/item/research_notes/new_paper)
	var/bonus = min(value , new_paper.value)
	value = value + new_paper.value
	if(origin_type != new_paper.origin_type && !mixed)
		value += bonus * 0.3
		origin_type = "[origin_type] и [new_paper.origin_type]"
		mixed = TRUE
	change_vol()
	qdel(new_paper)
