package com.resqcare.controller;

import com.resqcare.dto.response.ApiResponse;
import com.resqcare.dto.response.OrphanageResponse;
import com.resqcare.model.Orphanage;
import com.resqcare.service.OrphanageService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/orphanages")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class OrphanageController {

    private final OrphanageService orphanageService;

    @GetMapping
    public ResponseEntity<ApiResponse<Page<OrphanageResponse>>> getAllOrphanages(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) Boolean verified,
            @RequestParam(required = false) String search) {
        Page<OrphanageResponse> orphanages = orphanageService.getAllOrphanages(page, size, type, verified, search);
        return ResponseEntity.ok(ApiResponse.success(orphanages));
    }

    @GetMapping("/nearby")
    public ResponseEntity<ApiResponse<List<OrphanageResponse>>> getNearbyOrphanages(
            @RequestParam Double latitude,
            @RequestParam Double longitude,
            @RequestParam(defaultValue = "10.0") Double radius,
            @RequestParam(required = false) String type) {
        List<OrphanageResponse> orphanages = orphanageService.getNearbyOrphanages(latitude, longitude, radius, type);
        return ResponseEntity.ok(ApiResponse.success(orphanages));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<OrphanageResponse>> getOrphanageById(@PathVariable Long id) {
        OrphanageResponse orphanage = orphanageService.getOrphanageById(id);
        return ResponseEntity.ok(ApiResponse.success(orphanage));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<OrphanageResponse>> updateOrphanage(
            Authentication authentication,
            @PathVariable Long id,
            @RequestBody Orphanage updateRequest) {
        String email = authentication.getName();
        OrphanageResponse response = orphanageService.updateOrphanage(email, id, updateRequest);
        return ResponseEntity.ok(ApiResponse.success("Orphanage updated successfully", response));
    }
}