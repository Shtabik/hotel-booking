package com.hotel.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Hotel {
    private int id;
    private int supplierId;
    private String supplierName;
    private String name;
    private String city;
    private String address;
    private String description;
    private BigDecimal rating;
    private String status;
    private String amenities;
    private boolean deleteRequested; // ← новое поле
    private LocalDateTime createdAt;
    private BigDecimal minPrice;

    public Hotel() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getSupplierId() { return supplierId; }
    public void setSupplierId(int supplierId) { this.supplierId = supplierId; }
    public String getSupplierName() { return supplierName; }
    public void setSupplierName(String supplierName) { this.supplierName = supplierName; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public BigDecimal getRating() { return rating; }
    public void setRating(BigDecimal rating) { this.rating = rating; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getAmenities() { return amenities; }
    public void setAmenities(String amenities) { this.amenities = amenities; }
    public boolean isDeleteRequested() { return deleteRequested; }
    public void setDeleteRequested(boolean deleteRequested) { this.deleteRequested = deleteRequested; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    public BigDecimal getMinPrice() { return minPrice; }
    public void setMinPrice(BigDecimal minPrice) { this.minPrice = minPrice; }

    public String[] getAmenitiesArray() {
        if (amenities == null || amenities.isBlank()) return new String[0];
        return amenities.split(",");
    }
}