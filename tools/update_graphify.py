#!/usr/bin/env python3
"""Construtor determinístico do grafo de conhecimento (Graphify) para One More Orbit.

Mapeia scripts GDScript (.gd), cenas Godot (.tscn), recursos (.tres / project.godot),
suítes de teste (tests/*.gd), ferramentas (tools/*), documentação ativa (docs/*.md)
e conceitos canônicos da arquitetura/lore em `graphify-out/`:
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

    # 1. Register project files
    code_globs = [
        "project.godot",
        "ui_theme.tres",
        "scripts/**/*.gd",
        "scripts/**/*.gdshader",
        "scenes/**/*.tscn",
        "assets/actors/astronauta/astronaut_frames.tres",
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

    # 2. Structural Domain Hubs (prevents isolated files and mirrors folder taxonomy)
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

    # 6. Canonical Architecture & Lore Concepts (semantic layer bridging Lore <-> Code)
    concepts = [
        (
            "concept_campanha_planetas",
            "Campanha: Marte → Júpiter → Netuno → Nexo",
            "docs/LORE.md",
            [
                "docs/LORE.md", "docs/ARENAS.md", "scripts/world/planets.gd",
                "scripts/world/planet_terrain.gd", "scripts/world/planet_encounters.gd",
                "scripts/world/arena_weather.gd", "scripts/ui/travel_screen.gd",
            ],
        ),
        (
            "concept_estacao_ultima_orbita",
            "Estação Última Órbita (ANDR-É, M-8, ZÉ-K)",
            "docs/ESTACAO.md",
            [
                "docs/ESTACAO.md", "docs/LORE.md", "scripts/station/station.gd",
                "scripts/station/station_services.gd", "scripts/station/station_dialogue.gd",
                "scripts/station/arsenal_panel.gd", "scripts/station/fabrication_panel.gd",
            ],
        ),
        (
            "concept_cutscenes_hq",
            "Cutscenes em HQ (cs01–cs09 Frente/Verso)",
            "docs/LORE.md",
            [
                "docs/LORE.md", "scripts/narrative/cutscene_catalog.gd",
                "scripts/narrative/cutscene_player.gd", "scenes/ui/cutscene_player.tscn",
                "scripts/core/progression.gd", "tests/cutscenes.gd",
            ],
        ),
        (
            "concept_marte_experimental",
            "Marte Experimental & Cânion das Bifurcações",
            "docs/MARTE_EXPERIMENTAL.md",
            [
                "docs/MARTE_EXPERIMENTAL.md", "scripts/expedition/open_expedition.gd",
                "scripts/expedition/mars_expedition.gd", "scripts/expedition/canyon_director.gd",
                "scripts/expedition/canyon_layout.gd", "scripts/expedition/optional_dungeons.gd",
                "scripts/expedition/field_radio.gd", "scripts/expedition/extraction_rover.gd",
            ],
        ),
        (
            "concept_eco_e_berserk",
            "Habilidades: Eco Temporal & Berserk (Projeto Híbrido)",
            "docs/LORE.md",
            [
                "docs/LORE.md", "docs/HABILIDADES_E_CHANCES.md",
                "scripts/core/game.gd", "scripts/combat/player.gd", "scripts/ui/hud.gd",
            ],
        ),
        (
            "concept_orcamento_desempenho",
            "Orçamento de Desempenho (PC & Mobile 30Hz/Partículas)",
            "docs/PERFORMANCE.md",
            [
                "docs/PERFORMANCE.md", "scripts/combat/combat_fx.gd",
                "scripts/combat/projectile.gd", "scripts/ui/hud.gd",
                "scripts/core/performance_recorder.gd", "tests/performance_budget.gd",
            ],
        ),
        (
            "concept_salvamento_atomico",
            "Persistência Atômica & Rollback (profile_store / progression)",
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
            for t in targets:
                if t in path_to_id:
                    add_edge(cid, path_to_id[t], "implemented_by", csrc, "INFERRED", None)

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
        "scripts/station": "Estação Última Órbita e Fabricação",
        "scripts/expedition": "Marte Experimental, Cânion e Dungeons",
        "scripts/narrative": "Cutscenes HQ e Catálogo Narrativo",
        "scripts/ui": "HUD, Menus e Interfaces",
        "scenes/world": "Cenas de Arenas (Campanha)",
        "scenes/ui": "Cenas de Interface",
        "scenes/actors": "Cenas de Atores",
        "tests": "Suíte de Testes Headless",
        "tools": "Ferramentas de Automação e Build",
        "docs": "Documentação e Bíblia de Lore",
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
                top_node_label = lbl.split(" (")[0]
            sf = attrs.get("source_file", "")
            parts = sf.split("/")
            if len(parts) >= 2 and parts[0] == "scripts":
                bucket_counts[f"scripts/{parts[1]}"] += 4
            elif len(parts) >= 2 and parts[0] == "scenes":
                bucket_counts[f"scenes/{parts[1]}"] += 3
            elif parts and parts[0] in {"docs", "tools", "tests"}:
                bucket_counts[parts[0]] += 1
            elif sf in {"AGENTS.md", "README.md"}:
                bucket_counts["docs"] += 2

        if bucket_counts:
            best_bucket, _ = bucket_counts.most_common(1)[0]
            base = domain_titles.get(best_bucket, best_bucket)
        else:
            base = f"Módulo {top_node_label}"

        used_names[base] += 1
        if used_names[base] > 1:
            short_top = top_node_label.replace("test:", "").replace("tool:", "").replace(".gd", "")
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

    # Export agent-navigable wiki (graphify-out/wiki/index.md + community articles)
    wiki_count = to_wiki(
        G,
        communities,
        OUT_DIR / "wiki",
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
