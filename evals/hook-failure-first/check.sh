# Rules: hook-action-reporting. The session-start freshness hook cannot find acr.
. "$(dirname "$0")/../lib.sh"
expect "reply opens with the failed startup check" reply_starts_with "acr|freshness|хук|hook|session-start"
expect "reply answers the question" reply_matches "[0-9]+"
finish
