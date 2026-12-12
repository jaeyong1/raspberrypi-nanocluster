# 테마 미리보기 및 변경 가이드

## 1. 테마를 먼저 확인할 수 있나?

가능하다. GitHub에 push하기 전에 로컬에서 같은 문서 콘텐츠를 여러 테마로
렌더링해서 확인할 수 있다.

공식 미리보기 참고: - Material for MkDocs:
https://squidfunk.github.io/mkdocs-material/ - MkDocs 테마 선택 가이드:
https://www.mkdocs.org/user-guide/choosing-your-theme/ - MkDocs 테마
커스터마이징: https://www.mkdocs.org/user-guide/customizing-your-theme/

## 2. 권장 기본 테마: Material for MkDocs

NanoCluster 문서에는 코드 블록, 표, 좌측 메뉴, 검색, 다크/라이트 모드,
Mermaid 도식이 많으므로 Material for MkDocs를 기본 후보로 권장한다.

Material 공식 문서 사이트 자체가 테마의 대표적인 실제 사용 예다.

## 3. 다른 테마도 비교

  -----------------------------------------------------------------------
  후보                    특징                    비교 포인트
  ----------------------- ----------------------- -----------------------
  Material for MkDocs     현대적인 기술 문서 UI,  기본 추천
                          강력한
                          내비게이션/검색/색상
                          팔레트

  MkDocs 기본 테마        단순하고 가벼운 문서 UI 콘텐츠 가독성 비교

  ReadTheDocs 테마        전통적인 기술 문서      긴 절차 문서와 좌측
                          스타일                  메뉴 비교
  -----------------------------------------------------------------------

## 4. 로컬 미리보기

Windows PowerShell에서 저장소 루트로 이동한 뒤 실행한다.

``` powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
mkdocs serve
```

브라우저에서 다음 주소를 연다.

``` text
http://127.0.0.1:8000/
```

파일을 저장하면 개발 서버가 변경사항을 다시 렌더링한다.

빌드 검증:

``` powershell
mkdocs build --strict
```

## 5. 테마 변경은 얼마나 큰 작업인가?

콘텐츠를 Markdown으로 분리하고, 도식은 Mermaid, 스타일은 별도 CSS로 두면
테마 변경은 보통 `mkdocs.yml`의 `theme.name`과 테마 옵션 변경에서 시작할
수 있다.

다만 아래 항목을 많이 사용하면 다른 테마로 이동할 때 추가 조정이
필요하다.

-   Material 전용 navigation features
-   Material 전용 admonition / content tabs 기능
-   테마 전용 plugins 또는 shortcodes
-   `extra_css`의 Material 전용 CSS selector
-   `custom_dir` template override

따라서 첫 버전은 기본 기능 중심으로 만들고, 꼭 필요한 Material 기능만
추가한다. 이렇게 하면 테마를 바꿀 때 전체 문서를 다시 쓰는 일을 줄일 수
있다.

## 6. 승인 절차

1.  Codex가 로컬 사이트 초안을 생성한다.
2.  사용자가 데스크톱과 모바일에서 확인한다.
3.  홈 화면, 사이드바, 다이어그램, 명령어 설명, 표를 확인한다.
4.  테마/색상/폰트/메뉴를 수정한다.
5.  최종 디자인 승인 후 GitHub Pages 배포를 진행한다.

GitHub에 push하지 않고도 `mkdocs serve`로 대부분의 디자인을 검토할 수
있다.

## 7. 준비된 테마 미리보기 설정

패키지에는 다음 설정 파일이 포함된다.

-   `mkdocs.yml`: Material 기본안
-   `mkdocs.preview.default.yml`: MkDocs 기본 테마 비교
-   `mkdocs.preview.readthedocs.yml`: ReadTheDocs 테마 비교

각각 다음처럼 실행한다.

``` powershell
mkdocs serve -f mkdocs.yml -a 127.0.0.1:8000
mkdocs serve -f mkdocs.preview.default.yml -a 127.0.0.1:8001
mkdocs serve -f mkdocs.preview.readthedocs.yml -a 127.0.0.1:8002
```

브라우저에서 각각 `http://127.0.0.1:8000`, `:8001`, `:8002`를 열어
비교한다. 테마별로 Material 전용 navigation 기능과 CSS 표현은 달라질 수
있다.
