# WorkDesk для Mac: подпись Developer ID и заверение Apple

Сейчас (29.12.2026) dmg выходят без подписи Apple. При первом запуске человек разрешает программу в «Конфиденциальность и безопасность» (инструкция на сайте, справка «macOS: первый запуск»).
Workflow `workdesk-build-macos.yml` уже содержит шаги подписи. Они включаются сами, когда в репозитории появятся секреты ниже. Без секретов сборка идёт как раньше.

## Что нужно от владельца (один раз)

1. **Apple Developer Program** на себя лично (Individual), 99 USD в год. Правообладатель WorkDesk - Нурболат Исмагулов лично, поэтому подпись будет «Developer ID Application: Нурболат Исмагулов (TEAMID)».
2. **Сертификат Developer ID Application**. В Xcode на MacBook: Settings → Accounts → Manage Certificates → «+» → Developer ID Application. Затем Связка ключей → сертификат вместе с ключом → «Экспортировать» в .p12 с паролем. Создать его может только Account Holder.
3. **Ключ App Store Connect API для notarytool**: App Store Connect → Users and Access → Integrations → App Store Connect API → «+», роль Developer. Скачать AuthKey_XXXX.p8 (скачивается только один раз), записать Key ID и Issuer ID.

## Секреты GitHub (Ismagulovne/workdesk-client → Settings → Secrets and variables → Actions)

| Секрет | Что положить |
|---|---|
| MACOS_P12_BASE64 | `base64 -i DeveloperID.p12` (одной строкой) |
| MACOS_P12_PASSWORD | пароль экспорта .p12 |
| MACOS_CODESIGN_IDENTITY | `Developer ID Application: Нурболат Исмагулов (TEAMID)`, точно как в `security find-identity -v -p codesigning` |
| APPLE_API_KEY_P8_BASE64 | `base64 -i AuthKey_XXXX.p8` |
| APPLE_API_KEY_ID | Key ID |
| APPLE_API_ISSUER_ID | Issuer ID |

Секреты вводит владелец. Значения сессии не видят и в журналы не попадают: GitHub их маскирует, а шаги пишут ключи только во временные файлы раннера и удаляют их.
Копии .p12 и .p8 - в шифрованные личные документы владельца.

## Что делает workflow с секретами

1. После сборки: временная связка ключей. Подпись изнутри наружу (dylib и фреймворки, MacOS/service, затем WorkDesk.app с `Release.entitlements`), `--options runtime --timestamp`. Затем `codesign --verify --deep --strict`.
2. После dmg и проверки бренда: подпись dmg, `notarytool submit --wait`. Если Apple отказала - журнал проверки и падение прогона. Затем `stapler staple` и `stapler validate`, `spctl` для dmg и для WorkDesk.app.
3. Связка ключей удаляется в любом случае.

## Что поменять после первой подписанной сборки

- Сайт: убрать строку «пока без подписи Apple» и инструкцию первого запуска (останутся разрешения на запись экрана и универсальный доступ).
- Сценарий MacBook: проверить, что dmg открывается без «Всё равно открыть».
- Если notarytool отклонит из-за hardened runtime (например, загрузка неподписанных библиотек), добавить в Release.entitlements `com.apple.security.cs.disable-library-validation` и пересобрать. Заранее не добавляю: это ослабляет защиту.
