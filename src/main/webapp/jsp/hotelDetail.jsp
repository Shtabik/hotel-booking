<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${hotel.name} — HotelBook</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="${pageContext.request.contextPath}/js/carousel.js" defer></script>
    <style>
        .calendar-wrap { margin-top:12px; display:flex; gap:16px; flex-wrap:wrap; }
        .mini-calendar { background:#f8f9ff; border-radius:10px; padding:12px; min-width:220px; }
        .mini-calendar .cal-header { text-align:center; font-weight:600; font-size:14px; color:#1a73e8; margin-bottom:8px; }
        .cal-grid { display:grid; grid-template-columns:repeat(7,1fr); gap:2px; }
        .cal-day-name { text-align:center; font-size:11px; font-weight:600; color:#888; padding:2px; }
        .cal-day { text-align:center; font-size:12px; padding:4px 2px; border-radius:4px; }
        .cal-day.available { background:#e8f5e9; color:#2e7d32; }
        .cal-day.booked    { background:#ffebee; color:#b71c1c; font-weight:600; }
        .cal-day.past      { color:#ddd; }
        .cal-day.today     { border:2px solid #1a73e8; }
        .cal-legend { display:flex; gap:12px; margin-top:8px; font-size:12px; }
        .legend-dot { width:12px; height:12px; border-radius:3px; display:inline-block; margin-right:4px; }

        .room-num-big {
            display:inline-block; background:#1a73e8; color:white;
            padding:4px 16px; border-radius:8px;
            font-size:22px; font-weight:900; letter-spacing:1px;
            margin-bottom:8px;
        }
        .room-type-label {
            font-size:15px; color:#555; margin-bottom:6px;
        }

        .star-rating { display:flex; flex-direction:row-reverse; gap:4px; margin:10px 0; }
        .star-rating input { display:none; }
        .star-rating label { font-size:28px; cursor:pointer; color:#ddd; transition:color 0.2s; }
        .star-rating input:checked ~ label,
        .star-rating label:hover,
        .star-rating label:hover ~ label { color:#f57f17; }

        .review-card { background:white; border-radius:10px; padding:16px; margin-bottom:12px; box-shadow:0 2px 6px rgba(0,0,0,0.06); }
        .review-stars { color:#f57f17; font-size:18px; margin-bottom:6px; }
        .review-author { font-size:13px; color:#888; margin-top:8px; }
    </style>
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/search">🏨 HotelBook</a>
    <div>
        <a href="${pageContext.request.contextPath}/search">← Поиск</a>
        <c:if test="${sessionScope.currentUser != null}">
            <c:if test="${sessionScope.currentUser.role == 'CUSTOMER'}">
                <a href="${pageContext.request.contextPath}/customer/bookings">Мои брони</a>
            </c:if>
            <a href="${pageContext.request.contextPath}/logout">Выйти</a>
        </c:if>
    </div>
</nav>

<div class="container">

    <%-- Информация об отеле --%>
    <div class="hotel-detail">
        <h1>${hotel.name}</h1>
        <p>📍 <strong>${hotel.city}</strong>, ${hotel.address}</p>
        <p>⭐ Рейтинг: <strong>${hotel.rating}</strong>
           <span style="color:#888; font-size:13px">(${reviews.size()} отзывов)</span>
        </p>
        <p>${hotel.description}</p>
        <c:if test="${not empty hotel.amenitiesArray}">
            <div style="margin-top:10px; display:flex; align-items:center; flex-wrap:nowrap; gap:6px;">
                <strong style="white-space:nowrap; font-size:13px;">Удобства:</strong>
                <div style="display:flex; flex-wrap:nowrap; gap:5px; overflow-x:auto;">
                    <c:forEach var="a" items="${hotel.amenitiesArray}">
                        <span class="tag" style="white-space:nowrap;">${a}</span>
                    </c:forEach>
                </div>
            </div>
        </c:if>
        <c:if test="${param.reviewDone == '1'}">
            <div class="alert success" style="margin-top:12px">✅ Спасибо за ваш отзыв!</div>
        </c:if>
    </div>

    <%-- Карусель фото отеля с новым атрибутом data-id --%>
    <c:if test="${not empty hotelImages}">
        <div class="carousel" id="carousel-hotel" data-id="hotel">
            <div class="carousel-track" id="track-hotel">
                <c:forEach var="img" items="${hotelImages}">
                    <div class="carousel-slide">
                        <img src="${pageContext.request.contextPath}/images/${img}" alt="Фото отеля">
                    </div>
                </c:forEach>
            </div>
            <c:if test="${hotelImages.size() > 1}">
                <div class="carousel-dots" id="dots-hotel">
                    <c:forEach var="img" items="${hotelImages}" varStatus="s">
                        <span class="dot ${s.first ? 'active' : ''}"
                              onclick="carouselGo('hotel', ${s.index})"></span>
                    </c:forEach>
                </div>
            </c:if>
        </div>
    </c:if>

    <%-- Выбор дат и фильтры --%>
    <div class="card">
        <h3>Выберите даты</h3>
        <form method="get" action="${pageContext.request.contextPath}/hotel">
            <input type="hidden" name="id" value="${hotel.id}">
            <div class="search-fields">
                <div class="form-group">
                    <label>Заезд</label>
                    <input type="date" name="checkIn" value="${checkIn}" required>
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

                <%-- Тип номера — выпадающий список из реальных типов отеля --%>
                <c:if test="${not empty roomTypes}">
                    <div class="form-group">
                        <label>Тип номера</label>
                        <select name="filterType">
                            <option value="">Все типы</option>
                            <c:forEach var="type" items="${roomTypes}">
                                <option value="${type}" ${filterType == type ? 'selected' : ''}>
                                    ${type}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                </c:if>

                <%-- Сортировка — только по цене, без рейтинга --%>
                <div class="form-group">
                    <label>Сортировка цены</label>
                    <select name="sortPrice">
                        <option value="">По умолчанию</option>
                        <option value="asc"  ${sortPrice == 'asc'  ? 'selected' : ''}>
                            Сначала дешевле
                        </option>
                        <option value="desc" ${sortPrice == 'desc' ? 'selected' : ''}>
                            Сначала дороже
                        </option>
                    </select>
                </div>
                <button type="submit" class="btn btn-primary">Показать номера</button>
            </div>
        </form>
    </div>

    <%-- Список номеров --%>
    <h2>Доступные номера</h2>
    <c:choose>
        <c:when test="${checkIn == null || checkIn.isEmpty()}">
            <div class="alert">Укажите даты выше чтобы увидеть доступные номера.</div>
        </c:when>
        <c:when test="${empty rooms}">
            <div class="alert">На выбранные даты свободных номеров нет.</div>
        </c:when>
        <c:otherwise>
            <div class="room-list">
                <c:forEach var="room" items="${rooms}">
                    <div class="room-card" style="flex-direction:column; align-items:stretch;">
                        <div style="display:flex; justify-content:space-between;
                                    align-items:flex-start; flex-wrap:wrap; gap:16px;">
                            <div>
                                <%-- НОМЕР КОМНАТЫ — первым и крупно --%>
                                <c:if test="${not empty room.roomNumber}">
                                    <div class="room-num-big">🚪 ${room.roomNumber}</div>
                                </c:if>

                                <%-- Тип номера под номером --%>
                                <div class="room-type-label">
                                    <strong>${room.roomType}</strong>
                                </div>

                                <p>👥 Макс. гостей: <strong>${room.maxGuests}</strong></p>
                                <p>${room.description}</p>

                                <%-- Карусель фото номера с новым атрибутом data-id --%>
                                <c:if test="${not empty roomImages[room.id]}">
                                    <c:set var="cid" value="room-${room.id}"/>
                                    <div class="carousel" id="carousel-${cid}"
                                         data-id="${cid}" style="max-height:280px; margin-top:12px;">
                                        <div class="carousel-track" id="track-${cid}">
                                            <c:forEach var="img" items="${roomImages[room.id]}">
                                                <div class="carousel-slide">
                                                    <img src="${pageContext.request.contextPath}/images/${img}"
                                                         alt="Фото номера" style="max-height:280px;">
                                                </div>
                                            </c:forEach>
                                        </div>
                                        <c:if test="${roomImages[room.id].size() > 1}">
                                            <div class="carousel-dots" id="dots-${cid}">
                                                <c:forEach var="img" items="${roomImages[room.id]}" varStatus="s">
                                                    <span class="dot ${s.first ? 'active' : ''}"
                                                          onclick="carouselGo('${cid}', ${s.index})"></span>
                                                </c:forEach>
                                            </div>
                                        </c:if>
                                    </div>
                                </c:if>
                                <p style="font-size:18px; margin-top:8px;">
                                    💰 <strong>${room.pricePerNight} Br</strong>
                                    <span style="color:#888; font-size:14px;">/ ночь</span>
                                </p>
                            </div>
                            <div class="room-action">
                                <c:choose>
                                    <c:when test="${sessionScope.currentUser != null
                                                    && sessionScope.currentUser.role == 'CUSTOMER'}">
                                        <a href="${pageContext.request.contextPath}/booking?roomId=${room.id}&checkIn=${checkIn}&checkOut=${checkOut}"
                                           class="btn btn-primary">Забронировать</a>
                                    </c:when>
                                    <c:when test="${sessionScope.currentUser == null}">
                                        <a href="${pageContext.request.contextPath}/login"
                                           class="btn btn-secondary">Войти для бронирования</a>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="color:#888; font-size:13px;">
                                            Только клиенты могут бронировать
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>

                        <%-- Календарь доступности --%>
                        <div style="margin-top:14px; border-top:1px solid #f0f0f0; padding-top:12px;">
                            <strong style="font-size:13px;">📅 Календарь доступности</strong>
                            <div class="cal-legend">
                                <span><span class="legend-dot" style="background:#e8f5e9;"></span>Свободно</span>
                                <span><span class="legend-dot" style="background:#ffebee;"></span>Занято</span>
                            </div>
                            <div class="calendar-wrap" id="cal-${room.id}"
                                 data-booked='[<c:forEach var="p" items="${bookedPeriods[room.id]}" varStatus="s">"${p}"<c:if test="${!s.last}">,</c:if></c:forEach>]'>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

    <%-- Форма оценки --%>
    <c:if test="${canReview}">
        <div class="card" style="margin-top:30px;">
            <h3>⭐ Оставить отзыв</h3>
            <c:if test="${myReview != null}">
                <div class="alert" style="margin-bottom:12px;">
                    Вы уже оставляли отзыв. Можете обновить его.
                </div>
            </c:if>
            <form method="post" action="${pageContext.request.contextPath}/review">
                <input type="hidden" name="hotelId" value="${hotel.id}">
                <div class="form-group">
                    <label>Ваша оценка:</label>
                    <div class="star-rating">
                        <input type="radio" id="s5" name="rating" value="5" ${myReview != null && myReview.rating == 5 ? 'checked' : ''}><label for="s5">★</label>
                        <input type="radio" id="s4" name="rating" value="4" ${myReview != null && myReview.rating == 4 ? 'checked' : ''}><label for="s4">★</label>
                        <input type="radio" id="s3" name="rating" value="3" ${myReview != null && myReview.rating == 3 ? 'checked' : ''}><label for="s3">★</label>
                        <input type="radio" id="s2" name="rating" value="2" ${myReview != null && myReview.rating == 2 ? 'checked' : ''}><label for="s2">★</label>
                        <input type="radio" id="s1" name="rating" value="1" ${myReview != null && myReview.rating == 1 ? 'checked' : ''}><label for="s1">★</label>
                    </div>
                </div>
                <div class="form-group">
                    <label>Комментарий</label>
                    <textarea name="comment" rows="3"
                              placeholder="Расскажите о своём опыте...">${myReview != null ? myReview.comment : ''}</textarea>
                </div>
                <button type="submit" class="btn btn-primary">Отправить отзыв</button>
            </form>
        </div>
    </c:if>

    <%-- Список отзывов --%>
    <c:if test="${not empty reviews}">
        <h2 style="margin-top:30px;">Отзывы гостей</h2>
        <c:forEach var="rev" items="${reviews}">
            <div class="review-card">
                <div class="review-stars">
                    <c:forEach begin="1" end="${rev.rating}">★</c:forEach>
                    <c:forEach begin="${rev.rating + 1}" end="5">☆</c:forEach>
                    <strong style="margin-left:6px;">${rev.rating}/5</strong>
                </div>
                <p>${rev.comment}</p>
                <div class="review-author">— ${rev.customerName}</div>
            </div>
        </c:forEach>
    </c:if>

</div>

<%-- ОБЪЕДИНЕННЫЙ СКРИПТ: Календарь + Умная Карусель --%>
<script>
// ── 1. Логика генерации календарей доступности ────────────────────────
document.querySelectorAll('[id^="cal-"]').forEach(function(container) {
    let bookedRaw = container.getAttribute('data-booked') || '[]';
    let bookedDates = new Set();
    try {
        JSON.parse(bookedRaw).forEach(function(p) {
            let parts = p.split(' \u2192 ');
            if (parts.length === 2) {
                let cur = new Date(parts[0].trim());
                let end = new Date(parts[1].trim());
                while (cur < end) {
                    bookedDates.add(cur.toISOString().slice(0,10));
                    cur.setDate(cur.getDate() + 1);
                }
            }
        });
    } catch(e) {}

    let today = new Date(); today.setHours(0,0,0,0);
    let monthNames = ['Январь','Февраль','Март','Апрель','Май','Июнь',
                      'Июль','Август','Сентябрь','Октябрь','Ноябрь','Декабрь'];

    for (let offset = 0; offset < 5; offset++) {
        let d = new Date(today.getFullYear(), today.getMonth() + offset, 1);
        let month = d.getMonth(), year = d.getFullYear();
        let cal = document.createElement('div');
        cal.className = 'mini-calendar';
        let hdr = document.createElement('div');
        hdr.className = 'cal-header';
        hdr.textContent = monthNames[month] + ' ' + year;
        cal.appendChild(hdr);
        let grid = document.createElement('div');
        grid.className = 'cal-grid';
        ['Пн','Вт','Ср','Чт','Пт','Сб','Вс'].forEach(function(n) {
            let dn = document.createElement('div');
            dn.className = 'cal-day-name';
            dn.textContent = n;
            grid.appendChild(dn);
        });
        let firstDay = new Date(year, month, 1).getDay();
        firstDay = (firstDay === 0) ? 6 : firstDay - 1;
        for (let i = 0; i < firstDay; i++) {
            let e = document.createElement('div');
            e.className = 'cal-day';
            grid.appendChild(e);
        }
        let daysInMonth = new Date(year, month + 1, 0).getDate();
        for (let day = 1; day <= daysInMonth; day++) {
            let cell = document.createElement('div');
            cell.className = 'cal-day';
            cell.textContent = day;
            let dateStr = year + '-' +
                String(month+1).padStart(2,'0') + '-' +
                String(day).padStart(2,'0');
            let cellDate = new Date(dateStr);
            if (cellDate < today)              cell.classList.add('past');
            else if (bookedDates.has(dateStr)) cell.classList.add('booked');
            else                               cell.classList.add('available');
            if (dateStr === today.toISOString().slice(0,10)) cell.classList.add('today');
            grid.appendChild(cell);
        }
        cal.appendChild(grid);
        container.appendChild(cal);
    }
});

// ── 2. Логика интерактивной карусели картинок ──────────────────────
var _idx = {};
function carouselMove(id, dir) {
    var track  = document.getElementById('track-' + id);
    if (!track) return;
    var slides = track.children;
    var total  = slides.length;
    if (total <= 1) return;
    if (_idx[id] === undefined) _idx[id] = 0;
    _idx[id] = (_idx[id] + dir + total) % total;
    _apply(id, total);
}
function carouselGo(id, index) {
    var track = document.getElementById('track-' + id);
    if (!track) return;
    var total = track.children.length;
    _idx[id]  = index;
    _apply(id, total);
}
function _apply(id, total) {
    var i     = _idx[id] || 0;
    var track = document.getElementById('track-' + id);
    track.style.transform = 'translateX(-' + (i * 100) + '%)';
    var dotsEl = document.getElementById('dots-' + id);
    if (dotsEl) {
        var dots = dotsEl.querySelectorAll('.dot');
        dots.forEach(function(d, j) {
            d.classList.toggle('active', j === i);
        });
    }
}

// Клик по левой/правой трети картинки — умное переключение без стрелочек
document.addEventListener('DOMContentLoaded', function() {
    document.querySelectorAll('.carousel').forEach(function(car) {
        var id = car.getAttribute('data-id');
        if (!id) return;
        car.addEventListener('click', function(e) {
            // Игнорируем клики по стрелкам и точкам
            if (e.target.classList.contains('carousel-arrow') ||
                e.target.classList.contains('dot')) return;
            var rect = car.getBoundingClientRect();
            var x    = e.clientX - rect.left;
            var w    = rect.width;
            if (x < w * 0.35)      carouselMove(id, -1);
            else if (x > w * 0.65) carouselMove(id,  1);
        });
        car.addEventListener('mousemove', function(e) {
            var rect = car.getBoundingClientRect();
            var x    = e.clientX - rect.left;
            var w    = rect.width;
            if (x < w * 0.35)      car.style.cursor = 'w-resize';
            else if (x > w * 0.65) car.style.cursor = 'e-resize';
            else                   car.style.cursor = 'default';
        });
    });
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