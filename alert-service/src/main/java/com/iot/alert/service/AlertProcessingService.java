package com.iot.alert.service;

import com.iot.alert.model.Alert;
import com.iot.alert.repository.AlertRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class AlertProcessingService {

    private final AlertRepository alertRepository;

    // Constructor Injection
    public AlertProcessingService(AlertRepository alertRepository) {
        this.alertRepository = alertRepository;
    }

    public Alert createAlert(Alert alert) {
        return alertRepository.save(alert);
    }
    public Alert createAlert(String type, Float value, String description, 
                           Float threshold, String device, String severity) {
        Alert alert = new Alert();
        alert.setType(type);
        alert.setValue(value);
        alert.setDescription(description);
        alert.setThreshold(threshold);
        alert.setDevice(device);
        alert.setSeverity(severity);
        alert.setAlertTimestamp(LocalDateTime.now());
        return alertRepository.save(alert);
    }

    public List<Alert> getAllAlerts() {
        return alertRepository.findAll();
    }

    public List<Alert> getActiveAlerts() {
        return alertRepository.findActiveAlerts();
    }

    public List<Alert> getAlertsByType(String type) {
        return alertRepository.findByType(type);
    }

    public List<Alert> getAlertsByDevice(String device) {
        return alertRepository.findByDevice(device);
    }

    public List<Alert> getTodaysAlerts() {
        return alertRepository.findTodaysAlerts();
    }

    public Alert acknowledgeAlert(Long id) {
        return alertRepository.findById(id).map(alert -> {
            alert.setStatus("ACKNOWLEDGED");
            return alertRepository.save(alert);
        }).orElse(null);
    }

    public Alert resolveAlert(Long id) {
        return alertRepository.findById(id).map(alert -> {
            alert.setStatus("RESOLVED");
            return alertRepository.save(alert);
        }).orElse(null);
    }

    public void deleteAlert(Long id) {
        alertRepository.deleteById(id);
    }

    // Alert processing logic
    public boolean shouldGenerateAlert(String sensorType, Double currentValue, Double threshold) {
        switch (sensorType.toLowerCase()) {
            case "temperature":
                return currentValue > threshold;
            case "humidity":
                return currentValue > threshold;
            case "co2":
                return currentValue > threshold;
            case "pressure":
                // For pressure, alert if outside normal range
                return currentValue < threshold * 0.9 || currentValue > threshold * 1.1;
            default:
                return false;
        }
    }

    public String determineSeverity(String sensorType, Double currentValue, Double threshold) {
        double ratio = currentValue / threshold;
        
        if (ratio > 1.5) {
            return "CRITICAL";
        } else if (ratio > 1.2) {
            return "HIGH";
        } else if (ratio > 1.0) {
            return "MEDIUM";
        } else {
            return "LOW";
        }
    }
}