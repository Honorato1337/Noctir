#!/usr/bin/env python3
"""Construtor determinístico do grafo de conhecimento (Graphify) para One More Orbit.

Mapeia scripts GDScript (.gd), cenas Godot (.tscn), recursos (.tres / project.godot),
suítes de teste (tests/*.gd), ferramentas (tools/*), documentação ativa (docs/*.md),
entidades de gameplay/lore (planetas, bosses, armas, cutscenes, robôs da estação)
e o plano de entrega/riscos da incubação (TASK-003..TASK-006 até 17/12/2026) em `graphify-out/`:
  - graphify-out/graph.json       (consultável via `graphify query`, `explain`, `path`)
  - graphify-out/GRAPH_REPORT.md  (relatório arquitetural com god nodes e comunidades)
  - graphify-out/graph.html       (visualização interativa no navegador)
  - graphify-out/wiki/index.md    (wiki navegável por comunidade arquitetural)

Uso:
  python3 tools/update_graphify.py
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path


def shutil_which(cmd: str) -> str | None:
    for p in os.environ.get("PATH", "").split(os.pathsep):
        full = Path(p) / cmd
        if full.is_file() and os.access(full, os.X_OK):
            return str(full)
    fallback = Path.home() / ".local/bin" / cmd
    return str(fallback) if fallback.is_file() else None


def _ensure_graphify_importable() -> None:
    try:
        import graphify  # noqa: F401
        return
    except ImportError:
        candidates = [Path.home() / ".local/share/uv/tools/graphifyy/bin/python"]
        graphify_bin = shutil_which("graphify")
        if graphify_bin:
            first = Path(graphify_bin).read_text(encoding="utf-8", errors="ignore").splitlines()[0]
            if first.startswith("#!"):
                candidates.insert(0, Path(first[2:].strip()))
        for cand in candidates:
            if cand.exists() and str(cand) != sys.executable:
                os.execv(str(cand), [str(cand), *sys.argv])
        raise SystemExit(
            "Erro: pacote 'graphifyy' não encontrado. Instale com `uv tool install graphifyy`."
        )


_ensure_graphify_importable()

from graphify.analyze import god_nodes, suggest_questions, surprising_connections  # noqa: E402
from graphify.build import build_from_json  # noqa: E402
from graphify.cluster import cluster, score_all  # noqa: E402
from graphify.detect import detect, save_manifest  # noqa: E402
from graphify.diagnostics import diagnose_extraction  # noqa: E402
from graphify.export import to_json  # noqa: E402
from graphify.ids import make_id  # noqa: E402
from graphify.rcfile import activate_language_overrides  # noqa: E402
from graphify.report import generate  # noqa: E402
from graphify.validate import validate_extraction  # noqa: E402
from graphify.wiki import to_wiki  # noqa: E402


ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "graphify-out"

RES_LOAD_RE = re.compile(r'\b(?:preload|load)\s*\(\s*"(res://[^"%\n]+)"\s*\)')
EXTENDS_PATH_RE = re.compile(r'^\s*extends\s+"(res://[^"]+)"')
SIGNAL_RE = re.compile(r'^\s*signal\s+([A-Za-z_][A-Za-z0-9_]*)')
EXT_RESOURCE_RE = re.compile(r'^\[ext_resource\s+([^\]]+)\]')
ATTR_RE = re.compile(r'(\w+)="([^"]*)"')
MD_PATH_RE = re.compile(
    r'(?:res://|`|\()((?:scripts|scenes|tests|tools|docs)/[A-Za-z0-9_./-]+\.(?:gd|gdshader|tscn|tres|md|py|ps1))'
)
CS_ENTRY_RE = re.compile(
    r'"(cs0[1-9])"\s*:\s*\{[^}]*?"title"\s*:\s*"([^"]+)"[^}]*?"act"\s*:\s*"([^"]+)"[^}]*?"planet"\s*:\s*"([^"]+)"',
    re.DOTALL,
)


def node_id_for_path(rel_path: str) -> str:
    return make_id(rel_path.replace("/", "_").replace(".", "_"))


def label_for_path(rel_path: str) -> str:
    p = Path(rel_path)
    if rel_path.startswith("scripts/"):
        return f"{p.name} ({p.parent.as_posix()})"
    if rel_path.startswith("scenes/"):
        return f"{p.name} ({p.parent.as_posix()})"
    if rel_path.startswith("tests/"):
        return f"test:{p.stem}"
    if rel_path.startswith("tools/"):
        return f"tool:{p.name}"
    return rel_path


def collect_project_graph() -> dict:
    nodes: dict[str, dict] = {}
    edges: list[dict] = []
    seen_edges: set[tuple[str, str, str]] = set()
    path_to_id: dict[str, str] = {}

    def add_node(nid: str, label: str, file_type: str, source_file: str, loc: str | None = "L1") -> None:
        if nid not in nodes:
            entry = {
                "id": nid,
                "label": label,
                "file_type": file_type,
                "source_file": source_file,
            }
            if loc is not None:
                entry["source_location"] = loc
                entry["_origin"] = "ast"
            else:
                entry["source_location"] = None
                entry["_origin"] = "semantic"
            nodes[nid] = entry

    def add_edge(
        src: str,
        dst: str,
        relation: str,
        source_file: str,
        confidence: str = "EXTRACTED",
        loc: str | None = None,
    ) -> None:
        if src == dst or src not in nodes or dst not in nodes:
            return
        key = (src, dst, relation)
        if key in seen_edges:
            return
        seen_edges.add(key)
        edge = {
            "source": src,
            "target": dst,
            "relation": relation,
            "confidence": confidence,
            "source_file": source_file,
        }
        if loc:
            edge["source_location"] = loc
            edge["_origin"] = "ast"
        else:
            edge["_origin"] = "semantic"
        edges.append(edge)

    def link_paths(src_id: str, targets: list[str], relation: str, source_file: str, confidence: str = "INFERRED") -> None:
        for t in targets:
            tid = path_to_id.get(t, t)
            if tid in nodes:
                add_edge(src_id, tid, relation, source_file, confidence, None)

    # 1. Register project files
    code_globs = [
        "project.godot",
        "export_presets.cfg",
        "ui_theme.tres",
        "scripts/**/*.gd",
        "scripts/**/*.gdshader",
        "scenes/**/*.tscn",
        "assets/actors/planet_mutants/*.tres",
        "assets/actors/planet_mutants/*.png",
        "assets/actors/astronauta/astronaut_frames.tres",
        "assets/actors/steampunk_astronaut/steampunk_frames.tres",
        "assets/environment/planet_tiles/*.tres",
        "fonts/*.tres",
        "tests/*.gd",
        "tools/*.gd",
        "tools/*.py",
        "tools/*.ps1",
    ]
    for pattern in code_globs:
        for p in sorted(ROOT.glob(pattern)):
            if not p.is_file():
                continue
            rel = p.relative_to(ROOT).as_posix()
            nid = node_id_for_path(rel)
            path_to_id[rel] = nid
            add_node(nid, label_for_path(rel), "code", rel, "L1")

    doc_files = ["AGENTS.md", "README.md"] + [
        p.relative_to(ROOT).as_posix()
        for p in sorted((ROOT / "docs").glob("*.md"))
        if p.is_file()
    ]
    for rel in doc_files:
        if (ROOT / rel).is_file():
            nid = node_id_for_path(rel)
            path_to_id[rel] = nid
            add_node(nid, rel, "document", rel, None)

    # 2. Structural Domain Hubs
    domain_hubs = {
        "scripts/core": ("domain_scripts_core", "Domínio: scripts/core (Orquestração & Saves)", "scripts/core/game.gd"),
        "scripts/combat": ("domain_scripts_combat", "Domínio: scripts/combat (Combate, Atores & Armas)", "scripts/combat/player.gd"),
        "scripts/world": ("domain_scripts_world", "Domínio: scripts/world (Planetas, Arenas & Clima)", "scripts/world/planets.gd"),
        "scripts/station": ("domain_scripts_station", "Domínio: scripts/station (Estação & Fabricação)", "scripts/station/station.gd"),
        "scripts/expedition": ("domain_scripts_expedition", "Domínio: scripts/expedition (Marte Experimental & Cânion)", "scripts/expedition/open_expedition.gd"),
        "scripts/narrative": ("domain_scripts_narrative", "Domínio: scripts/narrative (Cutscenes HQ)", "scripts/narrative/cutscene_player.gd"),
        "scripts/ui": ("domain_scripts_ui", "Domínio: scripts/ui (HUD, Menus & Painéis)", "scripts/ui/hud.gd"),
        "scenes/world": ("domain_scenes_world", "Domínio: scenes/world (Cenas de Arenas e Estação)", "scenes/world/arena.tscn"),
        "scenes/ui": ("domain_scenes_ui", "Domínio: scenes/ui (Cenas de Interface)", "scenes/ui/hud.tscn"),
        "scenes/actors": ("domain_scenes_actors", "Domínio: scenes/actors (Cenas de Atores)", "scenes/actors/player.tscn"),
        "tests": ("domain_tests", "Domínio: tests/ (Suíte Godot Headless)", "tests/smoke.gd"),
        "tools": ("domain_tools", "Domínio: tools/ (Automação, Captura & Exportação)", "tools/export_game.py"),
        "docs": ("domain_docs", "Domínio: docs/ (Arquitetura, Performance & Lore)", "AGENTS.md"),
    }
    for prefix, (hid, hlabel, anchor_file) in domain_hubs.items():
        if (ROOT / anchor_file).exists():
            add_node(hid, hlabel, "concept", anchor_file, None)
            for rel, nid in path_to_id.items():
                if rel.startswith(prefix + "/") or (prefix == "docs" and rel in {"AGENTS.md", "README.md"}):
                    add_edge(nid, hid, "belongs_to_domain", rel, "EXTRACTED", "L1")

    # 3. Parse project.godot & .tscn / .tres resources
    if "project.godot" in path_to_id and "scenes/main.tscn" in path_to_id:
        add_edge(path_to_id["project.godot"], path_to_id["scenes/main.tscn"], "runs_main_scene", "project.godot", "EXTRACTED", "L15")

    for rel in [k for k in path_to_id if k.endswith((".tscn", ".tres"))]:
        src_id = path_to_id[rel]
        lines = (ROOT / rel).read_text(encoding="utf-8", errors="ignore").splitlines()
        for idx, line in enumerate(lines, 1):
            m = EXT_RESOURCE_RE.match(line.strip())
            if not m:
                continue
            attrs = dict(ATTR_RE.findall(m.group(1)))
            res_path = attrs.get("path", "")
            res_type = attrs.get("type", "")
            if res_path.startswith("res://"):
                target_rel = res_path[6:]
                if target_rel in path_to_id:
                    rel_kind = (
                        "attaches_script" if res_type == "Script"
                        else "instantiates_scene" if res_type == "PackedScene"
                        else "uses_resource"
                    )
                    add_edge(src_id, path_to_id[target_rel], rel_kind, rel, "EXTRACTED", f"L{idx}")

    # 4. Parse GDScript files (.gd): extends, preload/load, signals
    for rel in [k for k in path_to_id if k.endswith(".gd")]:
        src_id = path_to_id[rel]
        is_test = rel.startswith("tests/")
        lines = (ROOT / rel).read_text(encoding="utf-8", errors="ignore").splitlines()
        for idx, line in enumerate(lines, 1):
            em = EXTENDS_PATH_RE.match(line)
            if em:
                target_rel = em.group(1)[6:]
                if target_rel in path_to_id:
                    add_edge(src_id, path_to_id[target_rel], "extends", rel, "EXTRACTED", f"L{idx}")
            for lm in RES_LOAD_RE.finditer(line):
                target_rel = lm.group(1)[6:]
                if target_rel in path_to_id:
                    relation = "tests_target" if is_test else "preloads"
                    add_edge(src_id, path_to_id[target_rel], relation, rel, "EXTRACTED", f"L{idx}")
            if rel.startswith("scripts/"):
                sm = SIGNAL_RE.match(line)
                if sm:
                    sig_name = sm.group(1)
                    sig_id = make_id(f"signal_{Path(rel).stem}_{sig_name}")
                    add_node(sig_id, f"signal {Path(rel).stem}.{sig_name}", "code", rel, f"L{idx}")
                    add_edge(src_id, sig_id, "declares_signal", rel, "EXTRACTED", f"L{idx}")

    # 5. Parse Markdown docs for explicit references to project files
    for rel in doc_files:
        if rel not in path_to_id:
            continue
        doc_id = path_to_id[rel]
        txt = (ROOT / rel).read_text(encoding="utf-8", errors="ignore")
        for m in MD_PATH_RE.finditer(txt):
            ref = m.group(1)
            if ref in path_to_id:
                add_edge(doc_id, path_to_id[ref], "documents", rel, "EXTRACTED", None)

    # 6. Game World Entities: Planets, Bosses, Weapons, Station NPCs & Cutscenes (cs01..cs09)
    planets_spec = [
        (
            "planet_mars",
            "Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental)",
            "scripts/world/planets.gd",
            [
                "scripts/world/planets.gd", "scripts/world/planet_terrain.gd",
                "scenes/world/arena.tscn", "scenes/world/mars_hangars.tscn",
                "scenes/world/mars_quarry.tscn", "scenes/world/mars_reactor.tscn",
                "scenes/world/mars_experimental.tscn", "docs/LORE.md", "docs/ARENAS.md",
            ],
        ),
        (
            "planet_jupiter",
            "Planeta 2: Júpiter — Plataforma Olho da Tempestade (Arenas 5–8)",
            "scripts/world/planets.gd",
            [
                "scripts/world/planets.gd", "scripts/world/planet_terrain.gd",
                "scenes/world/jupiter_docks.tscn", "scenes/world/jupiter_eye.tscn",
                "scenes/world/jupiter_heart.tscn", "scenes/world/jupiter_relays.tscn",
                "tests/jupiter_boss_art.gd", "docs/LORE.md", "docs/ARENAS.md",
            ],
        ),
        (
            "planet_neptune",
            "Planeta 3: Netuno — Plataforma Boreal (Arenas 9–12)",
            "scripts/world/planets.gd",
            [
                "scripts/world/planets.gd", "scripts/world/planet_terrain.gd",
                "scenes/world/neptune_outpost.tscn", "scenes/world/neptune_frostfields.tscn",
                "scenes/world/neptune_windways.tscn", "scenes/world/neptune_storm_core.tscn",
                "tests/neptune.gd", "docs/LORE.md", "docs/ARENAS.md",
            ],
        ),
        (
            "planet_nexo",
            "Planeta 4: Nexo — Trono da Convergência (Arena 13 Final)",
            "scripts/world/planets.gd",
            [
                "scripts/world/planets.gd", "scripts/world/planet_terrain.gd",
                "scenes/world/alien_throne.tscn", "docs/LORE.md", "docs/ARENAS.md",
            ],
        ),
        (
            "planet_pluto",
            "Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita)",
            "scripts/combat/survival.gd",
            [
                "scripts/combat/survival.gd", "scripts/world/pluto_terrain.gd",
                "scenes/world/pluto_survival.tscn", "tests/pluto_survival.gd",
                "tests/survival.gd", "docs/LORE.md", "docs/EXPANSAO_INFINITA.md",
            ],
        ),
    ]
    for pid, plabel, psrc, targets in planets_spec:
        add_node(pid, plabel, "concept", psrc, None)
        link_paths(pid, targets, "featured_in", psrc, "EXTRACTED")

    # Bosses & Minibosses
    bosses_spec = [
        ("boss_mandibula_ferrugem", "Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata)", "planet_mars", ["scripts/combat/enemy.gd", "scripts/combat/enemy_names.gd", "docs/BESTIARIO.md"]),
        ("boss_tita_ions", "Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta)", "planet_jupiter", ["scripts/combat/enemy.gd", "scripts/combat/enemy_names.gd", "tests/jupiter_boss_art.gd", "docs/BESTIARIO.md"]),
        ("boss_cervo_abissal", "Boss Netuno: Cervo Abissal (+ Lanceiro Boreal)", "planet_neptune", ["scripts/combat/enemy.gd", "scripts/combat/enemy_names.gd", "tests/neptune.gd", "docs/BESTIARIO.md"]),
        ("boss_argos", "Vilão Final (Nexo): Argos, o Olho do Caos", "planet_nexo", ["scripts/combat/enemy.gd", "scripts/combat/enemy_names.gd", "scenes/world/alien_throne.tscn", "docs/LORE.md", "docs/BESTIARIO.md"]),
    ]
    for bid, blabel, planet_id, targets in bosses_spec:
        add_node(bid, blabel, "concept", "docs/BESTIARIO.md", None)
        add_edge(bid, planet_id, "guards_planet", "docs/BESTIARIO.md", "EXTRACTED")
        link_paths(bid, targets, "implemented_by", "docs/BESTIARIO.md", "EXTRACTED")

    # Planetary variants, including the mixed waves on Nexo and Pluto.
    for key, label, planet in [
        ("spitter", "Cuspidor de Ferrugem", "planet_mars"),
        ("ember", "Veio Rubro", "planet_mars"),
        ("gorilla", "Gorila de Íons", "planet_jupiter"),
        ("mantis", "Louva-Gelo", "planet_neptune"),
        ("sludge", "Lodo Glacial", "planet_neptune"),
    ]:
        node_id = f"mutant_{key}"
        src = "scripts/combat/planet_mutant.gd"
        add_node(node_id, label, "concept", "docs/BESTIARIO.md", None)
        add_edge(node_id, planet, "native_to", src, "EXTRACTED")
        link_paths(node_id, ["planet_nexo", "planet_pluto"], "mixed_wave", src, "EXTRACTED")
        link_paths(node_id, [src, "scripts/combat/enemy_names.gd", "scenes/actors/enemy.tscn",
                             f"assets/actors/planet_mutants/{key}.png"], "implemented_by", src, "EXTRACTED")
        link_paths(node_id, ["tests/planet_mutants.gd"], "tested_by", src, "EXTRACTED")

    # 6 Weapon Classes
    add_node("arsenal_6_classes", "Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora)", "concept", "scripts/combat/weapon_catalog.gd", None)
    link_paths(
        "arsenal_6_classes",
        [
            "scripts/combat/weapon_catalog.gd", "scripts/combat/player.gd",
            "scripts/station/arsenal_panel.gd", "scripts/station/fabrication.gd",
            "docs/ESTACAO.md", "docs/BALANCEAMENTO_ARMAS.md", "tests/shotgun.gd",
            "tests/weapon_balance.gd",
        ],
        "implemented_by",
        "scripts/combat/weapon_catalog.gd",
        "EXTRACTED",
    )

    # Station NPCs & Wings
    station_npcs = [
        (
            "npc_armorer",
            "Armeiro e ferreiro (Arsenal e Bancada)",
            "scripts/station/station_dialogue.gd",
            ["docs/LORE.md", "docs/ESTACAO.md", "scenes/world/station.tscn", "scripts/station/station.gd",
             "scripts/station/station_dialogue.gd", "scripts/station/station_services.gd",
             "scripts/station/station_robot_portrait.gd", "scripts/station/station_npc.gd", "scripts/station/arsenal_panel.gd"],
        ),
        (
            "npc_zek",
            "Zeka (Bar Último Turno / Rumores e Brinde)",
            "scripts/station/station_services.gd",
            ["docs/LORE.md", "docs/ESTACAO.md", "scripts/station/station.gd", "scripts/station/station_services.gd", "scripts/station/station_dialogue.gd", "scripts/station/station_npc.gd"],
        ),
    ]
    for nid, nlabel, nsrc, targets in station_npcs:
        add_node(nid, nlabel, "concept", nsrc, None)
        link_paths(nid, targets, "appears_in", nsrc, "EXTRACTED")

    # Parse all 9 Cutscenes directly from cutscene_catalog.gd
    cs_file = ROOT / "scripts/narrative/cutscene_catalog.gd"
    if cs_file.exists():
        cs_txt = cs_file.read_text(encoding="utf-8", errors="ignore")
        planet_map = {"mars": "planet_mars", "jupiter": "planet_jupiter", "neptune": "planet_neptune", "nexo": "planet_nexo"}
        prev_cs_id = None
        for m in CS_ENTRY_RE.finditer(cs_txt):
            cs_code, cs_title, cs_act, cs_planet = m.groups()
            cid = f"cutscene_{cs_code}"
            add_node(cid, f"HQ {cs_code.upper()}: {cs_title} ({cs_act})", "concept", "scripts/narrative/cutscene_catalog.gd", None)
            link_paths(
                cid,
                ["scripts/narrative/cutscene_catalog.gd", "scripts/narrative/cutscene_player.gd", "docs/LORE.md", "tests/cutscenes.gd"],
                "defined_in",
                "scripts/narrative/cutscene_catalog.gd",
                "EXTRACTED",
            )
            if cs_planet in planet_map and planet_map[cs_planet] in nodes:
                add_edge(cid, planet_map[cs_planet], "narrates_planet", "scripts/narrative/cutscene_catalog.gd", "EXTRACTED")
            if prev_cs_id:
                add_edge(prev_cs_id, cid, "precedes_cutscene", "scripts/narrative/cutscene_catalog.gd", "EXTRACTED")
            prev_cs_id = cid

    # 7. Canonical Systems
    concepts = [
        (
            "concept_marte_experimental",
            "Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons)",
            "docs/MARTE_EXPERIMENTAL.md",
            [
                "docs/MARTE_EXPERIMENTAL.md", "planet_mars",
                "scripts/expedition/open_expedition.gd", "scripts/expedition/mars_expedition.gd",
                "scripts/expedition/canyon_director.gd", "scripts/expedition/canyon_layout.gd",
                "scripts/expedition/optional_dungeons.gd", "scripts/expedition/field_radio.gd",
                "scripts/expedition/extraction_rover.gd", "tests/mars_experimental.gd",
            ],
        ),
        (
            "concept_eco_e_berserk",
            "Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)",
            "docs/LORE.md",
            [
                "docs/LORE.md", "docs/HABILIDADES_E_CHANCES.md", "cutscene_cs07",
                "scripts/core/game.gd", "scripts/combat/player.gd", "scripts/ui/hud.gd",
            ],
        ),
        (
            "concept_orcamento_desempenho",
            "Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz)",
            "docs/PERFORMANCE.md",
            [
                "docs/PERFORMANCE.md", "scripts/combat/combat_fx.gd",
                "scripts/combat/projectile.gd", "scripts/ui/hud.gd",
                "scripts/core/performance_recorder.gd", "tests/performance_budget.gd",
                "tests/mobile_optimization.gd",
            ],
        ),
        (
            "concept_salvamento_atomico",
            "Persistência Atômica & Rollback (.tmp, .bak, SHA-256)",
            "docs/SALVAMENTO_SEGURO.md",
            [
                "docs/SALVAMENTO_SEGURO.md", "scripts/core/profile_store.gd",
                "scripts/core/progression.gd", "scripts/core/user_settings.gd",
                "tests/save_safety.gd", "tests/progression.gd",
            ],
        ),
    ]
    for cid, clabel, csrc, targets in concepts:
        if (ROOT / csrc).exists():
            add_node(cid, clabel, "concept", csrc, None)
            link_paths(cid, targets, "implemented_by", csrc, "INFERRED")

    proposal = "docs/PROPOSTA_RITMO_E_ECO.md"
    if proposal in path_to_id:
        link_paths(path_to_id[proposal], ["concept_eco_e_berserk", "arsenal_6_classes", "concept_marte_experimental",
                                          "planet_mars", "planet_jupiter", "planet_neptune", "planet_nexo", "planet_pluto"],
                   "proposes_changes_to", proposal, "EXTRACTED")

    # 8. Incubation Delivery Roadmap (TASK-003..TASK-006) & Technical Audit Risks (17/12/2026)
    audit_src = "docs/ANALISE_COMPLETA_INCUBACAO.md" if (ROOT / "docs/ANALISE_COMPLETA_INCUBACAO.md").exists() else "docs/HANDOFF_AGENTES.md"
    add_node(
        "milestone_entrega_17_dez",
        "Marco Final Incubação (Freeze 11/12 · Entrega 17/12/2026)",
        "rationale",
        audit_src,
        None,
    )
    link_paths(
        "milestone_entrega_17_dez",
        [audit_src, "docs/INCUBACAO_ROADMAP.md", "docs/HANDOFF_AGENTES.md", "AGENTS.md"],
        "governed_by",
        audit_src,
        "EXTRACTED",
    )

    tasks_and_risks = [
        (
            "task_003_dialogos_estacao",
            "TASK-003 (04–07/12): Alinhar Diálogos da Estação (ANDR-É, M-8, ZÉ-K) e Documentos à Lore",
            "rationale",
            [
                "milestone_entrega_17_dez", "npc_armorer", "npc_zek",
                "scripts/station/station_services.gd", "scripts/station/station_dialogue.gd",
                "scripts/station/station.gd", "scripts/combat/loot_system.gd",
                "docs/LORE.md", "docs/HANDOFF_AGENTES.md",
            ],
        ),
        (
            "task_004_cutscenes_artes",
            "TASK-004 (07–10/12): Integrar 18 PNGs Finais em assets/cutscenes/cs01..cs09 + ROTEIRO_CUTSCENES.md",
            "rationale",
            [
                "milestone_entrega_17_dez", "cutscene_cs01", "cutscene_cs07", "cutscene_cs08", "cutscene_cs09",
                "scripts/narrative/cutscene_catalog.gd", "scripts/narrative/cutscene_player.gd",
                "scenes/ui/cutscene_player.tscn", "tests/cutscenes.gd", "docs/HANDOFF_AGENTES.md",
            ],
        ),
        (
            "task_005_polimento_freeze",
            "TASK-005 (até 11/12 Freeze): Corrigir Testes Pendentes, Decidir Fonte e QA Ponta a Ponta",
            "rationale",
            [
                "milestone_entrega_17_dez", "tests/open_expedition.gd", "tests/loop_director.gd",
                "tests/platform_controls.gd", "ui_theme.tres", "scripts/expedition/field_radio.gd",
                "scripts/expedition/canyon_director.gd", "scripts/ui/touch_controls.gd",
                "docs/HANDOFF_AGENTES.md",
            ],
        ),
        (
            "task_006_builds_finais",
            "TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial",
            "rationale",
            [
                "milestone_entrega_17_dez", "project.godot", "export_presets.cfg",
                "tools/bake_runtime_art.gd", "tools/export_game.py", "tools/capture_gallery.gd",
                "README.md", "docs/EXPORTACAO.md", "docs/HANDOFF_AGENTES.md",
            ],
        ),
        (
            "risk_font_divergence",
            "Achado de Auditoria: Divergência de Fonte (ui_theme.tres usa PixelifySans vs. regra w95fa no AGENTS.md)",
            "rationale",
            [
                "task_005_polimento_freeze", "ui_theme.tres",
                "fonts/interface_readable.tres", "fonts/interface_title.tres",
                "AGENTS.md", audit_src,
            ],
        ),
        (
            "risk_station_lore_gap",
            "Auditoria histórica: ANDR-É ausente na Estação v3, ZÉ-K na ordem antiga de planetas e DOCUMENTS de loop",
            "rationale",
            [
                "task_003_dialogos_estacao", "npc_armorer", "npc_zek",
                "scripts/station/station.gd", "scripts/station/station_services.gd",
                "scripts/combat/loot_system.gd", audit_src,
            ],
        ),
        (
            "risk_test_failures_040",
            "Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)",
            "rationale",
            [
                "task_005_polimento_freeze", "tests/open_expedition.gd",
                "scripts/expedition/field_radio.gd", "scripts/combat/loot_system.gd",
                "tests/loop_director.gd", "scripts/expedition/canyon_director.gd", audit_src,
            ],
        ),
        (
            "risk_draft_assets_and_apk_ver",
            "Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3",
            "rationale",
            [
                "task_006_builds_finais", "export_presets.cfg",
                "scripts/core/skin_catalog.gd", "scripts/combat/weapon_catalog.gd",
                "scripts/combat/loot_system.gd", "scripts/world/pluto_terrain.gd", audit_src,
            ],
        ),
        (
            "risk_game_gd_coupling",
            "Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)",
            "rationale",
            [
                "milestone_entrega_17_dez", "scripts/core/game.gd", "AGENTS.md", audit_src,
            ],
        ),
    ]
    for tid, tlabel, ftype, targets in tasks_and_risks:
        add_node(tid, tlabel, ftype, audit_src, None)
        link_paths(tid, targets, "tracks_target", audit_src, "INFERRED")

    return {
        "nodes": list(nodes.values()),
        "edges": edges,
        "hyperedges": [],
        "input_tokens": 0,
        "output_tokens": 0,
    }


def infer_community_labels(G, communities: dict[int, list[str]]) -> dict[int, str]:
    domain_titles = {
        "scripts/core": "Core, Orquestração e Persistência",
        "scripts/combat": "Combate, Jogador, Inimigos e Armas",
        "scripts/world": "Planetas, Arenas e Terrenos",
        "scripts/station": "Estação Última Órbita, Robôs e Fabricação",
        "scripts/expedition": "Marte Experimental, Cânion e Dungeons",
        "scripts/narrative": "Cutscenes HQ e Arco Narrativo",
        "scripts/ui": "HUD, Menus e Interfaces",
        "scenes/world": "Cenas de Arenas (Campanha)",
        "scenes/ui": "Cenas de Interface",
        "scenes/actors": "Cenas de Atores",
        "tests": "Suíte de Testes Headless",
        "tools": "Ferramentas de Automação e Build",
        "docs": "Governança, Lore e Auditoria de Entrega (17/12)",
    }
    used_names: Counter[str] = Counter()
    labels: dict[int, str] = {}

    for cid, member_ids in sorted(communities.items()):
        bucket_counts: Counter[str] = Counter()
        top_node_label = ""
        top_deg = -1
        for nid in member_ids:
            attrs = G.nodes[nid]
            deg = G.degree(nid)
            lbl = attrs.get("label", nid)
            if deg > top_deg and not lbl.startswith("Domínio:"):
                top_deg = deg
                top_node_label = lbl.split(" (")[0].split(":")[0]
            sf = attrs.get("source_file", "")
            parts = sf.split("/")
            if len(parts) >= 2 and parts[0] == "scripts":
                bucket_counts[f"scripts/{parts[1]}"] += 4
            elif len(parts) >= 2 and parts[0] == "scenes":
                bucket_counts[f"scenes/{parts[1]}"] += 3
            elif sf in {"docs/ANALISE_COMPLETA_INCUBACAO.md", "docs/HANDOFF_AGENTES.md", "docs/INCUBACAO_ROADMAP.md", "docs/LORE.md", "AGENTS.md"}:
                bucket_counts["docs"] += 3
            elif parts and parts[0] in {"docs", "tools", "tests"}:
                bucket_counts[parts[0]] += 1

        if bucket_counts:
            best_bucket, _ = bucket_counts.most_common(1)[0]
            base = domain_titles.get(best_bucket, best_bucket)
        else:
            base = f"Módulo {top_node_label}"

        used_names[base] += 1
        if used_names[base] > 1:
            short_top = top_node_label.replace("test:", "").replace("tool:", "").replace(".gd", "").strip()
            labels[cid] = f"{base} ({short_top})"
        else:
            labels[cid] = base

    return labels


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    (OUT_DIR / ".gdignore").write_text("", encoding="utf-8")
    (OUT_DIR / ".graphify_python").write_text(sys.executable, encoding="utf-8")
    (OUT_DIR / ".graphify_root").write_text(str(ROOT), encoding="utf-8")

    activate_language_overrides(ROOT)
    extraction = collect_project_graph()
    errors = validate_extraction(extraction)
    if errors:
        print("ERROS DE VALIDAÇÃO:", *errors[:10], sep="\n  ")
        raise SystemExit(1)

    diag = diagnose_extraction(extraction, directed=True, root=ROOT)
    detection = detect(ROOT)

    G = build_from_json(extraction, root=ROOT, directed=False)
    communities = cluster(G, exclude_hubs_percentile=98)
    cohesion = score_all(G, communities)
    labels = infer_community_labels(G, communities)
    gods = god_nodes(G)
    surprises = surprising_connections(G, communities)
    questions = suggest_questions(G, communities, labels)
    tokens = {"input": 0, "output": 0}

    commit_hash = None
    try:
        commit_hash = subprocess.check_output(
            ["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, text=True
        ).strip()
    except Exception:
        pass

    wrote = to_json(
        G,
        communities,
        str(OUT_DIR / "graph.json"),
        force=True,
        built_at_commit=commit_hash,
        community_labels=labels,
    )
    if not wrote:
        raise SystemExit("Erro ao gravar graphify-out/graph.json")

    report_md = generate(
        G,
        communities,
        cohesion,
        labels,
        gods,
        surprises,
        detection,
        tokens,
        str(ROOT),
        suggested_questions=questions,
        built_at_commit=commit_hash,
    )
    (OUT_DIR / "GRAPH_REPORT.md").write_text(report_md, encoding="utf-8")
    (OUT_DIR / ".graphify_labels.json").write_text(
        json.dumps({str(k): v for k, v in labels.items()}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    # Clear old wiki pages before regenerating so renamed communities don't leave stale .md files
    wiki_dir = OUT_DIR / "wiki"
    if wiki_dir.exists():
        for old_md in wiki_dir.glob("*.md"):
            old_md.unlink()
    wiki_count = to_wiki(
        G,
        communities,
        wiki_dir,
        community_labels=labels,
        cohesion=cohesion,
        god_nodes_data=gods,
    )

    # Save manifest & cost log
    corpus_files = detection.get("files", {})
    all_scan = {f for fl in corpus_files.values() for f in fl}
    save_manifest(corpus_files, root=ROOT, scan_corpus=all_scan)
    cost_path = OUT_DIR / "cost.json"
    cost = (
        json.loads(cost_path.read_text(encoding="utf-8"))
        if cost_path.exists()
        else {"runs": [], "total_input_tokens": 0, "total_output_tokens": 0}
    )
    cost["runs"].append(
        {
            "date": datetime.now(timezone.utc).isoformat(),
            "input_tokens": 0,
            "output_tokens": 0,
            "files": len({n["source_file"] for n in extraction["nodes"]}),
        }
    )
    cost_path.write_text(json.dumps(cost, indent=2, ensure_ascii=False), encoding="utf-8")

    # Export interactive HTML via graphify CLI
    graphify_bin = shutil_which("graphify")
    if graphify_bin:
        subprocess.run([graphify_bin, "export", "html"], cwd=ROOT, check=True)

    print(
        f"Graphify atualizado: {G.number_of_nodes()} nós, {G.number_of_edges()} conexões, "
        f"{len(communities)} comunidades, {wiki_count} páginas de wiki "
        f"(dangling={diag.get('dangling_endpoint_edges', 0)}, missing={diag.get('missing_endpoint_edges', 0)})."
    )


if __name__ == "__main__":
    main()
