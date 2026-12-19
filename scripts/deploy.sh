#!/usr/bin/env bash
set -euo pipefail
: "${SSH_KEY:?}" "${KNOWN_HOSTS:?}" "${PAGE_URL:?}"
[[ $DEPLOY_HOST =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ && $DEPLOY_USER =~ ^[a-z_][a-z0-9_-]*$ ]]
[[ $DEPLOY_PORT =~ ^[0-9]+$ && $GITHUB_SHA =~ ^[0-9a-f]{40}$ ]]
# Keep the release confined to a separate demo directory.
[[ $DEPLOY_DIR =~ ^/([a-zA-Z0-9_-]+/)*hello-world-demo$ ]]
[[ $PAGE_URL =~ ^https?://[^?#]+/$ ]]
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
umask 077
printf '%s\n' "$SSH_KEY" > "$tmp/key"
printf '%s\n' "$KNOWN_HOSTS" > "$tmp/known_hosts"
unset SSH_KEY KNOWN_HOSTS
remote=(ssh -o BatchMode=yes -o ConnectTimeout=15 -o IdentitiesOnly=yes
        -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$tmp/known_hosts"
        -i "$tmp/key" -p "$DEPLOY_PORT" "$DEPLOY_USER@$DEPLOY_HOST")
sed "s/__REVISION__/$GITHUB_SHA/g" site/index.html > "$tmp/page"
encoded=$(base64 < "$tmp/page" | tr -d '\n')
"${remote[@]}" "bash -s -- install '$DEPLOY_DIR' '$encoded'" < scripts/publish.sh
for attempt in 1 2 3; do
  if curl --fail --silent --show-error --max-time 12 \
      "${PAGE_URL}?release=$GITHUB_SHA" -o "$tmp/live" && cmp -s "$tmp/page" "$tmp/live"; then
    echo "Verified release $GITHUB_SHA"
    exit 0
  fi
  sleep 2
done
echo "Live page verification failed. Rolling back." >&2
"${remote[@]}" "bash -s -- rollback '$DEPLOY_DIR'" < scripts/publish.sh
exit 1
