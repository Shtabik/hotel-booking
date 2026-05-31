<%-- Использование: include с параметрами images (List<String>) и carouselId (String) --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:if test="${not empty param_images}">
<div class="carousel" id="carousel-${param_id}">
    <div class="carousel-track" id="track-${param_id}">
        <c:forEach var="img" items="${param_images}">
            <div class="carousel-slide">
                <img src="${pageContext.request.contextPath}/images/${img}" alt="Фото">
            </div>
        </c:forEach>
    </div>

    <c:if test="${param_images.size() > 1}">
        <div class="carousel-arrow carousel-left"
             onclick="carouselMove('${param_id}', -1)">&#8249;</div>
        <div class="carousel-arrow carousel-right"
             onclick="carouselMove('${param_id}', 1)">&#8250;</div>
        <div class="carousel-dots" id="dots-${param_id}">
            <c:forEach var="img" items="${param_images}" varStatus="s">
                <span class="dot ${s.first ? 'active' : ''}"
                      onclick="carouselGo('${param_id}', ${s.index})"></span>
            </c:forEach>
        </div>
    </c:if>
</div>
</c:if>