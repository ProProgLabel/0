#!/bin/bash

# ============================================================
# ProProg 주주명부 생성 스크립트
# ============================================================
# 사용법: ./scripts/generate-registry.sh <yaml 파일 경로>
# 예시: ./scripts/generate-registry.sh documents/OTG-SHR-2026-001.yaml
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

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# ============================================================
# 설정
# ============================================================
if [ -z "$1" ]; then
    print_error "YAML 파일 경로를 지정해주세요."
    echo ""
    echo "사용법: ./scripts/generate-registry.sh <yaml 파일 경로>"
    echo "예시:   ./scripts/generate-registry.sh documents/OTG-SHR-2026-001.yaml"
    exit 1
fi

YAML_FILE="$1"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="$PROJECT_ROOT/scripts"
TEMPLATES_DIR="$PROJECT_ROOT/templates"
PANDOC_TEMPLATES_DIR="$PROJECT_ROOT/pandoc/templates"
source "$SCRIPTS_DIR/git-hashes.sh"

# 절대 경로로 변환
if [[ "$YAML_FILE" != /* ]]; then
    YAML_FILE="$PROJECT_ROOT/$YAML_FILE"
fi

# 출력 디렉토리: YAML 파일이 위치한 디렉토리의 generated/
OUTPUT_DIR="$(dirname "$YAML_FILE")/generated"

# 출력 파일명: YAML 파일명에서 확장자를 제거하고 .pdf로
YAML_BASENAME="$(basename "$YAML_FILE" .yaml)"
set_git_hashes
OUTPUT_PDF="$OUTPUT_DIR/${YAML_BASENAME}_${GIT_HASH}_${DOCS_GIT_HASH}.pdf"

DOCUMENT_ID="$YAML_BASENAME"

print_info "프로젝트 루트: $PROJECT_ROOT"
print_info "YAML 파일: $YAML_FILE"
print_info "문서번호: $DOCUMENT_ID"
print_info "루트 Git 해시: $GIT_HASH"
print_info "documents Git 해시: $DOCS_GIT_HASH"
print_info "출력 PDF: $OUTPUT_PDF"

# ============================================================
# 필수 체크
# ============================================================
print_info "필수 요소 확인 중..."

if [ ! -f "$YAML_FILE" ]; then
    print_error "YAML 파일이 존재하지 않습니다: $YAML_FILE"
    exit 1
fi

if ! command -v pandoc &> /dev/null; then
    print_error "Pandoc이 설치되어 있지 않습니다."
    exit 1
fi

print_success "모든 필수 요소가 준비되었습니다."

# ============================================================
# 출력 디렉토리 생성
# ============================================================
mkdir -p "$OUTPUT_DIR"

# ============================================================
# 임시 파일 생성
# ============================================================
TEMP_DIR=$(mktemp -d)
print_info "임시 디렉토리 생성: $TEMP_DIR"

cleanup() {
    print_info "임시 파일 정리 중..."
    rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

# ============================================================
# 주주 합계 계산 + 메타데이터 병합
# ============================================================
# 표 자체(행 반복)는 substitute_vars.py의 $#shareholders$...$/shareholders$
# 반복 블록이 렌더링한다. 여기서는 반복 블록이 다루지 않는 집계(합계)만
# 미리 계산해 computed.* 로 주입한다.
# ============================================================
print_info "주주 합계 계산 중..."

MERGED_METADATA="$TEMP_DIR/merged-metadata.yaml"
python3 -c "
import yaml

with open('$YAML_FILE') as f:
    data = yaml.safe_load(f)

shareholders = data.get('shareholders', [])
total_shares = sum(s.get('shares', 0) for s in shareholders)
total_amount = sum(s.get('amount', 0) for s in shareholders)
total_percentage = sum(float(s.get('percentage', 0)) for s in shareholders)
if total_percentage == int(total_percentage):
    total_percentage = int(total_percentage)

data.setdefault('document', {})['id'] = '$DOCUMENT_ID'
data['computed'] = {
    'total_shares': total_shares,
    'total_amount': total_amount,
    'total_percentage': total_percentage,
}

# pandoc 템플릿은 title/fontsize/papersize/geometry 등을 최상위 변수로
# 참조하므로, YAML의 metadata: 하위 필드를 최상위로 끌어올린다.
data.update(data.get('metadata', {}))

# \`date\`를 비워두면 LaTeX의 \\maketitle이 컴파일 당일(\\today, 영문)로
# 채워버리므로, 표지에도 본문과 같은 기준일자가 보이도록 명시한다.
data['date'] = data.get('document', {}).get('date', '')

with open('$MERGED_METADATA', 'w') as f:
    yaml.dump(data, f, allow_unicode=True, default_flow_style=False)
"

if [ $? -eq 0 ]; then
    print_success "주주 합계 계산 완료"
else
    print_error "주주 합계 계산 실패"
    exit 1
fi

# ============================================================
# 변수 치환 (Variable Substitution)
# ============================================================
print_info "YAML 변수 치환 중..."

SUBSTITUTED_MD="$TEMP_DIR/registry-substituted.md"
python3 "$SCRIPTS_DIR/substitute_vars.py" "$MERGED_METADATA" "$TEMPLATES_DIR/09-shareholder-registry.md" --document-id "$DOCUMENT_ID" > "$SUBSTITUTED_MD"

if [ $? -eq 0 ]; then
    print_success "변수 치환 완료"
else
    print_error "변수 치환 실패"
    exit 1
fi

# ============================================================
# PDF 생성
# ============================================================
print_info "주주명부 PDF 생성 중..."

pandoc "$SUBSTITUTED_MD" \
    --from=markdown \
    --to=pdf \
    --wrap=none \
    --pdf-engine=xelatex \
    --template="$PANDOC_TEMPLATES_DIR/korean-registry.latex" \
    --metadata-file="$MERGED_METADATA" \
    --output="$OUTPUT_PDF" \
    --verbose

if [ $? -eq 0 ]; then
    print_success "주주명부 PDF 생성 완료: $OUTPUT_PDF"
else
    print_error "PDF 생성 실패"
    exit 1
fi

# ============================================================
# 완료
# ============================================================
print_success "=================================="
print_success "주주명부 생성 완료!"
print_success "=================================="
print_info "출력 파일: $OUTPUT_PDF"
