package com.hotel.servlet.supplier;

import com.hotel.dao.ImageDAO;
import com.hotel.dao.RoomDAO;
import com.hotel.model.Room;
import com.hotel.model.User;
import com.hotel.util.ImageUploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/supplier/room-images")
@MultipartConfig(
        maxFileSize    = 5 * 1024 * 1024,
        maxRequestSize = 20 * 1024 * 1024
)
public class RoomImageServlet extends HttpServlet {

    private final ImageDAO imageDAO = new ImageDAO();
    private final RoomDAO  roomDAO  = new RoomDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null || !"SUPPLIER".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action   = req.getParameter("action");
        String roomIdStr = req.getParameter("roomId");
        String hotelIdStr = req.getParameter("hotelId");
        int roomId  = Integer.parseInt(roomIdStr);
        int hotelId = Integer.parseInt(hotelIdStr);

        if ("upload".equals(action)) {
            for (Part part : req.getParts()) {
                if (!"files".equals(part.getName())) continue;
                if (part.getSize() == 0) continue;
                if (!ImageUploadUtil.isImage(part)) continue;

                String filename = ImageUploadUtil.save(part);
                imageDAO.addRoomImage(roomId, filename);
            }

        } else if ("delete".equals(action)) {
            int imageId = Integer.parseInt(req.getParameter("imageId"));
            String filename = imageDAO.deleteRoomImage(imageId);
            ImageUploadUtil.delete(filename);
        }

        resp.sendRedirect(req.getContextPath()
                + "/supplier/rooms?hotelId=" + hotelId + "#room-" + roomId);
    }
}