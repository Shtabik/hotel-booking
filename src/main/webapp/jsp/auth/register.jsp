<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Регистрация — Hotel Booking</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
    <div class="auth-box">
        <h2>Регистрация</h2>
        <% if (request.getAttribute("error") != null) { %>
            <div class="alert error">${error}</div>
        <% } %>
        <form method="post" action="${pageContext.request.contextPath}/register">
            <div class="form-group">
                <label>Имя</label>
                <input type="text" name="firstName" required placeholder="Иван">
            </div>
            <div class="form-group">
                <label>Фамилия</label>
                <input type="text" name="lastName" required placeholder="Иванов">
            </div>
            <div class="form-group">
                <label>Email</label>
                <input type="email" name="email" required placeholder="your@email.com">
            </div>
            <div class="form-group">
                <label>Пароль (минимум 6 символов)</label>
                <input type="password" name="password" required minlength="6">
            </div>
            <div class="form-group">
                <label>Роль</label>
                <select name="role">
                    <option value="CUSTOMER">Клиент (бронирование отелей)</option>
                    <option value="SUPPLIER">Поставщик (управление отелями)</option>
                </select>
            </div>
            <button type="submit" class="btn btn-primary btn-full">Зарегистрироваться</button>
        </form>
        <p class="text-center">Уже есть аккаунт? <a href="${pageContext.request.contextPath}/login">Войти</a></p>
    </div>
</div>
</body>
</html>