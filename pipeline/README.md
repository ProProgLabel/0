# pipeline/

이 디렉토리는 프로젝트 파이프라인 데이터의 **위치를 나타내는 자리표시자**입니다.

실제 프로젝트 데이터(빌더 제출, 평가, 계약 레코드 등)는
보안상의 이유로 **별도의 private 레포지토리**에서 관리됩니다.

→ `on-the-ground/confidential-documents` 레포의 `pipeline/` 디렉토리

## 데이터 구조

실제 데이터는 아래 구조를 따릅니다:

```
pipeline/
  {project-id}/
    submission.yaml     # kind: BuilderSubmission
    evaluation-1.yaml   # kind: InternalEvaluation
    evaluation-2.yaml   # kind: InternalEvaluation (복수 평가 가능)
    record.yaml         # kind: ProjectRecord
    metrics.yaml        # kind: ProjectMetrics
```

## 스키마

각 파일이 따르는 스키마 정의는 이 레포의 `domain/models/` 에 있습니다.

## 검증

```bash
python3 scripts/validate.py path/to/submission.yaml
```
