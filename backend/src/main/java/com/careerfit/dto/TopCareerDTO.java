package com.careerfit.dto;

public class TopCareerDTO {

    private Long careerId;
    private String careerTitle;
    private String category;
    private Long selectionCount;

    // Constructors
    public TopCareerDTO() {
    }

    public TopCareerDTO(Long careerId, String careerTitle, String category, Long selectionCount) {
        this.careerId = careerId;
        this.careerTitle = careerTitle;
        this.category = category;
        this.selectionCount = selectionCount;
    }

    // Getters and Setters
    public Long getCareerId() {
        return careerId;
    }

    public void setCareerId(Long careerId) {
        this.careerId = careerId;
    }

    public String getCareerTitle() {
        return careerTitle;
    }

    public void setCareerTitle(String careerTitle) {
        this.careerTitle = careerTitle;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public Long getSelectionCount() {
        return selectionCount;
    }

    public void setSelectionCount(Long selectionCount) {
        this.selectionCount = selectionCount;
    }
}
