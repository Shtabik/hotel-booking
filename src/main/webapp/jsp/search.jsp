<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Поиск отелей — HotelBook</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/search">🏨 HotelBook</a>
    <div>
        <c:choose>
            <c:when test="${sessionScope.currentUser != null}">
                <span>Привет, ${sessionScope.currentUser.firstName}!</span>
                <c:if test="${sessionScope.currentUser.role == 'CUSTOMER'}">
                    <a href="${pageContext.request.contextPath}/customer/bookings">Мои брони</a>
                </c:if>
                <c:if test="${sessionScope.currentUser.role == 'SUPPLIER'}">
                    <a href="${pageContext.request.contextPath}/supplier/hotels">Панель поставщика</a>
                </c:if>
                <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin/hotels">Панель админа</a>
                </c:if>
                <a href="${pageContext.request.contextPath}/logout">Выйти</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/login">Войти</a>
                <a href="${pageContext.request.contextPath}/register">Регистрация</a>
            </c:otherwise>
        </c:choose>
    </div>
</nav>

<div class="container">
<%-- Приветствие для незарегистрированных пользователей --%>
<c:if test="${sessionScope.currentUser == null}">
    <div style="background:white; border-radius:12px; padding:14px 20px;
                margin-bottom:16px; box-shadow:var(--shadow);
                display:flex; justify-content:space-between; align-items:center;
                border-left:4px solid var(--primary);">
        <span style="color:var(--primary-dark); font-size:14px;">
            🔍 Поиск доступен без регистрации.
            Для бронирования нужен аккаунт.
        </span>
        <div style="display:flex; gap:8px;">
            <a href="${pageContext.request.contextPath}/register"
               class="btn btn-primary btn-sm">Регистрация</a>
            <a href="${pageContext.request.contextPath}/login"
               class="btn btn-secondary btn-sm">Войти</a>
        </div>
    </div>
</c:if>
    <div class="search-box">
        <h1>Найдите идеальный отель</h1>
        <form method="get" action="${pageContext.request.contextPath}/search" id="searchForm">

            <%-- Основные поля --%>
            <div class="search-fields">
                <div class="form-group">
                    <label>Город</label>
                    <input type="text" name="city" value="${city}" placeholder="Минск" required>
                </div>
                <div class="form-group">
                    <label>Заезд</label>
                    <input type="date" name="checkIn" id="checkInInput"
                           value="${checkIn}" required>
                </div>
                <div class="form-group">
                    <label>Выезд</label>
                    <input type="date" name="checkOut" id="checkOutInput"
                           value="${checkOut}" required>
                </div>
                <div class="form-group">
                    <label>Гостей</label>
                    <input type="number" name="guests"
                           value="${guests != null ? guests : 1}" min="1" max="10">
                </div>
                <div class="form-group">
                    <label>&nbsp;</label>
                    <button type="submit" class="btn btn-primary" style="width:100%;">🔍 Найти</button>
                </div>
                <div class="form-group">
                    <label>&nbsp;</label>
                    <button type="button" class="btn btn-secondary" style="width:100%;"
                            onclick="toggleFilters()">⚙ Фильтры</button>
                </div>
            </div>

            <%-- Блок фильтров — без сортировки --%>
            <div class="filters" id="filtersBlock" style="display:none;">
                <h3>Фильтры поиска</h3>
                <div class="filter-row">
                    <div class="form-group">
                        <label>Цена за ночь от (Br)</label>
                        <input type="number" name="minPrice"
                               value="${param.minPrice}" min="0" placeholder="0">
                    </div>
                    <div class="form-group">
                        <label>до (Br)</label>
                        <input type="number" name="maxPrice"
                               value="${param.maxPrice}" min="0" placeholder="9999">
                    </div>
                    <div class="form-group">
                        <label>Мин. рейтинг</label>
                        <select name="minRating">
                            <option value="">Любой</option>
                            <option value="3"   ${param.minRating == '3'   ? 'selected' : ''}>3+ ⭐</option>
                            <option value="4"   ${param.minRating == '4'   ? 'selected' : ''}>4+ ⭐</option>
                            <option value="4.5" ${param.minRating == '4.5' ? 'selected' : ''}>4.5+ ⭐</option>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label>Удобства:</label>
                    <div class="amenities-check">
                        <c:forEach var="amenity" items="${allAmenities}">
                            <label class="check-label">
                                <input type="checkbox" name="amenities" value="${amenity}"
                                    <c:forEach var="sel" items="${paramValues.amenities}">
                                        <c:if test="${sel == amenity}">checked</c:if>
                                    </c:forEach>
                                > ${amenity}
                            </label>
                        </c:forEach>
                    </div>
                </div>
                <div style="display:flex; gap:10px;">
                    <button type="submit" class="btn btn-primary">Применить</button>
                    <button type="button" class="btn btn-secondary"
                            onclick="resetFilters()">Сбросить</button>
                </div>
            </div>
        </form>
    </div>

    <%-- Результаты --%>
    <c:if test="${hotels != null}">
        <h2>Найдено отелей: ${hotels.size()} в городе «${city}»</h2>
        <c:choose>
            <c:when test="${empty hotels}">
                <div class="alert">Отели не найдены. Попробуйте изменить параметры или фильтры.</div>
            </c:when>
            <c:otherwise>
                <div class="hotel-list">
                    <c:forEach var="hotel" items="${hotels}">
                        <div class="hotel-card">
                            <div class="hotel-info">
                                <h3>${hotel.name}</h3>
                                <p class="city">📍 ${hotel.city}, ${hotel.address}</p>
                                <p class="desc">${hotel.description}</p>
                                <div class="amenities-tags">
                                    <c:forEach var="a" items="${hotel.amenitiesArray}">
                                        <span class="tag">${a}</span>
                                    </c:forEach>
                                </div>
                                <div class="rating">⭐ ${hotel.rating}</div>
                            </div>
                            <div class="hotel-action">
                                <div class="price">
                                    от <strong>${hotel.minPrice} Br</strong>/ночь
                                </div>
                                <a href="${pageContext.request.contextPath}/hotel?id=${hotel.id}&checkIn=${checkIn}&checkOut=${checkOut}&guests=${guests}"
                                   class="btn btn-primary">Смотреть номера</a>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>
</div>

<script>
function toggleFilters() {
    const block = document.getElementById('filtersBlock');
    block.style.display = block.style.display === 'none' ? 'block' : 'none';
}

function resetFilters() {
    ['minPrice','maxPrice','minRating'].forEach(function(name) {
        const el = document.querySelector('[name="' + name + '"]');
        if (el) el.value = '';
    });
    document.querySelectorAll('input[name="amenities"]').forEach(function(cb) {
        cb.checked = false;
    });
}

// Если фильтры применены — открыть блок автоматически
window.addEventListener('DOMContentLoaded', function() {
    const params = new URLSearchParams(window.location.search);
    const hasFilters = ['minPrice','maxPrice','minRating'].some(function(n) {
        return params.get(n) && params.get(n) !== '';
    });
    const hasAmenities = params.getAll('amenities').length > 0;
    if (hasFilters || hasAmenities) {
        document.getElementById('filtersBlock').style.display = 'block';
    }
});
</script>
<script>
(function() {
    // Получаем сегодняшнюю дату в формате YYYY-MM-DD
    var today = new Date();
    var yyyy  = today.getFullYear();
    var mm    = String(today.getMonth() + 1).padStart(2, '0');
    var dd    = String(today.getDate()).padStart(2, '0');
    var todayStr = yyyy + '-' + mm + '-' + dd;

    var checkInEl  = document.getElementById('checkInInput');
    var checkOutEl = document.getElementById('checkOutInput');

    if (!checkInEl || !checkOutEl) return;

    // Минимальная дата заезда — сегодня
    checkInEl.min = todayStr;

    // Минимальная дата выезда — завтра
    var tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    var ty = tomorrow.getFullYear();
    var tm = String(tomorrow.getMonth() + 1).padStart(2, '0');
    var td = String(tomorrow.getDate()).padStart(2, '0');
    checkOutEl.min = ty + '-' + tm + '-' + td;

    // Когда меняется дата заезда — обновляем минимум выезда
    checkInEl.addEventListener('change', function() {
        if (!checkInEl.value) return;

        var inDate = new Date(checkInEl.value);
        inDate.setDate(inDate.getDate() + 1);
        var oy = inDate.getFullYear();
        var om = String(inDate.getMonth() + 1).padStart(2, '0');
        var od = String(inDate.getDate()).padStart(2, '0');
        var minOut = oy + '-' + om + '-' + od;
        checkOutEl.min = minOut;

        // Если выбранная дата выезда стала раньше минимума — сбрасываем
        if (checkOutEl.value && checkOutEl.value <= checkInEl.value) {
            checkOutEl.value = minOut;
        }
    });
})();
</script>
</body>
</html>