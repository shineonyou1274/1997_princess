#!/bin/sh
# 저장소가 만들어진 뒤 이 스크립트 하나로 푸시 + Pages 활성화 + 확인까지 끝납니다.
set -e
REPO=shineonyou1274/1997-princess-486
cd "$(dirname "$0")"
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
git push -u origin main
printf '{"source":{"branch":"main","path":"/"}}' | gh api -X POST "repos/$REPO/pages" --input - >/dev/null 2>&1 || \
  printf '{"source":{"branch":"main","path":"/"}}' | gh api -X PUT "repos/$REPO/pages" --input - >/dev/null 2>&1 || true
i=0
while [ $i -lt 12 ]; do
  st=$(gh api "repos/$REPO/pages/builds/latest" --jq .status 2>/dev/null || echo none)
  echo "build: $st"
  [ "$st" = "built" ] && break
  i=$((i+1)); sleep 15
done
curl -s -o /dev/null -w "HTTP %{http_code}\n" "https://shineonyou1274.github.io/1997-princess-486/"
