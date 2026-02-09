# ============================================================
# ProProg 계약서 생성 Makefile
# ============================================================

.PHONY: help sample sample-resolution clean install-deps check

# 기본 타겟: help 메시지 표시
help:
	@echo "============================================================"
	@echo "ProProg 계약서 생성 시스템"
	@echo "============================================================"
	@echo ""
	@echo "사용법:"
	@echo "  make sample              - 샘플 PLSA 계약서 생성"
	@echo "  make sample-resolution   - 샘플 주주결의서 생성"
	@echo "  make clean               - 생성된 파일 정리"
	@echo "  make check               - 필수 도구 설치 확인"
	@echo "  make install-deps        - 필수 도구 설치 (Ubuntu/Debian)"
	@echo ""
	@echo "커스텀 문서 생성:"
	@echo "  ./scripts/generate.sh [계약명]           - PLSA 계약서 생성"
	@echo "  ./scripts/generate-resolution.sh [결의서명] - 주주결의서 생성"
	@echo ""
	@echo "예시:"
	@echo "  make sample                              # 샘플 계약서 생성"
	@echo "  make sample-resolution                   # 샘플 주주결의서 생성"
	@echo "  ./scripts/generate.sh john-doe           # john-doe 계약서 생성"
	@echo "  ./scripts/generate-resolution.sh john-doe # john-doe 주주결의서 생성"
	@echo ""

# 샘플 계약서 생성
sample:
	@echo "샘플 PLSA 계약서 생성 중..."
	@./scripts/generate.sh sample

# 샘플 주주결의서 생성
sample-resolution:
	@echo "샘플 주주결의서 생성 중..."
	@./scripts/generate-resolution.sh sample

# 생성된 파일 정리
clean:
	@echo "생성된 파일 정리 중..."
	@rm -rf contracts/*/generated/*
	@echo "정리 완료!"

# 필수 도구 확인
check:
	@echo "필수 도구 확인 중..."
	@command -v pandoc >/dev/null 2>&1 || (echo "❌ Pandoc이 설치되어 있지 않습니다." && exit 1)
	@echo "✅ Pandoc 설치 확인: $$(pandoc --version | head -n 1)"
	@command -v xelatex >/dev/null 2>&1 || (echo "❌ XeLaTeX이 설치되어 있지 않습니다." && exit 1)
	@echo "✅ XeLaTeX 설치 확인"
	@echo ""
	@echo "모든 필수 도구가 설치되어 있습니다!"

# 필수 도구 설치 (Ubuntu/Debian)
install-deps:
	@echo "필수 도구 설치 중..."
	@echo "이 작업은 관리자 권한이 필요할 수 있습니다."
	sudo apt-get update
	sudo apt-get install -y \
		pandoc \
		texlive-xetex \
		texlive-lang-korean \
		texlive-fonts-recommended \
		fonts-noto-cjk \
		fonts-noto-cjk-extra
	@echo ""
	@echo "설치 완료!"
	@echo "make check를 실행하여 확인하세요."
