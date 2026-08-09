package com.resqcare.dto.response;

import com.resqcare.model.enums.ReportStatus;
import com.resqcare.model.enums.ReportType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ReportResponse {
    private Long id;
    private Long reportedById;
    private String reporterName;
    private ReportType reportType;
    private String description;
    private String imageUrl;
    private Double latitude;
    private Double longitude;
    private String location;
    private ReportStatus status;
    private Long acceptedById;
    private String orphanageName;
    private String rescueProof;
    private String rescueNotes;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}