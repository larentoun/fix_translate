//MODULAR_TODO: TRANSFER TRANSLATE
/obj/item/disk/surgery/brainwashing
	name = "Диск для операции по промыванию мозгов"
	desc = "Диск содержит инструкции о том, как запечатлеть приказ в мозгу, что делает его основной задачей пациента."
	surgeries = list(
		/datum/surgery/advanced/brainwashing,
		/datum/surgery/advanced/brainwashing/mechanic,
	)

/datum/surgery/advanced/brainwashing
	name = "Промывание мозгов"
	desc = "Хирургическая процедура, которая непосредственно внедряет директиву в мозг пациента, делая её абсолютно приоритетной. Её можно удалить с помощью импланта защиты разума."
	surgery_flags = SURGERY_MORBID_CURIOSITY
	possible_locs = list(BODY_ZONE_HEAD)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/brainwash,
		/datum/surgery_step/close,
	)

/datum/surgery/advanced/brainwashing/mechanic
	name = "Перепрограммирование"
	desc = "Вредоносное ПО, которое напрямую внедряет директиву в операционную систему робота-пациента, делая её абсолютным приоритетом. Его можно удалить с помощью импланта защиты разума."
	requires_bodypart_type = BODYTYPE_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/brainwash/mechanic,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/advanced/brainwashing/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	if(!..())
		return FALSE
	var/obj/item/organ/brain/limb.owner_brain = limb.owner.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(!limb.owner_brain)
		return FALSE
	return TRUE

/datum/surgery_step/brainwash
	name = "промывание мозгов (гемостат)"
	implements = list(
		TOOL_HEMOSTAT = 85,
		TOOL_WIRECUTTER = 50,
		/obj/item/stack/package_wrap = 35,
		/obj/item/stack/cable_coil = 15)
	time = 20 SECONDS
	preop_sound = 'sound/items/handling/surgery/hemostat1.ogg'
	success_sound = 'sound/items/handling/surgery/hemostat1.ogg'
	failure_sound = 'sound/items/handling/surgery/organ2.ogg'
	var/objective

/datum/surgery_step/brainwash/mechanic
	name = "перепрограммирование (мультитул)"
	implements = list(
		TOOL_MULTITOOL = 85,
		TOOL_HEMOSTAT = 50,
		TOOL_WIRECUTTER = 50,
		/obj/item/stack/package_wrap = 35,
		/obj/item/stack/cable_coil = 15)
	preop_sound = 'sound/items/taperecorder/tape_flip.ogg'
	success_sound = 'sound/items/taperecorder/taperecorder_close.ogg'

/datum/surgery_step/brainwash/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	objective = tgui_input_text(surgeon, "Выберите цель, которую вы хотите запечатлеть в мозгу жертвы.", "Промывание мозгов", max_length = MAX_MESSAGE_LEN)
	if(!objective)
		return SURGERY_STEP_FAIL
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете промывать мозги [limb.owner.declent_ru(GENITIVE)]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает восстанавливать мозг у [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает проводить операцию на мозге у [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Ваша голова раскалывается от невыразимой боли!") // Same message as other brain surgeries

/datum/surgery_step/brainwash/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(!limb.owner.mind)
		to_chat(surgeon, span_warning("[limb.owner.declent_ru(GENITIVE)] не реагирует на промывание мозгов, как будто [limb.owner.p_they()] лишен разума..."))
		return FALSE
	if(HAS_MIND_TRAIT(limb.owner, TRAIT_UNCONVERTABLE))
		to_chat(surgeon, span_warning("Вы слышите слабое жужжание от устройства внутри мозга [limb.owner.declent_ru(GENITIVE)], и результаты промывание мозгов стираются."))
		return FALSE
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вам удалось промыть мозги [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] успешно восстанавливает мозг у [limb.owner.declent_ru(GENITIVE)]!"),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] завершает операцию на мозге у [limb.owner.declent_ru(GENITIVE)]."),
	)
	to_chat(limb.owner, span_surgeondanger("Новое побуждение заполняет ваш разум... вы чувствуете, что вынуждены подчиняться ему!"))
	brainwash(limb.owner, objective)
	message_admins("[ADMIN_LOOKUPFLW(surgeon)] хирургически промыл мозги [ADMIN_LOOKUPFLW(limb.owner)] с целью '[objective]'.")
	surgeon.log_message("промыл мозги [key_name(limb.owner)] с целью '[objective]', используя операцию по промыванию мозгов.", LOG_ATTACK)
	limb.owner.log_message("был подвергнут промыванию мозгов с целью '[objective]' пользователем [key_name(surgeon)], применив хирургическую операцию по промыванию мозгов.", LOG_VICTIM, log_globally=FALSE)
	surgeon.log_message("хирургически промытые мозги [key_name(limb.owner)] с целью '[objective]'.", LOG_GAME)
	return ..()

/datum/surgery_step/brainwash/failure(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(limb.owner.get_organ_slot(ORGAN_SLOT_BRAIN))
		display_results(
			surgeon,
			limb.owner,
			span_warning("Вы ошибаетесь, повреждая мозговую ткань!"),
			span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] ошибается, нанеся повреждения мозгу!"),
			span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] завершает операцию на мозге у [limb.owner.declent_ru(GENITIVE)]."),
		)
		display_pain(limb.owner, "Голова раскалывается от ужасной боли!")
		limb.owner.adjust_organ_loss(ORGAN_SLOT_BRAIN, 40)
	else
		surgeon.visible_message(span_warning("[capitalize(surgeon.declent_ru(NOMINATIVE))] внезапно замечает, что мозг над которым велась операция, более не здесь."), span_warning("Вы вдруг замечаете, что мозг, над которым вы работали, более не здесь."))
	return FALSE
