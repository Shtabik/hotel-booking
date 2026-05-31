<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Мои отели — Поставщик</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=4">
    <style>
        .hotels-table { width:100%; table-layout:fixed; }
        .hotels-table th, .hotels-table td {
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            vertical-align: middle;
            padding: 10px 12px;
        }
        /* Узкие колонки — название и город не занимают лишнего места */
        .col-name    { width: 9%; }
        .col-city    { width: 7%;  }
        .col-amenity { width: 25%; }
        .col-rating  { width: 7%;  }
        .col-status  { width: 8%;  }
        .col-price   { width: 8%;  }
        .col-actions { width: 36%; } /* Действия получают максимум места */

        .tags-nowrap {
            display: flex;
            flex-wrap: nowrap;
            gap: 3px;
            overflow: hidden;
        }
        /* Кнопки в строку без переноса */
        .hotels-table .table-actions {
            display: flex;
            gap: 5px;
            flex-wrap: nowrap;
            align-items: center;
        }
        .hotels-table .table-actions form { margin: 0; }
    </style>
</head>
<body>
<nav class="navbar">
    <a class="brand" href="#">🏨 HotelBook — Поставщик</a>
    <div><a href="${pageContext.request.contextPath}/logout">Выйти</a></div>
</nav>
<div class="container" style="max-width:1300px;">
    <h2>Мои отели</h2>

    <c:if test="${param.error == 'has_bookings'}">
        <div class="alert error">
            ❌ Нельзя удалить отель с активными бронированиями.
        </div>
    </c:if>

    <%-- Форма добавления с фото --%>
    <div class="card">
        <h3>Добавить новый отель</h3>
        <form method="post"
              enctype="multipart/form-data"
              action="${pageContext.request.contextPath}/supplier/hotels">
            <input type="hidden" name="action" value="add">
            <div class="form-row">
                <div class="form-group">
                    <label>Название</label>
                    <input type="text" name="name" required placeholder="Гранд Отель">
                </div>
                <div class="form-group">
                    <label>Город</label>
                    <input type="text" name="city" required placeholder="Минск">
                </div>
            </div>
            <div class="form-group">
                <label>Адрес</label>
                <input type="text" name="address" required
                       placeholder="пр. Независимости, 1">
            </div>
            <div class="form-group">
                <label>Описание</label>
                <textarea name="description" rows="3"
                          placeholder="Расскажите об отеле..."></textarea>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Удобства</label>
                    <div class="amenities-check">
                        <label class="check-label">
                            <input type="checkbox" name="amenities" value="Wi-Fi"> Wi-Fi
                        </label>
                        <label class="check-label">
                            <input type="checkbox" name="amenities" value="Завтрак"> Завтрак
                        </label>
                        <label class="check-label">
                            <input type="checkbox" name="amenities" value="Бассейн"> Бассейн
                        </label>
                        <label class="check-label">
                            <input type="checkbox" name="amenities" value="Парковка"> Парковка
                        </label>
                        <label class="check-label">
                            <input type="checkbox" name="amenities" value="Спортзал"> Спортзал
                        </label>
                    </div>
                </div>
                <div class="form-group">
                    <label>Фотографии (необязательно)</label>
                    <input type="file" name="photos" multiple accept="image/*"
                           style="height:auto; padding:6px;">
                    <small>Можно добавить позже через «Редактировать»</small>
                </div>
            </div>
            <button type="submit" class="btn btn-primary">Добавить отель</button>
        </form>
    </div>

    <%-- Таблица отелей --%>
    <c:if test="${not empty hotels}">
        <table class="data-table hotels-table">
            <thead>
                <tr>
                    <th class="col-name">Название</th>
                    <th class="col-city">Город</th>
                    <th class="col-amenity">Удобства</th>
                    <th class="col-rating">Рейтинг</th>
                    <th class="col-status">Статус</th>
                    <th class="col-price">Мин. цена</th>
                    <th class="col-actions">Действия</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="h" items="${hotels}">
                    <tr>
                        <td title="${h.name}">${h.name}</td>
                        <td title="${h.city}">${h.city}</td>
                        <td>
                            <div class="tags-nowrap">
                                <c:forEach var="a" items="${h.amenitiesArray}">
                                    <span class="tag">${a}</span>
                                </c:forEach>
                            </div>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${h.rating > 0}">
                                    ⭐ ${h.rating}
                                </c:when>
                                <c:otherwise>
                                    <span style="color:var(--text-muted);">—</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <span class="status status-${h.status.toLowerCase()}">
                                ${h.status}
                            </span>
                            <c:if test="${h.deleteRequested}">
                                <div style="color:var(--warning);font-size:11px;
                                            white-space:nowrap;">⏳ На удалении</div>
                            </c:if>
                        </td>
                        <td>${h.minPrice} Br</td>
                        <td>
                            <div class="table-actions">
                                <a href="${pageContext.request.contextPath}/supplier/edit-hotel?hotelId=${h.id}"
                                   class="btn btn-primary btn-sm">✏ Изменить</a>
                                <a href="${pageContext.request.contextPath}/supplier/rooms?hotelId=${h.id}"
                                   class="btn btn-secondary btn-sm">Номера</a>
                                <a href="${pageContext.request.contextPath}/supplier/bookings?hotelId=${h.id}"
                                   class="btn btn-secondary btn-sm">Брони</a>
                                <a href="${pageContext.request.contextPath}/supplier/reviews?hotelId=${h.id}"
                                   class="btn btn-secondary btn-sm">⭐ Отзывы</a>
                                <c:if test="${!h.deleteRequested}">
                                    <form method="post"
                                          action="${pageContext.request.contextPath}/supplier/hotels"
                                          onsubmit="return confirm('Запросить удаление «${h.name}»?')">
                                        <input type="hidden" name="action"  value="requestDelete">
                                        <input type="hidden" name="hotelId" value="${h.id}">
                                        <button type="submit" class="btn btn-danger btn-sm">🗑 Удалить</button>
                                    </form>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </c:if>

    <c:if test="${empty hotels}">
        <div class="alert" style="margin-top:16px;">
            У вас пока нет отелей. Добавьте первый выше.
        </div>
    </c:if>
</div>
</body>
</html>