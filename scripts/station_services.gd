extends RefCounted

const Weapons = preload("res://scripts/weapon_catalog.gd")
const Art = preload("res://scripts/destination_art.gd")
const THEME = preload("res://ui_theme.tres")
const Portrait = preload("res://scripts/station_robot_portrait.gd")
const TALES := {
	"talk":["Meu chassi é de carga, mas minha vocação é receber visita. Senta aí: ninguém precisa ser útil o tempo todo.","Eu era o robô do refeitório. Depois da evacuação, virei dono. O aluguel é ótimo; a clientela é que preocupa.","ANDR-É diz que meu pandeiro está desafinado. Eu digo que o martelo dele também. Trabalhamos juntos há quarenta anos.","Guardei a mesa da tripulação antiga. Não por tristeza. Vai que alguém chega atrasado?","Meu manual só tinha três receitas. Aprendi a quarta esperando alguém voltar. Chamei de Mais Uma Órbita."],
	"rumor":["Marte: os pilares ainda seguram mais que o teto. Usa como cobertura. A ferrugem não pede licença.","Netuno: se o chão acender de frio, sai dançando com o dash. Parado ninguém ganha essa.","Júpiter tem vento até onde não devia ter ar. Não luta contra tudo: usa as paredes para se orientar.","O sinal do Nexo repete sempre a mesma nota. Meu rádio responde sozinho. Desliguei a antena... continuou.","M-8 conta cada bala. ANDR-É conta cada arranhão. Eu conto quem volta. Cada um tem seu inventário."],
	"toast":["Um brinde a quem volta. Sem pressa de terminar o copo; lá fora já tem relógio demais.","Espuma sintética, copo limpo e companhia. Pela engenharia, isso já é um milagre.","Bati três vezes no balcão. Superstição? Não, sensor de pressão defeituoso. Mas dá sorte também."]
}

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
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",10)
	margin.add_child(box)
	label(box,title,30,Color("8bd7ca"))
	label(box,subtitle,20,Color("9daebe"))
	var wallet := label(box,"%s COINS  /  %s SPACECOIN" % [game.progression.currency_text("coins"),game.progression.currency_text("space_coins")],18,Color("ddbd86"))
	wallet.name = "ServiceWallet"
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var content := VBoxContainer.new()
	content.name = "ServiceContent"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",12)
	scroll.add_child(content)
	button(box,"VOLTAR À ESTAÇÃO",back,"BackButton").grab_focus()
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

static func destinations(game: Node2D) -> void:
	var content := screen(game,"destinations","CARTA DE NAVEGAÇÃO","01 / DESTINO     →     02 / DIFICULDADE     →     EMBARQUE",game.show_station)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation",14)
	content.add_child(grid)
	for i in 4:
		var planet: Dictionary = game.Planets.DATA[i]
		var box := card(grid,planet.accent)
		box.get_parent().custom_minimum_size.x = 246
		label(box,"0%d / %s" % [i+1,planet.name],24,planet.accent)
		var image := TextureRect.new()
		image.texture = Art.portrait(i)
		image.custom_minimum_size = Vector2(0,158)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		box.add_child(image)
		label(box,planet.subtitle,20)
		var info := label(box,["Ruínas e crateras.\nUse a cobertura.","Geada e ventos.\nLeia os sinais no chão.","Plataformas e tormentas.\nControle seu espaço.","Convergência alienígena.\nConfronto final."][i],20,Color("9daebe"))
		info.custom_minimum_size.y = 78
		info.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button(box,"DEFINIR ROTA",game.choose_destination.bind(i),"Destination%d" % i)
	label(content,"Cada rota termina com o retorno à estação. A dificuldade define o risco e os Coins recebidos.",20)
	button(content,"PLUTÃO / SOBREVIVÊNCIA INFINITA",game.choose_destination.bind(4),"SurvivalDestination")
	button(content,"MARTE EXPERIMENTAL / NINHO + COMUNICADOR / SEM RECOMPENSA PERMANENTE",game.start_run.bind(false,0,"medium","campaign",-1,true),"ExperimentalMars")
	game.panel.find_child("Destination0",true,false).grab_focus()

static func arsenal(game: Node2D, maintenance: bool = false) -> void:
	var content := screen(game,"station_workshop" if maintenance else "station_arsenal","OFICINA / ARMAS" if maintenance else "ARSENAL","Selecione um slot para escolher o equipamento.",game.show_station)
	var board := preload("res://scripts/arsenal_panel.gd").new()
	board.game = game
	board.maintenance = maintenance
	content.add_child(board)
static func workshop(game: Node2D) -> void:
	var content := screen(game,"station_workshop","ANDR-É / A ÚLTIMA FORJA","FERREIRO AUTÔNOMO  •  UNIDADE DE MANUTENÇÃO 04",game.show_station)
	var box := character_card(content,0,Color("8dc7ad"))
	var tales := ["Não confunda ferrugem com fraqueza. Essa estação já sobreviveu a três donos. Eu, a quatro.","Minha barba? Cabos de cobre. Sobrou da primeira antena que consertei. Ferro também guarda lembrança.","ZÉ-K diz que eu trabalho demais. Digo que ele conversa demais. Mas se o rádio dele para, eu venho ver.","O primeiro traje que reparei voltou vazio. Desde então, aperto cada parafuso duas vezes. Volte inteiro."]
	label(box,tales[game.rng.randi_range(0,tales.size()-1)],26)
	label(box,"Ele apoia o martelo na bigorna. O ruído da forja diminui para ouvir você.",20,Color("9daebe"))
	button(content,"PERSONAGEM / ATRIBUTOS, HABILIDADES E PRESTÍGIO",game.open_character_workshop,"CharacterWorkshop")
	button(content,"EQUIPAMENTOS / CALIBRAR ARMAS",game.open_equipment_workshop,"EquipmentWorkshop")

static func bar(game: Node2D) -> void:
	var content := screen(game,"station_bar","ZÉ-K / BAR DO ÚLTIMO TURNO","MÓDULO DE HOSPITALIDADE  •  BOM HUMOR INSTALADO POR CONTA PRÓPRIA",game.show_station)
	var box := character_card(content,2,Color("e6b577"))
	label(box,"Um chapéu amassado, juntas de metal e um pandeiro preso ao braço. O rádio toca baixo. ZÉ-K limpa um copo que já estava limpo.",22,Color("aab9c9"))
	var story := label(box,"Chega mais, viajante. Aqui a única contagem regressiva é a da cafeteira. E ela quebrou.",28,Color("e6c997"))
	story.name = "BarStory"
	story.custom_minimum_size.y = 130
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	content.add_child(row)
	for spec in [["PUXAR CONVERSA","talk"],["OUVIR UM RUMOR","rumor"],["FAZER UM BRINDE","toast"]]:
		var b := button(row,spec[0],game.bartender_story.bind(spec[1]),spec[1].capitalize()+"Button")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(content,"Sem custo, sem bônus obrigatório. Só um lugar para ficar um pouco.",20,Color("9daebe"))
