#!/bin/sh
# launchd 래퍼 — nvm 로드 후 러너 실행, 결과를 로그에 남긴다.
# 사용: run.sh <daily|weekly>
# node 경로 확보. nvm.sh는 bash 함수라 launchd의 sh에서는 PATH를 못 바꾸는 경우가 있고,
# nvm default가 가리키던 버전이 지워지면 node 자체가 사라진다
# (2026-11-30 사고: v22.12.0 제거 후 매 실행 exit=127 "node: command not found", 자동수집 3일 중단).
# 그래서 nvm을 시도한 뒤, 안 되면 실제 설치 경로를 직접 찾는다.
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" >/dev/null 2>&1
if ! command -v node >/dev/null 2>&1; then
  for d in /usr/local/bin /opt/homebrew/bin "$NVM_DIR"/versions/node/*/bin; do
    if [ -x "$d/node" ]; then PATH="$d:$PATH"; break; fi
  done
  export PATH
fi
if ! command -v node >/dev/null 2>&1; then
  echo "node를 찾지 못했습니다. PATH=$PATH" >&2
  exit 127
fi

DIR="$(cd "$(dirname "$0")" && pwd)"
LOG="$HOME/Library/Logs/news-collector.log"
cd "$DIR" || exit 1

node --env-file=.env summarize.mjs "$1" >> "$LOG" 2>&1
rc=$?
echo "[$(date '+%F %T')] $1 exit=$rc" >> "$LOG"
exit $rc
