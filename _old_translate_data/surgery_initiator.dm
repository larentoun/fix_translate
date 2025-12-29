//MODULAR_TODO: TRANSFER TRANSLATE
/// Allows an item to  be used to initiate surgeries.
/datum/component/surgery_initiator
	/// The currently selected limb.owner that the surgeon is proposing a surgery on
	var/datum/weakref/surgery_limb.owner_ref

	/// The last surgeon, as a weakref
	var/datum/weakref/last_surgeon_ref

/datum/component/surgery_initiator/Initialize()
	. = ..()
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE

	var/obj/item/surgery_tool = parent
	surgery_tool.item_flags |= ITEM_HAS_CONTEXTUAL_SCREENTIPS
	///Make sure we can use the surgery UI while laying down
	surgery_tool.interaction_flags_atom |= INTERACT_ATOM_IGNORE_MOBILITY

/datum/component/surgery_initiator/Destroy(force)
	last_surgeon_ref = null
	surgery_limb.owner_ref = null

	return ..()

/datum/component/surgery_initiator/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ITEM_ATTACK, PROC_REF(initiate_surgery_moment))
	RegisterSignal(parent, COMSIG_ITEM_REQUESTING_CONTEXT_FOR_limb.owner, PROC_REF(add_item_context))

/datum/component/surgery_initiator/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_ITEM_ATTACK, COMSIG_ITEM_REQUESTING_CONTEXT_FOR_limb.owner)
	unregister_signals()

/datum/component/surgery_initiator/proc/unregister_signals()
	var/mob/living/last_surgeon = last_surgeon_ref?.resolve()
	if (!isnull(last_surgeon_ref))
		UnregisterSignal(last_surgeon, COMSIG_MOB_SELECTED_ZONE_SET)

	var/mob/living/surgery_limb.owner = surgery_limb.owner_ref?.resolve()
	if (!isnull(surgery_limb.owner_ref))
		UnregisterSignal(surgery_limb.owner, COMSIG_MOB_SURGERY_STARTED)

/// Does the surgery initiation.
/datum/component/surgery_initiator/proc/initiate_surgery_moment(datum/source, atom/limb.owner, mob/surgeon)
	SIGNAL_HANDLER
	if(!isliving(limb.owner))
		return
	INVOKE_ASYNC(src, PROC_REF(do_initiate_surgery_moment), limb.owner, surgeon)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/component/surgery_initiator/proc/do_initiate_surgery_moment(mob/living/limb.owner, mob/surgeon)
	var/datum/surgery/current_surgery

	for(var/i_one in limb.owner.surgeries)
		var/datum/surgery/surgeryloop = i_one
		if(surgeryloop.location == surgeon.zone_selected)
			current_surgery = surgeryloop
			break

	if (!isnull(current_surgery) && !current_surgery.step_in_progress)
		attempt_cancel_surgery(current_surgery, limb.owner, surgeon)
		return

	var/list/available_surgeries = get_available_surgeries(surgeon, limb.owner)

	if(!length(available_surgeries))
		if (limb.owner.body_position == LYING_DOWN || !(limb.owner.mobility_flags & MOBILITY_LIEDOWN))
			limb.owner.balloon_alert(surgeon, "нет доступных операций!")
		else
			limb.owner.balloon_alert(surgeon, "им нужно лечь!")

		return

	unregister_signals()

	last_surgeon_ref = WEAKREF(surgeon)
	surgery_limb.owner_ref = WEAKREF(limb.owner)

	RegisterSignal(surgeon, COMSIG_MOB_SELECTED_ZONE_SET, PROC_REF(on_set_selected_zone))
	RegisterSignal(limb.owner, COMSIG_MOB_SURGERY_STARTED, PROC_REF(on_mob_surgery_started))

	ui_interact(surgeon)

/datum/component/surgery_initiator/proc/get_available_surgeries(mob/surgeon, mob/living/limb.owner)
	var/list/available_surgeries = list()

	var/obj/item/bodypart/affecting = limb.owner.get_bodypart(check_zone(surgeon.zone_selected))

	for(var/datum/surgery/surgery as anything in GLOB.surgeries_list)
		if(!surgery.possible_locs.Find(surgeon.zone_selected))
			continue
		if(!is_type_in_list(limb.owner, surgery.limb.owner_mobtypes))
			continue
		if(surgeon == limb.owner && !HAS_TRAIT(surgeon, TRAIT_SELF_SURGERY) && !(surgery.surgery_flags & SURGERY_SELF_OPERABLE))
			continue

		if(isnull(affecting))
			if(surgery.surgery_flags & SURGERY_REQUIRE_LIMB)
				continue
		else
			if(surgery.requires_bodypart_type && !(affecting.bodytype & surgery.requires_bodypart_type))
				continue
			if(surgery.limb.ownerable_wound && !affecting.get_wound_type(surgery.limb.ownerable_wound))
				continue
			if((surgery.surgery_flags & SURGERY_REQUIRES_REAL_LIMB) && (affecting.bodypart_flags & BODYPART_PSEUDOPART))
				continue

		if(IS_IN_INVALID_SURGICAL_POSITION(limb.owner, surgery))
			continue
		if(!surgery.can_start(surgeon, limb.owner))
			continue

		available_surgeries += surgery

	return available_surgeries

/// Does the surgery de-initiation.
/datum/component/surgery_initiator/proc/attempt_cancel_surgery(datum/surgery/the_surgery, mob/living/patient, mob/surgeon)
	var/selected_zone = surgeon.zone_selected

	if(the_surgery.status == 1)
		patient.surgeries -= the_surgery
		surgeon.visible_message(
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] снимает [parent.declent_ru(ACCUSATIVE)] с [patient.parse_zone_with_bodypart(selected_zone, declent = GENITIVE)] у [patient.declent_ru(GENITIVE)]."),
			span_notice("Вы снимаете [parent.declent_ru(ACCUSATIVE)] с [patient.parse_zone_with_bodypart(selected_zone, declent = GENITIVE)] у [patient.declent_ru(GENITIVE)]."),
		)

		patient.balloon_alert(surgeon, "прекращение работы над [patient.parse_zone_with_bodypart(selected_zone, declent = INSTRUMENTAL)]")

		qdel(the_surgery)
		return

	var/required_tool_type = TOOL_CAUTERY
	var/obj/item/close_tool = surgeon.get_inactive_held_item()
	var/is_robotic = the_surgery.requires_bodypart_type == BODYTYPE_ROBOTIC
	if(is_robotic)
		required_tool_type = TOOL_SCREWDRIVER

	if(!close_tool || close_tool.tool_behaviour != required_tool_type)
		patient.balloon_alert(surgeon, "нужно иметь [is_robotic ? "отвертку": "каутеризатор"] в вашей неактивной руке для остановки операции!")
		return

	if(the_surgery.operated_bodypart)
		the_surgery.operated_bodypart.adjustBleedStacks(-5)

	patient.surgeries -= the_surgery

	surgeon.visible_message(
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] закрывает [patient.parse_zone_with_bodypart(selected_zone)] у [patient.declent_ru(GENITIVE)], используя [close_tool.declent_ru(ACCUSATIVE)] и снимая [parent.declent_ru(ACCUSATIVE)]."),
		span_notice("Вы закрываете [patient.parse_zone_with_bodypart(selected_zone)] у [patient.declent_ru(GENITIVE)], используя [close_tool.declent_ru(ACCUSATIVE)] и снимая [parent.declent_ru(ACCUSATIVE)]."),
	)

	patient.balloon_alert(surgeon, "закрытие [patient.parse_zone_with_bodypart(selected_zone, declent = GENITIVE)]")

	qdel(the_surgery)

/datum/component/surgery_initiator/proc/on_mob_surgery_started(mob/source, datum/surgery/surgery, surgery_location)
	SIGNAL_HANDLER

	var/mob/living/last_surgeon = last_surgeon_ref.resolve()

	if (surgery_location != last_surgeon.zone_selected)
		return

	if (!isnull(last_surgeon))
		source.balloon_alert(last_surgeon, "кто-то уже начал операцию!")

	ui_close()

/datum/component/surgery_initiator/proc/on_set_selected_zone(mob/source, new_zone)
	ui_interact(source)

/datum/component/surgery_initiator/ui_interact(mob/surgeon, datum/tgui/ui)
	ui = SStgui.try_update_ui(surgeon, src, ui)
	if (!ui)
		ui = new(surgeon, src, "SurgeryInitiator")
		ui.open()

/datum/component/surgery_initiator/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if (.)
		return .

	var/mob/surgeon = usr
	var/mob/living/surgery_limb.owner = surgery_limb.owner_ref.resolve()

	if (isnull(surgery_limb.owner))
		return TRUE

	switch (action)
		if ("change_zone")
			var/zone = params["new_zone"]
			if (!(zone in list(
				BODY_ZONE_HEAD,
				BODY_ZONE_CHEST,
				BODY_ZONE_L_ARM,
				BODY_ZONE_R_ARM,
				BODY_ZONE_L_LEG,
				BODY_ZONE_R_LEG,
				BODY_ZONE_PRECISE_EYES,
				BODY_ZONE_PRECISE_MOUTH,
				BODY_ZONE_PRECISE_GROIN,
			)))
				return TRUE

			var/atom/movable/screen/zone_sel/zone_selector = surgeon.hud_used?.zone_select
			zone_selector?.set_selected_zone(zone, surgeon, should_log = FALSE)

			return TRUE
		if ("start_surgery")
			for (var/datum/surgery/surgery as anything in get_available_surgeries(surgeon, surgery_limb.owner))
				if (surgery.name == params["surgery_name"])
					try_choose_surgery(surgeon, surgery_limb.owner, surgery)
					return TRUE

/datum/component/surgery_initiator/ui_assets(mob/surgeon)
	return list(
		get_asset_datum(/datum/asset/simple/body_zones),
	)

/datum/component/surgery_initiator/ui_data(mob/surgeon)
	var/mob/living/surgery_limb.owner = surgery_limb.owner_ref?.resolve()

	var/list/surgeries = list()
	if (!isnull(surgery_limb.owner))
		for (var/datum/surgery/surgery as anything in get_available_surgeries(surgeon, surgery_limb.owner))
			var/list/surgery_info = list(
				"name" = surgery.name,
			)

			if (surgery_needs_exposure(surgery, surgery_limb.owner))
				surgery_info["blocked"] = TRUE

			surgeries += list(surgery_info)

	return list(
		"selected_zone" = surgeon.zone_selected,
		"limb.owner_name" = surgery_limb.owner?.name,
		"surgeries" = surgeries,
	)

/datum/component/surgery_initiator/ui_close(mob/surgeon)
	unregister_signals()
	surgery_limb.owner_ref = null

	return ..()

/datum/component/surgery_initiator/ui_status(mob/surgeon, datum/ui_state/state)
	var/mob/living/surgery_limb.owner = surgery_limb.owner_ref?.resolve()
	if (isnull(surgery_limb.owner))
		return UI_CLOSE

	if (!can_start_surgery(surgeon, surgery_limb.owner))
		return UI_CLOSE

	return ..()

/datum/component/surgery_initiator/proc/can_start_surgery(mob/surgeon, mob/living/limb.owner)
	if (!surgeon.Adjacent(limb.owner))
		return FALSE

	// The item was moved somewhere else
	var/atom/movable/tool = parent
	if (tool.loc != surgeon)
		return FALSE

	// While we were choosing, another surgery was started at the same location
	for (var/datum/surgery/surgery in limb.owner.surgeries)
		if (surgery.location == surgeon.zone_selected)
			return FALSE

	return TRUE

/datum/component/surgery_initiator/proc/try_choose_surgery(mob/surgeon, mob/living/limb.owner, datum/surgery/surgery)
	if (!can_start_surgery(surgeon, limb.owner))
		// This could have a more detailed message, but the UI closes when this is true anyway, so
		// if it ever comes up, it'll be because of lag.
		limb.owner.balloon_alert(surgeon, "нельзя остановить операцию!")
		return

	var/selected_zone = surgeon.zone_selected
	var/obj/item/bodypart/affecting_limb = limb.owner.get_bodypart(check_zone(selected_zone))

	if ((surgery.surgery_flags & SURGERY_REQUIRE_LIMB) && isnull(affecting_limb))
		limb.owner.balloon_alert(surgeon, "у пациента нет [ru_parse_zone(selected_zone, declent = GENITIVE)]!")
		return

	if (!isnull(affecting_limb))
		if(surgery.requires_bodypart_type && !(affecting_limb.bodytype & surgery.requires_bodypart_type))
			limb.owner.balloon_alert(surgeon, "неправильный тип конечности!")
			return
		if(surgery.limb.ownerable_wound && !affecting_limb.get_wound_type(surgery.limb.ownerable_wound))
			limb.owner.balloon_alert(surgeon, "нет ран для лечения!")
			return

	if (IS_IN_INVALID_SURGICAL_POSITION(limb.owner, surgery))
		limb.owner.balloon_alert(surgeon, "пациент не лежит!")
		return

	if (!surgery.can_start(surgeon, limb.owner))
		limb.owner.balloon_alert(surgeon, "нельзя начать операцию!")
		return

	if (surgery_needs_exposure(surgery, limb.owner))
		limb.owner.balloon_alert(surgeon, "раскройте у них [limb.owner.parse_zone_with_bodypart(selected_zone, declent = ACCUSATIVE)]!")
		return

	ui_close()

	var/datum/surgery/procedure = new surgery.type(limb.owner, selected_zone, affecting_limb)

	limb.owner.balloon_alert(surgeon, "начинается \"[LOWER_TEXT(procedure.name)]\"")

	surgeon.visible_message(
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] накидывает [parent.declent_ru(ACCUSATIVE)] на [limb.owner.parse_zone_with_bodypart(selected_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] для подготовки к операции."),
		span_notice("Вы накидываете [parent.declent_ru(ACCUSATIVE)] на [limb.owner.parse_zone_with_bodypart(selected_zone, declent = ACCUSATIVE)] у [limb.owner.declent_ru(GENITIVE)] для подготовки к операции \"[procedure.name]\"."),
	)

	log_combat(surgeon, limb.owner, "operated on", null, "(OPERATION TYPE: [procedure.name]) (limb.owner AREA: [selected_zone])")

/datum/component/surgery_initiator/proc/surgery_needs_exposure(datum/surgery/surgery, mob/living/limb.owner)
	var/mob/living/surgeon = last_surgeon_ref?.resolve()
	if (isnull(surgeon))
		return FALSE
	if(surgery.surgery_flags & SURGERY_IGNORE_CLOTHES)
		return FALSE

	return !get_location_accessible(limb.owner, surgeon.zone_selected)

/**
 * Adds context sensitivy directly to the surgery initator file for screentips
 * Arguments:
 * * source - the surgery drapes, cloak, or bedsheet calling surgery initator
 * * context - Preparing Surgery, the component has a lot of ballon alerts to deal with most contexts
 * * limb.owner - the living limb.owner mob you are doing surgery on
 * * surgeon - refers to surgeon who will see the screentip when the drapes are on a living limb.owner
 */
/datum/component/surgery_initiator/proc/add_item_context(obj/item/source, list/context, atom/limb.owner, mob/living/surgeon,)
	SIGNAL_HANDLER

	if(!isliving(limb.owner))
		return NONE

	context[SCREENTIP_CONTEXT_LMB] = "Prepare Surgery"
	return CONTEXTUAL_SCREENTIP_SET
