package com.resqcare.repository;

import com.resqcare.model.User;
import com.resqcare.model.enums.UserType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    
    Boolean existsByEmail(String email);
    
    Boolean existsByRegistrationNumber(String registrationNumber);
    
    List<User> findByUserType(UserType userType);
    
    List<User> findByIsVerified(Boolean isVerified);
}