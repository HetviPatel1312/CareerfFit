package com.careerfit.dto;

import com.fasterxml.jackson.annotation.JsonInclude;

import java.util.List;

@JsonInclude(JsonInclude.Include.NON_NULL)
public class RoadmapStepDTO {
    private Integer order;
    private String title;
    private String description;
    private String difficulty;
    private Integer estimatedTimeHours;
    private List<String> resources;

    // Constructors
    public RoadmapStepDTO() {
    }

    public RoadmapStepDTO(Integer order, String title, String description, String difficulty,
            Integer estimatedTimeHours, List<String> resources) {
        this.order = order;
        this.title = title;
        this.description = description;
        this.difficulty = difficulty;
        this.estimatedTimeHours = estimatedTimeHours;
        this.resources = resources;
    }

    // Getters and Setters
    public Integer getOrder() {
        return order;
    }

    public void setOrder(Integer order) {
        this.order = order;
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

    public List<String> getResources() {
        return resources;
    }

    public void setResources(List<String> resources) {
        this.resources = resources;
    }
}
