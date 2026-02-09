#!/bin/bash

# ============================================================
# ProProg 주주결의서 생성 스크립트
# ============================================================
# 사용법: ./scripts/generate-resolution.sh [결의서명]
# 예시: ./scripts/generate-resolution.sh sample
# ============================================================

set -e  # 에러 발생 시 즉시 종료

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 헬퍼 함수
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# ============================================================
# 설정
# ============================================================
RESOLUTION_NAME=${1:-sample}
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$PROJECT_ROOT/scripts"
RESOLUTION_DIR="$PROJECT_ROOT/contracts/$RESOLUTION_NAME"
OUTPUT_DIR="$RESOLUTION_DIR/generated"
TEMPLATES_DIR="$PROJECT_ROOT/templates"
PANDOC_TEMPLATES_DIR="$PROJECT_ROOT/pandoc/templates"

print_info "프로젝트 루트: $PROJECT_ROOT"
print_info "결의서명: $RESOLUTION_NAME"
print_info "결의서 디렉토리: $RESOLUTION_DIR"

# ============================================================
# 필수 체크
# ============================================================
print_info "필수 요소 확인 중..."

# 결의서 디렉토리 존재 확인
if [ ! -d "$RESOLUTION_DIR" ]; then
    print_error "결의서 디렉토리가 존재하지 않습니다: $RESOLUTION_DIR"
    exit 1
fi

# resolution.yaml 존재 확인
if [ ! -f "$RESOLUTION_DIR/resolution.yaml" ]; then
    print_error "resolution.yaml 파일이 존재하지 않습니다: $RESOLUTION_DIR/resolution.yaml"
    exit 1
fi

# Pandoc 설치 확인
if ! command -v pandoc &> /dev/null; then
    print_error "Pandoc이 설치되어 있지 않습니다."
    print_info "설치 방법: https://pandoc.org/installing.html"
    exit 1
fi

print_success "모든 필수 요소가 준비되었습니다."

# ============================================================
# 출력 디렉토리 생성
# ============================================================
mkdir -p "$OUTPUT_DIR"
print_info "출력 디렉토리 생성: $OUTPUT_DIR"

# ============================================================
# 임시 파일 생성
# ============================================================
TEMP_DIR=$(mktemp -d)
print_info "임시 디렉토리 생성: $TEMP_DIR"

# 종료 시 임시 파일 정리
cleanup() {
    print_info "임시 파일 정리 중..."
    rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

# ============================================================
# 변수 치환 (Variable Substitution)
# ============================================================
print_info "YAML 변수 치환 중..."

SUBSTITUTED_MD="$TEMP_DIR/resolution-substituted.md"
python3 "$SCRIPTS_DIR/substitute_vars.py" "$RESOLUTION_DIR/resolution.yaml" "$TEMPLATES_DIR/04-shareholder-resolution.md" > "$SUBSTITUTED_MD"

if [ $? -eq 0 ]; then
    print_success "변수 치환 완료"
else
    print_error "변수 치환 실패"
    exit 1
fi

# ============================================================
# PDF 생성
# ============================================================
print_info "주주결의서 PDF 생성 중..."

OUTPUT_PDF="$OUTPUT_DIR/shareholder-resolution.pdf"

pandoc "$SUBSTITUTED_MD" \
    --from=markdown \
    --to=pdf \
    --pdf-engine=xelatex \
    --template="$PANDOC_TEMPLATES_DIR/korean-resolution.latex" \
    --metadata-file="$RESOLUTION_DIR/resolution.yaml" \
    --output="$OUTPUT_PDF" \
    --verbose

if [ $? -eq 0 ]; then
    print_success "주주결의서 PDF 생성 완료: $OUTPUT_PDF"
else
    print_error "PDF 생성 실패"
    exit 1
fi

# ============================================================
# 완료
# ============================================================
print_success "=================================="
print_success "주주결의서 생성 완료!"
print_success "=================================="
print_info "출력 위치: $OUTPUT_DIR"
print_info "- shareholder-resolution.pdf"
