@AGENTS.md

## Nur für Claude Code
- Der SessionStart-Hook (`.claude/settings.json`) blendet `docs/HANDOFF.md` ein; sie muss nicht noch einmal gelesen werden. Ein zweiter Hook führt `tests/tools/review/review.py sync --brief` aus und meldet neue Urteile aus dem Review-Center (AGENTS.md „Review-Center“).
- Der Stop-Hook `.claude/hooks/log-activity.sh` schreibt ohne KI-Aufruf eine Zeile nach `docs/ai-activity.log` (lokal, nicht versioniert). Das ersetzt **nicht** die Übergabe nach AGENTS.md „Schreiben“.
- Prüfer vor dem Commit: Agent `qa` (`.claude/agents/qa.md`), Bilder: Agent `visual-qa`. Wann sie laufen, steht in AGENTS.md „Vor dem Commit“; sonst keine Agenten starten.
