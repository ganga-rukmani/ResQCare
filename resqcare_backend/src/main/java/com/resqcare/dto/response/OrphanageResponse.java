package com.resqcare.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrphanageResponse {
    private Long id;
    private String name;
    private String email;
    private String phone;
    private String address;
    private Double latitude;
    private Double longitude;
    private String registrationNumber;
    private String type;
    private Integer capacity;
    private Integer currentOccupancy;
    private List<String> facilities;
    private String description;
    private String imageUrl;
    private Boolean isVerified;
    private Double rating;
    private Long totalDonations;
    private LocalDateTime createdAt;
    private Double distance; // For nearby queries
}