package com.iot.alert.controller;

import com.iot.alert.model.Alert;
import com.iot.alert.service.AlertProcessingService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/alerts")
@CrossOrigin(origins = "*")
public class AlertController {

    @Autowired
    private AlertProcessingService alertProcessingService;

    @PostMapping
    public ResponseEntity<?> createAlert(@RequestBody Alert alert) {
        try {
            Alert createdAlert = alertProcessingService.createAlert(alert);
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("alert", createdAlert);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error creating alert: " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }

    @GetMapping
    public ResponseEntity<List<Alert>> getAllAlerts() {
        List<Alert> alerts = alertProcessingService.getAllAlerts();
        return ResponseEntity.ok(alerts);
    }

    @GetMapping("/active")
    public ResponseEntity<List<Alert>> getActiveAlerts() {
        List<Alert> alerts = alertProcessingService.getActiveAlerts();
        return ResponseEntity.ok(alerts);
    }

    @GetMapping("/type/{type}")
    public ResponseEntity<List<Alert>> getAlertsByType(@PathVariable String type) {
        List<Alert> alerts = alertProcessingService.getAlertsByType(type);
        return ResponseEntity.ok(alerts);
    }

    @GetMapping("/device/{device}")
    public ResponseEntity<List<Alert>> getAlertsByDevice(@PathVariable String device) {
        List<Alert> alerts = alertProcessingService.getAlertsByDevice(device);
        return ResponseEntity.ok(alerts);
    }

    @GetMapping("/today")
    public ResponseEntity<List<Alert>> getTodaysAlerts() {
        List<Alert> alerts = alertProcessingService.getTodaysAlerts();
        return ResponseEntity.ok(alerts);
    }

    @PutMapping("/{id}/acknowledge")
    public ResponseEntity<?> acknowledgeAlert(@PathVariable Long id) {
        try {
            Alert alert = alertProcessingService.acknowledgeAlert(id);
            if (alert != null) {
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("alert", alert);
                return ResponseEntity.ok(response);
            } else {
                return ResponseEntity.notFound().build();
            }
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error acknowledging alert: " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }

    @PutMapping("/{id}/resolve")
    public ResponseEntity<?> resolveAlert(@PathVariable Long id) {
        try {
            Alert alert = alertProcessingService.resolveAlert(id);
            if (alert != null) {
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("alert", alert);
                return ResponseEntity.ok(response);
            } else {
                return ResponseEntity.notFound().build();
            }
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error resolving alert: " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> deleteAlert(@PathVariable Long id) {
        try {
            alertProcessingService.deleteAlert(id);
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("message", "Alert deleted successfully");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error deleting alert: " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }

    @PostMapping("/process")
    public ResponseEntity<?> processSensorData(@RequestBody Map<String, Object> sensorData) {
        try {
            String sensorType = (String) sensorData.get("sensorType");
            Double value = Double.valueOf(sensorData.get("value").toString());
            Double threshold = Double.valueOf(sensorData.get("threshold").toString());
            String device = (String) sensorData.get("device");
            
            if (alertProcessingService.shouldGenerateAlert(sensorType, value, threshold)) {
                String severity = alertProcessingService.determineSeverity(sensorType, value, threshold);
                String description = String.format("High %s alert: Current value %.2f exceeds threshold %.2f", 
                                                 sensorType, value, threshold);
                
                Alert alert = alertProcessingService.createAlert(
                    sensorType, value.floatValue(), description, 
                    threshold.floatValue(), device, severity
                );
                
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("alertGenerated", true);
                response.put("alert", alert);
                return ResponseEntity.ok(response);
            } else {
                Map<String, Object> response = new HashMap<>();
                response.put("success", true);
                response.put("alertGenerated", false);
                response.put("message", "No alert generated - values within normal range");
                return ResponseEntity.ok(response);
            }
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error processing sensor  " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }
}