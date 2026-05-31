<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Редактировать номер — ${room.roomNumber}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=4">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/supplier/hotels">🏨 HotelBook</a>
    <div>
        <a href="${pageContext.request.contextPath}/supplier/rooms?hotelId=${hotel.id}">
            ← Назад к номерам
        </a>
        <a href="${pageContext.request.contextPath}/logout">Выйти</a>
    </div>
</nav>
<div class="container">
    <h2>✏ Редактировать номер</h2>
    <p style="color:var(--text-muted); margin-bottom:20px;">
        Отель: <strong>${hotel.name}</strong>
    </p>

    <c:if test="${param.saved == '1'}">
        <div class="alert success">✅ Изменения сохранены!</div>
    </c:if>

    <div class="card">
        <form method="post" action="${pageContext.request.contextPath}/supplier/edit-room">
            <input type="hidden" name="roomId"  value="${room.id}">
            <input type="hidden" name="hotelId" value="${hotel.id}">

            <div class="form-row">
                <div class="form-group">
                    <label>Номер комнаты (на двери)</label>
                    <input type="text" name="roomNumber"
                           value="${room.roomNumber}" required maxlength="10"
                           style="font-size:22px; font-weight:900; text-align:center;">
                </div>
                <div class="form-group">
                    <label>Тип номера</label>
                    <select name="roomType" required>
                        <c:forEach var="type" items="${roomTypes}">
                            <option value="${type}"
                                ${room.roomType == type ? 'selected' : ''}>
                                ${type}
                            </option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Цена за ночь (Br)</label>
                    <input type="number" name="pricePerNight"
                           value="${room.pricePerNight}"
                           min="1" step="0.01" required>
                </div>
                <div class="form-group">
                    <label>Макс. гостей</label>
                    <input type="number" name="maxGuests"
                           value="${room.maxGuests}"
                           min="1" max="10" required>
                </div>
            </div>

            <div class="form-group">
                <label>Описание</label>
                <textarea name="description" rows="3"
                          placeholder="Двуспальная кровать, вид на город...">${room.description}</textarea>
            </div>

            <div style="display:flex; gap:10px; margin-top:8px;">
                <button type="submit" class="btn btn-primary">
                    💾 Сохранить изменения
                </button>
                <a href="${pageContext.request.contextPath}/supplier/rooms?hotelId=${hotel.id}"
                   class="btn btn-secondary">
                    Отмена
                </a>
            </div>
        </form>
    </div>
</div>
</body>
</html>