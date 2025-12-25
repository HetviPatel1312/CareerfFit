package com.careerfit.repository;

import com.careerfit.model.Career;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CareerRepository extends JpaRepository<Career, Long> {

    List<Career> findByCategory(String category);

    @Query("SELECT c FROM Career c WHERE c.title LIKE %:keyword% OR c.description LIKE %:keyword%")
    List<Career> findByTitleOrDescriptionContaining(@Param("keyword") String keyword);

    List<Career> findByDemandScoreGreaterThanEqual(Integer minDemandScore);

    List<Career> findByCategoryAndDemandScoreGreaterThanEqual(String category, Integer minDemandScore);

    java.util.Optional<Career> findFirstByTitle(String title);
}
