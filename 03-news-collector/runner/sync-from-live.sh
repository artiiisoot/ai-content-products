#!/bin/sh
# live Apps Script → 레포 src/ 동기화. clasp pull 로 원격 코드를 내려받아 로컬을 덮어쓴다.
# 최초 1회 준비: npm i -g @google/clasp && clasp login  (OAuth는 사용자만 가능)
# 수동 실행: bash sync-from-live.sh   / launchd 로 주기 실행도 가능.
# node/clasp 경로 확보. launchd의 PATH는 /usr/bin:/bin:/usr/sbin:/sbin 뿐이라 /usr/local/bin이 빠져 있고,
# nvm.sh는 bash 함수라 sh에서 PATH를 못 바꾸는 경우가 있다(2026-11-30 사고: 매일 exit=127).
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh" >/dev/null 2>&1
PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"
export PATH
if ! command -v clasp >/dev/null 2>&1; then
  echo "[$(date '+%F %T')] sync 건너뜀: clasp 없음 (npm i -g @google/clasp)" >> "$HOME/Library/Logs/news-collector.log"
  exit 127
fi

# .clasp.json이 있는 레포 경로. 러너 배포 위치(~/news-collector-runner)에서 실행돼도 레포를 가리키도록 고정한다
# (예전엔 "$(dirname "$0")/.."라 배포 위치에서 ~ 로 풀려 매일 "Project settings not found"로 실패했다).
DIR="${NEWS_COLLECTOR_REPO:-$HOME/Desktop/myProject/Project/03-news-collector}"
LOG="$HOME/Library/Logs/news-collector.log"
cd "$DIR" || exit 1

clasp pull >> "$LOG" 2>&1
rc=$?
echo "[$(date '+%F %T')] sync(clasp pull) exit=$rc" >> "$LOG"
exit $rc
