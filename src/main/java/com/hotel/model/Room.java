package com.hotel.model;

import java.math.BigDecimal;

public class Room {
    private int id;
    private int hotelId;
    private String hotelName;
    private String roomNumber; // номер комнаты: 101, 205 и т.д.
    private String roomType;
    private BigDecimal pricePerNight;
    private int maxGuests;
    private String description;

    public Room() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getHotelId() { return hotelId; }
    public void setHotelId(int hotelId) { this.hotelId = hotelId; }
    public String getHotelName() { return hotelName; }
    public void setHotelName(String hotelName) { this.hotelName = hotelName; }
    public String getRoomNumber() { return roomNumber; }
    public void setRoomNumber(String roomNumber) { this.roomNumber = roomNumber; }
    public String getRoomType() { return roomType; }
    public void setRoomType(String roomType) { this.roomType = roomType; }
    public BigDecimal getPricePerNight() { return pricePerNight; }
    public void setPricePerNight(BigDecimal pricePerNight) { this.pricePerNight = pricePerNight; }
    public int getMaxGuests() { return maxGuests; }
    public void setMaxGuests(int maxGuests) { this.maxGuests = maxGuests; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
}