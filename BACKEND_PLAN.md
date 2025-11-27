# План разработки бэкенда для KG US Community Platform

## 1. Выбор технологий

### Рекомендуемый стек:
- **Backend Framework**: Node.js + Express.js (или FastAPI на Python)
- **База данных**: PostgreSQL (основная) + Redis (кэш)
- **Файловое хранилище**: AWS S3 / Cloudinary / Firebase Storage
- **Аутентификация**: JWT (JSON Web Tokens)
- **Реальное время**: WebSocket (Socket.io) для чатов и уведомлений
- **Деплой**: AWS / Google Cloud / Heroku / Railway

## 2. Структура API

### Базовый URL: `https://api.kg-us.com/v1`

### Эндпоинты по модулям:

#### Аутентификация (`/auth`)
```
POST   /auth/register          - Регистрация
POST   /auth/login             - Вход
POST   /auth/logout            - Выход
POST   /auth/refresh           - Обновление токена
GET    /auth/me                - Текущий пользователь
PUT    /auth/me                - Обновление профиля
POST   /auth/upload-avatar     - Загрузка аватара
```

#### Пользователи (`/users`)
```
GET    /users                  - Список пользователей (с пагинацией)
GET    /users/:id              - Профиль пользователя
GET    /users/:id/posts        - Посты пользователя
GET    /users/:id/classifieds  - Объявления пользователя
GET    /users/:id/companies    - Компании пользователя
GET    /users/:id/followers    - Подписчики
GET    /users/:id/following    - Подписки
POST   /users/:id/follow       - Подписаться
DELETE /users/:id/follow       - Отписаться
POST   /users/:id/block        - Заблокировать
DELETE /users/:id/block        - Разблокировать
GET    /users/search?q=        - Поиск пользователей
```

#### Посты (`/posts`)
```
GET    /posts                  - Лента постов (с фильтрами)
GET    /posts/:id              - Детали поста
POST   /posts                  - Создать пост
PUT    /posts/:id              - Редактировать пост
DELETE /posts/:id              - Удалить пост
POST   /posts/:id/like         - Лайк/анлайк
POST   /posts/:id/repost       - Репост
POST   /posts/:id/bookmark     - Добавить в закладки
DELETE /posts/:id/bookmark     - Убрать из закладок
GET    /posts/:id/comments     - Комментарии к посту
```

#### Комментарии (`/comments`)
```
POST   /comments               - Создать комментарий
PUT    /comments/:id           - Редактировать комментарий
DELETE /comments/:id            - Удалить комментарий
POST   /comments/:id/like       - Лайк комментария
```

#### Объявления (`/classifieds`)
```
GET    /classifieds            - Список объявлений (с фильтрами)
GET    /classifieds/:id        - Детали объявления
POST   /classifieds            - Создать объявление
PUT    /classifieds/:id        - Редактировать объявление
DELETE /classifieds/:id         - Удалить объявление
GET    /classifieds/categories - Список категорий
```

#### Директория (`/companies`)
```
GET    /companies              - Список компаний (с фильтрами)
GET    /companies/:id          - Детали компании
POST   /companies              - Создать компанию
PUT    /companies/:id          - Редактировать компанию
DELETE /companies/:id           - Удалить компанию
GET    /companies/categories   - Список категорий
```

#### Чаты (`/chats`)
```
GET    /chats                  - Список чатов
GET    /chats/:id              - История сообщений
POST   /chats                  - Создать чат
POST   /chats/:id/messages     - Отправить сообщение
POST   /chats/:id/messages/:id/read - Отметить как прочитанное
POST   /chats/:id/messages/:id/upload - Загрузить изображение
```

#### Уведомления (`/notifications`)
```
GET    /notifications          - Список уведомлений
PUT    /notifications/:id/read - Отметить как прочитанное
PUT    /notifications/read-all  - Отметить все как прочитанные
GET    /notifications/unread-count - Количество непрочитанных
```

#### Поиск (`/search`)
```
GET    /search?q=              - Универсальный поиск
GET    /search/users?q=         - Поиск пользователей
GET    /search/posts?q=        - Поиск постов
GET    /search/classifieds?q=  - Поиск объявлений
```

#### Модерация (`/moderation`)
```
POST   /reports                - Пожаловаться
GET    /reports                 - Список жалоб (админ)
PUT    /reports/:id/resolve    - Решить жалобу (админ)
```

## 3. Структура базы данных

### Таблицы:

#### users
- id (UUID, PK)
- email (VARCHAR, UNIQUE)
- password_hash (VARCHAR)
- name (VARCHAR)
- state (VARCHAR)
- avatar_url (VARCHAR)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)

#### posts
- id (UUID, PK)
- user_id (UUID, FK -> users.id)
- content (TEXT)
- image_urls (JSONB)
- like_count (INTEGER, default 0)
- comment_count (INTEGER, default 0)
- repost_count (INTEGER, default 0)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
- deleted_at (TIMESTAMP, nullable)

#### post_likes
- id (UUID, PK)
- post_id (UUID, FK -> posts.id)
- user_id (UUID, FK -> users.id)
- created_at (TIMESTAMP)
- UNIQUE(post_id, user_id)

#### comments
- id (UUID, PK)
- post_id (UUID, FK -> posts.id)
- user_id (UUID, FK -> users.id)
- text (TEXT)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
- deleted_at (TIMESTAMP, nullable)

#### classifieds
- id (UUID, PK)
- user_id (UUID, FK -> users.id)
- community_id (VARCHAR)
- category (VARCHAR)
- title (VARCHAR)
- description (TEXT)
- image_urls (JSONB)
- state (VARCHAR)
- is_promoted (BOOLEAN)
- created_at (TIMESTAMP)
- expires_at (TIMESTAMP)
- updated_at (TIMESTAMP)
- deleted_at (TIMESTAMP, nullable)

#### companies
- id (UUID, PK)
- user_id (UUID, FK -> users.id)
- community_id (VARCHAR)
- name (VARCHAR)
- category (VARCHAR)
- description (TEXT)
- logo_url (VARCHAR)
- state (VARCHAR)
- city (VARCHAR)
- phone (VARCHAR)
- whatsapp (VARCHAR)
- telegram (VARCHAR)
- is_premium (BOOLEAN)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)

#### follows
- id (UUID, PK)
- follower_id (UUID, FK -> users.id)
- following_id (UUID, FK -> users.id)
- created_at (TIMESTAMP)
- UNIQUE(follower_id, following_id)

#### blocks
- id (UUID, PK)
- blocker_id (UUID, FK -> users.id)
- blocked_id (UUID, FK -> users.id)
- created_at (TIMESTAMP)
- UNIQUE(blocker_id, blocked_id)

#### bookmarks
- id (UUID, PK)
- user_id (UUID, FK -> users.id)
- post_id (UUID, FK -> posts.id)
- created_at (TIMESTAMP)
- UNIQUE(user_id, post_id)

#### notifications
- id (UUID, PK)
- user_id (UUID, FK -> users.id)
- type (VARCHAR) - 'like', 'comment', 'follow', 'mention', etc.
- related_user_id (UUID, FK -> users.id, nullable)
- related_post_id (UUID, FK -> posts.id, nullable)
- message (TEXT)
- is_read (BOOLEAN, default false)
- created_at (TIMESTAMP)

#### messages
- id (UUID, PK)
- chat_id (UUID)
- sender_id (UUID, FK -> users.id)
- text (TEXT)
- image_url (VARCHAR, nullable)
- is_read (BOOLEAN, default false)
- created_at (TIMESTAMP)

#### chats
- id (UUID, PK)
- user1_id (UUID, FK -> users.id)
- user2_id (UUID, FK -> users.id)
- last_message_id (UUID, FK -> messages.id, nullable)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
- UNIQUE(user1_id, user2_id)

#### reports
- id (UUID, PK)
- reporter_id (UUID, FK -> users.id)
- target_type (VARCHAR) - 'post', 'classified', 'user'
- target_id (UUID)
- type (VARCHAR) - 'spam', 'harassment', etc.
- reason (TEXT, nullable)
- is_resolved (BOOLEAN, default false)
- created_at (TIMESTAMP)

## 4. Пошаговый план реализации

### Этап 1: Настройка инфраструктуры (1-2 дня)
- [ ] Создать проект на GitHub
- [ ] Настроить базу данных PostgreSQL (локально или в облаке)
- [ ] Настроить Redis (для кэша и сессий)
- [ ] Настроить файловое хранилище (S3/Cloudinary)
- [ ] Настроить CI/CD (опционально)

### Этап 2: Базовая аутентификация (2-3 дня)
- [ ] Реализовать регистрацию/логин
- [ ] JWT токены (access + refresh)
- [ ] Middleware для проверки токенов
- [ ] Обновление профиля
- [ ] Загрузка аватара

### Этап 3: Пользователи и подписки (2-3 дня)
- [ ] CRUD для пользователей
- [ ] Система подписок (follow/unfollow)
- [ ] Блокировка пользователей
- [ ] Поиск пользователей
- [ ] Профили пользователей

### Этап 4: Посты и комментарии (3-4 дня)
- [ ] CRUD для постов
- [ ] Лайки постов
- [ ] Репосты
- [ ] Закладки
- [ ] Комментарии (CRUD)
- [ ] Лайки комментариев
- [ ] Фильтрация постов (following/all)

### Этап 5: Объявления и компании (2-3 дня)
- [ ] CRUD для объявлений
- [ ] Категории объявлений
- [ ] Фильтры (категория, штат)
- [ ] CRUD для компаний
- [ ] Категории компаний

### Этап 6: Чаты и сообщения (3-4 дня)
- [ ] Создание чатов
- [ ] Отправка сообщений
- [ ] Загрузка изображений в чат
- [ ] Статусы сообщений (отправлено/прочитано)
- [ ] WebSocket для реального времени

### Этап 7: Уведомления (2-3 дня)
- [ ] Создание уведомлений
- [ ] Типы уведомлений
- [ ] Отметка как прочитанное
- [ ] WebSocket для push-уведомлений

### Этап 8: Поиск и модерация (2-3 дня)
- [ ] Универсальный поиск
- [ ] Система жалоб (reports)
- [ ] Админ-панель (опционально)

### Этап 9: Интеграция с Flutter (3-5 дней)
- [ ] Создать API клиент в Flutter
- [ ] Заменить все репозитории на API вызовы
- [ ] Обработка ошибок
- [ ] Кэширование данных
- [ ] Offline режим (опционально)

### Этап 10: Тестирование и оптимизация (2-3 дня)
- [ ] Unit тесты
- [ ] Integration тесты
- [ ] Нагрузочное тестирование
- [ ] Оптимизация запросов
- [ ] Индексы в БД

## 5. Интеграция с Flutter

### Необходимые пакеты:
```yaml
dependencies:
  http: ^1.1.0          # HTTP клиент
  dio: ^5.4.0          # Альтернатива http (более функциональный)
  json_annotation: ^4.8.1
  json_serializable: ^6.7.1
  shared_preferences: ^2.2.2  # Уже есть
  connectivity_plus: ^5.0.2   # Проверка интернета
```

### Структура API клиента:
```
lib/
  core/
    api/
      api_client.dart       # Базовый HTTP клиент
      api_endpoints.dart     # Константы эндпоинтов
      api_interceptor.dart   # Обработка токенов и ошибок
  features/
    auth/
      auth_api_service.dart
    feed/
      post_api_service.dart
    ...
```

### Пример API клиента:
```dart
class ApiClient {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.kg-us.com/v1',
    headers: {'Content-Type': 'application/json'},
  ));

  Future<void> _addAuthToken() async {
    final token = await AuthStorage.getToken();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<Response> get(String path) async {
    await _addAuthToken();
    return _dio.get(path);
  }

  Future<Response> post(String path, {dynamic data}) async {
    await _addAuthToken();
    return _dio.post(path, data: data);
  }
  // ... другие методы
}
```

## 6. Безопасность

- [ ] Валидация всех входных данных
- [ ] Rate limiting (защита от спама)
- [ ] CORS настройки
- [ ] Хеширование паролей (bcrypt)
- [ ] SQL injection защита (ORM/параметризованные запросы)
- [ ] XSS защита
- [ ] HTTPS обязательно
- [ ] Валидация файлов (размер, тип)

## 7. Деплой

### Варианты:
1. **Heroku** - простой, но дорогой
2. **Railway** - хороший баланс
3. **AWS EC2** - полный контроль
4. **Google Cloud Run** - serverless
5. **DigitalOcean** - простой VPS

### Рекомендация: Railway или Render
- Простой деплой из GitHub
- Автоматический HTTPS
- База данных включена
- Хорошая документация

## 8. Мониторинг и логирование

- [ ] Логирование всех запросов
- [ ] Мониторинг ошибок (Sentry)
- [ ] Метрики производительности
- [ ] Алерты при проблемах

## 9. Дополнительные функции (будущее)

- [ ] Push-уведомления (Firebase Cloud Messaging)
- [ ] Email уведомления
- [ ] Аналитика
- [ ] Экспорт данных
- [ ] Админ-панель
- [ ] Модерация контента
- [ ] Платежи (Stripe) для Premium

## 10. Следующие шаги

1. **Выберите технологический стек** (Node.js или Python)
2. **Создайте репозиторий для бэкенда**
3. **Настройте базу данных** (PostgreSQL)
4. **Начните с аутентификации** - это основа всего
5. **Постепенно мигрируйте функции** из Flutter на API

### Рекомендуемый порядок:
1. Auth → Users → Posts → Comments
2. Затем: Classifieds → Companies
3. Затем: Chats → Notifications
4. В конце: Search → Moderation

---

**Время разработки**: ~3-4 недели для MVP
**Сложность**: Средняя
**Рекомендуемый опыт**: Знание Node.js/Python, SQL, REST API

