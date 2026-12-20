"""Regression checks for local auditing and RULE.md ownership."""
import json
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import compiler
import pgrms
import validate_repository


@pytest.mark.parametrize("target", ["codex", "antigravity"])
def test_root_entry_cannot_overwrite_rule(tmp_path, monkeypatch, target):
    src = tmp_path / "sample"
    (src / "docs").mkdir(parents=True)
    (src / "RULE.md").write_text(
        "---\nname: sample\ncategory: design\ndescription: demo\n---\nCanonical body", encoding="utf-8"
    )
    (src / "SkIlL.MD").write_text("stale")
    (src / "docs/SKILL.md").write_text("nested")
    (src / "module.pyc").write_bytes(b"ignored")
    monkeypatch.setattr(compiler, "ROOT_DIR", str(tmp_path))
    rule = {"name": "sample", "path": "sample", "audience": "codex-project"}
    compile_target = compiler.COMPILER_MAP[target]
    compile_target([rule], dist_root=str(tmp_path))
    package = tmp_path / target / "skills/sample"
    entry = (package / "SKILL.md").read_text(encoding="utf-8")
    assert entry.endswith("Canonical body")
    assert ("category: design" in entry) == (target == "antigravity")
    assert (package / "docs/SKILL.md").read_text() == "nested"
    assert not (package / "module.pyc").exists()
    assert len(list(package.iterdir())) == 2
    with pytest.raises(ValueError, match="invalid package name"):
        compile_target([dict(rule, name="../bad")], dist_root=str(tmp_path))
    assert (package / "SKILL.md").is_file()
    monkeypatch.setattr(validate_repository, "SOURCE_DIR", str(tmp_path))
    monkeypatch.setattr(validate_repository, "ROOT_DIR", str(tmp_path))
    errors = []
    validate_repository.validate_rule_files(errors)
    assert any("duplicate top-level SKILL.md" in error for error in errors)


def test_audit_is_read_only_and_detects_drift(tmp_path, monkeypatch, capsys):
    home = tmp_path / "home"
    monkeypatch.setenv("VSCODE_USER_PROMPTS_FOLDER", str(tmp_path / "outside"))
    report = pgrms.run_local_audit(str(home))
    assert not home.exists()
    assert set(report["instructions"].values()) == {"missing"}
    assert "personal-app-style" in report[".codex"]["missing"]
    assert "chinese-output-constraint" not in report[".codex"]["missing"]
    assert "chinese-output-constraint" in report[".agent"]["missing"]

    pgrms.run_sync_skills(home_dir=str(home), apply=True)
    skills = home / ".codex/skills"
    for folder in (".codex", ".agents", ".agent"):
        entry = home / folder / "skills/github-release-archiver/SKILL.md"
        assert "current_version" in entry.read_text(encoding="utf-8")
    style = skills / "personal-app-style"
    tokens = json.loads((style / "tokens.json").read_text(encoding="utf-8"))
    assert tokens["default_config"]["primary"] in tokens["primaries"]
    (style / "tokens.json").write_text("local-only secret")
    (skills / "pdf").mkdir()
    (skills / "manual").mkdir()
    (skills / ".system").mkdir()
    (skills / "plan-enhancer/__pycache__").mkdir()
    (skills / "plan-enhancer/__pycache__/test.pyc").write_bytes(b"ignored")
    (home / ".codex/AGENTS.md").write_text("private override")
    (home / ".gemini").mkdir()
    (home / ".gemini/GEMINI.md").write_bytes(b"\xff")
    before = pgrms.hash_file_tree(str(home))
    report = pgrms.run_local_audit(str(home))
    assert pgrms.hash_file_tree(str(home)) == before
    assert report["instructions"]["AGENTS.md"] == "changed"
    assert report["instructions"]["GEMINI.md"] == "skipped"
    assert report[".codex"]["changed"] == ["personal-app-style"]
    assert report[".codex"]["excluded"] == ["pdf"]
    assert report[".codex"]["unmanaged"] == ["manual"]
    assert not report[".codex"]["missing"]
    assert not report[".agents"]["changed"]
    output = capsys.readouterr().out
    assert "private override" not in output and "local-only secret" not in output


def test_audit_skips_indirect_directories(tmp_path, monkeypatch):
    home = tmp_path / "home"
    (home / ".codex/skills").mkdir(parents=True)
    (home / ".codex/AGENTS.md").write_text("must not read")
    original = pgrms.is_link
    monkeypatch.setattr(pgrms, "is_link", lambda path: path == home / ".codex" or original(path))
    report = pgrms.run_local_audit(str(home))
    assert report[".codex"]["skipped"] == [str(home / ".codex/skills")]
    assert report["instructions"]["AGENTS.md"] == "skipped"


def test_personal_style_is_scoped_and_does_not_change_web_family():
    metadata = pgrms.build_repository_metadata()
    def selected(tag):
        return {r["name"] for r in compiler.load_active_rules([tag], metadata=metadata)}
    assert "personal-app-style" in selected("pyqt6")
    assert "personal-app-style" not in selected("python")
    assert "personal-app-style" not in selected("web")
    assert "code-iteration-optimization-specialist" not in metadata["rules"]
    assert not metadata["rules"]["personal-app-style"].get("family")
