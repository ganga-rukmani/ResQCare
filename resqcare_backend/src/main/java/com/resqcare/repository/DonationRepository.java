package com.resqcare.repository;

import com.resqcare.model.Donation;
import com.resqcare.model.Orphanage;
import com.resqcare.model.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Repository
public interface DonationRepository extends JpaRepository<Donation, Long> {
    List<Donation> findByDonor(User donor);
    
    Page<Donation> findByDonorOrderByCreatedAtDesc(User donor, Pageable pageable);
    
    List<Donation> findByOrphanage(Orphanage orphanage);
    
    Page<Donation> findByOrphanageOrderByCreatedAtDesc(Orphanage orphanage, Pageable pageable);
    
    Optional<Donation> findByTransactionId(String transactionId);
    
    Boolean existsByTransactionId(String transactionId);
    
    Page<Donation> findAllByOrderByCreatedAtDesc(Pageable pageable);
    
    @Query("SELECT SUM(d.amount) FROM Donation d WHERE d.orphanage = :orphanage AND d.status = 'completed'")
    BigDecimal getTotalDonationsByOrphanage(@Param("orphanage") Orphanage orphanage);
    
    @Query("SELECT SUM(d.amount) FROM Donation d WHERE d.donor = :donor AND d.status = 'completed'")
    BigDecimal getTotalDonationsByDonor(@Param("donor") User donor);
    
    @Query("SELECT SUM(d.amount) FROM Donation d WHERE d.status = 'completed'")
    BigDecimal getTotalDonations();
    
    Long countByDonor(User donor);
    
    Long countByOrphanage(Orphanage orphanage);
}
