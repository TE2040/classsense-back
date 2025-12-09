package com.iot.data.model;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.Instant;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class SensorDataPoint {
    private String deviceId;
    private String sensorName;
    private String sensorType;
    private Double value;
    private String unit;
    private Instant timestamp;
}