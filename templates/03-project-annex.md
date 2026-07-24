# ProProg 프로젝트 부속 합의서 (Project Annex)

**문서 번호**: $document.id$

**관련 본 계약**: $document.parent_plsa_id$

---

## 프로젝트 개요

본 합의서는 위 '관련 본 계약'에 의거하여, **$builder.name | subj$** 수행하는 개별 프로젝트의 구체적 운영 조건을 확정하기 위해 작성한다.

본 프로젝트 부속 합의서와 본 계약 간 내용이 상충하는 경우, 본 프로젝트 부속 합의서가 우선 적용된다.

본 Annex는 체결 당시 유효한 PLSA 버전에 종속된다.
PLSA가 Major 개정되는 경우, 기존 Annex는 해당 종료일까지 유효하며, 재계약 체결 시 최신 PLSA 기준으로 신규 Annex를 체결한다.

- **프로젝트명:** $project.name$
- **프로젝트 등급:** Tier $project.tier$ ($project.tier_description$)
- **수행 기간:** $project.start_date$ ~ $project.end_date$
$if(project.minimum_commitment_months)$
- **최소 유지 기간:** $project.minimum_commitment_months$개월 (Tier 0/1 필수, 기산일: PLSA 제2조의2 Tier 0/1 개시일)
$endif$
- **주요 산출물:** $project.deliverables$

계약 및 프로젝트 기간은 PLSA 제19조, 제20조를 따름

---

## 선지출 및 예산 한도

회사는 PLSA 제6조에 따라 본 프로젝트의 수행을 위해 아래와 같이 비용을 선지출(Advance)하며, 이는 회수 조건부 사업비로서 매출 발생 시 우선 회수되는 비용 성격의 선지출이다.

- **총 선지출 한도:** $project.finance.advance.total$원 (VAT 별도)
- **리스크 프리미엄:** $project.finance.advance.risk_premium$%
- **주요 사용처:** $project.finance.advance.description$

리스크 프리미엄은 선지출 자금의 사용 기간 및 사업 리스크를 반영한 사전 합의된 가산 회수율로서, 이자 또는 지연배상금이 아니다 (PLSA 제7조).

---

## 직접비 예산 한도

PLSA 제10조에 따라 본 프로젝트의 직접비로 인정되는 항목 및 예산 한도는 아래와 같다.
매출·사용량에 자동 연동되는 결제·플랫폼 수수료는 사전 승인 없이 인정되며, 그 외 항목은 아래 한도 내에서 서면 승인을 거쳐 집행한다.

| 직접비 항목 | 예산 한도 | 사전 승인 |
|------------|----------|----------|
| $project.finance.direct_cost.item$ | $project.finance.direct_cost.limit$원 | $project.finance.direct_cost.approval$ |

위 한도를 초과하는 직접비는 초과분에 한하여 별도 서면 승인(자기거래 시 PLSA 제10조 제4항에 따른 승인)을 받은 경우에만 직접비로 인정된다.

---

## 수익 배분

### 정산 수식

PLSA 제9조에 따름

### 배분 비율

| 구분 | 배분 비율 | 비고 |
|------|----------|------|
| 빌더 (을) | $project.finance.revenue_share.builder$% | 과반수 이상 (PLSA 제11조) |
| 회사 (갑) | $project.finance.revenue_share.company$% | 레이블 운영 및 인프라 |


---

## 특약 사항

### 최소 유지 기간
본 프로젝트의 최소 유지 기간은 위 프로젝트 개요에 기재된 기간으로 하며, PLSA 제2조의2에서 정한 Tier 0/1 개시일로부터 기산한다. 최소 유지 기간 중에는 계약의 갱신 여부와 무관하게 PLSA 제12조, 제16조, 제17조에 따른 회사의 독점적 유통권 및 정산 권리가 유지된다.

### 고속 승격 (Fast-Track Promotion) 
본 프로젝트가 수행 기간 중 회사와 빌더가 사전에 합의한 KPI 기준을 충족할 경우, 회사는 다음 반기까지 기다리지 않고 상위 Tier에 해당하는 예산 및 인프라를 합리적으로 필요한 범위 내에서 지원하며, 이를 반영한 부속 합의서를 다시 작성한다. 

### 현황 공유
본 프로젝트는 PLSA 제13조의2에 따라 다음 주기로 현황 공유를 진행한다. 현황 공유는 프로젝트 운영 투명성을 확보하기 위한 절차이며, 별도의 성과 평가 또는 계약상 의무 위반 판단 기준으로 사용되지 아니한다.

- Tier 0 또는 Tier 1 프로젝트: 매월 1회 
- Tier 2 프로젝트: 분기 1회 
- Tier 3 프로젝트: 선택적 공유 

구체적 제출 일정: 매월(또는 분기) $project.status_due_day$일까지

제출 방식: GitHub Issue, Notion, 이메일 등 당사자 합의 채널 

