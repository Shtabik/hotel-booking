<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Отзывы — ${hotel.name}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .review-card {
            background: white; border-radius: 10px; padding: 18px;
            margin-bottom: 14px; box-shadow: 0 2px 6px rgba(0,0,0,0.06);
        }
        .review-stars { color: #f57f17; font-size: 20px; margin-bottom: 6px; }
        .review-author { font-size: 13px; color: #888; margin-top: 8px; }
        .rating-big {
            font-size: 48px; font-weight: 900; color: #1a73e8; text-align: center;
        }
        .rating-stars-big { font-size: 28px; color: #f57f17; text-align: center; }
        .rating-summary {
            background: white; border-radius: 12px; padding: 24px;
            text-align: center; margin-bottom: 24px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.07);
        }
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
    <h2>Отзывы: ${hotel.name}</h2>
    <p style="color:#888; margin-bottom:16px;">📍 ${hotel.city}, ${hotel.address}</p>

    <%-- Сводка рейтинга --%>
    <div class="rating-summary">
        <div class="rating-big">${hotel.rating}</div>
        <div class="rating-stars-big">
            <c:forEach begin="1" end="5" varStatus="s">
                <c:choose>
                    <c:when test="${s.index <= hotel.rating}">★</c:when>
                    <c:otherwise>☆</c:otherwise>
                </c:choose>
            </c:forEach>
        </div>
        <div style="color:#888; margin-top:8px;">
            На основе ${reviews.size()} отзывов
        </div>
    </div>

    <%-- Список отзывов --%>
    <c:choose>
        <c:when test="${empty reviews}">
            <div class="alert">Отзывов пока нет.</div>
        </c:when>
        <c:otherwise>
            <c:forEach var="rev" items="${reviews}">
                <div class="review-card">
                    <div class="review-stars">
                        <c:forEach begin="1" end="${rev.rating}">★</c:forEach>
                        <c:forEach begin="${rev.rating + 1}" end="5">☆</c:forEach>
                        <strong style="font-size:15px; margin-left:6px; color:#333;">
                            ${rev.rating}/5
                        </strong>
                    </div>
                    <p style="font-size:15px; color:#333;">
                        <c:choose>
                            <c:when test="${not empty rev.comment}">${rev.comment}</c:when>
                            <c:otherwise><em style="color:#aaa;">Без комментария</em></c:otherwise>
                        </c:choose>
                    </p>
                    <div class="review-author">
                        — ${rev.customerName}
                        <c:if test="${rev.createdAt != null}">
                            &nbsp;·&nbsp;
                            <span>${rev.createdAt}</span>
                        </c:if>
                    </div>
                </div>
            </c:forEach>
        </c:otherwise>
    </c:choose>

    <a href="${pageContext.request.contextPath}/supplier/hotels"
       class="btn btn-secondary" style="margin-top:8px;">← Назад к отелям</a>
</div>
</body>
</html>