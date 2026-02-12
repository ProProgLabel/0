# ProProg 프로젝트 부속 합의서 (Project Annex)

**문서 번호**: $document.id$-A$document.annex_version$
**관련 본 계약**: $document.id$

---

## 프로젝트 개요

본 합의서는 위 '관련 본 계약'에 의거하여, **$builder.name | subj$** 수행하는 개별 프로젝트의 구체적 운영 조건을 확정하기 위해 작성한다.

본 프로젝트 부속 합의서와 본 계약 간 내용이 상충하는 경우, 본 프로젝트 부속 합의서가 우선 적용된다.

본 Annex는 체결 당시 유효한 PLSA 버전에 종속된다.
PLSA가 Major 개정되는 경우, 기존 Annex는 해당 종료일까지 유효하며, 재계약 체결 시 최신 PLSA 기준으로 신규 Annex를 체결한다.

- **프로젝트명:** $project.name$
- **프로젝트 등급:** Tier $project.tier$ ($project.tier_description$)
- **수행 기간:** $project.start_date$ ~ $project.end_date$
- **주요 산출물:** $project.deliverables$

계약 및 프로젝트 기간은 PLSA 제19조, 제20조를 따름

---

## 선지출 및 예산 한도

회사는 PLSA 제6조에 따라 본 프로젝트의 수행을 위해 아래와 같이 비용을 선지출(Advance)하며, 이는 회수 조건부 사업비로서 매출 발생 시 우선 회수되는 비용 성격의 선지출이다.

- **총 선지출 한도:** $finance.advance.total$원 (VAT 별도)
- **리스크 프리미엄:** $finance.advance.risk_premium$%
- **주요 사용처:** $finance.advance.description$

리스크 프리미엄은 선지출 자금의 사용 기간 및 사업 리스크를 반영한 사전 합의된 가산 회수율로서, 이자 또는 지연배상금이 아니다 (PLSA 제7조).

---

## 수익 배분

PLSA 제9조에 따름

### 정산 수식

```
분배가능이익 = 총매출 - 직접비 - (실제선지출액 × (1 + 리스크프리미엄))
```

### 배분 비율

- **빌더 (을):** $finance.revenue_share.builder$% (과반수 이상 필수, PLSA 제11조)
- **회사 (갑):** $finance.revenue_share.company$% (인프라 및 운영 기여분)

정산은 매월 말일 기준으로 집계하여 익월 말일까지 서면 정산표로 확정한다.

---

## 특약 사항

1. **기간의 정렬 (Fiscal Alignment):** 본 프로젝트의 효율적인 정산 및 리소스 관리를 위하여, 계약 종료일은 회사의 반기 결산일(6월 30일 또는 12월 31일)에 일치시킨다.

2. **고속 승격 (Fast-Track Promotion):** 본 프로젝트가 수행 기간 중 회사와 빌더가 사전에 합의한 KPI 기준을 충족할 경우, 회사는 다음 반기까지 기다리지 않고 상위 Tier에 해당하는 예산 및 인프라를 합리적으로 필요한 범위 내에서 지원하며, 이를 반영한 부속 합의서를 다시 작성한다.


---

\newpage
