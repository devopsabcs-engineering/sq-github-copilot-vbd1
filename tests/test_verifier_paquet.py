"""Tests unitaires du contrôle du paquet publiable."""

import importlib.util
import os
import subprocess
import sys
import zipfile
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "publication" / "verifier_paquet.py"
_spec = importlib.util.spec_from_file_location("verifier_paquet", SCRIPT)
verifier = importlib.util.module_from_spec(_spec)
sys.modules["verifier_paquet"] = verifier
_spec.loader.exec_module(verifier)

FICTITIOUS_GUID = "12345678-aaaa-bbbb-cccc-1234567890ab"
FORBIDDEN_TERM = "TermeFictifSecret"


def run_cli(*args, env_terms=None):
    env = {k: v for k, v in os.environ.items() if k != "TERMES_INTERDITS"}
    env["PYTHONIOENCODING"] = "utf-8"
    if env_terms is not None:
        env["TERMES_INTERDITS"] = env_terms
    return subprocess.run(
        [sys.executable, str(SCRIPT), *args],
        capture_output=True,
        text=True,
        encoding="utf-8",
        env=env,
        check=False,
    )


def make_pptx(path: Path, slide_text: str, notes_text: str, creator: str) -> None:
    with zipfile.ZipFile(path, "w") as archive:
        archive.writestr("ppt/slides/slide1.xml", f"<p:sld><a:t>{slide_text}</a:t></p:sld>")
        archive.writestr("ppt/notesSlides/notesSlide1.xml", f"<p:notes><a:t>{notes_text}</a:t></p:notes>")
        archive.writestr("docProps/core.xml", f"<cp:coreProperties><dc:creator>{creator}</dc:creator></cp:coreProperties>")


def rules(findings):
    return [f.rule for f in findings]


def test_guid_fictif_refuse_et_guids_autorises_acceptes():
    text = f"a {FICTITIOUS_GUID}\nb 8c6f20a7-a545-4486-9777-f762fafe0d4d\nc 00000000-0000-0000-0000-000000000000"
    findings = list(verifier.scan_text("f.txt", text, []))
    assert [(f.line, f.rule) for f in findings] == [(1, "GUID non autorisé")]


def test_courriel_example_org_accepte_autre_refuse():
    text = "fictif@example.org\nquelqu.un@autre-domaine.com\nlogo@2x.png"
    findings = list(verifier.scan_text("f.txt", text, []))
    assert [(f.line, f.rule) for f in findings] == [(2, "courriel hors example.org")]


def test_domaine_tiers_tolere_seulement_dans_le_javascript_du_theme():
    line = "auteur@squidfunk.com"
    assert list(verifier.scan_text("assets/javascripts/bundle.js", line, [])) == []
    assert rules(verifier.scan_text("index.html", line, [])) == ["courriel hors example.org"]


def test_chemin_profil_utilisateur_refuse():
    findings = list(verifier.scan_text("f.txt", r"voir C:\Users\fictif\doc" + "\n/home/fictif/x", []))
    assert rules(findings) == ["chemin de profil utilisateur"] * 2


def test_fichiers_interdits(tmp_path):
    (tmp_path / "a.docx").write_bytes(b"x")
    (tmp_path / "b.tfstate").write_text("{}")
    (tmp_path / "c.tfplan").write_bytes(b"x")
    (tmp_path / ".terraform").mkdir()
    (tmp_path / "ok.html").write_text("<p>Fictif</p>")
    findings = list(verifier.scan_directory(tmp_path, []))
    assert len(findings) == 4


def test_pptx_texte_notes_et_proprietes(tmp_path):
    make_pptx(tmp_path / "deck.pptx", FICTITIOUS_GUID, "x@autre.com", FORBIDDEN_TERM)
    findings = list(verifier.scan_directory(tmp_path, [FORBIDDEN_TERM]))
    assert sorted(rules(findings)) == ["GUID non autorisé", "courriel hors example.org", "terme interdit n° 1"]
    assert any("docProps/core.xml" in f.location for f in findings)


def test_terme_interdit_jamais_affiche(tmp_path):
    (tmp_path / "page.html").write_text(f"<p>{FORBIDDEN_TERM}</p>", encoding="utf-8")
    result = run_cli(str(tmp_path), env_terms=f"autre;{FORBIDDEN_TERM}")
    assert result.returncode == 1
    assert "terme interdit n° 2" in result.stdout
    assert FORBIDDEN_TERM not in result.stdout + result.stderr


@pytest.mark.parametrize("line", ["Terme Établi Fictif", "terme-etabli-fictif", "TERME_ETABLI.fictif", "terme  établi fictif"])
def test_terme_insensible_aux_accents_et_separateurs(line):
    assert rules(verifier.scan_text("f.txt", line, ["Terme établi fictif"])) == ["terme interdit n° 1"]


def test_liste_absente_echec_ferme(tmp_path):
    (tmp_path / "ok.html").write_text("<p>Fictif</p>")
    absent = tmp_path / "absent.txt"
    assert run_cli(str(tmp_path), "--termes-fichier", str(absent)).returncode == 2
    result = run_cli(str(tmp_path), "--termes-fichier", str(absent), "--sans-termes")
    assert result.returncode == 0
    assert "AVERTISSEMENT" in result.stderr


@pytest.mark.parametrize("raw", ["un;deux", "un\ndeux", "un;\n# commentaire\ndeux"])
def test_separateurs_de_liste(tmp_path, raw):
    assert verifier.load_terms(raw, tmp_path / "absent.txt") == ["un", "deux"]
