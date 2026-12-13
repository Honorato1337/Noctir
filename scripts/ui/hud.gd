extends Control

const I18n = preload("res://scripts/core/i18n.gd")
var weapon_swap: Button
var visual_hud: Control

func _ready() -> void:
	# This rectangle is sized explicitly below to cover expanded aspect ratios.
	%ScreenFlash.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	weapon_swap = Button.new()
	weapon_swap.name = "WeaponSwap"
	weapon_swap.custom_minimum_size = Vector2(250,40)
	weapon_swap.add_theme_font_size_override("font_size",18)
	weapon_swap.pressed.connect(func():
		var game = get_parent().get_parent()
		if game.state == "playing": game.player.switch_weapon())
	add_child(weapon_swap)
	visual_hud = preload("res://scripts/ui/hud_visual.gd").new()
	visual_hud.hud = self
	add_child(visual_hud)

func blocks_combat_action(action: String) -> bool:
	return is_instance_valid(visual_hud) and visual_hud.blocks_action(action)

func update_extraction(game: Node2D) -> void:
	var title := $Cleanup/Box/Title as Label
	var urgent: bool = game.collection_left <= 5
	title.text = I18n.t("EXTRAÇÃO / %02ds" % ceili(game.collection_left))
	title.modulate = Color("ff937e") if urgent else Color.WHITE
	var font_size := 34 if urgent else 28
	if title.get_theme_font_size("font_size") != font_size:
		title.add_theme_font_size_override("font_size", font_size)
	var items: int = game.loot.slots.size() - game.loot.slots.count("")
	if not game.deployables.inventory.is_empty(): items += 1
	%CleanupHint.text = I18n.tf("Em risco • Moedas %d • Itens %d", [game.extraction_cost(), items])
	if %CleanupShopButton.disabled:
		var distance := ceili(game.player.position.distance_to(game.portal))
		%CleanupShopButton.text += "  ·  %d px" % distance

func update_game(game: Node2D) -> void:
	# Keep the authored HUD centered while the world expands to fill the window.
	var view_size := get_viewport_rect().size
	var margin := (view_size-Vector2(1152,720))*0.5
	position = margin
	%ScreenFlash.position = -margin
	%ScreenFlash.size = view_size
	var touch: bool = game.controls.touch_enabled()
	weapon_swap.position = Vector2(610,view_size.y-48)-margin
	weapon_swap.visible = game.state == "playing" and is_instance_valid(game.player) and not touch
	if is_instance_valid(game.player):
		weapon_swap.text = "[%s] %s" % [game.controls.hint("switch_weapon"), I18n.t(game.player.Weapons.DATA[game.player.weapon_id].class)]
		weapon_swap.tooltip_text = ""
	$SlotOne.position = Vector2(872,20)
	$SlotTwo.position = Vector2(944,20)
	$SlotThree.position = Vector2(944,100) if touch else Vector2(1016,20)
	%Timer.position.x = 620
	%Timer.size.x = 80
	%Coins.position.x = 712
	%Coins.size.x = 152
	%Score.position.x = 712
	%Score.size.x = 152
	%Counters.position.x = 360
	%Counters.size.x = 340
	%Contract.position = Vector2(230, 595) if touch else Vector2(208, 626)
	for pair: Array in [["SlotOne", "slot_one"], ["SlotTwo", "slot_two"], ["SlotThree", "slot_three"]]:
		get_node(pair[0] + "/Key").text = game.controls.hint(pair[1])
	%Contract.visible = not game.smoke_mode and game.state == "playing" and not game.contracts.kind.is_empty()
	%Contract.text = game.contracts.status_text(true)
	%Contract.tooltip_text = ""
	visible = game.state in ["playing", "cleared", "exit", "paused", "shop", "ended"] and not (game.state == "paused" and game.paused_from == "station")
	var diff_tag: String = {"easy": I18n.t("FÁCIL").left(3), "medium": I18n.t("MÉDIO").left(3), "hard": I18n.t("DIFÍCIL").left(3)}[game.run_difficulty]
	%Planet.text = I18n.t(game.planet().name) + " %d/%d · %s" % [game.room + 1, game.total_rooms(), diff_tag]
	%Timer.text = I18n.t("TESTE") if game.practice_mode else "%02d:%02d" % [int(game.time_left) / 60, int(game.time_left) % 60]
	%Timer.modulate = Color("ff9d87") if game.time_left < 10 else Color.WHITE
	if game.run_mode == "endless":
		%Planet.text = "%s · %s %d · %s" % [I18n.t("PLUTÃO"), I18n.t("HORDA"), game.survival.wave, I18n.t(game.difficulty().name)]
		%Timer.text = "%02d:%02d" % [int(game.elapsed)/60, int(game.elapsed)%60]
		%Timer.modulate = Color.WHITE
	%Score.text = I18n.t("PONTOS %05d" % game.score)
	%Coins.text = I18n.t("MOEDAS " + ("∞" if game.developer_unlocked else str(game.loot.coins)))
	%SlotOneIcon.texture = game.loot.ICONS.get(game.loot.slots[0], null)
	%SlotTwoIcon.texture = game.loot.ICONS.get(game.loot.slots[1], null)
	%SlotThreeIcon.texture = game.loot.ICONS.get(game.deployables.inventory, null)
	%Message.text = I18n.t(game.message) if game.message_time > 0 and game.state == "playing" else ""
	if visual_hud.boss_banner_timer > 0 and not touch and game.state == "playing":
		if game.message.begins_with("BOSS • ") or game.message.begins_with("MINIBOSS • "):
			%Message.text = ""
		visual_hud.boss_banner.visible = %Message.text.is_empty()
	%Counters.text = I18n.t("%d INIM. (+%d)%s" % [game.enemies.get_child_count(),game.pending," + " + game.survival.upcoming_rank() if game.survival.boss_due else ""]) if game.run_mode == "endless" else I18n.t("%d INIM. (+%d)" % [game.enemies.get_child_count(), game.pending])
	%BossBar.visible = game.state == "playing" and is_instance_valid(game.boss_ref) and not game.boss_ref.is_queued_for_deletion()
	%BossTitle.visible = %BossBar.visible and game.message_time <= 0
	%BossShield.visible = %BossBar.visible and game.boss_ref.shield > 0
	if %BossBar.visible:
		%BossBar.max_value = game.boss_ref.max_health
		%BossBar.value = game.boss_ref.health
		%BossShield.max_value = maxf(1, game.boss_ref.max_shield)
		%BossShield.value = game.boss_ref.shield
		var rank_txt := I18n.t("BOSS" if game.boss_ref.superboss else "MINIBOSS")
		var shield_or_phase := (I18n.t("Escudo").to_upper() + " %d" % ceili(game.boss_ref.shield)) if game.boss_ref.shield > 0 else (I18n.t("FASE") + " %d" % game.boss_ref.super_phase)
		%BossTitle.text = "%s • %s • %s" % [rank_txt, game.boss_ref.display_name(), shield_or_phase]
	%Cleanup.visible = game.state == "cleared"
	%Cleanup.position = Vector2(296,164) if touch else Vector2(296,446)
	%CleanupShopButton.disabled = game.state != "cleared" or game.player.position.distance_to(game.portal) >= game.EXTRACTION_RANGE
	%CleanupShopButton.text = (I18n.t("EMBARCAR") if touch else I18n.t("[%s] EMBARCAR" % game.controls.hint("interact"))) if not %CleanupShopButton.disabled else I18n.t("SIGA A SETA ATÉ O " + game.extraction_name())
	if %Cleanup.visible:
		update_extraction(game)
	if %Cleanup.visible and game.loot.nearby_drop() >= 0:
		%CleanupHint.text += "\n[%s / %s] %s" % ["1" if touch else game.controls.hint("slot_one"), "2" if touch else game.controls.hint("slot_two"), I18n.t("ESCOLHER SLOT DO ITEM")]
	elif %Cleanup.visible and game.loot.nearby_drop(true) >= 0:
		%CleanupHint.text += "\n[%s] %s" % [("3" if touch else game.controls.hint("slot_three")), I18n.t("TROCAR EQUIPAMENTO")]
	%Extract.visible = game.state == "exit"
	%Extract.position = Vector2(296, 164) if touch else Vector2(296, 508)
	if %Extract.visible:
		var near_rover: bool = game.player.position.distance_to(game.portal) < game.EXTRACTION_RANGE
		%ExtractHeader.text = I18n.t(game.extraction_name() + " PRONTO / EMBARQUE") if near_rover else I18n.t("EXTRAÇÃO DISPONÍVEL")
		var touch_hint := I18n.t("TOQUE EM IR" if game.extraction_vehicle() == "rocket" else "TOQUE EM ROVER")
		%ExtractHint.text = I18n.t("%s / PRÓXIMO DESTINO" % (touch_hint if touch else "[%s] EMBARCAR" % game.controls.hint("interact"))) if near_rover else I18n.t("SIGA A SETA ATÉ O " + game.extraction_name())
	if game.experimental_mode and is_instance_valid(game.expedition):
		%MiniTutorial.visible = not touch and game.state == "playing" and game.elapsed < 12.0
		$MiniTutorial/Instructions.text = "[%s %s %s %s] %s · %s · [%s] Dash · [%s] %s · [%s] %s · [%s] Dungeon" % [game.controls.key_text("up"), game.controls.key_text("left"), game.controls.key_text("down"), game.controls.key_text("right"), I18n.t("MOVER").capitalize(), I18n.t("Atirar / mouse"), game.controls.hint("dash"), game.controls.hint("rewind"), I18n.t("Eco"), game.controls.hint("radio"), I18n.t("RÁDIO").capitalize(), game.controls.hint("interact")]
	else:
		%MiniTutorial.visible = game.room == 0 and game.state == "playing" and game.elapsed < 12.0 and not touch
		$MiniTutorial/Instructions.text = game.controls.tutorial()
	var hurt_fx: float = game.fx.hurt_flash if is_instance_valid(game.fx) else 0.0
	%ScreenFlash.visible = not game.preferences.access.reduce_flashes and ((game.state == "playing" and (game.flash > 0 or hurt_fx > 0)) or game.state == "cleared")
	if game.state == "cleared":
		%ScreenFlash.color = Color(1,0.08,0.12,game.extraction_pulse())
	elif hurt_fx > 0.0:
		%ScreenFlash.color = Color(0.95, 0.14, 0.18, minf(hurt_fx * 0.48, 0.34))
	else:
		%ScreenFlash.color = Color(0.3, 0.9, 0.9, minf(game.flash * 0.4, 0.25))
	%Chances.visible = game.state in ["playing", "cleared", "exit", "paused"]
	%Chances.text = I18n.t("RUN / %d CHANCES" % game.run_chances_left)
	%BerserkCard.position = Vector2(24,view_size.y-(124 if %MiniTutorial.visible else 88))-margin
	%EchoCard.position = Vector2(104,view_size.y-(124 if %MiniTutorial.visible else 88))-margin
	%Echo.position = %EchoCard.position + Vector2(-8,64)
	%Echo.size = Vector2(80,24)
	%Echo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	%Echo.text = I18n.t("ECO")
	%EchoCard.visible = game.state in ["playing", "paused"] and not touch
	%Echo.visible = %EchoCard.visible
	%BerserkCard.visible = game.state in ["playing", "paused"] and game.can_use_berserk() and not touch
	%DashCard.visible = game.state in ["playing", "cleared", "exit", "paused"] and not touch
	if is_instance_valid(game.player):
		%Echo.modulate = Color.WHITE
		var berserk_active: bool = game.player.berserk_time > 0
		var berserk_wait: bool = game.berserk_cd > 0 if game.run_mode == "endless" else game.berserk_used
		%BerserkStatus.text = "%ds" % ceili(game.player.berserk_time) if berserk_active else ("%ds" % ceili(game.berserk_cd) if game.run_mode == "endless" and berserk_wait else ("—" if berserk_wait else ""))
		$BerserkCard/Key.text = game.controls.hint("berserk")
		$BerserkCard/BerserkIcon.modulate = Color(1,1,1,0.35) if berserk_wait and not berserk_active else Color.WHITE
		%BerserkCard.tooltip_text = ""
		var remaining: float = maxf(0, game.player.dash_cd)
		%DashStatus.text = I18n.t("[%s] DASH PRONTO" % game.controls.hint("dash")) if remaining <= 0 else "[%s] DASH %.1fs" % [game.controls.hint("dash"), remaining]
		%DashStatus.modulate = Color("71e4c5") if remaining <= 0 else Color("b6c4d6")
		%DashCooldown.value = 1.0 - clampf(remaining / game.player.dash_recharge, 0, 1)
		%Health.active = game.state == "playing"
		%Health.set_health(game.player.health, game.player.max_health)
		var echo_ready: bool = game.echo_cd <= 0 if game.run_mode == "endless" else game.player.rewind_ready
		%EchoStatus.text = "" if echo_ready else ("%ds" % ceili(game.echo_cd) if game.run_mode == "endless" else I18n.t("USADO"))
		if not game.player.echo_frames.is_empty():
			%EchoStatus.text = I18n.t("ATIVO")
		%Echo.text = I18n.t("ECO") if %EchoStatus.text.is_empty() else I18n.t("ECO") + " " + %EchoStatus.text
		$EchoCard/Key.text = game.controls.hint("rewind")
		$EchoCard/EchoIcon.modulate = Color.WHITE if echo_ready else Color(1,1,1,0.25)
		%EchoCard.set_charge(1.0 if echo_ready else (1.0-game.echo_cd/game.ENDLESS_ECHO_COOLDOWN if game.run_mode == "endless" else 0.0))
	if game.experimental_mode and is_instance_valid(game.expedition):
		%Planet.text = I18n.t("MARTE / EXPERIMENTAL")
		%Timer.text = "%02d:%02d" % [int(game.elapsed)/60,int(game.elapsed)%60]
		%Timer.modulate = Color.WHITE
		%Contract.visible = game.state == "playing"
		%Contract.text = game.expedition.objective()
	visual_hud.update_game(game)
