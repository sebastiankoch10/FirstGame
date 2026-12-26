@AGENTS.md

## Nur für Claude Code
- Der SessionStart-Hook (`.claude/settings.json`) blendet `docs/HANDOFF.md` ein; sie muss nicht noch einmal gelesen werden. Kommt sie gekürzt an („Output too large“), zuerst ganz lesen.
- **Gedächtnis (Nutzer 26.12.2026):** nur, was nicht schon in AGENTS.md oder `docs/` steht. Wird ein Eintrag überholt oder ist er erledigt, im selben Auftrag löschen oder ändern.
- Der Stop-Hook `.claude/hooks/log-activity.sh` schreibt ohne KI-Aufruf eine Zeile nach `docs/ai-activity.log` (lokal, nicht versioniert). Das ersetzt **nicht** die Übergabe nach AGENTS.md „Schreiben“.
- Prüfer vor dem Commit: Agent `qa` (`.claude/agents/qa.md`), Bilder: Agent `visual-qa`. Wann sie laufen, steht in AGENTS.md „Vor dem Commit“; sonst keine Agenten starten.
