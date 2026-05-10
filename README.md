Travel Tracker 🌍✈️
Flutter-приложение для сохранения посещённых и планируемых мест путешествий.
📱 Возможности

- 🔐 Авторизация через Supabase (вход/регистрация)
- 📋 Список посещённых и планируемых мест
- 📸 Добавление фото (камера/галерея) или URL изображения
- 🗺️ Карта с отметками всех мест
- ✏️ Редактирование и удаление мест
- ✅ Валидация форм
- 🎨 Дизайн в зелёно-сине-фиолетовой гамме

🛠️ Стек технологий
- **Flutter** + Dart
- **Supabase** (авторизация, БД, хранение фото)
- **flutter_bloc** (управление состоянием)
- **flutter_map** + OpenStreetMap (карты)
- **image_picker** (фото)
- **Clean Architecture** (Domain → Data → Presentation)
📂 Архитектура проекта
lib/
├── core/theme/          # Тема приложения
├── domain/
│   ├── entities/        # Сущности
│   ├── repositories/    # Интерфейсы репозиториев
│   └── usecases/        # Use cases
├── data/
│   ├── models/          # Модели данных
│   ├── datasources/     # Источники данных (Supabase)
│   └── repositories/    # Реализация репозиториев
└── presentation/
    ├── blocs/           # BLoC (auth, places)
    ├── screens/         # Экраны
    └── widgets/         # Виджеты

🚀 Запуск
1. Клон репозитория:
git clone https://github.com/твой-логин/travel-tracker.git
2. файл `.env` и добавь ключи Supabase:
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
3. Установка зависимостей:
flutter pub get
4. Запуск:
flutter run
📋 Требования к проекту (выполнены)
- [x] 4+ экрана с навигацией
- [x] BLoC для управления состоянием
- [x] Supabase для работы с данными
- [x] Форма с валидацией
- [x] Архитектурное разделение
- [x] Git-репозиторий
- [x] Подключение к Supabase

🎯 Автор
Ленара Сымбаткызы — финальный проект по Flutter
