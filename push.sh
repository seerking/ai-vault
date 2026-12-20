#!/bin/bash
# 重新打包并加密交接包，推到 GitHub（密文仓库）
set -euo pipefail
export PATH=/opt/data/tools/bin:$PATH
V=/opt/data/workspace/vault
cd /opt/data/workspace
TMP=$(mktemp -d /opt/data/cache/scratch/vault.XXXX)
# 每次打包前从 live 技能目录刷新包内 skills（避免包内技能过期）
SK="cluster-ssh fleet-status-commands fleet-status-monitoring jianli-seerking-ops openwrt-luci-ubus-ops public-service-exposure seerking-backup-ops seerking-media-hosts ssl-certs-acme tailscale-admin-api typecho-site-ops"
mkdir -p ai-home-handover/skills
for n in $SK; do rm -rf "ai-home-handover/skills/$n"; cp -a "/opt/data/skills/devops/$n" "ai-home-handover/skills/$n"; done
find ai-home-handover/skills -name '__pycache__' -type d -exec rm -rf {} +
# 只打最新一份（非脱敏）资产盘点
INV=$(ls -1t inventory/资产盘点-*.md | grep -v '脱敏' | head -1)
echo "inventory: $INV"
tar czf "$TMP/bundle.tar.gz" --owner=0 --group=0 \
  ai-home-handover "$INV"
age -R "$V/recipients.txt" -o "$V/handover.age" "$TMP/bundle.tar.gz" 2>/dev/null
sha256sum "$TMP/bundle.tar.gz" | awk '{print $1 "  plaintext"}' > "$V/vault.sha256"
sha256sum "$V/handover.age" | awk '{print $1 "  handover.age"}' >> "$V/vault.sha256"
rm -rf "$TMP"
cd "$V"
git add README.md push.sh recipients.txt handover.age vault.sha256 .gitignore
git commit -qm "vault update $(date -u +%Y-%m-%dT%H:%MZ)" || true
TOK=$(cat /opt/data/workspace/.github_token)
git push -q "https://x-access-token:${TOK}@github.com/seerking/ai-vault.git" main
echo "pushed $(sha256sum $V/handover.age | cut -c1-12)"
