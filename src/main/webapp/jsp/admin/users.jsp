<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Пользователи — Администратор</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="#">🏨 HotelBook — Администратор</a>
    <div>
        <a href="${pageContext.request.contextPath}/admin/hotels">Отели</a>
        <a href="${pageContext.request.contextPath}/admin/users">Пользователи</a>
        <a href="${pageContext.request.contextPath}/logout">Выйти</a>
    </div>
</nav>
<div class="container">
    <h2>Все пользователи</h2>
    <table class="data-table">
        <thead>
            <tr><th>ID</th><th>Имя</th><th>Email</th><th>Роль</th><th>Статус</th><th>Действие</th></tr>
        </thead>
        <tbody>
            <c:forEach var="u" items="${users}">
                <tr>
                    <td>${u.id}</td>
                    <td>${u.fullName}</td>
                    <td>${u.email}</td>
                    <td>
                        <%-- Роль на русском --%>
                        <c:choose>
                            <c:when test="${u.role == 'ADMIN'}">
                                <span class="tag" style="background:#fff3e0;color:#e65100;">Администратор</span>
                            </c:when>
                            <c:when test="${u.role == 'SUPPLIER'}">
                                <span class="tag" style="background:#e8f5e9;color:#2e7d32;">Поставщик</span>
                            </c:when>
                            <c:otherwise>
                                <span class="tag" style="background:#e3f2fd;color:#1565c0;">Клиент</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <%-- Статус на русском --%>
                        <c:choose>
                            <c:when test="${u.active}">
                                <span class="status status-confirmed">Активен</span>
                            </c:when>
                            <c:otherwise>
                                <span class="status status-cancelled">Заблокирован</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <div class="table-actions">
                            <c:if test="${u.role != 'ADMIN'}">
                                <form method="post" action="${pageContext.request.contextPath}/admin/users">
                                    <input type="hidden" name="userId" value="${u.id}">
                                    <c:choose>
                                        <c:when test="${u.active}">
                                            <input type="hidden" name="action" value="block">
                                            <button type="submit" class="btn btn-danger btn-sm">Заблокировать</button>
                                        </c:when>
                                        <c:otherwise>
                                            <input type="hidden" name="action" value="unblock">
                                            <button type="submit" class="btn btn-success btn-sm">Разблокировать</button>
                                        </c:otherwise>
                                    </c:choose>
                                </form>
                            </c:if>
                        </div>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</div>
</body>
</html>