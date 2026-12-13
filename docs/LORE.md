# Bíblia Narrativa e Lore Oficial — One More Orbit

> **Roteiro oficial:** Ana Souza e Jackeline Jansen (Rio Branco, Acre, 2026).  
> Este documento consolida o cânone narrativo de **One More Orbit** para manter código, bestiário, diálogos da Estação Última Órbita (`Andrezam`, `M8`, `Zeka`), 10 páginas do Diário + 20 Documentos de Urano e Mercúrio, cutscenes em HQ e material de pitch da incubação 100% alinhados.
> *Nota:* quando o arquivo completo `Roteiro_das_Cutscenes.md` for adicionado ao repositório, ele ficará em `docs/ROTEIRO_CUTSCENES.md` como referência cena a cena.

---

## 1. Premissa do Universo

Em um futuro de expansão acelerada pelo Sistema Solar, a humanidade recorreu a **adaptações cibernéticas e genéticas** para colonizar ambientes extremos. Essa corrida tecnológica abriu portas para o primeiro contato — e rapidamente para conflitos devastadores — com inteligências alienígenas.

No lugar de uma era dourada, o Sistema Solar tornou-se um cemitério de experimentos fora de controle, colônias silenciadas e máquinas corrompidas.

---

## 2. O Protagonista e a Origem em Urano

- **Origem:** O protagonista nasceu em **Urano**, vivendo em **cúpulas submersas sob o gelo**.
- **Conflito civil:** Uma grave **crise de água** e a brutal **repressão governamental** incendiaram revoltas nos corredores das cúpulas.
- **Missão Horizonte:** Buscando um futuro fora daquele colapso, o protagonista embarcou na **Missão Horizonte**.
- **A ruptura:** Já no espaço, recebeu duas transmissões que destruíram seu mundo:
  1. Um **vídeo da mãe morrendo** durante a revolta nas cúpulas de Urano.
  2. Um **Código Vermelho** emitido pela própria base.
- **Emboscada e suspensão:** Ao tentar retornar, sofreu uma **emboscada** e foi lançado em uma **cápsula de suspensão**. Ficou à deriva por **mais de 60 anos**, até cair em um Sistema Solar irreconhecível e devastado — onde encontra a **Estação Última Órbita** e inicia sua jornada.

---

## 3. Ordem Narrativa Oficial dos Planetas

> **Atenção para código e campanha:** a ordem narrativa canônica abaixo deve guiar a sequência da campanha, da doca da estação e dos gatilhos de cutscenes (`TASK-002` em `docs/HANDOFF_AGENTES.md`).

| Ato | Planeta / Local | Subtítulo no jogo | Origem narrativa da ameaça | Bestiário no jogo |
| :--- | :--- | :--- | :--- | :--- |
| **Ato 1** | **Marte** *(arenas 1–4)* | Colônia Ferrugem | **Testes biológicos humanos fora de controle** (Mercúrio / Vênus / Marte): parasitas, vermes e insetos decompositores que consumiram as colônias rochosas. | Gosma Rubra · Devorador de Sucata (miniboss) · **Mandíbula Ferrugem** (boss) |
| **Ato 2 — Parte 1** | **Júpiter** *(arenas 5–8)* | Plataforma Olho da Tempestade | **Fusão carne + metal corrompida** no gigante gasoso (Júpiter): projetos cibernéticos humanos fracassaram sob manipulação alienígena, gerando andróides e autômatos biomecânicos hostis. | Cubo Investidor, Cubo Artilheiro, Cubo Gravitacional · Núcleo da Tormenta (miniboss) · **Titã de Íons** (boss) |
| **Ato 2 — Parte 2** | **Netuno** *(arenas 9–12)* | Plataforma Boreal | **Hibridização genética autorizada pelo governo de Urano** nos planetas frios: mutações com DNA alienígena criaram predadores primitivos e animalescos adaptados ao gelo extremo. | Espinho Boreal · Lanceiro Boreal (miniboss) · **Cervo Abissal** (boss) |
| **Ato 3 (Final)** | **Nexo** *(arena 13)* | Trono da Convergência | Ponto de convergência onde a inteligência alienígena reúne forças de todos os setores sob o comando do vilão final. | Espécies dos três planetas · **Argos, o Olho do Caos** (confronto final) |
| **Extra (Sobrevivência)** | **Plutão** *(modo infinito)* | Fronteira Gelada | Zona periférica fora da rota principal da campanha, usada para incursões de resistência infinita contra hordas mistas. | Inimigos dos três planetas em ondas crescentes |

---

## 4. O Plot Twist (CS7) e a Virada Emocional (CS8)

- **Plot Twist — `CS7` (Meio de Netuno):** ao acessar um terminal confidencial do governo de Urano nas instalações geladas de Netuno, o protagonista descobre a verdade por trás de sua própria sobrevivência impossível: **ele não é apenas um sobrevivente — ele é o estágio ápice do Projeto Híbrido**, criado pelo mesmo regime que esmagou sua família.
  - **Gancho de gameplay:** essa revelação dispara um colapso de fúria niilista, servindo de justificativa narrativa para o poder descontrolado do modo **Berserk**.
- **Virada — `CS8` (Vitória em Netuno):** no fundo do abismo emocional após derrotar o Cervo Abissal, o protagonista encontra um **celular / transmissor antigo** captando uma transmissão real da **resistência humana viva na Terra**.
  - **Transformação do arco:** a vingança cega dá lugar à **esperança**. Ele não vai ao Nexo apenas para destruir o que o criou — vai para abrir caminho para quem ainda resiste na Terra.

---

## 5. Mapa Oficial das 9 Cutscenes em HQ (18 páginas)

Cada cutscene possui **2 páginas (Frente e Verso)** produzidas pelo time de design, armazenadas em caminho fixo `res://assets/cutscenes/csXX/p1.png` e `res://assets/cutscenes/csXX/p2.png` (definidas em código em `scripts/narrative/cutscene_catalog.gd`). Enquanto qualquer PNG não estiver presente, o `CutscenePlayer` exibe o *storyboard placeholder* correspondente.

| ID | Título | Ato | Gatilho no jogo | Núcleo narrativo | Arquivos esperados |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `cs01` | **A Missão e o Chamado** | Prólogo | Novo Save / 1ª expedição | Vida sob o gelo em Urano, crise de água, revolta, embarque na Missão Horizonte, vídeo da mãe morrendo e Código Vermelho. | `assets/cutscenes/cs01/p1.png`, `p2.png` |
| `cs02` | **A Emboscada e o Despertar** | Prólogo | Logo após `cs01` (encadeada) | Emboscada no retorno, +60 anos em cápsula de suspensão e queda no Sistema Solar devastado. | `assets/cutscenes/cs02/p1.png`, `p2.png` |
| `cs03` | **O Pesadelo de Carne e Insetos** | Ato 1 (Marte) | Meio de Marte (após arena 2) | Revelação dos testes biológicos humanos fora de controle: parasitas, vermes e decompositores tomando as colônias. | `assets/cutscenes/cs03/p1.png`, `p2.png` |
| `cs04` | **A Corrupção de Metal e Gás** | Transição Ato 1 → 2.1 | Extração de Marte → Júpiter | Partida da colônia arruinada rumo aos gigantes gasosos; sinais de máquinas fundidas com matéria orgânica sob influência alienígena. | `assets/cutscenes/cs04/p1.png`, `p2.png` |
| `cs05` | **O Eco do Passado** | Ato 2.1 (Júpiter) | Meio de Júpiter (após arena 2) | Exposição ao gás tóxico/tempestade causa desmaio; flashbacks da mãe, dos corredores de Urano e da emboscada. | `assets/cutscenes/cs05/p1.png`, `p2.png` |
| `cs06` | **Os Primitivos do Gelo** | Transição Ato 2.1 → 2.2 | Extração de Júpiter → Netuno | Travessia para os mundos gelados; registros de autorizações secretas de Urano para hibridização alienígena. | `assets/cutscenes/cs06/p1.png`, `p2.png` |
| `cs07` | **O Monstro que Criaram** | Ato 2.2 (Netuno) | Meio de Netuno (após arena 2) | **Plot Twist:** terminal do governo revela que o protagonista é o estágio ápice do Projeto Híbrido; fúria niilista / gancho do Berserk. | `assets/cutscenes/cs07/p1.png`, `p2.png` |
| `cs08` | **A Luz na Escuridão** | Ato 2.2 (Netuno) | Vitória em Netuno (após boss) | **Virada:** descoberta do celular/transmissor com mensagem da resistência humana viva na Terra; vingança vira esperança. | `assets/cutscenes/cs08/p1.png`, `p2.png` |
| `cs09` | **Rumo ao Confronto Final** | Ato 3 (Nexo) | Embarque para o Nexo | Decolagem definitiva para o Trono da Convergência para enfrentar **Argos, o Olho do Caos**. | `assets/cutscenes/cs09/p1.png`, `p2.png` |

---

## 6. Estação Última Órbita — Diretrizes de Voz dos Robôs

A Estação Última Órbita é o refúgio entre expedições. Os três atendentes robóticos sobreviveram às décadas de silêncio e ajudam a ancorar o tom emocional sem quebrar o ritmo de ação:

- **Andrezam (Oficina — Noroeste):** ferreiro robótico veterano, ombros largos, barba de cabos, avental e martelo.
  - *Tom:* seco, respeitoso, técnico, com nostalgia contida da tripulação antiga.
  - *Gancho de lore:* comenta cicatrizes no traje do protagonista, peças antigas da Missão Horizonte e a resiliência incomum do piloto (prenunciando sutilmente o Projeto Híbrido sem dar spoiler antes da `cs07`).
- **M8 (Arsenal — Noroeste/Norte):** intendente preciso, antena, visor e caixa de inventário.
  - *Tom:* analítico, objetivo, orientado a protocolo e estatística.
  - *Gancho de lore:* cita relatórios corrompidos de Marte (contaminação biológica), Júpiter (falha cibernética) e Netuno (arquivos classificados pelo governo de Urano).
- **Zeka (Bar — Leste):** antigo robô de refeitório, hospitaleiro, de chapéu, colete, copo e pandeiro.
  - *Tom:* caloroso, bem-humorado, filosófico sem ser meloso; **sem letras de músicas existentes**.
  - *Gancho de lore:* guarda a mesa da tripulação antiga há décadas, conta rumores úteis sobre os perigos de **Marte → Júpiter → Netuno → Nexo** e menciona interferências estranhas no rádio — um sinal repetitivo vindo do Nexo e, vez ou outra, um ruído distante que parece voz humana (ecoando a esperança da Terra).

---

## 7. Diretrizes de Consistência para Pitch e UI

- **Tagline preservada:** *Um traje. Treze arenas. Cinco segundos para mudar tudo.*
- **Nomenclatura padrão:**
  - Inimigos intermediários: **minibosses**; chefes de fim de planeta: **bosses** (conforme commit `e71f677`).
  - Vilão final: **Argos, o Olho do Caos** (no **Nexo**).
  - Habilidades-assinatura: **Eco temporal** (rebobinar até 5s) e **Berserk** (fúria em 360°, conectada ao arco da `cs07`).
- **Tom narrativo:** ficção científica melancólica mas combativa — solidão orbital e ruína corporativa/estatal contrabalançadas por camaradagem robótica na estação e esperança real na reta final.
