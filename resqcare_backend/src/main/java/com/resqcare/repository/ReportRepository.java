package com.resqcare.repository;

import com.resqcare.model.Report;
import com.resqcare.model.User;
import com.resqcare.model.enums.ReportStatus;
import com.resqcare.model.enums.ReportType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ReportRepository extends JpaRepository<Report, Long> {
    List<Report> findByReportedBy(User user);
    
    List<Report> findByReportedByOrderByCreatedAtDesc(User user);
    
    Page<Report> findByStatus(ReportStatus status, Pageable pageable);
    
    Page<Report> findByReportType(ReportType reportType, Pageable pageable);
    
    Page<Report> findByStatusOrderByCreatedAtDesc(ReportStatus status, Pageable pageable);
    
    Page<Report> findAllByOrderByCreatedAtDesc(Pageable pageable);
    
    List<Report> findByAcceptedBy(User acceptedBy);
    
    List<Report> findByAcceptedByOrderByCreatedAtDesc(User acceptedBy);
    
    Long countByStatus(ReportStatus status);
    
    Long countByReportedBy(User user);
    
    @Query("SELECT r FROM Report r WHERE r.status = :status " +
           "AND (6371 * acos(cos(radians(:latitude)) * cos(radians(r.latitude)) * " +
           "cos(radians(r.longitude) - radians(:longitude)) + sin(radians(:latitude)) * " +
           "sin(radians(r.latitude)))) <= :radius")
    List<Report> findNearbyReports(@Param("latitude") Double latitude,
                                   @Param("longitude") Double longitude,
                                   @Param("radius") Double radius,
                                   @Param("status") ReportStatus status);
}