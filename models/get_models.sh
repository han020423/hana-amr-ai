#!/usr/bin/env bash
# 모델 받기: GitHub Releases(models/release.tsv의 태그)에서 받아 sha256 확인 뒤 설치 위치에 풂.
#
#   bash models/get_models.sh ipc                 # IPC 모델 전부
#   bash models/get_models.sh jetson              # 젯슨 모델 전부
#   bash models/get_models.sh --only yolo_epoch22,yolo_coco
#   bash models/get_models.sh --list
#
# 옵션
#   --only 키,키     표의 키만 (ipc·jetson 대신)
#   --list           표만 보여 줌
#   --cache DIR      받은 파일 두는 곳 (기본 ~/.cache/hana-amr-ai/<태그>)
#   --vlm DIR        VLM 폴더 (기본 <저장소>/vlm)
#   --voice DIR      상태 안내 폴더 (기본 ~/ai_status_voice)
#   --rag DIR        등록 갤러리·DINOv2 폴더 (기본 ~/rag_test)
#   --llm DIR        젯슨 LLM 폴더 (기본 ~/amr_status_llm)
#   --force          이미 있는 폴더를 <폴더>.bak_<시각>으로 옮기고 새로 풂
#   --keep           다 푼 뒤 받은 파일을 지우지 않음
#
# 필요: bash, curl, sha256sum, python3(3.8 이상). sudo 안 씀.
set -euo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd -- "$here/.." && pwd)"
table="$here/release.tsv"
sums="$here/SHA256SUMS"
tag="$(sed -n 's/^# tag: *//p' "$table")"
base_url="${HANA_AMR_MODELS_URL:-https://github.com/han020423/hana-amr-ai/releases/download/$tag}"

target="" only="" list=false force=false keep=false
cache="$HOME/.cache/hana-amr-ai/$tag"
vlm="$repo/vlm" voice="$HOME/ai_status_voice" rag="$HOME/rag_test" llm="$HOME/amr_status_llm"
while (( $# )); do
  case "$1" in
    ipc|jetson) target="$1" ;;
    --only) only="$2"; shift ;;
    --list) list=true ;;
    --cache) cache="$2"; shift ;;
    --vlm) vlm="$2"; shift ;;
    --voice) voice="$2"; shift ;;
    --rag) rag="$2"; shift ;;
    --llm) llm="$2"; shift ;;
    --force) force=true ;;
    --keep) keep=true ;;
    -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
    *) echo "알 수 없는 인자: $1" >&2; exit 2 ;;
  esac
  shift
done

if $list; then
  printf '%-16s %-7s %-6s %s\n' 키 장비 조각 설치위치
  grep -v '^#' "$table" | while IFS=$'\t' read -r key archive sha parts where dest folder mark; do
    printf '%-16s %-7s %-6s %s\n' "$key" "$where" "$parts" "$dest/$folder"
  done
  exit 0
fi
[[ -n "$target$only" ]] || { echo "사용법: bash $0 ipc|jetson  또는 --only 키,키  (--list로 표 보기)" >&2; exit 2; }
for tool in curl sha256sum python3; do
  command -v "$tool" >/dev/null || { echo "$tool 없음" >&2; exit 1; }
done

expand() {  # 설치 위치 글자 바꾸기
  local d="$1"
  d="${d//\{repo\}/$repo}"; d="${d//\{vlm\}/$vlm}"; d="${d//\{voice\}/$voice}"
  d="${d//\{rag\}/$rag}"; d="${d//\{llm\}/$llm}"
  printf '%s' "$d"
}
want_sum() { awk -v f="$1" '$2 == f || $2 == "*"f {print $1}' "$sums"; }
fetch() {  # 파일 하나 받기(있고 해시 맞으면 건너뜀)
  local file="$1" want got
  want="$(want_sum "$file")"
  [[ -n "$want" ]] || { echo "SHA256SUMS에 없음: $file" >&2; return 1; }
  if [[ -f "$cache/$file" ]] && [[ "$(sha256sum "$cache/$file" | cut -d' ' -f1)" == "$want" ]]; then
    echo "  있음: $file"; return 0
  fi
  echo "  받는 중: $file"
  curl -fL --retry 3 --retry-delay 5 --progress-bar -o "$cache/$file.tmp" "$base_url/$file"
  got="$(sha256sum "$cache/$file.tmp" | cut -d' ' -f1)"
  if [[ "$got" != "$want" ]]; then
    rm -f "$cache/$file.tmp"; echo "  해시 다름: $file ($got)" >&2; return 1
  fi
  mv "$cache/$file.tmp" "$cache/$file"
}

mkdir -p "$cache"
done_count=0
while IFS=$'\t' read -r -u 3 key archive sha parts where dest folder mark; do
  [[ -z "$key" || "$key" == \#* ]] && continue
  if [[ -n "$only" ]]; then
    [[ ",$only," == *",$key,"* ]] || continue
  else
    [[ "$where" == "$target" ]] || continue
  fi
  dest="$(expand "$dest")"
  # mark: 폴더가 저장소에 이미 있는 모델(기록 파일만 git에 있음)은 이 파일이 있는지로 설치 여부를 봄. 덮어 풂
  if [[ -n "${mark:-}" ]]; then
    if [[ -e "$dest/$folder/$mark" ]] && ! $force; then
      echo "[$key] 이미 있음, 건너뜀: $dest/$folder (바꾸려면 --force)"; continue
    fi
  elif [[ -e "$dest/$folder" ]]; then
    if $force; then
      mv "$dest/$folder" "$dest/$folder.bak_$(date +%Y%m%d_%H%M%S)"; echo "[$key] 기존 폴더 옮김: $dest/$folder.bak_*"
    else
      echo "[$key] 이미 있음, 건너뜀: $dest/$folder (바꾸려면 --force)"; continue
    fi
  fi
  echo "[$key] → $dest"
  # 조각 받기와 합치기
  if [[ "$parts" == 1 ]]; then
    fetch "$archive"
  else
    for ((i = 0; i < parts; i++)); do fetch "$(printf '%s.part%02d' "$archive" "$i")"; done
    if [[ ! -f "$cache/$archive" ]] || [[ "$(sha256sum "$cache/$archive" | cut -d' ' -f1)" != "$sha" ]]; then
      echo "  합치는 중: $archive ($parts 조각)"
      cat "$cache/$archive".part* > "$cache/$archive.tmp"
      mv "$cache/$archive.tmp" "$cache/$archive"
    fi
  fi
  got="$(sha256sum "$cache/$archive" | cut -d' ' -f1)"
  [[ "$got" == "$sha" ]] || { echo "  묶음 해시 다름: $archive ($got)" >&2; exit 1; }
  # 풀기: 압축 안 맨 위 폴더가 표의 폴더 하나뿐인지, 링크·절대 경로가 없는지 먼저 봄
  mkdir -p "$dest"
  python3 - "$cache/$archive" "$folder" <<'PY'
import sys, tarfile
with tarfile.open(sys.argv[1]) as t:
    names = t.getmembers()
tops = {m.name.split('/')[0] for m in names}
bad = [m.name for m in names if m.issym() or m.islnk() or m.name.startswith('/') or '..' in m.name.split('/')]
if tops != {sys.argv[2]} or bad:
    sys.exit(f'압축 내용이 이상함: 맨 위 {sorted(tops)}, 거부 {bad[:3]}')
PY
  python3 - "$cache/$archive" "$dest" <<'PY'
import sys, tarfile
with tarfile.open(sys.argv[1]) as t:
    if hasattr(tarfile, 'data_filter'):
        t.extractall(sys.argv[2], filter='data')
    else:
        t.extractall(sys.argv[2])
PY
  echo "  풂: $dest/$folder"
  $keep || rm -f "$cache/$archive" "$cache/$archive".part*
  done_count=$((done_count + 1))
done 3< "$table"
echo "끝: $done_count개 풂"
