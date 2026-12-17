extends SceneTree

const BootIntroScript := preload("res://scripts/ui/boot_intro.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok:
		failures += 1

func run() -> void:
	create_timer(60).timeout.connect(func(): push_error("TIMEOUT"); quit(1))
	var readable := preload("res://fonts/interface_readable.tres") as FontVariation

	# 1. Boot symbol + Photosensitivity warning flow (2 fases, apenas Português)
	var sym_tex := load("res://assets/branding/boot_symbol.png") as Texture2D
	check(sym_tex != null and sym_tex.get_size().x >= 256, "boot_symbol.png loads cleanly")
	var sym_img := sym_tex.get_image()
	check(sym_img != null and sym_img.get_pixel(0, 0).a < 0.05, "boot_symbol.png has transparent corner background")
	var intro := BootIntroScript.new()
	root.add_child(intro)
	check(intro.phase == 0 and intro.symbol_wrap.visible and not intro.warning_wrap.visible, "boot intro starts with symbol splash")
	intro.phase_clock = 0.4
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	intro._input(key)
	check(intro.phase == 1 and intro.warning_wrap.visible and "FOTOSSENSIBILIDADE" in intro.warning_title.text, "input advances boot intro directly to Portuguese photosensitivity warning")
	check(intro.warning_title.get_theme_font("font") == readable and intro.lang_title.get_theme_font("font") == readable, "boot headings inherit Pixelify Sans")
	intro._input(key)
	check(intro.closing, "skip input on photosensitivity warning starts fade out cleanly")
	intro.queue_free()
	await process_frame

	# 2. Pixel fonts & high-contrast theme outlines
	var title_font := preload("res://fonts/interface_title.tres") as FontVariation
	var theme := preload("res://ui_theme.tres") as Theme
	check(readable != null and readable.base_font.resource_path.ends_with("PixelifySans.ttf"), "interface_readable uses Pixelify Sans")
	check(readable.base_font.has_char(0x00E7) and readable.base_font.has_char(0x00F1), "Pixelify Sans covers ç and ñ directly")
	check(title_font != null and title_font.base_font.resource_path.ends_with("PixelifySans.ttf"), "interface_title uses Pixelify Sans")
	check(title_font.has_char(0x00C3) and title_font.has_char(0x00D1), "title font supports Portuguese and Spanish accents with Pixelify Sans")
	check(theme.default_font == readable and title_font.base_font == readable.base_font, "menus and titles share the bundled Pixelify Sans face")
	check(readable.opentype_features.get(&"liga") == 0 and title_font.opentype_features.get(&"liga") == 0, "fi and fl remain separate letters")
	check(theme.default_font_size >= 24 and theme.get_constant("outline_size", "Label") >= 2, "ui_theme enforces enlarged font size and crisp outlines")

	# 3. Large [E] extraction banner + expanded loot pickup range + particle pool
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	var menu_title := game.panel.find_child("Title", true, false) as Label
	check(menu_title.get_theme_font("font") == title_font, "the One More Orbit title uses the Pixelify Sans title font")
	game.start_run()
	game.player.set_physics_process(false)
	game.state = "cleared"
	game.player.position = game.portal
	var hud = game.get_node("UI/HUD")
	hud.update_game(game)
	var visual = hud.visual_hud
	check(visual.extract_banner.visible and "[E]" in visual.extract_label.text, "HUD displays large [E] extraction banner when cleared")
	check(visual.extract_label.get_theme_font("font") == readable, "long extraction prompts inherit the interface font")
	check(visual.boss_banner_title.get_theme_font("font") == readable, "boss headings inherit Pixelify Sans")
	game.get_node("ExtractionRover")._process(0.05)

	# Non-currency consumable pulls from 75px away, currency pulls from 135px away
	game.state = "playing"
	game.loot.drops.clear()
	game.loot.slots.assign(["", ""])
	game.player.pickup_bonus = 0.0
	game.loot.drop_item(game.player.position + Vector2(75, 0), "medkit")
	game.loot._physics_process(0.05)
	check(game.loot.drops.size() == 1 and game.loot.drops[0].pos.distance_to(game.player.position) < 70.0, "consumable drops magnetize toward player from 75px")
	game.loot.drops.clear()
	game.loot.drops.append({"pos": game.player.position + Vector2(135, 0), "type": "coin", "value": 1, "age": 0.0})
	game.loot._physics_process(0.05)
	check(game.loot.drops.size() == 1 and game.loot.drops[0].pos.distance_to(game.player.position) < 130.0, "coins magnetize toward player from 135px")

	# Particle dictionary recycling & adaptive quality trim
	var cam := game.get_node("Camera2D") as Camera2D
	cam.position = game.player.position
	cam.reset_smoothing()
	cam.force_update_scroll()
	await process_frame
	game.fx.particles.clear()
	game.fx._particle_pool.clear()
	game.fx.emission_frame = -1
	game.fx.sparks(game.player.position, Color.WHITE, 40)
	var spawned: int = game.fx.particles.size()
	check(spawned > 0, "CombatFX spawns active particles within budget (%d)" % spawned)
	game.fx.set_process(false)
	game.fx._process(0.8)
	check(game.fx.particles.is_empty() and game.fx._particle_pool.size() == spawned, "expired particles recycle into object pool without GC churn")
	game.fx.emission_frame = -1
	game.fx.sparks(game.player.position, Color.WHITE, 40)
	check(game.fx._particle_pool.size() < spawned, "subsequent bursts reuse pooled particle dictionaries")

	game.queue_free()
	await process_frame
	print("VERIFY UX BOOT PERF RESULT: %d failures" % failures)
	quit(1 if failures else 0)
