# WorkDesk для Mac: сборка на своём Mac (как собран WorkDesk-1.5.4-aarch64.dmg)

dmg для Apple M (1.5.4, sha256 2f6688de4c46e9f70a81884660007445ed401d84b32f3de6f3c7979d2d47750f, дата сборки 2026-12-29 22:11) собран 29.12.2026 на Mac, а не на GitHub: у GitHub не нашлось сборщиков macOS arm64.
Исходники - этот репозиторий, коммит 7fb2339b (ветка mac-brand, тег macos-1.5.4; после него меняются только .github)., hbb_common fae47e02, файлы моста - артефакт `bridge-artifact-flutter-3.44` прогона 52514168010 (тот же bridge.yml). Прежняя сборка 3163ee29 (коммит 4e52088b) не публикуется: в ней значок RustDesk.
Окружение: macOS 27.3, Xcode 27.3, Rust 1.81.0, Flutter 3.44.9 (git, тег 3.44.9), vcpkg 9e593bb18ea69cc5095e012465dcd675a822ed0d, NASM 2.16.03, pkgconf 2.3.0.

Порядок (B=/Volumes/wdbuild - отдельный том, исходники в $B/src на коммите 7fb2339b):
1. Инструменты без brew и sudo, в $B/tools/bin: NASM 2.16.03 (без него не собирается aom) и pkgconf 2.3.0 как pkg-config, оба из исходников. Flutter 3.44.9 из git (тег 3.44.9) в $B/flutter, Rust 1.81.0 в $B/cargo.
   Окружение всех шагов: `HOME=$B/home LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 PATH=$B/tools/bin:$B/flutter/bin:$B/cargo/bin:/usr/bin:/bin:/usr/sbin:/sbin`.
2. `flutter config --no-enable-swift-package-manager`; правка `_setFramesEnabledState(false);` в `packages/flutter/lib/src/scheduler/binding.dart` (шаг «Workaround for flutter issue»).
3. `bash .github/patches/apply_flutter_3.44_source_patches.sh` (GNU sed) и четыре правки 12.3 из шага «Build rustdesk» (build.py, Podfile, Cargo.toml, project.pbxproj). Других правок исходников нет.
4. Файлы моста - артефакт `bridge-artifact-flutter-3.44` прогона 52514168010, в корень репозитория.
5. vcpkg 9e593bb18ea69cc5095e012465dcd675a822ed0d в $B/vcpkg; `.github/vcpkg-downloads/*.patch` скопированы в `$VCPKG_ROOT/downloads`. Triplet `$B/triplets/arm64-osx.cmake` - штатный arm64-osx плюс `set(VCPKG_OSX_DEPLOYMENT_TARGET 12.3)` (то же содержимое теперь в `res/vcpkg-triplets/arm64-osx.cmake`). Из корня репозитория:
   `VCPKG_ROOT=$B/vcpkg VCPKG_DISABLE_METRICS=1 VCPKG_DEFAULT_BINARY_CACHE=$B/vcache TMPDIR=$B/tmp/ $VCPKG_ROOT/vcpkg install --x-install-root=$VCPKG_ROOT/installed --overlay-triplets=$B/triplets`
   MACOSX_DEPLOYMENT_TARGET на этом шаге не задан. Проверка: у всех объектов в installed/arm64-osx/lib/*.a minos 12.3. Кодеки собраны так один раз (для первой сборки на c12dffd7); сборки на 4e52088b и 7fb2339b взяли их же, не пересобирая.
6. `MACOSX_DEPLOYMENT_TARGET=12.3 LIBCLANG_PATH=/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib ./build.py --flutter --hwcodec --unix-file-copy-paste --screencapturekit`. Для 4e52088b и 7fb2339b - одним запуском, с `FLUTTER_XCODE_MACOSX_DEPLOYMENT_TARGET=12.3` сразу (без неё Xcode 27.3 отклоняет Pods с минимумом 10.13-10.15; в первой сборке на c12dffd7 было два запуска, второй с `--skip-cargo`).
7. Подпись ad-hoc без hardened runtime (как шаг «Подпись ad-hoc без сертификата»):
   `codesign -f -s - WorkDesk.app/Contents/MacOS/service`,
   `codesign -f -s - --entitlements flutter/macos/Runner/Release.entitlements WorkDesk.app`,
   `codesign --verify --deep --strict WorkDesk.app`.
8. dmg через hdiutil: HFS+, том «WorkDesk», внутри WorkDesk.app, ссылка на /Applications и .DS_Store (окно 800x400, значки 200,190 и 600,185), затем UDZO с zlib-level=9. Расширение .app не помечено скрытым: пометка ломает строгую проверку подписи.

Побайтно dmg при пересборке не совпадёт: подпись, время файлов и образ меняются.
Пути сборки - на отдельном томе со своим HOME, чтобы в файлы не попало имя пользователя Mac.
Проверки готового dmg: бренд (WorkDesk.app, kz.workdesk.client, без RustDesk.app), значки (`.github/mac-icon-check.sh <WorkDesk.app>`), новая дата сборки, печать подписи цела, у ad-hoc нет runtime и get-task-allow, нет путей `/Users/<имя>/`.
