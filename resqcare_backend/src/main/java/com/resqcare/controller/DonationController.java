package com.resqcare.controller;

import com.resqcare.dto.request.CreateDonationRequest;
import com.resqcare.dto.response.ApiResponse;
import com.resqcare.dto.response.DonationResponse;
import com.resqcare.service.DonationService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;


import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/donations")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class DonationController {

    private final DonationService donationService;

    @PostMapping("/create")
    public ResponseEntity<ApiResponse<DonationResponse>> createDonation(
            Authentication authentication,
            @Valid @RequestBody CreateDonationRequest request) {
        String email = authentication.getName();
        DonationResponse response = donationService.createDonation(email, request);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("Donation created successfully", response));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<Page<DonationResponse>>> getAllDonations(
            Authentication authentication,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "false") boolean myDonations) {
        String email = authentication.getName();
        Page<DonationResponse> donations = donationService.getAllDonations(page, size, email, myDonations);
        return ResponseEntity.ok(ApiResponse.success(donations));
    }

    @GetMapping("/orphanage/{id}")
    public ResponseEntity<ApiResponse<List<DonationResponse>>> getDonationsByOrphanage(@PathVariable Long id) {
        List<DonationResponse> donations = donationService.getDonationsByOrphanage(id);
        return ResponseEntity.ok(ApiResponse.success(donations));
    }

    @PostMapping("/payment/initiate")
    public ResponseEntity<ApiResponse<Map<String, String>>> initiatePayment(
            @Valid @RequestBody CreateDonationRequest request) {
        // Mock payment initiation - integrate with actual payment gateway in production
        Map<String, String> paymentData = new HashMap<>();
        paymentData.put("paymentUrl", "https://payment-gateway.com/pay");
        paymentData.put("orderId", "ORD" + System.currentTimeMillis());
        paymentData.put("transactionId", "TXN" + System.currentTimeMillis());
        
        return ResponseEntity.ok(ApiResponse.success(paymentData));
    }

    @PostMapping("/payment/verify")
    public ResponseEntity<ApiResponse<String>> verifyPayment(
            @RequestParam String transactionId,
            @RequestParam String paymentId) {
        // Mock payment verification - integrate with actual payment gateway in production
        return ResponseEntity.ok(ApiResponse.success("Payment verified successfully", null));
    }
}