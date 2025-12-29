//MODULAR_TODO: TRANSFER TRANSLATE
/////BONE FIXING SURGERIES//////

///// Repair Hairline Fracture (Severe)
/datum/surgery/repair_bone_hairline
	name = "Сращивание перелома (трещины) кости"
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_REQUIRE_LIMB | SURGERY_REQUIRES_REAL_LIMB
	limb.ownerable_wound = /datum/wound/blunt/bone/severe
	possible_locs = list(
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG,
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
	)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/repair_bone_hairline,
		/datum/surgery_step/close,
	)

///// Repair Compound Fracture (Critical)
/datum/surgery/repair_bone_compound
	name = "Сращивание открытого перелома кости"
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_REQUIRE_LIMB | SURGERY_REQUIRES_REAL_LIMB
	limb.ownerable_wound = /datum/wound/blunt/bone/critical
	possible_locs = list(
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG,
		BODY_ZONE_CHEST,
		BODY_ZONE_HEAD,
	)
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/retract_skin,
		/datum/surgery_step/clamp_bleeders,
		/datum/surgery_step/reset_compound_fracture,
		/datum/surgery_step/repair_bone_compound,
		/datum/surgery_step/close,
	)

//SURGERY STEPS

///// Repair Hairline Fracture (Severe)
/datum/surgery_step/repair_bone_hairline
	name = "Устраните закрытый перелом кости (костоправ/костный гель/хирургическая лента)"
	implements = list(
		TOOL_BONESET = 100,
		/obj/item/stack/medical/bone_gel = 100,
		/obj/item/stack/sticky_tape/surgical = 100,
		/obj/item/stack/sticky_tape/super = 50,
		/obj/item/stack/sticky_tape = 30)
	time = 4 SECONDS

/datum/surgery_step/repair_bone_hairline/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(surgery.operated_wound)

	else
		surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] ищет у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]."), span_notice("Вы ищете у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]..."))

/datum/surgery_step/repair_bone_hairline/success(mob/living/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(surgery.operated_wound)
		if(isstack(tool))
			var/obj/item/stack/used_stack = tool
			used_stack.use(1)

		log_combat(surgeon, limb.owner, "repaired a hairline fracture in", addition="COMBAT_MODE: [uppertext(surgeon.combat_mode)]")
		qdel(surgery.operated_wound)
	else
		to_chat(surgeon, span_warning("У [limb.owner.declent_ru(GENITIVE)] нет в [limb.owner.ru_p_theirs()] [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] перелома!"))
	return ..()

/datum/surgery_step/repair_bone_hairline/failure(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, fail_prob = 0)
	..()
	if(isstack(tool))
		var/obj/item/stack/used_stack = tool
		used_stack.use(1)



///// Reset Compound Fracture (Crticial)
/datum/surgery_step/reset_compound_fracture
	name = "восстановите кость (костоправ)"
	implements = list(
		TOOL_BONESET = 100,
		/obj/item/stack/sticky_tape/surgical = 60,
		/obj/item/stack/sticky_tape/super = 40,
		/obj/item/stack/sticky_tape = 20)
	time = 4 SECONDS

/datum/surgery_step/reset_compound_fracture/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(surgery.operated_wound)
			else
		surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] ищет у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]."), span_notice("Вы ищете у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]..."))

/datum/surgery_step/reset_compound_fracture/success(mob/living/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(surgery.operated_wound)
		if(isstack(tool))
			var/obj/item/stack/used_stack = tool
			used_stack.use(1)

		log_combat(surgeon, limb.owner, "reset a compound fracture in", addition="COMBAT MODE: [uppertext(surgeon.combat_mode)]")
	else
		to_chat(surgeon, span_warning("У [limb.owner.declent_ru(GENITIVE)] нет в [limb.owner.ru_p_theirs()] [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] открытого перелома!"))
	return ..()

/datum/surgery_step/reset_compound_fracture/failure(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, fail_prob = 0)
	..()
	if(isstack(tool))
		var/obj/item/stack/used_stack = tool
		used_stack.use(1)

#define IMPLEMENTS_THAT_FIX_BONES list( \
	/obj/item/stack/medical/bone_gel = 100, \
	/obj/item/stack/sticky_tape/surgical = 100, \
	/obj/item/stack/sticky_tape/super = 50, \
	/obj/item/stack/sticky_tape = 30, \
)


///// Repair Compound Fracture (Crticial)
/datum/surgery_step/repair_bone_compound
	name = "Устраните открытый перелом кости (костный гель/хирургическая лента)"
	implements = IMPLEMENTS_THAT_FIX_BONES
	time = 4 SECONDS

/datum/surgery_step/repair_bone_compound/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	if(surgery.operated_wound)
		else
		surgeon.visible_message(span_notice("[capitalize(surgeon.declent_ru(NOMINATIVE))] ищет у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]."), span_notice("Вы ищете у [limb.owner.declent_ru(GENITIVE)] в [limb.owner.parse_zone_with_bodypart(surgeon.zone_selected, declent = PREPOSITIONAL)]..."))

/datum/surgery_step/repair_bone_compound/success(mob/living/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	if(surgery.operated_wound)
		if(isstack(tool))
			var/obj/item/stack/used_stack = tool
			used_stack.use(1)

		log_combat(surgeon, limb.owner, "repaired a compound fracture in", addition="COMBAT_MODE: [uppertext(surgeon.combat_mode)]")
		qdel(surgery.operated_wound)
	else
		to_chat(surgeon, span_warning("У [limb.owner.declent_ru(GENITIVE)] нет в [limb.owner.ru_p_theirs()] [limb.owner.parse_zone_with_bodypart(limb.owner_zone, declent = PREPOSITIONAL)] открытого перелома!"))
	return ..()

/datum/surgery_step/repair_bone_compound/failure(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, fail_prob = 0)
	..()
	if(isstack(tool))
		var/obj/item/stack/used_stack = tool
		used_stack.use(1)

/// Surgery to repair cranial fissures
/datum/surgery/cranial_reconstruction
	name = "Восстановление черепа"
	surgery_flags = SURGERY_REQUIRE_RESTING | SURGERY_REQUIRE_LIMB | SURGERY_REQUIRES_REAL_LIMB
	limb.ownerable_wound = /datum/wound/cranial_fissure
	possible_locs = list(
		BODY_ZONE_HEAD,
	)
	steps = list(
		/datum/surgery_step/clamp_bleeders/discard_skull_debris,
		/datum/surgery_step/repair_skull
	)

/datum/surgery_step/clamp_bleeders/discard_skull_debris/preop(mob/surgeon, mob/living/carbon/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)


/datum/surgery_step/repair_skull
	name = "восстановите череп (костный гель/хирургическая лента)"
	implements = IMPLEMENTS_THAT_FIX_BONES
	time = 4 SECONDS

/datum/surgery_step/repair_skull/preop(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery)
	ASSERT(surgery.operated_wound, "Восстановление черепа без ран")



/datum/surgery_step/repair_skull/success(mob/surgeon, mob/living/limb.owner, limb.owner_zone, obj/item/tool, datum/surgery/surgery, default_display_results)
	if (isnull(surgery.operated_wound))
		to_chat(surgeon, span_warning("Череп [limb.owner.declent_ru(GENITIVE)] в порядке!"))
		return ..()


	if (isstack(tool))
		var/obj/item/stack/used_stack = tool
		used_stack.use(1)



	qdel(surgery.operated_wound)

	return ..()

#undef IMPLEMENTS_THAT_FIX_BONES
