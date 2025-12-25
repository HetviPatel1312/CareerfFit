package com.careerfit.repository;

import com.careerfit.model.User;
import com.careerfit.model.UserCareer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserCareerRepository extends JpaRepository<UserCareer, Long> {
    
    List<UserCareer> findByUserOrderByCreatedAtDesc(User user);
    
    List<UserCareer> findByUserAndIsBookmarkedTrue(User user);
    
    Optional<UserCareer> findByUserAndCareerId(User user, Long careerId);
    
    boolean existsByUserAndCareerId(User user, Long careerId);
    
    List<UserCareer> findByUserAndIsCompletedTrue(User user);
}

