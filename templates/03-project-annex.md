# ProProg 프로젝트 합의서 (Project Annex)

**문서 번호:** $contract.number$-ANNEX
**관련 본 계약:** $contract.date$ 체결된 ProProg Label Solopreneur Agreement (PLSA)

---

## 프로젝트 개요

본 합의서는 위 '관련 본 계약'에 의거하여, **$builder.name$**이 수행하는 개별 프로젝트의 구체적 운영 조건을 확정하기 위해 작성한다.

본 프로젝트 합의서와 본계약 간 내용이 상충하는 경우, 본 프로젝트 합의서가 우선 적용된다.


- **프로젝트명:** $project.name$
- **프로젝트 등급:** Tier $project.tier$ ($project.tier_description$)
- **수행 기간:** $project.start_date$ ~ $project.end_date$
- **주요 산출물:** $project.deliverables$

---

## 선지출 및 예산 한도

회사는 PLSA 제6조에 따라 본 프로젝트의 수행을 위해 아래와 같이 비용을 선지출(Advance)하며, 이는 회수 조건부 사업비로서 매출 발생 시 우선 회수되는 비용 성격의 선지출이다.

- **총 선지출 한도:** $finance.advance.total$원 (VAT 별도)
- **리스크 프리미엄:** $finance.advance.risk_premium$%
- **회수 대상 금액:** $finance.advance.total_with_premium$원
- **주요 사용처:** $finance.advance.description$

리스크 프리미엄은 선지출 자금의 사용 기간 및 사업 리스크를 반영한 사전 합의된 가산 회수율로서, 이자 또는 지연배상금이 아니다 (PLSA 제7조).

---

## 수익 배분

프로젝트에서 발생한 **총 매출(Gross Revenue)**에서 **직접비(Direct Cost)**와 **선지출 회수금(Recoupment)**을 차감한 **'분배 가능 이익(Net Receipt)'**을 아래 비율로 배분한다.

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

1. **Sunset Clause 적용:** 본 계약이 종료되더라도 회사는 선지출금(리스크 프리미엄 포함)이 전액 회수될 때까지 해당 프로젝트의 매출 정산 권리를 유지한다 (PLSA 제16조). 프로젝트 수행 종료와 선지출 회수 종료는 서로 다른 법적 상태로 본다. 본 프로젝트의 종료라 함은 (i) 프로젝트 수행 종료와 (ii) 선지출금 전액 회수 종료를 포함한다.


2. **IP 귀속:** 본 프로젝트에서 생성된 원천 IP 및 2차 저작물은 빌더에게 귀속되나, 회사는 운영 기간 동안 비독점적 이용권(유통권)을 갖는다 (PLSA 제12조).

---

## 서명

**작성일:** $contract.date$

**갑 (회사):**
$company.name$
대표이사 $company.representative$ (인)

**을 (빌더):**
$builder.name$ (인)

---

\newpage
