package com.resqcare.service;
import com.resqcare.dto.request.CreateReportRequest;
import com.resqcare.dto.request.UpdateReportStatusRequest;
import com.resqcare.dto.response.ReportResponse;
import com.resqcare.exception.BadRequestException;
import com.resqcare.exception.ResourceNotFoundException;
import com.resqcare.exception.UnauthorizedException;
import com.resqcare.model.Orphanage;
import com.resqcare.model.Report;
import com.resqcare.model.User;
import com.resqcare.model.enums.ReportStatus;
import com.resqcare.model.enums.UserType;
import com.resqcare.repository.OrphanageRepository;
import com.resqcare.repository.ReportRepository;
import com.resqcare.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.modelmapper.ModelMapper;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportService {

    private final ReportRepository reportRepository;
    private final UserRepository userRepository;
    private final OrphanageRepository orphanageRepository;
    private final ModelMapper modelMapper;

    @Transactional
    public ReportResponse createReport(String userEmail, CreateReportRequest request) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        Report report = new Report();
        report.setReportedBy(user);
        report.setReporterName(user.getName());
        report.setReportType(request.getReportType());
        report.setDescription(request.getDescription());
        report.setImageUrl(request.getImageUrl());
        report.setLatitude(request.getLatitude());
        report.setLongitude(request.getLongitude());
        report.setLocation(request.getLocation());
        report.setStatus(ReportStatus.PENDING);

        report = reportRepository.save(report);

        return mapToResponse(report);
    }

    public Page<ReportResponse> getAllReports(int page, int size, ReportStatus status) {
        Pageable pageable = PageRequest.of(page, size);
        Page<Report> reports;

        if (status != null) {
            reports = reportRepository.findByStatusOrderByCreatedAtDesc(status, pageable);
        } else {
            reports = reportRepository.findAllByOrderByCreatedAtDesc(pageable);
        }

        return reports.map(this::mapToResponse);
    }

    public List<ReportResponse> getMyReports(String userEmail) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        List<Report> reports;
        
        if (user.getUserType() == UserType.ORPHANAGE) {
            // For orphanages, get reports they accepted
            reports = reportRepository.findByAcceptedByOrderByCreatedAtDesc(user);
        } else {
            // For citizens, get reports they created
            reports = reportRepository.findByReportedByOrderByCreatedAtDesc(user);
        }

        return reports.stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    public List<ReportResponse> getNearbyReports(Double latitude, Double longitude, Double radius) {
        List<Report> reports = reportRepository.findNearbyReports(
                latitude, longitude, radius, ReportStatus.PENDING
        );

        return reports.stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    public List<ReportResponse> getPendingReportsForOrphanage(String userEmail) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        if (user.getUserType() != UserType.ORPHANAGE) {
            throw new UnauthorizedException("Only orphanages can access this");
        }

        Orphanage orphanage = orphanageRepository.findByUser(user)
                .orElseThrow(() -> new ResourceNotFoundException("Orphanage not found"));

        List<Report> reports = reportRepository.findNearbyReports(
                orphanage.getLatitude(), orphanage.getLongitude(), 50.0, ReportStatus.PENDING
        );

        return reports.stream()
                .filter(report -> {
                    String orphanageType = orphanage.getType();
                    if ("both".equals(orphanageType)) return true;
                    if ("orphanage".equals(orphanageType)) return report.getReportType() == com.resqcare.model.enums.ReportType.CHILD;
                    if ("old_age_home".equals(orphanageType)) return report.getReportType() == com.resqcare.model.enums.ReportType.ELDERLY;
                    return false;
                })
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public ReportResponse acceptReport(String userEmail, Long reportId) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        if (user.getUserType() != UserType.ORPHANAGE) {
            throw new UnauthorizedException("Only orphanages can accept reports");
        }

        Report report = reportRepository.findById(reportId)
                .orElseThrow(() -> new ResourceNotFoundException("Report not found"));

        if (report.getStatus() != ReportStatus.PENDING) {
            throw new BadRequestException("Report is not in pending status");
        }

        report.setStatus(ReportStatus.IN_PROGRESS);
        report.setAcceptedBy(user);
        report.setOrphanageName(user.getOrganizationName());

        report = reportRepository.save(report);
        return mapToResponse(report);
    }

    @Transactional
    public ReportResponse completeReport(String userEmail, Long reportId, String rescueProof, String rescueNotes) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        Report report = reportRepository.findById(reportId)
                .orElseThrow(() -> new ResourceNotFoundException("Report not found"));

        if (report.getAcceptedBy() == null || !report.getAcceptedBy().getId().equals(user.getId())) {
            throw new UnauthorizedException("You can only complete reports you accepted");
        }

        if (report.getStatus() != ReportStatus.IN_PROGRESS) {
            throw new BadRequestException("Report must be in progress status");
        }

        report.setStatus(ReportStatus.COMPLETED);
        report.setRescueProof(rescueProof);
        if (rescueNotes != null) {
            report.setRescueNotes(rescueNotes);
        }

        report = reportRepository.save(report);
        return mapToResponse(report);
    }

    public ReportResponse getReportById(Long id) {
        Report report = reportRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Report not found"));

        return mapToResponse(report);
    }

    @Transactional
    public ReportResponse updateReportStatus(String userEmail, Long reportId, UpdateReportStatusRequest request) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        if (user.getUserType() != UserType.ORPHANAGE) {
            throw new UnauthorizedException("Only orphanages can update report status");
        }

        Report report = reportRepository.findById(reportId)
                .orElseThrow(() -> new ResourceNotFoundException("Report not found"));

        // Update status
        report.setStatus(request.getStatus());

        // Set orphanage details on first acceptance
        if (request.getStatus() == ReportStatus.ACCEPTED && report.getAcceptedBy() == null) {
            report.setAcceptedBy(user);
            report.setOrphanageName(user.getOrganizationName());
        }

        // Update rescue details
        if (request.getRescueNotes() != null) {
            report.setRescueNotes(request.getRescueNotes());
        }
        if (request.getRescueProof() != null) {
            report.setRescueProof(request.getRescueProof());
        }

        report = reportRepository.save(report);

        return mapToResponse(report);
    }

    private ReportResponse mapToResponse(Report report) {
        ReportResponse response = modelMapper.map(report, ReportResponse.class);
        if (report.getReportedBy() != null) {
            response.setReportedById(report.getReportedBy().getId());
        }
        if (report.getAcceptedBy() != null) {
            response.setAcceptedById(report.getAcceptedBy().getId());
        }
        return response;
    }
}
