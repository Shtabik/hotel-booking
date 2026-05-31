package com.hotel.util;

import com.hotel.model.Booking;
import jakarta.mail.*;
import jakarta.mail.internet.*;

import java.util.Properties;

public class EmailService {

    // Настрой один раз — почта системы с которой идут письма клиентам
    private static final String FROM_EMAIL   = "o.y.t.d.l.i.s@gmail.com";
    private static final String APP_PASSWORD = "byxhaertxkxwvxsv"; // App Password без пробелов

    public static void sendBookingConfirmation(String toEmail, Booking booking,
                                               String roomType, String hotelName,
                                               String roomNumber) {
        // Если не настроен — просто пишем в консоль, приложение не падает
        if (FROM_EMAIL.contains("твой_email")) {
            System.out.println("[EMAIL] SMTP не настроен. Бронирование #"
                    + booking.getId() + " → " + toEmail);
            return;
        }

        Properties props = new Properties();
        props.put("mail.smtp.auth",            "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host",            "smtp.gmail.com");
        props.put("mail.smtp.port",            "587");
        props.put("mail.smtp.ssl.trust",       "smtp.gmail.com");

        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(FROM_EMAIL, APP_PASSWORD);
            }
        });

        try {
            String roomInfo = (roomNumber != null && !roomNumber.isBlank())
                    ? "Комната №" + roomNumber + " (" + roomType + ")"
                    : roomType;

            String body =
                    "Уважаемый гость!\n\n" +
                            "Ваше бронирование успешно оформлено.\n\n" +
                            "══════════════════════════════\n" +
                            "  Номер брони:  #" + booking.getId()      + "\n" +
                            "  Отель:        " + hotelName             + "\n" +
                            "  Номер:        " + roomInfo              + "\n" +
                            "  Заезд:        " + booking.getCheckIn()  + "\n" +
                            "  Выезд:        " + booking.getCheckOut() + "\n" +
                            "  Итого:        " + booking.getTotalPrice() + " Br\n" +
                            "══════════════════════════════\n\n" +
                            "Спасибо, что выбрали HotelBook!\n";

            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(FROM_EMAIL, "HotelBook", "UTF-8"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            message.setSubject("✅ Бронирование #" + booking.getId()
                    + " подтверждено — HotelBook", "UTF-8");

            // Используем setContent вместо setText — работает без ошибок
            message.setContent(body, "text/plain; charset=UTF-8");

            Transport.send(message);
            System.out.println("[EMAIL] Отправлен на: " + toEmail);

        } catch (Exception e) {
            System.err.println("[EMAIL] Ошибка: " + e.getMessage());
        }
    }
}