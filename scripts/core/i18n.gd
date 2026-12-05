extends RefCounted

const LOCALES := ["pt", "en", "es", "fr"]
const LOCALE_NAMES := {
	"pt": "PORTUGUÊS",
	"en": "ENGLISH",
	"es": "ESPAÑOL",
	"fr": "FRANÇAIS",
}

const CATALOG: Dictionary = {
	# --- Boot / Fotossensibilidade / Idioma ---
	"ESCOLHA SEU IDIOMA": {"en": "CHOOSE YOUR LANGUAGE", "es": "ELIGE TU IDIOMA", "fr": "CHOISISSEZ VOTRE LANGUE"},
	"Você poderá alterar o idioma a qualquer momento em CONFIGURAÇÕES.": {
		"en": "You can change the language anytime in SETTINGS.",
		"es": "Puedes cambiar el idioma en cualquier momento en AJUSTES.",
		"fr": "Vous pouvez changer la langue à tout moment dans PARAMÈTRES.",
	},
	"AVISO DE FOTOSSENSIBILIDADE": {"en": "PHOTOSENSITIVITY WARNING", "es": "AVISO DE FOTOSENSIBILIDAD", "fr": "AVERTISSEMENT DE PHOTOSENSIBILITÉ"},
	"Este jogo contém luzes piscantes, clarões de combate e efeitos visuais intensos que podem causar desconforto em pessoas com epilepsia fotossensível.\n\nVocê pode reduzir ou desligar o tremor de câmera a qualquer momento no menu AJUSTES.": {
		"en": "This game contains flashing lights, combat flashes, and intense visual effects that may cause discomfort for people with photosensitive epilepsy.\n\nYou can reduce or disable screen shake anytime in the SETTINGS menu.",
		"es": "Este juego contiene luces parpadeantes, destellos de combate y efectos visuales intensos que pueden causar molestias a personas con epilepsia fotosensible.\n\nPuedes reducir o desactivar la vibración de cámara en cualquier momento en AJUSTES.",
		"fr": "Ce jeu contient des lumières clignotantes, des flashs de combat et des effets visuels intenses pouvant gêner les personnes souffrant d'épilepsie photosensible.\n\nVous pouvez réduire ou désactiver les secousses de caméra à tout moment dans PARAMÈTRES.",
	},
	"Pressione qualquer tecla ou clique para continuar": {
		"en": "Press any key or click to continue",
		"es": "Pulsa cualquier tecla o haz clic para continuar",
		"fr": "Appuyez sur une touche ou cliquez pour continuer",
	},

	# --- Menu Principal ---
	"ENTRAR NA ESTAÇÃO": {"en": "ENTER STATION", "es": "ENTRAR A LA ESTACIÓN", "fr": "ENTRER DANS LA STATION"},
	"TREINAMENTO": {"en": "TRAINING", "es": "ENTRENAMIENTO", "fr": "ENTRAÎNEMENT"},
	"CONFIGURAÇÕES": {"en": "SETTINGS", "es": "AJUSTES", "fr": "PARAMÈTRES"},
	"SAIR": {"en": "QUIT", "es": "SALIR", "fr": "QUITTER"},
	"VOLTAR": {"en": "BACK", "es": "VOLVER", "fr": "RETOUR"},
	"VOLTAR AO MENU": {"en": "BACK TO MENU", "es": "VOLVER AL MENÚ", "fr": "RETOUR AU MENU"},
	"<   VOLTAR AO MENU": {"en": "<   BACK TO MENU", "es": "<   VOLVER AL MENÚ", "fr": "<   RETOUR AU MENU"},
	"< VOLTAR AO MENU": {"en": "< BACK TO MENU", "es": "< VOLVER AL MENÚ", "fr": "< RETOUR AU MENU"},

	# --- Pausa / Morte / Resultado / Dificuldade ---
	"PAUSA": {"en": "PAUSED", "es": "PAUSA", "fr": "PAUSE"},
	"SINAL EM ESPERA": {"en": "SIGNAL ON STANDBY", "es": "SEÑAL EN ESPERA", "fr": "SIGNAL EN ATTENTE"},
	"ESC  ·  CONTINUAR": {"en": "ESC  ·  RESUME", "es": "ESC  ·  CONTINUAR", "fr": "ESC  ·  REPRENDRE"},
	"CONTINUAR": {"en": "RESUME", "es": "CONTINUAR", "fr": "REPRENDRE"},
	"RESUMO DA RUN": {"en": "RUN SUMMARY", "es": "RESUMEN DE LA RUN", "fr": "RÉSUMÉ DE LA RUN"},
	"TENTAR NOVAMENTE": {"en": "TRY AGAIN", "es": "REINTENTAR", "fr": "RÉESSAYER"},
	"VOCÊ CAIU": {"en": "YOU FELL", "es": "HAS CAÍDO", "fr": "VOUS ÊTES TOMBÉ"},
	"SINAL INTERROMPIDO": {"en": "SIGNAL LOST", "es": "SEÑAL INTERRUMPIDA", "fr": "SIGNAL INTERROMPU"},
	"2 DE 3 CHANCES RESTANTES NA RUN": {"en": "2 OF 3 RUN CHANCES LEFT", "es": "2 DE 3 OPORTUNIDADES RESTANTES", "fr": "2 SUR 3 CHANCES RESTANTES"},
	"USAR UMA CHANCE": {"en": "USE A CHANCE", "es": "USAR OPORTUNIDAD", "fr": "UTILISER UNE CHANCE"},
	"Volte com vida cheia e 3 s de proteção.": {"en": "Return with full health and 3 s protection.", "es": "Vuelve con vida al máximo y 3 s de escudo.", "fr": "Revenez avec toute votre vie et 3 s de protection."},
	"Encerrar guarda o progresso do Loop.": {"en": "Ending saves your Loop progress.", "es": "Terminar guarda el progreso del Bucle.", "fr": "Quitter sauvegarde votre progression de Boucle."},
	"RELATÓRIO DA EXPEDIÇÃO": {"en": "EXPEDITION REPORT", "es": "INFORME DE EXPEDICIÓN", "fr": "RAPPORT D'EXPÉDITION"},
	"SÓ MAIS UMA VEZ?": {"en": "ONE MORE TRY?", "es": "¿SOLO UNA MÁS?", "fr": "ENCORE UNE FOIS ?"},
	"A janela de extração fechou.": {"en": "The extraction window closed.", "es": "La ventana de extracción se cerró.", "fr": "La fenêtre d'extraction s'est fermée."},
	"PONTOS": {"en": "SCORE", "es": "PUNTOS", "fr": "SCORE"},
	"RECORDE": {"en": "BEST", "es": "RÉCORD", "fr": "RECORD"},
	"ABATES": {"en": "KILLS", "es": "BAJAS", "fr": "ÉLIMINATIONS"},
	"ARENA": {"en": "ARENA", "es": "ARENA", "fr": "ARÈNE"},
	"TEMPO DE MISSÃO   00:00": {"en": "MISSION TIME   00:00", "es": "TIEMPO DE MISIÓN   00:00", "fr": "TEMPS DE MISSION   00:00"},
	"+0 COINS PERMANENTES / SALDO 0\nProgresso para o próximo coin: 0/100 pontos": {
		"en": "+0 PERMANENT COINS / BALANCE 0\nProgress to next coin: 0/100 score",
		"es": "+0 MONEDAS PERMANENTES / SALDO 0\nProgreso al siguiente coin: 0/100 pts",
		"fr": "+0 PIÈCES PERMANENTES / SOLDE 0\nProgrès prochaine pièce : 0/100 pts",
	},
	"MAIS UMA RUN": {"en": "ONE MORE RUN", "es": "OTRA RUN", "fr": "UNE AUTRE RUN"},
	"MELHORIAS": {"en": "UPGRADES", "es": "MEJORAS", "fr": "AMÉLIORATIONS"},
	"INICIAR EXPEDIÇÃO": {"en": "START EXPEDITION", "es": "INICIAR EXPEDICIÓN", "fr": "LANCER L'EXPÉDITION"},
	"EXPEDIÇÃO / 13 ARENAS": {"en": "EXPEDITION / 13 ARENAS", "es": "EXPEDICIÓN / 13 ARENAS", "fr": "EXPÉDITION / 13 ARÈNES"},
	"SOBREVIVÊNCIA / INFINITO": {"en": "SURVIVAL / ENDLESS", "es": "SUPERVIVENCIA / INFINITO", "fr": "SURVIE / INFINI"},
	"Escolha a dificuldade desta run. Você terá 3 chances por run.": {
		"en": "Choose this run's difficulty. You will have 3 chances per run.",
		"es": "Elige la dificultad de esta run. Tendrás 3 oportunidades por run.",
		"fr": "Choisissez la difficulté de cette run. Vous aurez 3 chances par run.",
	},
	"Multiplicador aplicado aos Coins da loja permanente.": {
		"en": "Multiplier applied to permanent shop Coins.",
		"es": "Multiplicador aplicado a las Coins de la tienda permanente.",
		"fr": "Multiplicateur appliqué aux Coins de la boutique permanente.",
	},
	"FÁCIL": {"en": "EASY", "es": "FÁCIL", "fr": "FACILE"},
	"MÉDIO": {"en": "MEDIUM", "es": "MEDIO", "fr": "MOYEN"},
	"DIFÍCIL": {"en": "HARD", "es": "DIFÍCIL", "fr": "DIFFICILE"},

	# --- Configurações & Conforto ---
	"Áudio, vídeo e controles.": {"en": "Audio, video and controls.", "es": "Audio, vídeo y controles.", "fr": "Audio, vidéo et commandes."},
	"Os ajustes são salvos automaticamente.": {"en": "Settings are saved automatically.", "es": "Los ajustes se guardan automáticamente.", "fr": "Les réglages sont enregistrés automatiquement."},
	"Áudio": {"en": "Audio", "es": "Audio", "fr": "Audio"},
	"Vídeo": {"en": "Video", "es": "Vídeo", "fr": "Vidéo"},
	"Controles": {"en": "Controls", "es": "Controles", "fr": "Commandes"},
	"Desenvolvedor": {"en": "Developer", "es": "Desarrollador", "fr": "Développeur"},
	"GERAL": {"en": "MASTER", "es": "GENERAL", "fr": "GÉNÉRAL"},
	"MÚSICAS": {"en": "MUSIC", "es": "MÚSICA", "fr": "MUSIQUE"},
	"EFEITOS": {"en": "SFX", "es": "EFECTOS", "fr": "EFFETS"},
	"INTERFACE": {"en": "UI", "es": "INTERFAZ", "fr": "INTERFACE"},
	"MUDO: DESATIVADO": {"en": "MUTE: OFF", "es": "SILENCIO: NO", "fr": "MUET : NON"},
	"TESTAR EFEITOS": {"en": "TEST SFX", "es": "PROBAR EFECTOS", "fr": "TESTER LES EFFETS"},
	"RESOLUÇÃO": {"en": "RESOLUTION", "es": "RESOLUCIÓN", "fr": "RÉSOLUTION"},
	"TELA / COMPUTADOR": {"en": "DISPLAY / DESKTOP", "es": "PANTALLA / PC", "fr": "ÉCRAN / BUREAU"},
	"TELA CHEIA": {"en": "FULLSCREEN", "es": "PANTALLA COMPLETA", "fr": "PLEIN ÉCRAN"},
	"PERSONALIZAR HUD": {"en": "CUSTOMIZE HUD", "es": "PERSONALIZAR HUD", "fr": "PERSONNALISER LE HUD"},
	"MOVER: WASD / TIRO: SETAS": {"en": "MOVE: WASD / AIM: ARROWS", "es": "MOVER: WASD / TIRO: FLECHAS", "fr": "BOUGER : WASD / VISER : FLÈCHES"},
	"MOVER: SETAS / TIRO: WASD": {"en": "MOVE: ARROWS / AIM: WASD", "es": "MOVER: FLECHAS / TIRO: WASD", "fr": "BOUGER : FLÈCHES / VISER : WASD"},
	"TOQUE: AUTOMÁTICO": {"en": "TOUCH: AUTO", "es": "TÁCTIL: AUTO", "fr": "TACTILE : AUTO"},
	"TOQUE: ATIVADO": {"en": "TOUCH: ON", "es": "TÁCTIL: SÍ", "fr": "TACTILE : OUI"},
	"TOQUE: DESATIVADO": {"en": "TOUCH: OFF", "es": "TÁCTIL: NO", "fr": "TACTILE : NON"},
	"Andar: esquerda": {"en": "Move: left", "es": "Mover: izquierda", "fr": "Bouger : gauche"},
	"Andar: direita": {"en": "Move: right", "es": "Mover: derecha", "fr": "Bouger : droite"},
	"Andar: cima": {"en": "Move: up", "es": "Mover: arriba", "fr": "Bouger : haut"},
	"Andar: baixo": {"en": "Move: down", "es": "Mover: abajo", "fr": "Bouger : bas"},
	"Tiro: esquerda": {"en": "Aim: left", "es": "Disparo: izquierda", "fr": "Tir : gauche"},
	"Tiro: direita": {"en": "Aim: right", "es": "Disparo: derecha", "fr": "Tir : droite"},
	"Tiro: cima": {"en": "Aim: up", "es": "Disparo: arriba", "fr": "Tir : haut"},
	"Tiro: baixo": {"en": "Aim: down", "es": "Disparo: abajo", "fr": "Tir : bas"},
	"Atirar / mouse": {"en": "Fire / mouse", "es": "Disparar / ratón", "fr": "Tirer / souris"},
	"Dash": {"en": "Dash", "es": "Dash", "fr": "Dash"},
	"Eco": {"en": "Echo", "es": "Eco", "fr": "Écho"},
	"Extrair": {"en": "Extract", "es": "Extraer", "fr": "Extraire"},
	"Pausa": {"en": "Pause", "es": "Pausa", "fr": "Pause"},
	"Reiniciar": {"en": "Restart", "es": "Reiniciar", "fr": "Redémarrer"},
	"Item 1": {"en": "Item 1", "es": "Objeto 1", "fr": "Objet 1"},
	"Item 2": {"en": "Item 2", "es": "Objeto 2", "fr": "Objet 2"},
	"Equipamento": {"en": "Equipment", "es": "Equipo", "fr": "Équipement"},
	"Berserk": {"en": "Berserk", "es": "Berserk", "fr": "Berserk"},
	"Trocar arma": {"en": "Swap weapon", "es": "Cambiar arma", "fr": "Changer d'arme"},
	"Comunicador experimental": {"en": "Experimental radio", "es": "Radio experimental", "fr": "Radio expérimentale"},
	"Informações / inspeção": {"en": "Run info / inspect", "es": "Info / inspección", "fr": "Infos / inspection"},
	"No celular, a tela é ajustada automaticamente em paisagem.": {
		"en": "On mobile, the screen adjusts automatically to landscape.",
		"es": "En móvil, la pantalla se ajusta automáticamente en horizontal.",
		"fr": "Sur mobile, l'écran s'ajuste automatiquement en mode paysage.",
	},
	"JOYSTICK: analógico esquerdo move / direito mira e atira.\nA: Dash / LB: Eco / LT: Berserk / Y,B: itens / RB: equipamento / X: extrair / Start: pausa": {
		"en": "CONTROLLER: left stick moves / right stick aims & fires.\nA: Dash / LB: Echo / LT: Berserk / Y,B: items / RB: gear / X: extract / Start: pause",
		"es": "MANDO: stick izquierdo mueve / derecho apunta y dispara.\nA: Dash / LB: Eco / LT: Berserk / Y,B: objetos / RB: equipo / X: extraer / Start: pausa",
		"fr": "MANETTE : stick gauche bouge / droit vise et tire.\nA : Dash / LB : Écho / LT : Berserk / Y,B : objets / RB : équipement / X : extraire / Start : pause",
	},
	"IDIOMA / LANGUAGE": {"en": "LANGUAGE / IDIOMA", "es": "IDIOMA / LANGUAGE", "fr": "LANGUE / LANGUAGE"},
	"CONFORTO VISUAL": {"en": "VISUAL COMFORT", "es": "CONFORT VISUAL", "fr": "CONFORT VISUEL"},
	"TREMOR DE TELA": {"en": "SCREEN SHAKE", "es": "VIBRACIÓN DE PANTALLA", "fr": "SECOUSSES D'ÉCRAN"},
	"EXIBIR NÚMEROS DE DANO": {"en": "SHOW DAMAGE NUMBERS", "es": "MOSTRAR NÚMEROS DE DAÑO", "fr": "AFFICHER LES DÉGÂTS"},
	"MIRA ASSISTIDA (TOQUE / CONTROLE)": {"en": "AIM ASSIST (TOUCH / GAMEPAD)", "es": "ASISTENCIA DE MIRA (TÁCTIL / MANDO)", "fr": "AIDE À LA VISÉE (TACTILE / MANETTE)"},
	"Ajusta ou desativa a intensidade do tremor da câmera em impactos e explosões.": {
		"en": "Adjust or disable camera shake intensity during impacts and explosions.",
		"es": "Ajusta o desactiva la intensidad de vibración de la cámara en impactos y explosiones.",
		"fr": "Règle ou désactive l'intensité des secousses de caméra lors des impacts et explosions.",
	},
	"Mostra ou oculta os números flutuantes de dano sobre os inimigos.": {
		"en": "Show or hide floating damage numbers above enemies.",
		"es": "Muestra u oculta los números flotantes de daño sobre los enemigos.",
		"fr": "Affiche ou masque les chiffres de dégâts flottants sur les ennemis.",
	},
	"Ajuste suave de mira em alvos próximos ao usar controles por toque ou gamepad.": {
		"en": "Gentle aim magnetism toward nearby targets on touch or gamepad.",
		"es": "Ajuste suave de puntería hacia objetivos cercanos en controles táctiles o mando.",
		"fr": "Légère assistance de visée vers les cibles proches au tactile ou à la manette.",
	},
	"ACESSO DO DESENVOLVEDOR": {"en": "DEVELOPER ACCESS", "es": "ACCESO DE DESARROLLADOR", "fr": "ACCÈS DÉVELOPPEUR"},
	"Digite a senha para abrir os testes.": {"en": "Enter password to open tests.", "es": "Ingresa la contraseña para abrir pruebas.", "fr": "Entrez le mot de passe pour ouvrir les tests."},
	"DESBLOQUEAR": {"en": "UNLOCK", "es": "DESBLOQUEAR", "fr": "DÉVERROUILLER"},
	"ABRIR TESTES DE ARENAS": {"en": "OPEN ARENA TESTS", "es": "ABRIR PRUEBAS DE ARENA", "fr": "OUVRIR TESTS D'ARÈNES"},
	"BLOQUEAR ACESSO": {"en": "LOCK ACCESS", "es": "BLOQUEAR ACCESO", "fr": "VERROUILLER L'ACCÈS"},
	"O acesso é bloqueado novamente ao fechar o jogo.": {"en": "Access locks again when closing the game.", "es": "El acceso se bloquea al cerrar el juego.", "fr": "L'accès se reverrouille à la fermeture du jeu."},

	# --- Controles / Manual ---
	"MANUAL DO PILOTO": {"en": "PILOT MANUAL", "es": "MANUAL DEL PILOTO", "fr": "MANUEL DU PILOTE"},
	"Elimine a horda e o guardião. Compre melhorias. Siga para a extração.": {
		"en": "Eliminate the horde and guardian. Buy upgrades. Head to extraction.",
		"es": "Elimina la horda y al guardián. Compra mejoras. Ve a la extracción.",
		"fr": "Éliminez la horde et le gardien. Achetez des améliorations. Rejoignez l'extraction.",
	},
	"MOVIMENTO E COMBATE": {"en": "MOVEMENT & COMBAT", "es": "MOVIMIENTO Y COMBATE", "fr": "MOUVEMENT ET COMBAT"},
	"EQUIPAMENTO E ECO": {"en": "GEAR & ECHO", "es": "EQUIPO Y ECO", "fr": "ÉQUIPEMENT ET ÉCHO"},
	"[W A S D]   Mover\n[Mouse]   Mirar e atirar\n[Setas]   Atirar em quatro direções\n[Espaço]   Dash com invulnerabilidade\n[F]   Berserk: uma vez por run\n[Esc]   Pausar": {
		"en": "[W A S D]   Move\n[Mouse]   Aim & fire\n[Arrows]   Fire in 4 directions\n[Space]   Dash with invulnerability\n[F]   Berserk: once per run\n[Esc]   Pause",
		"es": "[W A S D]   Mover\n[Ratón]   Apuntar y disparar\n[Flechas]   Disparar en 4 direcciones\n[Espacio]   Dash con invulnerabilidad\n[F]   Berserk: una vez por run\n[Esc]   Pausa",
		"fr": "[W A S D]   Déplacer\n[Souris]   Viser et tirer\n[Flèches]   Tirer dans 4 directions\n[Espace]   Dash avec invulnérabilité\n[F]   Berserk : une fois par run\n[Échap]   Pause",
	},
	"[Q]   Voltar 5s e criar um eco\n[1] [2]   Usar consumíveis\n[3]   Colocar equipamento no chão\n[E]   Extrair perto do portal\n\nO eco repete seus tiros.\nUma carga de eco por arena.\n3 chances por run. A terceira morte encerra.": {
		"en": "[Q]   Rewind 5s & spawn an echo\n[1] [2]   Use consumables\n[3]   Place ground equipment\n[E]   Extract near the portal\n\nEcho repeats your shots.\nOne echo charge per arena.\n3 chances per run. Third death ends it.",
		"es": "[Q]   Retroceder 5s y crear eco\n[1] [2]   Usar consumibles\n[3]   Colocar equipo en el suelo\n[E]   Extraer cerca del portal\n\nEl eco repite tus disparos.\nUna carga de eco por arena.\n3 oportunidades por run.",
		"fr": "[Q]   Remonter 5s et créer un écho\n[1] [2]   Utiliser consommables\n[3]   Poser un équipement au sol\n[E]   Extraire près du portail\n\nL'écho répète vos tirs.\nUne charge d'écho par arène.\n3 chances par run.",
	},
	"Moedas somem em 14s. Colete em até 2,5s para ganhar +1.\nNa loja, compare ofertas ou guarde moedas para a próxima arena.": {
		"en": "Coins vanish in 14s. Pick up within 2.5s for +1 bonus.\nIn the shop, compare offers or save coins for the next arena.",
		"es": "Las monedas desaparecen en 14s. Recoge en 2,5s para +1 extra.\nEn la tienda, compara ofertas o guarda monedas.",
		"fr": "Les pièces disparaissent en 14s. Ramassez en 2,5s pour +1 bonus.\nDans la boutique, comparez ou gardez vos pièces.",
	},

	# --- Loja Permanente & Loja Orbital ---
	"LOJA": {"en": "SHOP", "es": "TIENDA", "fr": "BOUTIQUE"},
	"ATRIBUTOS": {"en": "ATTRIBUTES", "es": "ATRIBUTOS", "fr": "ATTRIBUTS"},
	"HABILIDADES": {"en": "ABILITIES", "es": "HABILIDADES", "fr": "COMPÉTENCES"},
	"ARMAS": {"en": "WEAPONS", "es": "ARMAS", "fr": "ARMES"},
	"APARÊNCIA": {"en": "APPEARANCE", "es": "APARIENCIA", "fr": "APPARENCE"},
	"PRESTÍGIO": {"en": "PRESTIGE", "es": "PRESTIGIO", "fr": "PRESTIGE"},
	"ATRIBUTOS BÁSICOS 0/6": {"en": "CORE ATTRIBUTES 0/6", "es": "ATRIBUTOS BASE 0/6", "fr": "ATTRIBUTS DE BASE 0/6"},
	"PRÓXIMO CICLO": {"en": "NEXT CYCLE", "es": "SIGUIENTE CICLO", "fr": "CYCLE SUIVANT"},
	"REQUISITOS": {"en": "REQUIREMENTS", "es": "REQUISITOS", "fr": "PRÉREQUIS"},
	"INICIAR NOVO CICLO": {"en": "START NEW CYCLE", "es": "INICIAR NUEVO CICLO", "fr": "LANCER NOUVEAU CYCLE"},
	"+1 Prestígio · Limites básicos maiores.\nOs atributos de campo permanecem.": {
		"en": "+1 Prestige · Higher base caps.\nField attributes remain.",
		"es": "+1 Prestigio · Límites base mayores.\nLos atributos de campo permanecen.",
		"fr": "+1 Prestige · Plafonds de base accrus.\nLes attributs de terrain restent.",
	},
	"Bônus permanentes para todas as próximas runs. Moedas da arena são separadas.": {
		"en": "Permanent bonuses for all future runs. Arena coins are separate.",
		"es": "Bonos permanentes para futuras runs. Las monedas de arena van aparte.",
		"fr": "Bonus permanents pour toutes vos futures runs. Les pièces d'arène sont séparées.",
	},
	"SALDO   0 COINS": {"en": "BALANCE   0 COINS", "es": "SALDO   0 COINS", "fr": "SOLDE   0 COINS"},
	"LOJA ORBITAL": {"en": "ORBITAL SHOP", "es": "TIENDA ORBITAL", "fr": "BOUTIQUE ORBITALE"},
	"ARENA CONCLUÍDA  /  Prepare o traje para a próxima horda.": {
		"en": "ARENA CLEARED  /  Prep your suit for the next horde.",
		"es": "ARENA COMPLETADA  /  Prepara el traje para la próxima horda.",
		"fr": "ARÈNE TERMINÉE  /  Préparez votre combinaison pour la vague suivante.",
	},
	"SUPRIMENTOS": {"en": "SUPPLIES", "es": "SUMINISTROS", "fr": "PROVISIONS"},
	"MÓDULO": {"en": "MODULE", "es": "MÓDULO", "fr": "MODULE"},
	"CONTINUAR PARA A EXTRAÇÃO   >": {"en": "CONTINUE TO EXTRACTION   >", "es": "SEGUIR A LA EXTRACCIÓN   >", "fr": "VERS L'EXTRACTION   >"},
	"Passe o mouse para ver os detalhes.": {"en": "Hover to inspect details.", "es": "Pasa el ratón para ver detalles.", "fr": "Survolez pour voir les détails."},
	"Dois slots disponíveis.\nItens são usados durante o combate.": {"en": "Two slots available.\nItems are used during combat.", "es": "Dos espacios disponibles.\nSe usan en combate.", "fr": "Deux emplacements disponibles.\nUtilisables en combat."},
	"ARENA CONCLUÍDA": {"en": "ARENA CLEARED", "es": "ARENA COMPLETADA", "fr": "ARÈNE TERMINÉE"},
	"Escolha uma melhoria para esta tentativa.": {"en": "Choose an upgrade for this run.", "es": "Elige una mejora para esta run.", "fr": "Choisissez une amélioration pour cette run."},

	# --- HUD & Extração ---
	"PONTOS %05d": {"en": "SCORE %05d", "es": "PUNTOS %05d", "fr": "SCORE %05d"},
	"MOEDAS ": {"en": "COINS ", "es": "MONEDAS ", "fr": "PIÈCES "},
	"RUN / %d CHANCES": {"en": "RUN / %d CHANCES", "es": "RUN / %d VIDAS", "fr": "RUN / %d CHANCES"},
	"EXTRAÇÃO / %02ds": {"en": "EXTRACTION / %02ds", "es": "EXTRACCIÓN / %02ds", "fr": "EXTRACTION / %02ds"},
	"ATRASO: PERDE ITENS E 1/3 DAS MOEDAS": {
		"en": "LATE: LOSE ITEMS AND 1/3 OF COINS",
		"es": "TARDE: PIERDES OBJETOS Y 1/3 MONEDAS",
		"fr": "RETARD : PERTE D'OBJETS ET 1/3 PIÈCES",
	},
	"EMBARCAR": {"en": "BOARD", "es": "EMBARCAR", "fr": "EMBARQUER"},
	"[%s] EMBARCAR": {"en": "[%s] BOARD", "es": "[%s] EMBARCAR", "fr": "[%s] EMBARQUER"},
	"SIGA A SETA ATÉ O ": {"en": "FOLLOW ARROW TO ", "es": "SIGUE LA FLECHA AL ", "fr": "SUIVEZ LA FLÈCHE VERS "},
	"EXTRAÇÃO DISPONÍVEL": {"en": "EXTRACTION READY", "es": "EXTRACCIÓN LISTA", "fr": "EXTRACTION PRÊTE"},
	" PRONTO / EMBARQUE": {"en": " READY / BOARD", "es": " LISTO / EMBARCAR", "fr": " PRÊT / EMBARQUER"},
	"TOQUE EM IR": {"en": "TAP GO", "es": "TOCA IR", "fr": "TOUCHEZ ALLER"},
	"TOQUE EM ROVER": {"en": "TAP ROVER", "es": "TOCA ROVER", "fr": "TOUCHEZ ROVER"},
	"%s / PRÓXIMO DESTINO": {"en": "%s / NEXT SECTOR", "es": "%s / SIGUIENTE SECTOR", "fr": "%s / SECTEUR SUIVANT"},
	"TESTE": {"en": "TEST", "es": "PRUEBA", "fr": "TEST"},
	"USADO": {"en": "USED", "es": "USADO", "fr": "UTILISÉ"},
	"ECO": {"en": "ECHO", "es": "ECO", "fr": "ÉCHO"},
	"[%s] DASH PRONTO": {"en": "[%s] DASH READY", "es": "[%s] DASH LISTO", "fr": "[%s] DASH PRÊT"},
	"[%s] DASH %.1fs": {"en": "[%s] DASH %.1fs", "es": "[%s] DASH %.1fs", "fr": "[%s] DASH %.1fs"},
	"[%s] DASH": {"en": "[%s] DASH", "es": "[%s] DASH", "fr": "[%s] DASH"},
	"[%s] TROCAR": {"en": "[%s] SWAP", "es": "[%s] CAMBIAR", "fr": "[%s] CHANGER"},
	"MARTE / EXPERIMENTAL": {"en": "MARS / EXPERIMENTAL", "es": "MARTE / EXPERIMENTAL", "fr": "MARS / EXPÉRIMENTAL"},
	"PLUTÃO · HORDA %d · %s": {"en": "PLUTO · WAVE %d · %s", "es": "PLUTÓN · OLEADA %d · %s", "fr": "PLUTON · VAGUE %d · %s"},
	" + ": {"en": " + ", "es": " + ", "fr": " + "},
	"%d INIM. (+%d)%s": {"en": "%d ENEMIES (+%d)%s", "es": "%d ENEMIGOS (+%d)%s", "fr": "%d ENNEMIS (+%d)%s"},
	"%d INIM. (+%d)": {"en": "%d ENEMIES (+%d)", "es": "%d ENEMIGOS (+%d)", "fr": "%d ENNEMIS (+%d)"},
	"FÁC": {"en": "EASY", "es": "FÁC", "fr": "FAC"},
	"MÉD": {"en": "MED", "es": "MED", "fr": "MOY"},
	"DIF": {"en": "HARD", "es": "DIF", "fr": "DUR"},
	"APERTE [%s] PARA TERMINAR A FASE!": {
		"en": "PRESS [%s] TO FINISH THE STAGE!",
		"es": "¡PULSA [%s] PARA TERMINAR LA FASE!",
		"fr": "APPUYEZ SUR [%s] POUR TERMINER LE NIVEAU !",
	},
	"APERTE [%s] PARA TERMINAR A FASE": {
		"en": "PRESS [%s] TO FINISH STAGE",
		"es": "PULSA [%s] PARA TERMINAR",
		"fr": "APPUYEZ [%s] POUR TERMINER",
	},
	"%s · APERTE [%s] PARA ENCERRAR": {
		"en": "%s · PRESS [%s] TO FINISH",
		"es": "%s · PULSA [%s] PARA SALIR",
		"fr": "%s · APPUYEZ [%s] POUR FINIR",
	},
	"VÁ ATÉ O %s E APERTE [%s] PARA TERMINAR A FASE": {
		"en": "GO TO THE %s AND PRESS [%s] TO FINISH",
		"es": "VE AL %s Y PULSA [%s] PARA TERMINAR",
		"fr": "ALLEZ AU %s ET APPUYEZ [%s] POUR TERMINER",
	},
	"TREINO  %d / 6": {"en": "TRAINING  %d / 6", "es": "ENTRENAMIENTO  %d / 6", "fr": "ENTRAÎNEMENT  %d / 6"},
	"NINHOS  %d / 7": {"en": "NESTS  %d / 7", "es": "NIDOS  %d / 7", "fr": "NIDS  %d / 7"},
	" / PRESSÃO %d": {"en": " / PRESSURE %d", "es": " / PRESIÓN %d", "fr": " / PRESSION %d"},
	"DUNGEON / GUARDIÃO": {"en": "DUNGEON / GUARDIAN", "es": "MAZMORRA / GUARDIÁN", "fr": "DONJON / GARDIEN"},
	"BOSS FINAL": {"en": "FINAL BOSS", "es": "JEFE FINAL", "fr": "BOSS FINAL"},
	"PASSAGEM LIBERADA": {"en": "GATE UNLOCKED", "es": "PASO DESBLOQUEADO", "fr": "PASSAGE OUVERT"},
	"HORDA  %d": {"en": "WAVE  %d", "es": "OLEADA  %d", "fr": "VAGUE  %d"},
	"HORDA  /  %d RESTANTES": {"en": "WAVE  /  %d LEFT", "es": "OLEADA  /  %d RESTANTES", "fr": "VAGUE  /  %d RESTANTS"},
	"TEMPO  %02ds": {"en": "TIME  %02ds", "es": "TIEMPO  %02ds", "fr": "TEMPS  %02ds"},
	"[%s / %s] ESCOLHER SLOT DO ITEM": {
		"en": "[%s / %s] PICK ITEM SLOT",
		"es": "[%s / %s] ELEGIR RANURA",
		"fr": "[%s / %s] CHOISIR EMPLACEMENT",
	},
	"[%s] TROCAR EQUIPAMENTO": {"en": "[%s] SWAP GEAR", "es": "[%s] CAMBIAR EQUIPO", "fr": "[%s] ÉCHANGER ÉQUIPEMENT"},

	# --- Planetas & Transição ---
	"MARTE": {"en": "MARS", "es": "MARTE", "fr": "MARS"},
	"JÚPITER": {"en": "JUPITER", "es": "JÚPITER", "fr": "JUPITER"},
	"NETUNO": {"en": "NEPTUNE", "es": "NEPTUNO", "fr": "NEPTUNE"},
	"NEXO": {"en": "NEXUS", "es": "NEXO", "fr": "NEXUS"},
	"TRAVESSIA DE ": {"en": "CROSSING ", "es": "TRAVESÍA DE ", "fr": "TRAVERSÉE DE "},
	"EM ÓRBITA": {"en": "IN ORBIT", "es": "EN ÓRBITA", "fr": "EN ORBITE"},
	"PERCURSO TERRESTRE": {"en": "SURFACE ROUTE", "es": "RUTA TERRESTRE", "fr": "TRAJET AU SOL"},
	"TRANSFERÊNCIA ORBITAL": {"en": "ORBITAL TRANSFER", "es": "TRANSFERENCIA ORBITAL", "fr": "TRANSFERT ORBITAL"},
	"ROVER / ARENA %02d > %02d": {"en": "ROVER / ARENA %02d > %02d", "es": "ROVER / ARENA %02d > %02d", "fr": "ROVER / ARÈNE %02d > %02d"},
	"%s > %s / FOGUETE": {"en": "%s > %s / ROCKET", "es": "%s > %s / COHETE", "fr": "%s > %s / FUSÉE"},
	"EXPEDIÇÃO CONCLUÍDA / RETORNO À ÓRBITA": {
		"en": "EXPEDITION COMPLETE / RETURNING TO ORBIT",
		"es": "EXPEDICIÓN COMPLETADA / REGRESO A ÓRBITA",
		"fr": "EXPÉDITION TERMINÉE / RETOUR EN ORBITE",
	},

	# --- Marte Experimental & Level-up ---
	"DERROTE O BOSS FINAL": {"en": "DEFEAT THE FINAL BOSS", "es": "DERROTA AL JEFE FINAL", "fr": "VAINQUEZ LE BOSS FINAL"},
	"[E] CONCLUIR / MARCADOR FINAL": {"en": "[E] FINISH / FINAL BEACON", "es": "[E] TERMINAR / BALIZA FINAL", "fr": "[E] TERMINER / BALISE FINALE"},
	"SIGA AO NORTE / CONFRONTO FINAL": {"en": "HEAD NORTH / FINAL CLASH", "es": "VE AL NORTE / DUELO FINAL", "fr": "ALLEZ AU NORD / COMBAT FINAL"},
	"NV %d (%d/%d XP) · NINHOS %d/7 · MINÉRIOS %s · [%s] RÁDIO": {
		"en": "LV %d (%d/%d XP) · NESTS %d/7 · ORES %s · [%s] RADIO",
		"es": "NV %d (%d/%d XP) · NIDOS %d/7 · MENAS %s · [%s] RADIO",
		"fr": "NIV %d (%d/%d XP) · NIDS %d/7 · MINERAIS %s · [%s] RADIO",
	},
	"DUNGEON / VOLTE AO ELEVADOR PARA RETORNAR": {
		"en": "DUNGEON / RETURN TO ELEVATOR TO EXIT",
		"es": "MAZMORRA / VUELVE AL ASCENSOR PARA SALIR",
		"fr": "DONJON / RETOURNEZ À L'ASCENSEUR",
	},
	"DUNGEON / EXPLORE E ELIMINE O GUARDIÃO": {
		"en": "DUNGEON / EXPLORE & DEFEAT GUARDIAN",
		"es": "MAZMORRA / EXPLORA Y ELIMINA AL GUARDIÁN",
		"fr": "DONJON / EXPLOREZ ET VAINQUEZ LE GARDIEN",
	},
	"NÍVEL %d ALCANÇADO — ESCOLHA UMA EVOLUÇÃO [1-3]": {
		"en": "LEVEL %d REACHED — CHOOSE AN UPGRADE [1-3]",
		"es": "NIVEL %d ALCANZADO — ELIGE UNA MEJORA [1-3]",
		"fr": "NIVEAU %d ATTEINT — CHOISISSEZ UNE ÉVOLUTION [1-3]",
	},
	"ESCOLHER [%d]": {"en": "CHOOSE [%d]", "es": "ELEGIR [%d]", "fr": "CHOISIR [%d]"},

	# --- Diários do Viajante ---
	"DIÁRIOS DO VIAJANTE": {"en": "TRAVELER'S DIARIES", "es": "DIARIOS DEL VIAJERO", "fr": "JOURNAUX DU VOYAGEUR"},
	"DIÁRIO DO VIAJANTE — PÁGINA %02d": {"en": "TRAVELER'S DIARY — PAGE %02d", "es": "DIARIO DEL VIAJERO — PÁGINA %02d", "fr": "JOURNAL DU VOYAGEUR — PAGE %02d"},
	"Página coletada em campo. Conteúdo oficial dos Diários do Viajante aguardando edição.": {
		"en": "Page recovered in the field. Official Traveler's Diary entry awaiting edit.",
		"es": "Página recogida en campo. Contenido oficial de los Diarios del Viajero pendiente de edición.",
		"fr": "Page récupérée sur le terrain. Contenu officiel du Journal du Voyageur en attente d'édition.",
	},

	# --- Arsenal & Estação ---
	"VIGIA": {"en": "WATCHMAN", "es": "VIGÍA", "fr": "VEILLEUR"},
	"PISTOLA": {"en": "PISTOL", "es": "PISTOLA", "fr": "PISTOLET"},
	"CORPO A CORPO": {"en": "MELEE", "es": "CUERPO A CUERPO", "fr": "MÊLÉE"},
	"ESCOPETA": {"en": "SHOTGUN", "es": "ESCOPETA", "fr": "FUSIL À POMPE"},
	"RIFLE": {"en": "RIFLE", "es": "RIFLE", "fr": "FUSIL"},
	"SUBMETRALHADORA": {"en": "SMG", "es": "SUBFUSIL", "fr": "MITRAILLETTE"},
	"METRALHADORA": {"en": "MACHINE GUN", "es": "AMETRALLADORA", "fr": "MITRAILLEUSE"},
}

static var _installed := false
static var _placeholder_re: RegEx


static func install() -> void:
	if _installed:
		return
	_installed = true
	for locale: String in ["en", "es", "fr"]:
		var tr := Translation.new()
		tr.locale = locale
		for pt_key: String in CATALOG:
			var entry: Dictionary = CATALOG[pt_key]
			if entry.has(locale):
				tr.add_message(pt_key, str(entry[locale]))
		TranslationServer.add_translation(tr)


static func normalize(lang: String) -> String:
	var low := lang.to_lower().strip_edges()
	for loc: String in LOCALES:
		if low == loc or low.begins_with(loc + "_"):
			return loc
	return "pt"


static func set_language(lang: String) -> String:
	install()
	var norm := normalize(lang)
	TranslationServer.set_locale(norm)
	return norm


static func current() -> String:
	install()
	return normalize(TranslationServer.get_locale())


static func t(pt_text: String) -> String:
	var lang := current()
	if lang == "pt":
		return pt_text
	var entry: Variant = CATALOG.get(pt_text, null)
	if entry is Dictionary and entry.has(lang):
		return str(entry[lang])
	var translated := TranslationServer.translate(pt_text)
	return translated if not translated.is_empty() else pt_text


static func tf(pt_template: String, args: Array) -> String:
	var tpl := t(pt_template)
	if args.is_empty():
		return tpl
	if _extract_placeholders(tpl) != _extract_placeholders(pt_template):
		return pt_template % args
	return tpl % args


static func _extract_placeholders(s: String) -> Array[String]:
	if _placeholder_re == null:
		_placeholder_re = RegEx.new()
		_placeholder_re.compile("%[0-9.]*[dfsuxX]")
	var out: Array[String] = []
	for m: RegExMatch in _placeholder_re.search_all(s):
		out.append(m.get_string())
	return out


static func validate_catalog() -> Array[String]:
	var errors: Array[String] = []
	for pt_key: String in CATALOG:
		var entry: Dictionary = CATALOG[pt_key]
		var expected_ph := _extract_placeholders(pt_key)
		for loc: String in ["en", "es", "fr"]:
			var val := str(entry.get(loc, "")).strip_edges()
			if val.is_empty():
				errors.append("Missing %s translation for '%s'" % [loc, pt_key])
			elif _extract_placeholders(val) != expected_ph:
				errors.append("Placeholder mismatch (%s) for '%s': %s vs %s" % [loc, pt_key, _extract_placeholders(val), expected_ph])
	return errors
