extends RefCounted
class_name OnlineWorldRules

# Regras-base do mundo persistente de CHOSEN HEROES.
# Este arquivo define limites e regras de domínio; não cria servidores online sozinho.

const INITIAL_KINGDOMS := 7
const OVERLORD_SEAT := 8
const SOLDIERS_PER_KINGDOM := 4000
const SOLDIERS_PER_RANK := 1000
const RANKS := ["NEGRO", "BRONZE", "PRATA", "OURO"]
const PROMOTION_BATCH_SIZE := 250
const NEW_KINGDOM_FOUNDING_PARTY := 1000 # 1 fundador + 999 soldados
const CHALLENGE_RESPONSE_HOURS := 12
const SOLO_TEST_HUMAN_HEROES := 1
const SOLO_TEST_AI_ALLIES := 4
const SOLO_TEST_TOTAL_INVADERS := INITIAL_KINGDOMS * SOLDIERS_PER_KINGDOM
const STARTING_INVADER_RANK := "NEGRO"
const STARTING_INVADER_HAS_SUPERPOWERS := false
const PHILOSOPHER_STONE_IS_RARE := true
const INVADER_STARTING_WEAPON_CATEGORIES := ["espada", "machado", "lança", "faca", "corrente"]

const DUEL_RULES_ACCEPTED := {
	"superpowers_enabled": false,
	"allowed_attacks": ["socos", "chutes", "esquiva", "defesa", "espada_normal"],
}
const DUEL_RULES_UNANSWERED := {
	"superpowers_enabled_for_challenger": true,
	"superpowers_enabled_for_defender": false,
	"absence_result": "jogador_presente_vence",
	"loser_rank": "NEGRO",
}

static func kingdom_capacity_is_valid(rank_counts: Dictionary) -> bool:
	var total := 0
	for rank in RANKS:
		var count := int(rank_counts.get(rank, 0))
		if count < 0 or count > SOLDIERS_PER_RANK:
			return false
		total += count
	return total <= SOLDIERS_PER_KINGDOM

static func promotion_count(previous_rank_count: int) -> int:
	if previous_rank_count < PROMOTION_BATCH_SIZE:
		return 0
	return floori(float(previous_rank_count) / float(PROMOTION_BATCH_SIZE))

static func next_rank(rank: String) -> String:
	var index := RANKS.find(rank)
	if index < 0 or index >= RANKS.size() - 1:
		return ""
	return RANKS[index + 1]

static func solo_test_army_count() -> int:
	return SOLO_TEST_TOTAL_INVADERS

static func solo_test_ai_ally_count() -> int:
	return SOLO_TEST_AI_ALLIES

static func new_invader_profile() -> Dictionary:
	return {
		"rank": STARTING_INVADER_RANK,
		"has_superpowers": STARTING_INVADER_HAS_SUPERPOWERS,
		"has_personal_armor": false,
		"objective": "Alcancar a patente BRONZE",
		"philosopher_stones": 0,
		"weapons": [],
	}

static func challenge_deadline_hours() -> int:
	return CHALLENGE_RESPONSE_HOURS

static func founding_party_is_valid(founder_count: int, soldier_count: int) -> bool:
	return founder_count == 1 and soldier_count == NEW_KINGDOM_FOUNDING_PARTY - 1
