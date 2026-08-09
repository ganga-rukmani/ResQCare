package com.resqcare.service;

import com.resqcare.dto.request.CreateDonationRequest;
import com.resqcare.dto.response.DonationResponse;
import com.resqcare.exception.ResourceNotFoundException;
import com.resqcare.exception.UnauthorizedException;
import com.resqcare.model.Donation;
import com.resqcare.model.Orphanage;
import com.resqcare.model.User;
import com.resqcare.repository.DonationRepository;
import com.resqcare.repository.OrphanageRepository;
import com.resqcare.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class DonationService {

    private final DonationRepository donationRepository;
    private final UserRepository userRepository;
    private final OrphanageRepository orphanageRepository;

    @Transactional
    public DonationResponse createDonation(String userEmail, CreateDonationRequest request) {
        System.out.println("Creating donation - User: " + userEmail + ", Orphanage ID: " + request.getOrphanageId() + ", Amount: " + request.getAmount());
        
        User donor = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        Orphanage orphanage = orphanageRepository.findById(request.getOrphanageId())
                .orElseThrow(() -> new ResourceNotFoundException("Orphanage not found"));

        System.out.println("Found donor: " + donor.getName() + ", orphanage: " + orphanage.getName());
        
        // Generate unique transaction ID
        String transactionId = "TXN" + System.currentTimeMillis() + UUID.randomUUID().toString().substring(0, 8);

        Donation donation = new Donation();
        donation.setDonor(donor);
        donation.setDonorName(donor.getName());
        donation.setOrphanage(orphanage);
        donation.setOrphanageName(orphanage.getName());
        donation.setAmount(request.getAmount());
        donation.setPaymentMethod(request.getPaymentMethod());
        donation.setTransactionId(transactionId);
        donation.setStatus("completed"); // In production, set to 'pending' until payment is verified
        donation.setMessage(request.getMessage());

        donation = donationRepository.save(donation);
        System.out.println("Donation saved with ID: " + donation.getId());

        // Update orphanage total donations
        orphanage.setTotalDonations(orphanage.getTotalDonations() + request.getAmount().longValue());
        orphanageRepository.save(orphanage);

        return mapToResponse(donation);
    }

    public Page<DonationResponse> getAllDonations(int page, int size, String userEmail, boolean myDonations) {
        Pageable pageable = PageRequest.of(page, size);

        if (myDonations) {
            User user = userRepository.findByEmail(userEmail)
                    .orElseThrow(() -> new UnauthorizedException("User not found"));
            Page<Donation> donations = donationRepository.findByDonorOrderByCreatedAtDesc(user, pageable);
            return donations.map(this::mapToResponse);
        } else {
            Page<Donation> donations = donationRepository.findAllByOrderByCreatedAtDesc(pageable);
            return donations.map(this::mapToResponse);
        }
    }

    public List<DonationResponse> getDonationsByOrphanage(Long orphanageId) {
        System.out.println("Getting donations for orphanage ID: " + orphanageId);
        Orphanage orphanage = orphanageRepository.findById(orphanageId)
                .orElseThrow(() -> new ResourceNotFoundException("Orphanage not found"));

        List<Donation> donations = donationRepository.findByOrphanage(orphanage);
        System.out.println("Found " + donations.size() + " donations for orphanage: " + orphanage.getName());

        return donations.stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    public BigDecimal getTotalDonationAmount() {
        BigDecimal total = donationRepository.getTotalDonations();
        return total != null ? total : BigDecimal.ZERO;
    }

    private DonationResponse mapToResponse(Donation donation) {
        return DonationResponse.builder()
                .id(donation.getId())
                .donorId(donation.getDonor() != null ? donation.getDonor().getId() : null)
                .donorName(donation.getDonorName())
                .orphanageId(donation.getOrphanage() != null ? donation.getOrphanage().getId() : null)
                .orphanageName(donation.getOrphanageName())
                .amount(donation.getAmount())
                .paymentMethod(donation.getPaymentMethod())
                .transactionId(donation.getTransactionId())
                .status(donation.getStatus())
                .message(donation.getMessage())
                .createdAt(donation.getCreatedAt())
                .build();
    }
}