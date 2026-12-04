extends RefCounted

const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const Art = preload("res://scripts/world/destination_art.gd")
const THEME = preload("res://ui_theme.tres")
const Portrait = preload("res://scripts/station/station_robot_portrait.gd")
const Icons = preload("res://scripts/ui/menu_visuals.gd")
const TALES := {
	"talk":[
		"Meu chassi é de carga, mas minha vocação é receber visita. Senta aí: depois de sessenta anos à deriva, ninguém precisa correr o tempo todo.",
		"Eu era o robô de refeitório da Missão Horizonte. Quando a base silenciou, virei dono do balcão. O aluguel é ótimo; a clientela é que preocupa.",
		"Ainda tenho copos marcados com selos das cúpulas de Urano. Guardei todos sem quebrar um único vidro.",
		"Guardei a mesa da tripulação antiga por décadas. Não por tristeza — vai que alguém sobreviveu lá fora e chega atrasado?",
		"Meu manual só tinha três receitas. Aprendi a quarta esperando alguém voltar de Marte, Júpiter e Netuno. Chamei de Última Órbita."
	],
	"rumor":[
		"Marte: os testes biológicos fugiram do controle e viraram praga pura. Usa os pilares como cobertura antes que o enxame feche o caminho.",
		"Júpiter: carne e metal fundidos na tempestade por influência alienígena. Não luta contra tudo de frente: usa o vento e as paredes a seu favor.",
		"Netuno: os arquivos do governo de Urano sobre aquelas feras do gelo nunca foram abertos ao público. Quando o chão congelar, sai no dash.",
		"Nexo: o sinal de lá repete sempre a mesma nota... mas ontem captei um ruído distante diferente no rádio. Por um segundo, pareceu voz humana.",
		"ANDR-É diz que seu traje aguenta impactos que quebrariam qualquer piloto comum. Eu só sirvo o copo e agradeço por você voltar."
	],
	"toast":[
		"Um brinde a quem volta. Sessenta anos de silêncio e ainda estamos aqui — sem pressa, lá fora já tem relógio demais.",
		"Espuma sintética, copo limpo e companhia. Entre Urano e o Nexo, isso já conta como milagre de engenharia.",
		"Bati três vezes no balcão. Superstição? Não, sensor de pressão velho. Mas se ainda houver gente viva na Terra, que chegue até lá."
	]
}
const ANDRE_LINES := [
	"Traje da Missão Horizonte. Peças antigas, mas a sua resistência continua fora de qualquer curva normal.",
	"Sessenta anos de ferrugem orbital não apagam um bom chassi. Traga minério e mantenha o aço firme.",
	"A solda aguenta Marte, Júpiter e o gelo de Netuno. O resto depende do piloto dentro do capacete."
]

static func label(box: Node, text: String, size: int = 22, color: Color = Color("d5dce5")) -> Label:
	var node := Label.new()
	node.text = text
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.add_theme_font_size_override("font_size",size)
	node.add_theme_color_override("font_color",color)
	box.add_child(node)
	return node

static func button(box: Node, text: String, callback: Callable, name: String = "") -> Button:
	var node := Button.new()
	if not name.is_empty(): node.name = name
	node.text = text
	node.custom_minimum_size.y = 44
	node.add_theme_font_size_override("font_size",20)
	var symbol := str(Icons.ACTION_ICONS.get(name,""))
	if not symbol.is_empty(): Icons.decorate(node,symbol)
	node.pressed.connect(callback)
	box.add_child(node)
	return node

static func screen(game: Node2D, state: String, title: String, subtitle: String, back: Callable) -> VBoxContainer:
	game.close_panel()
	game.state = state
	var root := Control.new()
	root.theme = THEME
	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game.get_node("UI/ScreenHost").add_child(root)
	game.panel = root
	var shade := ColorRect.new()
	shade.color = Color("0a101b")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right"]: margin.add_theme_constant_override("margin_"+edge,36)
	for edge in ["top","bottom"]: margin.add_theme_constant_override("margin_"+edge,18)
	root.add_child(margin)
	var box := card(margin,Color("8bd7ca"))
	box.add_theme_constant_override("separation",10)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",12)
	box.add_child(header)
	label(header,title,28,Color("8bd7ca"))
	var wallet := label(header,"%s COINS  /  %s SC" % [game.progression.currency_text("coins"),game.progression.currency_text("space_coins")],16,Color("ddbd86"))
	wallet.autowrap_mode = TextServer.AUTOWRAP_OFF
	wallet.size_flags_horizontal = Control.SIZE_SHRINK_END
	wallet.name = "ServiceWallet"
	if not subtitle.is_empty(): label(box,subtitle,18,Color("9daebe"))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var content := VBoxContainer.new()
	content.name = "ServiceContent"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",12)
	scroll.add_child(content)
	var back_button := button(box,"VOLTAR À ESTAÇÃO",back,"BackButton")
	back_button.grab_focus()
	return content

static func card(parent: Node, color: Color) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("141f2e")
	style.border_color = color.darkened(0.25)
	style.set_border_width_all(2)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel",style)
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",8)
	panel.add_child(box)
	return box

static func character_card(parent: Node, kind: int, color: Color) -> VBoxContainer:
	var box := card(parent,color)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",20)
	box.add_child(row)
	var portrait := Control.new()
	portrait.set_script(Portrait)
	portrait.kind = kind
	portrait.accent = color
	portrait.custom_minimum_size = Vector2(152,152)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation",12)
	row.add_child(words)
	return words

static func launch_modes(game: Node2D) -> void:
	var content := screen(game,"launch_modes","DOCA / EMBARQUE","Escolha o modo da próxima run.",game.show_station)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",16)
	content.add_child(grid)
	var classic := card(grid,Color("85c9db"))
	label(classic,"CLÁSSICO",26,Color("85c9db"))
	label(classic,"Campanha completa (Marte → Júpiter → Netuno → Nexo) com arenas, bosses e história.",18)
	button(classic,"ESCOLHER DIFICULDADE",game.choose_launch_mode.bind("classic"),"ClassicMode").grab_focus()
	var experimental := card(grid,Color("ffaa8e"))
	label(experimental,"EXPERIMENTAL",26,Color("ffaa8e"))
	label(experimental,"Sobrevivência aberta estilo horda em Marte, com XP, rádio e 3 dungeons de esgoto.",18)
	button(experimental,"VER PLANETAS",game.choose_launch_mode.bind("experimental"),"ExperimentalMode")

static func destinations(game: Node2D) -> void:
	var content := screen(game,"destinations","EXPERIMENTAL / PLANETAS","Escolha o planeta da próxima expedição.",func(): launch_modes(game))
	game.panel.find_child("BackButton",true,false).text = "VOLTAR AOS MODOS"
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",14)
	grid.add_theme_constant_override("v_separation",14)
	content.add_child(grid)
	grid.resized.connect(func(): grid.columns = 4 if grid.size.x >= 824 else 2)
	for i in 4:
		var planet: Dictionary = game.Planets.DATA[i]
		var box := card(grid,planet.accent)
		box.get_parent().custom_minimum_size.x = 190
		label(box,planet.name,24,planet.accent)
		var image := TextureRect.new()
		image.texture = Art.portrait(planet.id)
		image.custom_minimum_size = Vector2(0,132)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if i != 0: image.modulate = Color(.62,.65,.72)
		box.add_child(image)
		if i != 0:
			label(box, "Disponível na Campanha Clássica", 14, Color("9daebe"))
		var action := button(box,"ESCOLHER" if i == 0 else "EM BREVE",game.choose_destination.bind(i),"Destination%d" % i)
		action.disabled = i != 0
	game.panel.find_child("Destination0",true,false).grab_focus()

static func arsenal(game: Node2D, maintenance: bool = false) -> void:
	var content := screen(game,"station_workshop" if maintenance else "station_arsenal","OFICINA / ARMAS" if maintenance else "ARSENAL","Selecione um slot para escolher o equipamento.",game.show_station)
	if not maintenance:
		button(content,"FALAR COM M-8",func(): armorer(game),"ArmorerTalkButton")
	var board := preload("res://scripts/station/arsenal_panel.gd").new()
	board.game = game
	board.maintenance = maintenance
	content.add_child(board)
static func workshop(game: Node2D) -> void:
	var content := screen(game,"station_workshop","BANCADA / OFICINA DE ANDR-É","Prepare a próxima expedição.",game.show_station)
	var smith := card(content,Color("8bd7ca"))
	label(smith,"ANDR-É",20,Color("8bd7ca"))
	label(smith,ANDRE_LINES[posmod(int(game.elapsed)+game.progression.coins,ANDRE_LINES.size())],18)
	var rows := GridContainer.new()
	rows.columns = 2
	rows.add_theme_constant_override("h_separation",16)
	rows.add_theme_constant_override("v_separation",16)
	content.add_child(rows)
	var expedition := card(rows,Color("ffaa8e"))
	label(expedition,"EXPEDIÇÃO",24,Color("ffaa8e"))
	label(expedition,"Módulos de Marte Experimental, armaduras e equipamentos.",18)
	button(expedition,"ABRIR DIAGRAMAS",func(): preload("res://scripts/station/fabrication_panel.gd").open(game,"mars_dampener"),"FabricationButton")
	var pilot := card(rows,Color("8bd7ca"))
	label(pilot,"ASTRONAUTA",24,Color("8bd7ca"))
	label(pilot,"Atributos iniciais, habilidades, aparência e prestígio.",18)
	button(pilot,"MELHORAR TRAJE",game.open_character_workshop,"CharacterWorkshop")
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",16)
	content.add_child(actions)
	button(actions,"CALIBRAR ARMAS",game.open_equipment_workshop,"EquipmentWorkshop").size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(actions,"CONSULTAR ACERVO",func(): archive(game),"ArchiveButton").size_flags_horizontal = Control.SIZE_EXPAND_FILL

static func bar(game: Node2D) -> void:
	conversation(game,false)

static func armorer(game: Node2D) -> void:
	conversation(game,true)

static func conversation(game: Node2D, is_armorer: bool) -> void:
	game.close_panel()
	game.state = "station_arsenal" if is_armorer else "station_bar"
	var dialogue := preload("res://scripts/station/station_dialogue.gd").new()
	dialogue.game = game
	dialogue.is_armorer = is_armorer
	game.panel = dialogue
	game.get_node("UI/ScreenHost").add_child(dialogue)

static func archive(game: Node2D) -> void:
	var content := screen(game,"station_archive","ACERVO","",game.show_station)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation",8)
	content.add_child(tabs)
	var catalog = load("res://scripts/ui/menu_inspector.gd").new()
	catalog.name = "ArchiveCatalog"
	content.add_child(catalog)
	catalog.detail.name = "ArchiveDocument"
	var group := ButtonGroup.new()
	for section: String in ["RECURSOS","DIAGRAMAS","DOCUMENTOS","MEMÓRIAS"]:
		var tab_name := "MemoriasTab" if section == "MEMÓRIAS" else section.capitalize()+"Tab"
		var tab := button(tabs,section,func(): load_archive_section(game,catalog,section),tab_name)
		tab.toggle_mode = true
		tab.button_group = group
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.button_pressed = section == "RECURSOS"
	var mission: Dictionary = game.progression.mission_progress
	if not str(mission.get("kind","")).is_empty():
		label(content,"MISSÃO  ·  %s  %d/%d" % ["CONCLUÍDA" if mission.get("completed",false) else "EM CURSO",mission.get("progress",0),mission.get("target",0)],16,Color("9daebe"))
	load_archive_section(game,catalog,"RECURSOS")

static func load_archive_section(game: Node2D, catalog: Control, section: String) -> void:
	var entries: Array[Dictionary] = []
	var resources = preload("res://scripts/expedition/resource_catalog.gd")
	var recipes = preload("res://scripts/station/fabrication.gd")
	match section:
		"RECURSOS":
			for key: String in resources.NAMES:
				var count: int = game.progression.materials.get(key,0)
				var total := "∞" if game.developer_unlocked else str(count)
				var origin := "Encontrado em depósitos." if key not in ["scrap","biomass"] else "Recuperado de inimigos e dungeons."
				entries.append({"key":key,"title":resources.NAMES[key],"icon":resources.icon(key),"state":total,"detail":origin,"summary":"NO ACERVO  "+total})
		"DIAGRAMAS":
			for key: String in game.progression.blueprints:
				if not recipes.recipes().has(key): continue
				var data: Dictionary = recipes.recipes()[key]
				entries.append({"key":key,"title":data.name,"icon":recipes.icon(key),"detail":data.effect,
					"state":"CONCLUÍDO" if recipes.complete(game.progression,key) else "RECUPERADO",
					"action":"ABRIR NA BANCADA","callback":func(): load("res://scripts/station/fabrication_panel.gd").open(game,key)})
		"DOCUMENTOS":
			for key: String in game.progression.lore_documents:
				if not game.loot.DOCUMENTS.has(key): continue
				var record: String = game.loot.DOCUMENTS[key]
				var parts := record.split(": ",true,1)
				entries.append({"key":key,"title":parts[0],"icon":Icons.icon("file"),"detail":parts[1] if parts.size() > 1 else record})
		"MEMÓRIAS":
			var catalog_script = preload("res://scripts/narrative/cutscene_catalog.gd")
			for id: String in catalog_script.ORDER:
				var entry: Dictionary = catalog_script.get_cutscene(id)
				var unlocked: bool = id in game.progression.seen_cutscenes or game.developer_unlocked
				var icon_tex: Texture2D = Art.portrait(entry.planet) if Art.COLORS.has(entry.planet) else preload("res://assets/optimized/rocket.png")
				if unlocked:
					entries.append({
						"key": id,
						"title": "%02d · %s" % [int(entry.order), entry.title],
						"icon": icon_tex,
						"state": "DESBLOQUEADA",
						"summary": entry.act,
						"detail": "%s — %s\n\n%s" % [entry.act, entry.trigger_label, entry.pages[0].placeholder_text],
						"action": "REVER CUTSCENE",
						"callback": func(): game.get_node("CutscenePlayer").replay(game, id),
					})
				else:
					entries.append({
						"key": id,
						"title": "%02d · MEMÓRIA BLOQUEADA" % int(entry.order),
						"icon": icon_tex,
						"state": "BLOQUEADA",
						"summary": entry.act,
						"detail": "Avance na Campanha Clássica (%s) para desbloquear esta memória." % entry.trigger_label,
					})
	catalog.set_items(entries,"Explore as expedições para preencher esta seção.")
