**이 저장소는 계약 생성을 위한 표준 템플릿과 자동화 구조를 공개하는 것이며, 개별 계약의 성립 및 효력은 당사자 쌍방의 서명·날인에 의해서만 발생한다.**

온더그라운드는 외부인이 본 계약 시스템을 조사하고 도입하여 계약을 진행하기를 권장합니다.

이 시스템이 솔로프레너를 위한 더 공정하고 진보된 표준을  만드는데 일조한다면 우리는 성공한 것입니다.

---

# ProProg 계약서 생성 시스템

**Markdown + Pandoc + YAML**을 활용한 버전 관리 가능한 계약서 생성 시스템

## 개요

이 프로젝트는 **ProProg 레이블 솔로프레너 계약서(PLSA)**와 관련 문서들을 **Git으로 버전 관리**하면서, **YAML 변수**로 쉽게 커스터마이징하여 **PDF 계약서**를 생성할 수 있는 시스템입니다.

### 특징

- **Markdown 소스**: 읽기 쉽고 Git으로 변경 이력 추적 가능
- **YAML 변수화**: 계약마다 달라지는 값을 YAML 파일로 관리
- **한글 조사 자동 처리**: 종성에 따라 을/를, 이/가 등 조사 자동 선택
- **PDF 자동 생성**: `make sample` 한 번으로 완성된 PDF 생성
- **한글 지원**: XeLaTeX + Noto Sans CJK KR 폰트로 깔끔한 한글 렌더링
- **문서 분리**: PLSA 계약서와 주주결의서를 독립적으로 생성

---

## 프로젝트 구조

```
.
├── templates/                         # 마크다운 템플릿 ($변수$ 사용)
│   ├── 01-frontmatter.md             # 계약 전문 (Front Matter)
│   ├── 02-plsa-body.md               # PLSA 본문
│   ├── 03-project-annex.md           # 프로젝트 부속 합의서
│   ├── 04-shareholder-resolution.md  # 주주결의서 (별도 생성)
│   ├── 05-operating-guide.md         # 운영 가이드
│   └── 06-nda.md                     # 비밀유지계약서 (NDA)
│
├── contracts/                         # 실제 계약 인스턴스
│   └── sample/
│       ├── solopreneur-contract.yaml             # PLSA 계약 변수
│       ├── resolution.yaml           # 주주결의서 변수
│       └── generated/                # 생성된 PDF 파일
│           ├── solopreneur-contract-full.pdf     # PLSA 통합본 (전문+본문+Annex+NDA)
│           └── shareholder-resolution.pdf  # 주주결의서
│
├── pandoc/templates/
│   └── korean-contract.latex         # 한글 지원 LaTeX 템플릿
│
├── scripts/
│   ├── generate.sh                   # PLSA 계약서 생성
│   ├── generate-resolution.sh        # 주주결의서 생성
│   └── substitute_vars.py           # YAML 변수 치환 + 조사 처리
│
└── Makefile                           # 빌드 자동화
```

---

## 빠른 시작

### 1. 필수 도구 설치

#### Ubuntu/Debian
```bash
make install-deps
```

#### macOS
```bash
brew install pandoc
brew install --cask mactex  # 또는 basictex
```

### 2. 설치 확인
```bash
make check
```

### 3. 샘플 계약서 생성
```bash
make sample              # PLSA 계약서 (전문+본문+Annex+NDA)
make sample-resolution   # 주주결의서
```

생성된 파일:
- `contracts/sample/generated/solopreneur-contract-full.pdf`
- `contracts/sample/generated/shareholder-resolution.pdf`

---

## 새 계약서 만들기

### 1단계: 계약 폴더 생성
```bash
mkdir -p contracts/john-doe
```

### 2단계: YAML 파일 작성
```bash
cp contracts/sample/solopreneur-contract.yaml contracts/john-doe/solopreneur-contract.yaml
cp contracts/sample/resolution.yaml contracts/john-doe/resolution.yaml
```

`contracts/john-doe/solopreneur-contract.yaml`을 열어서 값 수정:

```yaml
contract:
  number: "OTG-PLSA-2026-002"
  date: "2026년 3월 1일"

company:
  name: "주식회사 온더그라운드"
  representative: "박주형"
  business_number: "123-45-67890"
  address: "경기 하남시 ..."
  phone: "02-1234-5678"

builder:
  name: "이솔로"
  business_number: "000-00-00000"
  address: "서울특별시 마포구..."
  phone: "010-9876-5432"
  email: "solopreneur@example.com"

project:
  name: "AI 챗봇 개발 프로젝트"
  tier: 1
  tier_description: "Standard"
  start_date: "2026년 3월 1일"
  end_date: "2026년 8월 31일"
  deliverables: "챗봇 MVP 개발, 배포"

finance:
  advance:
    total: 5000000
    risk_premium: 10
    description: "서버비, API 사용료 등"
  revenue_share:
    builder: 80
    company: 20
```

### 3단계: PDF 생성
```bash
./scripts/generate.sh john-doe             # PLSA 계약서
./scripts/generate-resolution.sh john-doe   # 주주결의서 (필요 시)
```

---

## 템플릿 변수 문법

### 기본 변수 치환

템플릿에서 `$` 기호로 YAML 경로를 감싸면 값으로 치환됩니다:

```markdown
**회사명**: $company.name$
**프로젝트명**: $project.name$
**선지출 금액**: $finance.advance.total$원
```

### 기본값 (default)

변수가 없을 때 사용할 기본값을 지정할 수 있습니다:

```markdown
$project.note | default: "특이사항 없음"$
```

### 한글 조사 필터

종성 유무에 따라 조사를 자동으로 선택합니다:

```markdown
$company.representative | with$ 회사 간의   → "박주형과 회사 간의"
$company.representative | subj$ 개인 자격    → "박주형이 개인 자격"
$builder.name | obj$ 대리인으로 선정          → "이솔로를 대리인으로 선정"
```

| 필터 | 종성 O | 종성 X | 용도 |
|------|--------|--------|------|
| `obj` | 을 | 를 | 목적격 |
| `subj` | 이 | 가 | 주격 |
| `topic` | 은 | 는 | 보조사 |
| `with` | 과 | 와 | 접속 |
| `dir` | 으로 | 로 | 방향 (ㄹ받침 특수처리) |
| `voc` | 아 | 야 | 호격 |
| `subj_be` | 이 | (없음) | 서술격 (이다/다) |

---

## Makefile 명령어

| 명령어 | 설명 |
|--------|------|
| `make help` | 도움말 표시 |
| `make sample` | 샘플 PLSA 계약서 생성 |
| `make sample-resolution` | 샘플 주주결의서 생성 |
| `make clean` | 생성된 PDF 파일 삭제 |
| `make check` | 필수 도구 설치 확인 |
| `make install-deps` | 필수 도구 설치 (Ubuntu/Debian) |

---

## 문서 구성

### solopreneur-contract-full.pdf (PLSA 통합본)

다음 템플릿을 순서대로 결합하여 하나의 PDF로 생성합니다:

1. **전문 (01-frontmatter.md)**: 계약 당사자, 프로젝트 개요, 재무 조건
2. **PLSA 본문 (02-plsa-body.md)**: 총칙, 프로젝트 유형, 선지출/회수, 수익 정산, 지식재산권 등
3. **Project Annex (03-project-annex.md)**: 프로젝트별 합의서, 예산, 수익 배분, 서명란
4. **NDA (06-nda.md)**: 비밀유지계약서 (별첨)

### shareholder-resolution.pdf (주주결의서)

- **04-shareholder-resolution.md**: 자기거래 승인 결의서 (사내이사가 솔로프레너로 참여 시 필요)
- `resolution.yaml`을 별도로 사용하여 독립 생성

---

## 트러블슈팅

### 한글이 깨져서 나옵니다
```bash
# Noto Sans CJK KR 폰트 설치 (Ubuntu/Debian)
sudo apt-get install fonts-noto-cjk fonts-noto-cjk-extra
```

### XeLaTeX 에러
```bash
sudo apt-get install --reinstall texlive-xetex texlive-lang-korean
```

### Pandoc 버전 확인
```bash
pandoc --version
# 권장: 2.14 이상
```

---

**Made with by On The Ground**
