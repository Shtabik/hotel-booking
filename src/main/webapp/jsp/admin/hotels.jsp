<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Отели — Администратор</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .delete-request { background:#fff8e1; border-left:4px solid #f57f17; }
    </style>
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
    <h2>Управление отелями</h2>
    <table class="data-table">
        <thead>
            <tr><th>Название</th><th>Город</th><th>Поставщик</th><th>Статус</th><th>Действия</th></tr>
        </thead>
        <tbody>
            <c:forEach var="h" items="${hotels}">
                <tr class="${h.deleteRequested ? 'delete-request' : ''}">
                    <td>
                        ${h.name}
                        <c:if test="${h.deleteRequested}">
                            <span style="color:#f57f17; font-size:12px; display:block;">
                                ⚠ Запрос на удаление
                            </span>
                        </c:if>
                    </td>
                    <td>${h.city}</td>
                    <td>${h.supplierName}</td>
                    <td><span class="status status-${h.status.toLowerCase()}">${h.status}</span></td>
                    <td>
                        <div class="table-actions">
                            <c:choose>
                                <c:when test="${h.deleteRequested}">
                                    <form method="post" action="${pageContext.request.contextPath}/admin/hotels"
                                          onsubmit="return confirm('Удалить отель «${h.name}» навсегда?')">
                                        <input type="hidden" name="hotelId" value="${h.id}">
                                        <input type="hidden" name="action"  value="approveDelete">
                                        <button type="submit" class="btn btn-danger btn-sm">✓ Удалить</button>
                                    </form>
                                    <form method="post" action="${pageContext.request.contextPath}/admin/hotels">
                                        <input type="hidden" name="hotelId" value="${h.id}">
                                        <input type="hidden" name="action"  value="rejectDelete">
                                        <button type="submit" class="btn btn-secondary btn-sm">✗ Отклонить</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <c:if test="${h.status != 'ACTIVE'}">
                                        <form method="post" action="${pageContext.request.contextPath}/admin/hotels">
                                            <input type="hidden" name="hotelId" value="${h.id}">
                                            <input type="hidden" name="action"  value="approve">
                                            <button type="submit" class="btn btn-success btn-sm">Одобрить</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${h.status != 'REJECTED'}">
                                        <form method="post" action="${pageContext.request.contextPath}/admin/hotels">
                                            <input type="hidden" name="hotelId" value="${h.id}">
                                            <input type="hidden" name="action"  value="reject">
                                            <button type="submit" class="btn btn-danger btn-sm">Отклонить</button>
                                        </form>
                                    </c:if>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</div>
</body>
</html>