package com.resqcare.dto.request;

import com.resqcare.model.enums.UserType;
import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class RegisterRequest {
    @NotBlank(message = "Name is required")
    @Size(min = 2, max = 100)
    private String name;

    @NotBlank(message = "Email is required")
    @Email(message = "Invalid email format")
    private String email;

    @NotBlank(message = "Phone is required")
    @Size(min = 10, max = 15)
    private String phone;

    @NotBlank(message = "Password is required")
    @Size(min = 6, message = "Password must be at least 6 characters")
    private String password;

    @NotNull(message = "User type is required")
    private UserType userType;

    // Orphanage-specific fields
    private String organizationName;
    private String registrationNumber;
    private String address;
    private Double latitude;
    private Double longitude;
    private String type; // Children, Elderly, Both
    private Integer capacity;
    private Integer currentOccupancy;
    private String emergencyPhone;
    private String website;
    private String description;
    private java.util.List<String> facilities;
}