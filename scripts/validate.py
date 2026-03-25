#!/usr/bin/env python3
"""
ProProg 인스턴스 YAML 검증기.

domain/models/*.yaml 을 SSOT로 읽어 인스턴스 파일을 검증합니다.
인스턴스 파일 최상단에 kind 필드를 선언해야 합니다.

사용법:
  python3 scripts/validate.py pipeline/proj-001/submission.yaml

참고:
  InternalEvaluation 스키마는 confidential-documents 레포에서 관리됩니다.
  해당 파일의 검증은 confidential-documents 내부에서 수행하세요.
"""

import sys
import yaml
from pathlib import Path

SCHEMA_DIR = Path(__file__).parent.parent / "domain" / "models"

KIND_TO_FILE = {
    "BuilderSubmission": "builder_submission",
    "SupportAgreement": "support_agreement",
    "ProjectRecord": "project_record",
    "ProjectMetrics": "project_metrics",
    "Ownership": "ownership",
    # InternalEvaluation: confidential-documents/domain/models/ 에서 관리
}

# Python 타입 매핑 (boolean은 int의 서브클래스라 별도 처리)
SCALAR_TYPES = {
    "string": str,
    "integer": int,
    "boolean": bool,
    "number": (int, float),
}


def load_schema(kind):
    filename = KIND_TO_FILE.get(kind)
    if not filename:
        return None, f"알 수 없는 kind: '{kind}'. 사용 가능한 kind: {list(KIND_TO_FILE.keys())}"

    schema_path = SCHEMA_DIR / f"{filename}.yaml"
    if not schema_path.exists():
        return None, f"스키마 파일을 찾을 수 없습니다: {schema_path}"

    with open(schema_path) as f:
        raw = yaml.safe_load(f)

    return raw.get(kind, {}).get("properties", {}), None


def validate_value(path, value, field_schema, errors, warnings):
    field_type = field_schema.get("type")

    if field_type in SCALAR_TYPES:
        expected = SCALAR_TYPES[field_type]
        # boolean은 int 서브클래스이므로 먼저 확인
        if field_type == "integer" and isinstance(value, bool):
            errors.append(f"{path}: integer 기대, boolean 입력됨")
        elif field_type != "boolean" and isinstance(value, bool):
            errors.append(f"{path}: {field_type} 기대, boolean 입력됨")
        elif not isinstance(value, expected):
            errors.append(f"{path}: {field_type} 기대, {type(value).__name__} 입력됨")
        else:
            if field_type == "integer":
                if "minimum" in field_schema and value < field_schema["minimum"]:
                    errors.append(f"{path}: {value} < 최솟값 {field_schema['minimum']}")
                if "maximum" in field_schema and value > field_schema["maximum"]:
                    errors.append(f"{path}: {value} > 최댓값 {field_schema['maximum']}")

    elif field_type == "enum":
        options = field_schema.get("options", [])
        if value not in options:
            errors.append(f"{path}: '{value}' 은 유효하지 않은 값입니다. 허용값: {options}")

    elif field_type == "array":
        if not isinstance(value, list):
            errors.append(f"{path}: array 기대, {type(value).__name__} 입력됨")
        else:
            items_schema = field_schema.get("items")
            if items_schema:
                for i, item in enumerate(value):
                    validate_value(f"{path}[{i}]", item, items_schema, errors, warnings)

    elif field_type == "object":
        if not isinstance(value, dict):
            errors.append(f"{path}: object 기대, {type(value).__name__} 입력됨")
        else:
            sub_props = field_schema.get("properties", {})
            validate_properties(path, value, sub_props, errors, warnings)

    else:
        warnings.append(f"{path}: 스키마에 type이 정의되지 않았습니다")


def validate_properties(path_prefix, data, properties, errors, warnings):
    for field_name, field_schema in properties.items():
        full_path = f"{path_prefix}.{field_name}" if path_prefix else field_name

        if field_name not in data:
            warnings.append(f"{full_path}: 필드 없음")
            continue

        validate_value(full_path, data[field_name], field_schema, errors, warnings)

    # 스키마에 없는 추가 필드 감지 (kind는 메타 필드이므로 제외)
    reserved = {"kind"}
    for key in data:
        if key not in properties and key not in reserved:
            warnings.append(f"{'.' + key if path_prefix else key}: 스키마에 없는 필드 (extra field)")


def validate(instance_path):
    path = Path(instance_path)
    if not path.exists():
        print(f"ERROR: 파일을 찾을 수 없습니다: {instance_path}")
        return False

    with open(path) as f:
        instance = yaml.safe_load(f)

    if not instance:
        print("ERROR: 빈 파일입니다")
        return False

    kind = instance.get("kind")
    if not kind:
        print("ERROR: 'kind' 필드가 없습니다. 파일 최상단에 'kind: <ModelName>'을 추가하세요.")
        print(f"       사용 가능한 kind: {list(KIND_TO_FILE.keys())}")
        return False

    print(f"검증 대상: {path.name}  →  kind: {kind}")

    properties, err = load_schema(kind)
    if err:
        print(f"ERROR: {err}")
        return False

    errors = []
    warnings = []
    validate_properties("", instance, properties, errors, warnings)

    if warnings:
        print(f"\n경고 ({len(warnings)}개):")
        for w in warnings:
            print(f"  ⚠  {w}")

    if errors:
        print(f"\n오류 ({len(errors)}개):")
        for e in errors:
            print(f"  ✗  {e}")
        print(f"\n결과: ✗ 유효하지 않은 {kind}")
        return False

    print(f"\n결과: ✓ 유효한 {kind}")
    return True


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("사용법: python3 scripts/validate.py <instance.yaml>")
        sys.exit(1)

    ok = validate(sys.argv[1])
    sys.exit(0 if ok else 1)
