<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Номера — ${hotel.name}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=4">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/supplier/hotels">← Мои отели</a>
    <div>
        <a href="${pageContext.request.contextPath}/supplier/edit-hotel?hotelId=${hotel.id}">
            ✏ Редактировать отель
        </a>
        <a href="${pageContext.request.contextPath}/logout">Выйти</a>
    </div>
</nav>
<div class="container">
    <h2>Номера: ${hotel.name}</h2>
    <p style="margin-bottom:16px;">
        Статус:
        <span class="status status-${hotel.status.toLowerCase()}">${hotel.status}</span>
    </p>

    <%-- Форма добавления номера --%>
    <div class="card">
        <h3>Добавить номер</h3>
        <form method="post" action="${pageContext.request.contextPath}/supplier/rooms">
            <input type="hidden" name="action"  value="add">
            <input type="hidden" name="hotelId" value="${hotel.id}">
            <div class="form-row">
                <div class="form-group">
                    <label>Номер комнаты (на двери)</label>
                    <input type="text" name="roomNumber" required
                           placeholder="101" maxlength="10"
                           style="font-size:18px; font-weight:bold; text-align:center;">
                </div>
                <div class="form-group">
                    <label>Тип номера</label>
                    <select name="roomType" required>
                        <option value="" disabled selected>Выберите тип</option>
                        <c:forEach var="type" items="${roomTypes}">
                            <option value="${type}">${type}</option>
                        </c:forEach>
                    </select>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Цена за ночь (Br)</label>
                    <input type="number" name="pricePerNight"
                           min="1" required step="0.01" placeholder="80.00">
                </div>
                <div class="form-group">
                    <label>Макс. гостей</label>
                    <input type="number" name="maxGuests"
                           min="1" max="10" required placeholder="2">
                </div>
            </div>
            <div class="form-group">
                <label>Описание</label>
                <textarea name="description" rows="2"
                          placeholder="Двуспальная кровать, вид на город..."></textarea>
            </div>
            <button type="submit" class="btn btn-primary">Добавить номер</button>
        </form>
    </div>

    <%-- Список номеров с фото --%>
    <c:if test="${empty rooms}">
        <div class="alert">Номеров пока нет. Добавьте первый выше.</div>
    </c:if>

    <c:forEach var="r" items="${rooms}">
        <div class="card" id="room-${r.id}">
            <div style="display:flex; justify-content:space-between; align-items:center;
                        flex-wrap:wrap; gap:10px;">
                <h3>
                    <span style="background:var(--primary-dark); color:white;
                                 padding:2px 12px; border-radius:6px; margin-right:8px;">
                        №${r.roomNumber}
                    </span>
                    ${r.roomType}
                    <span style="font-size:14px; font-weight:normal; color:var(--text-muted);">
                        — ${r.pricePerNight} Br/ночь | макс. ${r.maxGuests} чел.
                    </span>
                </h3>
                <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
                    <%-- Кнопка редактирования --%>
                    <a href="${pageContext.request.contextPath}/supplier/edit-room?roomId=${r.id}"
                       class="btn btn-primary btn-sm">✏ Редактировать</a>

                    <%-- Кнопка удаления --%>
                    <form method="post" action="${pageContext.request.contextPath}/supplier/rooms"
                          onsubmit="return confirm('Удалить номер ${r.roomNumber}?')">
                        <input type="hidden" name="action"  value="delete">
                        <input type="hidden" name="hotelId" value="${hotel.id}">
                        <input type="hidden" name="roomId"  value="${r.id}">
                        <button type="submit" class="btn btn-danger btn-sm">🗑 Удалить номер</button>
                    </form>
                </div>
            </div>

            <%-- Фото номера --%>
            <div style="margin-top:12px;">
                <strong style="font-size:13px; color:var(--text-muted);">
                    📷 Фотографии номера
                </strong>
                <div class="image-grid" style="margin:8px 0;">
                    <c:forEach var="img" items="${roomImages[r.id]}">
                        <div class="image-thumb">
                            <img src="${pageContext.request.contextPath}/images/${img[1]}"
                                 alt="фото">
                            <form method="post"
                                  action="${pageContext.request.contextPath}/supplier/room-images">
                                <input type="hidden" name="action"  value="delete">
                                <input type="hidden" name="hotelId" value="${hotel.id}">
                                <input type="hidden" name="roomId"  value="${r.id}">
                                <input type="hidden" name="imageId" value="${img[0]}">
                                <button type="submit" class="del-btn"
                                        onclick="return confirm('Удалить фото?')">✕</button>
                            </form>
                        </div>
                    </c:forEach>
                </div>
                <form method="post" enctype="multipart/form-data"
                      action="${pageContext.request.contextPath}/supplier/room-images">
                    <input type="hidden" name="action"  value="upload">
                    <input type="hidden" name="hotelId" value="${hotel.id}">
                    <input type="hidden" name="roomId"  value="${r.id}">
                    <div style="display:flex; gap:10px; align-items:flex-end;">
                        <div class="form-group" style="flex:1; margin:0;">
                            <input type="file" name="files" multiple accept="image/*"
                                   style="height:auto; padding:6px;">
                        </div>
                        <button type="submit" class="btn btn-secondary btn-sm">
                            Загрузить фото
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </c:forEach>
</div>
</body>
</html>