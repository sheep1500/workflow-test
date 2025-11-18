# ⚡ 5분 빠른 시작 가이드

## 현재 프로젝트에 바로 적용하기 (Svelte + FastAPI)

### Step 1: 워크플로우 복사 (30초)

```bash
# 프로젝트 루트에서 실행
cd /Users/ksy/Develop/upstage/frontier-agent-tf/agent-open-chat

# 모든 워크플로우 복사
cp simple_workflows/frontend/*.yaml .github/workflows/
cp simple_workflows/backend/*.yaml .github/workflows/
cp simple_workflows/common/*.yaml .github/workflows/

# Dependabot 설정
cp simple_workflows/common/dependabot.yaml .github/dependabot.yml
```

### Step 2: Dependabot 설정 수정 (1분)

```bash
# .github/dependabot.yml 파일 열기
# reviewers 부분을 실제 GitHub 사용자명으로 변경:
reviewers:
  - "your-github-username"  # 실제 사용자명으로 변경
```

### Step 3: 테스트 PR 생성 (2분)

```bash
# 테스트 브랜치 생성
git checkout -b feat/test-workflows

# 작은 변경
echo "# Workflow Test" >> README.md

# 커밋 & 푸시
git add .
git commit -m "test: GitHub Actions 워크플로우 테스트"
git push origin feat/test-workflows
```

### Step 4: 확인 (1분)

1. GitHub에서 PR 생성
2. **Actions 탭**에서 워크플로우 실행 확인
3. PR 페이지에서 체크 결과 확인

---

## ✅ 설치 완료 체크리스트

- [ ] `.github/workflows/` 폴더에 11개 파일이 있다
  - frontend: lint, test, build, format (4개)
  - backend: lint, test, format (3개)
  - common: pr-check, dependency-check, auto-merge-dependabot (3개)
  - dependabot.yml은 .github/ 루트에 있다
- [ ] `dependabot.yml`의 reviewers를 수정했다
- [ ] 테스트 PR을 올려서 워크플로우가 실행되는지 확인했다

---

## 🎯 어떤 워크플로우가 실행될까?

### 예시 1: Frontend 코드 수정
```bash
# src/App.svelte 수정
git add src/App.svelte
git commit -m "feat: update App component"
git push
```
**실행되는 워크플로우:**
- ✅ Frontend Lint
- ✅ Frontend Test
- ✅ Frontend Build
- ✅ Frontend Format
- ✅ PR Check

### 예시 2: Backend 코드 수정
```bash
# backend/main.py 수정
git add backend/main.py
git commit -m "feat: update API endpoint"
git push
```
**실행되는 워크플로우:**
- ✅ Backend Lint
- ✅ Backend Test
- ✅ Backend Format
- ✅ PR Check

### 예시 3: 문서만 수정
```bash
# README.md 수정
git add README.md
git commit -m "docs: update README"
git push
```
**실행되는 워크플로우:**
- ✅ PR Check만

---

## 🔧 선택적 설정

### Auto-format 활성화 (권장하지 않음)

각 format 워크플로우에서 주석 해제:

```yaml
# frontend/format.yaml, backend/format.yaml
# - name: Auto-fix formatting
#   if: failure()
#   run: |
#     npm run format  # 또는 black backend/
#     git add .
#     git commit -m "style: auto-format code"
#     git push
```

**주의:** 무한 루프 방지를 위해 신중히 사용

### PR 크기 임계값 변경

```yaml
# common/pr-check.yaml
# 500줄 → 1000줄로 변경
if [ "$CHANGED_LINES" -gt 1000 ]; then
```

### Node.js/Python 버전 변경

```yaml
# Frontend workflows
node-version: '18'  # 또는 '22'

# Backend workflows
python-version: '3.11'  # 또는 '3.13'
```

---

## 🐛 문제 발생시

### "npm run lint:backend 실패"
Backend 워크플로우를 Python 명령어로 직접 실행하도록 수정:

```yaml
# backend/lint.yaml 수정
- run: pylint backend/
# 대신: - run: npm run lint:backend
```

### "워크플로우가 실행되지 않음"
1. Path filter 확인:
```bash
git diff --name-only origin/main...HEAD
```

2. Draft PR인지 확인 (Draft는 대부분 건너뜀)

3. YAML 문법 오류 확인

### "Dependabot PR이 생성되지 않음"
1. `.github/dependabot.yml` 위치 확인 (workflows 폴더 X!)
2. Repository Settings > Code security > Dependabot 활성화 확인

---

## 💡 팁

1. **로컬에서 먼저 체크**
```bash
npm run lint:frontend && npm run lint:types && npm run test:frontend && npm run build
```

2. **Draft PR 활용**
- 작업 중: Draft PR로 열기 → 가벼운 체크만
- 리뷰 준비: Ready for review → 전체 워크플로우 실행

3. **[skip ci] 사용**
```bash
git commit -m "docs: minor update [skip ci]"
```

---

## 📊 현재 프로젝트 상태

✅ **모든 필수 스크립트가 이미 있음!**

현재 `package.json`:
```json
{
  "scripts": {
    "lint:frontend": "eslint . --fix",
    "lint:types": "npm run check",
    "lint:backend": "pylint backend/",
    "test:frontend": "vitest --passWithNoTests",
    "build": "npm run pyodide:fetch && vite build",
    "format": "prettier --plugin-search-dir --write \"**/*.{js,ts,svelte,css,md,html,json}\"",
    "format:backend": "black . --exclude \".venv/|/venv/\""
  }
}
```

**수정 불필요 → 바로 사용 가능!**

---

## 🎓 다음 단계

1. ✅ Actions 탭에서 워크플로우 실행 결과 모니터링
2. 📊 필요시 Path Filter 조정
3. 🔧 팀 규칙에 맞게 PR 크기 임계값 조정
4. 📈 점진적으로 커스터마이징

**Happy automating! 🚀**
