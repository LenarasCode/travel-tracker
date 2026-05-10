# Travel Tracker

Flutter-приложение для учёта **посещённых** и **запланированных** мест: заметки, фото (Supabase Storage), карта OpenStreetMap.

## Стек

- Flutter 3.x, Material 3  
- **Навигация:** `go_router`  
- **Состояние:** `provider` (`PlaceListProvider`)  
- **Бэкенд:** Supabase (Postgres + Auth + Storage)  
- **Локально:** `shared_preferences` для сохранения фильтра списка  
- **Путеводитель СНГ:** `assets/data/cis_catalog.json` — фото из папки **`assets/images/`** (`image_1.jpg` … `image_10.jpg`, см. `assets/images/README.txt`); при необходимости поддерживаются и URL из интернета в том же поле.  

Шпаргалка для защиты: **`docs/defense_ru.md`** (эмулятор на диск D:, тезисы слайдов, устные ответы).  

## Эмулятор Android (окно «как телефон» на ПК)

1. Установите [Android Studio](https://developer.android.com/studio) (через установщик или `winget install Google.AndroidStudio`).  
2. Первый запуск: **More Actions → SDK Manager** — установите **Android SDK** (API 33+).  
3. **Device Manager** → **Create Device** → например *Pixel 7* + *Google APIs* образ.  
4. В терминале: `flutter doctor --android-licenses` (примите лицензии).  
5. Запустите эмулятор и выполните `flutter devices` — выберите устройство и `flutter run`.  

Пока нет SDK, можно: `flutter run -d windows` (десктоп, не сенсорный макет).

## Настройка Supabase

1. Создайте проект Supabase и скопируйте **Project URL** и **anon key**.  
2. В корне проекта скопируйте `.env.example` в `.env` и подставьте значения.  
3. В Dashboard: **Authentication → Providers → Anonymous** — включите анонимный вход.  
4. В **SQL Editor** выполните скрипт `supabase/schema.sql` (таблица `places`, bucket `place-photos`, RLS).  

## Запуск

```bash
flutter pub get
flutter run
```

Файл `.env` не коммитьте в публичный репозиторий.

## Структура (`lib/`)

- `models/` — сущности и черновик формы  
- `services/` — `AuthService`, `CisCatalogRepository` (каталог СНГ)  
- `repositories/` — `PlaceRepository` (таблица + Storage)  
- `providers/` — список мест и фильтр  
- `router/` — `GoRouter`  
- `views/` — экраны  
- `widgets/` — переиспользуемые виджеты  

---

Защита: см. требования курса (презентация 5–7 слайдов, демонстрация сценариев).
