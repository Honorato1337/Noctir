extends Node

const I18n = preload("res://scripts/core/i18n.gd")
# One objective and at most one SpaceCoin for the entire run.
const KINDS := ["bosses", "superbosses", "survivor"]
const GOALS := {"bosses": 6, "superbosses": 2, "survivor": 4}
const LABELS := {"bosses": "MINIBOSSES/BOSSES", "superbosses": "DERROTE BOSSES", "survivor": "MINIBOSSES/BOSSES SEM MORRER"}
var game: Node2D
var enabled := true
var kind := ""
var progress := 0
var target := 0
var reward := 1
var completed := false
var expired := false
var previous_kind := ""
var save_pending := false
var retry_clock := 0.0

func goals_for_route() -> Dictionary:
	if not game.station_expedition or game.run_mode == "endless":
		return GOALS.duplicate()
	var rooms: int = game.station_last_room - game.room + 1
	if rooms == 1:
		return {"superbosses": 1}
	return {"bosses": rooms, "superbosses": 1, "survivor": rooms}

func reset_run() -> void:
	kind = ""
	progress = 0
	target = 0
	reward = 1
	completed = false
	expired = false
	save_pending = false
	retry_clock = 0.0
	if enabled:
		var saved: Dictionary = game.progression.mission_progress
		if str(saved.get("kind","")) in KINDS and not saved.get("completed",false) and int(saved.get("target",0)) > 0:
			kind = saved.kind
			progress = mini(int(saved.progress),int(saved.target))
			target = saved.target
			return
		var goals := goals_for_route()
		var choices: Array = goals.keys()
		if choices.size() > 1: choices.erase(previous_kind)
		if not choices.is_empty():
			kind = choices[game.rng.randi_range(0, choices.size() - 1)]
			target = goals[kind]
			previous_kind = kind

func start_room() -> void:
	# Arena transitions preserve the objective, its progress and its paid state.
	pass

func record(event: String) -> void:
	if not enabled or game.practice_mode or game.run_difficulty == "easy" or completed or save_pending or game.run_space_reward > 0 or game.state != "playing" or kind.is_empty():
		return
	if kind == "survivor" and event == "death":
		progress = 0
	elif (kind in ["bosses", "survivor"] and event == "boss") or (kind == "superbosses" and event == "superboss"):
		progress = mini(target, progress + 1)
	else:
		return
	if progress >= target:
		claim_reward()

func claim_reward() -> bool:
	if completed: return true
	if not enabled or game.practice_mode or game.run_difficulty == "easy": return false
	if kind.is_empty() or target <= 0 or progress < target or game.run_space_reward > 0:
		return false
	if game.run_active and is_instance_valid(game.run_rewards) and game.run_rewards.active:
		completed = true
		save_pending = false
		game.run_space_reward += reward
		game.message = "MISSÃO CONCLUÍDA / RECOMPENSA AO FINAL DA RUN"
		game.message_time = 3
		return true
	var paid: int = game.progression.award_space_coins(reward, not game.smoke_mode)
	if paid <= 0:
		if not save_pending:
			game.message = "CONTRATO: recompensa pendente. Não foi possível salvar ou creditar."
			game.message_time = 4.0
		save_pending = true
		retry_clock = 2.0
		return false
	save_pending = false
	completed = true
	game.run_space_reward += paid
	game.fx.floating(game.player.position + Vector2(-80, -45), "+1 SPACECOIN", Color("71e4c5"))
	game.message = "CONTRATO CUMPRIDO / +1 SPACECOIN"
	game.message_time = 3.0
	game.play_sfx("purchase")
	game.refresh_contract_result()
	return true

func _process(delta: float) -> void:
	if not save_pending: return
	retry_clock -= delta
	if retry_clock <= 0: claim_reward()

func unavailable_text() -> String:
	if game.practice_mode: return I18n.t("SEM CONTRATO / MODO TESTE")
	if game.run_difficulty == "easy": return I18n.t("SEM CONTRATO / DIFICULDADE FÁCIL")
	return I18n.t("SEM CONTRATO DISPONÍVEL PARA ESTA EXPEDIÇÃO")

func details_text() -> String:
	if save_pending:
		return status_text() + I18n.t("\nTentando gravar novamente. Verifique o armazenamento.\nNão feche o jogo enquanto o pagamento estiver pendente.")
	return status_text() + I18n.t("\nSofrer dano é permitido. Morrer reinicia apenas a sequência SEM MORRER.\nRecompensa garantida após gravação; não exige vencer a expedição.")

func result_text() -> String:
	if kind.is_empty(): return unavailable_text()
	var unpaid: bool = save_pending or (is_instance_valid(game.run_rewards) and int(game.run_rewards.pending.get("space_coins",0)) > 0)
	var outcome := I18n.t("PAGAMENTO PENDENTE / +0 SPACECOIN" if unpaid else ("CONCLUÍDO / +1 SPACECOIN" if completed else "INCOMPLETO / +0 SPACECOIN"))
	return "%s %s / %d/%d" % [I18n.t("CONTRATO"), outcome, progress, target]

func status_text(compact: bool = false) -> String:
	if kind.is_empty():
		return unavailable_text()
	if save_pending:
		return I18n.t("CONTRATO / %d/%d / PAGAMENTO PENDENTE" % [progress, target])
	if completed:
		if game.run_active: return I18n.t("MISSÃO CUMPRIDA / CRÉDITO NO FIM")
		return I18n.t("CONTRATO CUMPRIDO / +1 SC" if compact else "CONTRATO CUMPRIDO / +1 SPACECOIN / LIMITE DA RUN")
	if compact:
		var label: String = {"bosses":"MINIBOSSES/BOSSES", "superbosses":"BOSS FINAL" if game.station_expedition else "BOSSES", "survivor":"SEM MORRER"}.get(kind, "OBJETIVO")
		return "%s • %s %d/%d / +1 SC" % [I18n.t("CONTRATO"), I18n.t(label), progress, target]
	return "%s • %s %d/%d / +1 SPACECOIN" % [I18n.t("CONTRATO"), I18n.t(LABELS.get(kind, "MINIBOSSES")), progress, target]
