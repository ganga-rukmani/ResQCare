package com.resqcare.dto.request;

import com.resqcare.model.enums.ReportStatus;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class UpdateReportStatusRequest {
    @NotNull(message = "Status is required")
    private ReportStatus status;

    private String rescueNotes;
    private String rescueProof;
}