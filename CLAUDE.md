# CLAUDE.md

이 repo에서 일하는 모든 Claude Code 세션이 지키는 규칙. **사용자에게는 한국어로 답한다.**

## 프로젝트

BoatFight는 바다 위에서 각자 배를 탄 플레이어들이 변기통·뚫어뻥 같은 물건을 던져 서로의 배를 침몰시키는 최대 8인 개인전 Roblox 게임이다. 마지막까지 떠 있는 배가 우승하고, 경기 보상으로 받은 코인으로 물건과 업그레이드를 산다. 코드는 Luau로 `src/`에 작성하고 Rojo로 Studio에 동기화한다.

| 문서 | 역할 |
|---|---|
| `docs/GDD.md` | 무엇을 만드는가 (기획서) |
| `docs/balance.md` | 수치. 임시값이며, 확정된 값은 `src/shared/Config/`로 옮겨 그쪽을 기준으로 삼는다 |
| `docs/DEVELOPMENT.md` | 어떻게·어떤 순서로 만드는가 + 결정 기록 (§3) + 진행 로그 (§10) |

claude.ai "로블록스" 프로젝트의 `boatfight/` 문서는 사본이고, 원본은 이 repo의 `docs/`다 (D-33).

## 역할 (D-34, D-36, D-44)

- 모든 작업(문서·코드·설정)은 Claude Sonnet 5.5가 한다.
- Claude Opus 5.5(claude.ai 대화)는 Sonnet의 결과를 검증만 하고 문서를 직접 고치지 않는다 (DEVELOPMENT.md §7-1). Opus가 결과를 전달하면 Sonnet이 §10에 `[검증 완료]` 또는 문제 목록으로 옮겨 적는다.
- 로컬 명령(설치, `rojo serve`, git)은 이 컴퓨터의 Claude Code가 실행하고, Studio와 Roblox 계정 작업은 사용자가 한다.
- `.claude/settings.json`이 로컬 Claude Code 세션의 기본 모델을 Sonnet 5.5로, 노력 수준을 xhigh로 고정한다 (D-44, D-46). Claude Code를 repo 폴더에서 시작해야 적용된다. 사용자는 `.claude/settings.local.json`으로 덮어쓸 수 있다.

- PC에 파일을 쓸 때는 편집이 모두 끝난 뒤 별도 단계로 쓴다. 편집과 동시에 실행하지 않는다 (D-51).
- repo 파일 수정과 커밋은 이 컴퓨터의 Claude Code(Sonnet 5.5)가 직접 한다. claude.ai 쪽 Sonnet이 원격 도구로 PC에 쓰는 것은 컴퓨터의 Claude Code를 쓸 수 없을 때만 한다 (D-52).

## 세션을 시작할 때

1. `docs/DEVELOPMENT.md`의 §1 현재 상태와, 현재 단계의 §8 체크리스트를 읽는다.
2. 사용자가 범위를 정해 주면 그 범위만 한다. 정해 주지 않으면 다음 미완료(`[ ]`) 항목부터 이어서 한다.
   담당이 `[사용자]`·`[Opus]`인 항목은 건너뛰고, 그 항목이 먼저 필요하면 사용자에게 알린다.

## 작업을 끝낼 때

1. 끝낸 항목을 `[x]`로 바꾸고 뒤에 `(Sonnet 5.5, YYYY-MM-DD)`를 붙인다.
2. §1 현재 상태를 갱신한다.
3. §10 진행 로그 맨 위(최신이 위)에 한 줄을 추가하고 `[검증 대기]`를 붙인다.
4. 끝낸 항목마다 커밋한다 (D-47). claude.ai 쪽 Sonnet이 PC에 쓴 파일도 이어서 커밋한다.
5. 직접 체크하지 않는 것: 주관적인 완료 기준 (예: "재밌다"). 사용자가 판단한다.
   `[Opus]` 항목은 Opus의 통과 결과를 §10에 옮겨 적을 때만 `[x] … (Opus 검증, YYYY-MM-DD)`로 체크한다. 통과 결과 없이는 체크하지 않는다 (D-45).

## 결정 기록 (DEVELOPMENT.md §3, §4)

- 새 결정이나 결정 변경이 생기면 §3 결정 목록, §5 변경 이력, 반영 위치에 적힌 문서를 함께 갱신한다. 연결된 결정도 확인한다 (예: D-25가 바뀌면 D-24·D-26).
- Claude가 내린 결정은 상태 `제안`, 출처 `Claude (Sonnet 5.5, YYYY-MM-DD)`로 적는다. 사용자가 명시적으로 승인해야 `확정`이 된다 (출처에 `사용자 승인 (날짜)`을 덧붙인다).
- 기록은 지우지 않는다. 작은 수정은 비고에 `이전: … (날짜 변경)`을 남기고, 방향이 바뀌면 기존 항목을 `변경됨 → D-xx`로 바꾸고 새 번호로 추가한다.
- `확정` 결정을 바꾸려면 먼저 사용자에게 묻는다.

## 코드 규칙 (DEVELOPMENT.md §6-2)

- **서버만 믿는다.** 클라이언트는 "의도"(던지기 요청, 이동 입력, 수리 입력)만 보낸다. HP·피해·코인·구매는 서버만 계산하고 바꾼다.
- **모든 RemoteEvent는 서버에서 검증한다.** 값의 범위, 쿨다운, 위치(자기 배 근처인지), 호출 빈도를 확인한다.
- **숫자는 `src/shared/Config/`에만 둔다.** 코드에 피해량·속도 같은 숫자를 직접 쓰지 않는다.
- 이름: 서버 모듈은 `XxxService` (`src/server/Services/`), 클라이언트 모듈은 `XxxController` (`src/client/Controllers/`), Config 키는 PascalCase.
  Rojo 파일 이름은 `.server.luau` = Script, `.client.luau` = LocalScript, `.luau` = ModuleScript.
- Service·Controller는 `Init(self)`와 `Start(self)`를 필요한 것만 가진다. `Main` 스크립트가 폴더의 모듈을 이름순으로 불러와 Init을 모두 실행한 뒤 Start를 실행한다 (D-37).
- **코드는 파일에서만 고친다** (D-21). Studio MCP로 Rojo가 관리하는 스크립트를 고치지 않는다. Rojo가 덮어쓴다.
  MCP는 플레이테스트, 콘솔 로그, 스크린샷, 인스턴스 검사, 맵·에셋 배치에 쓴다.
- 커밋하기 전에 `stylua src`와 `selene src`를 실행한다 (selene 경고 0개). Opus 작업 공간에서는 selene을 실행할 수 없으므로, 결과를 §10 로그에 남긴다 (§7-1).
- 도구 버전은 `rokit.toml`로 고정한다. 1-2에서 `rokit init`과 `rokit add`를 실행해 만들며, 미리 만들어 두지 않는다 (D-19).

## Git (DEVELOPMENT.md §6-3)

- `main`은 항상 실행되는 상태로 둔다. 작업은 브랜치에서 한다: `m1-boat-move`, `m2-throw`처럼 마일스톤 이름을 앞에 붙인다.
- 커밋 메시지는 마일스톤 번호로 시작한다: `M2: 포물선 궤적 미리보기 추가`. 마일스톤 밖의 1~2단계 작업은 단계 번호로 시작한다 (예: `1-2: 개발 환경 파일 추가`, D-43).
- 마일스톤이 끝나면 태그를 단다: `m1-done`, `m2-done` … (1-2는 `setup-done`, D-43).
- 맵·모델은 Roblox 클라우드 버전 기록으로 관리하고, 마일스톤마다 `places/`에 .rbxl 백업을 남긴다 (파일이 커지면 Git LFS).
- 작은 할 일(§8 체크박스 한 항목)이 끝날 때마다 커밋한다 (D-47).
- push는 세부 단계(1-1, 1-2, 2-A, 2-B, 2-C, M1~M7)가 끝나고 Opus 최종 검증을 통과한 뒤 origin(https://github.com/zacsd123/boatfight.git)으로 한다 (D-48, D-49, D-50). 그 밖의 push와 강제 push는 사용자에게 먼저 묻는다.

## 사용자에게 먼저 물어볼 일

- Roblox 계정 관련 작업: 퍼블리시, 개발자 상품·게임패스 만들기, 가격 정하기, 경험(Experience) 설정 변경
- `확정` 결정 변경
- 파일 삭제
- 새 도구 설치. 단, DEVELOPMENT.md §8 1-2에 적힌 도구(Rokit, Rojo, StyLua, Selene, VS Code 확장)는 사용자가 그 체크리스트를 진행하라고 요청했다면 따로 묻지 않고 설치해도 된다 (D-41). Claude Code의 권한 승인 창은 그대로 거친다.

## 노력 수준 (D-35, D-46)

노력(effort) 수준은 항상 xhigh다 (D-35 확정). `.claude/settings.json`의 `effortLevel`이 이를 적용한다 (D-46).
현재 세션이 xhigh가 아니면(예: `/effort`로 낮췄거나 설정 파일이 아직 없을 때) 사용자에게 알리고 `/effort xhigh`를 권한다.
