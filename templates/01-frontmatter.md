# ProProg 레이블 솔로프레너 계약서 (PLSA)

**계약번호**: $contract.number$
**계약일자**: $contract.date$

본 문서는 ProProg Label Solopreneur Agreement(이하 "본계약") 및 그 부속 합의서들의 일부를 구성하며, 단독으로는 어떠한 계약상 권리·의무도 발생시키지 아니한다.


---

## 계약 당사자

### 갑 (회사)
- **상호**: $company.name$
- **대표자**: $company.representative$
- **사업자등록번호**: $company.business_number$
- **주소**: $company.address$
- **전화번호**: $company.phone$

### 을 (빌더/솔로프레너)
- **성명**: $builder.name$
- **사업자등록번호**: $builder.business_number$
- **주소**: $builder.address$
- **전화번호**: $builder.phone$
- **이메일**: $builder.email$

---

## 프로젝트 개요

◇ **프로젝트명**: $project.name$

◇ **프로젝트 등급(Tier)**: Tier $project.tier$ - $project.tier_description$

◇ **계약기간**: $project.start_date$부터 $project.end_date$까지

◇ **주요 산출물**: $project.deliverables$

---

## 재무 조건

◇ **선지출(Advance)**
- 총 선지출 한도: $finance.advance.total$원
- 리스크 프리미엄: $finance.advance.risk_premium$%
- 회수 대상 금액: $finance.advance.total_with_premium$원

◇ **수익 배분(Revenue Share)**

| 구분 | 배분 비율 | 비고 |
|------|----------|------|
| 빌더 (을) | $finance.revenue_share.builder$% | 과반수 이상 (PLSA 제11조) |
| 회사 (갑) | $finance.revenue_share.company$% | 레이블 운영 및 인프라 |

◇ **정산 주기 및 지급 일정**

- 정산 방법: 분기별 또는 프로젝트 완료 시
- 상세 일정은 YAML 파일 참조

---

## 보증 및 보험

◇ **계약이행보증금**: $guarantees.performance_bond | default: "면제"$

※ PLSA 제45조에 따라 운영진 참여 프로젝트는 면제 가능

---

## 지식재산권

◇ **IP 귀속**: 프로젝트 리더 (빌더)에게 원천 IP 귀속

◇ **회사 이용권**: 비독점적 이용권 (운영·유통·마케팅 목적)

◇ **라이선스 기간**: 선지출 전액 회수 시까지 (PLSA 제16조 Sunset Clause)

---

## 기타 조건

◇ **지연이자율**: $rates.late_interest$% (연)

◇ **지체상금율**: $rates.penalty$% (일)

◇ **하자담보책임기간**: $warranty.period | default: "해당 없음"$

◇ **비밀유지 의무**: PLSA 제46조 및 별첨 비밀유지계약서 적용

◇ **분쟁 해결**:
1. 1차: 당사자 간 협의
2. 2차: $dispute.court | default: "서울중앙지방법원"$ 관할

---

## 계약 문서 구성

본 계약은 다음 문서들로 구성되며, 모두 동일한 효력을 가진다:

1. **본 계약 전문** (Front Matter)
2. **PLSA 본문** (ProProg Label Solopreneur Agreement)
3. **프로젝트 합의서** (Project Annex)
4. **운영 가이드** (참고용)
5. **별첨: 비밀유지계약서**

---

## 특약 사항

본 계약서에 특약 사항이 있는 경우 별도 명시함.

---

\newpage
