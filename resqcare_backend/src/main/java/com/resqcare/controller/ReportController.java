package com.resqcare.controller;

import com.resqcare.dto.request.CreateReportRequest;
import com.resqcare.dto.request.UpdateReportStatusRequest;
import com.resqcare.dto.response.ApiResponse;
import com.resqcare.dto.response.ReportResponse;
import com.resqcare.model.enums.ReportStatus;
import com.resqcare.service.ReportService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/reports")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class ReportController {

    private final ReportService reportService;

    @PostMapping("/create")
    public ResponseEntity<ApiResponse<ReportResponse>> createReport(
            Authentication authentication,
            @Valid @RequestBody CreateReportRequest request) {
        String email = authentication.getName();
        ReportResponse response = reportService.createReport(email, request);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("Report created successfully", response));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<Page<ReportResponse>>> getAllReports(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) ReportStatus status) {
        Page<ReportResponse> reports = reportService.getAllReports(page, size, status);
        return ResponseEntity.ok(ApiResponse.success(reports));
    }

    @GetMapping("/my-reports")
    public ResponseEntity<ApiResponse<List<ReportResponse>>> getMyReports(Authentication authentication) {
        String email = authentication.getName();
        List<ReportResponse> reports = reportService.getMyReports(email);
        return ResponseEntity.ok(ApiResponse.success(reports));
    }

    @GetMapping("/nearby")
    public ResponseEntity<ApiResponse<List<ReportResponse>>> getNearbyReports(
            @RequestParam Double latitude,
            @RequestParam Double longitude,
            @RequestParam(defaultValue = "10.0") Double radius) {
        List<ReportResponse> reports = reportService.getNearbyReports(latitude, longitude, radius);
        return ResponseEntity.ok(ApiResponse.success(reports));
    }

    @GetMapping("/orphanage/pending")
    public ResponseEntity<ApiResponse<List<ReportResponse>>> getPendingReportsForOrphanage(
            Authentication authentication) {
        String email = authentication.getName();
        List<ReportResponse> reports = reportService.getPendingReportsForOrphanage(email);
        return ResponseEntity.ok(ApiResponse.success(reports));
    }

    @PostMapping("/{id}/accept")
    public ResponseEntity<ApiResponse<ReportResponse>> acceptReport(
            Authentication authentication,
            @PathVariable Long id) {
        String email = authentication.getName();
        ReportResponse response = reportService.acceptReport(email, id);
        return ResponseEntity.ok(ApiResponse.success("Report accepted successfully", response));
    }

    @PostMapping("/{id}/complete")
    public ResponseEntity<ApiResponse<ReportResponse>> completeReport(
            Authentication authentication,
            @PathVariable Long id,
            @RequestParam String rescueProof,
            @RequestParam(required = false) String rescueNotes) {
        String email = authentication.getName();
        ReportResponse response = reportService.completeReport(email, id, rescueProof, rescueNotes);
        return ResponseEntity.ok(ApiResponse.success("Report completed successfully", response));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<ReportResponse>> getReportById(@PathVariable Long id) {
        ReportResponse report = reportService.getReportById(id);
        return ResponseEntity.ok(ApiResponse.success(report));
    }

    @PutMapping("/{id}/status")
    public ResponseEntity<ApiResponse<ReportResponse>> updateReportStatus(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody UpdateReportStatusRequest request) {
        String email = authentication.getName();
        ReportResponse response = reportService.updateReportStatus(email, id, request);
        return ResponseEntity.ok(ApiResponse.success("Report status updated successfully", response));
    }
}