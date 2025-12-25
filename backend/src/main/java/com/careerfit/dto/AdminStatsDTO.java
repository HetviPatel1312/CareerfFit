package com.careerfit.dto;

public class AdminStatsDTO {

    private Long totalUsers;
    private Long newUsersToday;
    private Long newUsersThisWeek;
    private Long assessmentsCompletedToday;
    private Long totalCareers;
    private Long roadmapsUpdated;
    private Long pendingApprovals;

    // Constructors
    public AdminStatsDTO() {
    }

    public AdminStatsDTO(Long totalUsers, Long newUsersToday, Long newUsersThisWeek,
            Long assessmentsCompletedToday, Long totalCareers,
            Long roadmapsUpdated, Long pendingApprovals) {
        this.totalUsers = totalUsers;
        this.newUsersToday = newUsersToday;
        this.newUsersThisWeek = newUsersThisWeek;
        this.assessmentsCompletedToday = assessmentsCompletedToday;
        this.totalCareers = totalCareers;
        this.roadmapsUpdated = roadmapsUpdated;
        this.pendingApprovals = pendingApprovals;
    }

    // Getters and Setters
    public Long getTotalUsers() {
        return totalUsers;
    }

    public void setTotalUsers(Long totalUsers) {
        this.totalUsers = totalUsers;
    }

    public Long getNewUsersToday() {
        return newUsersToday;
    }

    public void setNewUsersToday(Long newUsersToday) {
        this.newUsersToday = newUsersToday;
    }

    public Long getNewUsersThisWeek() {
        return newUsersThisWeek;
    }

    public void setNewUsersThisWeek(Long newUsersThisWeek) {
        this.newUsersThisWeek = newUsersThisWeek;
    }

    public Long getAssessmentsCompletedToday() {
        return assessmentsCompletedToday;
    }

    public void setAssessmentsCompletedToday(Long assessmentsCompletedToday) {
        this.assessmentsCompletedToday = assessmentsCompletedToday;
    }

    public Long getTotalCareers() {
        return totalCareers;
    }

    public void setTotalCareers(Long totalCareers) {
        this.totalCareers = totalCareers;
    }

    public Long getRoadmapsUpdated() {
        return roadmapsUpdated;
    }

    public void setRoadmapsUpdated(Long roadmapsUpdated) {
        this.roadmapsUpdated = roadmapsUpdated;
    }

    public Long getPendingApprovals() {
        return pendingApprovals;
    }

    public void setPendingApprovals(Long pendingApprovals) {
        this.pendingApprovals = pendingApprovals;
    }
}
