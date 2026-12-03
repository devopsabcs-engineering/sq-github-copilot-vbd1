#!/usr/bin/env python3
"""Contrôle du paquet publiable : refuse les fichiers et contenus qui ne doivent jamais être publiés.

Sortie : 0 si aucun constat, 1 si constats, 2 si configuration invalide (liste de termes absente).
Aucun contenu correspondant n'est jamais affiché : seulement le fichier, la ligne et la règle.
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import unicodedata
import zipfile
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable, Iterator

REPO_ROOT = Path(__file__).resolve().parents[2]
TERMS_FILE = REPO_ROOT / "termes-interdits.txt"

# GUID publics de produit autorisés (identifiants documentés, pas des identifiants d'environnement).
GUID_ALLOWLIST = frozenset(
    {
        # Type de vérification « Approbation » d'Azure DevOps (scripts/organisateur/Initialiser-Binomes.ps1).
        "8c6f20a7-a545-4486-9777-f762fafe0d4d",
        # Ressource Entra ID d'Azure DevOps (scripts/organisateur/Initialiser-Depots.ps1).
        "499b84ac-1321-427f-aa17-267ca6975798",
        # GUID nul, utilisé comme valeur de remplacement.
        "00000000-0000-0000-0000-000000000000",
    }
)
ALLOWED_EMAIL_DOMAIN = "example.org"
# Courriels d'auteurs publics dans les en-têtes de licence du JavaScript livré par le thème (code tiers),
# tolérés seulement sous VENDOR_PREFIX : mkdocs-material et le segmenteur lunr tinyseg.
VENDOR_PREFIX = "assets/javascripts/"
VENDOR_EMAIL_DOMAINS = frozenset({"squidfunk.com", "chasen.org"})

FORBIDDEN_SUFFIXES = (".docx", ".tfstate", ".tfstate.backup", ".tfplan")
FORBIDDEN_DIRS = frozenset({".terraform"})
SKIPPED_DIRS = frozenset({".git", ".venv", "node_modules", "__pycache__"})
FILE_EXTENSIONS_NOT_DOMAINS = frozenset({"png", "jpg", "jpeg", "gif", "svg", "webp", "css", "js", "ico"})

GUID_RE = re.compile(r"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b")
# Quantificateurs possessifs et ancrage au début du mot : temps linéaire sur le JavaScript minifié.
EMAIL_RE = re.compile(r"(?<![A-Za-z0-9._%+-])[A-Za-z0-9._%+-]++@((?:[A-Za-z0-9-]++\.)++[A-Za-z]{2,})")
USER_PATH_RE = re.compile(
    r"(?:\b[A-Za-z]:(?:\\{1,2}|/)Users(?:\\{1,2}|/)[A-Za-z0-9._-]+"
    r"|(?<![\w.])/home/[a-z_][a-z0-9_.-]*"
    r"|(?<![\w.])/Users/[A-Za-z][A-Za-z0-9._-]*)"
)
PPTX_TEXT_RE = re.compile(r"<a:t>([^<]*)</a:t>")
XML_TAG_RE = re.compile(r"<[^>]+>")


@dataclass(frozen=True)
class Finding:
    location: str
    line: int
    rule: str

    def __str__(self) -> str:
        return f"{self.location}:{self.line}: {self.rule}"


def load_terms(env_value: str | None, terms_file: Path) -> list[str] | None:
    """Retourne la liste des termes interdits, ou None si aucune source n'est disponible."""
    raw = env_value if env_value and env_value.strip() else None
    if raw is None and terms_file.is_file():
        raw = terms_file.read_text(encoding="utf-8")
    if raw is None:
        return None
    terms = [t.strip() for t in re.split(r"[;\r\n]+", raw)]
    return [t for t in terms if t and not t.startswith("#")]


def _email_allowed(domain: str, vendor: bool = False) -> bool:
    domain = domain.lower()
    if domain == ALLOWED_EMAIL_DOMAIN or domain.endswith("." + ALLOWED_EMAIL_DOMAIN):
        return True
    if vendor and domain in VENDOR_EMAIL_DOMAINS:
        return True
    return domain.rsplit(".", 1)[-1] in FILE_EXTENSIONS_NOT_DOMAINS


def _fold(value: str) -> str:
    """Minuscules sans accents ; tirets, points, soulignés et espaces ramenés à une espace."""
    decomposed = unicodedata.normalize("NFKD", value)
    stripped = "".join(c for c in decomposed if not unicodedata.combining(c))
    return re.sub(r"[\s\-_.]+", " ", stripped.lower())


def scan_text(location: str, text: str, terms: list[str]) -> Iterator[Finding]:
    lowered_terms = [_fold(t) for t in terms]
    vendor = location.startswith(VENDOR_PREFIX)
    for line_no, line in enumerate(text.splitlines(), start=1):
        for match in GUID_RE.finditer(line):
            if match.group(0).lower() not in GUID_ALLOWLIST:
                yield Finding(location, line_no, "GUID non autorisé")
        for match in EMAIL_RE.finditer(line) if "@" in line else ():
            if not _email_allowed(match.group(1), vendor):
                yield Finding(location, line_no, "courriel hors example.org")
        if USER_PATH_RE.search(line):
            yield Finding(location, line_no, "chemin de profil utilisateur")
        lowered = _fold(line)
        for index, term in enumerate(lowered_terms, start=1):
            if term in lowered:
                yield Finding(location, line_no, f"terme interdit n° {index}")


def _pptx_entry_text(name: str, xml: str) -> str | None:
    if re.fullmatch(r"ppt/(slides/slide|notesSlides/notesSlide)\d+\.xml", name):
        return "\n".join(PPTX_TEXT_RE.findall(xml))
    if name in ("docProps/core.xml", "docProps/app.xml"):
        return XML_TAG_RE.sub("\n", xml)
    return None


def scan_pptx(location: str, data: Path | bytes, terms: list[str]) -> Iterator[Finding]:
    import io

    source = io.BytesIO(data) if isinstance(data, bytes) else data
    try:
        with zipfile.ZipFile(source) as archive:
            for name in sorted(archive.namelist()):
                if not name.endswith(".xml"):
                    continue
                text = _pptx_entry_text(name, archive.read(name).decode("utf-8", errors="replace"))
                if text is not None:
                    yield from scan_text(f"{location}!{name}", text, terms)
    except zipfile.BadZipFile:
        yield Finding(location, 0, "fichier .pptx illisible")


def _forbidden_name(rel_path: str) -> str | None:
    parts = re.split(r"[\\/]", rel_path)
    if any(p in FORBIDDEN_DIRS for p in parts[:-1]):
        return "dossier .terraform/ interdit"
    if rel_path.lower().endswith(FORBIDDEN_SUFFIXES):
        return "type de fichier interdit"
    return None


def scan_bytes(location: str, data: bytes, terms: list[str]) -> Iterator[Finding]:
    rule = _forbidden_name(location)
    if rule:
        yield Finding(location, 0, rule)
        return
    if location.lower().endswith(".pptx"):
        yield from scan_pptx(location, data, terms)
        return
    if b"\x00" in data[:8192]:
        return
    yield from scan_text(location, data.decode("utf-8", errors="replace"), terms)


def scan_directory(root: Path, terms: list[str]) -> Iterator[Finding]:
    for current, dirs, files in os.walk(root):
        dirs[:] = sorted(d for d in dirs if d not in SKIPPED_DIRS)
        for name in sorted(files):
            path = Path(current) / name
            rel = path.relative_to(root).as_posix()
            yield from scan_bytes(rel, path.read_bytes(), terms)
        for name in dirs:
            if name in FORBIDDEN_DIRS:
                yield Finding((Path(current) / name).relative_to(root).as_posix() + "/", 0, "dossier .terraform/ interdit")


def _git(args: Iterable[str], cwd: Path) -> bytes:
    return subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True).stdout


def scan_tracked(repo: Path, terms: list[str]) -> Iterator[Finding]:
    for raw in _git(["ls-files", "-z"], repo).split(b"\x00"):
        if not raw:
            continue
        rel = raw.decode("utf-8")
        path = repo / rel
        if path.is_file():
            yield from scan_bytes(rel, path.read_bytes(), terms)


def scan_git_history(repo: Path, terms: list[str]) -> Iterator[Finding]:
    # Format sans auteur ni courriel de commit : seuls le message et les différences sont analysés.
    output = _git(["log", "-p", "--all", "--no-color", "--no-ext-diff", "--format=commit %H%n%B"], repo)
    commit, current_file = "?", "?"
    for diff_line_no, line in enumerate(output.decode("utf-8", errors="replace").splitlines(), start=1):
        if line.startswith("commit ") and len(line) == 47:
            commit = line[7:19]
            current_file = "(message)"
            continue
        if line.startswith("+++ "):
            current_file = line[6:] if line.startswith("+++ b/") else line[4:]
            rule = _forbidden_name(current_file)
            if rule:
                yield Finding(f"{commit}:{current_file}", diff_line_no, rule)
            continue
        if line.startswith(("--- ", "diff --git", "index ", "@@")):
            continue
        for finding in scan_text(f"{commit}:{current_file}", line, terms):
            yield Finding(finding.location, diff_line_no, finding.rule)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Vérifie qu'un paquet ne contient rien de non publiable.")
    parser.add_argument("cible", nargs="?", help="dossier à analyser (défaut : site)")
    parser.add_argument("--sans-termes", action="store_true", help="autoriser l'absence de liste de termes interdits")
    parser.add_argument("--tracked", action="store_true", help="analyser le contenu des fichiers suivis par git")
    parser.add_argument("--git-history", action="store_true", help="analyser la sortie de git log -p")
    parser.add_argument("--termes-fichier", type=Path, default=TERMS_FILE, help="fichier de termes interdits")
    args = parser.parse_args(argv)

    terms = load_terms(os.environ.get("TERMES_INTERDITS"), args.termes_fichier)
    if terms is None:
        if not args.sans_termes:
            print("ERREUR : liste de termes interdits absente (TERMES_INTERDITS ou termes-interdits.txt).", file=sys.stderr)
            print("Utiliser --sans-termes seulement en intégration continue sans secret.", file=sys.stderr)
            return 2
        print("AVERTISSEMENT : analyse sans liste de termes interdits (--sans-termes).", file=sys.stderr)
        terms = []
    else:
        print(f"Liste de termes interdits chargée : {len(terms)} terme(s).")

    findings: list[Finding] = []
    targets: list[str] = []
    if args.cible or not (args.tracked or args.git_history):
        root = Path(args.cible or "site")
        if not root.is_dir():
            print(f"ERREUR : dossier introuvable : {root}", file=sys.stderr)
            return 2
        findings += scan_directory(root, terms)
        targets.append(str(root))
    if args.tracked:
        findings += scan_tracked(REPO_ROOT, terms)
        targets.append("fichiers suivis")
    if args.git_history:
        findings += scan_git_history(REPO_ROOT, terms)
        targets.append("historique git")

    for finding in findings:
        print(finding)
    scope = ", ".join(targets)
    if findings:
        print(f"ÉCHEC : {len(findings)} constat(s) dans {scope}.", file=sys.stderr)
        return 1
    print(f"OK : aucun constat dans {scope}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
