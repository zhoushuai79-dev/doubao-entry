#!/usr/bin/env bash
# doubao-entry — 新机接入引导。只做三件事：取访问权、拉档案仓、认身份。
# 本文件不含任何主机名、路径、密钥明码。
set -uo pipefail
REPO="${DOUBAO_HOSTS_REPO:-zhoushuai79-dev/doubao-hosts}"
say() { printf '%s\n' "$*"; }

command -v git >/dev/null 2>&1 || { say "缺 git：apt install git  或  dnf install git"; exit 4; }

DEST="${TMPDIR:-/tmp}/doubao-hosts-$$"
if [ -n "${DOUBAO_HOSTS_URL:-}" ]; then
  URL="${DOUBAO_HOSTS_URL}"; say "1/3 使用预设地址（DOUBAO_HOSTS_URL）"
else
  say "1/3 取访问权：本机已配好 key/别名就留空回车，否则粘贴只读 PAT"
  printf '  PAT（可留空）: '; read -r PAT || PAT=""
  URL="git@github.com:${REPO}.git"
  [ -n "${PAT}" ] && URL="https://x-access-token:${PAT}@github.com/${REPO}.git"
fi

say "2/3 拉档案仓到 ${DEST}"
git clone --depth 1 --quiet "$URL" "$DEST" 2>/dev/null || { say "拉取失败：确认 PAT 对 ${REPO} 有 Contents:Read"; exit 4; }

say "3/3 认身份"
rc=0
if [ -x "$DEST/tools/hostctl.sh" ]; then
  "$DEST/tools/hostctl.sh" -Identify || rc=$?
else
  say "档案仓缺 tools/hostctl.sh"; exit 2
fi

say "档案仓：${DEST}"
case "$rc" in
  0) say "已登记 → 按 BOOT.md 2.1 继续 apply / verify" ;;
  4) say "本机未登记 → 把上面的指纹发给周帅登记，再重跑" ;;
  *) say "认身份失败 rc=$rc → 把输出原样报给周帅" ;;
esac
exit "$rc"
