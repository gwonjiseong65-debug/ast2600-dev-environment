# AST2600 OpenBMC 개발환경 자동 구성

Ubuntu 24.04 LTS 컨테이너에서 OpenBMC 2.18.0의 `evb-ast2600` 이미지를 빌드하고 QEMU로 부팅하는 개인 개발환경이다. x86-64 Linux 공용 PC에서 일반 사용자 계정으로 사용하는 것을 전제로 한다.

## 사전 준비

- 관리자에게 Rootless Podman, subordinate UID/GID, 사용자 네임스페이스 및 cgroup 자원 제한 사용을 승인받는다. 이미 설치되어 있으면 별도 호스트 패키지 설치가 필요 없다.
- 공용 PC의 다른 사람이 동일 Linux 계정을 사용한다면 사용자 간 권한 격리는 되지 않는다. 별도의 사용자 계정을 사용하는 것이 좋다.
- 네트워크 다운로드와 컨테이너 실행이 회사 정책상 허용되어야 한다. 작업 디스크는 여유 200GB 이상을 권장하며, CPU/메모리 제한을 동료와 협의한다.
- 호스트의 보안 설정을 변경하거나 물리적인 EVB Flash에 쓰지 않는다.

## 빠른 시작

```bash
bash setup.sh
bash build.sh
bash run-qemu.sh
```

기본 작업 경로: `~/development/ast2600`  
기본 제한: CPU 4코어 상당, 메모리 12GB.  
Podman 자체 이미지는 기본 rootless 저장공간인 개인 HOME 아래에 보관된다. 일시적인 런타임 파일은 사용자 런타임 디렉토리를 사용할 수 있다.

QEMU 부팅 후 WebUI가 이미지에 포함되어 정상 동작한다면 공용 PC 브라우저에서 `https://localhost:2443`에 접속한다. SSH 포트는 2222이다. 같은 공용 PC의 다른 사용자도 localhost 포트에 접속할 수 있으므로 시험 이미지를 민감한 자료에 연결하지 않는다. QEMU는 실제 팬, 센서, 보드 입출력 전체를 대체하지 않는다.

## 사용 가능한 명령

| 명령 | 기능 |
| --- | --- |
| `bash setup.sh` | 개인 디렉토리/컨테이너 구성, 개발 도구 설치, 소스 다운로드 |
| `bash build.sh` | OpenBMC 전체 이미지 빌드 |
| `bash run-qemu.sh` | 임시 MTD 복사본으로 가상 AST2600 부팅 (Ctrl+A, X로 종료) |
| `bash enter.sh` | 개인 컨테이너 셸 접속. exit로 셸만 종료 |
| `bash stop.sh` | 프로젝트 컨테이너 정지. 다음 실행 때 자동 시작 |
| `bash sdk.sh` | 동일 OpenBMC 빌드의 SDK 생성 |
| `bash sources.sh linux-aspeed` | 커널 소스 추출 및 수정 준비 |
| `bash sources.sh u-boot-aspeed` | U-Boot 소스 추출 및 수정 준비 |
| `bash sources.sh bmcweb` | BMC Web 서버 소스 수정 준비 |
| `bash sources.sh webui-vue` | WebUI 소스 수정 준비 |
| `bash sources.sh entity-manager` | 센서 구성 관리 소스 수정 준비 |
| `bash sources.sh dbus-sensors` | 센서 데몬 소스 수정 준비 |
| `bash install-vscode.sh` | x86-64 Linux용 Portable VS Code 설치 |

SDK와 소스 추출 명령은 해당 레시피가 존재하고 빌드 환경이 정상인 경우 사용한다. Node.js/npm은 Ubuntu 배포판 기본 버전이 설치되므로 WebUI 빌드 시 선택한 소스의 버전 요구사항을 확인한다. ASPEED의 별도 NDA SDK/BSP는 포함하지 않는다. UART/JTAG/USB 접근은 컨테이너에서 자동 노출하지 않으며, 승인된 장치 접근 권한을 별도로 설정해야 한다.

## 자원 및 포트 변경

최초 setup 실행 전에 환경변수를 지정할 수 있다.

```bash
export AST_CPUS=4
export AST_MEMORY=12g
export AST_SSH_PORT=2222
export AST_WEB_PORT=2443
bash setup.sh
```

이미 만든 컨테이너의 포트/자원 제한은 자동 변경하지 않는다. 충돌하거나 배치가 다르면 관리자와 협의해 새 컨테이너 이름을 지정한다. 기존 빌드 디렉토리의 `conf/local.conf`도 자동 덮어쓰지 않는다. `BB_NUMBER_THREADS`와 `PARALLEL_MAKE`를 필요한 자원에 맞게 직접 수정한다.

## 컨테이너에서 직접 작업

```bash
bash enter.sh
cd /work/openbmc
source setup evb-ast2600 /work/build/evb-ast2600
bitbake obmc-phosphor-image
```

## 문제 발생 시

- Podman이 없거나 rootless가 아니면 직접 sudo를 사용하지 말고 관리자에게 승인된 개인 개발 환경을 요청한다.
- Ubuntu 24.04의 AppArmor 또는 컨테이너 정책이 사용자 네임스페이스를 막으면 BitBake가 실패할 수 있다. 시스템 전체의 보안 제한을 해제하지 않는다. 관리자 승인하에 적절한 빌드 환경에서 실행한다.
- QEMU가 초기 Flash 읽기 오류를 내면 사용 중인 QEMU 버전과 MTD 이미지 및 Flash 크기 호환성을 확인한다. 실제 장비의 이미지나 Flash를 임의로 수정하지 않는다.
- 포트 충돌이 발생하면 다른 포트를 지정해 새로운 컨테이너를 구성한다.
- 전체 Linux/Podman/BitBake 빌드는 대상 PC에서 검증해야 한다. 본 프로젝트의 스크립트는 호스트 전체를 변경하거나 실제 EVB를 플래시하지 않는다.

## GitHub에 올려도 되는 범위

이 프로젝트의 설정 및 스크립트만 업로드한다. 사내 소스코드, NDA 자료, 펌웨어, 빌드 캐시, 계정 정보, 개인키는 업로드하지 않는다. 회사 정책이 허용하는 저장소만 사용한다.

## 공식 참고

- [OpenBMC build instructions](https://github.com/openbmc/openbmc)
- [OpenBMC 2.18.0](https://github.com/openbmc/openbmc/releases/tag/2.18.0)
- [Yocto 5.2 host prerequisites](https://docs.yoctoproject.org/5.2/ref-manual/system-requirements.html)
- [Podman rootless](https://docs.podman.io/en/latest/markdown/podman.1.html)
- [QEMU Aspeed boards](https://www.qemu.org/docs/master/system/arm/aspeed.html)
