extends RefCounted

const I18n = preload("res://scripts/core/i18n.gd")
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
		"Andrezam diz que seu traje aguenta impactos que quebrariam qualquer piloto comum. Eu só sirvo o copo e agradeço por você voltar."
	],
	"toast":[
		"Um brinde a quem volta. Sessenta anos de silêncio e ainda estamos aqui — sem pressa, lá fora já tem relógio demais.",
		"Espuma sintética, copo limpo e companhia. Entre Urano e o Nexo, isso já conta como milagre de engenharia.",
		"Bati três vezes no balcão. Superstição? Não, sensor de pressão velho. Mas se ainda houver gente viva na Terra, que chegue até lá."
	]
}
const ANDRE_LINES := [
	"Traje da Missão Horizonte. Peças antigas, mas a sua resistência continua fora de qualquer curva normal.",
	"Sessenta anos de ferrugem orbital desde Urano não apagam um bom chassi. Traga minério e mantenha o aço firme.",
	"A solda interna do seu peitoral não consta nos catálogos comuns — parece obra de um Projeto Híbrido selado antes da evacuação.",
	"A solda aguenta Marte, Júpiter e o gelo de Netuno até o salto final ao Nexo. O resto depende do piloto dentro do capacete.",
	"Eu, M8 e Zeka guardamos os registros no Acervo para o dia em que alguém acordasse da cápsula. Cada página recuperada conta."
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
	label(header,I18n.t(title),28,Color("8bd7ca"))
	var wallet := label(header,"%s COINS  /  %s SC" % [game.progression.currency_text("coins"),game.progression.currency_text("space_coins")],16,Color("ddbd86"))
	wallet.autowrap_mode = TextServer.AUTOWRAP_OFF
	wallet.size_flags_horizontal = Control.SIZE_SHRINK_END
	wallet.name = "ServiceWallet"
	if not subtitle.is_empty(): label(box,I18n.t(subtitle),18,Color("9daebe"))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var content := VBoxContainer.new()
	content.name = "ServiceContent"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",12)
	scroll.add_child(content)
	var back_button := button(box,I18n.t("VOLTAR À ESTAÇÃO"),back,"BackButton")
	back_button.grab_focus()
	return content

static func card(parent: Node, color: Color) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxTexture.new()
	style.texture = preload("res://assets/ui/organic/panel_card_32x32.png")
	style.texture_margin_left = 13.0
	style.texture_margin_top = 13.0
	style.texture_margin_right = 13.0
	style.texture_margin_bottom = 13.0
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 14.0
	style.content_margin_bottom = 14.0
	style.modulate_color = Color.WHITE.lerp(color, 0.18)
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
	var content := screen(game,"launch_modes","DOCA / EMBARQUE","Missão Horizonte (+60 anos) · Reative a rota Marte → Júpiter → Netuno → Nexo.",game.show_station)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",16)
	content.add_child(grid)
	var classic := card(grid,Color("85c9db"))
	label(classic,I18n.t("CLÁSSICO"),26,Color("85c9db"))
	label(classic,I18n.t("Campanha completa (Marte → Júpiter → Netuno → Nexo) com arenas, bosses e história."),18)
	button(classic,I18n.t("ESCOLHER DIFICULDADE"),game.choose_launch_mode.bind("classic"),"ClassicMode").grab_focus()
	var experimental := card(grid,Color("ffaa8e"))
	label(experimental,I18n.t("EXPERIMENTAL"),26,Color("ffaa8e"))
	label(experimental,I18n.t("Sobrevivência aberta estilo horda em Marte, com XP, rádio e 3 dungeons de esgoto."),18)
	button(experimental,I18n.t("VER PLANETAS"),game.choose_launch_mode.bind("experimental"),"ExperimentalMode")

static func destinations(game: Node2D) -> void:
	var content := screen(game,"destinations","EXPERIMENTAL / PLANETAS","Modo Experimental (Mundo Aberto em Marte). Para jogar todos os 4 planetas, escolha o modo CLÁSSICO.",func(): launch_modes(game))
	game.panel.find_child("BackButton",true,false).text = I18n.t("VOLTAR AOS MODOS")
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
		label(box,I18n.t(planet.name),24,planet.accent)
		var image := TextureRect.new()
		image.texture = Art.portrait(planet.id)
		image.custom_minimum_size = Vector2(0,132)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if i != 0: image.modulate = Color(.62,.65,.72)
		box.add_child(image)
		if i != 0:
			label(box, I18n.t("Disponível na Campanha Clássica"), 14, Color("9daebe"))
		var action := button(box,I18n.t("ESCOLHER" if i == 0 else "EM BREVE"),game.choose_destination.bind(i),"Destination%d" % i)
		action.disabled = i != 0
	game.panel.find_child("Destination0",true,false).grab_focus()

static func arsenal(game: Node2D, maintenance: bool = false) -> void:
	var content := screen(game,"station_workshop" if maintenance else "station_arsenal","OFICINA / ARMAS" if maintenance else "ARSENAL","Selecione um slot para escolher o equipamento.",game.show_station)
	if not maintenance:
		button(content,I18n.t("FALAR COM M8"),func(): armorer(game),"ArmorerTalkButton")
	var board := preload("res://scripts/station/arsenal_panel.gd").new()
	board.game = game
	board.maintenance = maintenance
	content.add_child(board)
static func workshop(game: Node2D) -> void:
	if is_instance_valid(game.run_rewards): game.run_rewards.unseen_workbench = false
	game.play_sfx("voice_andrezam")
	var content := screen(game,"station_workshop","BANCADA / OFICINA DE ANDREZAM","Prepare a próxima expedição.",game.show_station)
	var smith := card(content,Color("8bd7ca"))
	var smith_row := HBoxContainer.new()
	smith_row.add_theme_constant_override("separation",14)
	smith.add_child(smith_row)
	var portrait := Portrait.new()
	portrait.kind = 0
	portrait.custom_minimum_size = Vector2(96,84)
	smith_row.add_child(portrait)
	var smith_col := VBoxContainer.new()
	smith_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	smith_col.add_theme_constant_override("separation",6)
	smith_row.add_child(smith_col)
	var line_idx: Array[int] = [posmod(int(game.elapsed)+game.progression.coins,ANDRE_LINES.size())]
	label(smith_col,"ANDREZAM",20,Color("8bd7ca"))
	var smith_line := label(smith_col,I18n.t(ANDRE_LINES[line_idx[0]]),18)
	smith_line.name = "AndrezamLine"
	smith_line.autowrap_mode = TextServer.AUTOWRAP_WORD
	button(smith_col,I18n.t("CONVERSAR COM ANDREZAM"),func():
		game.play_sfx("voice_andrezam")
		line_idx[0] = (line_idx[0] + 1) % ANDRE_LINES.size()
		smith_line.text = I18n.t(ANDRE_LINES[line_idx[0]]),"AndrezamTalkButton")
	var rows := GridContainer.new()
	rows.columns = 2
	rows.add_theme_constant_override("h_separation",16)
	rows.add_theme_constant_override("v_separation",16)
	content.add_child(rows)
	var expedition := card(rows,Color("ffaa8e"))
	label(expedition,I18n.t("EXPEDIÇÃO"),24,Color("ffaa8e"))
	label(expedition,I18n.t("Módulos de Marte Experimental, armaduras e equipamentos."),18)
	button(expedition,I18n.t("ABRIR DIAGRAMAS"),func(): preload("res://scripts/station/fabrication_panel.gd").open(game,"mars_dampener"),"FabricationButton")
	var pilot := card(rows,Color("8bd7ca"))
	label(pilot,I18n.t("ASTRONAUTA"),24,Color("8bd7ca"))
	label(pilot,I18n.t("Atributos iniciais, habilidades, aparência e prestígio."),18)
	button(pilot,I18n.t("MELHORAR TRAJE"),game.open_character_workshop,"CharacterWorkshop")
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",16)
	content.add_child(actions)
	button(actions,I18n.t("CALIBRAR ARMAS"),game.open_equipment_workshop,"EquipmentWorkshop").size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(actions,I18n.t("CONSULTAR ACERVO"),func(): archive(game),"ArchiveButton").size_flags_horizontal = Control.SIZE_EXPAND_FILL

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
	if is_instance_valid(game.run_rewards): game.run_rewards.unseen_archive = false
	var content := screen(game,"station_archive","ACERVO","Recursos recuperados, Pergaminhos de Urano e páginas avulsas do Diário (em ordem de descoberta).",game.show_station)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation",8)
	content.add_child(tabs)
	var catalog = load("res://scripts/ui/menu_inspector.gd").new()
	catalog.name = "ArchiveCatalog"
	content.add_child(catalog)
	catalog.detail.name = "ArchiveDocument"
	var group := ButtonGroup.new()
	for section: String in ["RECURSOS", "DIAGRAMAS", "DIÁRIOS DO VIAJANTE", "DOCUMENTOS"]:
		var tab_name := "DiariosTab" if section == "DIÁRIOS DO VIAJANTE" else ("DocumentosTab" if section == "DOCUMENTOS" else section.capitalize()+"Tab")
		var tab := button(tabs,I18n.t(section),func(): load_archive_section(game,catalog,section),tab_name)
		tab.toggle_mode = true
		tab.button_group = group
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.button_pressed = section == "RECURSOS"
	var mission: Dictionary = game.progression.mission_progress
	if not str(mission.get("kind","")).is_empty():
		label(content,I18n.t("MISSÃO  ·  %s  %d/%d" % ["CONCLUÍDA" if mission.get("completed",false) else "EM CURSO",mission.get("progress",0),mission.get("target",0)]),16,Color("9daebe"))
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
				var origin := I18n.t("Encontrado em depósitos." if key not in ["scrap","biomass"] else "Recuperado de inimigos e dungeons.")
				entries.append({"key":key,"title":I18n.t(resources.NAMES[key]),"icon":resources.icon(key),"state":total,"detail":origin,"summary":I18n.t("NO ACERVO  "+total)})
		"DIAGRAMAS":
			for key: String in game.progression.blueprints:
				if not recipes.recipes().has(key): continue
				var data: Dictionary = recipes.recipes()[key]
				entries.append({"key":key,"title":I18n.t(data.name),"icon":recipes.icon(key),"detail":I18n.t(data.effect),
					"state":I18n.t("CONCLUÍDO" if recipes.complete(game.progression,key) else "RECUPERADO"),
					"action":I18n.t("ABRIR NA BANCADA"),"callback":func(): load("res://scripts/station/fabrication_panel.gd").open(game,key)})
		"DIÁRIOS DO VIAJANTE":
			var diary_script = preload("res://scripts/narrative/traveler_diary.gd")
			for id: String in diary_script.all_ids():
				var page: Dictionary = diary_script.get_page(id)
				var page_num := int(page.get("number", 1))
				var unlocked: bool = id in game.progression.lore_documents or game.developer_unlocked
				if unlocked:
					entries.append({
						"key": id,
						"title": diary_script.page_title(id),
						"icon": diary_script.DIARY_ICON,
						"state": I18n.t("COLETADA"),
						"summary": I18n.t("PÁGINA %02d/%02d" % [page_num, diary_script.PAGES.size()]),
						"detail": diary_script.page_body(id),
					})
				else:
					entries.append({
						"key": id,
						"title": I18n.t("PÁGINA %02d — NÃO ENCONTRADA" % page_num),
						"icon": diary_script.DIARY_ICON,
						"state": I18n.t("BLOQUEADA"),
						"summary": I18n.t("DROP DE INIMIGOS"),
						"detail": I18n.t("Derrote inimigos durante as expedições para encontrar esta página dos Diários do Viajante."),
					})
		"DOCUMENTOS":
			var diary_script = preload("res://scripts/narrative/traveler_diary.gd")
			for id: String in diary_script.all_document_ids():
				var doc: Dictionary = diary_script.get_document(id)
				var doc_num := int(doc.get("number", 1))
				var unlocked: bool = id in game.progression.lore_documents or game.developer_unlocked
				if unlocked:
					entries.append({
						"key": id,
						"title": diary_script.entry_title(id),
						"icon": diary_script.DOCUMENT_ICON,
						"state": I18n.t("COLETADO"),
						"summary": "%s  ·  DOC %02d/%02d" % [diary_script.entry_category(id).to_upper(), doc_num, diary_script.DOCUMENTS.size()],
						"detail": diary_script.entry_body(id),
					})
				else:
					entries.append({
						"key": id,
						"title": I18n.t("DOCUMENTO %02d — NÃO ENCONTRADO" % doc_num),
						"icon": diary_script.DOCUMENT_ICON,
						"state": I18n.t("BLOQUEADO"),
						"summary": I18n.t("DROP DE INIMIGOS"),
						"detail": I18n.t("Derrote inimigos durante as expedições para recuperar este documento."),
					})
	catalog.set_items(entries, I18n.t("Derrote inimigos nas expedições para coletar páginas dos Diários do Viajante e documentos."))
