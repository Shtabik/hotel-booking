<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Бронирования — ${hotel.name}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .stats-row { display:flex; gap:16px; margin-bottom:20px; flex-wrap:wrap; }
        .stat-card {
            background:white; border-radius:10px; padding:16px 24px;
            box-shadow:0 2px 8px rgba(0,0,0,0.07); text-align:center; min-width:140px;
        }
        .stat-card .num { font-size:28px; font-weight:700; }
        .stat-card .lbl { font-size:13px; color:#888; margin-top:4px; }
        .filter-bar {
            display:flex; gap:12px; align-items:flex-end;
            margin-bottom:16px; flex-wrap:wrap;
            background:white; padding:16px; border-radius:10px;
            box-shadow:0 2px 8px rgba(0,0,0,0.07);
        }
        .filter-bar .form-group { margin-bottom:0; }
    </style>
</head>
<body>
<nav class="navbar">
    <a class="brand" href="${pageContext.request.contextPath}/supplier/hotels">← Мои отели</a>
    <div>
        <a href="${pageContext.request.contextPath}/supplier/hotels">Отели</a>
        <a href="${pageContext.request.contextPath}/logout">Выйти</a>
    </div>
</nav>
<div class="container">
    <h2>Бронирования: ${hotel.name}</h2>
    <p style="color:#888; margin-bottom:16px;">📍 ${hotel.city}, ${hotel.address}</p>

    <%-- Статистика --%>
    <div class="stats-row">
        <div class="stat-card">
            <div class="num" style="color:#1a73e8;">${bookings.size()}</div>
            <div class="lbl">Всего броней</div>
        </div>
        <div class="stat-card">
            <div class="num" style="color:#2e7d32;">
                <c:set var="confirmed" value="0"/>
                <c:forEach var="b" items="${bookings}">
                    <c:if test="${b.status == 'CONFIRMED'}">
                        <c:set var="confirmed" value="${confirmed + 1}"/>
                    </c:if>
                </c:forEach>
                ${confirmed}
            </div>
            <div class="lbl">Подтверждённых</div>
        </div>
        <div class="stat-card">
            <div class="num" style="color:#b71c1c;">
                <c:set var="cancelled" value="0"/>
                <c:forEach var="b" items="${bookings}">
                    <c:if test="${b.status == 'CANCELLED'}">
                        <c:set var="cancelled" value="${cancelled + 1}"/>
                    </c:if>
                </c:forEach>
                ${cancelled}
            </div>
            <div class="lbl">Отменённых</div>
        </div>
        <div class="stat-card">
            <div class="num" style="color:#1565c0;">
                <c:set var="completed" value="0"/>
                <c:forEach var="b" items="${bookings}">
                    <c:if test="${b.status == 'COMPLETED'}">
                        <c:set var="completed" value="${completed + 1}"/>
                    </c:if>
                </c:forEach>
                ${completed}
            </div>
            <div class="lbl">Завершённых</div>
        </div>
    </div>

    <%-- Фильтры — статус + тип номера + поиск по гостю + сортировка цены --%>
    <div class="filter-bar">
        <div class="form-group">
            <label>Статус</label>
            <select id="statusFilter" onchange="applyFilters()">
                <option value="">Все статусы</option>
                <option value="CONFIRMED">CONFIRMED</option>
                <option value="CANCELLED">CANCELLED</option>
                <option value="COMPLETED">COMPLETED</option>
            </select>
        </div>
        <div class="form-group">
            <label>Тип номера</label>
            <select id="typeFilter" onchange="applyFilters()">
                <option value="">Все типы</option>
                <%-- Заполняется из JavaScript по данным таблицы --%>
            </select>
        </div>
        <div class="form-group">
            <label>Сортировка по цене</label>
            <select id="priceSort" onchange="applyFilters()">
                <option value="">По умолчанию</option>
                <option value="asc">Сначала дешевле</option>
                <option value="desc">Сначала дороже</option>
            </select>
        </div>
        <div class="form-group">
            <label>Поиск по гостю</label>
            <input type="text" id="guestSearch" oninput="applyFilters()"
                   placeholder="Имя гостя...">
        </div>
        <button class="btn btn-secondary" onclick="resetFilters()">Сбросить</button>
    </div>

    <c:choose>
        <c:when test="${empty bookings}">
            <div class="alert">Бронирований пока нет.</div>
        </c:when>
        <c:otherwise>
            <table class="data-table" id="bookingsTable">
                <thead>
                    <tr>
                        <th>№</th>
                        <th>Гость</th>
                        <th>Тип номера</th>
                        <th>Заезд</th>
                        <th>Выезд</th>
                        <th>Сумма (Br)</th>
                        <th>Статус</th>
                        <th>Дата создания</th>
                    </tr>
                </thead>
                <tbody id="bookingsBody">
                    <c:forEach var="b" items="${bookings}">
                        <tr data-status="${b.status}"
                            data-guest="${b.customerName}"
                            data-type="${b.roomType}"
                            data-price="${b.totalPrice}">
                            <td>#${b.id}</td>
                            <td>${b.customerName}</td>
                            <td>${b.roomType}</td>
                            <td>${b.checkIn}</td>
                            <td>${b.checkOut}</td>
                            <td><strong>${b.totalPrice} Br</strong></td>
                            <td>
                                <span class="status status-${b.status.toLowerCase()}">
                                    ${b.status}
                                </span>
                            </td>
                            <td style="font-size:12px; color:#888;">${b.createdAt}</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
            <p id="noResults" style="display:none;" class="alert">
                Бронирований по выбранным фильтрам не найдено.
            </p>
        </c:otherwise>
    </c:choose>
</div>

<script>
// Собираем уникальные типы номеров из таблицы и заполняем фильтр
window.addEventListener('DOMContentLoaded', function() {
    const types = new Set();
    document.querySelectorAll('#bookingsBody tr').forEach(function(row) {
        const t = row.getAttribute('data-type');
        if (t) types.add(t);
    });
    const sel = document.getElementById('typeFilter');
    types.forEach(function(type) {
        const opt = document.createElement('option');
        opt.value = type;
        opt.textContent = type;
        sel.appendChild(opt);
    });
});

function applyFilters() {
    const statusVal = document.getElementById('statusFilter').value;
    const typeVal   = document.getElementById('typeFilter').value;
    const guestVal  = document.getElementById('guestSearch').value.toLowerCase();
    const priceSort = document.getElementById('priceSort').value;

    const rows = Array.from(document.querySelectorAll('#bookingsBody tr'));

    // Фильтрация
    rows.forEach(function(row) {
        const status = row.getAttribute('data-status') || '';
        const type   = row.getAttribute('data-type')   || '';
        const guest  = (row.getAttribute('data-guest') || '').toLowerCase();

        const okStatus = !statusVal || status === statusVal;
        const okType   = !typeVal   || type   === typeVal;
        const okGuest  = !guestVal  || guest.includes(guestVal);

        row.style.display = (okStatus && okType && okGuest) ? '' : 'none';
    });

    // Сортировка по цене
    if (priceSort) {
        const tbody = document.getElementById('bookingsBody');
        const visibleRows = rows.filter(function(r) { return r.style.display !== 'none'; });
        visibleRows.sort(function(a, b) {
            const pa = parseFloat(a.getAttribute('data-price')) || 0;
            const pb = parseFloat(b.getAttribute('data-price')) || 0;
            return priceSort === 'asc' ? pa - pb : pb - pa;
        });
        visibleRows.forEach(function(row) { tbody.appendChild(row); });
    }

    // Показать сообщение если ничего не найдено
    const visible = rows.filter(function(r) { return r.style.display !== 'none'; });
    document.getElementById('noResults').style.display = visible.length === 0 ? 'block' : 'none';
}

function resetFilters() {
    document.getElementById('statusFilter').value = '';
    document.getElementById('typeFilter').value   = '';
    document.getElementById('priceSort').value    = '';
    document.getElementById('guestSearch').value  = '';
    applyFilters();
}
</script>
</body>
</html>