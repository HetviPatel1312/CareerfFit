package com.careerfit.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.List;

@JsonInclude(JsonInclude.Include.NON_NULL)
public class CareerDTO {
    private Long careerId;
    private String title;
    private String description;
    private String category;
    private Double averageSalary;
    private String salaryCurrency;
    private Integer demandScore;
    private List<String> requiredSkills;
    private List<String> learningResources;
    private List<RoadmapStepDTO> roadmapSteps;
    private Integer minimumLearningTimeMonths;
    private String iconUrl;
    private String imageUrl;
    private Integer matchScore;

    // Constructors
    public CareerDTO() {
    }

    // Getters and Setters
    public Long getCareerId() {
        return careerId;
    }

    public void setCareerId(Long careerId) {
        this.careerId = careerId;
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

    public List<String> getRequiredSkills() {
        return requiredSkills;
    }

    public void setRequiredSkills(List<String> requiredSkills) {
        this.requiredSkills = requiredSkills;
    }

    public List<String> getLearningResources() {
        return learningResources;
    }

    public void setLearningResources(List<String> learningResources) {
        this.learningResources = learningResources;
    }

    public List<RoadmapStepDTO> getRoadmapSteps() {
        return roadmapSteps;
    }

    public void setRoadmapSteps(List<RoadmapStepDTO> roadmapSteps) {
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

    public Integer getMatchScore() {
        return matchScore;
    }

    public void setMatchScore(Integer matchScore) {
        this.matchScore = matchScore;
    }
}
