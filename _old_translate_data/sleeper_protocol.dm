//MODULAR_TODO: TRANSFER TRANSLATE
/obj/item/disk/surgery/sleeper_protocol
	name = "Suspicious Surgery Disk"
	desc = "На диске содержатся инструкции о том, как превратить кого-либо в спящего агента Синдиката."
	surgeries = list(
		/datum/surgery/advanced/brainwashing_sleeper,
		/datum/surgery/advanced/brainwashing_sleeper/mechanic,
		)

/datum/surgery/advanced/brainwashing_sleeper
	name = "Sleeper Agent Surgery"
	desc = "Хирургическая процедура, которая имплантирует протокол спящего агента в мозг пациента и делает его абсолютным приоритетом. Протокол можно очистить с помощью импланта защиты разума."
	requires_bodypart_type = NONE
	possible_locs = list(BODY_ZONE_HEAD)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/saw,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/brainwash/sleeper_agent,
		/datum/surgery_step/close,
	)

/datum/surgery/advanced/brainwashing_sleeper/mechanic
	name = "Sleeper Agent Reprogramming"
	desc = "Программное обеспечение, которое напрямую имплантирует протокол спящего агента в операционную систему роботизированного пациента и делает его абсолютным приоритетом. Протокол можно очистить с помощью импланта защиты разума."
	requires_bodypart_type = BODYTYPE_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/brainwash/sleeper_agent/mechanic,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close,
	)

/datum/surgery/advanced/brainwashing_sleeper/can_start(mob/surgeon, mob/living/carbon/limb.owner)
	. = ..()
	if(!.)
		return FALSE
	var/obj/item/organ/brain/limb.owner_brain = limb.owner.get_organ_slot(ORGAN_SLOT_BRAIN)
	if(!limb.owner_brain)
		return FALSE
	return TRUE

/datum/surgery_step/brainwash/sleeper_agent
	time = 25 SECONDS
	var/static/list/possible_objectives = list(
		"Ты любишь Синдикат.",
		"Недоверяй Nanotrasen.",
		"Капитан - ящер.",
		"Nanotrasen не существует.",
		"Они подложили что-то в твою еду, чтобы ты забыл.",
		"Ты единственный реальный член экипажа на этой станции.",
		"На станции было бы намного лучше, если бы больше людей кричало, кто-то должен с этим что-то сделать.",
		"Люди, ответственные здесь, имеют только злые намерения в отношении команды.",
		"Помочь экипажу? Что они вообще для тебя сделали?",
		"Ваша сумка кажется легче? Могу поспорить, что те ребята из службы безопасности что-то оттуда украли. Иди и верни это!",
		"Командование некомпетентно, кто-то, обладающий РЕАЛЬНОЙ властью, должен взять на себя управление здесь.",
		"Киборги и искусственный интеллект преследуют вас. Что они планируют?",
	)

/datum/surgery_step/brainwash/sleeper_agent/mechanic
	name = "перепрограммирование (мультитул)"
	implements = list(
		TOOL_MULTITOOL = 85,
		TOOL_HEMOSTAT = 50,
		TOOL_WIRECUTTER = 50,
		/obj/item/stack/package_wrap = 35,
		/obj/item/stack/cable_coil = 15)
	preop_sound = 'sound/items/handling/surgery/hemostat1.ogg'
	success_sound = 'sound/items/handling/surgery/hemostat1.ogg'

/datum/surgery_step/brainwash/sleeper_agent/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	objective = pick(possible_objectives)
	display_results(
		surgeon,
		limb.owner,
		span_notice("Вы начинаете промывать мозги [limb.owner]..."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает исправлять мозги [limb.owner.declent_ru(GENITIVE)]."),
		span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] начинает делать операцию на мозге [limb.owner.declent_ru(GENITIVE)]."),
	)
	display_pain(limb.owner, "Голова раскалывается от невообразимой боли!") // Same message as other brain surgeries

/datum/surgery_step/brainwash/sleeper_agent/success(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(limb.owner.stat == DEAD)
		to_chat(surgeon, span_warning("Пациент должен быть жив, чтобы провести эту операцию!"))
		return FALSE
	. = ..()
	if(!.)
		return
	limb.owner.gain_trauma(new /datum/brain_trauma/mild/phobia/conspiracies(), TRAUMA_RESILIENCE_LOBOTOMY)
