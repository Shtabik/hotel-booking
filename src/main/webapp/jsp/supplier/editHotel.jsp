<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c"  uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Редактировать — ${hotel.name}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=4">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/supplier/hotels">← Мои отели</a>
    <div>
        <a href="${pageContext.request.contextPath}/supplier/hotels">Все отели</a>
        <a href="${pageContext.request.contextPath}/logout">Выйти</a>
    </div>
</nav>
<div class="container">
    <h2>✏ Редактировать: ${hotel.name}</h2>

    <c:if test="${param.saved == '1'}">
        <div class="alert success">✅ Изменения сохранены!</div>
    </c:if>

    <%-- Основная информация --%>
    <div class="card">
        <h3>📋 Основная информация</h3>
        <form method="post" action="${pageContext.request.contextPath}/supplier/edit-hotel">
            <input type="hidden" name="action"  value="update">
            <input type="hidden" name="hotelId" value="${hotel.id}">
            <div class="form-row">
                <div class="form-group">
                    <label>Название отеля</label>
                    <input type="text" name="name" value="${hotel.name}" required>
                </div>
                <div class="form-group">
                    <label>Город</label>
                    <input type="text" name="city" value="${hotel.city}" required>
                </div>
            </div>
            <div class="form-group">
                <label>Адрес</label>
                <input type="text" name="address" value="${hotel.address}" required>
            </div>
            <div class="form-group">
                <label>Описание</label>
                <textarea name="description" rows="4">${hotel.description}</textarea>
            </div>
            <div class="form-group">
                <label>Удобства</label>
                <div class="amenities-check">
                    <c:forEach var="amenity" items="${amenitiesList}">
                        <label class="check-label">
                            <%-- fn:contains вместо метода --%>
                            <input type="checkbox" name="amenities" value="${amenity}"
                                <c:if test="${fn:contains(hotel.amenities, amenity)}">checked</c:if>>
                            ${amenity}
                        </label>
                    </c:forEach>
                </div>
            </div>
            <button type="submit" class="btn btn-primary">💾 Сохранить изменения</button>
        </form>
    </div>

    <%-- Фотографии отеля --%>
    <div class="card" id="photos">
        <h3>📷 Фотографии отеля</h3>
        <c:choose>
            <c:when test="${empty hotelImages}">
                <p style="color:var(--text-muted); margin-bottom:12px;">
                    Фотографий пока нет.
                </p>
            </c:when>
            <c:otherwise>
                <div class="image-grid" style="margin-bottom:16px;">
                    <c:forEach var="img" items="${hotelImages}">
                        <div class="image-thumb">
                            <img src="${pageContext.request.contextPath}/images/${img[1]}"
                                 alt="фото">
                            <form method="post"
                                  action="${pageContext.request.contextPath}/supplier/edit-hotel">
                                <input type="hidden" name="action"  value="deleteImage">
                                <input type="hidden" name="hotelId" value="${hotel.id}">
                                <input type="hidden" name="imageId" value="${img[0]}">
                                <button type="submit" class="del-btn"
                                        onclick="return confirm('Удалить фото?')">✕</button>
                            </form>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
        <form method="post" enctype="multipart/form-data"
              action="${pageContext.request.contextPath}/supplier/edit-hotel">
            <input type="hidden" name="action"  value="uploadImage">
            <input type="hidden" name="hotelId" value="${hotel.id}">
            <div style="display:flex; gap:10px; align-items:flex-end;">
                <div class="form-group" style="flex:1; margin:0;">
                    <label>Добавить фото (можно несколько, до 5 МБ)</label>
                    <input type="file" name="files" multiple accept="image/*"
                           style="height:auto; padding:6px;">
                </div>
                <button type="submit" class="btn btn-primary">Загрузить</button>
            </div>
        </form>
    </div>

    <div style="display:flex; gap:10px; margin-top:8px;">
        <a href="${pageContext.request.contextPath}/supplier/rooms?hotelId=${hotel.id}"
           class="btn btn-secondary">🚪 Управление номерами</a>
        <a href="${pageContext.request.contextPath}/supplier/hotels"
           class="btn btn-secondary">← Назад к отелям</a>
    </div>
</div>
</body>
</html>