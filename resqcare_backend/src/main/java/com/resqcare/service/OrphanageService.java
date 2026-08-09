package com.resqcare.service;

import com.resqcare.dto.response.OrphanageResponse;
import com.resqcare.exception.ResourceNotFoundException;
import com.resqcare.exception.UnauthorizedException;
import com.resqcare.model.Orphanage;
import com.resqcare.model.User;
import com.resqcare.repository.OrphanageRepository;
import com.resqcare.repository.UserRepository;
import com.resqcare.util.DistanceCalculator;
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
public class OrphanageService {

    private final OrphanageRepository orphanageRepository;
    private final UserRepository userRepository;
    private final ModelMapper modelMapper;

    public Page<OrphanageResponse> getAllOrphanages(int page, int size, String type, Boolean verified, String search) {
        Pageable pageable = PageRequest.of(page, size);
        Page<Orphanage> orphanages;

        if (search != null && !search.isBlank()) {
            orphanages = orphanageRepository.searchOrphanages(search, pageable);
        } else if (verified != null && type != null) {
            orphanages = orphanageRepository.findByIsVerifiedAndType(verified, type, pageable);
        } else if (verified != null) {
            orphanages = orphanageRepository.findByIsVerified(verified, pageable);
        } else if (type != null) {
            orphanages = orphanageRepository.findByType(type, pageable);
        } else {
            orphanages = orphanageRepository.findAll(pageable);
        }

        return orphanages.map(this::mapToResponse);
    }

    public List<OrphanageResponse> getNearbyOrphanages(Double latitude, Double longitude, Double radius, String type) {
        List<Orphanage> orphanages = orphanageRepository.findNearbyOrphanages(latitude, longitude, radius);

        // Filter by type if provided
        if (type != null && !type.isBlank()) {
            orphanages = orphanages.stream()
                    .filter(o -> o.getType().equalsIgnoreCase(type))
                    .collect(Collectors.toList());
        }

        return orphanages.stream()
                .map(orphanage -> {
                    OrphanageResponse response = mapToResponse(orphanage);
                    // Calculate distance
                    double distance = DistanceCalculator.calculateDistance(
                            latitude, longitude,
                            orphanage.getLatitude(), orphanage.getLongitude()
                    );
                    response.setDistance(Math.round(distance * 100.0) / 100.0);
                    return response;
                })
                .sorted((a, b) -> Double.compare(a.getDistance(), b.getDistance()))
                .collect(Collectors.toList());
    }

    public OrphanageResponse getOrphanageById(Long id) {
        Orphanage orphanage = orphanageRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Orphanage not found"));

        return mapToResponse(orphanage);
    }

    @Transactional
    public OrphanageResponse updateOrphanage(String userEmail, Long orphanageId, Orphanage updateRequest) {
        User user = userRepository.findByEmail(userEmail)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        Orphanage orphanage = orphanageRepository.findById(orphanageId)
                .orElseThrow(() -> new ResourceNotFoundException("Orphanage not found"));

        // Check ownership
        if (!orphanage.getUser().getId().equals(user.getId())) {
            throw new UnauthorizedException("Not authorized to update this orphanage");
        }

        // Update allowed fields
        if (updateRequest.getName() != null) orphanage.setName(updateRequest.getName());
        if (updateRequest.getPhone() != null) orphanage.setPhone(updateRequest.getPhone());
        if (updateRequest.getAddress() != null) orphanage.setAddress(updateRequest.getAddress());
        if (updateRequest.getDescription() != null) orphanage.setDescription(updateRequest.getDescription());
        if (updateRequest.getCapacity() != null) orphanage.setCapacity(updateRequest.getCapacity());
        if (updateRequest.getCurrentOccupancy() != null) orphanage.setCurrentOccupancy(updateRequest.getCurrentOccupancy());
        if (updateRequest.getFacilities() != null) orphanage.setFacilities(updateRequest.getFacilities());
        if (updateRequest.getImageUrl() != null) orphanage.setImageUrl(updateRequest.getImageUrl());

        orphanage = orphanageRepository.save(orphanage);

        return mapToResponse(orphanage);
    }

    private OrphanageResponse mapToResponse(Orphanage orphanage) {
        return OrphanageResponse.builder()
                .id(orphanage.getId())
                .name(orphanage.getName())
                .email(orphanage.getEmail())
                .phone(orphanage.getPhone())
                .address(orphanage.getAddress())
                .latitude(orphanage.getLatitude())
                .longitude(orphanage.getLongitude())
                .registrationNumber(orphanage.getRegistrationNumber())
                .type(orphanage.getType())
                .capacity(orphanage.getCapacity())
                .currentOccupancy(orphanage.getCurrentOccupancy())
                .facilities(orphanage.getFacilities())
                .description(orphanage.getDescription())
                .imageUrl(orphanage.getImageUrl())
                .isVerified(orphanage.getIsVerified())
                .rating(orphanage.getRating())
                .totalDonations(orphanage.getTotalDonations())
                .createdAt(orphanage.getCreatedAt())
                .build();
    }
}