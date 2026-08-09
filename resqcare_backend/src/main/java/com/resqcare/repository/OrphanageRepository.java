package com.resqcare.repository;

import com.resqcare.model.Orphanage;
import com.resqcare.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface OrphanageRepository extends JpaRepository<Orphanage, Long> {
    Optional<Orphanage> findByUser(User user);
    
    Optional<Orphanage> findByRegistrationNumber(String registrationNumber);
    
    Boolean existsByRegistrationNumber(String registrationNumber);
    
    Page<Orphanage> findByIsVerified(Boolean isVerified, Pageable pageable);
    
    Page<Orphanage> findByType(String type, Pageable pageable);
    
    Page<Orphanage> findByIsVerifiedAndType(Boolean isVerified, String type, Pageable pageable);
    
    @Query("SELECT o FROM Orphanage o WHERE " +
           "(LOWER(o.name) LIKE LOWER(CONCAT('%', :search, '%')) OR " +
           "LOWER(o.address) LIKE LOWER(CONCAT('%', :search, '%')))")
    Page<Orphanage> searchOrphanages(@Param("search") String search, Pageable pageable);
    
    @Query("SELECT o FROM Orphanage o WHERE o.isVerified = true " +
           "AND (6371 * acos(cos(radians(:latitude)) * cos(radians(o.latitude)) * " +
           "cos(radians(o.longitude) - radians(:longitude)) + sin(radians(:latitude)) * " +
           "sin(radians(o.latitude)))) <= :radius")
    List<Orphanage> findNearbyOrphanages(@Param("latitude") Double latitude,
                                         @Param("longitude") Double longitude,
                                         @Param("radius") Double radius);
    
    Long countByIsVerified(Boolean isVerified);
}