# ProProg 계약서 생성 시스템

**Markdown + Pandoc + YAML**을 활용한 버전 관리 가능한 계약서 생성 시스템

## 🎯 개요

이 프로젝트는 **ProProg 레이블 솔로프레너 계약서(PLSA)**와 관련 문서들을 **Git으로 버전 관리**하면서, **YAML 변수**로 쉽게 커스터마이징하여 **PDF 계약서**를 생성할 수 있는 시스템입니다.

### ✨ 특징

- ✅ **Markdown 소스**: 읽기 쉽고 Git으로 변경 이력 추적 가능
- ✅ **YAML 변수화**: 계약마다 달라지는 값을 YAML 파일로 관리
- ✅ **PDF 자동 생성**: `make sample` 한 번으로 완성된 PDF 생성
- ✅ **한글 지원**: XeLaTeX + Noto Sans KR 폰트로 깔끔한 한글 렌더링
- ✅ **모듈화**: 전문, PLSA 본문, Project Annex를 독립적으로 생성 가능

---

## 📁 프로젝트 구조

```
.
├── templates/                      # 마크다운 템플릿 (YAML 변수 사용)
│   ├── 01-frontmatter.md          # 계약 전문 (Front Matter)
│   ├── 02-plsa-body.md            # PLSA 본문
│   ├── 03-project-annex.md        # 프로젝트 합의서
│   ├── 04-shareholder-resolution.md  # 주주결의서
│   └── 05-operating-guide.md      # 운영 가이드
│
├── contracts/                      # 실제 계약 인스턴스
│   └── sample/                    # 샘플 계약
│       ├── contract.yaml          # 계약 변수 (이름, 날짜, 금액 등)
│       └── generated/             # 생성된 PDF 파일
│           ├── contract-full.pdf  # 전체 통합본
│           ├── 00-frontmatter.pdf
│           ├── 01-plsa-body.pdf
│           └── 02-project-annex.pdf
│
├── pandoc/                         # Pandoc 관련 파일
│   └── templates/
│       └── korean-contract.latex  # 한글 지원 LaTeX 템플릿
│
├── scripts/
│   └── generate.sh                # PDF 생성 스크립트
│
└── Makefile                        # 빌드 자동화
```

---

## 🚀 빠른 시작

### 1️⃣ 필수 도구 설치

#### Ubuntu/Debian
```bash
make install-deps
```

#### macOS
```bash
brew install pandoc
brew install --cask mactex  # 또는 basictex
```

#### Windows
- [Pandoc 설치](https://pandoc.org/installing.html)
- [MiKTeX 설치](https://miktex.org/download)

### 2️⃣ 설치 확인
```bash
make check
```

### 3️⃣ 샘플 계약서 생성
```bash
make sample
```

생성된 파일 위치: `contracts/sample/generated/contract-full.pdf`

---

## 📝 새 계약서 만들기

### 1단계: 계약 폴더 생성
```bash
mkdir -p contracts/john-doe
```

### 2단계: contract.yaml 작성
```bash
cp contracts/sample/contract.yaml contracts/john-doe/contract.yaml
```

`contracts/john-doe/contract.yaml`을 열어서 값 수정:

```yaml
contract:
  number: "OTG-PLSA-2026-002"
  date: "2026년 2월 15일"

builder:
  name: "이솔로"
  resident_number: "900101-*******"
  address: "서울특별시 마포구..."
  phone: "010-9876-5432"
  email: "solopreneur@example.com"

project:
  name: "AI 챗봇 개발 프로젝트"
  tier: 1
  start_date: "2026년 3월 1일"
  end_date: "2026년 8월 31일"

finance:
  advance:
    total: 5000000
    risk_premium: 10
  revenue_share:
    builder: 80
    company: 20
```

### 3단계: PDF 생성
```bash
./scripts/generate.sh john-doe
```

생성된 파일: `contracts/john-doe/generated/contract-full.pdf`

---

## 🔧 커스터마이징

### 템플릿 수정

템플릿 파일들은 `templates/` 디렉토리에 있습니다:

- **`01-frontmatter.md`**: 계약 전문 (요약 정보)
- **`02-plsa-body.md`**: PLSA 본문 (법적 조항)
- **`03-project-annex.md`**: 프로젝트별 합의서
- **`04-shareholder-resolution.md`**: 주주 결의서
- **`05-operating-guide.md`**: 운영 가이드 (참고용)

### YAML 변수 사용법

템플릿에서 변수는 이중 중괄호로 표시됩니다:

```markdown
**회사명**: {{company.name}}
**프로젝트명**: {{project.name}}
**선지출 금액**: {{finance.advance.total}}원
```

### LaTeX 템플릿 수정

PDF 스타일을 변경하려면 `pandoc/templates/korean-contract.latex`를 수정하세요.

---

## 📋 Makefile 명령어

| 명령어 | 설명 |
|--------|------|
| `make help` | 도움말 표시 |
| `make sample` | 샘플 계약서 생성 |
| `make clean` | 생성된 PDF 파일 삭제 |
| `make check` | 필수 도구 설치 확인 |
| `make install-deps` | 필수 도구 설치 (Ubuntu/Debian) |

---

## 📚 문서 구성

### 전문 (Front Matter)
- 계약 당사자 정보
- 프로젝트 개요
- 재무 조건 (선지출, 수익 배분)
- 정산 일정
- 보증 및 보험
- 지식재산권
- 분쟁 해결

### PLSA 본문
- 제1장: 총칙
- 제2장: 프로젝트 유형 및 선별
- 제3장: 선지출 및 회수
- 제4장: 수익 정산
- 제4장2: 공개 참여 제도
- 제5장: 지식재산권 및 독립성
- 제6장: 기타

### Project Annex
- 프로젝트 개요
- 선지출 및 예산
- 수익 배분
- 특약 사항
- 서명란

---

## 🔍 트러블슈팅

### 한글이 깨져서 나옵니다
```bash
# Noto Sans KR 폰트 설치 (Ubuntu/Debian)
sudo apt-get install fonts-noto-cjk fonts-noto-cjk-extra

# macOS
brew install font-noto-sans-cjk
```

### XeLaTeX 에러
```bash
# texlive 재설치
sudo apt-get install --reinstall texlive-xetex texlive-lang-korean
```

### Pandoc 버전 확인
```bash
pandoc --version
# 권장: 2.14 이상
```

---

## 🤝 기여 가이드

1. 이 저장소를 Fork합니다
2. 새 브랜치를 만듭니다 (`git checkout -b feature/amazing-feature`)
3. 변경사항을 커밋합니다 (`git commit -m 'Add some amazing feature'`)
4. 브랜치에 Push합니다 (`git push origin feature/amazing-feature`)
5. Pull Request를 생성합니다

---

## 📄 라이선스

이 프로젝트는 내부 사용을 목적으로 합니다.

---

## 💡 참고

- [Pandoc 공식 문서](https://pandoc.org/MANUAL.html)
- [YAML 문법](https://yaml.org/spec/1.2.2/)
- [XeLaTeX 가이드](https://www.overleaf.com/learn/latex/XeLaTeX)

---

**Made with ❤️ by On The Ground**
