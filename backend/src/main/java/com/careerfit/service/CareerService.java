package com.careerfit.service;

import com.careerfit.dto.CareerDTO;
import com.careerfit.dto.RoadmapStepDTO;
import com.careerfit.model.Career;
import com.careerfit.repository.CareerRepository;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class CareerService {

    @Autowired
    private CareerRepository careerRepository;

    private final ObjectMapper objectMapper = new ObjectMapper();

    public CareerDTO getCareerById(Long careerId) {
        Career career = careerRepository.findById(careerId)
                .orElseThrow(() -> new RuntimeException("Career not found with id: " + careerId));

        return convertToDTO(career);
    }

    public CareerDTO convertToDTO(Career career) {
        CareerDTO dto = new CareerDTO();
        dto.setCareerId(career.getId());
        dto.setTitle(career.getTitle());
        dto.setDescription(career.getDescription());
        dto.setCategory(career.getCategory());
        dto.setAverageSalary(career.getAverageSalary());
        dto.setSalaryCurrency(career.getSalaryCurrency());
        dto.setDemandScore(career.getDemandScore());
        dto.setMinimumLearningTimeMonths(career.getMinimumLearningTimeMonths());
        dto.setIconUrl(career.getIconUrl());
        dto.setImageUrl(career.getImageUrl());

        // Parse JSON strings to Lists
        dto.setRequiredSkills(parseJsonArray(career.getRequiredSkills()));
        dto.setLearningResources(parseJsonArray(career.getLearningResources()));

        // Get roadmap steps from JSON (stored in career.roadmapSteps)
        dto.setRoadmapSteps(parseRoadmapSteps(career.getRoadmapSteps()));

        return dto;
    }

    private List<String> parseJsonArray(String jsonString) {
        if (jsonString == null || jsonString.trim().isEmpty()) {
            return new ArrayList<>();
        }

        try {
            return objectMapper.readValue(jsonString, new TypeReference<List<String>>() {
            });
        } catch (Exception e) {
            // If parsing fails, return empty list
            return new ArrayList<>();
        }
    }

    private List<RoadmapStepDTO> parseRoadmapSteps(String jsonString) {
        if (jsonString == null || jsonString.trim().isEmpty()) {
            return new ArrayList<>();
        }

        try {
            return objectMapper.readValue(jsonString, new TypeReference<List<RoadmapStepDTO>>() {
            });
        } catch (Exception e) {
            // If parsing fails, return empty list
            return new ArrayList<>();
        }
    }
}
