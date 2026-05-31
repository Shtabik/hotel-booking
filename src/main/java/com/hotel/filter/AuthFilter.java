package com.hotel.filter;

import com.hotel.dao.UserDAO;
import com.hotel.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {

    private final UserDAO userDAO = new UserDAO();

    // Пути доступные без авторизации
    private boolean isPublicPath(String path) {
        return path.startsWith("/css/")
                || path.startsWith("/js/")
                || path.startsWith("/images/")
                || path.equals("/")
                || path.equals("/index.jsp")
                || path.equals("/login")
                || path.equals("/register")
                || path.equals("/logout")
                || path.equals("/search")
                || path.equals("/hotel");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain) throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String path   = req.getServletPath();
        String method = req.getMethod();

        // Публичные пути — пропускаем без проверки
        if (isPublicPath(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session  = req.getSession(false);
        User sessionUser = (session != null)
                ? (User) session.getAttribute("currentUser") : null;

        // Гость пытается зайти на закрытую страницу — на логин
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Проверяем актуальный статус из БД
        User freshUser = userDAO.findById(sessionUser.getId());

        if (freshUser == null || !freshUser.isActive()) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login?blocked=true");
            return;
        }

        // Обновляем сессию
        session.setAttribute("currentUser", freshUser);

        // Заблокированный клиент не может бронировать
        if (!freshUser.isActive()
                && "CUSTOMER".equals(freshUser.getRole())
                && path.equals("/booking")
                && "POST".equals(method)) {
            resp.sendRedirect(req.getContextPath() + "/search");
            return;
        }

        // Заблокированный поставщик не может добавлять отели/номера
        if (!freshUser.isActive()
                && "SUPPLIER".equals(freshUser.getRole())
                && (path.equals("/supplier/hotels")
                || path.equals("/supplier/rooms"))
                && "POST".equals(method)) {
            resp.sendRedirect(req.getContextPath() + "/supplier/hotels");
            return;
        }

        chain.doFilter(request, response);
    }
}