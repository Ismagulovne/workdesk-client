# WorkDesk для Mac: сборка на своём Mac (как собран WorkDesk-1.5.4-aarch64.dmg)

Опубликованный dmg для Apple M (1.5.4, sha256 8020c234ee434c7816d640a1a8037bc057a6cd808c94a48c97362349ffe9057d) собран 29.12.2026 на Mac, а не на GitHub: у GitHub не нашлось сборщиков macOS arm64.
Исходники - этот репозиторий, коммит c12dffd7 (ветка mac-brand), hbb_common fae47e02, файлы моста - артефакт `bridge-artifact-flutter-3.44` прогона 52514168010 (тот же bridge.yml).
Окружение: macOS 27.3, Xcode 27.3, Rust 1.81.0, Flutter 3.44.9 (git, тег 3.44.9), vcpkg 9e593bb18ea69cc5095e012465dcd675a822ed0d, NASM 2.16.03.

Порядок - шаги задачи aarch64-apple-darwin в `.github/workflows/workdesk-build-macos.yml`:
1. `flutter config --no-enable-swift-package-manager`; правка `_setFramesEnabledState(false);` в `packages/flutter/lib/src/scheduler/binding.dart` (шаг «Workaround for flutter issue»).
2. `bash .github/patches/apply_flutter_3.44_source_patches.sh` (нужен GNU sed).
3. Файлы моста из артефакта в корень репозитория.
4. vcpkg: `.github/vcpkg-downloads/*.patch` в `$VCPKG_ROOT/downloads`, `vcpkg install --x-install-root=$VCPKG_ROOT/installed`, с `VCPKG_OSX_DEPLOYMENT_TARGET=12.3` (в репозитории это задают `res/vcpkg-triplets/arm64-osx.cmake` и `x64-osx.cmake`).
5. Минимальная macOS 12.3: те же четыре правки, что в шаге «Build rustdesk» (build.py, Podfile, Cargo.toml, project.pbxproj), `MACOSX_DEPLOYMENT_TARGET=12.3`; для Pods под Xcode 27 ещё `FLUTTER_XCODE_MACOSX_DEPLOYMENT_TARGET=12.3` (Xcode 27 не принимает 10.13-10.15).
6. `./build.py --flutter --hwcodec --unix-file-copy-paste --screencapturekit`.
7. Подпись ad-hoc без hardened runtime (как шаг «Подпись ad-hoc без сертификата»):
   `codesign -f -s - WorkDesk.app/Contents/MacOS/service`,
   `codesign -f -s - --entitlements flutter/macos/Runner/Release.entitlements WorkDesk.app`,
   `codesign --verify --deep --strict WorkDesk.app`.
8. dmg: том «WorkDesk», WorkDesk.app и ссылка на /Applications (hdiutil; create-dmg тоже годится, но без `--hide-extension`: пометка ломает строгую проверку подписи).

Пути сборки: отдельный том `/Volumes/wdbuild` со своим HOME, чтобы в файлы не попало имя пользователя Mac.
Проверки готового dmg: бренд (WorkDesk.app, kz.workdesk.client, без RustDesk.app), печать подписи цела, у ad-hoc нет runtime и get-task-allow, нет путей `/Users/<имя>/`.
