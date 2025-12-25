package com.careerfit.repository;

import com.careerfit.model.User;
import com.careerfit.model.UserCareer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserCareerRepository extends JpaRepository<UserCareer, Long> {

    List<UserCareer> findByUserOrderByCreatedAtDesc(User user);

    List<UserCareer> findByUserAndIsBookmarkedTrue(User user);

    @Query("SELECT uc FROM UserCareer uc WHERE uc.user = :user AND uc.career.id = :careerId")
    Optional<UserCareer> findByUserAndCareerId(@Param("user") User user, @Param("careerId") Long careerId);

    @Query("SELECT CASE WHEN COUNT(uc) > 0 THEN true ELSE false END FROM UserCareer uc WHERE uc.user = :user AND uc.career.id = :careerId")
    boolean existsByUserAndCareerId(@Param("user") User user, @Param("careerId") Long careerId);

    List<UserCareer> findByUserAndIsCompletedTrue(User user);
}
