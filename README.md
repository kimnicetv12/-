# Stairwell (가제)

어두운 아파트 계단을 끝없이 내려가는 1인칭 공포 게임입니다. 가진 건 휴대폰 라이트 하나뿐입니다.
기획은 [`docs/DESIGN.md`](docs/DESIGN.md)에 있습니다.

## Studio에서 열기

1. 이 저장소에서 **`Stairwell.rbxlx`** 를 받습니다.
2. Roblox Studio → **File → Open from File...** 로 엽니다.
3. **▶ Play** (`F5`) 를 누릅니다.

계단은 게임이 시작될 때 스크립트가 만들기 때문에, 편집 화면에서는 비어 보이는 게 정상입니다.

## 조작

| | PC | 휴대폰 |
| --- | --- | --- |
| 휴대폰 들기 / 내리기 | `F` | 화면 오른쪽 아래의 휴대폰 탭 / 휴대폰 화면 아래 막대 탭 |
| 라이트 켜기 / 끄기 | `R` 또는 클릭 | 휴대폰 화면의 동그란 버튼 탭 |

## 지금 단계 (1단계)

- 끝없이 이어지는 계단. 4층부터 1층까지는 창문으로 달빛이 들어오고, B1부터는 완전히 어둡습니다.
- 1인칭 시점, 오른손에 든 휴대폰, 화면과 라이트.
- 아직 없는 것: 배터리 소모, 넘어짐, 체력, 센서등, 기록 (2단계부터).

## 숫자 바꾸기

모든 숫자는 `ReplicatedStorage › Shared › Config` 한 파일에 있습니다.
걷는 속도, 층 높이, 라이트 밝기와 범위, 휴대폰이 화면에 보이는 위치가 여기 있습니다.

## 개발자용

```sh
cargo build --release --manifest-path tools/luaurun/Cargo.toml
R=tools/luaurun/target/release/luaurun
$R src/shared/*.luau src/server/*.luau src/client/*.luau   # 문법 검사
$R --run tests/run.luau                                    # 규칙 테스트
rojo build default.project.json -o Stairwell.rbxlx         # 플레이스 파일 만들기
```

작업 규칙은 [`CLAUDE.md`](CLAUDE.md)에 있습니다.
