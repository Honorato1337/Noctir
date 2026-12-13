extends RefCounted

# Catálogo de interface, menus, configurações, HUD, controles, perfil e painéis narrativos (PT -> EN / ES).
const CATALOG: Dictionary = {
	"ACESSIBILIDADE": {"en": "ACCESSIBILITY", "es": "ACCESIBILIDAD"},
	"TROCAR": {"en": "SWAP", "es": "CAMBIAR"},
	"Texto e imagem": {"en": "Text and visuals", "es": "Texto e imagen"},
	"Texto do menu e da pausa": {"en": "Menu and pause text", "es": "Texto del menú y la pausa"},
	"Destacar jogador e tiros hostis": {"en": "Highlight player and enemy shots", "es": "Resaltar jugador y disparos enemigos"},
	"Reduzir clarões de combate": {"en": "Reduce combat flashes", "es": "Reducir destellos de combate"},
	"Bloquear tremor da câmera": {"en": "Disable camera shake", "es": "Desactivar vibración de cámara"},
	"Partículas de impacto": {"en": "Impact particles", "es": "Partículas de impacto"},
	"Movimento e ataque": {"en": "Movement and attack", "es": "Movimiento y ataque"},
	"Uma mão com ataque automático": {"en": "One hand with auto attack", "es": "Una mano con ataque automático"},
	"Esquerda": {"en": "Left", "es": "Izquierda"},
	"Direita": {"en": "Right", "es": "Derecha"},
	"Desligado": {"en": "Off", "es": "No"},
	"Ligado": {"en": "On", "es": "Sí"},
	"Direcional de toque": {"en": "Touch joystick", "es": "Control táctil"},
	"Fixo": {"en": "Fixed", "es": "Fijo"},
	"Flutuante": {"en": "Floating", "es": "Flotante"},
	"8 direções": {"en": "8 directions", "es": "8 direcciones"},
	"Ataque automático em qualquer dispositivo": {"en": "Auto attack on any device", "es": "Ataque automático en cualquier dispositivo"},
	"Coleta": {"en": "Pickup", "es": "Recogida"},
	"Dobrar atração de recursos e documentos": {"en": "Double resource and document pickup range", "es": "Duplicar alcance de recogida de recursos y documentos"},

	# --- Abertura / Idioma / Fotossensibilidade ---
	"ESCOLHA SEU IDIOMA": {"en": "CHOOSE YOUR LANGUAGE", "es": "ELIGE TU IDIOMA"},
	"Você poderá alterar o idioma a qualquer momento em CONFIGURAÇÕES.": {
		"en": "You can change the language anytime in SETTINGS.",
		"es": "Puedes cambiar el idioma en cualquier momento en AJUSTES.",
	},
	"AVISO DE FOTOSSENSIBILIDADE": {"en": "PHOTOSENSITIVITY WARNING", "es": "AVISO DE FOTOSENSIBILIDAD"},
	"Este jogo contém luzes piscantes, clarões de combate e efeitos visuais intensos que podem causar desconforto em pessoas com epilepsia fotossensível.\n\nVocê pode reduzir ou desligar o tremor de tela a qualquer momento em CONFIGURAÇÕES.": {
		"en": "This game contains flashing lights, combat flashes, and intense visual effects that may cause discomfort for people with photosensitive epilepsy.\n\nYou can reduce or disable screen shake anytime in SETTINGS.",
		"es": "Este juego contiene luces parpadeantes, destellos de combate y efectos visuales intensos que pueden causar molestias a personas con epilepsia fotosensible.\n\nPuedes reducir o desactivar la vibración de cámara en cualquier momento en AJUSTES.",
	},
	"Pressione qualquer tecla ou clique para continuar": {
		"en": "Press any key or click to continue",
		"es": "Pulsa cualquier tecla o haz clic para continuar",
	},

	# --- Menu Principal & Navegação Comum ---
	"ENTRAR NA ESTAÇÃO": {"en": "ENTER STATION", "es": "ENTRAR A LA ESTACIÓN"},
	"TREINAMENTO": {"en": "TRAINING", "es": "ENTRENAMIENTO"},
	"CONFIGURAÇÕES": {"en": "SETTINGS", "es": "AJUSTES"},
	"SAIR": {"en": "QUIT", "es": "SALIR"},
	"VOLTAR": {"en": "BACK", "es": "VOLVER"},
	"FECHAR": {"en": "CLOSE", "es": "CERRAR"},
	"VOLTAR AO MENU": {"en": "BACK TO MENU", "es": "VOLVER AL MENÚ"},
	"<   VOLTAR AO MENU": {"en": "<   BACK TO MENU", "es": "<   VOLVER AL MENÚ"},
	"< VOLTAR AO MENU": {"en": "< BACK TO MENU", "es": "< VOLVER AL MENÚ"},
	"VOLTAR À ESTAÇÃO": {"en": "BACK TO STATION", "es": "VOLVER A LA ESTACIÓN"},
	"VOLTAR AOS MODOS": {"en": "BACK TO MODES", "es": "VOLVER A MODOS"},
	"VOLTAR AOS PLANETAS": {"en": "BACK TO PLANETS", "es": "VOLVER A PLANETAS"},

	# --- Pausa / Morte / Resultado ---
	"SINAL EM ESPERA": {"en": "SIGNAL ON STANDBY", "es": "SEÑAL EN ESPERA"},
	"PAUSA": {"en": "PAUSED", "es": "PAUSA"},
	"RESUMO DA RUN": {"en": "RUN SUMMARY", "es": "RESUMEN DE LA RUN"},
	"CONTINUAR": {"en": "RESUME", "es": "CONTINUAR"},
	"TENTAR NOVAMENTE": {"en": "TRY AGAIN", "es": "REINTENTAR"},
	"ESC  ·  CONTINUAR": {"en": "ESC  ·  RESUME", "es": "ESC  ·  CONTINUAR"},
	"Ações da estação salvas automaticamente": {
		"en": "Station actions are saved automatically",
		"es": "Las acciones de la estación se guardan automáticamente",
	},
	"Falha ao salvar · confira o armazenamento": {
		"en": "Save failed · check storage",
		"es": "Error al guardar · revisa el almacenamiento",
	},
	"Treino seguro · sem progresso permanente": {
		"en": "Safe training · no permanent progress",
		"es": "Entrenamiento seguro · sin progreso permanente",
	},
	"Ao encerrar: minérios e missão ficam salvos": {
		"en": "On finish: ores and mission are saved",
		"es": "Al terminar: las menas y la misión se guardan",
	},
	"Você recebe 50% dos Coins coletados nesta run": {
		"en": "You keep 50% of the Coins collected this run",
		"es": "Recibes el 50 % de los Coins recogidos en esta run",
	},
	"Upgrades temporários reiniciam": {
		"en": "Temporary upgrades reset",
		"es": "Las mejoras temporales se reinician",
	},
	"Sessão temporária · progresso não será salvo": {
		"en": "Temporary session · progress will not be saved",
		"es": "Sesión temporal · el progreso no se guardará",
	},
	"Gravação pendente · mantenha o jogo aberto": {
		"en": "Save pending · keep the game open",
		"es": "Guardado pendiente · mantén el juego abierto",
	},
	"SINAL INTERROMPIDO": {"en": "SIGNAL LOST", "es": "SEÑAL INTERRUMPIDA"},
	"VOCÊ CAIU": {"en": "YOU FELL", "es": "HAS CAÍDO"},
	"Volte com vida cheia e 3 s de proteção.": {
		"en": "Return with full health and 3 s of protection.",
		"es": "Vuelve con vida al máximo y 3 s de protección.",
	},
	"USAR UMA CHANCE": {"en": "USE A CHANCE", "es": "USAR UNA OPORTUNIDAD"},
	"2 DE 3 CHANCES RESTANTES NA RUN": {"en": "2 OF 3 CHANCES LEFT IN RUN", "es": "2 DE 3 OPORTUNIDADES RESTANTES"},
	"Encerrar guarda o progresso do Loop.": {
		"en": "Ending saves your Loop progress.",
		"es": "Terminar guarda el progreso del Bucle.",
	},
	"RELATÓRIO DA EXPEDIÇÃO": {"en": "EXPEDITION REPORT", "es": "INFORME DE EXPEDICIÓN"},
	"SÓ MAIS UMA VEZ?": {"en": "ONE MORE TRY?", "es": "¿SOLO UNA VEZ MÁS?"},
	"ÓRBITA COMPLETA": {"en": "ORBIT COMPLETE", "es": "ÓRBITA COMPLETA"},
	"MISSÃO CUMPRIDA": {"en": "MISSION ACCOMPLISHED", "es": "MISIÓN CUMPLIDA"},
	"SINAL PERDIDO  /  RELATÓRIO DA EXPEDIÇÃO": {
		"en": "SIGNAL LOST  /  EXPEDITION REPORT",
		"es": "SEÑAL PERDIDA  /  INFORME DE EXPEDICIÓN",
	},
	"A janela de extração fechou.": {
		"en": "The extraction window closed.",
		"es": "La ventana de extracción se cerró.",
	},
	"A janela de extração fechou. Priorize os alvos distantes.": {
		"en": "The extraction window closed. Prioritize distant targets.",
		"es": "La ventana de extracción se cerró. Prioriza los objetivos lejanos.",
	},
	"Expedição concluída. Sua estação espera por você.": {
		"en": "Expedition complete. Your station awaits you.",
		"es": "Expedición completada. Tu estación te espera.",
	},
	"O Deus Alienígena caiu. Treze arenas conquistadas!": {
		"en": "The Alien God has fallen. Thirteen arenas conquered!",
		"es": "¡El Dios Alienígena ha caído! ¡Trece arenas conquistadas!",
	},
	"Todas as chances desta expedição acabaram.": {
		"en": "All chances for this expedition have been spent.",
		"es": "Se han agotado todas las oportunidades de esta expedición.",
	},
	"PONTOS": {"en": "SCORE", "es": "PUNTOS"},
	"RECORDE": {"en": "BEST", "es": "RÉCORD"},
	"ABATES": {"en": "KILLS", "es": "BAJAS"},
	"ARENA": {"en": "ARENA", "es": "ARENA"},
	"MAIS UMA RUN": {"en": "ONE MORE RUN", "es": "OTRA RUN MÁS"},
	"MELHORIAS": {"en": "UPGRADES", "es": "MEJORAS"},
	"TESTE CONCLUÍDO": {"en": "TEST COMPLETE", "es": "PRUEBA COMPLETADA"},
	"MODO TESTE • Sem alteração de Coins, SpaceCoin ou recorde.": {
		"en": "TEST MODE • No changes to Coins, SpaceCoins, or best score.",
		"es": "MODO DE PRUEBA • Sin cambios en Coins, SpaceCoins ni récord.",
	},
	"REPETIR TESTE": {"en": "RETRY TEST", "es": "REPETIR PRUEBA"},
	"ESCOLHER OUTRA ARENA": {"en": "CHOOSE ANOTHER ARENA", "es": "ELEGIR OTRA ARENA"},
	"ESTAÇÃO / OFICINA": {"en": "STATION / WORKSHOP", "es": "ESTACIÓN / TALLER"},
	"DESENVOLVEDOR / MOEDAS ∞ / PERFIL TEMPORÁRIO": {
		"en": "DEVELOPER / COINS ∞ / TEMPORARY PROFILE",
		"es": "DESARROLLADOR / MONEDAS ∞ / PERFIL TEMPORAL",
	},
	"RECOMPENSAS AGUARDANDO GRAVAÇÃO": {
		"en": "REWARDS PENDING SAVE",
		"es": "RECOMPENSAS PENDIENTES DE GUARDADO",
	},
	"\nBÔNUS DE 1ª EXPEDIÇÃO: +30 COINS • +1 SPACECOIN • DIAGRAMA ESPINGARDA": {
		"en": "\n1ST EXPEDITION BONUS: +30 COINS • +1 SPACECOIN • SHOTGUN BLUEPRINT",
		"es": "\nBONO DE 1.ª EXPEDICIÓN: +30 COINS • +1 SPACECOIN • PLANO DE ESCOPETA",
	},
	"\nFalha ao salvar. Verifique o armazenamento antes de sair.": {
		"en": "\nSave failed. Check your storage before quitting.",
		"es": "\nError al guardar. Revisa el almacenamiento antes de salir.",
	},

	# --- Menu de Dificuldade ---
	"INICIAR EXPEDIÇÃO": {"en": "START EXPEDITION", "es": "INICIAR EXPEDICIÓN"},
	"EXPEDIÇÃO / 13 ARENAS": {"en": "EXPEDITION / 13 ARENAS", "es": "EXPEDICIÓN / 13 ARENAS"},
	"SOBREVIVÊNCIA / INFINITO": {"en": "SURVIVAL / ENDLESS", "es": "SUPERVIVENCIA / INFINITO"},
	"Escolha a dificuldade desta run. Você terá 3 chances por run.": {
		"en": "Choose this run's difficulty. You have 3 chances per run.",
		"es": "Elige la dificultad de esta run. Tendrás 3 oportunidades por run.",
	},
	"MARTE EXPERIMENTAL / DIFICULDADE": {
		"en": "EXPERIMENTAL MARS / DIFFICULTY",
		"es": "MARTE EXPERIMENTAL / DIFICULTAD",
	},
	"CLÁSSICO / DIFICULDADE": {"en": "CLASSIC / DIFFICULTY", "es": "CLÁSICO / DIFICULTAD"},
	"Canyon aberto, pressão dos ninhos e dungeons opcionais.": {
		"en": "Open canyon, nest pressure, and optional dungeons.",
		"es": "Cañón abierto, presión de nidos y mazmorras opcionales.",
	},
	"PLUTÃO / área 2× maior / hordas e anomalias sem fim.": {
		"en": "PLUTO / 2× larger arena / endless waves and anomalies.",
		"es": "PLUTÓN / área 2× mayor / oleadas y anomalías sin fin.",
	},
	"FÁCIL": {"en": "EASY", "es": "FÁCIL"},
	"MÉDIO": {"en": "MEDIUM", "es": "MEDIO"},
	"DIFÍCIL": {"en": "HARD", "es": "DIFÍCIL"},
	"Hordas menores. Sem contratos.": {
		"en": "Smaller waves. No contracts.",
		"es": "Oleadas menores. Sin contratos.",
	},
	"Hordas padrão. Contratos disponíveis.": {
		"en": "Standard waves. Contracts available.",
		"es": "Oleadas estándar. Contratos disponibles.",
	},
	"Hordas maiores e inimigos mais rápidos. Contratos disponíveis.": {
		"en": "Larger waves and faster enemies. Contracts available.",
		"es": "Oleadas más grandes y enemigos más rápidos. Contratos disponibles.",
	},
	"Escalada mais lenta. Sem contratos.": {
		"en": "Slower scaling. No contracts.",
		"es": "Escalada más lenta. Sin contratos.",
	},
	"Hordas crescentes, minibosses e bosses.": {
		"en": "Escalating waves, minibosses, and bosses.",
		"es": "Oleadas crecientes, minijefes y jefes.",
	},
	"Mais inimigos desde o início e hordas mais fortes.": {
		"en": "More enemies from the start and stronger waves.",
		"es": "Más enemigos desde el inicio y oleadas más fuertes.",
	},
	"Multiplicador aplicado aos Coins da loja permanente.": {
		"en": "Multiplier applied to permanent shop Coins.",
		"es": "Multiplicador aplicado a los Coins de la tienda permanente.",
	},

	# --- Configurações / Áudio / Vídeo / Conforto / Controles / Desenvolvedor ---
	"Áudio, vídeo e controles.": {"en": "Audio, video, and controls.", "es": "Audio, vídeo y controles."},
	"Áudio": {"en": "Audio", "es": "Audio"},
	"Vídeo": {"en": "Video", "es": "Vídeo"},
	"Controles": {"en": "Controls", "es": "Controles"},
	"Desenvolvedor": {"en": "Developer", "es": "Desarrollador"},
	"Créditos": {"en": "Credits", "es": "Créditos"},
	"GERAL": {"en": "MASTER", "es": "GENERAL"},
	"MÚSICAS": {"en": "MUSIC", "es": "MÚSICA"},
	"EFEITOS": {"en": "SFX", "es": "EFECTOS"},
	"INTERFACE": {"en": "UI", "es": "INTERFAZ"},
	"MUDO: DESATIVADO": {"en": "MUTE: OFF", "es": "SILENCIO: DESACTIVADO"},
	"MUDO: ATIVADO": {"en": "MUTE: ON", "es": "SILENCIO: ACTIVADO"},
	"TESTAR EFEITOS": {"en": "TEST SFX", "es": "PROBAR EFECTOS"},
	"TELA / COMPUTADOR": {"en": "DISPLAY / DESKTOP", "es": "PANTALLA / ESCRITORIO"},
	"RESOLUÇÃO": {"en": "RESOLUTION", "es": "RESOLUCIÓN"},
	"TELA CHEIA": {"en": "FULLSCREEN", "es": "PANTALLA COMPLETA"},
	"No celular, a tela é ajustada automaticamente em paisagem.": {
		"en": "On mobile, the screen adjusts automatically in landscape.",
		"es": "En móviles, la pantalla se ajusta automáticamente en horizontal.",
	},
	"CONFORTO VISUAL": {"en": "VISUAL COMFORT", "es": "CONFORT VISUAL"},
	"TREMOR DE TELA": {"en": "SCREEN SHAKE", "es": "VIBRACIÓN DE PANTALLA"},
	"Ajusta ou desativa a intensidade do tremor da câmera em impactos e explosões.": {
		"en": "Adjust or disable camera shake intensity on hits and explosions.",
		"es": "Ajusta o desactiva la intensidad de la vibración de cámara en impactos y explosiones.",
	},
	"EXIBIR NÚMEROS DE DANO": {"en": "SHOW DAMAGE NUMBERS", "es": "MOSTRAR NÚMEROS DE DAÑO"},
	"Mostra ou oculta os números flutuantes de dano sobre os inimigos.": {
		"en": "Show or hide floating damage numbers above enemies.",
		"es": "Muestra u oculta los números flotantes de daño sobre los enemigos.",
	},
	"IDIOMA": {"en": "LANGUAGE", "es": "IDIOMA"},
	"Altera o idioma do jogo instantaneamente.": {
		"en": "Changes the game language immediately.",
		"es": "Cambia el idioma del juego al instante.",
	},
	"MIRA ASSISTIDA (TOQUE / CONTROLE)": {
		"en": "AIM ASSIST (TOUCH / CONTROLLER)",
		"es": "PUNTERÍA ASISTIDA (TÁCTIL / MANDO)",
	},
	"Ajuste suave de mira em alvos próximos ao usar controles por toque ou gamepad.": {
		"en": "Gentle aim nudge toward nearby targets on touch or gamepad.",
		"es": "Ajuste suave de puntería hacia objetivos cercanos en táctil o mando.",
	},
	"MOVER: WASD / TIRO: SETAS": {"en": "MOVE: WASD / FIRE: ARROWS", "es": "MOVER: WASD / DISPARO: FLECHAS"},
	"MOVER: SETAS / TIRO: WASD": {"en": "MOVE: ARROWS / FIRE: WASD", "es": "MOVER: FLECHAS / DISPARO: WASD"},
	"TOQUE: AUTOMÁTICO": {"en": "TOUCH: AUTO", "es": "TÁCTIL: AUTOMÁTICO"},
	"TOQUE: ATIVADO": {"en": "TOUCH: ON", "es": "TÁCTIL: ACTIVADO"},
	"TOQUE: DESATIVADO": {"en": "TOUCH: OFF", "es": "TÁCTIL: DESACTIVADO"},
	"PERSONALIZAR HUD": {"en": "CUSTOMIZE HUD", "es": "PERSONALIZAR HUD"},
	"JOYSTICK: analógico esquerdo move / direito mira e atira.\nA: Dash / LB: Eco / LT: Berserk / Y,B: itens / RB: equipamento / X: extrair / Start: pausa": {
		"en": "CONTROLLER: left stick moves / right stick aims & fires.\nA: Dash / LB: Echo / LT: Berserk / Y,B: items / RB: gear / X: extract / Start: pause",
		"es": "MANDO: stick izquierdo mueve / derecho apunta y dispara.\nA: Dash / LB: Eco / LT: Berserk / Y,B: objetos / RB: equipo / X: extraer / Start: pausa",
	},
	"ACESSO DO DESENVOLVEDOR": {"en": "DEVELOPER ACCESS", "es": "ACCESO DE DESARROLLADOR"},
	"Digite a senha para abrir os testes.": {
		"en": "Enter the password to unlock test arenas.",
		"es": "Introduce la contraseña para abrir las pruebas.",
	},
	"Área restrita ao desenvolvedor. Digite a senha para acessar os testes.": {
		"en": "Developer-restricted area. Enter the password to access tests.",
		"es": "Área restringida al desarrollador. Introduce la contraseña para acceder a las pruebas.",
	},
	"JOGO COMPLETO / TODAS AS MOEDAS INFINITAS / PERFIL TEMPORÁRIO.": {
		"en": "FULL ACCESS / INFINITE CURRENCY / TEMPORARY PROFILE.",
		"es": "ACCESO COMPLETO / MONEDAS INFINITAS / PERFIL TEMPORAL.",
	},
	"Senha incorreta.": {"en": "Incorrect password.", "es": "Contraseña incorrecta."},
	"Senha": {"en": "Password", "es": "Contraseña"},
	"DESBLOQUEAR": {"en": "UNLOCK", "es": "DESBLOQUEAR"},
	"ABRIR TESTES DE ARENAS": {"en": "OPEN ARENA TESTS", "es": "ABRIR PRUEBAS DE ARENAS"},
	"BLOQUEAR ACESSO": {"en": "LOCK ACCESS", "es": "BLOQUEAR ACCESO"},
	"O acesso é bloqueado novamente ao fechar o jogo.": {
		"en": "Access locks again when you close the game.",
		"es": "El acceso vuelve a bloquearse al cerrar el juego.",
	},
	"Os ajustes são salvos automaticamente.": {
		"en": "Settings are saved automatically.",
		"es": "Los ajustes se guardan automáticamente.",
	},
	"Clique numa tecla para remapear. Esc cancela; teclas repetidas são trocadas.": {
		"en": "Click a binding to remap. Esc cancels; duplicate keys swap.",
		"es": "Haz clic en una tecla para reasignar. Esc cancela; teclas repetidas se intercambian.",
	},
	"Teclas atualizadas. Selecionar um preset restaura as teclas padrão.": {
		"en": "Bindings updated. Choosing a preset restores default keys.",
		"es": "Teclas actualizadas. Elegir un perfil restaura las teclas por defecto.",
	},
	"Não foi possível salvar. Ajustes mantidos nesta sessão.": {
		"en": "Could not save. Settings kept for this session.",
		"es": "No se pudo guardar. Ajustes conservados para esta sesión.",
	},
	"RELATÓRIOS DE DESEMPENHO": {"en": "PERFORMANCE REPORTS", "es": "INFORMES DE RENDIMIENTO"},
	"Registros locais das expedições, salvos ao encerrar ou trocar de arena.": {
		"en": "Local expedition logs saved when exiting or changing arenas.",
		"es": "Registros locales de las expediciones, guardados al salir o cambiar de arena.",
	},

	# --- Nomes de Ações e Controles ---
	"Andar: esquerda": {"en": "Move: left", "es": "Mover: izquierda"},
	"Andar: direita": {"en": "Move: right", "es": "Mover: derecha"},
	"Andar: cima": {"en": "Move: up", "es": "Mover: arriba"},
	"Andar: baixo": {"en": "Move: down", "es": "Mover: abajo"},
	"Tiro: esquerda": {"en": "Shoot: left", "es": "Disparar: izquierda"},
	"Tiro: direita": {"en": "Shoot: right", "es": "Disparar: derecha"},
	"Tiro: cima": {"en": "Shoot: up", "es": "Disparar: arriba"},
	"Tiro: baixo": {"en": "Shoot: down", "es": "Disparar: abajo"},
	"Atirar / mouse": {"en": "Fire / mouse", "es": "Disparar / ratón"},
	"Dash": {"en": "Dash", "es": "Dash"},
	"Eco": {"en": "Echo", "es": "Eco"},
	"Extrair": {"en": "Interact / Extract", "es": "Interactuar / Extraer"},
	"Pausa": {"en": "Pause", "es": "Pausa"},
	"Reiniciar": {"en": "Restart", "es": "Reiniciar"},
	"Item 1": {"en": "Item 1", "es": "Objeto 1"},
	"Item 2": {"en": "Item 2", "es": "Objeto 2"},
	"Equipamento": {"en": "Deployable gear", "es": "Equipo desplegable"},
	"Berserk": {"en": "Berserk", "es": "Berserk"},
	"Trocar arma": {"en": "Switch weapon", "es": "Cambiar arma"},
	"Comunicador experimental": {"en": "Experimental radio", "es": "Comunicador experimental"},
	"Informações / inspeção": {"en": "Info / inspect", "es": "Información / inspección"},
	"MOUSE": {"en": "MOUSE", "es": "RATÓN"},
	"SEM TECLA": {"en": "UNBOUND", "es": "SIN TECLA"},
	"D-PAD CIMA": {"en": "D-PAD UP", "es": "CRUCETA ARRIBA"},

	# --- Manual do Piloto (controls.tscn) ---
	"MANUAL DO PILOTO": {"en": "PILOT MANUAL", "es": "MANUAL DEL PILOTO"},
	"Elimine a horda e o guardião. Compre melhorias. Siga para a extração.": {
		"en": "Clear the horde and guardian. Buy upgrades. Head to extraction.",
		"es": "Elimina la horda y al guardián. Compra mejoras. Ve a la extracción.",
	},
	"MOVIMENTO E COMBATE": {"en": "MOVEMENT & COMBAT", "es": "MOVIMIENTO Y COMBATE"},
	"[W A S D]   Mover\n[Mouse]   Mirar e atirar\n[Setas]   Atirar em quatro direções\n[Espaço]   Dash com invulnerabilidade\n[F]   Berserk: uma vez por run\n[Esc]   Pausar": {
		"en": "[W A S D]   Move\n[Mouse]   Aim and shoot\n[Arrows]   Shoot in four directions\n[Space]   Invulnerable dash\n[F]   Berserk: once per run\n[Esc]   Pause",
		"es": "[W A S D]   Mover\n[Ratón]   Apuntar y disparar\n[Flechas]   Disparar en cuatro direcciones\n[Espacio]   Dash con invulnerabilidad\n[F]   Berserk: una vez por run\n[Esc]   Pausar",
	},
	"EQUIPAMENTO E ECO": {"en": "GEAR & ECHO", "es": "EQUIPO Y ECO"},
	"[Q]   Voltar 5s e criar um eco\n[1] [2]   Usar consumíveis\n[3]   Colocar equipamento no chão\n[E]   Extrair perto do portal\n\nO eco repete seus tiros.\nUma carga de eco por arena.\n3 chances por run. A terceira morte encerra.": {
		"en": "[Q]   Rewind 5s and spawn an echo\n[1] [2]   Use consumables\n[3]   Deploy ground gear\n[E]   Extract near the portal\n\nThe echo repeats your shots.\nOne echo charge per arena.\n3 chances per run. The third death ends it.",
		"es": "[Q]   Retrocede 5s y crea un eco\n[1] [2]   Usar consumibles\n[3]   Colocar equipo en el suelo\n[E]   Extraer cerca del portal\n\nEl eco repite tus disparos.\nUna carga de eco por arena.\n3 oportunidades por run. La tercera muerte termina.",
	},
	"Moedas somem em 14s. Colete em até 2,5s para ganhar +1.\nNa loja, compare ofertas ou guarde moedas para a próxima arena.": {
		"en": "Coins vanish in 14s. Pick up within 2.5s for +1.\nIn the shop, compare offers or save coins for the next arena.",
		"es": "Las monedas desaparecen en 14s. Recógelas antes de 2,5s para +1.\nEn la tienda, compara ofertas o guarda monedas para la siguiente arena.",
	},

	# --- Touch Controls & Editor ---
	"MOVER": {"en": "MOVE", "es": "MOVER"},
	"MIRAR": {"en": "AIM", "es": "APUNTAR"},
	"DASH": {"en": "DASH", "es": "DASH"},
	"ECO": {"en": "ECHO", "es": "ECO"},
	"FÚRIA": {"en": "FURY", "es": "FURIA"},
	"USAR / ROVER": {"en": "USE / ROVER", "es": "USAR / ROVER"},
	"RÁDIO": {"en": "RADIO", "es": "RADIO"},
	"USAR": {"en": "USE", "es": "USAR"},
	"ARMA": {"en": "WEAPON", "es": "ARMA"},
	"IR": {"en": "GO", "es": "IR"},
	"ATIVO": {"en": "ACTIVE", "es": "ACTIVO"},
	"SLOT 1": {"en": "SLOT 1", "es": "RANURA 1"},
	"SLOT 2": {"en": "SLOT 2", "es": "RANURA 2"},
	"SLOT 3": {"en": "SLOT 3", "es": "RANURA 3"},
	"ARRASTE OS BOTÕES • HUD CELULAR": {"en": "DRAG BUTTONS • MOBILE HUD", "es": "ARRASTRA LOS BOTONES • HUD MÓVIL"},
	"LAYOUT: ERGONÔMICO": {"en": "LAYOUT: ERGONOMIC", "es": "DISEÑO: ERGONÓMICO"},
	"LAYOUT: COMPACTO": {"en": "LAYOUT: COMPACT", "es": "DISEÑO: COMPACTO"},
	"LAYOUT: CANHOTO": {"en": "LAYOUT: LEFT-HANDED", "es": "DISEÑO: ZURDO"},
	"LAYOUT: PERSONALIZADO": {"en": "LAYOUT: CUSTOM", "es": "DISEÑO: PERSONALIZADO"},
	"PADRÃO": {"en": "DEFAULT", "es": "POR DEFECTO"},
	"SALVAR E FECHAR": {"en": "SAVE & CLOSE", "es": "GUARDAR Y CERRAR"},

	# --- HUD ---
	"TESTE": {"en": "TEST", "es": "PRUEBA"},
	"USADO": {"en": "USED", "es": "USADO"},
	"BOSS FINAL": {"en": "FINAL BOSS", "es": "JEFE FINAL"},
	"PASSAGEM LIBERADA": {"en": "PASSAGE OPEN", "es": "PASO DESPEJADO"},
	"DUNGEON / GUARDIÃO": {"en": "DUNGEON / GUARDIAN", "es": "MAZMORRA / GUARDIÁN"},
	"ATRASO: PERDE ITENS E 1/3 DAS MOEDAS": {
		"en": "LATE: LOSE ITEMS & 1/3 OF COINS",
		"es": "RETRASO: PIERDES OBJETOS Y 1/3 DE MONEDAS",
	},
	"EXTRAÇÃO DISPONÍVEL": {"en": "EXTRACTION AVAILABLE", "es": "EXTRACCIÓN DISPONIBLE"},
	"SIGA A SETA ATÉ O ROVER": {"en": "FOLLOW THE ARROW TO THE ROVER", "es": "SIGUE LA FLECHA HASTA EL ROVER"},
	"EMBARCAR": {"en": "BOARD", "es": "EMBARCAR"},
	"TOQUE EM IR": {"en": "TAP GO", "es": "TOCA IR"},
	"TOQUE EM ROVER": {"en": "TAP ROVER", "es": "TOCA ROVER"},
	"MARTE / EXPERIMENTAL": {"en": "MARS / EXPERIMENTAL", "es": "MARTE / EXPERIMENTAL"},
	"ARENA LIMPA": {"en": "ARENA CLEARED", "es": "ARENA DESPEJADA"},
	"O LOOT NO CHÃO FICA PARA TRÁS": {
		"en": "LOOT ON THE GROUND IS LEFT BEHIND",
		"es": "EL BOTÍN EN EL SUELO SE QUEDA ATRÁS",
	},
	"[E] EMBARCAR": {"en": "[E] BOARD", "es": "[E] EMBARCAR"},

	# --- Loja Orbital & Telas de Melhoria ---
	"LOJA ORBITAL": {"en": "ORBITAL SHOP", "es": "TIENDA ORBITAL"},
	"ARENA CONCLUÍDA  /  Prepare o traje para a próxima horda.": {
		"en": "ARENA CLEARED  /  Prepare your suit for the next wave.",
		"es": "ARENA COMPLETADA  /  Prepara el traje para la próxima oleada.",
	},
	"ARENA CONCLUÍDA": {"en": "ARENA CLEARED", "es": "ARENA COMPLETADA"},
	"Escolha uma melhoria para esta tentativa.": {
		"en": "Choose an upgrade for this run.",
		"es": "Elige una mejora para este intento.",
	},
	"MÓDULO": {"en": "MODULE", "es": "MÓDULO"},
	"Melhoria permanente\npara esta expedição.": {
		"en": "Permanent upgrade\nfor this expedition.",
		"es": "Mejora permanente\npara esta expedición.",
	},
	"SUPRIMENTOS": {"en": "SUPPLIES", "es": "SUMINISTROS"},
	"CARGA / [1] [2] [3]": {"en": "LOADOUT / [1] [2] [3]", "es": "CARGA / [1] [2] [3]"},
	"Dois slots disponíveis.\nItens são usados durante o combate.": {
		"en": "Two slots available.\nItems are used during combat.",
		"es": "Dos ranuras disponibles.\nLos objetos se usan en combate.",
	},
	"Passe o mouse para ver os detalhes.": {
		"en": "Hover over items to view details.",
		"es": "Pasa el cursor para ver detalles.",
	},
	"CONTINUAR PARA A EXTRAÇÃO   >": {
		"en": "PROCEED TO EXTRACTION   >",
		"es": "SEGUIR A LA EXTRACCIÓN   >",
	},
	"TROCAS ESGOTADAS": {"en": "NO REROLLS LEFT", "es": "SIN CAMBIOS"},
	"Troca apenas os módulos não comprados. Até duas trocas pagas; o desconto depende da sorte.": {
		"en": "Rerolls only unpurchased modules. Up to two paid rerolls; discounts depend on luck.",
		"es": "Cambia solo los módulos no comprados. Hasta dos cambios de pago; el descuento depende de la suerte.",
	},
	"INSTALADO": {"en": "INSTALLED", "es": "INSTALADO"},
	"Instalado nesta expedição.": {
		"en": "Installed for this expedition.",
		"es": "Instalado en esta expedición.",
	},
	"Moedas insuficientes para trocar as ofertas.": {
		"en": "Not enough coins to reroll offers.",
		"es": "Monedas insuficientes para cambiar las ofertas.",
	},
	"Novas ofertas. Trocar novamente custa mais; não há garantia de desconto.": {
		"en": "New offers. Rerolling again costs more; discounts are not guaranteed.",
		"es": "Nuevas ofertas. Volver a cambiar cuesta más; no hay descuento garantizado.",
	},
	"Moedas insuficientes.": {"en": "Not enough coins.", "es": "Monedas insuficientes."},
	"Seu traje já está reparado.": {
		"en": "Your suit is already at full health.",
		"es": "Tu traje ya está reparado.",
	},
	"O slot [3] está ocupado. Coloque o equipamento antes de comprar outro.": {
		"en": "Slot [3] is occupied. Deploy current gear before buying another.",
		"es": "La ranura [3] está ocupada. Coloca el equipo antes de comprar otro.",
	},
	"Os dois slots estão cheios. Use seus itens na próxima arena.": {
		"en": "Both slots are full. Use your items in the next arena.",
		"es": "Ambas ranuras están llenas. Usa tus objetos en la próxima arena.",
	},
	"Compra concluída.": {"en": "Purchase complete.", "es": "Compra completada."},
	"Carga cheia. Use [1] e [2] na próxima arena.": {
		"en": "Inventory full. Use [1] and [2] in the next arena.",
		"es": "Carga llena. Usa [1] y [2] en la próxima arena.",
	},
	"Colete itens e use [1] e [2] durante o combate.": {
		"en": "Collect items and press [1] or [2] during combat.",
		"es": "Recoge objetos y usa [1] o [2] durante el combate.",
	},
	"Vazio • exclusivo para equipamentos de chão.": {
		"en": "Empty • reserved for deployable ground gear.",
		"es": "Vacío • exclusivo para equipo desplegable.",
	},
	"Vida cheia.": {"en": "Full health.", "es": "Vida al máximo."},
	"Os dois slots estão cheios.": {"en": "Both slots are full.", "es": "Ambas ranuras están llenas."},
	"vazio": {"en": "empty", "es": "vacío"},
	"Embarque automático ao zerar. Comprar ou trocar ofertas não reinicia o prazo.": {
		"en": "Auto-boarding when timer hits zero. Buying or rerolling does not reset it.",
		"es": "Embarque automático al llegar a cero. Comprar o cambiar ofertas no reinicia el tiempo.",
	},

	# --- Loja Permanente / Atributos / Habilidades / Prestígio / Skins ---
	"LOJA": {"en": "SHOP", "es": "TIENDA"},
	"ATRIBUTOS": {"en": "ATTRIBUTES", "es": "ATRIBUTOS"},
	"HABILIDADES": {"en": "SKILLS", "es": "HABILIDADES"},
	"ARMAS": {"en": "WEAPONS", "es": "ARMAS"},
	"PRESTÍGIO": {"en": "PRESTIGE", "es": "PRESTIGIO"},
	"APARÊNCIA": {"en": "APPEARANCE", "es": "ASPECTO"},
	"REQUISITOS": {"en": "REQUIREMENTS", "es": "REQUISITOS"},
	"PRÓXIMO CICLO": {"en": "NEXT CYCLE", "es": "PRÓXIMO CICLO"},
	"+1 Prestígio · Limites básicos maiores.\nOs atributos de campo permanecem.": {
		"en": "+1 Prestige · Higher core caps.\nField attributes remain intact.",
		"es": "+1 Prestigio · Límites básicos mayores.\nLos atributos de campo se mantienen.",
	},
	"INICIAR NOVO CICLO": {"en": "START NEW CYCLE", "es": "INICIAR NUEVO CICLO"},
	"Bônus permanentes para todas as próximas runs. Moedas da arena são separadas.": {
		"en": "Permanent bonuses for all future runs. Arena coins are separate.",
		"es": "Bonificaciones permanentes para todas las futuras runs. Las monedas de arena son aparte.",
	},
	"CONFIRMAR PRESTÍGIO": {"en": "CONFIRM PRESTIGE", "es": "CONFIRMAR PRESTIGIO"},
	"CONFIRMAR RESET": {"en": "CONFIRM RESET", "es": "CONFIRMAR REINICIO"},
	"CANCELAR": {"en": "CANCEL", "es": "CANCELAR"},
	"Gastar 1.000 Coins e zerar os seis atributos básicos?\nVocê receberá 1 Prestígio. Os limites básicos e a dificuldade aumentarão.\nPerfuração, Bateria de Campo e SpaceCoin serão mantidos.": {
		"en": "Spend 1,000 Coins and reset the six core attributes?\nYou will gain 1 Prestige. Core caps and difficulty will increase.\nDrilling, Field Battery, and SpaceCoins will be kept.",
		"es": "¿Gastar 1.000 Coins y reiniciar los seis atributos básicos?\nRecibirás 1 Prestigio. Los límites básicos y la dificultad aumentarán.\nPerforación, Batería de Campo y SpaceCoins se conservarán.",
	},
	"ATUAL": {"en": "CURRENT", "es": "ACTUAL"},
	"PRÓXIMO NÍVEL": {"en": "NEXT LEVEL", "es": "SIGUIENTE NIVEL"},
	"NÍVEL MÁXIMO": {"en": "MAX LEVEL", "es": "NIVEL MÁXIMO"},
	"ADQUIRIDO": {"en": "OWNED", "es": "ADQUIRIDO"},
	"DISPONÍVEL": {"en": "AVAILABLE", "es": "DISPONIBLE"},
	"EQUIPADA": {"en": "EQUIPPED", "es": "EQUIPADA"},
	"ADQUIRIDA": {"en": "OWNED", "es": "ADQUIRIDA"},
	"FABRICAÇÃO": {"en": "CRAFTING", "es": "FABRICACIÓN"},
	"1 PRESTÍGIO": {"en": "1 PRESTIGE", "es": "1 PRESTIGIO"},
	"EQUIPAR": {"en": "EQUIP", "es": "EQUIPAR"},
	"VER FABRICAÇÃO": {"en": "VIEW CRAFTING", "es": "VER FABRICACIÓN"},
	"COMPRAR / 1 PRESTÍGIO": {"en": "BUY / 1 PRESTIGE", "es": "COMPRAR / 1 PRESTIGIO"},
	"Atrai Coins e itens de mais longe.": {
		"en": "Pulls Coins and drops from farther away.",
		"es": "Atrae Coins y objetos desde mayor distancia.",
	},
	"Disparos em todas as direções. Uma ativação por run.": {
		"en": "Fires in all directions. One activation per run.",
		"es": "Disparos en todas direcciones. Una activación por run.",
	},
	"Aparência para a próxima run.": {
		"en": "Suit appearance for the next run.",
		"es": "Aspecto para la próxima run.",
	},
	"Precisão contra um alvo.": {"en": "Precision against a single target.", "es": "Precisión contra un objetivo."},
	"Cinco chumbos. Forte de perto.": {
		"en": "Five pellets. Deadly at close range.",
		"es": "Cinco perdigones. Fuerte de cerca.",
	},
	"As melhorias entram em vigor na próxima run.": {
		"en": "Upgrades take effect on the next run.",
		"es": "Las mejoras entran en vigor en la próxima run.",
	},
	"SpaceCoin compra habilidades permanentes. Elas permanecem após o Prestígio.": {
		"en": "SpaceCoins buy permanent skills. They persist through Prestige.",
		"es": "Los SpaceCoins compran habilidades permanentes. Se conservan tras el Prestigio.",
	},
	"SpaceCoin desbloqueia equipamentos permanentes. Escolha a arma da próxima run.": {
		"en": "SpaceCoins unlock permanent gear. Choose your weapon for the next run.",
		"es": "Los SpaceCoins desbloquean equipo permanente. Elige tu arma para la próxima run.",
	},
	"Aparências cosméticas. Sua escolha fica salva para as próximas runs.": {
		"en": "Cosmetic appearances. Your selection is saved for future runs.",
		"es": "Aspectos cosméticos. Tu elección queda guardada para próximas runs.",
	},
	"Compra recusada: SpaceCoin insuficiente ou falha ao salvar.": {
		"en": "Purchase declined: insufficient SpaceCoins or save failed.",
		"es": "Compra rechazada: SpaceCoins insuficientes o error al guardar.",
	},
	"Compra recusada: SpaceCoin insuficiente, limite ou falha ao salvar.": {
		"en": "Purchase declined: insufficient SpaceCoins, cap reached, or save failed.",
		"es": "Compra rechazada: SpaceCoins insuficientes, límite alcanzado o error al guardar.",
	},
	"Compra recusada: saldo insuficiente, nível máximo ou falha ao salvar.": {
		"en": "Purchase declined: insufficient funds, max level, or save failed.",
		"es": "Compra rechazada: saldo insuficiente, nivel máximo o error al guardar.",
	},
	"Melhoria adquirida para a próxima run.": {
		"en": "Upgrade acquired for the next run.",
		"es": "Mejora adquirida para la próxima run.",
	},
	"Prestígio insuficiente ou falha ao salvar.": {
		"en": "Insufficient Prestige or save failed.",
		"es": "Prestigio insuficiente o error al guardar.",
	},
	"Aparência equipada.": {"en": "Appearance equipped.", "es": "Aspecto equipado."},
	"Reset recusado: requisitos incompletos ou falha ao salvar.": {
		"en": "Reset declined: unmet requirements or save failed.",
		"es": "Reinicio rechazado: requisitos incompletos o error al guardar.",
	},
	"+1 PRESTÍGIO • Atributos zerados. Um novo ciclo começa.": {
		"en": "+1 PRESTIGE • Attributes reset. A new cycle begins.",
		"es": "+1 PRESTIGIO • Atributos reiniciados. Comienza un nuevo ciclo.",
	},
	"Nenhum registro disponível.": {"en": "No entries available.", "es": "No hay registros disponibles."},
	"SEM REGISTROS": {"en": "NO ENTRIES", "es": "SIN REGISTROS"},

	# --- Skins, Habilidades & Atributos Permanentes ---
	"Astronauta": {"en": "Astronaut", "es": "Astronauta"},
	"Horizonte Azul 48px": {"en": "Horizon Blue 48px", "es": "Horizonte Azul 48px"},
	"\"Isso é uma lhama ou uma alpaca?\"": {
		"en": "\"Is that a llama or an alpaca?\"",
		"es": "\"¿Eso es una llama o una alpaca?\"",
	},
	"CAMPO MAGNÉTICO": {"en": "MAGNETIC FIELD", "es": "CAMPO MAGNÉTICO"},
	"+40 px de atração de moedas e itens por nível.": {
		"en": "+40 px coin and item pickup range per level.",
		"es": "+40 px de alcance de imán para monedas y objetos por nivel.",
	},
	"[F] Disparos automáticos em 360° por 6 s. Uma ativação por run.": {
		"en": "[F] Auto-fire 360° bursts for 6 s. One activation per run.",
		"es": "[F] Disparos automáticos en 360° durante 6 s. Una activación por run.",
	},
	"BLINDAGEM": {"en": "ARMOR PLATING", "es": "BLINDAJE"},
	"+1 de vida máxima por nível": {"en": "+1 max health per level", "es": "+1 de vida máxima por nivel"},
	"NÚCLEO DE PLASMA": {"en": "PLASMA CORE", "es": "NÚCLEO DE PLASMA"},
	"+10% de dano inicial por nível": {"en": "+10% base damage per level", "es": "+10 % de daño inicial por nivel"},
	"GATILHO REFINADO": {"en": "HAIR TRIGGER", "es": "GATILLO REFINADO"},
	"+4% de cadência inicial por nível": {"en": "+4% base fire rate per level", "es": "+4 % de cadencia inicial por nivel"},
	"BOTAS ORBITAIS": {"en": "ORBITAL BOOTS", "es": "BOTAS ORBITALES"},
	"Movimento com retornos menores": {
		"en": "Movement speed with diminishing returns",
		"es": "Velocidad de movimiento con rendimientos decrecientes",
	},
	"PROPULSOR AUXILIAR": {"en": "AUXILIARY THRUSTER", "es": "PROPULSOR AUXILIAR"},
	"Reduz a recarga sem zerá-la": {
		"en": "Reduces dash cooldown without zeroing it",
		"es": "Reduce la recarga del dash sin anularla",
	},
	"RESERVA TEMPORAL": {"en": "TEMPORAL RESERVE", "es": "RESERVA TEMPORAL"},
	"Aumenta o tempo das arenas com cronômetro.": {
		"en": "Increases the clock on timed arenas.",
		"es": "Aumenta el tiempo de las arenas con cronómetro.",
	},
	"PERFURAÇÃO": {"en": "PIERCING", "es": "PERFORACIÓN"},
	"Tiros causam mais dano a depósitos de minério.": {
		"en": "Shots deal extra damage to ore deposits.",
		"es": "Los disparos infligen más daño a los depósitos de mena.",
	},
	"BATERIA DE CAMPO": {"en": "FIELD BATTERY", "es": "BATERÍA DE CAMPO"},
	"Minas, torretas e balizas ficam ativas por mais tempo.": {
		"en": "Mines, turrets, and beacons stay active longer.",
		"es": "Minas, torretas y balizas permanecen activas más tiempo.",
	},

	# --- Menu Teste de Arenas ---
	"TESTE / MINIBOSSES E BOSSES": {"en": "TEST / MINIBOSSES & BOSSES", "es": "PRUEBA / MINIJEFES Y JEFES"},
	"Prévia jogável. Sem Coins, SpaceCoin ou recorde. Equipamento de chão: tecla [3].": {
		"en": "Playable preview. No Coins, SpaceCoins, or best score. Ground gear: key [3].",
		"es": "Vista previa jugable. Sin Coins, SpaceCoins ni récord. Equipo de suelo: tecla [3].",
	},
	"MINA ORBITAL": {"en": "ORBITAL MINE", "es": "MINA ORBITAL"},
	"TORRETA": {"en": "TURRET", "es": "TORRETA"},
	"BALIZA DE CONTENÇÃO": {"en": "CONTAINMENT BEACON", "es": "BALIZA DE CONTENCIÓN"},
	"INVULNERÁVEL": {"en": "INVULNERABLE", "es": "INVULNERABLE"},
	"MINIBOSS": {"en": "MINIBOSS", "es": "MINIJEFE"},
	"BOSS": {"en": "BOSS", "es": "JEFE"},
	"01 MARTE / COLÔNIA": {"en": "01 MARS / COLONY", "es": "01 MARTE / COLONIA"},
	"02 MARTE / PEDREIRA": {"en": "02 MARS / QUARRY", "es": "02 MARTE / CANTERA"},
	"03 MARTE / HANGARES": {"en": "03 MARS / HANGARS", "es": "03 MARTE / HANGARES"},
	"04 MARTE / REATOR": {"en": "04 MARS / REACTOR", "es": "04 MARTE / REACTOR"},
	"05 JÚPITER / DOCAS": {"en": "05 JUPITER / DOCKS", "es": "05 JÚPITER / MUELLES"},
	"06 JÚPITER / RELÉS": {"en": "06 JUPITER / RELAYS", "es": "06 JÚPITER / RELÉS"},
	"07 JÚPITER / OLHO": {"en": "07 JUPITER / EYE", "es": "07 JÚPITER / OJO"},
	"08 JÚPITER / CORAÇÃO": {"en": "08 JUPITER / HEART", "es": "08 JÚPITER / CORAZÓN"},
	"09 NETUNO / POSTO": {"en": "09 NEPTUNE / OUTPOST", "es": "09 NEPTUNO / PUESTO"},
	"10 NETUNO / GEADA": {"en": "10 NEPTUNE / FROSTFIELDS", "es": "10 NEPTUNO / ESCARCHA"},
	"11 NETUNO / VENTOS": {"en": "11 NEPTUNE / WINDWAYS", "es": "11 NEPTUNO / VIENTOS"},
	"12 NETUNO / NÚCLEO": {"en": "12 NEPTUNE / STORM CORE", "es": "12 NEPTUNO / NÚCLEO"},
	"13 NEXO / ARGOS": {"en": "13 NEXUS / ARGOS", "es": "13 NEXO / ARGOS"},

	# --- Status de Salvamento e Armazenamento ---
	"PROGRESSO NÃO SALVO / ESC": {"en": "UNSAVED PROGRESS / ESC", "es": "PROGRESO NO GUARDADO / ESC"},
	"Progresso ainda não salvo": {"en": "Unsaved progress", "es": "Progreso aún no guardado"},
	"CONTINUAR JOGANDO": {"en": "KEEP PLAYING", "es": "SEGUIR JUGANDO"},
	"SAIR MESMO ASSIM": {"en": "QUIT ANYWAY", "es": "SALIR DE TODOS MODOS"},
	"SESSÃO TEMPORÁRIA / progresso não será salvo. Arquivos anteriores preservados.": {
		"en": "TEMPORARY SESSION / progress will not be saved. Previous files preserved.",
		"es": "SESIÓN TEMPORAL / el progreso no se guardará. Archivos previos conservados.",
	},
	"RECOMPENSAS PENDENTES / o jogo tentará salvar novamente.": {
		"en": "REWARDS PENDING / the game will retry saving.",
		"es": "RECOMPENSAS PENDIENTES / el juego volverá a intentar guardar.",
	},
	"FALHA AO SALVAR / compras não confirmadas foram revertidas.": {
		"en": "SAVE FAILED / unconfirmed purchases were reverted.",
		"es": "ERROR AL GUARDAR / las compras no confirmadas se revirtieron.",
	},
	"SESSÃO TEMPORÁRIA / ESC": {"en": "TEMPORARY SESSION / ESC", "es": "SESIÓN TEMPORAL / ESC"},
	"PERFIL RECUPERADO / ESC": {"en": "PROFILE RECOVERED / ESC", "es": "PERFIL RECUPERADO / ESC"},
	"O progresso desta run será gravado ao encerrá-la.": {
		"en": "This run's progress will be saved when it ends.",
		"es": "El progreso de esta run se guardará al terminarla.",
	},
	"A gravação automática não foi concluída. Sair agora pode perder alterações desta sessão.": {
		"en": "Auto-save has not finished yet. Quitting now may lose changes from this session.",
		"es": "El guardado automático no ha finalizado. Salir ahora puede perder cambios de esta sesión.",
	},
	"Perfil recuperado de um backup. O arquivo anterior será preservado.": {
		"en": "Profile recovered from a backup. The previous file will be preserved.",
		"es": "Perfil recuperado de una copia de seguridad. El archivo anterior se conservará.",
	},
	"Save de uma versão mais nova. Sessão temporária; arquivo preservado.": {
		"en": "Save from a newer version. Temporary session; original file preserved.",
		"es": "Partida de una versión más reciente. Sesión temporal; archivo conservado.",
	},
	"Não foi possível recuperar o perfil. Sessão temporária; arquivos preservados.": {
		"en": "Could not recover profile. Temporary session; files preserved.",
		"es": "No se pudo recuperar el perfil. Sesión temporal; archivos conservados.",
	},
	"Save de uma versão mais nova. Arquivo preservado.": {
		"en": "Save from a newer version. Original file preserved.",
		"es": "Partida de una versión más reciente. Archivo conservado.",
	},
	"Perfil salvo.": {"en": "Profile saved.", "es": "Perfil guardado."},
	"Falha ao salvar. Verifique o armazenamento.": {
		"en": "Save failed. Check storage.",
		"es": "Error al guardar. Revisa el almacenamiento.",
	},

	# --- Prólogo, Epílogo & Créditos (story_panels.gd) ---
	"TRANSMISSÃO ORBITAL  //  ESTAÇÃO ÚLTIMA ÓRBITA": {
		"en": "ORBITAL TRANSMISSION  //  LAST ORBIT STATION",
		"es": "TRANSMISIÓN ORBITAL  //  ESTACIÓN ÚLTIMA ÓRBITA",
	},
	"PRÓLOGO: MISSÃO HORIZONTE": {"en": "PROLOGUE: MISSION HORIZON", "es": "PRÓLOGO: MISIÓN HORIZONTE"},
	"A nave-mãe Horizonte silenciou depois de cruzar o cinturão externo. Sem rota direta de volta à Terra, a Estação Última Órbita é o último posto operacional no setor.": {
		"en": "The mothership Horizon went silent after crossing the outer belt. With no direct route back to Earth, Last Orbit Station is the final operational outpost in the sector.",
		"es": "La nave nodriza Horizonte guardó silencio tras cruzar el cinturón exterior. Sin ruta directa de regreso a la Tierra, la Estación Última Órbita es el último puesto operativo del sector.",
	},
	"Três autômatos mantêm o convés vivo: Andrezam na Bancada, M8 no Armeiro e Zeka no bar Último Turno. Eles precisam de você para recuperar minérios, diagramas, páginas do Diário do Viajante e pergaminhos de Urano.": {
		"en": "Three automatons keep the deck alive: Andrezam at the Workbench, M8 at the Armory, and Zeka at the Last Shift bar. They need you to recover ores, blueprints, Traveler's Diary pages, and Uranus scrolls.",
		"es": "Tres autómatas mantienen la cubierta viva: Andrezam en el Banco, M8 en la Armería y Zeka en el bar Último Turno. Te necesitan para recuperar menas, planos, páginas del Diario del Viajero y pergaminos de Urano.",
	},
	"Rota oficial da campanha: Marte (Ato I) → Júpiter (Ato II) → Netuno (Ato II) → Nexo de Argos (Ato III). Sobreviva às hordas, extraia com segurança e fortaleça seu traje entre órbitas.": {
		"en": "Official campaign route: Mars (Act I) → Jupiter (Act II) → Neptune (Act II) → Nexus of Argos (Act III). Survive the hordes, extract safely, and upgrade your suit between orbits.",
		"es": "Ruta oficial de la campaña: Marte (Acto I) → Júpiter (Acto II) → Neptuno (Acto II) → Nexo de Argos (Acto III). Sobrevive a las hordas, extrae con seguridad y mejora tu traje entre órbitas.",
	},
	"EPÍLOGO // ÓRBITA ESTABILIZADA": {"en": "EPILOGUE // ORBIT STABILIZED", "es": "EPÍLOGO // ÓRBITA ESTABILIZADA"},
	"Com o setor liberado e os dados da Missão Horizonte transmitidos à Estação Última Órbita, Andrezam, M8 e Zeka celebram seu retorno — mas o sinal profundo de Argos continua ecoando além do Nexo.": {
		"en": "With the sector cleared and Mission Horizon data transmitted to Last Orbit Station, Andrezam, M8, and Zeka celebrate your return — yet Argos's deep signal keeps echoing beyond the Nexus.",
		"es": "Con el sector despejado y los datos de Misión Horizonte transmitidos a la Estación Última Órbita, Andrezam, M8 y Zeka celebran tu regreso — pero la señal profunda de Argos sigue resonando más allá del Nexo.",
	},
	"VER CRÉDITOS": {"en": "VIEW CREDITS", "es": "VER CRÉDITOS"},
	"1º LUGAR GAME JAM+  •  FASE DE INCUBAÇÃO 2026  •  VERSÃO 0.4.10": {
		"en": "1ST PLACE GAME JAM+  •  INCUBATION 2026  •  VERSION 0.4.10",
		"es": "1.º LUGAR GAME JAM+  •  FASE DE INCUBACIÓN 2026  •  VERSIÓN 0.4.10",
	},
	"DIREÇÃO, GAME DESIGN & ENGENHARIA": {
		"en": "DIRECTION, GAME DESIGN & ENGINEERING",
		"es": "DIRECCIÓN, DISEÑO DE JUEGO E INGENIERÍA",
	},
	"Equipe Noctir / Honorato1337": {"en": "Team Noctir / Honorato1337", "es": "Equipo Noctir / Honorato1337"},
	"DIREÇÃO DE ARTE & PIXEL ART": {"en": "ART DIRECTION & PIXEL ART", "es": "DIRECCIÓN DE ARTE Y PIXEL ART"},
	"Sprites Autorais Noctir (Marte, Júpiter, Netuno, Nexo & Space Rig)": {
		"en": "Noctir Original Sprites (Mars, Jupiter, Neptune, Nexus & Space Rig)",
		"es": "Sprites Originales Noctir (Marte, Júpiter, Neptuno, Nexo y Space Rig)",
	},
	"NARRATIVA & UNIVERSO": {"en": "NARRATIVE & LORE", "es": "NARRATIVA Y UNIVERSO"},
	"Missão Horizonte, Diário do Viajante, Documentos de Urano & Estação Última Órbita": {
		"en": "Mission Horizon, Traveler's Diary, Uranus Documents & Last Orbit Station",
		"es": "Misión Horizonte, Diario del Viajero, Documentos de Urano y Estación Última Órbita",
	},
	"TRILHA SONORA & DESIGN DE SOM": {
		"en": "SOUNDTRACK & SOUND DESIGN",
		"es": "BANDA SONORA Y DISEÑO DE SONIDO",
	},
	"Composição Original & Síntese Procedural de Combate / Robôs": {
		"en": "Original Score & Procedural Combat / Robot Voice Synthesis",
		"es": "Composición Original y Síntesis Procedural de Combate / Robots",
	},
	"MOTOR & TECNOLOGIA": {"en": "ENGINE & TECH", "es": "MOTOR Y TECNOLOGÍA"},
	"Godot Engine 4.8 Standard (GDScript / gl_compatibility)": {
		"en": "Godot Engine 4.8 Standard (GDScript / gl_compatibility)",
		"es": "Godot Engine 4.8 Standard (GDScript / gl_compatibility)",
	},
	"AGRADECIMENTOS ESPECIAIS": {"en": "SPECIAL THANKS", "es": "AGRADECIMIENTOS ESPECIALES"},
	"Game Jam+, mentores da Incubação e todos os pilotos de teste": {
		"en": "Game Jam+, Incubation mentors, and all playtest pilots",
		"es": "Game Jam+, mentores de la Incubación y todos los pilotos de prueba",
	},
	"REVER PRÓLOGO": {"en": "REPLAY PROLOGUE", "es": "VER PRÓLOGO DE NUEVO"},
	"ONE MORE ORBIT — EQUIPE & HISTÓRIA": {
		"en": "ONE MORE ORBIT — TEAM & STORY",
		"es": "ONE MORE ORBIT — EQUIPO E HISTORIA",
	},
	"Vencedor em 1º lugar na Game Jam+ • Build de Incubação v0.4.10\nDesenvolvido em Godot 4.8 Standard (GDScript / gl_compatibility).\n\nEquipe Noctir (Honorato1337): Programação, Game Design, Pixel Art, Narrativa e Áudio.\nCampanha oficial: Marte (Ato I) → Júpiter (Ato II) → Netuno (Ato II) → Nexo de Argos (Ato III).": {
		"en": "1st Place Winner at Game Jam+ • Incubation Build v0.4.10\nBuilt with Godot 4.8 Standard (GDScript / gl_compatibility).\n\nTeam Noctir (Honorato1337): Programming, Game Design, Pixel Art, Narrative, and Audio.\nOfficial campaign: Mars (Act I) → Jupiter (Act II) → Neptune (Act II) → Nexus of Argos (Act III).",
		"es": "Ganador del 1.º puesto en Game Jam+ • Build de Incubación v0.4.10\nDesarrollado en Godot 4.8 Standard (GDScript / gl_compatibility).\n\nEquipo Noctir (Honorato1337): Programación, Diseño, Pixel Art, Narrativa y Audio.\nCampaña oficial: Marte (Acto I) → Júpiter (Acto II) → Neptuno (Acto II) → Nexo de Argos (Acto III).",
	},
	"VER CRÉDITOS COMPLETOS": {"en": "VIEW FULL CREDITS", "es": "VER CRÉDITOS COMPLETOS"},

	# --- HUD, Chances & Mensagens de Save ---
	"Chances": {"en": "Chances", "es": "Oportunidades"},
	"CHANCES": {"en": "CHANCES", "es": "OPORTUNIDADES"},
	"TEMPO": {"en": "TIME", "es": "TIEMPO"},
	"HORDA": {"en": "WAVE", "es": "OLEADA"},
	"CONTRATO": {"en": "CONTRACT", "es": "CONTRATO"},
	"FASE": {"en": "PHASE", "es": "FASE"},
	"ESCOLHER SLOT DO ITEM": {"en": "CHOOSE ITEM SLOT", "es": "ELEGIR RANURA DEL OBJETO"},
	"TROCAR EQUIPAMENTO": {"en": "SWAP GEAR", "es": "CAMBIAR EQUIPO"},
	"BÔNUS DE 1ª EXPEDIÇÃO: +30 COINS • +1 SPACECOIN • DIAGRAMA ESPINGARDA": {
		"en": "1ST EXPEDITION BONUS: +30 COINS • +1 SPACECOIN • SHOTGUN BLUEPRINT",
		"es": "BONO DE 1.ª EXPEDICIÓN: +30 COINS • +1 SPACECOIN • PLANO ESCOPETA",
	},
	"Falha ao salvar. Verifique o armazenamento antes de sair.": {
		"en": "Save failed. Check storage before exiting.",
		"es": "Error al guardar. Verifica el almacenamiento antes de salir.",
	},

	# --- Tela de Viagem ---
	"TRAVESSIA DE ": {"en": "CROSSING ", "es": "TRAVESÍA DE "},
	"EM ÓRBITA": {"en": "IN ORBIT", "es": "EN ÓRBITA"},
	"ROVER / ARENA %02d > %02d": {"en": "ROVER / ARENA %02d > %02d", "es": "ROVER / ARENA %02d > %02d"},
	"%s > %s / FOGUETE": {"en": "%s > %s / ROCKET", "es": "%s > %s / COHETE"},
	"EXPEDIÇÃO CONCLUÍDA / RETORNO À ÓRBITA": {
		"en": "EXPEDITION COMPLETE / RETURNING TO ORBIT",
		"es": "EXPEDICIÓN COMPLETADA / REGRESO A LA ÓRBITA",
	},
	"PERCURSO TERRESTRE": {"en": "SURFACE TRANSIT", "es": "RECORRIDO TERRESTRE"},
	"TRANSFERÊNCIA ORBITAL": {"en": "ORBITAL TRANSFER", "es": "TRANSFERENCIA ORBITAL"},
}
