# 🏨 Hotel Booking Service

Веб-приложение для бронирования отелей, разработанное на Java.

## Технологии
- **Backend:** Java 17, Jakarta Servlet 6.0, JSP, JSTL
- **Database:** PostgreSQL 15 (Docker)
- **Build:** Apache Maven
- **Server:** Apache Tomcat 10.1

## Роли пользователей
| Роль | Возможности                                   |
|------|-----------------------------------------------|
| Гость | Поиск и просмотр отелей                       |
| Клиент | Поиск, просмотр отелей, бронирование и отзывы |
| Поставщик | Управление отелями и номерами                 |
| Администратор | Модерация, управление пользователями          |

## Запуск

### 1. Запустить PostgreSQL
```bash
docker run --name postgres-hotel \
  -e POSTGRES_USER=hotel_user \
  -e POSTGRES_PASSWORD=hotel_pass \
  -e POSTGRES_DB=hoteldb \
  -p 5432:5432 -d postgres:15
```

### 2. Создать таблицы
Выполнить SQL-скрипт из файла `sql/schema.sql` в DBeaver.

### 3. Собрать и запустить
```bash
mvn clean package
# Скопировать target/hotel-booking.war в webapps/ Tomcat
# Запустить Tomcat: bin/startup.bat
```

### 4. Открыть
```
http://localhost:8080/hotel-booking
```