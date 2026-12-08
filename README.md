# Padel Scoreboard — iOS prototype

Нативное приложение на SwiftUI: полноэкранное табло для падела, счёт ставится касанием левой или правой половины экрана.

Сборка идёт в облаке (GitHub Actions, macOS 26 / Xcode 26). Mac для этого не нужен. Есть два способа поставить приложение на телефон:

- **A. Бесплатно.** Облако собирает неподписанный `.ipa`, программа Sideloadly на вашем компьютере подписывает его обычным Apple ID и ставит на iPhone по кабелю. Ограничения бесплатного Apple ID: приложение работает 7 дней, потом его нужно переустановить; одновременно можно держать не больше 3 таких приложений.
- **B. Через TestFlight.** Нужен платный Apple Developer Program, зато без кабеля и с обновлениями по воздуху. Описан ниже, в разделе «Настройка (один раз)».

## Вариант A — бесплатно (Sideloadly)

### 1. Сборка
1. Создайте репозиторий на GitHub и загрузите в него содержимое этой папки, включая скрытую папку `.github`. Публичный репозиторий проще всего: для него минуты сборки на macOS бесплатные.
2. Сборка запускается сама при каждом push в `main` или вручную: Actions → «Build unsigned IPA» → Run workflow. Секреты не нужны.
3. Когда запуск завершится (зелёная галочка), откройте его и внизу, в блоке Artifacts, скачайте `PadelScoreboard-ipa-N`. Это zip, внутри лежит `PadelScoreboard.ipa`.

### 2. Установка на iPhone
1. Установите Sideloadly (sideloadly.io) на Windows или Mac. На Windows дополнительно нужны iTunes и iCloud в версиях **не из Microsoft Store**, а с сайта Apple: так написано в инструкции Sideloadly.
2. Подключите iPhone кабелем и на телефоне подтвердите «Доверять этому компьютеру».
3. В Sideloadly перетащите `PadelScoreboard.ipa`, введите Apple ID и нажмите Start. Если включена двухфакторная защита, подтвердите вход кодом.
4. На iPhone: Настройки → Основные → VPN и управление устройством → ваш Apple ID → Доверять.
5. На iOS 16 и новее включите режим разработчика: Настройки → Конфиденциальность и безопасность → Режим разработчика. Телефон перезагрузится.
6. Через 7 дней приложение перестанет открываться. Повторите шаг 3 с тем же Apple ID: приложение обновится, и всё снова заработает.

Совет: для подписи можно завести отдельный бесплатный Apple ID, а не использовать основной.

## Вариант B — TestFlight (платный аккаунт)

Сценарий `testflight.yml` запускается только вручную.

## Что есть в приложении
- Горизонтальное табло на весь экран (чёрный фон, крупный белый счёт)
- Касание левой/правой половины экрана даёт очко команде A/B
- Режимы Advantage и Golden Point
- Форматы сета: 4, 6 (тай-брейк при 6:6), 8 геймов, Unlimited
- Матч из 1 / 3 / 5 сетов
- Отмена последнего очка, новый матч, настройки
- Экран не гаснет, пока приложение открыто

## Структура
- `PadelScoreboard/` — исходники Swift и иконка (`Assets.xcassets`)
- `project.yml` — описание проекта для XcodeGen. Файл `.xcodeproj` из него генерируется, в репозитории его нет.
- `.github/workflows/testflight.yml` — сборка, подпись и загрузка в TestFlight

## Настройка (один раз)

### 1. Apple Developer
1. Нужно активное членство в Apple Developer Program.
2. **Team ID**: developer.apple.com → Account → Membership details (10 символов).
3. **Bundle ID**: developer.apple.com → Certificates, IDs & Profiles → Identifiers → «+» → App IDs → App. Explicit Bundle ID, например `com.yourname.padelscoreboard`. Включать никакие capabilities не нужно.
4. **Запись приложения**: appstoreconnect.apple.com → Apps → «+» → New App. Платформа iOS, выберите Bundle ID из п. 3, SKU — любой (например `padel001`).
5. **API-ключ**: App Store Connect → Users and Access → Integrations → App Store Connect API → Team Keys → «+». Роль **Admin** (без неё Xcode не сможет сам создать сертификаты подписи). Скачайте файл `AuthKey_XXXXXX.p8` (скачать его можно только один раз), запишите Key ID и Issuer ID.

### 2. GitHub
1. Создайте репозиторий и загрузите в него содержимое этой папки, включая скрытую папку `.github`.
2. Settings → Secrets and variables → Actions → New repository secret. Создайте пять секретов:

| Секрет | Что вписать |
|---|---|
| `APPLE_TEAM_ID` | Team ID |
| `BUNDLE_ID` | Bundle ID из п. 1.3 |
| `ASC_KEY_ID` | Key ID API-ключа |
| `ASC_ISSUER_ID` | Issuer ID |
| `ASC_KEY_P8` | всё содержимое файла `.p8`, включая строки `-----BEGIN PRIVATE KEY-----` и `-----END PRIVATE KEY-----` |

### 3. Сборка
Actions → «Build & upload to TestFlight» → Run workflow. Номер сборки берётся из номера запуска, поэтому он всегда растёт.

### 4. Установка на iPhone
1. После успешной сборки подождите 5–30 минут, пока Apple обработает сборку (вкладка TestFlight в App Store Connect).
2. TestFlight → Internal Testing → «+» создайте группу и добавьте себя (ваш Apple ID должен быть пользователем в App Store Connect). Сборку добавьте в группу.
3. Установите на iPhone приложение **TestFlight** из App Store, войдите тем же Apple ID и установите Padel Scoreboard.

Сборки TestFlight работают 90 дней. Новая версия приходит обновлением в TestFlight.

## Если сборка упала
Откройте лог упавшего шага в Actions. Самые частые причины:
- `No Accounts` / `authentication` — проверьте секреты ASC_* и роль ключа (Admin).
- `No profiles for '...' were found` — Bundle ID в секрете не совпадает с зарегистрированным.
- Ошибка при загрузке «No suitable application records» — не создана запись приложения в App Store Connect (п. 1.4).
- Ошибки компиляции Swift — пришлите лог, и код поправят.
