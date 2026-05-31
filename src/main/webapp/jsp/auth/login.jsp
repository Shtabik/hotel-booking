<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Вход — HotelBook</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=4">
</head>
<body>
<div class="container">
    <div class="auth-box">
        <h2>🏨 HotelBook</h2>

        <c:if test="${param.blocked == 'true'}">
            <div class="alert error">⛔ Ваш аккаунт заблокирован администратором.</div>
        </c:if>
        <% if (request.getAttribute("error") != null) { %>
            <div class="alert error">${error}</div>
        <% } %>
        <c:if test="${param.registered == 'true'}">
            <div class="alert success">✅ Регистрация прошла успешно! Войдите.</div>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/login">
            <div class="form-group">
                <label>Email</label>
                <input type="email" name="email" required placeholder="your@email.com">
            </div>
            <div class="form-group">
                <label>Пароль</label>
                <input type="password" name="password" required placeholder="••••••">
            </div>
            <button type="submit" class="btn btn-primary btn-full">Войти</button>
        </form>

        <p class="text-center" style="margin-top:12px;">
            Нет аккаунта?
            <a href="${pageContext.request.contextPath}/register">Зарегистрироваться</a>
        </p>

        <%-- Разделитель --%>
        <div style="display:flex; align-items:center; gap:10px; margin:16px 0;">
            <div style="flex:1; height:1px; background:var(--border);"></div>
            <span style="color:var(--text-muted); font-size:13px;">или</span>
            <div style="flex:1; height:1px; background:var(--border);"></div>
        </div>

        <%-- Кнопка гостя --%>
        <a href="${pageContext.request.contextPath}/search"
           class="btn btn-secondary btn-full"
           style="text-align:center; display:flex; justify-content:center;">
            🔍 Продолжить без входа
        </a>
        <p style="text-align:center; font-size:12px; color:var(--text-muted); margin-top:8px;">
            Поиск и просмотр отелей — бесплатно и без регистрации
        </p>
    </div>
</div>
</body>
</html>