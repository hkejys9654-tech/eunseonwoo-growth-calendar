# 은선우

> 우리 아이 성장 캘린더

아이별 건강·학습 기록을 달력 아이콘으로 확인하고, 날짜를 눌러 Bottom Sheet에서 10초 안에 자동 저장하는 Flutter 앱입니다.

**웹 앱:** https://hkejys9654-tech.github.io/eunseonwoo-growth-calendar/

## 주요 기능

- 실행 즉시 보이는 월간 성장 달력
- 은우·선우의 완전히 독립된 항목과 기록
- 건강 / 학습 달력 및 월간 통계
- 날짜별 Bottom Sheet 빠른 체크와 자동 저장
- 모바일 키보드가 입력 필드를 가리지 않는 자동 접기·스크롤 UI
- 책 이름, 문제집·진도, 영어 체크리스트, 숫자 값 등 항목별 입력 방식
- 건강·학습 항목 추가, 수정, 삭제, 아이콘 변경, 드래그 순서 변경
- 설정 탭의 5단계 글씨 크기 조절 및 자동 저장
- 전체 데이터를 JSON 파일로 내보내기·복구
- Material 3 기반 Android / iOS / Web 대응 UI
- `SharedPreferences` 기반 로컬 영속 저장

## 구조

```text
lib/
├─ data/          로컬 저장소 (추후 Firestore 구현체 교체 지점)
├─ models/        Child, Category, GrowthRecord 모델
├─ viewmodels/    상태, 자동 저장, 통계 및 달력 로직
├─ screens/       달력, 아이 선택, 기록, 통계, 항목 관리
├─ widgets/       재사용 가능한 달력 위젯
└─ theme/         Material 3 디자인 토큰
```

Firebase 프로젝트 설정 파일이 필요한 Authentication/Cloud Firestore 연결은 저장소 계층을 교체하는 방식으로 추가할 수 있습니다. 현재 공개 데모는 별도 로그인 없이 바로 체험할 수 있도록 기기 로컬 저장을 사용합니다.

## 실행

```bash
flutter pub get
flutter run
```

품질 확인:

```bash
flutter analyze
flutter test
flutter build web --release
```

## 배포

웹 릴리스는 `flutter build web --release --base-href /eunseonwoo-growth-calendar/`로 생성하고, 정적 결과물을 `gh-pages` 브랜치에 게시합니다.
