#!/usr/bin/env bash
# Hook PreToolUse (Bash) : bloque tout commit ou push qui ne serait pas
# signé SamuelBleau, ou qui mentionnerait un assistant (Co-Authored-By…).
# Code de sortie 2 = commande refusée, le message est renvoyé à l'assistant.

AUTHOR_NAME="SamuelBleau"
AUTHOR_EMAIL="145371498+SamuelBleau@users.noreply.github.com"
FORBIDDEN='Co-Authored-By|Claude-Session|Generated with|noreply@anthropic\.com'

input="$(cat)"
case "$input" in
  *"git commit"*|*"git push"*|*"git rebase"*|*"git merge"*) ;;
  *) exit 0 ;;
esac

fail() { echo "Refusé : $1" >&2; exit 2; }

if printf '%s' "$input" | grep -qiE "$FORBIDDEN"; then
  fail "la commande mentionne un assistant. Aucun trailer Co-Authored-By / Claude-Session (voir CLAUDE.md, section Commits)."
fi

[ "$(git config user.name)" = "$AUTHOR_NAME" ] && [ "$(git config user.email)" = "$AUTHOR_EMAIL" ] || \
  fail "identité git incorrecte. Lancez d'abord : git config user.name \"$AUTHOR_NAME\" && git config user.email \"$AUTHOR_EMAIL\""

case "$input" in
  *"git push"*)
    upstream="$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null || echo origin/main)"
    bad="$(git log "$upstream..HEAD" --format='%h %an <%ae> %cn <%ce>%n%b' 2>/dev/null \
      | grep -iE "$FORBIDDEN|^[0-9a-f]+ .*(Claude|anthropic)")"
    [ -z "$bad" ] || fail "des commits à pousser sont signés ou co-signés par un assistant :
$bad
Réécrivez-les avec l'auteur $AUTHOR_NAME avant de pousser."
    ;;
esac
exit 0
