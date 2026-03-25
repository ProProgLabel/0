**이 저장소는 ProProg 레이블 운영을 위한 파이프라인 설계와 자동화 구조를 공개합니다. 개별 계약의 성립 및 효력은 당사자 쌍방의 서명·날인에 의해서만 발생합니다.**

ProProgLabel은 이 운영 시스템을 공개하여, 외부인이 이를 참고하거나 직접 도입하기를 기대합니다.
이 시스템이 솔로프레너를 위한 더 공정하고 진보된 운영 표준을 만드는 데 일조한다면 우리는 성공한 것입니다.

---

# ProProg Label OS

**ProProg 레이블의 인큐베이팅 파이프라인 전체를 운영하기 위한 오픈소스 운영 체계**

## 무엇을 하는 시스템인가

ProProg은 솔로프레너 프로젝트를 발굴·지원·정산하는 인큐베이팅 레이블입니다.
이 저장소는 그 운영의 전체 흐름 — 빌더 접수부터 계약 생성, 파이프라인 추적까지 — 을 코드로 정의합니다.

```
빌더 접수 (GitHub Issue Form)
    ↓
submission.yaml 자동 생성 → 스키마 검증 → confidential-documents에 적재
    ↓
내부 평가 (InternalEvaluation)
    ↓
지원 합의 (SupportAgreement)
    ↓
계약서 생성 (PLSA + Annex → PDF)
    ↓
성과 추적 (ProjectMetrics)
```

모든 상태는 YAML 파일로 표현되며, Git 히스토리가 이벤트 로그 역할을 합니다.

---

## 저장소 구성

```
.
├── domain/                         # 비즈니스 도메인 모델 (SSOT)
│   ├── schema.yaml                 # 전체 파이프라인 흐름 정의
│   └── models/
│       ├── builder_submission.yaml # 빌더 제출 데이터 스키마
│       ├── support_agreement.yaml  # 지원 합의 스키마
│       ├── project_record.yaml     # 프로젝트 확정 레코드 스키마
│       ├── project_metrics.yaml    # 성과 지표 스키마
│       ├── ownership.yaml          # 지식재산권·수익 분배 스키마
│       ├── project_lifecycle.yaml  # 프로젝트 단계 정의
│       └── metadata.yaml           # 메타데이터 보조 스키마
│
├── templates/                      # 계약서 Markdown 템플릿 ($변수$ 치환)
│   ├── 01-frontmatter.md           # 계약 전문
│   ├── 02-plsa-body.md             # PLSA 본문
│   ├── 03-project-annex.md         # 프로젝트 부속 합의서
│   ├── 04-shareholder-resolution.md
│   ├── 06-nda.md
│   └── 07-position.md
│
├── scripts/
│   ├── validate.py                 # domain/models/ 기반 인스턴스 YAML 검증
│   ├── parse_submission.py         # GitHub Issue 본문 → submission.yaml 변환
│   └── substitute_vars.py          # YAML 변수 치환 + 한글 조사 처리
│
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   └── builder-submission.yml  # 빌더 접수 폼 (GitHub Issue Form)
│   └── workflows/
│       └── on-submit.yml           # 접수 → 파싱 → 검증 → 적재 자동화
│
├── pipeline/                       # 실제 데이터는 confidential-documents에 있음
│   └── README.md                   # 데이터 구조 안내
│
└── pandoc/templates/               # PDF 렌더링용 LaTeX 템플릿
```

> `documents/` 디렉토리는 별도 private 저장소(`on-the-ground/confidential-documents`)에서 관리됩니다.
> 실제 빌더 데이터, 평가 결과, 계약 데이터는 이 공개 저장소에 포함되지 않습니다.

---

## 도메인 모델

비즈니스의 모든 개념은 `domain/models/` 아래 YAML로 정의됩니다.
스키마는 사람이 읽을 수 있는 한국어 description을 포함하며, `scripts/validate.py`로 인스턴스 파일을 검증할 수 있습니다.

| 모델 | 설명 |
|------|------|
| `BuilderSubmission` | 빌더가 제출하는 원본 정보 |
| `InternalEvaluation` | 운영진 내부 평가 (**confidential-documents**에서 관리) |
| `SupportAgreement` | ProProg이 제공하기로 합의한 지원 내용 |
| `ProjectRecord` | Tier 확정 포함 최종 프로젝트 기록 |
| `ProjectMetrics` | 합류 이후 성과 추적 데이터 |
| `Ownership` | 지식재산권 및 수익 분배 구조 |

### 인스턴스 검증

```bash
python3 scripts/validate.py pipeline/proj-001/submission.yaml
```

---

## 빌더 접수 자동화

빌더가 GitHub Issue를 열면 자동으로 아래 흐름이 실행됩니다:

1. `.github/ISSUE_TEMPLATE/builder-submission.yml` 폼으로 구조화된 데이터 입력
2. `on-submit.yml` 워크플로가 트리거
3. `parse_submission.py`가 Issue 본문을 `submission.yaml`로 변환
4. `validate.py`로 스키마 검증
5. 검증 통과 시 `confidential-documents/pipeline/{project-id}/`에 자동 적재
6. Issue에 접수 확인 코멘트 + 라벨 부착

워크플로 실행을 위해 `CONFIDENTIAL_DOCS_PAT` secret이 필요합니다.

---

## 계약서 생성

확정된 프로젝트에 대해 YAML 데이터로 PDF 계약서를 생성합니다.

```bash
make plsa documents/PROPROG-PLSA-2026-001.yaml     # PLSA 계약서
make resolution documents/PROPROG-RES-2026-001.yaml # 주주결의서
make position documents/PROPROG-POS-2026-001.yaml   # 공식 입장서
```

생성된 PDF는 `documents/generated/`에 저장됩니다.

### 의존성 설치 (Ubuntu/Debian)

```bash
make install-deps   # pandoc, xelatex, Noto CJK 폰트
make check          # 설치 확인
```

---

## 공개 범위

| 공개 (이 저장소) | 비공개 (confidential-documents) |
|---|---|
| 도메인 모델 스키마 | 빌더 제출 데이터 |
| 파이프라인 흐름 정의 | 내부 평가 결과 |
| 계약서 템플릿 | 실제 계약 YAML / PDF |
| 자동화 스크립트 | 성과 지표 데이터 |
| Issue Form 양식 | InternalEvaluation 스키마 |

---

**Made with by ProProgLabel**
