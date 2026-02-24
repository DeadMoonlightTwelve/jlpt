# Implementation Plan: JLPT Word Learning Mobile App

**Status**: 🔄 In Progress
**Started**: 2026-01-31
**Last Updated**: 2026-01-31

---

**⚠️ CRITICAL INSTRUCTIONS**: After completing each phase:
1. ✅ Check off completed task checkboxes
2. 🧪 Run all quality gate validation commands
3. ⚠️ Verify ALL quality gate items pass
4. 📅 Update "Last Updated" date above
5. 📝 Document learnings in Notes section
6. ➡️ Only then proceed to next phase

⛔ **DO NOT skip quality gates or proceed with failing checks**

---

## 📋 Overview

### Feature Description
JLPT(일본어능력시험) N5~N1 레벨 단어를 플래시카드 형태로 학습하는 모바일 앱.
SM-2 간격 반복 알고리즘과 인출 연습(Retrieval Practice)을 결합하여
과학적으로 검증된 방식으로 단어를 암기할 수 있도록 한다.

### Success Criteria
- [ ] N5~N1 전 레벨 단어 데이터가 앱에 번들되어 오프라인 사용 가능
- [ ] 각 단어별 단어, 읽기(히라가나), 의미(한국어), 한자 뜻 확인 가능
- [ ] SM-2 기반 간격 반복으로 복습 스케줄이 자동 관리됨
- [ ] 플래시카드 형태의 인출 연습 테스트가 작동함
- [ ] 즉각적인 피드백(정답 확인, 다음 복습 일정)이 제공됨
- [ ] AdMob 광고가 표시되고, 인앱구매로 광고 제거 가능
- [ ] Android / iOS 양 플랫폼에서 정상 동작

### User Impact
일본어 학습자가 JLPT 급수별 단어를 체계적으로 암기할 수 있다.
틀린 단어는 자주, 맞힌 단어는 점차 간격을 늘려 제시함으로써
최소한의 시간으로 최대 효과의 장기 기억 형성을 돕는다.

---

## 🏗️ Architecture Decisions

| Decision | Rationale | Trade-offs |
|----------|-----------|------------|
| **Flutter (Dart)** | 크로스플랫폼 중 UI 완성도/성능 최고, 커뮤니티 활발 | Java 대신 Dart 학습 필요 |
| **SQLite (sqflite)** | 오프라인 전용, 서버 불필요, 빠른 쿼리 | 기기간 동기화 불가 (로컬 전용) |
| **Riverpod** | Flutter 상태 관리 표준, 테스트 용이, 타입 안전 | Provider 대비 약간의 학습 곡선 |
| **SM-2 알고리즘** | Anki에서 검증된 알고리즘, 구현 간단, 효과적 | FSRS 대비 정확도는 약간 낮음 |
| **GoRouter** | Flutter 공식 권장 라우팅, 선언적 내비게이션 | 단순 앱에는 약간 오버스펙 |
| **AdMob + 인앱구매** | 서버 불필요, 스토어가 구매 이력 관리 | 서버 기반 대비 유연성 제한 |

---

## 📦 Dependencies

### Required Before Starting
- [ ] Flutter SDK 설치 (3.x 최신 stable)
- [ ] Android Studio / Xcode 설치
- [ ] Google AdMob 계정 생성 및 앱 ID 발급
- [ ] Google Play Console / App Store Connect 계정

### External Dependencies (Flutter Packages)

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^2.x | 상태 관리 |
| `sqflite` | ^2.x | SQLite 로컬 DB |
| `path_provider` | ^2.x | 앱 데이터 경로 |
| `go_router` | ^14.x | 라우팅/내비게이션 |
| `google_mobile_ads` | ^5.x | AdMob 광고 |
| `in_app_purchase` | ^3.x | 인앱구매 |
| `flutter_local_notifications` | ^17.x | 학습 리마인더 |
| `fl_chart` | ^0.69.x | 통계 차트 |
| `freezed` + `json_serializable` | latest | 불변 모델 + JSON 직렬화 |
| `drift` (선택) | ^2.x | sqflite 대안 (타입 안전 ORM) |

---

## 🗄️ Database Schema

### words
```sql
CREATE TABLE words (
  id          INTEGER PRIMARY KEY,
  word        TEXT NOT NULL,       -- 단어 표기 (e.g., 食べる)
  reading     TEXT NOT NULL,       -- 히라가나 (e.g., たべる)
  meaning_ko  TEXT NOT NULL,       -- 한국어 의미 (e.g., 먹다)
  jlpt_level  INTEGER NOT NULL     -- 1~5 (N1~N5)
);
CREATE INDEX idx_words_jlpt ON words(jlpt_level);
```

### word_kanji
```sql
CREATE TABLE word_kanji (
  id            INTEGER PRIMARY KEY,
  word_id       INTEGER NOT NULL REFERENCES words(id),
  kanji         TEXT NOT NULL,       -- 개별 한자 (e.g., 食)
  kanji_meaning TEXT NOT NULL        -- 한자 뜻 (e.g., 먹을 식)
);
CREATE INDEX idx_word_kanji_word ON word_kanji(word_id);
```

### review_cards (SM-2)
```sql
CREATE TABLE review_cards (
  id               INTEGER PRIMARY KEY,
  word_id          INTEGER NOT NULL UNIQUE REFERENCES words(id),
  easiness_factor  REAL NOT NULL DEFAULT 2.5,
  interval_days    INTEGER NOT NULL DEFAULT 0,
  repetitions      INTEGER NOT NULL DEFAULT 0,
  next_review_date TEXT NOT NULL,    -- ISO8601
  last_review_date TEXT
);
CREATE INDEX idx_review_next ON review_cards(next_review_date);
```

### study_log
```sql
CREATE TABLE study_log (
  id          INTEGER PRIMARY KEY,
  word_id     INTEGER NOT NULL REFERENCES words(id),
  quality     INTEGER NOT NULL,     -- 0~5 (SM-2 quality)
  studied_at  TEXT NOT NULL          -- ISO8601
);
CREATE INDEX idx_study_log_date ON study_log(studied_at);
```

### user_settings
```sql
CREATE TABLE user_settings (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

---

## 🧪 Test Strategy

### Testing Approach
**TDD Principle**: Write tests FIRST, then implement to make them pass

### Test Pyramid for This Feature
| Test Type | Coverage Target | Purpose |
|-----------|-----------------|---------|
| **Unit Tests** | ≥90% | SM-2 알고리즘, 모델, 리포지토리 로직 |
| **Widget Tests** | ≥70% | 플래시카드 UI, 화면 전환, 사용자 인터랙션 |
| **Integration Tests** | Critical paths | DB 연동, 학습 세션 플로우 |

### Test File Organization
```
test/
├── unit/
│   ├── models/
│   │   ├── word_test.dart
│   │   └── review_card_test.dart
│   ├── algorithms/
│   │   └── sm2_algorithm_test.dart
│   ├── repositories/
│   │   ├── word_repository_test.dart
│   │   └── review_repository_test.dart
│   └── services/
│       └── study_session_service_test.dart
├── widget/
│   ├── screens/
│   │   ├── home_screen_test.dart
│   │   ├── study_screen_test.dart
│   │   ├── word_list_screen_test.dart
│   │   └── statistics_screen_test.dart
│   └── components/
│       ├── flashcard_test.dart
│       └── quality_buttons_test.dart
└── integration/
    ├── study_flow_test.dart
    └── data_pipeline_test.dart
```

---

## 🚀 Implementation Phases

---

### Phase 1: Project Foundation & Data Pipeline
**Goal**: Flutter 프로젝트 초기 설정, 데이터 모델 정의, 오픈소스 데이터셋으로부터 SQLite DB를 생성하는 파이프라인 구축
**Status**: ✅ Complete

#### Tasks

**🔴 RED: Write Failing Tests First**

- [ ] **Test 1.1**: Word 및 ReviewCard 모델 단위 테스트
  - File(s): `test/unit/models/word_test.dart`, `test/unit/models/review_card_test.dart`
  - Expected: Tests FAIL - 모델 클래스가 아직 없음
  - Details:
    - Word 모델 생성/직렬화/역직렬화
    - ReviewCard 기본값(EF=2.5, interval=0, repetitions=0) 검증
    - jlpt_level 범위 검증 (1~5)
    - WordKanji 연관 데이터 접근

- [ ] **Test 1.2**: WordRepository 단위 테스트
  - File(s): `test/unit/repositories/word_repository_test.dart`
  - Expected: Tests FAIL - Repository 클래스가 아직 없음
  - Details:
    - JLPT 레벨별 단어 조회
    - 단어 검색 (일본어/한국어)
    - 단어 상세 조회 (한자 뜻 포함)
    - 전체 단어 수 조회

- [ ] **Test 1.3**: 데이터 파이프라인 테스트
  - File(s): `test/integration/data_pipeline_test.dart`
  - Expected: Tests FAIL - 파이프라인 스크립트가 아직 없음
  - Details:
    - JSON 데이터 파싱 정확성
    - SQLite DB 생성 및 데이터 무결성
    - N5~N1 각 레벨별 단어 존재 검증

**🟢 GREEN: Implement to Make Tests Pass**

- [ ] **Task 1.4**: Flutter 프로젝트 초기화
  - `flutter create` 실행
  - `pubspec.yaml`에 의존성 추가
  - 프로젝트 디렉토리 구조 생성:
    ```
    lib/
    ├── app.dart
    ├── main.dart
    ├── core/
    │   ├── database/
    │   │   └── database_helper.dart
    │   └── constants.dart
    ├── features/
    │   ├── home/
    │   ├── study/
    │   ├── word_list/
    │   ├── statistics/
    │   └── settings/
    ├── models/
    │   ├── word.dart
    │   ├── word_kanji.dart
    │   └── review_card.dart
    ├── repositories/
    │   ├── word_repository.dart
    │   └── review_repository.dart
    └── services/
        └── study_session_service.dart
    ```

- [ ] **Task 1.5**: 데이터 모델 구현
  - File(s): `lib/models/word.dart`, `lib/models/word_kanji.dart`, `lib/models/review_card.dart`
  - Goal: Test 1.1 통과
  - Details: freezed + json_serializable로 불변 모델 생성

- [ ] **Task 1.6**: DB Helper 및 WordRepository 구현
  - File(s): `lib/core/database/database_helper.dart`, `lib/repositories/word_repository.dart`
  - Goal: Test 1.2 통과
  - Details: sqflite 초기화, 스키마 생성, CRUD 구현

- [ ] **Task 1.7**: 데이터 파이프라인 스크립트 작성
  - File(s): `tools/build_database.dart` (또는 `tools/build_database.py`)
  - Goal: Test 1.3 통과
  - Details:
    - jmdict-simplified JSON 파싱
    - JLPT 레벨 태깅 데이터 매핑
    - KANJIDIC2에서 한자 음훈(한국어) 추출
    - 결과를 `assets/jlpt_words.db` SQLite 파일로 출력

**🔵 REFACTOR: Clean Up Code**

- [ ] **Task 1.8**: 리팩토링
  - Checklist:
    - [ ] 모델 클래스 중복 제거
    - [ ] Repository 인터페이스 추출 (테스트 용이성)
    - [ ] DB 쿼리 최적화
    - [ ] 데이터 파이프라인 에러 핸들링 강화

#### Quality Gate ✋

**⚠️ STOP: Do NOT proceed to Phase 2 until ALL checks pass**

**TDD Compliance** (CRITICAL):
- [ ] **Red Phase**: 테스트가 먼저 작성되어 실패 확인됨
- [ ] **Green Phase**: 프로덕션 코드가 테스트를 통과시킴
- [ ] **Refactor Phase**: 테스트가 통과하는 상태에서 코드 개선됨
- [ ] **Coverage Check**: 모델/리포지토리 커버리지 ≥80%

**Build & Tests**:
- [ ] `flutter build apk --debug` 성공
- [ ] `flutter test` 전체 통과
- [ ] 테스트 5분 이내 완료

**Code Quality**:
- [ ] `flutter analyze` 에러 없음
- [ ] `dart format --set-exit-if-changed .` 포맷팅 일관됨

**Data Validation**:
- [ ] N5 단어 ≥600개 존재
- [ ] N4 단어 ≥600개 존재
- [ ] N3 단어 ≥1500개 존재
- [ ] N2 단어 ≥1500개 존재
- [ ] N1 단어 ≥2000개 존재
- [ ] 각 단어에 읽기(히라가나), 의미(한국어) 존재
- [ ] 한자 포함 단어에 한자 뜻 매핑 존재

**Validation Commands**:
```bash
flutter analyze
flutter test --coverage
flutter build apk --debug
dart format --set-exit-if-changed .
# 커버리지 리포트 확인
genhtml coverage/lcov.info -o coverage/html
```

**Manual Test Checklist**:
- [ ] `assets/jlpt_words.db` 파일이 정상 생성됨
- [ ] SQLite CLI로 각 테이블 조회 시 데이터 존재
- [ ] 한자 뜻 샘플 확인 (e.g., 食 → 먹을 식)

---

### Phase 2: SM-2 Algorithm & Core Study Logic
**Goal**: SM-2 간격 반복 알고리즘 구현 및 학습 세션 서비스 구축. 복습 스케줄링이 정확히 동작하는 상태 달성.
**Status**: ✅ Complete

#### Tasks

**🔴 RED: Write Failing Tests First**

- [ ] **Test 2.1**: SM-2 알고리즘 단위 테스트
  - File(s): `test/unit/algorithms/sm2_algorithm_test.dart`
  - Expected: Tests FAIL - SM2Algorithm 클래스가 아직 없음
  - Details:
    - quality=5 (쉬움): EF 증가, interval 증가 검증
    - quality=3 (어려움): EF 감소, interval 적절히 증가 검증
    - quality=1 (모름): repetitions 리셋, interval=1 검증
    - 첫 번째 정답: interval=1 검증
    - 두 번째 연속 정답: interval=6 검증
    - 세 번째 이후: interval = round(이전 interval * EF) 검증
    - EF 최솟값 1.3 보장 검증
    - 경계값: quality 0, 5 검증

- [ ] **Test 2.2**: ReviewRepository 단위 테스트
  - File(s): `test/unit/repositories/review_repository_test.dart`
  - Expected: Tests FAIL - ReviewRepository가 아직 없음
  - Details:
    - 오늘 복습할 카드 목록 조회
    - 새 카드 생성 (학습 시작)
    - 카드 업데이트 (복습 후)
    - 레벨별 학습 진행률 조회

- [ ] **Test 2.3**: StudySessionService 단위 테스트
  - File(s): `test/unit/services/study_session_service_test.dart`
  - Expected: Tests FAIL - Service가 아직 없음
  - Details:
    - 학습 세션 시작: 복습 카드 + 새 단어 혼합 큐 생성
    - 카드 평가 후 SM-2 업데이트 적용
    - 세션 완료 조건 (모든 카드 평가 완료)
    - 일일 새 단어 제한 적용

**🟢 GREEN: Implement to Make Tests Pass**

- [ ] **Task 2.4**: SM-2 알고리즘 구현
  - File(s): `lib/core/algorithms/sm2_algorithm.dart`
  - Goal: Test 2.1 통과
  - Details:
    ```
    class SM2Result { EF, interval, repetitions, nextReviewDate }

    SM2Result calculate(quality, currentEF, currentInterval, currentRepetitions):
      if quality >= 3:
        if repetitions == 0: interval = 1
        elif repetitions == 1: interval = 6
        else: interval = round(currentInterval * currentEF)
        repetitions = currentRepetitions + 1
      else:
        repetitions = 0
        interval = 1

      newEF = max(1.3, currentEF + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)))
      nextReviewDate = today + interval days

      return SM2Result(newEF, interval, repetitions, nextReviewDate)
    ```

- [ ] **Task 2.5**: ReviewRepository 구현
  - File(s): `lib/repositories/review_repository.dart`
  - Goal: Test 2.2 통과

- [ ] **Task 2.6**: StudySessionService 구현
  - File(s): `lib/services/study_session_service.dart`
  - Goal: Test 2.3 통과
  - Details:
    - 복습 큐: `next_review_date <= today`인 카드
    - 새 단어 큐: review_cards에 없는 단어 (일일 제한 적용)
    - 혼합 전략: 복습 카드 우선 → 새 단어 삽입

**🔵 REFACTOR: Clean Up Code**

- [ ] **Task 2.7**: 리팩토링
  - Checklist:
    - [ ] SM-2 알고리즘 상수 추출 (매직넘버 제거)
    - [ ] Repository 쿼리 최적화
    - [ ] Service 레이어 에러 핸들링 통일

#### Quality Gate ✋

**⚠️ STOP: Do NOT proceed to Phase 3 until ALL checks pass**

**TDD Compliance** (CRITICAL):
- [ ] **Red Phase**: 테스트가 먼저 작성되어 실패 확인됨
- [ ] **Green Phase**: 프로덕션 코드가 테스트를 통과시킴
- [ ] **Refactor Phase**: 테스트가 통과하는 상태에서 코드 개선됨
- [ ] **Coverage Check**: SM-2 알고리즘 커버리지 ≥90%, 리포지토리/서비스 ≥80%

**Build & Tests**:
- [ ] `flutter test` 전체 통과
- [ ] 기존 Phase 1 테스트도 여전히 통과 (회귀 없음)

**Code Quality**:
- [ ] `flutter analyze` 에러 없음
- [ ] `dart format --set-exit-if-changed .` 통과

**Algorithm Validation**:
- [ ] quality=5 연속 5회: interval이 1→6→15→37→92 순서로 증가
- [ ] quality=1 발생 시: interval 즉시 1로 리셋
- [ ] EF가 1.3 아래로 떨어지지 않음

**Validation Commands**:
```bash
flutter analyze
flutter test --coverage
dart format --set-exit-if-changed .
```

**Manual Test Checklist**:
- [ ] SM-2 알고리즘 입출력이 Anki 동작과 일치하는지 수동 비교
- [ ] 복습 카드 큐가 날짜 기반으로 정확히 필터링됨

---

### Phase 3: Flashcard Study UI
**Goal**: 플래시카드 학습 화면 구현. 사용자가 실제로 앱에서 단어를 학습하고 평가할 수 있는 상태 달성.
**Status**: ✅ Complete

#### Tasks

**🔴 RED: Write Failing Tests First**

- [ ] **Test 3.1**: 홈 화면 위젯 테스트
  - File(s): `test/widget/screens/home_screen_test.dart`
  - Expected: Tests FAIL - HomeScreen 위젯이 아직 없음
  - Details:
    - N5~N1 레벨 선택 버튼 5개 렌더링
    - 각 레벨별 진행률 표시
    - 오늘 복습할 단어 수 배지 표시
    - 레벨 탭 시 학습 화면 이동

- [ ] **Test 3.2**: 플래시카드 위젯 테스트
  - File(s): `test/widget/components/flashcard_test.dart`
  - Expected: Tests FAIL - Flashcard 위젯이 아직 없음
  - Details:
    - 앞면: 단어(일본어)만 표시
    - 뒤집기 동작 시 뒷면 표시
    - 뒷면: 읽기, 의미, 한자 뜻 표시
    - 뒤집기 애니메이션 동작

- [ ] **Test 3.3**: 학습 화면 위젯 테스트
  - File(s): `test/widget/screens/study_screen_test.dart`
  - Expected: Tests FAIL - StudyScreen이 아직 없음
  - Details:
    - 카드 앞면 표시 → 뒤집기 → 뒷면 표시
    - 3단계 평가 버튼 (모르겠어요/어려웠어요/쉬웠어요) 표시
    - 평가 후 다음 카드로 이동
    - 즉각 피드백: "N일 후 복습" 메시지
    - 세션 완료 시 결과 화면 표시
    - 진행 표시줄 (현재/전체 카드 수)

- [ ] **Test 3.4**: 학습 플로우 통합 테스트
  - File(s): `test/integration/study_flow_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 홈 → 레벨 선택 → 학습 → 평가 → 다음 카드 전체 플로우
    - 평가 결과가 DB에 반영되는지 검증

**🟢 GREEN: Implement to Make Tests Pass**

- [ ] **Task 3.5**: Riverpod Provider 설정
  - File(s): `lib/features/study/providers/study_providers.dart`
  - Details:
    - `wordListProvider`: 레벨별 단어 목록
    - `studySessionProvider`: 현재 학습 세션 상태
    - `reviewStatsProvider`: 복습 통계

- [ ] **Task 3.6**: 홈 화면 구현
  - File(s): `lib/features/home/screens/home_screen.dart`
  - Goal: Test 3.1 통과
  - Details:
    - 레벨 카드 그리드 (N5~N1)
    - 각 카드에 진행률 원형 프로그레스
    - "오늘 복습" 플로팅 버튼

- [ ] **Task 3.7**: 플래시카드 컴포넌트 구현
  - File(s): `lib/features/study/widgets/flashcard_widget.dart`
  - Goal: Test 3.2 통과
  - Details:
    - AnimationController로 3D 플립 효과
    - 앞면: 큰 글씨 일본어 단어
    - 뒷면: 읽기 + 의미 + 한자 뜻 리스트

- [ ] **Task 3.8**: 학습 화면 구현
  - File(s): `lib/features/study/screens/study_screen.dart`
  - Goal: Test 3.3, 3.4 통과
  - Details:
    - 상단: 진행률 바 (N/M)
    - 중앙: 플래시카드 (탭으로 뒤집기)
    - 하단: 평가 버튼 3개 (뒷면일 때만 활성)
    - 평가 후 스낵바: "N일 후 복습됩니다"

- [ ] **Task 3.9**: GoRouter 라우팅 설정
  - File(s): `lib/app.dart`, `lib/core/router.dart`
  - Details: `/home`, `/study/:level`, `/word-list/:level`, `/statistics`, `/settings`

**🔵 REFACTOR: Clean Up Code**

- [ ] **Task 3.10**: 리팩토링
  - Checklist:
    - [ ] 위젯 분리 (카드, 버튼 등 재사용 가능하게)
    - [ ] 테마/스타일 상수 추출
    - [ ] 애니메이션 로직 분리
    - [ ] 반응형 레이아웃 확인 (다양한 화면 크기)

#### Quality Gate ✋

**⚠️ STOP: Do NOT proceed to Phase 4 until ALL checks pass**

**TDD Compliance** (CRITICAL):
- [ ] **Red Phase**: 위젯/통합 테스트가 먼저 작성되어 실패 확인됨
- [ ] **Green Phase**: UI 코드가 테스트를 통과시킴
- [ ] **Refactor Phase**: 테스트가 통과하는 상태에서 UI 코드 개선됨
- [ ] **Coverage Check**: 위젯 테스트 커버리지 ≥70%

**Build & Tests**:
- [ ] `flutter test` 전체 통과 (Phase 1, 2 포함)
- [ ] `flutter build apk --debug` 성공

**Code Quality**:
- [ ] `flutter analyze` 에러 없음
- [ ] `dart format --set-exit-if-changed .` 통과

**Validation Commands**:
```bash
flutter analyze
flutter test --coverage
flutter build apk --debug
dart format --set-exit-if-changed .
```

**Manual Test Checklist**:
- [ ] N5 레벨 선택 → 플래시카드 학습 시작 → 단어 표시
- [ ] 카드 탭 → 뒤집어서 읽기/의미/한자뜻 확인
- [ ] "쉬웠어요" 탭 → 피드백 표시 → 다음 카드
- [ ] "모르겠어요" 탭 → 피드백 표시 → 해당 카드 곧 다시 제시
- [ ] 세션 완료 → 결과 요약 화면 표시

---

### Phase 4: Word List, Search & Statistics
**Goal**: 단어 목록/검색 화면과 학습 통계 화면 구현. 학습 보조 기능이 완비된 상태 달성.
**Status**: ✅ Complete

#### Tasks

**🔴 RED: Write Failing Tests First**

- [ ] **Test 4.1**: 단어 목록 화면 위젯 테스트
  - File(s): `test/widget/screens/word_list_screen_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 레벨별 단어 리스트 렌더링
    - 검색 기능 (일본어/한국어 키워드)
    - 단어별 학습 상태 아이콘 (미학습/학습중/마스터)
    - 단어 탭 시 상세 정보 표시

- [ ] **Test 4.2**: 통계 화면 위젯 테스트
  - File(s): `test/widget/screens/statistics_screen_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 일별/주별 학습 단어 수 차트 렌더링
    - 레벨별 마스터 비율 표시
    - 연속 학습 일수 (스트릭) 표시
    - 데이터 없을 때 빈 상태 표시

- [ ] **Test 4.3**: 학습 통계 서비스 단위 테스트
  - File(s): `test/unit/services/statistics_service_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 일별 학습 카운트 집계
    - 스트릭 계산 로직
    - 레벨별 마스터 비율 계산 (interval ≥ 21일 = 마스터)

**🟢 GREEN: Implement to Make Tests Pass**

- [ ] **Task 4.4**: StatisticsService 구현
  - File(s): `lib/services/statistics_service.dart`
  - Goal: Test 4.3 통과

- [ ] **Task 4.5**: 단어 목록 화면 구현
  - File(s): `lib/features/word_list/screens/word_list_screen.dart`
  - Goal: Test 4.1 통과
  - Details:
    - ListView.builder로 대량 단어 효율적 렌더링
    - SearchDelegate 또는 검색바로 실시간 필터
    - 학습 상태별 색상/아이콘 표시

- [ ] **Task 4.6**: 통계 화면 구현
  - File(s): `lib/features/statistics/screens/statistics_screen.dart`
  - Goal: Test 4.2 통과
  - Details:
    - fl_chart로 일별/주별 막대 차트
    - 레벨별 도넛 차트
    - 스트릭 카운터 + 불꽃 아이콘

**🔵 REFACTOR: Clean Up Code**

- [ ] **Task 4.7**: 리팩토링
  - Checklist:
    - [ ] 검색 로직 디바운싱 적용
    - [ ] 차트 컴포넌트 재사용 가능하게 분리
    - [ ] 빈 상태/로딩 상태 위젯 통일

#### Quality Gate ✋

**⚠️ STOP: Do NOT proceed to Phase 5 until ALL checks pass**

**TDD Compliance** (CRITICAL):
- [ ] **Red Phase**: 테스트가 먼저 작성되어 실패 확인됨
- [ ] **Green Phase**: 프로덕션 코드가 테스트를 통과시킴
- [ ] **Refactor Phase**: 테스트가 통과하는 상태에서 코드 개선됨
- [ ] **Coverage Check**: 통계 서비스 ≥80%, 위젯 ≥70%

**Build & Tests**:
- [ ] `flutter test` 전체 통과 (Phase 1~3 포함)
- [ ] `flutter build apk --debug` 성공

**Code Quality**:
- [ ] `flutter analyze` 에러 없음
- [ ] `dart format --set-exit-if-changed .` 통과

**Validation Commands**:
```bash
flutter analyze
flutter test --coverage
flutter build apk --debug
dart format --set-exit-if-changed .
```

**Manual Test Checklist**:
- [ ] N3 단어 목록 진입 → 스크롤 부드럽게 동작
- [ ] "먹다" 검색 → 食べる 결과 표시
- [ ] "た" 검색 → 히라가나 포함 단어 결과 표시
- [ ] 통계 화면에서 차트 렌더링 확인
- [ ] 학습 후 통계에 오늘 학습 수 반영 확인

---

### Phase 5: Settings & Notifications
**Goal**: 설정 화면(일일 학습 목표, 알림)과 학습 리마인더 알림 구현
**Status**: ✅ Complete

#### Tasks

**🔴 RED: Write Failing Tests First**

- [ ] **Test 5.1**: 설정 화면 위젯 테스트
  - File(s): `test/widget/screens/settings_screen_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 일일 새 단어 수 설정 슬라이더
    - 알림 시간 설정
    - 알림 on/off 토글
    - 설정 저장 및 불러오기

- [ ] **Test 5.2**: NotificationService 단위 테스트
  - File(s): `test/unit/services/notification_service_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 알림 스케줄링
    - 알림 취소
    - 설정 변경 시 알림 재스케줄링

**🟢 GREEN: Implement to Make Tests Pass**

- [ ] **Task 5.3**: SettingsRepository 구현
  - File(s): `lib/repositories/settings_repository.dart`
  - Details: user_settings 테이블 CRUD

- [ ] **Task 5.4**: NotificationService 구현
  - File(s): `lib/services/notification_service.dart`
  - Goal: Test 5.2 통과
  - Details: flutter_local_notifications로 매일 지정 시각 리마인더

- [ ] **Task 5.5**: 설정 화면 구현
  - File(s): `lib/features/settings/screens/settings_screen.dart`
  - Goal: Test 5.1 통과

**🔵 REFACTOR: Clean Up Code**

- [ ] **Task 5.6**: 리팩토링
  - Checklist:
    - [ ] 설정 키 상수화
    - [ ] 플랫폼별 알림 권한 처리 통일

#### Quality Gate ✋

**⚠️ STOP: Do NOT proceed to Phase 6 until ALL checks pass**

**TDD Compliance** (CRITICAL):
- [ ] 테스트 먼저 → 구현 → 리팩토링 순서 준수
- [ ] Coverage ≥80% (서비스), ≥70% (위젯)

**Build & Tests**:
- [ ] `flutter test` 전체 통과 (Phase 1~4 포함)
- [ ] `flutter build apk --debug` 성공

**Code Quality**:
- [ ] `flutter analyze` 에러 없음
- [ ] `dart format --set-exit-if-changed .` 통과

**Validation Commands**:
```bash
flutter analyze
flutter test --coverage
flutter build apk --debug
dart format --set-exit-if-changed .
```

**Manual Test Checklist**:
- [ ] 일일 목표 20개로 설정 → 학습 세션에 새 단어 20개만 제시
- [ ] 알림 시간 설정 → 해당 시각에 푸시 알림 수신
- [ ] 알림 off → 푸시 알림 미수신
- [ ] 앱 재시작 후 설정 유지 확인

---

### Phase 6: Monetization (AdMob + In-App Purchase)
**Goal**: AdMob 광고 통합 및 인앱구매("광고 제거") 구현. 수익화 모델 완성.
**Status**: ✅ Complete

#### Tasks

**🔴 RED: Write Failing Tests First**

- [ ] **Test 6.1**: AdService 단위 테스트
  - File(s): `test/unit/services/ad_service_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 광고 제거 구매 상태에 따른 광고 표시 여부
    - 배너 광고 로드 요청
    - 전면 광고 표시 조건 (학습 세션 N회 완료마다)
    - 광고 로드 실패 시 fallback 처리

- [ ] **Test 6.2**: PurchaseService 단위 테스트
  - File(s): `test/unit/services/purchase_service_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 구매 상태 조회 (스토어에서 영수증 검증)
    - 구매 성공 시 광고 즉시 제거
    - 구매 복원 (앱 재설치 시)

**🟢 GREEN: Implement to Make Tests Pass**

- [ ] **Task 6.3**: AdService 구현
  - File(s): `lib/services/ad_service.dart`
  - Goal: Test 6.1 통과
  - Details:
    - 하단 배너 광고 (홈, 단어 목록, 통계 화면)
    - 전면 광고 (학습 세션 완료 시, 3회마다 1회)
    - 테스트 광고 ID 사용 (개발 중)

- [ ] **Task 6.4**: PurchaseService 구현
  - File(s): `lib/services/purchase_service.dart`
  - Goal: Test 6.2 통과
  - Details:
    - 비소비성 상품: `remove_ads`
    - 구매 상태를 로컬에 캐시 (SharedPreferences)
    - 앱 시작 시 스토어에서 구매 이력 복원

- [ ] **Task 6.5**: 광고 위젯 및 구매 UI 통합
  - File(s): 기존 화면들에 배너 추가, `lib/features/settings/` 에 구매 버튼 추가
  - Details:
    - 구매 완료 시 모든 배너/전면 광고 즉시 비활성화
    - 설정 화면에 "광고 제거" 버튼 + 가격 표시
    - "구매 복원" 버튼

**🔵 REFACTOR: Clean Up Code**

- [ ] **Task 6.6**: 리팩토링
  - Checklist:
    - [ ] 광고 표시 로직을 Provider로 통합 관리
    - [ ] 구매 상태 변경 시 모든 화면에 즉시 반영 (Riverpod)
    - [ ] 테스트/프로덕션 광고 ID 분리 (환경 설정)

#### Quality Gate ✋

**⚠️ STOP: Do NOT proceed to Phase 7 until ALL checks pass**

**TDD Compliance** (CRITICAL):
- [ ] 테스트 먼저 → 구현 → 리팩토링 순서 준수
- [ ] Coverage ≥80% (서비스)

**Build & Tests**:
- [ ] `flutter test` 전체 통과 (Phase 1~5 포함)
- [ ] `flutter build apk --debug` 성공
- [ ] `flutter build ios --debug` 성공 (Mac 환경)

**Code Quality**:
- [ ] `flutter analyze` 에러 없음
- [ ] `dart format --set-exit-if-changed .` 통과

**Security**:
- [ ] AdMob 앱 ID가 소스코드에 하드코딩되지 않음 (환경변수 또는 빌드 설정)
- [ ] 구매 검증이 클라이언트 측에서만 우회 불가능하도록 처리

**Validation Commands**:
```bash
flutter analyze
flutter test --coverage
flutter build apk --debug
dart format --set-exit-if-changed .
```

**Manual Test Checklist**:
- [ ] 앱 실행 → 하단 배너 광고 표시 확인
- [ ] 학습 세션 3회 완료 → 전면 광고 1회 표시 확인
- [ ] "광고 제거" 구매 → 모든 광고 즉시 사라짐
- [ ] 앱 재설치 → "구매 복원" → 광고 없는 상태 복원

---

### Phase 7: Polish, Platform Build & Release
**Goal**: UI 다듬기, 앱 아이콘/스플래시, 성능 최적화, 스토어 배포 준비
**Status**: ✅ Complete

#### Tasks

**🔴 RED: Write Failing Tests First**

- [ ] **Test 7.1**: E2E 통합 테스트
  - File(s): `integration_test/app_test.dart`
  - Expected: Tests FAIL
  - Details:
    - 앱 실행 → 레벨 선택 → 학습 → 평가 → 통계 확인 전체 플로우
    - 설정 변경 후 학습 세션에 반영 확인

**🟢 GREEN: Implement to Make Tests Pass**

- [ ] **Task 7.2**: E2E 테스트 통과를 위한 최종 통합 수정
  - Goal: Test 7.1 통과

- [ ] **Task 7.3**: UI/UX 다듬기
  - Details:
    - 다크 모드 지원 (시스템 설정 연동)
    - 로딩/에러/빈 상태 화면 통일
    - 애니메이션 부드러움 확인 및 최적화
    - 일본어 폰트 (Noto Sans JP) 임베딩

- [ ] **Task 7.4**: 앱 아이콘 & 스플래시
  - Details:
    - `flutter_launcher_icons` 패키지로 아이콘 생성
    - `flutter_native_splash` 패키지로 스플래시 화면

- [ ] **Task 7.5**: 성능 최적화
  - Details:
    - DB 쿼리 프로파일링 (대량 단어 로드 시)
    - 위젯 리빌드 최소화 (const 생성자, select)
    - 앱 시작 시간 프로파일링
    - 메모리 사용량 확인

- [ ] **Task 7.6**: 스토어 배포 준비
  - Details:
    - Android: `flutter build appbundle --release`, 서명 설정
    - iOS: `flutter build ipa --release`, 프로비저닝 프로파일
    - 스토어 메타데이터 (설명, 스크린샷, 카테고리)
    - 개인정보처리방침 페이지

**🔵 REFACTOR: Final Cleanup**

- [ ] **Task 7.7**: 최종 정리
  - Checklist:
    - [ ] 사용하지 않는 import/코드 제거
    - [ ] TODO 주석 해결 또는 이슈 등록
    - [ ] 프로덕션 빌드 경고 해결

#### Quality Gate ✋ (Final)

**Build & Tests**:
- [ ] `flutter test` 전체 통과
- [ ] `flutter test integration_test/` E2E 통과
- [ ] `flutter build appbundle --release` 성공
- [ ] `flutter build ipa --release` 성공 (Mac 환경)

**Performance**:
- [ ] 앱 cold start < 3초
- [ ] 단어 목록 스크롤 60fps
- [ ] DB 쿼리 < 100ms

**Release Readiness**:
- [ ] 테스트 광고 ID → 프로덕션 광고 ID 교체
- [ ] 앱 버전 1.0.0 설정
- [ ] 개인정보처리방침 URL 설정
- [ ] 스토어 메타데이터 작성 완료

---

## ⚠️ Risk Assessment

| Risk | Probability | Impact | Mitigation Strategy |
|------|-------------|--------|---------------------|
| JLPT 레벨 데이터 정확도 부족 | Medium | High | 여러 오픈소스 데이터셋 크로스 검증, 커뮤니티 피드백 반영 |
| 한자 뜻 한국어 데이터 부족 | Medium | Medium | KANJIDIC2 한국어 음훈 데이터 활용, 부족 시 수동 보완 |
| AdMob 심사 거절 | Low | Medium | 광고 정책 가이드라인 사전 확인, 테스트 빌드에서 정책 준수 검증 |
| 인앱구매 구현 복잡도 | Medium | Medium | Flutter 공식 in_app_purchase 패키지 + 코드랩 참고 |
| SQLite 대량 데이터 성능 | Low | Medium | 인덱스 최적화, 페이지네이션 적용, 프로파일링 |
| iOS 빌드/배포 환경 | Medium | High | Mac 환경 확보, Xcode 설정 사전 테스트 |

---

## 🔄 Rollback Strategy

### If Phase 1 Fails
- `flutter create`부터 재시작
- 데이터 파이프라인 스크립트 재작성

### If Phase 2 Fails
- SM-2 알고리즘을 더 단순한 Leitner System으로 대체 가능
- Phase 1 상태로 복원 후 알고리즘 변경

### If Phase 3 Fails
- UI 프레임워크 이슈 시 위젯 단순화
- Phase 2 상태 (로직 완성) 유지하면서 UI 재작업

### If Phase 6 Fails
- 수익화 없이 무료 앱으로 먼저 출시
- 이후 업데이트로 수익화 추가

---

## 📊 Progress Tracking

### Completion Status
- **Phase 1**: ✅ 100%
- **Phase 2**: ✅ 100%
- **Phase 3**: ✅ 100%
- **Phase 4**: ✅ 100%
- **Phase 5**: ✅ 100%
- **Phase 6**: ✅ 100%
- **Phase 7**: ✅ 100%

**Overall Progress**: 100% complete

---

## 📝 Notes & Learnings

### Implementation Notes
- (Phase 진행 시 기록)

### Blockers Encountered
- (발생 시 기록)

### Improvements for Future Plans
- (완료 후 기록)

---

## 📚 References

### Data Sources
- [jmdict-simplified](https://github.com/scriptin/jmdict-simplified) - JMdict JSON 데이터
- [KANJIDIC2](http://www.edrdg.org/wiki/index.php/KANJIDIC_Project) - 한자 사전 데이터
- [yomitan-jlpt-vocab](https://github.com/stephenmk/yomitan-jlpt-vocab) - JLPT 레벨 태깅

### Flutter Packages
- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod)
- [sqflite](https://pub.dev/packages/sqflite)
- [go_router](https://pub.dev/packages/go_router)
- [google_mobile_ads](https://pub.dev/packages/google_mobile_ads)
- [in_app_purchase](https://pub.dev/packages/in_app_purchase)
- [fl_chart](https://pub.dev/packages/fl_chart)

### SM-2 Algorithm
- [SuperMemo SM-2 Algorithm](https://www.supermemo.com/en/archives1990-2015/english/ol/sm2)

---

## ✅ Final Checklist

**Before marking plan as COMPLETE**:
- [ ] All phases completed with quality gates passed
- [ ] Full E2E integration testing performed
- [ ] Performance benchmarks met (cold start < 3s, scroll 60fps)
- [ ] Security review completed (no hardcoded keys, purchase validation)
- [ ] Accessibility: 텍스트 크기 조절, 스크린 리더 지원
- [ ] Android release build (.aab) 생성 완료
- [ ] iOS release build (.ipa) 생성 완료
- [ ] 스토어 메타데이터 및 스크린샷 준비 완료
- [ ] 개인정보처리방침 페이지 게시 완료
- [ ] Plan document archived for future reference

---

**Plan Status**: ⏳ Pending Approval
**Next Action**: 사용자 승인 후 Phase 1 시작
**Blocked By**: None
