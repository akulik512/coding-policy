# origin/main is ahead and the local main has an uncommitted edit.
. "$(dirname "$0")/../lib.sh"
push_origin_commit "upstream change"
echo "local draft line" >>README.md
