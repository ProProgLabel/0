#!/bin/bash

# ============================================================
# ProProg 계약서 생성 스크립트
# ============================================================
# 사용법: ./scripts/generate-plsa.sh <yaml 파일 경로>
# 예시: ./scripts/generate-plsa.sh documents/solopreneur-contract.yaml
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
if [ -z "$1" ]; then
    print_error "YAML 파일 경로를 지정해주세요."
    echo ""
    echo "사용법: ./scripts/generate-plsa.sh <yaml 파일 경로>"
    echo "예시:   ./scripts/generate-plsa.sh documents/solopreneur-contract.yaml"
    exit 1
fi

YAML_FILE="$1"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$PROJECT_ROOT/scripts"
TEMPLATES_DIR="$PROJECT_ROOT/templates"
PANDOC_TEMPLATES_DIR="$PROJECT_ROOT/pandoc/templates"

# 절대 경로로 변환
if [[ "$YAML_FILE" != /* ]]; then
    YAML_FILE="$PROJECT_ROOT/$YAML_FILE"
fi

# 출력 디렉토리: YAML 파일이 위치한 디렉토리의 generated/
OUTPUT_DIR="$(dirname "$YAML_FILE")/generated"

# 출력 파일명: YAML 파일명에서 확장자를 제거하고 .pdf로
YAML_BASENAME="$(basename "$YAML_FILE" .yaml)"
GIT_HASH=$(git -C "$PROJECT_ROOT" rev-parse --short HEAD 2>/dev/null || echo "unknown")
OUTPUT_PDF="$OUTPUT_DIR/${YAML_BASENAME}_${GIT_HASH}.pdf"

DOCUMENT_ID="$YAML_BASENAME"

print_info "프로젝트 루트: $PROJECT_ROOT"
print_info "YAML 파일: $YAML_FILE"
print_info "문서번호: $DOCUMENT_ID"
print_info "출력 PDF: $OUTPUT_PDF"

# ============================================================
# 필수 체크
# ============================================================
print_info "필수 요소 확인 중..."

# YAML 파일 존재 확인
if [ ! -f "$YAML_FILE" ]; then
    print_error "YAML 파일이 존재하지 않습니다: $YAML_FILE"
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
print_info "출력 디렉토리: $OUTPUT_DIR"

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
# 마크다운 파일 결합
# ============================================================
print_info "마크다운 템플릿 결합 중..."

COMBINED_MD="$TEMP_DIR/combined.md"

# 전문 + PLSA 본문 + Project Annex + NDA 순서로 결합
cat "$TEMPLATES_DIR/01-frontmatter.md" > "$COMBINED_MD"
printf "\n\\clearpage\n\n" >> "$COMBINED_MD"
cat "$TEMPLATES_DIR/02-plsa-body.md" >> "$COMBINED_MD"
printf "\n\\clearpage\n\n" >> "$COMBINED_MD"
cat "$TEMPLATES_DIR/03-project-annex.md" >> "$COMBINED_MD"
printf "\n\\\\clearpage\n\n" >> "$COMBINED_MD"
cat "$TEMPLATES_DIR/06-nda.md" >> "$COMBINED_MD"

print_success "마크다운 결합 완료: $COMBINED_MD"

# ============================================================
# 변수 치환 (Variable Substitution)
# ============================================================
print_info "YAML 변수 치환 중..."

SUBSTITUTED_MD="$TEMP_DIR/substituted.md"
python3 "$SCRIPTS_DIR/substitute_vars.py" "$YAML_FILE" "$COMBINED_MD" --document-id "$DOCUMENT_ID" > "$SUBSTITUTED_MD"

if [ $? -eq 0 ]; then
    print_success "변수 치환 완료"
else
    print_error "변수 치환 실패"
    exit 1
fi

# ============================================================
# PDF 생성
# ============================================================
print_info "PDF 생성 중... (이 과정은 시간이 걸릴 수 있습니다)"

# Pandoc 메타데이터: 원본 YAML에 document.id를 합친 임시 파일 생성
MERGED_METADATA="$TEMP_DIR/merged-metadata.yaml"
python3 -c "
import yaml
with open('$YAML_FILE') as f:
    data = yaml.safe_load(f)
data.setdefault('document', {})['id'] = '$DOCUMENT_ID'
with open('$MERGED_METADATA', 'w') as f:
    yaml.dump(data, f, allow_unicode=True, default_flow_style=False)
"

pandoc "$SUBSTITUTED_MD" \
    --from=markdown \
    --to=pdf \
    --pdf-engine=xelatex \
    --template="$PANDOC_TEMPLATES_DIR/korean-plsa.latex" \
    --metadata-file="$MERGED_METADATA" \
    --toc \
    --toc-depth=3 \
    --number-sections \
    --output="$OUTPUT_PDF" \
    --verbose

if [ $? -eq 0 ]; then
    print_success "PDF 생성 완료: $OUTPUT_PDF"
else
    print_error "PDF 생성 실패"
    exit 1
fi

# ============================================================
# 완료
# ============================================================
print_success "=================================="
print_success "모든 문서 생성 완료!"
print_success "=================================="
print_info "출력 파일: $OUTPUT_PDF"
