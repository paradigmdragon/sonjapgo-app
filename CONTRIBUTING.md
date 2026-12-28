# 손잡고 앱 참여 방법

## 경험을 들려주실 분

[현재 논의](https://github.com/paradigmdragon/sonjapgo-app/issues)를 보고 같은 이야기가 있으면 댓글로 이어주세요. 처음 꺼내는 이야기라면 [건의·오류·개발 제안](https://github.com/paradigmdragon/sonjapgo-app/issues/new/choose) 중 하나를 고릅니다. 앱에서 하고 싶었던 일과 막힌 순간만 적어도 됩니다. 손으로 그린 화면, 문구 제안, 바뀐 화면을 다시 써본 후기도 환영합니다.

공개 글에는 연락처, 회원 식별자, 실제 클립보드 내용, 내부 문서, 인증 정보가 나오지 않게 해주세요. 화면을 공유할 때는 가상 예제로 재현해 주세요. 보안 문제가 의심되면 공개 이슈에 재현 자료를 올리지 말고 [손잡고 피드백](https://sonjapgo.com/dashboard/feedback)으로 비공개 전달 방법을 먼저 요청해 주세요.

## 코드나 문서를 고칠 분

1. 이 저장소를 GitHub에서 **Fork** 합니다. 같이 진행할 일이 있으면 이슈에 맡고 싶은 부분을 남겨 주세요.
2. 아래의 `YOUR-ACCOUNT`를 내 GitHub 계정으로 바꾸고 터미널에서 실행합니다.

```sh
git clone https://github.com/YOUR-ACCOUNT/sonjapgo-app.git
cd sonjapgo-app
git switch -c palette/selection
swift build
swift test
swift run PaletteDemo
```

3. 한 번에 한 가지 불편을 다룹니다. 창을 닫은 뒤 수정하고 다시 검사하세요. 문서만 고쳤다면 링크와 문구 확인으로 충분합니다.
4. 아래는 선택 규칙과 테스트를 수정한 예입니다. 실제로 고친 파일만 선택해 올립니다.

```sh
swift test
git add Sources/SonjapgoPalette/PaletteSelection.swift Tests/SonjapgoPaletteTests/PaletteSelectionTests.swift
git diff --cached
git commit -m "검색 뒤 같은 항목을 계속 선택하도록 수정"
git push -u origin palette/selection
```

5. 내 포크에서 원본 `paradigmdragon/sonjapgo-app`의 `main`으로 Pull Request를 엽니다. 관련 이슈는 `Refs #번호`로 연결합니다. 제안, 재현, 디자인, 구현, 검토에 도움을 받은 경우 당사자가 허락한 표기와 공개 링크만 남겨주세요.

## 함께 확인할 기준

- **공통 디자인**을 바꾸면 기본 상태와 macOS의 투명도 줄이기를 비교해 주세요. 창 너비를 바꿔도 글씨와 선택 표시가 구별되는지 확인합니다.
- **팔레트**를 바꾸면 한글 검색과 지우기, 같은 항목 선택 유지, 검색 결과가 없을 때와 비활성 항목을 살펴봅니다. 손으로 확인한 항목과 자동 테스트 결과를 구분해 주세요.
- 실제 계정·파일·클립보드·네트워크 없이 예제를 유지합니다. 새 외부 의존성이나 권한이 필요하다면 구현에 앞서 사용 이유를 제안해 주세요.
- 본인이 공유할 수 있는 코드와 자료만 올려주세요. 제품 적용이나 별도 이용 조건에 협의가 필요한 자료는 먼저 알려주세요.

검토할 때는 처음 제안한 분이 같은 상황을 다시 확인할 수 있도록 변경 전후와 남은 문제를 함께 적습니다. 공개 저장소에 병합한 결과와 실제 앱 배포 여부를 구별해 주세요.
