#!/bin/bash

# 생성물 식별에 사용하는 저장소별 Git 해시를 설정한다.
set_git_hashes() {
    GIT_HASH=$(git -C "$PROJECT_ROOT" rev-parse --short HEAD 2>/dev/null || echo "unknown")
    DOCS_GIT_HASH=$(git -C "$PROJECT_ROOT/documents" rev-parse --short HEAD 2>/dev/null || echo "unknown")
}
