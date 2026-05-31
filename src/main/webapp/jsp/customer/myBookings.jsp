<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Мои бронирования</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .review-inline {
            background: #fff8e1;
            border-radius: 8px;
            padding: 14px;
            margin-top: 12px;
            border-left: 4px solid #f57f17;
        }
        .review-done {
            background: #e8f5e9;
            border-radius: 8px;
            padding: 14px;
            margin-top: 12px;
            border-left: 4px solid #2e7d32;
        }
        .star-rating-sm { display:flex; flex-direction:row-reverse; gap:2px; margin:8px 0; }
        .star-rating-sm input { display:none; }
        .star-rating-sm label { font-size:24px; cursor:pointer; color:#ddd; }
        .star-rating-sm input:checked ~ label,
        .star-rating-sm label:hover,
        .star-rating-sm label:hover ~ label { color:#f57f17; }

        .stars-display { color:#f57f17; font-size:20px; }
        .booking-card {
            background: white;
            border-radius: 12px;
            padding: 20px;
            margin-bottom: 16px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.07);
        }
        .booking-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            flex-wrap: wrap;
            gap: 12px;
        }
    </style>
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/search">🏨 HotelBook</a>
    <div>
        <a href="${pageContext.request.contextPath}/search">Поиск</a>
        <a href="${pageContext.request.contextPath}/logout">Выйти</a>
    </div>
</nav>
<div class="container">
    <h2>Мои бронирования</h2>

    <c:if test="${param.success != null}">
        <div class="alert success">✅ Бронирование №${param.success} успешно создано!</div>
    </c:if>
    <c:if test="${param.reviewDone == '1'}">
        <div class="alert success">⭐ Спасибо за ваш отзыв!</div>
    </c:if>

    <c:choose>
        <c:when test="${empty bookings}">
            <div class="alert">
                У вас ещё нет бронирований.
                <a href="${pageContext.request.contextPath}/search">Найти отель</a>
            </div>
        </c:when>
        <c:otherwise>
            <c:forEach var="b" items="${bookings}">
                <div class="booking-card">
                    <div class="booking-header">
                        <div>
                            <h3 style="margin-bottom:6px;">
                                ${b.hotelName}
                                <span style="color:#888; font-size:14px; font-weight:normal;">
                                    — ${b.hotelCity}
                                </span>
                            </h3>
                            <p>
                                🚪 ${b.roomType}
                                <c:if test="${not empty b.roomNumber}"> | №${b.roomNumber}</c:if>
                            </p>
                            <p>📅 ${b.checkIn} → ${b.checkOut}</p>
                            <p>💰 <strong>${b.totalPrice} Br</strong></p>
                            <p>
                                Бронь №${b.id} &nbsp;|&nbsp;
                                <span class="status status-${b.status.toLowerCase()}">${b.status}</span>
                            </p>
                        </div>
                        <div>
                            <c:if test="${b.status == 'CONFIRMED'}">
                                <form method="post"
                                      action="${pageContext.request.contextPath}/customer/bookings"
                                      onsubmit="return confirm('Отменить бронирование?')">
                                    <input type="hidden" name="action"    value="cancel">
                                    <input type="hidden" name="bookingId" value="${b.id}">
                                    <button type="submit" class="btn btn-danger btn-sm">
                                        Отменить
                                    </button>
                                </form>
                            </c:if>
                        </div>
                    </div>

                    <%-- Блок отзыва — только если наступил день заезда и бронь не отменена --%>
                    <c:if test="${reviewableHotelIds != null
                                  && reviewableHotelIds.contains(b.hotelId)
                                  && b.status != 'CANCELLED'}">

                        <c:set var="existingReview" value="${customerReviews[b.hotelId]}"/>

                        <c:choose>
                            <%-- Отзыв УЖЕ оставлен — показываем его и кнопку изменить --%>
                            <c:when test="${existingReview != null}">
                                <div class="review-done" id="review-done-${b.id}">
                                    <div style="display:flex; justify-content:space-between; align-items:center;">
                                        <strong>✅ Ваш отзыв об отеле</strong>
                                        <button class="btn btn-secondary btn-sm"
                                                onclick="toggleEditForm(${b.id})">
                                            ✏ Изменить
                                        </button>
                                    </div>
                                    <div class="stars-display" style="margin:6px 0;">
                                        <c:forEach begin="1" end="${existingReview.rating}">★</c:forEach>
                                        <c:forEach begin="${existingReview.rating + 1}" end="5">☆</c:forEach>
                                        <span style="font-size:14px; color:#555;">
                                            ${existingReview.rating}/5
                                        </span>
                                    </div>
                                    <p style="color:#555; font-size:14px;">${existingReview.comment}</p>
                                </div>

                                <%-- Форма редактирования — скрыта по умолчанию --%>
                                <div class="review-inline" id="edit-form-${b.id}" style="display:none;">
                                    <strong>✏ Изменить отзыв</strong>
                                    <form method="post"
                                          action="${pageContext.request.contextPath}/review"
                                          style="margin-top:8px;">
                                        <input type="hidden" name="hotelId"  value="${b.hotelId}">
                                        <input type="hidden" name="fromPage" value="bookings">
                                        <div class="star-rating-sm">
                                            <input type="radio" id="e5-${b.id}" name="rating" value="5"
                                                   ${existingReview.rating == 5 ? 'checked' : ''}>
                                            <label for="e5-${b.id}">★</label>
                                            <input type="radio" id="e4-${b.id}" name="rating" value="4"
                                                   ${existingReview.rating == 4 ? 'checked' : ''}>
                                            <label for="e4-${b.id}">★</label>
                                            <input type="radio" id="e3-${b.id}" name="rating" value="3"
                                                   ${existingReview.rating == 3 ? 'checked' : ''}>
                                            <label for="e3-${b.id}">★</label>
                                            <input type="radio" id="e2-${b.id}" name="rating" value="2"
                                                   ${existingReview.rating == 2 ? 'checked' : ''}>
                                            <label for="e2-${b.id}">★</label>
                                            <input type="radio" id="e1-${b.id}" name="rating" value="1"
                                                   ${existingReview.rating == 1 ? 'checked' : ''}>
                                            <label for="e1-${b.id}">★</label>
                                        </div>
                                        <div class="form-group" style="margin-top:8px;">
                                            <textarea name="comment" rows="2"
                                                      style="width:100%;">${existingReview.comment}</textarea>
                                        </div>
                                        <div style="display:flex; gap:8px;">
                                            <button type="submit" class="btn btn-primary btn-sm">
                                                Сохранить
                                            </button>
                                            <button type="button" class="btn btn-secondary btn-sm"
                                                    onclick="toggleEditForm(${b.id})">
                                                Отмена
                                            </button>
                                        </div>
                                    </form>
                                </div>
                            </c:when>

                            <%-- Отзыв ЕЩЁ НЕ оставлен — показываем форму --%>
                            <c:otherwise>
                                <div class="review-inline">
                                    <strong>⭐ Оставить отзыв об отеле</strong>
                                    <form method="post"
                                          action="${pageContext.request.contextPath}/review"
                                          style="margin-top:8px;">
                                        <input type="hidden" name="hotelId"  value="${b.hotelId}">
                                        <input type="hidden" name="fromPage" value="bookings">
                                        <div class="star-rating-sm">
                                            <input type="radio" id="r5-${b.id}" name="rating" value="5">
                                            <label for="r5-${b.id}">★</label>
                                            <input type="radio" id="r4-${b.id}" name="rating" value="4">
                                            <label for="r4-${b.id}">★</label>
                                            <input type="radio" id="r3-${b.id}" name="rating" value="3">
                                            <label for="r3-${b.id}">★</label>
                                            <input type="radio" id="r2-${b.id}" name="rating" value="2">
                                            <label for="r2-${b.id}">★</label>
                                            <input type="radio" id="r1-${b.id}" name="rating" value="1">
                                            <label for="r1-${b.id}">★</label>
                                        </div>
                                        <div class="form-group" style="margin-top:8px;">
                                            <textarea name="comment" rows="2"
                                                      placeholder="Расскажите о своём опыте..."
                                                      style="width:100%;"></textarea>
                                        </div>
                                        <button type="submit" class="btn btn-primary btn-sm">
                                            Отправить отзыв
                                        </button>
                                    </form>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </c:if>
                </div>
            </c:forEach>
        </c:otherwise>
    </c:choose>
</div>

<script>
function toggleEditForm(bookingId) {
    const doneBlock = document.getElementById('review-done-' + bookingId);
    const editForm  = document.getElementById('edit-form-'   + bookingId);
    const doneVisible = doneBlock.style.display !== 'none';
    doneBlock.style.display = doneVisible ? 'none'  : 'block';
    editForm.style.display  = doneVisible ? 'block' : 'none';
}
</script>
</body>
</html>