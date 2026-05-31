<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Подтверждение бронирования</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/search">🏨 HotelBook</a>
    <div>
        <a href="${pageContext.request.contextPath}/customer/bookings">Мои брони</a>
        <a href="${pageContext.request.contextPath}/logout">Выйти</a>
    </div>
</nav>
<div class="container">
    <div class="confirm-box">
        <h2>Подтверждение бронирования</h2>

        <c:if test="${error != null}">
            <div class="alert error">${error}</div>
            <a href="javascript:history.back()" class="btn btn-secondary btn-full">← Назад</a>
        </c:if>

        <c:if test="${room != null && error == null}">
            <div class="booking-summary">
                <h3>Детали заказа</h3>
                <table class="info-table">
                    <tr>
                        <td>Отель:</td>
                        <td><strong>${room.hotelName}</strong></td>
                    </tr>
                    <tr>
                        <td>Тип номера:</td>
                        <td>${room.roomType}</td>
                    </tr>
                    <c:if test="${not empty room.roomNumber}">
                        <tr>
                            <td>Номер комнаты:</td>
                            <td><strong>№ ${room.roomNumber}</strong></td>
                        </tr>
                    </c:if>
                    <tr>
                        <td>Макс. гостей:</td>
                        <td>${room.maxGuests}</td>
                    </tr>
                    <tr>
                        <td>Дата заезда:</td>
                        <td>${checkIn}</td>
                    </tr>
                    <tr>
                        <td>Дата выезда:</td>
                        <td>${checkOut}</td>
                    </tr>
                    <tr>
                        <td>Количество ночей:</td>
                        <td>${nights}</td>
                    </tr>
                    <tr>
                        <td>Цена за ночь:</td>
                        <td>${room.pricePerNight} Br</td>
                    </tr>
                    <tr>
                        <td><strong>Итого:</strong></td>
                        <td><strong style="font-size:20px; color:#1a73e8;">${total} Br</strong></td>
                    </tr>
                </table>
            </div>

            <form method="post" action="${pageContext.request.contextPath}/booking">
                <input type="hidden" name="roomId"   value="${room.id}">
                <input type="hidden" name="checkIn"  value="${checkIn}">
                <input type="hidden" name="checkOut" value="${checkOut}">
                <button type="submit" class="btn btn-primary btn-full">
                    ✅ Подтвердить бронирование
                </button>
            </form>
            <a href="javascript:history.back()"
               class="btn btn-secondary btn-full" style="margin-top:10px;">← Назад</a>
        </c:if>
    </div>
</div>
</body>
</html>