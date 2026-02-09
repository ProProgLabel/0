#!/bin/bash

# ============================================================
# ProProg 계약서 생성 스크립트
# ============================================================
# 사용법: ./scripts/generate.sh [계약명]
# 예시: ./scripts/generate.sh sample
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
CONTRACT_NAME=${1:-sample}
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$PROJECT_ROOT/scripts"
CONTRACT_DIR="$PROJECT_ROOT/contracts/$CONTRACT_NAME"
OUTPUT_DIR="$CONTRACT_DIR/generated"
TEMPLATES_DIR="$PROJECT_ROOT/templates"
PANDOC_TEMPLATES_DIR="$PROJECT_ROOT/pandoc/templates"

print_info "프로젝트 루트: $PROJECT_ROOT"
print_info "계약명: $CONTRACT_NAME"
print_info "계약 디렉토리: $CONTRACT_DIR"

# ============================================================
# 필수 체크
# ============================================================
print_info "필수 요소 확인 중..."

# 계약 디렉토리 존재 확인
if [ ! -d "$CONTRACT_DIR" ]; then
    print_error "계약 디렉토리가 존재하지 않습니다: $CONTRACT_DIR"
    exit 1
fi

# contract.yaml 존재 확인
if [ ! -f "$CONTRACT_DIR/contract.yaml" ]; then
    print_error "contract.yaml 파일이 존재하지 않습니다: $CONTRACT_DIR/contract.yaml"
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
# 마크다운 파일 결합
# ============================================================
print_info "마크다운 템플릿 결합 중..."

COMBINED_MD="$TEMP_DIR/combined.md"

# 전문 + PLSA 본문 + Project Annex 순서로 결합
cat "$TEMPLATES_DIR/01-frontmatter.md" > "$COMBINED_MD"
printf "\n\\clearpage\n\n" >> "$COMBINED_MD"
cat "$TEMPLATES_DIR/02-plsa-body.md" >> "$COMBINED_MD"
printf "\n\\clearpage\n\n" >> "$COMBINED_MD"
cat "$TEMPLATES_DIR/03-project-annex.md" >> "$COMBINED_MD"

# 주주결의서가 필요한 경우 추가
# (contract.yaml의 requires_shareholder_resolution 값 확인은 Pandoc이 처리)

print_success "마크다운 결합 완료: $COMBINED_MD"

# ============================================================
# 변수 치환 (Variable Substitution)
# ============================================================
print_info "YAML 변수 치환 중..."

SUBSTITUTED_MD="$TEMP_DIR/substituted.md"
python3 "$SCRIPTS_DIR/substitute_vars.py" "$CONTRACT_DIR/contract.yaml" "$COMBINED_MD" > "$SUBSTITUTED_MD"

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

OUTPUT_PDF="$OUTPUT_DIR/contract-full.pdf"

pandoc "$SUBSTITUTED_MD" \
    --from=markdown \
    --to=pdf \
    --pdf-engine=xelatex \
    --template="$PANDOC_TEMPLATES_DIR/korean-contract.latex" \
    --metadata-file="$CONTRACT_DIR/contract.yaml" \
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

# # ============================================================
# # 개별 문서 생성 (선택적)
# # ============================================================
# print_info "개별 문서 생성 중..."

# # 전문만
# python3 "$SCRIPTS_DIR/substitute_vars.py" "$CONTRACT_DIR/contract.yaml" "$TEMPLATES_DIR/01-frontmatter.md" > "$TEMP_DIR/01-frontmatter-subst.md"
# pandoc "$TEMP_DIR/01-frontmatter-subst.md" \
#     --from=markdown \
#     --to=pdf \
#     --pdf-engine=xelatex \
#     --template="$PANDOC_TEMPLATES_DIR/korean-contract.latex" \
#     --metadata-file="$CONTRACT_DIR/contract.yaml" \
#     --output="$OUTPUT_DIR/00-frontmatter.pdf"
# print_success "전문 PDF 생성: $OUTPUT_DIR/00-frontmatter.pdf"

# # PLSA 본문만
# python3 "$SCRIPTS_DIR/substitute_vars.py" "$CONTRACT_DIR/contract.yaml" "$TEMPLATES_DIR/02-plsa-body.md" > "$TEMP_DIR/02-plsa-body-subst.md"
# pandoc "$TEMP_DIR/02-plsa-body-subst.md" \
#     --from=markdown \
#     --to=pdf \
#     --pdf-engine=xelatex \
#     --template="$PANDOC_TEMPLATES_DIR/korean-contract.latex" \
#     --metadata-file="$CONTRACT_DIR/contract.yaml" \
#     --toc \
#     --number-sections \
#     --output="$OUTPUT_DIR/01-plsa-body.pdf"
# print_success "PLSA 본문 PDF 생성: $OUTPUT_DIR/01-plsa-body.pdf"

# # Project Annex만
# python3 "$SCRIPTS_DIR/substitute_vars.py" "$CONTRACT_DIR/contract.yaml" "$TEMPLATES_DIR/03-project-annex.md" > "$TEMP_DIR/03-project-annex-subst.md"
# pandoc "$TEMP_DIR/03-project-annex-subst.md" \
#     --from=markdown \
#     --to=pdf \
#     --pdf-engine=xelatex \
#     --template="$PANDOC_TEMPLATES_DIR/korean-contract.latex" \
#     --metadata-file="$CONTRACT_DIR/contract.yaml" \
#     --output="$OUTPUT_DIR/02-project-annex.pdf"
# print_success "Project Annex PDF 생성: $OUTPUT_DIR/02-project-annex.pdf"

# 주주결의서 (자기거래 승인) - requires_shareholder_resolution이 true인 경우에만 생성
REQUIRES_RESOLUTION=$(python3 -c "import yaml; data=yaml.safe_load(open('$CONTRACT_DIR/contract.yaml')); print(data.get('requires_shareholder_resolution', False))")
if [ "$REQUIRES_RESOLUTION" = "True" ]; then
    print_info "주주 결의서 생성 중... (자기거래 승인)"
    python3 "$SCRIPTS_DIR/substitute_vars.py" "$CONTRACT_DIR/contract.yaml" "$TEMPLATES_DIR/04-shareholder-resolution.md" > "$TEMP_DIR/04-shareholder-resolution-subst.md"
    pandoc "$TEMP_DIR/04-shareholder-resolution-subst.md" \
        --from=markdown \
        --to=pdf \
        --pdf-engine=xelatex \
        --template="$PANDOC_TEMPLATES_DIR/korean-contract.latex" \
        --metadata-file="$CONTRACT_DIR/contract.yaml" \
        --output="$OUTPUT_DIR/03-shareholder-resolution.pdf"
    print_success "주주 결의서 PDF 생성: $OUTPUT_DIR/03-shareholder-resolution.pdf"
else
    print_info "주주 결의서 생성 건너뜀 (requires_shareholder_resolution = false)"
fi

# ============================================================
# 완료
# ============================================================
print_success "=================================="
print_success "모든 문서 생성 완료!"
print_success "=================================="
print_info "출력 위치: $OUTPUT_DIR"
print_info "- contract-full.pdf (전체 통합본)"
print_info "- 00-frontmatter.pdf (전문만)"
print_info "- 01-plsa-body.pdf (PLSA 본문만)"
print_info "- 02-project-annex.pdf (Project Annex만)"
