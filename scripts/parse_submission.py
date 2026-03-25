#!/usr/bin/env python3
"""
GitHub Issue Form body를 파싱하여 BuilderSubmission YAML을 생성합니다.

환경변수:
  ISSUE_NUMBER     - GitHub 이슈 번호
  ISSUE_BODY       - GitHub 이슈 본문
  ISSUE_USER       - GitHub 이슈 작성자 (login)
  ISSUE_CREATED_AT - GitHub 이슈 생성 시각

사용법:
  ISSUE_NUMBER=42 ISSUE_BODY="..." python3 scripts/parse_submission.py
  → output/submission.yaml 생성
  → stdout에 project_id 출력
"""

import os
import re
import sys
import yaml
from pathlib import Path


def parse_body(body: str) -> dict:
    """GitHub Issue Form body를 섹션 dict로 파싱합니다."""
    sections = {}
    parts = re.split(r"^### (.+)$", body, flags=re.MULTILINE)
    for i in range(1, len(parts), 2):
        key = parts[i].strip()
        val = parts[i + 1].strip() if i + 1 < len(parts) else ""
        if val in ("_No response_", "None", ""):
            val = ""
        sections[key] = val
    return sections


def build_submission(sections: dict, issue_number: str, github_user: str, created_at: str) -> tuple[dict, str]:
    """파싱된 섹션에서 BuilderSubmission dict와 project_id를 생성합니다."""

    def get(label: str, default: str = "") -> str:
        return sections.get(label, default).strip()

    title_slug = re.sub(r"[^a-z0-9]+", "-", get("프로젝트 이름").lower()).strip("-")
    project_id = f"{issue_number}-{title_slug}"

    raw_links = get("프로젝트 링크 (줄바꿈으로 구분)")
    project_links = [l.strip() for l in raw_links.splitlines() if l.strip()]

    submission = {
        "kind": "BuilderSubmission",
        "builder_name": get("이름 / 활동명"),
        "contact": get("연락처"),
        "project_title": get("프로젝트 이름"),
        "project_summary": get("프로젝트 요약"),
        "builder_background": get("빌더 소개"),
        "motivation": get("지원 동기"),
        "project_links": project_links,
        "project_type": get("프로젝트 유형"),
        "problem_statement": get("해결하려는 문제"),
        "economic_model": {
            "revenue_model": get("수익 모델"),
            "pricing_model": get("가격 구조"),
            "price_example": get("가격 예시"),
        },
        "traction": {
            "project_stage": get("개발 단계"),
            "user_scale": get("사용자 규모"),
            "revenue_total": get("총 매출 규모 (USD 기준)"),
        },
        "support_request": get("원하는 지원 유형"),
        "ecosystem_fit": {
            "target_users": get("주요 사용자층"),
            "bundling_potential": get("다른 ProProg 프로젝트와의 번들링 가능성"),
        },
        "risk_disclosure": {
            "legal_or_operational_risk": get("리스크 사전 공유") or "없음",
        },
        "_meta": {
            "github_issue": int(issue_number),
            "github_user": github_user,
            "submitted_at": created_at,
            "project_id": project_id,
        },
    }

    return submission, project_id


def main():
    issue_number = os.environ.get("ISSUE_NUMBER", "")
    body = os.environ.get("ISSUE_BODY", "")
    github_user = os.environ.get("ISSUE_USER", "")
    created_at = os.environ.get("ISSUE_CREATED_AT", "")

    if not issue_number or not body:
        print("ERROR: ISSUE_NUMBER, ISSUE_BODY 환경변수가 필요합니다.", file=sys.stderr)
        sys.exit(1)

    sections = parse_body(body)
    submission, project_id = build_submission(sections, issue_number, github_user, created_at)

    Path("output").mkdir(exist_ok=True)
    with open("output/submission.yaml", "w", encoding="utf-8") as f:
        yaml.dump(submission, f, allow_unicode=True, sort_keys=False, default_flow_style=False)

    # GitHub Actions GITHUB_OUTPUT 파일이 있으면 project_id 기록
    github_output = os.environ.get("GITHUB_OUTPUT")
    if github_output:
        with open(github_output, "a") as f:
            f.write(f"project_id={project_id}\n")

    print(f"project_id: {project_id}")


if __name__ == "__main__":
    main()
