# Фітнес-трекер — роутинг і навігація на go_router

**Практична робота 7.** Роутинг і навігація в Flutter · «Програмування для мобільних платформ»
**Варіант 3:** Фітнес-трекер
**Виконав:** Марчук Богдан Ігорович, група АЛК-43 · **Викладач:** О. А. Клименко

`go_router: ^17.0.0`. Уся навігація — через `GoRouter` (`context.go` / `push` / `pop`), прямого `Navigator.push` немає (крім діалогу підтвердження). Конфігурація — `lib/router.dart`, екрани — `lib/screens/`, моделі — `lib/models/`, стан — `lib/state/`. Дані тестові, в пам'яті.

## Карта маршрутів

| Шлях | Екран | Параметри | Захист |
|---|---|---|---|
| `/onboarding?from=<адреса>` | `OnboardingScreen` — вибір цілі | запиту: `from` | — |
| `/workouts?level=<рівень>` | `WorkoutsScreen` — програми з фільтром | запиту: `level` (`beginner`, `intermediate`, `advanced`) | онбординг |
| `/workouts/:workoutId` | `WorkoutScreen` — програма | шляху: `workoutId` | онбординг |
| `/workouts/:workoutId/exercise/:index` | `ExerciseScreen` — вправа і форма підходу (`PopScope`) | шляху: `workoutId`, `index` | онбординг |
| `/weight?current=<кг>` | `WeightPickerScreen` — повертає `double` | запиту: `current` | онбординг |
| `/progress` | `ProgressScreen` — `TabBar` «Тиждень / Місяць» | — | онбординг |
| `/settings` | `SettingsScreen` | — | онбординг |
| будь-яка інша | `ErrorScreen` через `errorBuilder` | — | — |

Вкладки «Тренування», «Прогрес», «Налаштування» — `StatefulShellRoute.indexedStack`: кожна гілка має власний стек, і відкрита вправа не губиться при перемиканні. Повторне натискання активної вкладки повертає до її кореня.

## Механізми

- **Guard:** `redirect` + `refreshListenable: appState`. Поки ціль не обрано — будь-яка адреса перенаправляється на `/onboarding?from=<адреса>`. Після вибору цілі `AppState` повідомляє роутер, `redirect` перераховується і повертає на адресу з `from` (також після deep link). «Змінити ціль» у налаштуваннях знову вмикає онбординг.
- **Стек після `go`:** `context.go('/workouts/push/exercise/0')` будує стек `/workouts` → `/workouts/push` → вправа, тому кнопка «Назад» веде на програму, а не виходить із застосунку.
- **Повернення результату:** `final w = await context.push<double>('/weight?current=20')` → на екрані ваги `context.pop(_w)` (крок 2,5 кг).
- **PopScope:** форма підходу з введеними повторами або обраною вагою не дає вийти без діалогу «Вийти без збереження?».
- **Deep link `fit://app/workouts/<id>`:** схема `fit`, хост `app` — в `android/app/src/main/AndroidManifest.xml` (intent-filter VIEW/BROWSABLE + `flutter_deeplinking_enabled`) і в `ios/Runner/Info.plist` (`CFBundleURLTypes` + `FlutterDeepLinkingEnabled`). На web та сама адреса — звичайний URL (`usePathUrlStrategy`).

## Перевірка deep link

```bash
# Android (емулятор або пристрій)
adb shell am start -a android.intent.action.VIEW -d "fit://app/workouts/push" ua.marchuk.fitness_router

# iOS (симулятор)
xcrun simctl openurl booted "fit://app/workouts/push"

# Web (так перевірено в цій роботі)
flutter run -d chrome --web-port 8181
# відкрити http://localhost:8181/workouts/push
```

На навчальному ноутбуці немає Android SDK і Xcode, тому deep link перевірено на web (той самий шлях `/workouts/push` у тому самому `GoRouter`) і тестом `router_test.dart`; конфігурацію Android та iOS додано у відповідні файли.

## Що показати (`docs/`)

| Пункт | Скриншоти |
|---|---|
| Deep link до тренування до онбордингу → онбординг → тренування | `01_deeplink_redirects_to_onboarding.png` (адреса `/workouts/push`, показано онбординг), `02_after_onboarding_back_to_deeplink.png` (після вибору цілі — програма «Push») |
| Обрана вага з'являється на екрані вправи | `04_weight_picker.png` (30,0 кг), `05_weight_returned.png` («Вага: 30.0 кг») |
| Стан вкладки «Тренування» зберігається | `07_progress_tab.png` (вкладка «Прогрес»), `08_tab_state_kept.png` (повернення — та сама відкрита вправа з вагою 30 кг) |
| Фільтр і невідома адреса | перевірено тестом `фільтр ?level= і невідома адреса` |

## Запуск і тести

```bash
flutter pub get
flutter run -d chrome
flutter analyze   # No issues found!
flutter test      # 5 тестів: deep link + онбординг, фільтр + errorBuilder, вага + PopScope, стан вкладки, старт
```

## Труднощі та розв'язання

- **Android-платформу вимкнено у Flutter на ноутбуці** (немає SDK) → тека `android/` згенерована тимчасовим `flutter config --enable-android`, після чого налаштування повернуто.
- **`router.pop()` у тесті оминав `PopScope`** → перевірка через кнопку «Назад» AppBar (вона викликає `maybePop`, який враховує `PopScope`).
- **Info.plist з переносами рядків CRLF** — вставку `CFBundleURLTypes` зроблено з урахуванням `\r\n`.
- **Після онбордингу користувач губив адресу deep link** → адреса передається в `?from=` і використовується в `redirect`.

Використання інструментів ШІ

Назва інструменту: Claude (Anthropic), ШІ-асистент.

Мета використання: допомога в налаштуванні платформозалежних конфігурацій для deep linking (AndroidManifest.xml та Info.plist), оформленні таблиці карти маршрутів та стилістичній перевірці опису роботи роутера в документації.

Текстові запити: «Підкажи структуру intent-filter для AndroidManifest.xml та параметрів CFBundleURLTypes для Info.plist у Flutter для обробки схеми fit://app», «Допоможи лаконічно описати принцип збереження стану гілок навігації при використанні StatefulShellRoute.indexedStack».

Що увійшло до роботи: XML/plist-фрагменти конфігурації deep link для Android та iOS, таблиця маршрутів у README.md та відредаговані формулювання в розділі про механізми навігації. Уся конфігурація GoRouter (lib/router.dart), реалізація guard-логіки через redirect і refreshListenable, передача параметрів запиту (?from=, ?level=, ?current=), захист форми через PopScope, екрани та 5 інтеграційних тестів виконані мною самостійно.

Власне доопрацювання: згенеровані фрагменти конфігурації для нативних платформ інтегровано в проєкт з урахуванням особливостей кодування файлів (CRLF у Info.plist), протестовано сценарії перехоплення deep link до та після онбордингу у веб-версії, усунено особливість поведінки PopScope під час тестування та перевірено код статичним аналізатором (flutter analyze) без участі ШІ.
