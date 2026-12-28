# 손잡고 앱을 함께 만들어요

손잡고 팔레트는 자주 쓰는 문구와 기능을 한곳에 모아 두는 창입니다. 첫 공개 범위는 macOS 앱의 **공통 디자인과 팔레트**입니다. 손잡고 어디에서든 느낀 불편이나 새로운 아이디어를 이곳에 남길 수 있습니다.

[의견 남기기](https://github.com/paradigmdragon/sonjapgo-app/issues/new?template=01-idea.yml) · [오류 알리기](https://github.com/paradigmdragon/sonjapgo-app/issues/new?template=02-bug.yml) · [개발 제안하기](https://github.com/paradigmdragon/sonjapgo-app/issues/new?template=03-development.yml) · [함께 논의 중인 일](https://github.com/paradigmdragon/sonjapgo-app/issues)

## 휴대폰으로도 참여할 수 있어요

팔레트에 **저장 · 명령 · 실행** 세 칸이 있습니다. 공방 모임 안내 문구를 다시 찾고 싶은데 어느 칸을 먼저 눌러 보시겠어요? 이름이 헷갈린다면 어떤 표현이 더 자연스러운지 [첫 의견 글에 한 줄을 남겨주세요](https://github.com/paradigmdragon/sonjapgo-app/issues/1).

GitHub에 로그인하면 공개 이슈에 글이나 댓글을 남길 수 있습니다. GitHub 계정이 없다면 [손잡고 피드백](https://sonjapgo.com/dashboard/feedback)에서 손잡고 계정으로 의견을 전해 주세요. 한 곳에만 남겨도 됩니다. 공개 글에서 개인정보와 실제 업무 내용은 지워주세요.

## Mac에서 직접 써보기

macOS 13 이상과 Xcode 26의 macOS SDK가 필요합니다. 터미널에서 아래 명령을 실행하세요.

```sh
git clone https://github.com/paradigmdragon/sonjapgo-app.git
cd sonjapgo-app
swift run PaletteDemo
```

1. **저장**에서 `공방`을 검색합니다. 모임 안내와 준비물이 나옵니다.
2. **공방 준비물**을 고르고 검색어를 지워 보세요. 같은 항목에 선택 표시가 남아야 합니다.
3. 다시 `공방`을 검색하고 **명령**으로 바꾸면 초대장 쓰기가 나옵니다. **실행**으로 바꾸면 결과가 비어 있어야 합니다.
4. **사용 예시 보기**는 창 안에 예문만 보여줍니다. 프로그램을 닫으면 체험이 끝납니다.

가상 자료로 동작합니다. 손잡고 로그인, 실제 클립보드, 서버 접속, 명령 실행, 앱 설치 권한이 필요하지 않습니다.

## 첫 디자인·개발 과제

[색상에만 기대지 않고 선택한 항목을 구별해 봐요](https://github.com/paradigmdragon/sonjapgo-app/issues/2). 손으로 그린 제안이나 예제를 직접 써 본 후기도 환영합니다.

## 어떤 코드를 바꿀 수 있나요?

| 구성 | 하는 일 | 처음 시도할 일 |
| --- | --- | --- |
| [SonjapgoDesign](Sources/SonjapgoDesign/DesktopGlass.swift) | 공통 색상과 창 배경, 투명도 설정 | 투명도 줄이기에서 테두리와 글자 구분 확인 |
| [SonjapgoPalette](Sources/SonjapgoPalette) | 카드, 선택 표시, 검색과 목록 | 한글을 검색한 뒤 항목 선택이 유지되는지 확인 |
| [PaletteDemo](Sources/PaletteDemo/main.swift) | 가상 자료로 두 모듈을 연결 | 긴 한글 예시를 추가해 잘리는 위치 기록 |
| [테스트](Tests/SonjapgoPaletteTests) | 선택 유지, 빈 결과, 비활성 항목, 표시 개수 | 같은 제목과 서로 다른 ID로 검사 추가 |

변경 전후에 `swift build`와 `swift test`를 실행합니다. 포크부터 변경 제안까지는 [참여 방법](CONTRIBUTING.md)을 참고하세요. [자동 검사](https://github.com/paradigmdragon/sonjapgo-app/actions/workflows/swift.yml)에서 빌드와 테스트 결과를 확인할 수 있습니다.

## 어떤 도움이 있었는지 남겨요

불편을 처음 알아본 사람, 해결 방법을 그린 사람, 코드를 고친 사람과 다시 써본 사람이 다를 수 있습니다. 관련 이슈와 변경 제안에 각자의 기여를 동의한 범위에서 연결합니다. 품앗이로 함께 만든 분께는 손잡고 대표가 어떤 도움으로 무엇이 달라졌는지 직접 적어 정표를 발행합니다.

이 저장소에서 검토한 변경은 손잡고 앱에 적용할지 따로 확인합니다. 제품 배포와 사용자 데이터는 다루지 않습니다. 별도의 재배포·상업 이용 라이선스는 아직 지정하지 않았습니다.
