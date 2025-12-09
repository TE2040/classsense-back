package com.iot.data.controller;

import com.iot.data.model.SensorDataPoint;
import com.iot.data.service.DataProcessingService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/data")
@CrossOrigin(origins = "*")
public class DataController {

    @Autowired
    private DataProcessingService dataProcessingService;

    @PostMapping("/sensor-data")
    public ResponseEntity<?> writeSensorData(@RequestBody SensorDataPoint dataPoint) {
        try {
            dataProcessingService.writeSensorData(dataPoint);
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("message", "Sensor data written successfully");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error writing sensor data: " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }

    @GetMapping("/sensor-data/{deviceId}")
    public ResponseEntity<?> getSensorData(
            @PathVariable String deviceId,
            @RequestParam(required = false, defaultValue = "24") Integer hours) {
        try {
            List<SensorDataPoint> data = dataProcessingService.querySensorData(deviceId, hours);
            Map<String, Object> response = new HashMap<>();
            response.put("deviceId", deviceId);
            response.put("hours", hours);
            response.put("data", data);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error retrieving sensor  " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }

    @GetMapping("/sensor-data/type/{sensorType}")
    public ResponseEntity<?> getSensorDataByType(
            @PathVariable String sensorType,
            @RequestParam(required = false, defaultValue = "24") Integer hours) {
        try {
            List<SensorDataPoint> data = dataProcessingService.querySensorDataByType(sensorType, hours);
            Map<String, Object> response = new HashMap<>();
            response.put("sensorType", sensorType);
            response.put("hours", hours);
            response.put("data", data);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error retrieving sensor  " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }

    @GetMapping("/analytics/{deviceId}/{sensorType}")
    public ResponseEntity<?> getDataAnalytics(
            @PathVariable String deviceId,
            @PathVariable String sensorType,
            @RequestParam(required = false, defaultValue = "24") Integer hours) {
        try {
            Double average = dataProcessingService.getAverageValue(deviceId, sensorType, hours);
            Double max = dataProcessingService.getMaxValue(deviceId, sensorType, hours);
            Double min = dataProcessingService.getMinValue(deviceId, sensorType, hours);
            
            Map<String, Object> analytics = new HashMap<>();
            analytics.put("average", average);
            analytics.put("max", max);
            analytics.put("min", min);
            analytics.put("deviceId", deviceId);
            analytics.put("sensorType", sensorType);
            analytics.put("hours", hours);
            
            return ResponseEntity.ok(analytics);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", "Error retrieving analytics: " + e.getMessage());
            return ResponseEntity.badRequest().body(response);
        }
    }
}