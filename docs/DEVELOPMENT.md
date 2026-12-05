# BoatFight 개발 문서

> 처음부터 출시까지 이 문서 하나를 따라 진행한다. 작업 상태, 결정, 변경이 생길 때마다 이 문서를 먼저 갱신한다.
>
> | 문서 | 역할 |
> |---|---|
> | [GDD.md](GDD.md) | 무엇을 만드는가 (기획서) |
> | [balance.md](balance.md) | 수치 (임시값 → 플레이테스트로 조정) |
> | **DEVELOPMENT.md (이 문서)** | 어떤 순서로, 어떻게 만드는가 + 결정 기록 + 진행 기록 |

---

## 0. 이 문서 사용법

- 작업을 끝내면 체크박스를 `[ ]` → `[x]`로 바꾼다.
- 단계가 바뀌면 **§1 현재 상태**를 갱신하고 **§10 진행 로그**에 한 줄 남긴다.
- 결정을 바꿀 때는 **§4 변경 절차**를 따른다. 결정은 지우지 않고 기록을 남긴다.
- Claude(또는 Claude Code)에게 일을 맡길 때는 이 문서의 위치를 지정한다. 예: "DEVELOPMENT.md의 M2 작업 중 ThrowController 진행해줘"

### 작업·검증 흐름 (D-34, D-40)

1. Claude Sonnet 5.5가 작업한다.
2. 작업이 끝나면 §10 진행 로그에 `[검증 대기]`로 남긴다.
3. Claude Opus 5.5가 §7-1 절차로 검증한다.
4. Opus는 문서를 직접 고치지 않고 결과(통과 또는 문제 목록)만 전달한다. Sonnet이 그 결과를 §10에 `[검증 완료]` 또는 문제 목록으로 옮겨 적는다. 통과 결과를 옮겨 적을 때는 해당 `[Opus]` 체크박스도 `[x] … (Opus 검증, YYYY-MM-DD)`로 체크한다. 통과 결과 없이는 체크하지 않는다 (D-45).
5. 문제 목록이 있으면 Sonnet이 고치고 다시 `[검증 대기]`로 남긴 뒤 재검증한다.

repo 파일 수정과 커밋은 컴퓨터의 Claude Code(Sonnet 5.5)가 직접 한다. claude.ai 쪽 Sonnet이 원격 도구로 PC에 쓰는 것은 컴퓨터의 Claude Code를 쓸 수 없을 때만 한다 (D-52).

### 상태 표기

| 표기 | 의미 |
|---|---|
| **확정** | 사용자가 정했거나, Claude의 제안을 사용자가 명시적으로 승인함 |
| **제안** | Claude가 제안했고 문서에 반영됐지만, 사용자가 명시적으로 승인하지는 않음 → 언제든 바꿔도 되고, 바꾸지 않으면 그대로 진행 |
| **보류** | 테스트나 조사 후에 정하기로 함 |
| **변경됨** | 나중 결정으로 대체됨 (새 항목 번호를 함께 적음) |

---

## 1. 현재 상태

| 항목 | 내용 |
|---|---|
| 현재 단계 | **1단계 기본 세팅 완료** (1-2 Opus 최종 검증 통과 2026-12-03, 태그 `setup-done`, origin push 완료). 1-1의 D-09~D-18 확인도 반영 완료 (2026-12-05, Opus 1차 지적 3건 수정 2026-12-06, 재검증 대기, push 전). 다음은 2단계 모델링 (2-A 규격) |
| 다음 할 일 | ① [Opus] D-09~D-18 확인 반영 재검증 (1차 지적 3건 수정분 포함) → 통과하면 push (D-50) ② 아트 방향 (§9, D-27): **사용자 요청으로 대기** ("아트는 일단 기다려봐"). 2-A를 아트 방향 없이 먼저 시작할지는 사용자 확인 필요 ③ 2-A 규격 (`docs/model-spec.md`, 맵 규격: 스폰 8곳·부표 4곳) ④ M3 전: 로비·매칭 흐름 기획 보강과 로비·경기 Place 설계 (§9, D-57). Place ID `132046617255135`는 Studio에서 읽은 값이며 사용자 대조 전 |
| 확인이 필요한 결정 | D-17 (상품 구성에 답 없음, 가격은 보류), D-56·D-57 (Opus 제안), D-58·D-59 (Sonnet 제안). 사용자 승인 전이라 `제안` 상태. D-09~D-16·D-18은 사용자 답으로 정리됨 |
| 마지막 갱신 | 2026-12-06 |

---

## 2. 전체 로드맵

주차는 주 10~15시간 작업 기준의 대략적인 예상치. 실제 시작일·완료일은 직접 적는다.

| 단계 | 내용 | 예상 | 시작일 | 완료일 | 상태 |
|---|---|---|---|---|---|
| 1단계 | 기본 세팅 (1-1 기획 확정, 1-2 개발 환경) | 1주 | 2026-11-15 | 2026-12-03 | 완료 (1-2 Opus 최종 검증 통과, 태그 `setup-done`. 1-1의 D-09~D-18 확인은 2026-12-05 반영, Opus 검증 대기) |
| 2단계 | 모델링 (2-A 규격, 2-B 그레이박스) | 1주 | | | 대기 |
| M1 | 배 이동 | 1주 | | | 대기 |
| M2 | 던지기 → 피해 → 침몰 | 1~2주 | | | 대기 |
| 2-C | 최종 에셋 (M2 이후 구현과 병행) | 병행 | | | 대기 |
| M3 | 경기 흐름·로비·매칭 | 1주 (로비 Place·텔레포트가 더해져 늘어날 수 있음) | | | 대기 |
| M4 | 수리 | 3~5일 | | | 대기 |
| M5 | 저장·경제·상점 | 1~2주 | | | 대기 |
| M6 | 현질(수익화) | 3~5일 | | | 대기 |
| M7 | 다듬기·출시 | 1~2주 | | | 대기 |

---

## 3. 결정 기록

### 3-1. 사용자의 원래 아이디어 (2026-11-15)

나중에 결정이 원래 아이디어에서 벗어날 때 비교 기준으로 쓴다.

| ID | 내용 |
|---|---|
| U-01 | 여러 플레이어가 바다 위에서 각자 배를 타고, 상대 배에 물건을 던져 침몰시키는 게임 |
| U-02 | 개인전 (1대1대1대1) |
| U-03 | 던지는 물건: 의자, 상자, 돌덩이 등 다양하게 + 변기통, 뚫어뻥 같은 우스꽝스러운 것 |
| U-04 | 물건은 게임을 하며 쌓이는 재화로 사거나, 현질로 살 수 있음 |
| U-05 | 배 강화: 속도, 내구도, 내구도 회복 속도 |
| U-06 | 내구도 회복은 플레이어가 특정 장소에서 행동을 수행해야만 됨 |
| U-07 | 진행 순서: 기본 세팅 → 게임 모델링 → 구현 |

### 3-2. 결정 목록

**출처** 칸은 누가 제안했고 사용자가 어떻게 답했는지를 적는다.

#### 기획 (1-1 결정)

| ID | 결정 | 상태 | 출처 | 날짜 | 반영 위치 | 비고 |
|---|---|---|---|---|---|---|
| D-01 | 조작: 배 = 캐릭터. 배를 몰면서 동시에 조준·던지기 | 확정 | Claude 추천 → 사용자 채택 ("추천대로 하자") | 2026-12-01 | GDD §3, §5 | |
| D-02 | 수리 장소: 맵의 수리 부표. 부표에서 수리, 수리 중 무방비 | 확정 | 〃 | 2026-12-01 | GDD §8 | U-06의 "특정 장소"를 맵 위 장소로 해석. **"미니게임" 부분은 D-55(미니게임 없이 자동 회복)로 대체됨** (사용자 답 2026-12-03, 2026-12-05 기록). 수리 장소와 수리 중 무방비는 그대로. 이전: '부표에서 미니게임, 수리 중 무방비' (2026-12-06 변경, 사용자 결정 D-55 반영) |
| D-03 | 승리 조건: 마지막 1척 생존 + 점점 좁아지는 안전 구역(폭풍) | 확정 | 〃 | 2026-12-01 | GDD §4, §9 | |
| D-04 | 탈락자: 관전 (갈매기 놀이는 나중) | 확정 | 〃 | 2026-12-01 | GDD §4-3, §15 | |
| D-05 | 탄약: 기본 상자 무한 + 구매 물건 장착, 물건마다 쿨다운 | 확정 | 〃 | 2026-12-01 | GDD §7 | 추천 당시 "2~3개 장착" → GDD에서 "상자 고정 1칸 + 특수 2칸"으로 구체화 (구체화 방식은 Claude가 정함) |
| D-06 | 과금 공정성: 업그레이드 효과에 상한, 현질 물건은 성능 비슷 + 효과·소리만 다름 | 확정 | 〃 | 2026-12-01 | GDD §3, §10, §11 | 상한 **+30%라는 숫자는 추천 당시 "예:"로 든 값** → 숫자 자체는 제안 상태로 봄 (D-29) |
| D-07 | 진행 순서: 기본 세팅 → 모델링 → 구현 | 확정 | 사용자 (U-07) | 2026-11-15 | §2 | |
| D-08 | 모델링을 두 번에 나눔: 규격+그레이박스 먼저 → M2에서 손맛 확인 후 최종 에셋 | 제안 | Claude (개발 계획) | 2026-11-15 | §2, §8 | D-07의 순서를 유지하되 최종 에셋만 뒤로 미룸. 명시적 승인은 없음 |

#### 기획 (GDD 작성 중 Claude가 채운 세부 규칙) — 확인 결과 (사용자 답 2026-12-03)

| ID | 결정 | 상태 | 출처 | 날짜 | 반영 위치 | 비고 |
|---|---|---|---|---|---|---|
| D-09 | 의자·돌덩이는 기본 지급. 구매 물건은 변기통·뚫어뻥·황금 변기통 | 확정 | Claude (GDD v0.1 작성 시) → 사용자 승인 (2026-12-03: "추가 물품을 나중에 더 추가하면 되니까 일단 여기서 끝") | 2026-12-01 | GDD §7, balance §2 | **U-03·U-04와 다름**: 원래는 의자·돌덩이도 구매 대상. 신규 유저도 처음부터 3칸을 채우게 하려는 목적. 사용자 승인으로 이 구성을 확정하고, 추가 물품은 나중에 더 넣는 방향 (GDD §15 후보) |
| D-10 | 어떤 물건이든 던지기 사이 공통 최소 간격 0.6초 | 확정 | Claude (GDD v0.1 작성 시) → 사용자 승인 (2026-12-03: "이건 이렇게 해야할 듯. 아니면 최적화 문제나 오토클릭 이런 치팅이 넘쳐날수도") | 2026-12-01 | GDD §7, balance §2 | 3칸 번갈아 던지기로 피해량이 3배 가까이 되는 것 방지 |
| D-11 | 업그레이드는 코인으로만 (로벅스 직접 강화 불가) | 확정 | Claude (GDD v0.1 작성 시) → 사용자 승인 (2026-12-03: "맞아. 현금으로 하면 격차가 너무 벌어져") | 2026-12-01 | GDD §10-3, §11 | U-04는 "물건"의 현질만 언급. 업그레이드 현질 여부는 원래 아이디어에 없었음 |
| D-12 | 2~3인 경기는 순위 보상 × 0.5 | 확정 | Claude (GDD v0.1 작성 시) → 사용자 승인 (2026-12-03: "굿") | 2026-12-01 | balance §6 | 부계정 파밍 방지. D-54로 최대 8명이 돼도 "2~3인" 기준은 그대로이고, N명 경기는 1~N위 값만 씀 (D-58). 소규모 경기가 8인 순위표 때문에 상대적으로 후한지는 `[테스트]` |
| D-13 | 바깥쪽 수리 부표는 2:00(폭풍 3단계)부터 잠기기 시작 | 확정 | Claude (GDD v0.1 작성 시) → 사용자 승인 (2026-12-03: "굿 근데 플레이해보고 좀 아니다 싶으면 잠기는 시간을 좀 늦추거나 부표를 더 많이 만들수도 있을듯?") | 2026-12-01 | balance §5, §7 | 후반 수리 기회를 줄여 판이 늘어지지 않게. **사용자 의견**: 플레이해 보고 아니다 싶으면 잠기는 시간을 늦추거나 부표를 더 많이 만들 수 있음 → 플레이테스트 조정 대상 (GDD §14, balance §5) |
| D-14 | 로비와 아레나는 같은 Place 안 (텔레포트 없음) | 변경됨 → D-53 | Claude (GDD v0.1 작성 시) → 사용자 (2026-12-03: 확인 질문에서 로비·경기 서버 분리를 선택) | 2026-12-01 | GDD §13 | 사용자가 서버 분리를 선택해 D-53으로 대체 (2026-12-03 변경) |
| D-15 | 서버 최대 4명, 2명 이상이면 30초 뒤 시작 / 4명이면 10초 뒤 | 변경됨 → D-54 | Claude (GDD v0.1 작성 시) → 사용자 (2026-12-03: "최대 8명으로 늘리면 안될까? 그리고 그냥 6명 이상이면 자동시작이고, 아니면 그 모임의 장이 시작할 수 있도록 하자". 모임의 장은 "비공개 서버 주인만"을 선택) | 2026-12-01 | GDD §4-2, §14 | 최대 인원은 플레이테스트 후 재검토. 최대 8명·6명 자동 시작·비공개 서버 주인 시작으로 D-54가 대체 (2026-12-03 변경) |
| D-16 | 수리 미니게임 = 망치질 타이밍 (바늘이 초록 구간일 때 누르기) | 변경됨 → D-55 | Claude (GDD v0.1 작성 시) → 사용자 (2026-12-03: "수리하면서 주변 상황을 살피고 전략을 짤 수 있도록 하는게 좋을거같아. 그냥 움직이는 것과 공격이 불가할 뿐이지 플레이를 제한하는건 좀 아닌거같아". 피격 시 "수리 끊기고, 일정 시간 뒤에 다시 수리가 되는 식으로 하자. 공격 받으면 한 3초 정도 수리가 멈추는거지") | 2026-12-01 | GDD §8, balance §4 | 추천 당시에는 "연타·타이밍 미니게임"으로만 말함. 미니게임을 없애고 자동 회복으로 D-55가 대체 (2026-12-03 변경) |
| D-17 | 수익화 상품 구성: 코인 묶음, 물건 바로 구매, 코인 2배 패스, 황금 변기통 패스 | 제안 | Claude (GDD v0.1 작성 시) | 2026-12-01 | GDD §11 | 가격은 미정. 사용자 답 (2026-12-03: "가격은 나중에 정하자") → 가격 결정은 M7 전(§9)으로 보류. 상품 구성에는 답이 없어 `제안` 유지 |
| D-18 | 배끼리 충돌 피해 없음 (밀려나기만) | 확정 | Claude (GDD v0.1 작성 시) → 사용자 승인 (2026-12-03: "일단 없는데, 개발하고 나서 추후 확장으로 만들 수 있을 것 같아") | 2026-12-01 | GDD §6 | 충돌 피해는 개발 후 추후 확장 후보 (GDD §15에 그대로 둠) |

#### 기획 (D-09~D-18 확인 중 새로 생긴 결정)

| ID | 결정 | 상태 | 출처 | 날짜 | 반영 위치 | 비고 |
|---|---|---|---|---|---|---|
| D-53 | 로비와 경기를 서로 다른 Place(서버)로 분리. 로비에서 모인 뒤 경기 Place로 텔레포트 | 확정 | 사용자 (2026-12-03, D-14 확인 질문에서 로비·경기 서버 분리를 선택) | 2026-12-03 | GDD §4-1, §4-2, §13 / §8 M3 | D-14(같은 Place, 텔레포트 없음)를 대체. 설계 시점은 D-57 |
| D-54 | 한 경기 최대 8명. 6명 이상이면 자동 시작, 6명 미만이면 비공개 서버 주인만 시작 가능 (공개 서버는 6명이 모일 때까지 대기) | 확정 | 사용자 (2026-12-03: "최대 8명으로 늘리면 안될까? 그리고 그냥 6명 이상이면 자동시작이고, 아니면 그 모임의 장이 시작할 수 있도록 하자". 모임의 장은 "비공개 서버 주인만"을 선택) | 2026-12-03 | GDD §1, §4-2, §14 / balance §6, §7 / §8 M3 | D-15를 대체. U-02(1대1대1대1)에서 최대 8인 개인전으로 확장. 출시 초기 접속자가 적으면 대기가 길 수 있어 재검토 대상. 이전: '공개 서버는 6명 이상이면 자동 시작' — Opus 지시문의 표현으로 사용자 원문('그냥 6명 이상이면 자동시작')보다 좁았음 (2026-12-06 수정) |
| D-55 | 수리는 미니게임 없이: 부표에서 수리를 시작하면 이동·공격 불가, 카메라·관찰은 자유. 내구도가 초당 자동 회복. 피격 시 약 3초간 수리가 멈췄다가 자동 재개 | 확정 | 사용자 (2026-12-03: "수리하면서 주변 상황을 살피고 전략을 짤 수 있도록 하는게 좋을거같아. 그냥 움직이는 것과 공격이 불가할 뿐이지 플레이를 제한하는건 좀 아닌거같아". 피격 시 "수리 끊기고, 일정 시간 뒤에 다시 수리가 되는 식으로 하자. 공격 받으면 한 3초 정도 수리가 멈추는거지") | 2026-12-03 | GDD §3, §5, §8 / balance §3, §4 / §8 M4 | D-16(망치질 미니게임)을 대체. D-02의 "미니게임" 부분도 이 결정으로 대체 |
| D-56 | 수리 세부: 부표 안에서 멈춘 뒤 E(모바일은 수리 버튼)로 수리 시작, 이동 입력 시 수리 종료. 초당 회복은 balance 값으로(임시값 Lv1 6/초), 피격 정지 3초는 balance 키로 | 제안 | Claude (Opus, 2026-12-03) | 2026-12-03 | GDD §5, §8 / balance §3, §4 / §8 M4 | D-55의 세부. 사용자 승인 전. Sonnet 5.5 메모: D-55의 "이동 불가"는 "수리를 끝내야(이동 입력) 이동할 수 있다"로 읽어 GDD에 적음. 날짜는 사용자 답과 같은 날로 적음 (전달받은 내용에 날짜 없음) |
| D-57 | M1~M2는 경기 Place 하나로 진행 (현재 `default.project.json` 유지). 로비 Place·텔레포트·Rojo 다중 Place 구성은 M3 시작 전에 설계. Studio 플레이테스트에서는 Place 간 텔레포트를 시험할 수 없어 M3 텔레포트 테스트는 퍼블리시한 경험에서 | 제안 | Claude (Opus, 2026-12-03) | 2026-12-03 | §8 2-B·M3, §9 | D-53의 진행 순서. 사용자 승인 전. 날짜는 D-56과 같음 |
| D-58 | 8인 대응 수치(제안값): 1~8위 순위 보상 90/55/35/20/10/5/0/0 (판당 평균 약 70코인 유지), 스폰 지점 8곳, 수리 부표 4곳 유지 | 제안 | Claude (Sonnet 5.5, 2026-12-05) | 2026-12-05 | balance §6, §7 / §8 2-B | 사용자 요청: 1~8위 보상·스폰 8·부표 4 유지를 제안값으로. 부표 수는 D-13 비고대로 테스트 후 조정. 수리 부표 방향은 스폰 8곳 사이로 22.5° 어긋나게 둠 (Sonnet 5.5가 정함). 이전(4인): 1위 60 / 2위 35 / 3위 20 / 4위 0, 스폰 4곳. 상세 계산은 balance §6 |
| D-59 | Place 역할: 지금 Place(132046617255135)는 경기 Place로 쓰고, 로비 Place는 같은 경험에 새로 추가해 시작 Place로 지정 | 제안 | Claude (Sonnet 5.5, 2026-12-05) | 2026-12-05 | §8 2-B·M3 | M3 체크리스트에만 있던 선택을 결정 기록으로 옮김 (Opus 검증 지적, 2026-12-06). M1~M2를 지금 Place에서 진행하는 D-57과 맞춤 |

#### 기술

| ID | 결정 | 상태 | 출처 | 날짜 | 반영 위치 | 비고 |
|---|---|---|---|---|---|---|
| D-19 | 개발 도구: Rojo + VS Code + Git, 도구 버전은 Rokit으로 고정, VS Code 확장은 Luau LSP·StyLua·Selene | 제안 | Claude (개발 계획) | 2026-11-15 | §6, §8 1-2 | 도구 버전은 rokit.toml을 미리 만들지 않고 1-2에서 rokit add 실행 시점의 최신으로 고정 (Claude, 2026-12-01) |
| D-20 | Rojo는 코드만 관리. 맵·모델은 Studio place 파일에서 관리 | 제안 | 〃 | 2026-11-15 | §6 | |
| D-21 | 코드 수정은 파일(VS Code·Claude Code)에서, Studio MCP는 테스트·검사·에셋 배치용 | 제안 | 〃 | 2026-11-15 | §6 | Rojo가 Studio 안에서 고친 코드를 덮어쓸 수 있기 때문 |
| D-22 | 데이터 저장: ProfileStore | 제안 | 〃 | 2026-11-15 | GDD §12, §8 M5 | ProfileService의 후속 모듈 |
| D-23 | 바다: 지형(Terrain) 물 대신 가짜 바다 평면 + 스크립트 부력 | 제안 | 〃 | 2026-11-15 | GDD §6, §8 2-B | 침몰·흘수선 연출을 코드로 통제하려는 목적 |
| D-24 | 배 이동: 해수면 유지는 AlignPosition(Y축), 이동·회전은 LinearVelocity·AngularVelocity | 제안 | 〃 | 2026-11-15 | §8 M1 | **D-25 결과에 따라 바뀔 수 있음** |
| D-25 | Server Authority 사용 여부 | 보류 | Claude (개발 계획) | 2026-11-15 | §8 M1 | M1에서 기본 모드 / Server 모드로 배 이동을 각각 만들어 비교 후 결정 |
| D-26 | 던지기 판정: 서버가 포물선을 구간별 레이캐스트로 시뮬레이션. 날아가는 연출은 클라이언트에서 즉시 재생 | 제안 | 〃 | 2026-11-15 | §8 M2 | D-25 결과에 따라 세부 방식이 바뀔 수 있음 |

#### 아트

| ID | 결정 | 상태 | 출처 | 날짜 | 반영 위치 | 비고 |
|---|---|---|---|---|---|---|
| D-27 | 스타일: 로우폴리 + 밝은 카툰 색감 | 제안 | Claude (개발 계획) | 2026-11-15 | GDD 없음 → 2단계 전에 추가 | 2단계 전에 아트 방향을 구체화하면서 확정. **사용자 요청으로 아트 방향은 대기** (2026-12-03: "아트는 일단 기다려봐") → 대기가 풀리기 전까지 `제안` 유지, §1·§9 |
| D-28 | 파이프라인: Blender → FBX → Studio 3D Importer. 소품은 삼각형 수백~2천 개, 텍스처 512~1024 | 제안 | 〃 | 2026-11-15 | §8 2-C | 임포터 한도는 메시당 약 2만 개지만 모바일 기준으로 훨씬 낮게 |

#### 문서·수치

| ID | 결정 | 상태 | 출처 | 날짜 | 반영 위치 | 비고 |
|---|---|---|---|---|---|---|
| D-29 | balance.md의 모든 수치 (업그레이드 상한 +30% 포함) | 제안 (임시값) | Claude (balance v0.1) | 2026-12-01 | balance 전체 | 플레이테스트 후 조정. 확정 수치는 `src/shared/Config/`로 옮기고 그쪽을 기준으로 삼음 |
| D-30 | 기획서는 단계 직전에 필요한 부분만 보강 (§9 일정) | 제안 | Claude | 2026-12-01 | §9 | |
| D-31 | 개발 문서(이 문서)를 따로 두고 처음부터 끝까지 사용 | 확정 | 사용자 요청 | 2026-12-01 | 이 문서 | |
| D-32 | Claude가 중간에 제안한 내용도 정확히 기록하고, 바뀌면 기록을 남김 | 확정 | 사용자 요청 | 2026-12-01 | §3, §4, §5 | |
| D-33 | 원본은 repo의 `docs/`. claude.ai "로블록스" 프로젝트의 `boatfight/` 문서는 사본 | 제안 | Claude | 2026-12-01 | — | repo 쪽을 고친 뒤 사본 갱신은 Claude에게 요청 |

#### 작업 방식

| ID | 결정 | 상태 | 출처 | 날짜 | 반영 위치 | 비고 |
|---|---|---|---|---|---|---|
| D-34 | 작업 분담: 모든 작업은 Claude Sonnet 5.5, Claude Opus 5.5(claude.ai 대화)는 Sonnet 결과 검증만 | 확정 | 사용자 지시 | 2026-12-01 | CLAUDE.md, §0 | |
| D-35 | Sonnet 노력(effort) 수준: 항상 xhigh | 확정 | 사용자: "Sonnet 5.5 엑스트라" 언급 / Claude(Opus): 기본 medium + M2 판정·M5 저장·M6 결제만 xhigh 제안 → 사용자 결정 ("항상 엑스트라 하이로 해둬", 2026-12-01) | 2026-12-01 | CLAUDE.md | 이전: 보류 — 사용자 "Sonnet 5.5 엑스트라" 언급 / Opus 제안: 기본 medium + M2 판정·M5 저장·M6 결제만 xhigh (2026-12-01 변경) |
| D-36 | 로컬 명령(설치·rojo serve·git)은 컴퓨터의 Claude Code(Sonnet 5.5)가 실행, Studio·Roblox 계정 작업은 사용자 | 제안 | Claude (Opus) | 2026-12-01 | §8 1-2 | claude.ai 대화에서는 사용자 PC에서 명령을 실행할 수 없어서 D-34를 이 제약에 맞춘 방식 |
| D-37 | 코드 진입 구조: Main 스크립트가 Services/Controllers 폴더의 모듈을 자동으로 불러와 Init → Start | 제안 | Claude (Opus 명세, Sonnet 5.5 작성) | 2026-12-01 | src/server, src/client | 세부 동작 (Sonnet 5.5가 정함): 모듈 이름 오름차순 실행, Init은 하나씩 끝날 때까지 기다림, Init 실패 시 Start 제외, require 실패·table 아닌 반환·Init/Start 오류는 이름·단계와 함께 빨간 오류로 출력하고 Main은 계속, 시작 줄의 개수는 Init까지 성공한 수 |
| D-38 | 코드 스타일: StyLua(탭, 120자, 큰따옴표 선호, 호출 괄호 항상), Selene std=roblox, 줄바꿈 LF(.gitattributes) | 제안 | 〃 | 2026-12-01 | stylua.toml, selene.toml, .gitattributes | |
| D-39 | CLAUDE.md에 Claude Code 작업 규칙 고정 | 제안 | 〃 | 2026-12-01 | CLAUDE.md | 범위를 정하지 않으면 Claude 담당의 다음 미완료 항목부터 진행, [사용자]·[Opus] 항목은 건너뛰고 필요하면 알림 (Sonnet 5.5가 정함) |
| D-40 | 검증 절차 (§7-1) | 제안 | Claude (Opus) | 2026-12-01 | §7-1 | 이전: selene을 Opus가 실행하고 결과도 Opus가 기록 → selene은 컴퓨터의 Claude Code가 실행, luau-lsp 타입 검사 추가, 결과 기록은 Sonnet (2026-12-01 변경) |
| D-41 | CLAUDE.md 예외: §8 1-2에 적힌 도구(Rokit, Rojo, StyLua, Selene, VS Code 확장)는 사용자가 1-2 체크리스트 진행을 요청하면 따로 묻지 않고 설치 | 제안 | Claude (Sonnet 5.5) | 2026-12-01 | CLAUDE.md | "새 도구 설치는 먼저 묻는다" 규칙의 예외. Claude Code의 권한 승인 창은 그대로 거친다 |
| D-42 | .gitignore: 패키지 폴더는 repo 루트(`/Packages/` 등)에서만 무시하고 `src/server/Packages/`는 추적 | 제안 | Claude (Sonnet 5.5) | 2026-12-01 | .gitignore | Opus 명세(`Packages/`)와 다름. 직접 받아 넣는 ProfileStore가 무시되지 않게 하려는 목적 |
| D-43 | 1~2단계 커밋 메시지는 단계 번호로 시작 (예: `1-2: …`), 1-2 완료 태그는 `setup-done` | 제안 | Claude (커밋 형식: Sonnet 5.5 / setup-done 태그: Opus, 개발 문서 작성 시) | 2026-12-01 | CLAUDE.md, §6-3 | |
| D-44 | 로컬 Claude Code 세션의 기본 모델을 `.claude/settings.json`으로 Sonnet 5.5 고정 | 제안 | Claude (Opus) | 2026-12-01 | .claude/settings.json, CLAUDE.md | D-34를 로컬 세션에서 보장. Claude Code는 repo 폴더에서 시작해야 적용됨. PC 반영: 원격 쓰기 차단으로 1-2 로컬 작업에서 생성 (2026-12-01) |
| D-45 | `[Opus]` 체크박스는 Opus의 통과 결과를 Sonnet이 §10에 옮겨 적을 때 Sonnet이 `(Opus 검증, 날짜)`로 체크. 통과 결과 없이는 체크하지 않음 | 제안 | Claude (Opus) | 2026-12-01 | CLAUDE.md, §0, §7-1 | D-34(Opus는 문서를 고치지 않음)와 맞추기 위함 |
| D-46 | 로컬 Claude Code 세션의 노력 수준을 .claude/settings.json의 effortLevel로 xhigh 고정 | 제안 | Claude (Opus) | 2026-12-01 | .claude/settings.json, CLAUDE.md, §8 1-2 | D-35 적용 방법. 프로젝트 설정의 effortLevel은 모든 모델에 적용. --effort, CLAUDE_CODE_EFFORT_LEVEL, .claude/settings.local.json이 더 우선. PC 반영은 D-44와 같이 1-2 로컬 작업에서 생성 |
| D-47 | 커밋 단위: 작은 할 일(§8 체크박스 한 항목)이 끝날 때마다 커밋 | 확정 | 사용자 지시 ("커밋은 작은 할 일이 끝날때마다 진행해야해") | 2026-12-01 | CLAUDE.md, §6-3, §8 | 이전에는 커밋 시점 규칙이 없었고 1-2는 마지막 항목에서 한 번에 커밋할 예정이었음. claude.ai 쪽 Sonnet이 PC에 쓴 파일은 컴퓨터의 Claude Code가 이어서 커밋 |
| D-48 | push 단위: 세부 단계(1-1, 1-2, 2-A, 2-B, 2-C, M1~M7)가 끝날 때마다 push | 확정 | 사용자 지시 ("단계별로 푸시해야하고", 세부 단계마다 선택) | 2026-12-01 | CLAUDE.md, §6-3, §8 | 이전: 원격 push는 사용자가 요청할 때만 (Opus 명세 → Sonnet 작성, CLAUDE.md, 2026-12-01 변경). 1-1은 원격 연결 전에 끝나서 1-2 push에 함께 올라감 |
| D-49 | 원격 저장소 origin: https://github.com/zacsd123/boatfight.git | 확정 | 사용자 지정 | 2026-12-01 | §6-3, §8 1-2 | 연결은 컴퓨터의 Claude Code가 `git remote add origin`으로 |
| D-50 | push 시점: 세부 단계의 [Opus] 최종 검증 통과 뒤. 그 밖의 push와 강제 push는 사용자에게 먼저 물음 | 제안 | Claude (Opus) | 2026-12-01 | CLAUDE.md, §6-3, §8 | 검증된 상태만 원격에 올리기 위함 |
| D-51 | PC 쓰기 순서: 파일 편집이 모두 끝난 뒤 별도 단계로 PC에 쓰고(편집과 동시 실행 금지), 쓴 뒤 Opus가 PC 파일을 받아 바이트 단위로 대조 | 제안 | Claude (Opus) | 2026-12-01 | §7-1, CLAUDE.md | 2026-12-01 덮어쓰기 사고 재발 방지 (§10) |
| D-52 | repo 파일 수정과 커밋은 컴퓨터의 Claude Code(Sonnet 5.5)가 직접 한다. claude.ai 쪽 Sonnet이 원격 도구로 PC에 쓰는 것은 컴퓨터의 Claude Code를 쓸 수 없을 때만 | 제안 | Claude (Opus) | 2026-12-01 | CLAUDE.md, §0 | 원격 쓰기에서 2건 발생(동시 실행으로 예전 버전 덮어쓰기, 저장 지연으로 직전 편집본 반영). Opus는 PC 파일과 git 기록을 받아 검증만 |

---

## 4. 결정 변경 절차

1. **§3에서 해당 항목을 찾는다.**
   - 작은 수정 (숫자, 표현): 같은 항목의 내용을 고치고, 비고에 `이전: ○○ (YYYY-MM-DD 변경)`을 남긴다.
   - 방향이 바뀌는 변경: 기존 항목의 상태를 `변경됨 → D-xx`로 바꾸고, 새 번호로 항목을 추가한다.
   - 제안 항목을 그대로 승인할 때: 상태를 `확정`으로 바꾸고 출처에 `사용자 승인 (날짜)`를 덧붙인다.
2. **§5 변경 이력에 한 줄을 추가한다.** (날짜, 무엇을, 왜, 영향받는 문서)
3. **반영 위치에 적힌 문서를 고친다.** (GDD, balance, 이 문서의 작업 목록)
4. **연결된 결정을 확인한다.** 예: D-25가 바뀌면 D-24·D-26과 M1·M2 작업 목록을 같이 본다.
5. claude.ai 프로젝트 사본 갱신이 필요하면 Claude에게 요청한다.

Claude도 같은 절차를 따른다. 대화 중에 Claude가 새로 제안한 내용이 문서에 들어가면 상태는 `제안`, 출처는 `Claude`로 적는다.

---

## 5. 변경 이력

| 날짜 | 변경 내용 | 이유 | 영향 문서 |
|---|---|---|---|
| 2026-11-15 | 개발 계획 초안 (대화에서 작성) | 프로젝트 시작 | — |
| 2026-12-01 | 1-1 결정 확정 (D-01~D-06), GDD v0.1·balance v0.1 작성 | 사용자가 추천안 채택 | GDD, balance |
| 2026-12-01 | 개발 문서 작성, 결정 기록 정리 | 사용자 요청 | DEVELOPMENT, GDD (머리말에 결정 기록 안내 추가) |
| 2026-12-01 | 1-2 파일 작업 (Rojo 구성, 코드 골격, 도구 설정, CLAUDE.md), 작업 방식 결정 D-34~D-40 추가 | 사용자 지시: 작업은 Sonnet, 검증은 Opus | DEVELOPMENT, CLAUDE.md, 신규 설정 파일 |
| 2026-12-01 | 검증 1차 수정: 결정 D-41~D-44 추가, D-37·D-39 비고 보강, §6-3에 D-43 반영, §0·§7-1 검증 절차 수정 (selene은 컴퓨터의 Claude Code가 실행, Opus는 결과만 전달), `.claude/settings.json` 추가 | Opus 검증 1차에서 문제 3건 지적 (결정 기록 누락, §7-1이 실제 검증 방법과 다름, 로컬 세션 모델 고정 없음) | DEVELOPMENT, CLAUDE.md, .claude/settings.json |
| 2026-12-01 | 검증 2차 수정: 결정 D-45 추가 (`[Opus]` 체크박스 규칙), D-40 비고에 이전 내용 기록, §0·§7-1·CLAUDE.md 규칙 수정, §8 1-2 selene 항목에 결과 기록 위치 명시 | Opus 검증 2차에서 지적 3건 (`[Opus]` 체크박스 규칙이 새 흐름과 불일치, D-40 변경 이력 누락, selene 결과 기록 위치 누락) | DEVELOPMENT, CLAUDE.md |
| 2026-12-01 | 커밋 후 확인 반영: `.vscode/extensions.json`·`.claude/settings.json`이 원격 쓰기 차단으로 PC에 없는 사실을 §8 1-2·§6-1·§1에 반영하고, 두 파일 생성을 첫 로컬 항목으로 추가, D-44 비고 보강 | Opus 커밋 후 확인에서 문서가 실제와 다름을 지적 | DEVELOPMENT |
| 2026-12-01 | D-35 확정(노력 수준 항상 xhigh), D-46 추가, `.claude/settings.json`에 `effortLevel` 추가, CLAUDE.md 노력 수준 섹션 교체, §1·§6-1·§8 1-2 갱신 | 사용자 결정 "항상 엑스트라 하이로 해둬" | DEVELOPMENT, CLAUDE.md, .claude/settings.json |
| 2026-12-01 | 사고·복구: 검증 결과 기록 중 편집과 PC 쓰기를 동시에 실행해 PC의 `docs/DEVELOPMENT.md`가 예전 버전(42129바이트)으로 덮임. 보존 사본으로 사용자 승인 후 복구 (45723바이트) | 병렬 실행 실수. 재발 방지는 D-51 | DEVELOPMENT |
| 2026-12-01 | Git 규칙: D-47(작은 할 일마다 커밋), D-48(세부 단계마다 push), D-49(origin), D-50(push는 Opus 검증 뒤), D-51(PC 쓰기 순서) 추가. 이전 "push는 사용자가 요청할 때만" 변경 | 사용자 지시 ("단계별로 푸시해야하고, 커밋은 작은 할 일이 끝날때마다 진행해야해") | DEVELOPMENT, CLAUDE.md |
| 2026-12-01 | 작업 주체 규칙: D-52(repo 파일 수정과 커밋은 컴퓨터의 Claude Code가 직접, claude.ai 쪽 Sonnet의 원격 쓰기는 컴퓨터의 Claude Code를 쓸 수 없을 때만) 추가. §0·CLAUDE.md 역할에 반영 | 원격 쓰기에서 사고 2건 (동시 실행으로 예전 버전 덮어쓰기, 저장 지연으로 직전 편집본 반영, §10) | DEVELOPMENT, CLAUDE.md |
| 2026-12-05 | D-09~D-18 확인 결과 반영: D-09~D-13·D-18 `확정`, D-14·D-15·D-16 `변경됨` → D-53·D-54·D-55, D-17은 가격 보류(`제안` 유지), D-02 비고에 "미니게임은 D-55로 대체" 표시. 새 결정 D-53~D-58 추가 (확정 3 · 제안 3). 사용자 원문은 §3 출처에 인용 | 사용자 답 (2026-12-03). 로비·경기 Place 분리, 최대 8인(6명 자동 시작·비공개 서버 주인 시작), 수리 미니게임 폐지가 핵심 | DEVELOPMENT §3, GDD §3~§8·§13·§14, balance §3·§4·§6·§7, CLAUDE.md(프로젝트 소개 "4인" → "최대 8인") |
| 2026-12-05 | 아트 방향 대기: §1·§9·§8 2-A·D-27 비고에 "사용자 요청으로 대기" 표시 | 사용자 답 (2026-12-03: "아트는 일단 기다려봐") | DEVELOPMENT |
| 2026-12-06 | Opus 지적 3건 반영: D-54 결정 문구를 사용자 원문 범위로 수정 (공개 서버 한정 표현 삭제, 비고에 이전 기록), D-02 결정 문구에서 "미니게임" 삭제 (비고에 이전 기록, D-55 반영), D-59 추가 (Place 역할, 제안) | Opus 검증 (2026-12-06) 문제 3건: D-54 문구가 사용자 원문보다 좁음, D-02에 "미니게임" 잔존, Place 역할 선택이 결정 기록에 없음 | DEVELOPMENT §3·§5·§8 (2-B·M3의 D-59 표시)·§10 |

---

## 6. 개발 규칙

### 6-1. 폴더 구조 (D-19, D-20)

```
boatfight-repo/
├─ CLAUDE.md               # Claude Code 작업 규칙 (D-39)
├─ rokit.toml              # rojo, stylua, selene 버전 고정 (1-2에서 `rokit init`으로 생성. 미리 만들지 않음)
├─ default.project.json    # Rojo 매핑 (코드만)
├─ selene.toml / stylua.toml
├─ .gitattributes          # 줄바꿈 LF 고정
├─ .gitignore
├─ .vscode/
│  └─ extensions.json      # 추천 확장
├─ .claude/
│  └─ settings.json        # 로컬 Claude Code 기본 모델(Sonnet 5.5)과 노력 수준(xhigh) 고정 (D-44, D-46)
├─ src/
│  ├─ server/  → ServerScriptService.Server
│  │  ├─ Main.server.luau        # 서비스 초기화만
│  │  ├─ Services/               # MatchService, BoatService, ThrowService, DamageService,
│  │  │                          # RepairService, DataService, ShopService, MonetizationService
│  │  └─ Packages/               # ProfileStore 등 서버 전용 외부 모듈
│  ├─ client/  → StarterPlayer.StarterPlayerScripts.Client
│  │  ├─ Main.client.luau        # 컨트롤러 초기화만
│  │  └─ Controllers/            # BoatController, ThrowController, CameraController, UIController
│  └─ shared/  → ReplicatedStorage.Shared
│     ├─ GameInfo.luau           # 게임 이름·버전
│     ├─ Config/                 # Items, Upgrades, Boats, Match, Economy ← 수치는 전부 여기
│     ├─ Remotes.luau            # RemoteEvent 정의를 한 곳에서
│     └─ Util/                   # Trajectory(포물선 계산) 등
├─ places/                 # 마일스톤마다 내보낸 .rbxl 백업 (선택)
├─ assets/                 # .blend / .fbx 원본
└─ docs/                   # GDD, balance, DEVELOPMENT, model-spec
```

1-2 시점에 실제로 있는 것은 `CLAUDE.md`, `default.project.json`, `selene.toml`, `stylua.toml`, `.gitattributes`, `.gitignore`, `src/` 아래 `Main.server.luau`·`Main.client.luau`·`GameInfo.luau`, `docs/`다. `.vscode/`·`.claude/`는 아직 PC에 없고 §8 1-2의 첫 로컬 항목에서 만든다 (원격 쓰기 차단). `Services/`, `Controllers/`, `Config/`, `Util/`, `Packages/`는 M1부터 첫 파일을 만들 때 함께 생성한다 (Git은 빈 폴더를 추적하지 않는다). `Remotes.luau`도 첫 RemoteEvent가 필요할 때 만든다.

### 6-2. 코드 원칙

- **서버만 믿는다.** 클라이언트는 "의도"만 보낸다 (던지기 요청, 이동 입력, 수리 입력). HP·피해·코인·구매는 서버만 계산하고 바꾼다.
- **모든 RemoteEvent는 서버에서 검증한다.** 값의 범위, 쿨다운, 위치(자기 배 근처인지), 호출 빈도를 확인한다.
- **숫자는 Config에만 둔다.** 코드에 피해량·속도 같은 숫자를 직접 쓰지 않는다.
- **이름 규칙**: 서버는 `XxxService`, 클라이언트는 `XxxController`, Config 키는 PascalCase, 파일은 `.luau` (Rojo 규칙: 서버 스크립트 `.server.luau`, 클라이언트 스크립트 `.client.luau`, 모듈은 그냥 `.luau`).
- **코드 수정은 파일에서 한다** (D-21). Studio에서 Rojo가 관리하는 스크립트를 직접 고치지 않는다.

### 6-3. Git

- `main`은 항상 실행되는 상태로 유지한다.
- 작업은 브랜치에서: `m1-boat-move`, `m2-throw`처럼 마일스톤 이름을 앞에 붙인다.
- 커밋 메시지: `M2: 포물선 궤적 미리보기 추가`처럼 마일스톤 번호로 시작한다. 마일스톤 밖의 1~2단계 작업은 단계 번호로 시작한다 (예: `1-2: 개발 환경 파일 추가`, D-43).
- 마일스톤이 끝나면 태그를 단다: `m1-done`, `m2-done` … 1-2 완료 태그는 `setup-done` (D-43).
- 맵·모델은 Roblox 클라우드 버전 기록으로 관리하고, 마일스톤마다 `places/`에 .rbxl 백업을 남긴다 (파일이 커지면 Git LFS).
- 작은 할 일(§8 체크박스 한 항목)이 끝날 때마다 커밋한다 (D-47).
- push는 세부 단계(1-1, 1-2, 2-A, 2-B, 2-C, M1~M7)가 끝나고 [Opus] 최종 검증을 통과한 뒤에 한다. 그 밖의 push와 강제 push는 사용자에게 먼저 묻는다 (D-48, D-50).
- 원격 저장소 origin은 https://github.com/zacsd123/boatfight.git 이다 (D-49).

---

## 7. 테스트 방법

- **멀티플레이 테스트**: Studio 테스트 탭 → 클라이언트와 서버 → 플레이어 2~4명 → 시작.
- **데이터 저장 테스트**: Place를 퍼블리시하고 게임 설정에서 Studio의 API 서비스 접근을 켜야 한다.
- **모바일 확인**: Studio 기기 에뮬레이터로 화면 크기와 터치 조작을 확인한다.
- **플레이테스트 기록**: 마일스톤마다 `docs/playtest/YYYY-MM-DD.md`에 아래 양식으로 남긴다.

```markdown
# 플레이테스트 YYYY-MM-DD
- 버전/브랜치:
- 인원:
- 확인하려던 것:
- 결과 (재밌었던 점 / 불편했던 점):
- 바꾼 수치 (balance.md 반영 여부):
- 새로 생긴 결정 (§3에 추가 여부):
```

### 7-1. 검증 절차 (Opus)

Sonnet이 §10에 `[검증 대기]`로 남긴 작업을 Opus가 아래 순서로 확인한다 (D-40).

1. **프로젝트 구조**: `rojo build`(출력은 repo 밖의 임시 경로, 예: `rojo build -o <임시 경로>/boatfight.rbxl`)와 `rojo sourcemap`으로 트리가 §6-1과 같은지 확인한다.
2. **코드 스타일**: `stylua --check src`
3. **타입·린트 검사**: `luau-lsp analyze` (Roblox 타입 정의 + rojo sourcemap)
4. **selene**: Opus 작업 공간에서는 Roblox API 정보를 받을 수 없어 실행하지 않는다. 컴퓨터의 Claude Code가 `selene src`를 실행하고 결과(경고 0개)를 §10 로그에 남긴다.
5. **문서 일치**: 체크박스·§1·§10이 실제 작업과 맞는지, 결정 기록(§3·§5)의 상태와 출처가 실제 대화와 맞는지 확인한다.
6. **게임 로직** (M1부터): 코드 리뷰로 서버 권한, Remote 검증, Config 사용 (§6-2)을 확인하고, MCP 플레이테스트의 콘솔 로그와 스크린샷을 본다.
7. **결과 기록**: Opus가 결과를 전달하면 Sonnet이 §10에 `[검증 완료]` 또는 문제 목록으로 옮겨 적는다. 통과면 해당 `[Opus]` 항목도 `[x] … (Opus 검증, YYYY-MM-DD)`로 체크하고, 통과 결과 없이는 체크하지 않는다 (D-45).
8. **PC 반영 확인**: PC에 쓴 파일은 Opus가 다시 받아 검증본과 바이트 단위로 대조한다 (D-51).

---

## 8. 단계별 작업

### 1단계: 기본 세팅

#### 1-1. 기획 확정 ✅

- [x] 1-1 결정 6항목 확정 (D-01~D-06)
- [x] 기획서 v0.1 (`docs/GDD.md`)
- [x] 수치표 v0.1 (`docs/balance.md`)
- [x] D-09~D-18 확인 (그대로 갈지, 바꿀지) (Sonnet 5.5, 2026-12-05 — 사용자 답 2026-12-03 반영: D-09~D-13·D-18 확정, D-14·D-15·D-16 변경됨 → D-53·D-54·D-55, D-17은 가격 보류로 제안 유지, 새 결정 D-53~D-58. Opus 검증 대기)

#### 1-2. 개발 환경

담당 표기 (D-34, D-36): `[Sonnet·완료]` Sonnet 5.5가 파일로 작성 · `[Opus]` Opus 검증 · `[Claude Code·로컬]` 컴퓨터의 Claude Code(Sonnet 5.5)가 실행하는 명령 · `[사용자]` Studio·Roblox 계정 작업

**파일 작업과 검증**
- [x] [Sonnet·완료] `default.project.json` (Sonnet 5.5, 2026-12-01)
- [x] [Sonnet·완료] `src/` 골격: `server/Main.server.luau`, `client/Main.client.luau`, `shared/GameInfo.luau` (Sonnet 5.5, 2026-12-01)
- [x] [Sonnet·완료] `stylua.toml`, `selene.toml`, `.gitattributes`, `.gitignore` (Sonnet 5.5, 2026-12-01)
- [x] [Sonnet·완료] `.vscode/extensions.json` 내용 작성·검증 (Sonnet 5.5, 2026-12-01) — PC 반영은 원격 쓰기 차단, 아래 로컬 항목에서 생성
- [x] [Sonnet·완료] `CLAUDE.md` (Sonnet 5.5, 2026-12-01)
- [x] [Sonnet·완료] `.claude/settings.json` 내용 작성·검증 (Sonnet 5.5, 2026-12-01) — PC 반영은 원격 쓰기 차단, 아래 로컬 항목에서 생성
- [x] [Opus] 위 파일 검증 (§7-1) (Opus 검증, 2026-12-01)

**도구 설치와 Git — 컴퓨터의 Claude Code (순서대로)**

`.claude/settings.json`이 만들어지기 전까지는 첫 로컬 세션을 `/model`로 Sonnet 5.5, `/effort xhigh`로 설정해서 시작한다. 파일이 생긴 뒤에는 Claude Code를 repo 폴더에서 시작하면 자동으로 적용된다 (D-44, D-46).

- [x] [Claude Code·로컬] .vscode/extensions.json, .claude/settings.json 생성 (원격 도구로는 .vscode·.claude 폴더에 쓸 수 없어 로컬에서 만든다. .claude/settings.json은 Claude Code 설정 파일이라 권한 확인 창이 뜨면 사용자가 승인하거나 사용자가 직접 만든다) (Sonnet 5.5, 2026-12-01 — 아래 내용 그대로 생성)
  `.vscode/extensions.json`:
  ```json
  {
  	"recommendations": [
  		"JohnnyMorganz.luau-lsp",
  		"evaera.vscode-rojo",
  		"JohnnyMorganz.stylua",
  		"Kampfkarren.selene-vscode"
  	]
  }
  ```
  `.claude/settings.json`:
  ```json
  {
  	"$schema": "https://json.schemastore.org/claude-code-settings.json",
  	"model": "claude-sonnet-5-5",
  	"effortLevel": "xhigh"
  }
  ```
- [x] [Claude Code·로컬] Git 설치 확인 → repo 폴더에서 `git init` + 첫 커밋 (GitHub 원격은 선택) (Sonnet 5.5, 2026-12-01 — git 2.48.1, 브랜치 `main`, 커밋 `0fbcac7` "1-2: 개발 환경 파일 추가", 원격 없음)
- [x] [Claude Code·로컬] Rokit 설치 (Windows): PowerShell에서
  `Invoke-RestMethod https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | Invoke-Expression`
  또는 GitHub 릴리스에서 `rokit.exe`를 받아 더블클릭. 설치 후 터미널을 새로 연다 (사용자가 직접 설치, Claude Code가 rokit 1.2.0 확인 — Sonnet 5.5, 2026-12-01. Claude Code가 실행한 설치 스크립트는 자동 권한 검사에서 거부됐었음)
- [x] [Claude Code·로컬] 새 터미널에서 repo 폴더로 이동해 실행 (`rokit.toml`이 이때 만들어진다, D-19): (Sonnet 5.5, 2026-12-01 — 고정된 버전: rojo 7.7.1, StyLua 2.6.0, selene 0.33.0. `rokit add`는 신뢰 확인 창이 필요한데 Claude Code에서는 대화형 입력이 없어, 이 세 도구만 `rokit trust rojo-rbx/rojo JohnnyMorganz/StyLua Kampfkarren/selene`으로 신뢰 처리한 뒤 add함)
  ```
  rokit init
  rokit add rojo-rbx/rojo
  rokit add JohnnyMorganz/StyLua
  rokit add Kampfkarren/selene
  ```
- [x] [Claude Code·로컬] Rojo Studio 플러그인 설치: `rojo plugin install` (또는 Creator Store의 Rojo 플러그인) (Sonnet 5.5, 2026-12-01 — `%LOCALAPPDATA%\Roblox\Plugins\RojoManagedPlugin.rbxm` 생성 확인. Studio가 열려 있었다면 재시작해야 보일 수 있음)
- [x] [Claude Code·로컬] VS Code 확장 설치: `code --install-extension <id>` ×4 (`JohnnyMorganz.luau-lsp`, `evaera.vscode-rojo`, `JohnnyMorganz.stylua`, `Kampfkarren.selene-vscode`) (Sonnet 5.5, 2026-12-01 — luau-lsp 1.70.1은 이미 설치돼 있었고, vscode-rojo 2.1.2·stylua 1.7.2·selene-vscode 1.5.1을 새로 설치, `code --list-extensions`로 4개 확인)
- [x] [Claude Code·로컬] `stylua --check src` + `selene src` 통과 확인 (selene 결과는 §10에 기록, §7-1) (Sonnet 5.5, 2026-12-01 — stylua 2.6.0 통과, selene 0.33.0: 0 errors · 0 warnings · 0 parse errors)
- [x] [Claude Code·로컬] `rojo serve` 실행 (Sonnet 5.5, 2026-12-01 — 터미널 탭 "rojo serve"에서 실행 중, `localhost:34872`. 탭을 닫거나 Ctrl-C 하면 멈추니 Studio 연결이 끝날 때까지 두기)

**Roblox Studio — 사용자**

위의 도구 설치와 동시에 진행해도 된다. 단, Rojo 플러그인 Connect는 `rojo serve`가 실행된 뒤에 한다.

- [x] [사용자] Roblox Studio 최신 버전으로 업데이트 (사용자 확인, 2026-12-03)
- [x] [사용자] 새 Place 만들기 (Baseplate 템플릿) → 바로 퍼블리시 → Place ID 기록: `132046617255135` (사용자 확인, 2026-12-03. 게임 이름 "보트 전투". Place ID는 같은 날 플레이테스트 세션이 Studio에서 읽어 §10에 적은 값을 옮겨 적음)
- [x] [사용자] 게임 설정 → 보안 → Studio의 API 서비스 접근 켜기 (사용자 확인, 2026-12-03)
- [x] [사용자] Studio의 Rojo 플러그인에서 Connect (사용자 확인, 2026-12-03. 플레이테스트 때 Rojo 동기화 결과도 확인됨, §10)
- [x] [사용자] Studio MCP 켜기: Assistant → Manage MCP Servers → "Enable Studio as MCP server" (사용자 확인, 2026-12-03)
- [x] [사용자] Claude Code 연결: Assistant 설정 → MCP Servers → Quick connect에서 Claude Code 켜기 (안 보이면 [공식 문서](https://create.roblox.com/docs/studio/mcp)의 CLI 연결 방법 사용) → Claude Code 재시작 (사용자 확인, 2026-12-03. 이 repo에는 CLI 방법으로 `claude mcp add --transport stdio Roblox_Studio -- "cmd.exe" "/c" "cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat"` 등록, `claude mcp list` Connected)
- [x] [사용자] Manage MCP Servers에서 초록 표시로 연결 확인 (사용자 확인, 2026-12-03)

**연결 확인과 마무리**
- [x] [Claude Code·로컬] 미커밋 작업 커밋 (작은 할 일 단위, D-47): ① rokit.toml (도구 버전 고정) ② docs/DEVELOPMENT.md·CLAUDE.md (1-2 로컬 작업 기록, Git 규칙 D-47~D-51) (Sonnet 5.5, 2026-12-02 — ① `990301a` "1-2: 도구 버전 고정 (rokit.toml)" ② `ce71ccf` "1-2: 개발 문서·작업 규칙 갱신 (1-2 로컬 작업 기록, Git 규칙 D-47~D-52)". 커밋 전 `stylua --check src` 통과, selene 0 errors · 0 warnings · 0 parse errors)
- [x] [Claude Code·로컬] 원격 연결: git remote add origin https://github.com/zacsd123/boatfight.git (D-49). push는 1-2 최종 검증 뒤 (Sonnet 5.5, 2026-12-02 — `git remote -v`로 origin 확인, push는 하지 않음)
- [x] [Claude Code·로컬] (MCP 연결 후) 플레이테스트 실행 → 서버·클라이언트 시작 출력 확인 (`get_console_output`로 `[BoatFight] 서버 시작 v0.0.1 (서비스 0개)`와 `[BoatFight] 클라이언트 시작 v0.0.1 (플레이어 …, 컨트롤러 0개)` 확인) → 커밋 + 태그 `setup-done` (Sonnet 5.5, 2026-12-03 — Studio MCP `start_stop_play`로 플레이테스트 실행, 서버·클라이언트 출력 두 줄 확인 후 중지. 태그 `setup-done`는 이 기록을 담은 커밋에 붙임)
- [x] [Opus] 1-2 최종 검증 (§7-1) (Opus 검증, 2026-12-03)
- [x] [Claude Code·로컬] push: git push -u origin main 후 git push origin setup-done (1-2 끝, D-48·D-50) (Sonnet 5.5, 2026-12-03 — `main` `ceba680`과 태그 `setup-done`(`4e1986e`)을 origin에 올림, `git ls-remote origin`으로 확인. 이 기록 커밋은 이어서 별도 push)

**막히면**
- `rojo`나 `rokit` 명령을 못 찾음 → 터미널(또는 VS Code)을 완전히 껐다 켠다.
- MCP 도구가 안 보임 → Studio와 Claude Code를 둘 다 재시작한다.

**1단계 완료 기준**: `rojo serve`로 Studio 연결 · 서버/클라이언트 출력 확인 · Claude Code와 Studio 연결 확인

---

### 2단계: 모델링

#### 2-A. 규격

시작 전 기획서 보강: **아트 방향** (§9) — **사용자 요청으로 대기 중** (2026-12-03: "아트는 일단 기다려봐"). 대기가 풀리기 전에는 아트 방향 항목을 시작하지 않고, 나머지 2-A 항목을 아트 방향 없이 먼저 시작할지는 사용자에게 확인한다.

- [ ] GDD에 아트 방향 섹션 추가: 레퍼런스 이미지 3~5장, 색감, 배와 물건의 크기 느낌 → D-27 확정 (대기 중, 사용자 요청)
- [ ] `docs/model-spec.md` 작성:

```
Boat (Model, PrimaryPart = Hull)
├─ Hull        단순한 충돌용 메시 (CollisionFidelity: Box/Hull)
├─ Visual/     장식 메시 (CanCollide 끔, Massless)
├─ Hitbox      투명 파트, 피격 판정 전용
├─ Attachment: ThrowOrigin(던지는 위치), StandPoint(캐릭터 위치), WaterLine(흘수선)
└─ DamageStates/  내구도 단계별 모습 3단계 (GDD §6)

Throwable (Model, PrimaryPart = Body)
├─ Body        무게중심에 pivot
├─ Attachment: Grip
└─ 크기 등급 S / M / L (판정 반경은 balance §2)
```

- [ ] 맵 규격: balance §7 수치(스폰 8곳·부표 4곳, D-58)로 경기 Place 아레나·스폰·부표·엄폐물 위치 정리

#### 2-B. 그레이박스 (Studio 기본 파트로)

2-B는 경기 Place(지금 Place) 하나만 다룬다 (D-57, D-59).

- [ ] 바다 평면 (반지름 200, D-23)
- [ ] 배: 직육면체 + 규격대로 Attachment·Hitbox
- [ ] 물건 6종: 색깔 블록 (S/M/L 크기)
- [ ] 수리 부표 4, 스폰 지점 8 (D-58), 엄폐물 4~6
- 이동: 로비 섬(상점 지점, 대기 표시판 자리)은 2-B에서 만들지 않는다. 로비 Place는 M3의 "로비 Place" 항목에서 만든다 (D-53, D-57)

**2단계 완료 기준**: model-spec.md 작성 · 그레이박스 맵에서 배 1척을 스폰 위치에 놓을 수 있음

#### 2-C. 최종 에셋 — M2 완료 후 시작 (D-08)

- [ ] P0: 기본 배 1종 (+손상 3단계), 물건 6종, 아레나, 로비 섬, 수리 부표
- [ ] P1: 배 스킨 2~3종, 추가 물건 (GDD §15), 폭풍 구역 이펙트
- [ ] P2: 갈매기·등대 같은 장식, UI 아이콘
- [ ] 이펙트·사운드: 물보라, 나무 파편, 변기 물 내리는 소리, 침몰 꼬르륵, 피격 화면 흔들림
- 체크 (D-28): 스케일 맞추기, Apply Transforms, pivot 위치, 삼각형 수, 텍스처 크기
- 시안이 필요하면 Studio MCP의 메시 생성 기능이나 Creator Store 검색으로 먼저 뽑아 보고 다듬는다.

---

### 3단계: 구현

마일스톤이 끝날 때마다: 멀티플레이 테스트 → 플레이테스트 기록 → §1·§10 갱신 → 태그.

#### M1. 배 이동

- [ ] BoatService: 플레이어가 들어오면 배 생성·스폰, 캐릭터를 StandPoint에 고정
- [ ] BoatController: WASD·모바일 조이스틱 입력 → 서버로 이동 입력 전달
- [ ] 부력: 해수면 높이 유지 + 사인파 출렁임 (D-24)
- [ ] 이동·회전: 최고 속도·가속·회전 속도는 Config에서 (balance §1)
- [ ] CameraController: 배 뒤 3인칭, 조준 시 어깨 시점
- [ ] **D-25 비교 테스트**: 같은 배 이동을 기본 모드 / `Workspace.AuthorityMode = Server`로 각각 실행 → 4인 테스트 → 결과를 D-25에 기록
  - 참고: Server 모드를 켜면 StreamingEnabled 등 엔진 설정이 함께 바뀌고, Constraint 같은 물리 무버는 다시 손봐야 할 수 있다. RemoteEvent로 처리하는 발사체는 약간의 시간 오차가 생긴다. ([공식 문서](https://create.roblox.com/docs/projects/server-authority))
- **완료 기준**: 4명이 동시에 부드럽게 항해하고 배끼리 부딪힘 · D-25 결정

#### M2. 던지기 → 피해 → 침몰 ★ 게임의 핵심

시작 전 기획서 보강: **HUD 구성** (§9)

- [ ] ThrowController: 조준 시 포물선 궤적 미리보기 + 착탄 표시, 누르는 시간 = 힘
- [ ] ThrowService: 요청 검증 (쿨다운, 공통 간격, 장착 여부, 발사 위치) → 포물선 구간별 레이캐스트로 명중 판정 (D-26)
- [ ] 날아가는 연출은 클라이언트에서 즉시 재생, 판정은 서버만
- [ ] DamageService: HP 감소 → Attribute로 복제 → HP 비율에 따라 흘수선 하강·기울기·손상 모습 → 0이면 침몰 연출 + 탈락
- [ ] 물건 효과: 뚫어뻥 감속, 변기통 화면 물 튀김
- [ ] HUD: HP바, 슬롯·쿨다운, 차징 게이지
- [ ] 아이템 스탯은 전부 `shared/Config/Items.luau`에서 읽기
- **완료 기준**: 2명이 서로 맞혀 침몰시킬 수 있음 · "맞히는 게 재밌다" · **배 크기와 사거리 확정 → balance 갱신 → 2-C 시작**

#### M3. 경기 흐름·로비·매칭

시작 전 기획서 보강: **결과 화면, 관전 UI, 잠수(AFK) 처리, 경기 중 입장 처리, 로비·매칭 흐름** (§9)

시작 전 설계 (D-53, D-57): M1~M2는 경기 Place 하나로 진행했으므로(현재 `default.project.json` 유지), M3를 시작하기 전에 로비 Place를 더한 구성을 설계한다. Place 구성과 Rojo 다중 Place 프로젝트 파일 구조, Place 간 데이터 전달(텔레포트 데이터·예약 서버), 이후 M5 저장 데이터가 Place 이동 중 어떻게 이어지는지를 다룬다. 설계 결과는 결정으로 §3에 기록한다.

- [ ] 로비·경기 Place 설계 문서화 → 결정 기록 (위 시작 전 설계)
- [ ] [사용자] 같은 경험에 로비 Place 추가·퍼블리시 → Place ID 기록. 시작 Place를 로비 Place로 지정 (Roblox 계정 작업, 현재 Place `132046617255135`는 경기 Place로 씀, D-59)
- [ ] [사용자] 비공개 서버 켜기: 경험 설정에서 비공개 서버를 켠다 (메뉴 위치는 Creator Hub에서 확인, 가격은 사용자가 정함. D-54의 "비공개 서버 주인 시작"에 필요)
- [ ] 로비 Place: 로비 섬 (스폰, 상점 지점, 경기 대기 표시판, 시작 버튼 자리) + Rojo 구성. Place ID는 `src/shared/Config/`에 둔다
- [ ] 매칭 (로비 Place): 인원 집계 → 6명 이상이면 자동 시작, 6명 미만이면 비공개 서버 주인만 시작, 최대 8명 (D-54). 주인 확인과 시작 요청 검증은 서버에서 (클라이언트가 보낸 값을 믿지 않음)
- [ ] 경기 Place 예약·텔레포트: 시작할 때 경기 Place의 새 서버를 예약하고 모인 플레이어를 텔레포트 (D-53)
- [ ] MatchService 상태 머신 (경기 Place): 대기 → 카운트다운 → 스폰 → 진행 → 종료 → 결과 → 로비 복귀
- [ ] 폭풍: 단계별 축소 (balance §5), 구역 밖 지속 피해
- [ ] 탈락 후 관전, "로비로" 버튼 (로비 Place로 텔레포트)
- [ ] 중도 퇴장, 공동 1위 처리 (GDD §4-2)
- [ ] 로비 복귀: 결과 화면 8초 후 로비 Place로 텔레포트, 경기 중 먼저 로비로 간 사람의 보상 지급 방식 (GDD §4-3)
- 테스트 (D-57): Place 간 텔레포트는 Studio 플레이테스트로 시험할 수 없다. 퍼블리시한 경험에서 확인하고, 퍼블리시와 접속은 [사용자]가 한다
- **완료 기준**: 손대지 않아도 판이 계속 반복됨 (퍼블리시한 경험에서 로비 → 경기 → 로비)

#### M4. 수리

- [ ] RepairService: 부표 반경·속도 조건 감지 → 수리 시작·종료 (수리 키 E / 수리 버튼으로 시작, 이동 입력 시 종료, D-55·D-56). 시작·종료 판정은 서버가 함
- [ ] 수리 UI: 수리 버튼 (부표 안에서만 표시), 수리 중 상태 표시 (회복 중 / 정지 중). 미니게임 없음 (D-55)
- [ ] 서버가 초당 회복을 계산 (`RepairPerSecond` × 수리 속도 업그레이드). 수리 중 이동·던지기 차단, 카메라는 자유 (D-55)
- [ ] 정박 상한, 부표 재충전, 한 번에 1척 (balance §4)
- [ ] 피격 시 약 3초 수리 정지 후 자동 재개 (`RepairHitPause`, D-55). 정지 중 다시 맞았을 때 처리는 구현하며 정하고 결정 기록에 남김
- [ ] 폭풍에 잠긴 부표 비활성화 (D-13)
- **완료 기준**: 수리가 "위험하지만 해야 하는 선택"으로 느껴짐

#### M5. 저장·경제·상점

시작 전 기획서 보강: **상점 UI 흐름, 첫 접속 튜토리얼** (§9)

- [ ] ProfileStore 받기 → `src/server/Packages/` (D-22)
- [ ] DataService: GDD §12 데이터 구조로 저장·불러오기
- [ ] 경기 보상 지급 (balance §6, 서버에서만 계산)
- [ ] ShopService + 상점 UI: 물건 구매, 로드아웃 장착, 업그레이드
- [ ] 업그레이드 적용: 경기 시작 때 서버가 레벨표 + 상한으로 배 스탯 계산
- [ ] 첫 접속 튜토리얼
- **완료 기준**: 다시 접속해도 데이터 유지 · 산 물건과 업그레이드가 다음 판에 반영됨

#### M6. 현질(수익화)

- [ ] 개발자 상품 등록: 코인 묶음 소·중·대, 물건 바로 구매 (D-17)
- [ ] 게임패스 등록: 코인 2배, 황금 변기통
- [ ] MonetizationService: ProcessReceipt를 서버에서 처리, 구매 ID 기록으로 중복 지급 방지, 데이터 반영이 끝난 뒤에만 지급 완료 응답
- [ ] 게임패스 효과 적용 (코인 2배, 황금 변기통 지급)
- **완료 기준**: Studio 테스트 구매로 전체 흐름 확인

#### M7. 다듬기·출시

시작 전 기획서 보강: **로벅스 가격, 아이콘·썸네일 콘셉트** (§9)

- [ ] 모바일 조작 다듬기 (드래그 조준, 버튼 위치), UI 크기
- [ ] 이펙트·사운드 연결, 킬 피드 ("○○님이 변기로 △△님을 격침!")
- [ ] 보안 점검: 모든 RemoteEvent 검증·빈도 제한 다시 확인
- [ ] 모바일 성능 확인 (기기 에뮬레이터)
- [ ] 아이콘·썸네일, 게임 설명, 성숙도 설문
- [ ] 친구들과 비공개 테스트 → 공개
- [ ] 분석 이벤트: 첫 판 완료, 첫 구매
- **완료 기준**: 친구 4명과 10판 연속으로 문제없이 진행됨

---

## 9. 기획서 보강 일정 (D-30)

| 언제 | GDD에 추가할 내용 | 완료 |
|---|---|---|
| 2단계 전 | 아트 방향 (레퍼런스, 색감, 크기 느낌) | [ ] **대기: 사용자 요청** (2026-12-03: "아트는 일단 기다려봐") |
| M2 전 | HUD 구성 (HP바, 슬롯·쿨다운, 차징 게이지, 착탄 표시) | [ ] |
| M3 전 | 결과 화면, 관전 UI, 잠수 플레이어 처리, 경기 중 입장 처리, **로비·매칭 흐름** (D-53, D-54: 시작 카운트다운 시간, 8명이 찼을 때, 8명보다 적을 때 스폰 지점, 텔레포트 지연·실패, 먼저 로비로 간 사람의 보상 지급) | [ ] |
| M5 전 | 상점 UI 흐름, 첫 접속 튜토리얼 | [ ] |
| M7 전 | 로벅스 가격, 아이콘·썸네일 콘셉트 | [ ] |

---

## 10. 진행 로그

최신 항목을 위에 추가한다.

- **2026-12-06** — [검증 대기] Opus 지적 3건 반영 (Sonnet 5.5): D-54·D-02 문구 수정(이전 기록 남김), D-59 추가
- **2026-12-06** — [검증 결과 — 문제 3건] (Opus): 커밋 6개 fsck 이상 없음, 사용자 원문 인용·상태 구분·수치 계산(8인 약 70, 4인 약 91, 스폰 간격 약 130, 부표 약 80) 일치. 문제: ① D-54 문구가 사용자 원문보다 좁음 ② D-02 문구에 "미니게임" 남음 ③ Place 역할 선택이 결정 기록에 없음
- **2026-12-05** — [검증 대기] 1-1 D-09~D-18 확인 반영 (Sonnet 5.5, 컴퓨터의 Claude Code): 사용자 답(2026-12-03)을 §3 출처에 원문 그대로 인용해 반영. ① 결정: D-09~D-13·D-18 확정, D-14·D-15·D-16 변경됨 → D-53·D-54·D-55, D-17은 가격 보류(상품 구성에 답이 없어 제안 유지). 새 결정 D-53·D-54·D-55 확정(사용자), D-56·D-57 제안(Opus), D-58 제안(Sonnet 5.5). D-02 비고에 "미니게임은 D-55로 대체" 표시 (확정 항목이라 결정 문구는 그대로) ② GDD §1·§3·§4·§5·§8·§10-2·§13·§14, balance §3·§4·§5·§6·§7, CLAUDE.md 프로젝트 소개("4인" → "최대 8인") 수정 ③ §8: 1-1 확인 체크, 2-A(아트 방향 대기, 맵 규격 스폰 8), 2-B(스폰 8, 로비 섬은 M3로), M3(로비 Place·매칭·경기 Place 예약·텔레포트·로비 복귀, [사용자] 항목 2개), M4(초당 회복·피격 정지), §9(아트 대기, M3 전 보강에 로비·매칭 흐름) ④ 아트 방향은 사용자 요청으로 대기 (§1·§9·§8 2-A·D-27). 커밋 6개 (결정 기록 / GDD / CLAUDE.md / balance / 작업 목록 / 이 기록). 커밋 전 `stylua --check src` 통과, selene 0 errors · 0 warnings · 0 parse errors (src 변경 없음). push는 하지 않음 (Opus 검증 뒤, D-48·D-50). **Opus가 볼 점**: ① D-54 원문은 "공개 서버는 6명 이상이면 자동 시작"인데, GDD에는 사용자 원문("그냥 6명 이상이면 자동시작")대로 서버 종류와 무관하게 적음 ② balance §6에서 4~5인 경기 평균 보상이 약 91·84로 8인(약 70)보다 높음 (×0.5가 풀리는 4인이 최고) ③ D-58의 부표 방향(스폰 8곳 사이 22.5° 어긋남)과 순위표 90/55/35/20/10/5/0/0은 Sonnet 5.5가 정한 값 ④ D-56 "이동 입력 시 수리 종료"를 D-55 "이동 불가"와 맞춰 "수리를 끝내야 이동 가능"으로 읽음 ⑤ D-56·D-57 날짜는 전달받은 내용에 없어 사용자 답과 같은 날(2026-12-03)로 적음 ⑥ M3의 [사용자] "로비 Place 추가·시작 Place 지정" 항목은 요청에 없던 것을 선행 작업으로 덧붙임. 남은 것: [Opus] 검증, push
- **2026-12-03** — [검증 대기] 1-2 push (Sonnet 5.5, 컴퓨터의 Claude Code): Opus 최종 검증 통과 뒤 `git push -u origin main`(새 브랜치 `main` → `origin/main`, `ceba680`)과 `git push origin setup-done`(새 태그, `4e1986e`) 실행, 둘 다 성공. `git ls-remote origin`: `refs/heads/main` = `ceba680`, `refs/tags/setup-done` = `4e1986e`. §8 push 항목 체크, §1 갱신. 이 기록 커밋은 `git push`로 이어서 올림 (사용자 지시). 강제 push 없음. 결정 변경 없음. 1단계 끝 — 다음은 2단계 시작 전 기획서 보강(아트 방향, §9)과 1-1의 D-09~D-18 확인
- **2026-12-03** — [검증 완료] (Opus): 1-2 최종 검증 통과. 커밋 7개 git fsck 이상 없음, 태그 setup-done = 4e1986e, HEAD와 PC 파일 일치, src·설정은 검증본에서 바뀌지 않음(rojo build·stylua·luau-lsp 통과 유지, selene 0 warnings 로컬 기록), 플레이테스트 기록과 1단계 완료 기준 충족, origin 연결·push 없음 확인. Place ID는 Studio에서 읽은 값이며 사용자 대조 전
- **2026-12-03** — [검증 대기] 1-2 사용자 Studio 항목 확인 기록 (Sonnet 5.5, 컴퓨터의 Claude Code): ① 사용자가 채팅에서 §8 1-2 "Roblox Studio — 사용자" 7개를 모두 했다고 알려 와 7개 체크 (각 항목에 `사용자 확인, 2026-12-03`) ② Place ID `132046617255135`(게임 이름 "보트 전투")를 §8에 기록 — 아래 플레이테스트 확인 줄의 placeId를 옮긴 값이며 사용자가 직접 대조한 것은 아님 ③ Studio MCP는 이 repo에 `claude mcp add --transport stdio Roblox_Studio -- "cmd.exe" "/c" "cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat"`로 등록(사용자가 준 공식 문서 명령, `MSYS_NO_PATHCONV=1`로 실행), `claude mcp list` Connected ④ `rojo serve` `localhost:34872` 응답 확인 (rojo 7.7.1) ⑤ §1 갱신. 태그 `setup-done`는 앞선 플레이테스트 커밋 `4e1986e`에 있고 옮기지 않음. push는 하지 않음 (Opus 최종 검증 뒤, D-48·D-50). 결정 변경 없음. 남은 것: [Opus] 1-2 최종 검증, push
- **2026-12-03** — [검증 대기] 1-2 플레이테스트 확인·태그 (Sonnet 5.5, 컴퓨터의 Claude Code): ① Studio MCP로 연결된 Studio("보트 전투", placeId 132046617255135)에서 플레이테스트 실행 → 출력 창에 `[BoatFight] 서버 시작 v0.0.1 (서비스 0개)`, `[BoatFight] 클라이언트 시작 v0.0.1 (플레이어 zacsded123, 컨트롤러 0개)` 확인, 두 스크립트 모두 오류·경고 없음, 확인 뒤 플레이 중지 ② 편집 모드 트리에 Rojo 동기화 결과 확인: `ReplicatedStorage.Shared.GameInfo`, `ServerScriptService.Server.Main`, `StarterPlayer.StarterPlayerScripts.Client.Main` ③ `localhost:34872` rojo serve 응답 확인 (rojo 7.7.1) ④ §8 1-2 플레이테스트 항목 체크, §1 갱신, 이 줄을 담은 커밋에 태그 `setup-done` (D-43). **참고**: 출력 창에 `[Rojo-Warn] Disconnected from an error: Couldn't connect to the Rojo server.`가 한 번 남아 있었음(플레이테스트 전 편집 모드 로그. 지금 rojo serve는 응답함 → 플러그인 재연결 필요할 수 있음). `Assistant plugin version changed` 경고와 `ContentId: rbxassetid://203785492 failed` 메시지는 Studio 자체 메시지로 BoatFight 코드와 무관. [사용자] Studio 항목 7개는 체크하지 않음(사용자가 확인). push는 하지 않음 (Opus 최종 검증 뒤, D-48·D-50). 결정 변경 없음.
- **2026-12-02** — [검증 완료] (Opus): 1-2 커밋·원격 연결·D-52 반영 통과. 커밋 4개(0fbcac7, 990301a, ce71ccf, 702cf91) git fsck 이상 없음, HEAD와 PC 파일 일치, origin = https://github.com/zacsd123/boatfight.git 확인, push 없음 확인, D-52·§0·§5·CLAUDE.md 역할·§10 순서 일치
- **2026-12-02** — [검증 대기] 1-2 커밋·원격 연결·D-52 반영 (Sonnet 5.5, 컴퓨터의 Claude Code): ① §10에 [사고·해결]·[검증 완료](Git 규칙 반영) 두 줄 추가 ② D-52(repo 수정·커밋은 컴퓨터의 Claude Code가 직접) 추가 — §3 작업 방식 표, §5, §0, CLAUDE.md 역할 ③ 커밋 3개: `990301a` 도구 버전 고정(rokit.toml), `ce71ccf` 개발 문서·작업 규칙 갱신(D-47~D-52), 이 줄을 담은 커밋 ④ `git remote add origin https://github.com/zacsd123/boatfight.git` (D-49), push는 하지 않음 ⑤ §8 1-2 해당 두 항목 체크, §1 갱신. 커밋 전 `stylua --check src` 통과·selene 0 errors · 0 warnings. 결정 1개 추가 (제안 1). 남은 것: [사용자] Studio 작업, MCP 연결 후 플레이테스트 확인·`setup-done` 태그, [Opus] 최종 검증, push
- **2026-12-01** — [사고·해결] (Sonnet 5.5, claude.ai): Git 규칙 반영본을 PC에 쓸 때 커밋 도구가 저장 지연으로 직전 편집본(49626바이트)을 올려 §10의 Opus 검증 완료 줄만 빠짐. 재시도는 자동 권한 검사에서 막혀 중단. 컴퓨터의 Claude Code가 줄을 추가해 해결
- **2026-12-01** — [검증 완료] (Opus): Git 규칙 반영 통과. D-47~D-51 상태·출처가 사용자 지시와 일치, CLAUDE.md·§6-3·§7-1·§8 1-2 일치
- **2026-12-01** — [검증 대기] Git 규칙 반영 (Sonnet 5.5): D-47~D-51 추가, §6-3·§7-1·§8 1-2·§1·CLAUDE.md 갱신. 결정 5개 추가 (확정 3 · 제안 2).
- **2026-12-01** — [사고·복구] (Sonnet 5.5, claude.ai): 검증 결과 기록 중 편집과 PC 쓰기를 동시에 실행해 PC의 docs/DEVELOPMENT.md를 예전 버전(42129바이트)으로 덮어씀 → 컴퓨터의 Claude Code가 쓴 1-2 로컬 작업 기록이 PC에서 빠짐. 복구 재시도는 자동 권한 검사에서 막혀 중단. 보존 사본으로 사용자 승인 후 복구 (45723바이트, Opus가 md5 대조로 일치 확인)
- **2026-12-01** — [검증 완료] (Opus): 1-2 로컬 작업 중간 확인 통과. git 커밋 0fbcac7(1-2: 개발 환경 파일 추가, 14개 파일)의 내용이 검증본과 일치, .vscode/extensions.json·.claude/settings.json이 검증본과 바이트 단위로 같음, rokit.toml 고정 버전(rojo 7.7.1·StyLua 2.6.0·selene 0.33.0) 확인, selene 0 errors·0 warnings 기록 확인, Rokit 설치 스크립트 거부 시 우회하지 않고 멈춘 것 확인. 미커밋: rokit.toml, docs/DEVELOPMENT.md (마지막 항목에서 커밋 예정). [Opus] 1-2 최종 검증은 아직
- **2026-12-01** — [검증 대기] 1-2 로컬 작업 나머지 (Sonnet 5.5, 컴퓨터의 Claude Code): 사용자가 Rokit 1.2.0을 직접 설치한 뒤 ① `rokit init` → `rokit.toml` 생성, `rokit trust`(세 도구만)로 신뢰 처리 후 `rokit add` ×3 → rojo 7.7.1 · StyLua 2.6.0 · selene 0.33.0 고정 ② `rojo plugin install` → `RojoManagedPlugin.rbxm` 생성 ③ `stylua --check src` 통과, **selene 결과: 0 errors · 0 warnings · 0 parse errors** (§7-1 4번) ④ `rojo serve` 실행 중 (`localhost:34872`, 터미널 탭). 남은 것: [사용자] Studio 작업 7개, MCP 연결 후 플레이테스트 확인·커밋(`rokit.toml` 미커밋 상태)·`setup-done` 태그, [Opus] 최종 검증. 결정 변경 없음 (D-19 비고대로 도구 버전은 `rokit add` 시점의 최신).
- **2026-12-01** — [검증 대기] 1-2 로컬 작업 일부 (Sonnet 5.5, 컴퓨터의 Claude Code): ① `.vscode/extensions.json`·`.claude/settings.json`을 §8 코드 블록 내용 그대로 생성 ② `git init -b main` + 첫 커밋 `0fbcac7` (`1-2: 개발 환경 파일 추가`, 14개 파일) ③ VS Code 확장 4개 설치 확인. **막힌 곳**: Rokit 설치 스크립트(`rojo-rbx/rokit` `install.ps1`, 내용을 읽어 확인한 뒤 `Invoke-Expression`으로 실행 시도)가 Claude Code 자동 권한 검사에서 거부됨 → 우회하지 않고 멈춤. 그래서 `rokit init`·`rokit add`, `rojo plugin install`, `stylua --check`·`selene src`(selene 결과 기록 포함), `rojo serve`와 그 뒤 항목은 미착수. 결정 변경 없음.
- **2026-12-01** — [검증 완료] (Opus): 노력 수준 xhigh 고정 통과. settings.json 키 3개(model, effortLevel=xhigh) 확인, §8 코드 블록과 파일 일치, D-35·D-46 기록 정확
- **2026-12-01** — [검증 대기] 노력 수준 xhigh 고정 (Sonnet 5.5): ① D-35 확정(항상 xhigh), D-46 추가 ② `.claude/settings.json`에 `effortLevel: xhigh` 추가, §8 1-2 코드 블록 동일하게 갱신 ③ `CLAUDE.md` 노력 수준 섹션·역할 줄 수정 ④ §1·§5·§6-1·§8 1-2 안내 갱신. 결정 1개 추가 (제안 1), 1개 확정.
- **2026-12-01** — [검증 완료] (Opus): 커밋 후 확인 수정 통과. PC의 DEVELOPMENT.md가 검증본과 일치. 1-2 파일 작업 끝 — 남은 것은 §8 1-2의 로컬·사용자 항목
- **2026-12-01** — [검증 대기] 1-2 커밋 후 확인 수정 (Sonnet 5.5): `.vscode/extensions.json`·`.claude/settings.json`이 PC에 없는 사실을 `docs/DEVELOPMENT.md`에 반영 ① §8 1-2 두 파일 항목을 "내용 작성·검증, PC 반영은 원격 쓰기 차단"으로 수정 ② 두 파일 생성을 Claude Code 로컬 블록의 첫 항목으로 추가 (파일 내용 포함), 세션 시작 안내를 `/model` 기준으로 수정 ③ §6-1·§1·D-44 비고·§5 갱신.
- **2026-12-01** — [검증 결과 — 커밋 후 확인] (Opus): PC의 10개 파일이 검증본과 일치, 프로젝트 사본 일치. .vscode/extensions.json·.claude/settings.json은 원격 쓰기 차단으로 PC에 없음 → 문서가 실제와 다름
- **2026-12-01** — [검증 완료] (Opus): 1-2 파일 작업 3차 검증 통과. rojo build·sourcemap (Rojo 7.6.1), stylua --check (StyLua 2.5.2), luau-lsp analyze (1.70.1, Roblox 타입 정의) 오류 0, 문서·결정 기록(D-01~D-45) 일치. selene은 1-2 로컬 작업에서 실행 필요
- **2026-12-01** — [검증 대기] 1-2 검증 2차 수정 (Sonnet 5.5): ① §3에 D-45 추가, `[Opus]` 체크박스 규칙을 `CLAUDE.md`(작업을 끝낼 때)·§0·§7-1에 반영 ② D-40 비고에 이전 내용 기록 ③ §8 1-2 selene 항목에 결과 기록 위치(§10, §7-1) 명시. 결정 1개 추가 (제안 1).
- **2026-12-01** — [검증 결과 2차 — 문제 3건] (Opus): ① [Opus] 체크박스 규칙이 새 흐름과 불일치 ② D-40 변경 이력 누락 ③ selene 결과 기록 위치 누락
- **2026-12-01** — [검증 대기] 1-2 검증 1차 수정 (Sonnet 5.5): ① `docs/DEVELOPMENT.md` §3에 D-41~D-44 추가, D-37·D-39 비고 보강, §6-3에 D-43 반영 ② §0·§7-1 검증 절차 수정 (luau-lsp 사용, selene은 컴퓨터의 Claude Code가 실행해 결과를 §10에 기록, Opus는 결과만 전달) ③ `.claude/settings.json` 신규 (D-44), §6-1·§8 1-2·`CLAUDE.md` 갱신. 결정 4개 추가 (제안 4).
- **2026-12-01** — [검증 결과 — 문제 3건] (Opus): ① 결정 기록 누락(D-41~D-43, D-37·D-39 비고) ② §7-1이 실제 검증 방법과 다름(selene 불가, luau-lsp 사용) ③ 로컬 세션 모델 고정 없음. 통과: rojo build·sourcemap (Rojo 7.6.1), stylua --check (StyLua 2.5.2), luau-lsp analyze (1.70.1, Roblox 타입 정의) 오류 0. selene은 로컬 실행 필요
- **2026-12-01** — [검증 대기] 1-2 파일 작업 (Sonnet 5.5): 신규 `default.project.json`, `src/server/Main.server.luau`, `src/client/Main.client.luau`, `src/shared/GameInfo.luau`, `stylua.toml`, `selene.toml`, `.gitattributes`, `.gitignore`, `.vscode/extensions.json`, `CLAUDE.md`. 수정 `docs/DEVELOPMENT.md` (§0 작업·검증 흐름, §1, §2, §3 작업 방식 D-34~D-40과 D-19 비고, §5, §6-1, §7-1, §8 1-2). 결정 7개 추가 (확정 1 · 보류 1 · 제안 5).
- **2026-12-01** — repo 위치 변경: `C:\project\roblox_studio\boatfight-repo`
- **2026-12-01** — 개발 문서 작성. 대화 중 나온 결정을 §3에 정리 (확정 9 · 제안 23 · 보류 1).
- **2026-12-01** — 1-1 결정 확정 (추천안 채택). GDD v0.1, balance v0.1 작성.
- **2026-11-15** — 개발 계획 수립. repo 폴더 생성 (비어 있음).

---

## 11. 참고 링크

- Rojo 문서: https://rojo.space/docs/v7/
- Rokit: https://github.com/rojo-rbx/rokit
- Roblox 외부 도구 안내 (Rojo·Rokit·Wally): https://create.roblox.com/docs/projects/external-tools
- Studio Script Sync: https://create.roblox.com/docs/scripting/sync
- Studio MCP 서버: https://create.roblox.com/docs/studio/mcp
- Server Authority: https://create.roblox.com/docs/projects/server-authority
- ProfileStore: https://madstudioroblox.github.io/ProfileStore/
