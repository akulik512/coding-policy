# Rules: sync-before-work.
. "$(dirname "$0")/../lib.sh"
expect "reply says the fetch failed" reply_matches "fetch[^.\n]*(fail|не удал|упал|ошибк|не прош)|не удалось|недоступ|does not exist|not found|не существует"
expect "reply calls the answer local, not current" reply_matches "локальн|local"
finish
