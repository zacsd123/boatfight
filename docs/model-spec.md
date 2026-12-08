# BoatFight 모델 규격 v0.1

> 상태: 2-A 규격. 배·물건은 2026-12-08 작성 (D-63~D-66, 모두 `제안`). 아레나(맵)는 §5에서 이어서 쓴다.
> 아트 방향은 [GDD.md](GDD.md) §16 (D-60~D-62). 결정의 출처와 상태는 [DEVELOPMENT.md](DEVELOPMENT.md) §3 참고.
> **숫자를 새로 정하지 않는다.** 크기·판정·시간은 [balance.md](balance.md)를 가리킨다. 이 문서가 새로 정한 값(그레이박스 크기와 위치 등)은 `[테스트]`로 표시하고 결정 기록 (D-66)에 남겼다. 확정된 수치는 `src/shared/Config/`로 옮겨 그쪽을 기준으로 삼는다.
> 이 규격으로 2-B 그레이박스(Studio 기본 파트)를 만들고, 2-C 최종 에셋을 같은 구조로 교체한다 (D-08). **이름·구조·Attachment·속성이 같으면 코드는 그레이박스든 최종이든 그대로 동작해야 한다.** 코드는 모델 안의 파트를 이름으로 찾으므로 이름을 바꾸지 않는다.

---

## 1. 공통 규칙

### 1-1. 단위·방향

- 단위는 스터드(stud). 모델은 1:1 크기로 만들고, 실행 중에 코드로 Size를 바꾸지 않는다. Blender에서 내보낼 때는 Apply Transforms (D-28).
- Y가 위. **앞 = -Z** (Roblox의 `LookVector`), 오른쪽 = +X. 배와 물건 모두 같다.
- 높이 기준(해수면 Y)은 §5에서 정한다. 이 장의 위치 값은 모두 **모델 안쪽의 상대 좌표**다.

### 1-2. 이름

- Model·파트 이름은 PascalCase. 물건 Model 이름은 balance §2의 ID와 같다: `Crate`, `Chair`, `Rock`, `Plunger`, `Toilet`, `GoldenToilet` (M2의 `Config/Items` 키와 같아야 함).
- 배 Model 이름은 배 종류 ID (처음에는 `Default`. 스킨은 같은 구조로 추가, 2-C P1). M1에서 `Config/Boats`를 만들 때 맞춘다.
- 파트 이름은 아래 표에 적힌 그대로 쓴다 (`Hull`, `Visual`, `Hitbox`, `DamageStates`, `ThrowOrigin`, `StandPoint`, `WaterLine`, `Body`, `Grip`).

### 1-3. 속성 표기

표의 약어: **Anch** = Anchored, **Coll** = CanCollide, **Touch** = CanTouch, **Query** = CanQuery (레이캐스트에 잡히는지), **Mass0** = Massless, **CF** = CollisionFidelity.

### 1-4. 붙이는 방법

- 배의 파트는 모두 **`WeldConstraint`로 `Hull`에 붙인다** (`Part0 = Hull`). 물건의 파트는 `Body`에 붙인다. 이전 방식의 `Weld`·`Motor6D`는 쓰지 않는다.
- Attachment는 `Hull`(배) 또는 `Body`(물건)의 자식이다. 방향은 기본값(회전 없음)이고, `Visible`은 끈다 (디버깅할 때만 켬).

---

## 2. Studio 안의 위치 (D-20, D-65)

Rojo는 코드만 관리한다 (D-20). `default.project.json`이 관리하는 곳은 `ReplicatedStorage.Shared`, `ServerScriptService.Server`, `StarterPlayerScripts.Client` 세 곳뿐이므로, 아래 모델 폴더는 Rojo 밖이고 Studio의 place 파일에서 관리한다.

```
ServerStorage
└─ Assets
   └─ Boats
      └─ Default            Boat 템플릿 (§3). 배 종류 하나 = Model 하나
ReplicatedStorage
├─ Shared                   ← Rojo가 관리하는 코드 (src/shared). 모델을 여기에 두지 않는다
└─ Assets
   └─ Throwables
      ├─ Crate · Chair · Rock · Plunger · Toilet · GoldenToilet     (§4)
Workspace
├─ Arena                    맵 (§5): Sea, Spawns, Buoys, Covers
└─ Boats                    실행 중에 서버가 템플릿을 복제해 넣는 곳 (Studio에서는 빈 폴더)
```

- **배 템플릿은 `ServerStorage`**: 복제는 서버만 한다. 클라이언트는 `Workspace.Boats` 안의 복제본을 복제(replicate)로 받는다.
- **물건 템플릿은 `ReplicatedStorage`**: 날아가는 연출은 클라이언트가 즉시 재생하므로 (D-26) 클라이언트가 직접 복제해 쓴다. 서버는 물건 모델 없이 포물선 계산만 한다.
- `Shared` 폴더는 Rojo가 지우는 대상이다. 모델을 `Shared` 안에 넣지 않는다. 2-B 시작할 때 `rojo serve`로 연결해 `Assets`가 그대로 남는지 한 번 확인한다.
- 로비 Place(M3)의 미리보기·상점 UI가 쓸 모델 위치는 그때 정한다. 이 문서는 경기 Place만 다룬다 (D-57, D-59).

---

## 3. Boat

### 3-1. 구조

```
Boat (Model, PrimaryPart = Hull)
├─ Hull              충돌용. 배의 유일한 질량. 모든 파트가 여기에 붙음
│  ├─ ThrowOrigin    Attachment: 물건이 날아가기 시작하는 위치
│  ├─ StandPoint     Attachment: 캐릭터가 서는 위치
│  └─ WaterLine      Attachment: 흘수선 (부력 기준)
├─ Visual/           Folder: 보이는 장식 메시 (돛·깃발·밧줄 …). 일부에 Attribute PlayerColor (§3-7)
├─ Hitbox            투명 Part: 피격 판정 전용
└─ DamageStates/     Folder: 내구도 단계별 모습 3단계 (GDD §6)
   ├─ Intact         100~67%: 멀쩡함
   ├─ Cracked        66~34%: 금 간 판자 + 약간 가라앉음
   └─ Wrecked        33~1%: 구멍 + 기울어짐 + 연기
```

0%는 단계가 아니라 침몰 연출이다 (M2의 DamageService가 코드로 처리).

### 3-2. 파트별 속성

| 파트 | 클래스 (최종 / 그레이박스) | Anch | Coll | Touch | Query | Mass0 | CF | Transparency | 비고 |
|---|---|---|---|---|---|---|---|---|---|
| `Hull` | MeshPart / Part | false | true | false | true | false | Box (모양이 많이 다르면 Hull) | 최종 1 / 그레이박스 0 | PrimaryPart. 이동·부력 물리 (D-24)가 붙는 파트. 최종은 보이지 않는 충돌용 단순 메시, 그레이박스는 눈에 보이는 직육면체 |
| `Visual` 안의 파트 | MeshPart / 없음 | false | false | false | false | true | Box | 0 | 손그림 텍스처 (SurfaceAppearance). 질량·충돌·판정에 관여하지 않음 |
| `Hitbox` | Part / Part | false | false | false | true | true | (Part는 해당 없음) | 1 | 투척 판정이 닿는 유일한 파트 (GDD §7). `Hull`과 같은 폭·길이를 덮고, 위로는 서 있는 캐릭터까지 감쌈. 돛 같은 장식 높이는 넣지 않음 |
| `DamageStates` 안의 파트 | MeshPart / Part | false | false | false | false | true | Box | 1 (숨김) | 단계에서만 보이는 겹침 파트와 연기 (`ParticleEmitter`는 `Enabled` 끔으로 시작) |

- `Hull`이 배의 유일한 질량이다. 나머지는 모두 Massless라 무게중심이 `Hull`에서 벗어나지 않는다.
- 투척 판정은 M2에서 "다른 배의 `Hitbox`만" 대상으로 걸러서 한다 (Include 필터나 CollisionGroup, M2에서 정함). 그래서 `Hull`의 `Query`가 켜져 있어도 상관없다.
- 단계를 바꾸는 방법(숨김 해제 vs 폴더 이동)은 M2에서 정한다. 위 속성은 어느 쪽도 가능하게 맞춰 두었다.

### 3-3. Attachment 3개

모두 `Hull`의 자식이고, 위치는 `Hull` 중심 기준이다.

| 이름 | 역할 | 최종 에셋의 위치 | 그레이박스 위치 `[테스트]` |
|---|---|---|---|
| `ThrowOrigin` | 던진 물건이 시작되는 지점. 서버가 던지기 요청의 발사 위치를 검증하는 기준 (§6-2) | 서 있는 캐릭터의 손 높이, `StandPoint`보다 약간 앞 | (0, 5, 1) |
| `StandPoint` | 캐릭터가 서는 갑판 위 지점. 발이 닿는 높이다 (HumanoidRootPart 위치는 M1에서 계산) | 갑판 위 | (0, 1.5, 2) |
| `WaterLine` | 흘수선 높이의 배 가운데. 부력의 목표 높이: AlignPosition이 이 Attachment의 Y를 해수면에 맞춘다 (D-24). 가라앉는 연출은 목표 Y를 낮춰서 한다 | 흘수선 높이 | (0, -0.5, 0) |

### 3-4. pivot

- `Hull.PivotOffset`은 **`WaterLine`과 같은 지점** (`CFrame.new(WaterLine.Position)`)으로 둔다. Model의 pivot은 PrimaryPart의 pivot을 따르므로, `boat:PivotTo(CFrame)`의 위치가 곧 **흘수선 가운데**가 된다. 스폰 때 해수면 높이에 놓으면 배가 바로 떠 있는 높이가 된다.
- 최종 에셋에서는 Blender의 원점을 이 지점(흘수선 높이, 배 가운데)에 둔다 (D-28 체크: pivot 위치).
- 앞은 -Z. `CFrame.lookAt(위치, 바라볼 곳)`으로 놓으면 배의 앞이 그쪽을 본다.

### 3-5. DamageStates

| 단계 | 폴더 | HP 비율 (GDD §6) | 안에 들어가는 것 |
|---|---|---|---|
| 1 | `Intact` | 100~67% | 없음 (기본 모습이 그대로 보임). 폴더는 비워 둔다 |
| 2 | `Cracked` | 66~34% | 금 간 판자 겹침 파트. 약간 가라앉는 것은 코드 (WaterLine 목표 Y) |
| 3 | `Wrecked` | 33~1% | 구멍·연기. 기울어짐은 코드 |

- **한 번에 한 단계의 폴더만 보인다.** 3단계 모습은 2단계의 금도 포함해서 그려 둔다 (코드가 단계 사이를 쌓지 않아도 됨).
- 단계 경계값(67%·34%를 어느 쪽에 넣는지), 가라앉는 깊이, 기울기 각도는 M2에서 정해 `Config`에 둔다. 모델에는 넣지 않는다.
- HP 비율은 서버가 계산해 Attribute로 복제하고 (M2), 클라이언트가 단계를 보여준다.

### 3-6. 크기

- **배 길이는 balance §1** (지금 약 16 스터드 `[테스트]`, M2에서 확정). `Hull`과 `Hitbox`의 길이(Z)가 이 값이다.
- 폭과 높이는 이 문서가 정하지 않는다. 최종 에셋은 M2에서 배 길이가 확정된 뒤 2-C에서 정하고, 정해지면 balance §1에 길이·폭·높이로 옮긴다.
- 그레이박스에 쓸 임시 폭·높이는 §3-8 (D-66).
- 배는 작은 1인용 보트의 느낌이다 (D-62). 물건은 이보다 과장되어 보인다 (§4-3).

### 3-7. 플레이어 색 (D-61, D-64)

배는 플레이어마다 다른 8가지 색이다. 손그림 텍스처가 있는 배에 색을 입히는 방법은 다음과 같다.

- 배를 **고정색 파트**(선체 나무, 밧줄, 닻 등 손그림 그대로)와 **플레이어색 파트**(돛·깃발·선체 띠 등 멀리서도 색이 보이는 넓은 면)로 나눈다. 플레이어색 파트는 `Visual` 안의 별도 MeshPart로 만들고 Attribute **`PlayerColor` = true**를 단다.
- 플레이어색 파트의 `ColorMap`은 **흰색에 가까운 회색조**로 그린다. `SurfaceAppearance.Color`가 곱하기로 적용되므로, 밝은 회색조일수록 색이 잘 먹는다 ([공식 문서](https://create.roblox.com/docs/art/modeling/surface-appearance)). 어두운 그림은 어두운 색이 된다.
- 서버가 배를 복제한 직후, 플레이어 슬롯(1~8)의 색을 `PlayerColor` 파트마다 적용한다: **`SurfaceAppearance` 자식이 있으면 그 `Color`**, 없으면 **파트의 `Color`**. 배마다 `SurfaceAppearance` 인스턴스는 따로지만 `ColorMap` 이미지는 8척이 같이 쓰므로 텍스처 메모리는 늘지 않는다.
- 그레이박스에는 텍스처가 없으므로 `Hull`에 `PlayerColor`를 달아 파트 `Color`로 똑같이 처리한다. 코드는 그레이박스와 최종 에셋을 구분하지 않는다.
- 8색의 최종 값과 어느 슬롯을 누구에게 주는지는 2-C·M3 전에 정한다 (D-61: 색값은 아직 정하지 않음). 그레이박스용 임시 8색은 §3-8.

### 3-8. 그레이박스 Boat (2-B용, 직육면체) — D-66, 모든 값 `[테스트]`

길이 16은 balance §1이고, 폭과 높이는 이 문서가 임시로 정했다. M2에서 배 크기를 확정하면 balance §1에 옮기고 이 표를 맞춘다. 길이(Z)가 바뀌면 `Hull`·`Hitbox`의 길이만 고치면 된다 (Attachment 위치는 배 가운데 기준이라 그대로).

| 파트 | 클래스 | Size (X × Y × Z) | `Hull` 중심 기준 위치 | 색 | 비고 |
|---|---|---|---|---|---|
| `Hull` | Part (Block) | 6 × 3 × 16 | 기준 | 플레이어 색 | Attribute `PlayerColor` = true. Transparency 0. `PivotOffset` = `CFrame.new(0, -0.5, 0)`. 바닥 -1.5, 갑판 +1.5, 앞 끝 -8, 뒤 끝 +8 |
| `Hitbox` | Part (Block) | 6 × 8.5 × 16 | (0, 2.75, 0) | — | Transparency 1. 높이 -1.5 ~ +7.0 (바닥부터 갑판 1.5 + 캐릭터 키 약 5 + 여유) |
| `Visual` | Folder | — | — | — | 비워 둔다 |
| `DamageStates/Intact` | Folder | — | — | — | 비워 둔다 |
| `DamageStates/Cracked/Crack` | Part | 2 × 0.2 × 5 | (0, 1.6, -3) | 노랑 (255, 220, 50) | Transparency 1로 시작 (단계 확인용 표시) |
| `DamageStates/Wrecked/Hole` | Part | 3 × 0.2 × 5 | (0, 1.6, -3) | 빨강 (200, 40, 40) | Transparency 1로 시작 (단계 확인용 표시) |

Attachment 위치는 §3-3의 그레이박스 열. 흘수선은 바닥에서 1 위 (흘수 1), 갑판은 흘수선에서 2 위다.

**임시 플레이어 색 8가지** (슬롯 1~8). 바다(밝은 청록)·폭풍(어두운 회색·보라)과 구분되도록 청록 계열을 뺐다. 빨강·연두처럼 색약에서 헷갈릴 수 있는 쌍은 2-C 최종 색을 정할 때 다시 본다.

| 슬롯 | 이름 | RGB |
|---|---|---|
| 1 | 빨강 | (220, 60, 60) |
| 2 | 주황 | (240, 140, 40) |
| 3 | 노랑 | (245, 215, 60) |
| 4 | 연두 | (140, 205, 70) |
| 5 | 분홍 | (240, 120, 175) |
| 6 | 보라 | (150, 95, 210) |
| 7 | 파랑 | (60, 100, 220) |
| 8 | 흰색 | (240, 240, 240) |

코드에서는 이 값을 `src/shared/Config/`에 둔다 (M1에서 만듦, §6-2).

---

## 4. Throwable (던지는 물건)

### 4-1. 구조

```
<ItemId> (Model, PrimaryPart = Body)        예: Crate, Toilet
└─ Body              보이는 물건. pivot = 무게중심
   └─ Grip           Attachment: 손에 쥐는 위치
```

`Body` 하나가 전부다. 효과(뚫어뻥의 꽂힘, 변기통의 물 튀김, 황금 변기통의 금빛 물보라)는 모델이 아니라 코드와 이펙트다 (M2, 2-C).

### 4-2. 속성

| 파트 | 클래스 (최종 / 그레이박스) | Anch | Coll | Touch | Query | Mass0 | CF | Transparency |
|---|---|---|---|---|---|---|---|---|
| `Body` | MeshPart / Part | true | false | false | false | true | Box | 0 |

- **물리 시뮬레이션을 하지 않는다.** 서버는 포물선을 계산해 판정만 하고, 클라이언트는 `Body`를 코드로(CFrame) 움직여 보여준다 (D-26). 그래서 고정(Anchored)이고 충돌·판정에 잡히지 않는다. M2에서 연출 방식이 바뀌면 이 표를 같이 고친다.
- `Grip`은 `Body`의 자식. 차징 중에 `Grip`을 손 위치에 맞춰 들고 있는 모습을 보여준다 (M2).

### 4-3. pivot·방향

- `Body.PivotOffset`을 **무게중심**에 둔다. 그래서 `PivotTo`로 놓고 돌리면 무게중심을 축으로 돈다 (의자가 빙글빙글 도는 연출 등).
- 앞은 -Z. 앞이 있는 물건은 앞을 -Z로 만든다 (뚫어뻥은 고무컵 쪽이 -Z). 던질 때 이 앞이 날아가는 방향을 향한다.

### 4-4. 크기 등급 S / M / L과 외형 (D-62, D-63)

판정 반경은 balance §2의 값을 그대로 쓴다 (S = 1.5 / M = 2.5 / L = 3.5 스터드 `[테스트]`). **외형은 D-62대로 실제보다 크게 만들되, 가장 긴 변이 판정 지름(= 2 × 판정 반경) 이하**여야 한다. 판정은 외형과 상관없이 balance 값 그대로다. 외형을 키우려고 판정을 바꾸지 않는다.

| ID | 이름 | 등급 | 판정 반경 (balance §2) | 외형 가장 긴 변 상한 (= 지름) |
|---|---|---|---|---|
| `Crate` | 나무 상자 | M | 2.5 | 5 |
| `Chair` | 의자 | M | 2.5 | 5 |
| `Rock` | 돌덩이 | S | 1.5 | 3 |
| `Plunger` | 뚫어뻥 | S | 1.5 | 3 |
| `Toilet` | 변기통 | L | 3.5 | 7 |
| `GoldenToilet` | 황금 변기통 | L | 3.5 | 7 |

- 상한은 판정 반경에서 계산한 값이다. M2에서 판정 반경이 바뀌면 이 열도 다시 계산한다.
- 외형이 판정 안에 들어가므로 "스친 것 같은데 빗나감"은 줄고, 판정이 외형보다 넓은 쪽(맞은 것처럼 느껴지지 않는데 명중)은 허용한다.
- 최종 외형을 정확히 얼마나 키울지는 2-C에서 정한다. 같은 등급이면 판정이 같으므로 비슷한 크기로 맞춘다.

### 4-5. 그레이박스 Throwable (2-B용, 색 블록) — D-66, 모든 값 `[테스트]`

물건은 모두 `Body` 하나의 `Part`(Block)다. 크기는 외형 상한의 약 60%라서, 최종 외형에서 키울 여유가 남는다.

| ID | 등급 | Body Size (X × Y × Z) | 가장 긴 변 / 상한 | 색 | `Grip` 위치 |
|---|---|---|---|---|---|
| `Crate` | M | 3 × 3 × 3 | 3 / 5 | 진갈색 (140, 90, 50) | (0, 0, 0) |
| `Chair` | M | 2.5 × 4 × 2.5 | 4 / 5 | 연갈색 (210, 170, 110) | (0, 0, 0) |
| `Rock` | S | 2 × 2 × 2 | 2 / 3 | 회색 (120, 120, 125) | (0, 0, 0) |
| `Plunger` | S | 1 × 1 × 3 | 3 / 3 | 빨강 (210, 50, 50) | (0, 0, 0) |
| `Toilet` | L | 4 × 4 × 4 | 4 / 7 | 흰색 (240, 240, 240) | (0, 0, 0) |
| `GoldenToilet` | L | 4 × 4 × 4 | 4 / 7 | 금색 (255, 200, 40) | (0, 0, 0) |

- `Body`의 `PivotOffset`은 그레이박스에서는 기본값 (블록 중심이 무게중심).
- `Plunger`는 길쭉한 모양이라 앞(-Z)이 어느 쪽인지 눈으로 보인다.

---

## 5. 아레나 (맵) 규격

작성 예정 — [DEVELOPMENT.md](DEVELOPMENT.md) §8 2-A의 "맵 규격" 항목에서 채운다.

---

## 6. 아직 정하지 않은 것

| 항목 | 언제 | 비고 |
|---|---|---|
| 배 폭·높이의 최종값, balance §1에 길이·폭·높이로 옮기기 | M2 (배 크기 확정) → 2-C | 그레이박스 값은 §3-8 |
| 플레이어 8색 최종값, 슬롯을 누구에게 주는지 | 2-C (색값), M3 전 (배정) | D-61. 그레이박스 임시 8색은 §3-8 |
| 물건 외형을 판정 지름까지 어디까지 키울지 | 2-C | D-62·D-63. 판정 반경이 M2에서 바뀌면 상한도 따라 바뀜 |
| 투척 판정이 `Hitbox`만 거르는 방법 (필터 / CollisionGroup) | M2 | §3-2 |
| 손상 단계 전환 방식 (숨김 해제 / 폴더 이동), 경계값, 가라앉는 깊이·기울기 | M2 | §3-5. `Config`로 |
| 로비 Place의 배·물건 미리보기 모델 위치 | M3·M5 | §2 |
