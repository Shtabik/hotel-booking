package com.hotel.servlet;

import com.hotel.dao.HotelDAO;
import com.hotel.model.Hotel;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet("/search")
public class SearchServlet extends HttpServlet {

    private final HotelDAO hotelDAO = new HotelDAO();

    // Все доступные удобства
    public static final String[] ALL_AMENITIES = {"Wi-Fi", "Завтрак", "Бассейн", "Парковка", "Спортзал"};

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String city     = req.getParameter("city");
        String checkIn  = req.getParameter("checkIn");
        String checkOut = req.getParameter("checkOut");
        String guestsStr = req.getParameter("guests");
        String minPriceStr = req.getParameter("minPrice");
        String maxPriceStr = req.getParameter("maxPrice");
        String minRatingStr = req.getParameter("minRating");
        String[] amenities = req.getParameterValues("amenities");
        String sortPrice = req.getParameter("sortPrice");

        if (city != null && !city.isBlank() && checkIn != null && checkOut != null) {
            city = city.trim();
            int guests = 1;
            try { guests = Integer.parseInt(guestsStr); } catch (Exception ignored) {}

            BigDecimal minPrice = null, maxPrice = null, minRating = null;
            try { if (minPriceStr != null && !minPriceStr.isBlank()) minPrice = new BigDecimal(minPriceStr); } catch (Exception ignored) {}
            try { if (maxPriceStr != null && !maxPriceStr.isBlank()) maxPrice = new BigDecimal(maxPriceStr); } catch (Exception ignored) {}
            try { if (minRatingStr != null && !minRatingStr.isBlank()) minRating = new BigDecimal(minRatingStr); } catch (Exception ignored) {}

            List<Hotel> hotels = hotelDAO.search(city, checkIn, checkOut, guests,
                    minPrice, maxPrice, minRating, amenities, sortPrice);

            req.setAttribute("hotels", hotels);
            req.setAttribute("city", city);
            req.setAttribute("checkIn", checkIn);
            req.setAttribute("checkOut", checkOut);
            req.setAttribute("guests", guests);
        }

        req.setAttribute("allAmenities", ALL_AMENITIES);
        req.getRequestDispatcher("/jsp/search.jsp").forward(req, resp);
    }
}