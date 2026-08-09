package com.resqcare.dto.response;

import com.resqcare.model.enums.UserType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserResponse {
    private Long id;
    private String name;
    private String email;
    private String phone;
    private UserType userType;
    private String organizationName;
    private String registrationNumber;
    private String address;
    private Double latitude;
    private Double longitude;
    private Boolean isVerified;
    private LocalDateTime createdAt;
}