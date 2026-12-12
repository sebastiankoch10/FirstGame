"""The user's choice of 12.12.2026: one proposal per row of the concept boards.

A letter picks that proposal; '=' keeps the ability that is built today; None is still open.
Rows that only have a built ability need no entry. NOTES holds what the user added to a row."""
CHOICE = {
    'geschoss':     dict(steel='B', ice='C', bolt='B', wind='A', earth='C', light='B', dark='B'),
    'faecher':      dict(steel='A', fire='B', ice='A', bolt='B', wind='A', earth='A', light='C', dark='A'),
    'strahl':       dict(steel='A', fire='A', bolt='C', wind='C', earth='B', light='C', dark='C'),
    'kette':        dict(steel='A', fire='A', ice='B', wind='B', earth='A', light='A', dark='A'),
    'nova':         dict(steel='A', fire='C', bolt='B', wind='C', earth='C', light='A', dark='C'),
    'regen':        dict(steel='A', fire='B', ice='A', bolt='C', wind='C', earth='C', dark='C'),
    'flaeche':      dict(steel='A', fire='A', ice='C', bolt='A', wind='B', earth='A', dark='C'),
    'wirbel':       dict(steel='A', fire='B', ice='B', bolt='B', earth='C', light='B'),
    'welle':        dict(steel='B', fire='A', ice='C', bolt='B', wind='C', earth='B', light='B', dark='B'),
    'beschwoerung': dict(steel='C', fire='B', ice='C', bolt='A', wind='B', earth='C', light='B', dark='A'),
    'aura':         dict(steel='A', fire='B', bolt='A', wind='C', earth='C', light='B', dark='B'),
    'schild':       dict(steel='A', fire='A', bolt='A', wind='C', dark='C'),
    'begleiter':    dict(steel='C', fire='B', ice='A', bolt='B', dark='A'),
    'schritt':      dict(steel='B', fire='C', ice='B', bolt='A', wind='B', earth='C', light='B'),
    'wall':         dict(steel='B', fire='B', ice='B', bolt='C', wind='C', light='B', dark='C'),
}
NOTES = {
    ('flaeche', 'fire'): 'Nutzer 12.12.: etwas anderes als die Glutspur, der Agent entscheidet.',
    ('beschwoerung', 'earth'): 'Nutzer 12.12.: soll Schaden machen, nicht nur einen Gegner auffressen.',
    ('strahl', 'bolt'): 'vom Nutzer nicht gewählt; C nach Empfehlung des Agenten (Plan-OK 12.12.), bis zum Paket Strahl änderbar.',
}


def chosen(forms, f, el):
    """(state, name, text) of a row: state is 'gebaut', 'gewaehlt' or 'offen' (then name lists the proposals)."""
    R = forms[f]['rows'][el]; c = CHOICE.get(f, {}).get(el, '=' if not R['opts'] else None)
    if c == '=': return 'gebaut', R['built'][0], R['built'][1]
    if c is None: return 'offen', ' / '.join(o[1] for o in R['opts']), ''
    o = next(o for o in R['opts'] if o[0] == c); return 'gewaehlt', o[1], o[2]
