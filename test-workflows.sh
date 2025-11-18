#!/bin/bash

set -e

echo "🧪 GitHub Workflows 테스트 시작"
echo ""

# 색상 정의
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 1. 워크플로우 파일 복사
echo "📋 워크플로우 파일 복사 중..."
mkdir -p .github/workflows

if [ -d "simple_workflows/frontend" ]; then
    echo "  - Frontend 워크플로우 복사"
    cp simple_workflows/frontend/*.yaml .github/workflows/ 2>/dev/null || true
fi

if [ -d "simple_workflows/backend" ]; then
    echo "  - Backend 워크플로우 복사"
    cp simple_workflows/backend/*.yaml .github/workflows/ 2>/dev/null || true
fi

if [ -d "simple_workflows/common" ]; then
    echo "  - Common 워크플로우 복사"
    cp simple_workflows/common/*.yaml .github/workflows/ 2>/dev/null || true
    
    # Dependabot 설정 (주의: workflows 폴더가 아닌 .github/ 루트에!)
    if [ -f "simple_workflows/common/dependabot.yaml" ]; then
        echo "  - Dependabot 설정 복사"
        cp simple_workflows/common/dependabot.yaml .github/dependabot.yml 2>/dev/null || true
    fi
fi

echo ""

# 2. YAML 문법 검증 (yamllint가 설치되어 있는 경우)
if command -v yamllint &> /dev/null; then
    echo "✅ YAML 문법 검증 중..."
    for file in .github/workflows/*.yaml; do
        if [ -f "$file" ]; then
            if yamllint "$file" &>/dev/null; then
                echo "  ✓ $(basename $file)"
            else
                echo -e "  ${YELLOW}⚠${NC}  $(basename $file) - 문법 오류가 있을 수 있습니다"
            fi
        fi
    done
    echo ""
else
    echo -e "${YELLOW}⚠${NC}  yamllint가 설치되어 있지 않습니다 (선택사항)"
    echo "   설치: pip install yamllint"
    echo ""
fi

# 3. 워크플로우 파일 목록 출력
echo "📁 적용된 워크플로우:"
if [ -d ".github/workflows" ] && [ "$(ls -A .github/workflows/*.yaml 2>/dev/null)" ]; then
    ls -1 .github/workflows/*.yaml | xargs -n1 basename | sed 's/^/  - /'
else
    echo -e "  ${RED}워크플로우 파일이 없습니다${NC}"
fi

echo ""

# 4. Dependabot 설정 확인
if [ -f ".github/dependabot.yml" ]; then
    echo "✅ Dependabot 설정 파일 확인됨"
    # reviewers 확인
    if grep -q "your-team-name" .github/dependabot.yml; then
        echo -e "  ${YELLOW}⚠${NC}  dependabot.yml의 reviewers를 수정해야 합니다"
    fi
    echo ""
fi

# 5. 테스트용 최소 파일 생성 (선택사항)
echo "📝 테스트용 파일 생성 옵션:"
echo "  1) Frontend 테스트용 파일 생성"
echo "  2) Backend 테스트용 파일 생성"
echo "  3) 둘 다 생성"
echo "  4) 건너뛰기"
read -p "선택 (1-4): " choice

case $choice in
    1)
        echo "Frontend 테스트 파일 생성 중..."
        mkdir -p src
        echo "export const test = 'hello';" > src/index.ts
        echo "✅ src/index.ts 생성됨"
        ;;
    2)
        echo "Backend 테스트 파일 생성 중..."
        mkdir -p backend
        echo "def hello():" > backend/main.py
        echo "    return 'world'" >> backend/main.py
        echo "✅ backend/main.py 생성됨"
        ;;
    3)
        echo "Frontend 및 Backend 테스트 파일 생성 중..."
        mkdir -p src backend
        echo "export const test = 'hello';" > src/index.ts
        echo "def hello():" > backend/main.py
        echo "    return 'world'" >> backend/main.py
        echo "✅ 테스트 파일 생성됨"
        ;;
    4)
        echo "파일 생성 건너뛰기"
        ;;
    *)
        echo "잘못된 선택. 건너뜁니다."
        ;;
esac

echo ""
echo -e "${GREEN}✅ 테스트 준비 완료!${NC}"
echo ""
echo "다음 단계:"
echo "1. git add .github/"
echo "2. git commit -m 'test: add workflows'"
echo "3. git push"
echo "4. GitHub에서 PR 생성하여 테스트"
echo ""
echo "자세한 내용은 TESTING_GUIDE.md를 참고하세요."

