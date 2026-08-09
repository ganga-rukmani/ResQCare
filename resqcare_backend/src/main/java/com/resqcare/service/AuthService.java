package com.resqcare.service;

import com.resqcare.dto.request.LoginRequest;
import com.resqcare.dto.request.RegisterRequest;
import com.resqcare.dto.response.AuthResponse;
import com.resqcare.dto.response.UserResponse;
import com.resqcare.exception.BadRequestException;
import com.resqcare.exception.UnauthorizedException;
import com.resqcare.model.Orphanage;
import com.resqcare.model.User;
import com.resqcare.model.enums.UserType;
import com.resqcare.repository.OrphanageRepository;
import com.resqcare.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.modelmapper.ModelMapper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final OrphanageRepository orphanageRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final ModelMapper modelMapper;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        // Validate email uniqueness
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BadRequestException("Email already registered");
        }

        // Validate orphanage registration
        if (request.getUserType() == UserType.ORPHANAGE) {
            if (request.getOrganizationName() == null || request.getOrganizationName().isBlank()) {
                throw new BadRequestException("Organization name is required for orphanage registration");
            }
            if (request.getRegistrationNumber() == null || request.getRegistrationNumber().isBlank()) {
                throw new BadRequestException("Registration number is required for orphanage registration");
            }
            if (orphanageRepository.existsByRegistrationNumber(request.getRegistrationNumber())) {
                throw new BadRequestException("Registration number already exists");
            }
        }

        // Create user
        User user = new User();
        user.setName(request.getName());
        user.setEmail(request.getEmail());
        user.setPhone(request.getPhone());
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setUserType(request.getUserType());
        user.setOrganizationName(request.getOrganizationName());
        user.setRegistrationNumber(request.getRegistrationNumber());
        user.setAddress(request.getAddress());
        user.setLatitude(request.getLatitude());
        user.setLongitude(request.getLongitude());
        user.setIsVerified(false);

        user = userRepository.save(user);

        // Create orphanage profile if user type is ORPHANAGE
        if (request.getUserType() == UserType.ORPHANAGE) {
            Orphanage orphanage = new Orphanage();
            orphanage.setUser(user);
            orphanage.setName(request.getOrganizationName());
            orphanage.setEmail(request.getEmail());
            orphanage.setPhone(request.getPhone());
            orphanage.setAddress(request.getAddress());
            orphanage.setLatitude(request.getLatitude());
            orphanage.setLongitude(request.getLongitude());
            orphanage.setRegistrationNumber(request.getRegistrationNumber());
            orphanage.setType(request.getType() != null ? request.getType() : "Children");
            orphanage.setCapacity(request.getCapacity() != null ? request.getCapacity() : 50);
            orphanage.setCurrentOccupancy(request.getCurrentOccupancy() != null ? request.getCurrentOccupancy() : 0);
            orphanage.setDescription(request.getDescription() != null ? request.getDescription() : "Welcome to " + request.getOrganizationName());
            orphanage.setFacilities(request.getFacilities() != null ? request.getFacilities() : new ArrayList<>());
            orphanage.setIsVerified(false);

            orphanageRepository.save(orphanage);
        }

        // Generate token
        String token = jwtService.generateToken(user.getEmail());

        // Build response
        UserResponse userResponse = modelMapper.map(user, UserResponse.class);

        return AuthResponse.builder()
                .token(token)
                .user(userResponse)
                .build();
    }

    public AuthResponse login(LoginRequest request) {
        // Find user by email
        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new UnauthorizedException("Invalid credentials"));

        // Verify password
        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new UnauthorizedException("Invalid credentials");
        }

        // Generate token
        String token = jwtService.generateToken(user.getEmail());

        // Build response
        UserResponse userResponse = modelMapper.map(user, UserResponse.class);

        return AuthResponse.builder()
                .token(token)
                .user(userResponse)
                .build();
    }

    public UserResponse getProfile(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        return modelMapper.map(user, UserResponse.class);
    }

    @Transactional
    public UserResponse updateProfile(String email, User updateRequest) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UnauthorizedException("User not found"));

        // Update allowed fields
        if (updateRequest.getName() != null) {
            user.setName(updateRequest.getName());
        }
        if (updateRequest.getPhone() != null) {
            user.setPhone(updateRequest.getPhone());
        }
        if (updateRequest.getAddress() != null) {
            user.setAddress(updateRequest.getAddress());
        }
        if (updateRequest.getLatitude() != null) {
            user.setLatitude(updateRequest.getLatitude());
        }
        if (updateRequest.getLongitude() != null) {
            user.setLongitude(updateRequest.getLongitude());
        }

        user = userRepository.save(user);

        return modelMapper.map(user, UserResponse.class);
    }
}