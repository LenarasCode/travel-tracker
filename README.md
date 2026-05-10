# Travel Tracker

Flutter-приложение для учёта **посещённых** и **запланированных** мест: заметки, фото (Supabase Storage), карта OpenStreetMap.

## Стек

- Flutter 3.x, Material 3  
- **Навигация:** `go_router`  
- **Состояние:** `provider` (`PlaceListProvider`)  
- **Бэкенд:** Supabase (Postgres + Auth + Storage)  
- **Локально:** `shared_preferences` для сохранения фильтра списка  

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
- `services/` — `AuthService` (анонимный вход)  
- `repositories/` — `PlaceRepository` (таблица + Storage)  
- `providers/` — список мест и фильтр  
- `router/` — `GoRouter`  
- `views/` — экраны  
- `widgets/` — переиспользуемые виджеты  

---

Защита: см. требования курса (презентация 5–7 слайдов, демонстрация сценариев).
