# GitHub Workflows 테스트 가이드

이 문서는 `simple_workflows`의 GitHub Actions 워크플로우를 테스트하는 방법을 설명합니다.

## 📋 목차

1. [로컬 테스트 (act 사용)](#로컬-테스트-act-사용)
2. [실제 GitHub 저장소에서 테스트](#실제-github-저장소에서-테스트)
3. [워크플로우별 테스트 시나리오](#워크플로우별-테스트-시나리오)
4. [최소 테스트 프로젝트 설정](#최소-테스트-프로젝트-설정)

---

## 로컬 테스트 (act 사용)

### 1. act 설치

```bash
# macOS
brew install act

# 또는 직접 다운로드
curl https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
```

### 2. 기본 테스트

```bash
# 워크플로우 목록 확인
act -l

# 특정 워크플로우 실행 (dry-run)
act -n

# 실제 실행 (pull_request 이벤트 시뮬레이션)
act pull_request

# 특정 워크플로우만 실행
act -W .github/workflows/frontend-lint.yaml
```

### 3. 환경 변수 및 시크릿 설정

```bash
# .secrets 파일 생성 (로컬 테스트용)
echo "GITHUB_TOKEN=your-token" > .secrets

# 시크릿 사용하여 실행
act --secret-file .secrets
```

### 4. act의 제한사항

- **Docker 필요**: act는 Docker를 사용하여 GitHub Actions 환경을 시뮬레이션합니다
- **일부 액션 미지원**: 모든 GitHub Actions가 완벽하게 작동하지 않을 수 있습니다
- **네트워크 의존성**: 외부 API 호출이나 특정 서비스는 테스트하기 어렵습니다

---

## 실제 GitHub 저장소에서 테스트

### 1. 워크플로우 적용

```bash
# .github/workflows 디렉토리 생성
mkdir -p .github/workflows

# 워크플로우 파일들 복사
cp simple_workflows/frontend/*.yaml .github/workflows/
cp simple_workflows/backend/*.yaml .github/workflows/
cp simple_workflows/common/*.yaml .github/workflows/

# Dependabot 설정 (주의: workflows 폴더가 아닌 .github/ 루트에!)
cp simple_workflows/common/dependabot.yaml .github/dependabot.yml
```

### 2. 테스트 브랜치 생성 및 PR

```bash
# 테스트 브랜치 생성
git checkout -b test/workflow-test

# Frontend 워크플로우 테스트를 위한 파일 수정
mkdir -p src
echo "console.log('test');" > src/test.js

# 또는 Backend 워크플로우 테스트를 위한 파일 수정
mkdir -p backend
echo "def hello(): pass" > backend/test.py

# 커밋 및 푸시
git add .
git commit -m "test: workflow 테스트"
git push origin test/workflow-test
```

### 3. GitHub에서 확인

1. **Actions 탭**: 워크플로우 실행 상태 확인
2. **PR 페이지**: 체크 결과 확인
3. **워크플로우 로그**: 실패 시 상세 로그 확인

---

## 워크플로우별 테스트 시나리오

### Frontend 워크플로우 테스트

#### 1. Frontend Lint (`frontend/lint.yaml`)

**트리거 조건**: `src/`, `package.json`, `tsconfig.json` 등 변경

**테스트 방법**:
```bash
# ESLint 오류가 있는 파일 생성
echo "const x = 1; const x = 2;" > src/test.js

# 또는 TypeScript 타입 오류
echo "const x: string = 123;" > src/test.ts
```

**예상 결과**:
- ✅ 성공: 코드가 린트 규칙을 통과
- ❌ 실패: 린트 오류 또는 타입 오류 발견

#### 2. Frontend Test (`frontend/test.yaml`)

**트리거 조건**: `src/`, `test/`, `package.json` 등 변경

**테스트 방법**:
```bash
# 테스트 파일 생성
mkdir -p test
cat > test/test.spec.js << EOF
import { describe, it, expect } from 'vitest';

describe('Test', () => {
  it('should pass', () => {
    expect(1 + 1).toBe(2);
  });
});
EOF
```

**예상 결과**:
- ✅ 성공: 모든 테스트 통과
- ❌ 실패: 테스트 실패

#### 3. Frontend Build (`frontend/build.yaml`)

**트리거 조건**: `src/`, `vite.config.ts` 등 변경

**테스트 방법**:
```bash
# 빌드가 실패하는 코드 작성 (예: 문법 오류)
echo "const x = {" > src/broken.js
```

**예상 결과**:
- ✅ 성공: 빌드 성공
- ❌ 실패: 빌드 오류

#### 4. Frontend Format (`frontend/format.yaml`)

**트리거 조건**: `src/`, `.prettierrc` 변경

**테스트 방법**:
```bash
# 포맷이 안 맞는 코드 작성
echo "const x={a:1,b:2};" > src/unformatted.js
```

**예상 결과**:
- ✅ 성공: 코드가 포맷 규칙을 따름
- ❌ 실패: 포맷 오류

### Backend 워크플로우 테스트

#### 1. Backend Lint (`backend/lint.yaml`)

**트리거 조건**: `backend/`, `pyproject.toml` 변경

**테스트 방법**:
```bash
# Pylint 오류가 있는 파일 생성
cat > backend/test.py << EOF
import os
x = 1
y = 2
z = x + y
print(z)
EOF
```

**예상 결과**:
- ✅ 성공: Pylint 통과
- ❌ 실패: Pylint 오류

#### 2. Backend Test (`backend/test.yaml`)

**트리거 조건**: `backend/`, `pyproject.toml` 변경

**테스트 방법**:
```bash
# 테스트 파일 생성
cat > backend/test_test.py << EOF
def test_example():
    assert 1 + 1 == 2
EOF
```

**예상 결과**:
- ✅ 성공: 모든 테스트 통과
- ❌ 실패: 테스트 실패

#### 3. Backend Format (`backend/format.yaml`)

**트리거 조건**: `backend/`, `pyproject.toml` 변경

**테스트 방법**:
```bash
# 포맷이 안 맞는 코드 작성
echo "def hello(  x,y  ): return x+y" > backend/unformatted.py
```

**예상 결과**:
- ✅ 성공: Black 포맷 규칙 준수
- ❌ 실패: 포맷 오류

### Common 워크플로우 테스트

#### 1. PR Check (`common/pr-check.yaml`)

**트리거 조건**: PR 생성/업데이트 (Draft 제외)

**테스트 시나리오**:

**시나리오 A: 큰 PR (500줄 이상)**
```bash
# 큰 변경사항 생성
for i in {1..600}; do
  echo "line $i" >> large_file.txt
done
git add large_file.txt
git commit -m "feat: large change"
```

**예상 결과**: ⚠️ 경고 메시지 표시

**시나리오 B: 브랜치명 규칙 위반**
```bash
git checkout -b invalid-branch-name
# PR 생성
```

**예상 결과**: ⚠️ 브랜치명 경고

**시나리오 C: 올바른 브랜치명**
```bash
git checkout -b feat/new-feature
# PR 생성
```

**예상 결과**: ✅ 통과

#### 2. Dependency Check (`common/dependency-check.yaml`)

**트리거 조건**: 
- PR, main/dev 브랜치 push
- 매주 월요일 자동 실행

**테스트 방법**:
```bash
# 취약점이 있는 패키지 추가 (테스트용)
npm install lodash@4.17.0  # 알려진 취약점이 있는 버전
```

**예상 결과**:
- ⚠️ 경고: 취약점 발견 (moderate 이상)
- ✅ 통과: 취약점 없음

#### 3. Auto-merge Dependabot (`common/auto-merge-dependabot.yaml`)

**트리거 조건**: Dependabot PR 생성

**테스트 방법**:
1. Dependabot이 PR을 생성하도록 대기
2. 패치/마이너 업데이트는 자동 병합
3. 메이저 업데이트는 수동 리뷰 필요

**예상 결과**:
- ✅ 패치/마이너: 자동 승인 및 병합
- ⚠️ 메이저: 리뷰 필요 코멘트

---

## 최소 테스트 프로젝트 설정

워크플로우를 테스트하기 위한 최소한의 프로젝트 구조:

### 1. Frontend 테스트용 최소 설정

```bash
# package.json 생성
cat > package.json << EOF
{
  "name": "workflow-test",
  "version": "1.0.0",
  "scripts": {
    "lint:frontend": "eslint . --ext .js,.ts",
    "lint:types": "tsc --noEmit",
    "test:frontend": "vitest --passWithNoTests",
    "build": "echo 'Build successful'",
    "format": "prettier --check \"**/*.{js,ts}\""
  },
  "devDependencies": {
    "eslint": "^8.0.0",
    "typescript": "^5.0.0",
    "vitest": "^1.0.0",
    "prettier": "^3.0.0"
  }
}
EOF

# 기본 파일 생성
mkdir -p src
echo "export const test = 'hello';" > src/index.ts
```

### 2. Backend 테스트용 최소 설정

```bash
# pyproject.toml 생성
cat > pyproject.toml << EOF
[tool.pylint]
[tool.black]
line-length = 88
EOF

# 기본 파일 생성
mkdir -p backend
cat > backend/main.py << EOF
def hello():
    return "world"
EOF

# 테스트 파일 생성
cat > backend/test_main.py << EOF
def test_hello():
    assert hello() == "world"
EOF
```

### 3. 통합 테스트 스크립트

```bash
# test-workflows.sh 생성
cat > test-workflows.sh << 'EOF'
#!/bin/bash

set -e

echo "🧪 GitHub Workflows 테스트 시작"

# 1. 워크플로우 파일 복사
echo "📋 워크플로우 파일 복사 중..."
mkdir -p .github/workflows
cp simple_workflows/frontend/*.yaml .github/workflows/ 2>/dev/null || true
cp simple_workflows/backend/*.yaml .github/workflows/ 2>/dev/null || true
cp simple_workflows/common/*.yaml .github/workflows/ 2>/dev/null || true

# 2. YAML 문법 검증
echo "✅ YAML 문법 검증 중..."
for file in .github/workflows/*.yaml; do
    if command -v yamllint &> /dev/null; then
        yamllint "$file" || echo "⚠️  $file에 문법 오류가 있을 수 있습니다"
    fi
done

# 3. 워크플로우 파일 목록 출력
echo "📁 적용된 워크플로우:"
ls -1 .github/workflows/

echo "✅ 테스트 준비 완료!"
echo "다음 단계:"
echo "1. git add .github/"
echo "2. git commit -m 'test: add workflows'"
echo "3. git push"
echo "4. GitHub에서 PR 생성하여 테스트"
EOF

chmod +x test-workflows.sh
```

---

## 🎯 빠른 테스트 체크리스트

### 사전 준비
- [ ] GitHub 저장소 생성
- [ ] 로컬 저장소 클론
- [ ] 기본 프로젝트 구조 설정 (package.json 또는 pyproject.toml)

### 워크플로우 적용
- [ ] `.github/workflows/` 디렉토리 생성
- [ ] 필요한 워크플로우 파일 복사
- [ ] Dependabot 설정 (`.github/dependabot.yml`)

### 테스트 실행
- [ ] 테스트 브랜치 생성
- [ ] 각 워크플로우 트리거 조건에 맞는 파일 수정
- [ ] 커밋 및 푸시
- [ ] PR 생성
- [ ] Actions 탭에서 워크플로우 실행 확인

### 검증
- [ ] 각 워크플로우가 올바르게 트리거되는지 확인
- [ ] Path filter가 정상 작동하는지 확인
- [ ] 실패 시나리오도 테스트
- [ ] PR 체크 결과 확인

---

## 💡 테스트 팁

1. **점진적 테스트**: 한 번에 모든 워크플로우를 테스트하지 말고, 하나씩 테스트하세요.

2. **Draft PR 활용**: 작업 중에는 Draft PR을 사용하여 불필요한 워크플로우 실행을 방지하세요.

3. **로컬 먼저 확인**: GitHub에 푸시하기 전에 로컬에서 명령어를 직접 실행해보세요.
   ```bash
   npm run lint:frontend
   npm run test:frontend
   npm run build
   ```

4. **워크플로우 로그 확인**: 실패한 워크플로우의 로그를 자세히 확인하여 문제를 파악하세요.

5. **Path Filter 테스트**: 특정 파일만 수정하여 해당 워크플로우만 실행되는지 확인하세요.

---

## 🐛 문제 해결

### 워크플로우가 실행되지 않음
- YAML 문법 오류 확인
- Path filter 조건 확인
- 브랜치명 확인 (main, dev)
- Draft PR이 아닌지 확인

### npm 스크립트 오류
- `package.json`에 해당 스크립트가 있는지 확인
- 의존성이 설치되어 있는지 확인

### Python 스크립트 오류
- Python 버전 확인 (3.12)
- 필요한 패키지 설치 확인 (pylint, pytest, black)

---

**Happy Testing! 🚀**

