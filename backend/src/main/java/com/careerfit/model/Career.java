package com.careerfit.model;

import jakarta.persistence.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(name = "careers")
@EntityListeners(AuditingEntityListener.class)
public class Career {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String title;
    
    @Column(columnDefinition = "TEXT")
    private String description;
    
    @Column
    private String category;
    
    @Column
    private Double averageSalary;
    
    @Column
    private String salaryCurrency = "USD";
    
    @Column
    private Integer demandScore; // 1-100
    
    @Column(columnDefinition = "TEXT")
    private String requiredSkills; // JSON array
    
    @Column(columnDefinition = "TEXT")
    private String learningResources; // JSON array
    
    @Column(columnDefinition = "TEXT")
    private String roadmapSteps; // JSON array
    
    @Column
    private Integer minimumLearningTimeMonths;
    
    @Column
    private String iconUrl;
    
    @Column
    private String imageUrl;
    
    @CreatedDate
    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @LastModifiedDate
    private LocalDateTime updatedAt;
    
    // Constructors
    public Career() {}
    
    public Career(String title, String description, String category) {
        this.title = title;
        this.description = description;
        this.category = category;
    }
    
    // Getters and Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public String getTitle() {
        return title;
    }
    
    public void setTitle(String title) {
        this.title = title;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public String getCategory() {
        return category;
    }
    
    public void setCategory(String category) {
        this.category = category;
    }
    
    public Double getAverageSalary() {
        return averageSalary;
    }
    
    public void setAverageSalary(Double averageSalary) {
        this.averageSalary = averageSalary;
    }
    
    public String getSalaryCurrency() {
        return salaryCurrency;
    }
    
    public void setSalaryCurrency(String salaryCurrency) {
        this.salaryCurrency = salaryCurrency;
    }
    
    public Integer getDemandScore() {
        return demandScore;
    }
    
    public void setDemandScore(Integer demandScore) {
        this.demandScore = demandScore;
    }
    
    public String getRequiredSkills() {
        return requiredSkills;
    }
    
    public void setRequiredSkills(String requiredSkills) {
        this.requiredSkills = requiredSkills;
    }
    
    public String getLearningResources() {
        return learningResources;
    }
    
    public void setLearningResources(String learningResources) {
        this.learningResources = learningResources;
    }
    
    public String getRoadmapSteps() {
        return roadmapSteps;
    }
    
    public void setRoadmapSteps(String roadmapSteps) {
        this.roadmapSteps = roadmapSteps;
    }
    
    public Integer getMinimumLearningTimeMonths() {
        return minimumLearningTimeMonths;
    }
    
    public void setMinimumLearningTimeMonths(Integer minimumLearningTimeMonths) {
        this.minimumLearningTimeMonths = minimumLearningTimeMonths;
    }
    
    public String getIconUrl() {
        return iconUrl;
    }
    
    public void setIconUrl(String iconUrl) {
        this.iconUrl = iconUrl;
    }
    
    public String getImageUrl() {
        return imageUrl;
    }
    
    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }
    
    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
    
    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
    
    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }
    
    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }
}

