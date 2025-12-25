package com.careerfit.controller;

import com.careerfit.dto.CareerDTO;
import com.careerfit.service.CareerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/careers")
@CrossOrigin(origins = "*", maxAge = 3600)
public class CareerController {

    @Autowired
    private CareerService careerService;

    @GetMapping("/{id}")
    public ResponseEntity<CareerDTO> getCareerById(@PathVariable Long id) {
        try {
            CareerDTO career = careerService.getCareerById(id);
            return ResponseEntity.ok(career);
        } catch (RuntimeException e) {
            return ResponseEntity.notFound().build();
        }
    }
}
