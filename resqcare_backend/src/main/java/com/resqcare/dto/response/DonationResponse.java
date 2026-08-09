package com.resqcare.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DonationResponse {
    private Long id;
    private Long donorId;
    private String donorName;
    private Long orphanageId;
    private String orphanageName;
    private BigDecimal amount;
    private String paymentMethod;
    private String transactionId;
    private String status;
    private String message;
    private LocalDateTime createdAt;
}