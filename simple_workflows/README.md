# Simple GitHub Workflows 🚀

복잡한 템플릿은 부담스러울 때, **핵심 기능만** 담은 심플한 GitHub Actions 워크플로우 모음입니다.

> **Note**: 이 워크플로우는 CI(지속적 통합)에 집중합니다. CD(배포)는 내부 시스템을 사용합니다.

## 📁 구조

```
simple_workflows/
├── frontend/        # 프론트엔드 CI 워크플로우
│   ├── lint.yaml           # ESLint + TypeScript 타입 체크
│   ├── test.yaml           # Vitest 단위 테스트
│   ├── build.yaml          # 빌드 체크
│   └── format.yaml         # Prettier 포맷 체크
│
├── backend/         # 백엔드 CI 워크플로우
│   ├── lint.yaml           # Pylint
│   ├── test.yaml           # Pytest
│   └── format.yaml         # Black 포맷 체크
│
└── common/          # 공통 워크플로우
    ├── pr-check.yaml               # PR 품질 검증
    ├── dependency-check.yaml       # 보안 취약점 스캔
    ├── dependabot.yaml             # 자동 의존성 업데이트
    └── auto-merge-dependabot.yaml  # Dependabot PR 자동 병합
```

---

## 🎯 빠른 시작

### Full-stack 프로젝트 (Frontend + Backend)

```bash
# 모든 워크플로우 복사
cp simple_workflows/frontend/*.yaml .github/workflows/
cp simple_workflows/backend/*.yaml .github/workflows/
cp simple_workflows/common/*.yaml .github/workflows/

# Dependabot 설정 (.github/ 루트에!)
cp simple_workflows/common/dependabot.yaml .github/dependabot.yml
```

### Frontend만 사용하는 경우

```bash
cp simple_workflows/frontend/*.yaml .github/workflows/
cp simple_workflows/common/*.yaml .github/workflows/
cp simple_workflows/common/dependabot.yaml .github/dependabot.yml
```

### Backend만 사용하는 경우

```bash
cp simple_workflows/backend/*.yaml .github/workflows/
cp simple_workflows/common/*.yaml .github/workflows/
cp simple_workflows/common/dependabot.yaml .github/dependabot.yml
```

---

## ✅ 각 워크플로우 설명

### Frontend Workflows

#### `frontend/lint.yaml` - 코드 품질 체크
**언제 실행?** `src/`, `package.json`, `tsconfig.json` 등 변경 시

```yaml
paths:
  - 'src/**'
  - 'package.json'
  - 'package-lock.json'
  - 'tsconfig.json'
  - '.eslintrc.cjs'
```

**실행 내용:**
- ESLint로 코드 스타일 체크
- TypeScript 타입 검증

**필요한 설정:**
```json
{
  "scripts": {
    "lint:frontend": "eslint . --fix",
    "lint:types": "svelte-check --tsconfig ./tsconfig.json"
  }
}
```

#### `frontend/test.yaml` - 단위 테스트
**언제 실행?** `src/`, `test/` 변경 시

**필요한 설정:**
```json
{
  "scripts": {
    "test:frontend": "vitest --passWithNoTests"
  }
}
```

#### `frontend/build.yaml` - 빌드 검증
**언제 실행?** `src/`, `vite.config.ts` 등 변경 시

**필요한 설정:**
```json
{
  "scripts": {
    "build": "vite build"
  }
}
```

#### `frontend/format.yaml` - 코드 포맷 체크
**언제 실행?** `src/`, `.prettierrc` 변경 시

**필요한 설정:**
```json
{
  "scripts": {
    "format": "prettier --write \"**/*.{js,ts,svelte,css,md,html,json}\""
  }
}
```

---

### Backend Workflows

#### `backend/lint.yaml` - 코드 품질 체크
**언제 실행?** `backend/`, `pyproject.toml` 변경 시

**필요한 설정:**
```json
{
  "scripts": {
    "lint:backend": "pylint backend/"
  }
}
```

또는 워크플로우에서 직접 실행하도록 수정:
```yaml
- run: pylint backend/
```

#### `backend/test.yaml` - 단위 테스트
**언제 실행?** `backend/` 변경 시

**필요한 설정:**
- `pytest` 설치
- 테스트 파일 존재 (`backend/test_*.py`)

#### `backend/format.yaml` - 코드 포맷 체크
**언제 실행?** `backend/` 변경 시

**필요한 설정:**
```json
{
  "scripts": {
    "format:backend": "black . --exclude \".venv/|/venv/\""
  }
}
```

---

### Common Workflows

#### `common/pr-check.yaml` - PR 품질 검증
**언제 실행?** PR 생성/업데이트 (Draft 제외)

**체크 항목:**
- PR 크기 (500줄 이상이면 경고)
- 브랜치명 규칙

**브랜치명 규칙:**
- `feat/기능명` - 새 기능
- `fix/버그명` - 버그 수정
- `chore/작업명` - 자잘한 작업
- `docs/문서명` - 문서 수정
- `refactor/내용` - 리팩토링
- `test/내용` - 테스트 추가
- `style/내용` - 스타일 변경

#### `common/dependency-check.yaml` - 보안 취약점 스캔
**언제 실행?**
- PR, main/dev 브랜치 push
- 매주 월요일 자동 실행

**체크 항목:**
- npm audit (moderate 이상 취약점)
- Dependency Review (PR에서만)

#### `common/dependabot.yaml` - 자동 의존성 업데이트
**설정 위치:** `.github/dependabot.yml` (workflows 폴더 X!)

**동작:**
- 매주 월요일 의존성 체크
- 새 버전 발견시 PR 자동 생성

**수정 필요:**
```yaml
reviewers:
  - "your-team-name"  # 실제 팀명/사용자명으로 변경
```

#### `common/auto-merge-dependabot.yaml` - Dependabot PR 자동 병합
**동작:**
- 패치/마이너 업데이트: ✅ 자동 병합
- 메이저 업데이트: ⚠️ 수동 리뷰 필요

---

## 🔧 커스터마이징

### 브랜치명 변경
```yaml
# 모든 워크플로우에서
branches: [main, dev]  # → [master, develop]
```

### Path Filter 수정
```yaml
# 예: frontend/lint.yaml
paths:
  - 'src/**'
  - '!src/**/*.md'  # 마크다운 제외
```

### Node.js/Python 버전 변경
```yaml
# Frontend
node-version: '20'  # → '18', '22'

# Backend
python-version: '3.12'  # → '3.11', '3.13'
```

### PR 크기 임계값 변경
```yaml
# common/pr-check.yaml
if [ "$CHANGED_LINES" -gt 500 ]; then  # 500 → 1000
```

---

## 📊 Path Filter의 장점

각 워크플로우는 **관련 파일 변경시에만 실행**됩니다:

| 변경된 파일 | 실행되는 워크플로우 |
|------------|-------------------|
| `src/App.svelte` | frontend/* + pr-check |
| `backend/main.py` | backend/* + pr-check |
| `README.md` | pr-check만 |
| `package.json` | frontend/* + dependency-check |

**장점:**
- ⚡ 빠른 실행
- 💰 리소스 절약
- 🎯 명확한 피드백

---

## ❓ 문제 해결

### Q1: 워크플로우가 실행되지 않아요
- [ ] `.github/workflows/`에 파일이 있는가?
- [ ] YAML 문법 오류는 없는가?
- [ ] Draft PR인가?
- [ ] Path filter에 해당하는 파일을 수정했는가?

### Q2: npm 스크립트가 없어요
워크플로우에서 직접 실행하도록 수정:
```yaml
# 변경 전
- run: npm run lint:frontend

# 변경 후
- run: npx eslint .
```

### Q3: Backend에서 npm run 실패
```yaml
# 변경 전
- run: npm run lint:backend

# 변경 후
- run: pylint backend/
```

### Q4: Path filter 디버깅
```bash
# 어떤 파일이 변경되었는지 확인
git diff --name-only origin/main...HEAD
```

---

## 💡 Best Practices

1. **Draft PR 활용** - 작업 중에는 Draft로 CI 리소스 절약
2. **[skip ci] 사용** - 문서만 수정: `git commit -m "docs: update [skip ci]"`
3. **로컬 테스트** - PR 전: `npm run lint && npm run test && npm run build`
4. **Concurrency** - 동일 PR 새 커밋 push → 이전 워크플로우 자동 취소

---

## 🎓 현재 프로젝트 적용 (Svelte + FastAPI)

```bash
# 1) 모든 워크플로우 복사
cp simple_workflows/frontend/*.yaml .github/workflows/
cp simple_workflows/backend/*.yaml .github/workflows/
cp simple_workflows/common/*.yaml .github/workflows/

# 2) Dependabot 설정
cp simple_workflows/common/dependabot.yaml .github/dependabot.yml

# 3) dependabot.yml에서 reviewers 수정
# reviewers: ["your-github-username"]

# 4) 완료! 테스트 PR 생성하여 확인
```

**현재 프로젝트는 모든 스크립트가 이미 있음 ✅**
- ✅ lint:frontend, lint:types, lint:backend
- ✅ test:frontend
- ✅ build
- ✅ format, format:backend

---

## 📚 참고 자료

- [GitHub Actions - Path Filters](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions#onpushpull_requestpull_request_targetpathspaths-ignore)
- [Dependabot Configuration](https://docs.github.com/en/code-security/dependabot/dependabot-version-updates/configuration-options-for-the-dependabot.yml-file)

**Happy automating! 🚀**
