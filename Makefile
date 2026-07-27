# ============================================================
# ProProg 계약서 생성 Makefile
# ============================================================

.PHONY: help plsa annex resolution position ci registry guide clean install-deps check

# 기본 타겟: help 메시지 표시
help:
	@echo "============================================================"
	@echo "ProProg 계약서 생성 시스템"
	@echo "============================================================"
	@echo ""
	@echo "사용법:"
	@echo "  make plsa <yaml 경로>          - PLSA 계약서 생성"
	@echo "  make annex <yaml 경로>         - 프로젝트 부속 합의서(Annex) 생성"
	@echo "  make resolution <yaml 경로>    - 주주결의서 생성"
	@echo "  make position <yaml 경로>      - 공식 입장서 생성"
	@echo "  make ci <yaml 경로>            - 정관 생성"
	@echo "  make registry <yaml 경로>      - 주주명부 생성"
	@echo "  make guide <yaml 경로>         - 운영 가이드 생성"
	@echo "  make clean                     - 생성된 파일 정리"
	@echo "  make check                     - 필수 도구 설치 확인"
	@echo "  make install-deps              - 필수 도구 설치 (Ubuntu/Debian)"
	@echo ""
	@echo "예시:"
	@echo "  make plsa documents/PROPROG-PLSA-2026-001.yaml"
	@echo "  make annex documents/PROPROG-ANNEX-2026-001.yaml"
	@echo "  make resolution documents/PROPROG-RES-2026-001.yaml"
	@echo "  make resolution documents/PROPROG-RES-2026-002.yaml"
	@echo "  make position documents/PROPROG-POSITION-2026-001.yaml"
	@echo "  make ci documents/OTG-CI-2026-001.yaml"
	@echo "  make registry documents/OTG-SHR-2026-001.yaml"
	@echo "  make guide documents/PROPROG-GUIDE-2026-001.yaml"
	@echo ""

# PLSA 계약서 생성
plsa:
	@if [ -z "$(filter-out plsa,$(MAKECMDGOALS))" ]; then \
		echo "YAML 파일 경로를 지정해주세요."; \
		echo "예시: make plsa documents/PROPROG-PLSA-2026-001.yaml"; \
		exit 1; \
	fi
	@bash ./scripts/generate-plsa.sh $(filter-out plsa,$(MAKECMDGOALS))

# 프로젝트 부속 합의서(Annex) 생성
annex:
	@if [ -z "$(filter-out annex,$(MAKECMDGOALS))" ]; then \
		echo "YAML 파일 경로를 지정해주세요."; \
		echo "예시: make annex documents/PROPROG-ANNEX-2026-001.yaml"; \
		exit 1; \
	fi
	@bash ./scripts/generate-annex.sh $(filter-out annex,$(MAKECMDGOALS))

# 주주결의서 생성
resolution:
	@if [ -z "$(filter-out resolution,$(MAKECMDGOALS))" ]; then \
		echo "YAML 파일 경로를 지정해주세요."; \
		echo "예시: make resolution documents/PROPROG-RES-2026-001.yaml"; \
		exit 1; \
	fi
	@bash ./scripts/generate-resolution.sh $(filter-out resolution,$(MAKECMDGOALS))

# 공식 입장서 생성
position:
	@if [ -z "$(filter-out position,$(MAKECMDGOALS))" ]; then \
		echo "YAML 파일 경로를 지정해주세요."; \
		echo "예시: make position documents/PROPROG-POSITION-2026-001.yaml"; \
		exit 1; \
	fi
	@bash ./scripts/generate-position.sh $(filter-out position,$(MAKECMDGOALS))

# 정관 생성
ci:
	@if [ -z "$(filter-out ci,$(MAKECMDGOALS))" ]; then \
		echo "YAML 파일 경로를 지정해주세요."; \
		echo "예시: make ci documents/OTG-CI-2026-001.yaml"; \
		exit 1; \
	fi
	@bash ./scripts/generate-ci.sh $(filter-out ci,$(MAKECMDGOALS))

# 주주명부 생성
registry:
	@if [ -z "$(filter-out registry,$(MAKECMDGOALS))" ]; then \
		echo "YAML 파일 경로를 지정해주세요."; \
		echo "예시: make registry documents/OTG-SHR-2026-001.yaml"; \
		exit 1; \
	fi
	@bash ./scripts/generate-registry.sh $(filter-out registry,$(MAKECMDGOALS))

# 운영 가이드 생성
guide:
	@if [ -z "$(filter-out guide,$(MAKECMDGOALS))" ]; then \
		echo "YAML 파일 경로를 지정해주세요."; \
		echo "예시: make guide documents/PROPROG-GUIDE-2026-001.yaml"; \
		exit 1; \
	fi
	@bash ./scripts/generate-guide.sh $(filter-out guide,$(MAKECMDGOALS))

# YAML 경로를 make 타겟으로 인식시키되 아무것도 하지 않음
%:
	@:

# 생성된 파일 정리
clean:
	@echo "생성된 파일 정리 중..."
	@rm -rf documents/generated/*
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
