package com.careerfit.model;

import jakarta.persistence.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(name = "roadmap_resources")
@EntityListeners(AuditingEntityListener.class)
public class RoadmapResource {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "roadmap_id", nullable = false)
    private CareerRoadmap roadmap;
    
    @Column(nullable = false)
    private String resourceName;
    
    @Column(columnDefinition = "TEXT")
    private String description;
    
    @Column
    private String resourceType; // Course, Book, Video, Article, etc.
    
    @Column
    private String url;
    
    @Column
    private String difficulty; // Beginner, Intermediate, Advanced
    
    @Column
    private Integer estimatedTimeHours;
    
    @Column
    private Boolean isFree = true;
    
    @Column
    private String language = "English";
    
    @CreatedDate
    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;
    
    @LastModifiedDate
    private LocalDateTime updatedAt;
    
    // Constructors
    public RoadmapResource() {}
    
    public RoadmapResource(CareerRoadmap roadmap, String resourceName, String description) {
        this.roadmap = roadmap;
        this.resourceName = resourceName;
        this.description = description;
    }
    
    // Getters and Setters
    public Long getId() {
        return id;
    }
    
    public void setId(Long id) {
        this.id = id;
    }
    
    public CareerRoadmap getRoadmap() {
        return roadmap;
    }
    
    public void setRoadmap(CareerRoadmap roadmap) {
        this.roadmap = roadmap;
    }
    
    public String getResourceName() {
        return resourceName;
    }
    
    public void setResourceName(String resourceName) {
        this.resourceName = resourceName;
    }
    
    public String getDescription() {
        return description;
    }
    
    public void setDescription(String description) {
        this.description = description;
    }
    
    public String getResourceType() {
        return resourceType;
    }
    
    public void setResourceType(String resourceType) {
        this.resourceType = resourceType;
    }
    
    public String getUrl() {
        return url;
    }
    
    public void setUrl(String url) {
        this.url = url;
    }
    
    public String getDifficulty() {
        return difficulty;
    }
    
    public void setDifficulty(String difficulty) {
        this.difficulty = difficulty;
    }
    
    public Integer getEstimatedTimeHours() {
        return estimatedTimeHours;
    }
    
    public void setEstimatedTimeHours(Integer estimatedTimeHours) {
        this.estimatedTimeHours = estimatedTimeHours;
    }
    
    public Boolean getIsFree() {
        return isFree;
    }
    
    public void setIsFree(Boolean isFree) {
        this.isFree = isFree;
    }
    
    public String getLanguage() {
        return language;
    }
    
    public void setLanguage(String language) {
        this.language = language;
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
