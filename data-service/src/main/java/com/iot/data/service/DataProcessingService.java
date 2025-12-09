package com.iot.data.service;

import com.influxdb.client.InfluxDBClient;
import com.influxdb.client.QueryApi;
import com.influxdb.client.WriteApi;
import com.influxdb.client.domain.WritePrecision;
import com.influxdb.client.write.Point;
import com.influxdb.query.FluxRecord;
import com.influxdb.query.FluxTable;
import com.iot.data.model.SensorDataPoint;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class DataProcessingService {

    @Autowired
    private InfluxDBClient influxDBClient;

    @Value("${influxdb.bucket}")
    private String bucket;

    @Value("${influxdb.org}")
    private String org;

    public void writeSensorData(SensorDataPoint dataPoint) {
        try (WriteApi writeApi = influxDBClient.getWriteApi()) {
            Point point = Point.measurement("sensor_data")
                    .addTag("device_id", dataPoint.getDeviceId())
                    .addTag("sensor_name", dataPoint.getSensorName())
                    .addTag("sensor_type", dataPoint.getSensorType())
                    .addField("value", dataPoint.getValue())
                    .addField("unit", dataPoint.getUnit())
                    .time(dataPoint.getTimestamp(), WritePrecision.NS);

            writeApi.writePoint(point);
        }
    }

    public List<SensorDataPoint> querySensorData(String deviceId, int hours) {
        String flux = String.format(
            "from(bucket: \"%s\") " +
            "|> range(start: -%dh) " +
            "|> filter(fn: (r) => r[\"_measurement\"] == \"sensor_data\") " +
            "|> filter(fn: (r) => r[\"device_id\"] == \"%s\")",
            bucket, hours, deviceId
        );

        QueryApi queryApi = influxDBClient.getQueryApi();
        List<FluxTable> tables = queryApi.query(flux, org);
        
        return tables.stream()
                .flatMap(table -> table.getRecords().stream())
                .map(this::convertToSensorDataPoint)
                .collect(Collectors.toList());
    }

    public List<SensorDataPoint> querySensorDataByType(String sensorType, int hours) {
        String flux = String.format(
            "from(bucket: \"%s\") " +
            "|> range(start: -%dh) " +
            "|> filter(fn: (r) => r[\"_measurement\"] == \"sensor_data\") " +
            "|> filter(fn: (r) => r[\"sensor_type\"] == \"%s\")",
            bucket, hours, sensorType
        );

        QueryApi queryApi = influxDBClient.getQueryApi();
        List<FluxTable> tables = queryApi.query(flux, org);
        
        return tables.stream()
                .flatMap(table -> table.getRecords().stream())
                .map(this::convertToSensorDataPoint)
                .collect(Collectors.toList());
    }

    private SensorDataPoint convertToSensorDataPoint(FluxRecord record) {
        SensorDataPoint point = new SensorDataPoint();
        point.setDeviceId(record.getValueByKey("device_id").toString());
        point.setSensorName(record.getValueByKey("sensor_name").toString());
        point.setSensorType(record.getValueByKey("sensor_type").toString());
        point.setValue(Double.valueOf(record.getValue().toString()));
        point.setUnit(record.getValueByKey("unit").toString());
        point.setTimestamp(record.getTime());
        return point;
    }

    // Data aggregation methods
    public Double getAverageValue(String deviceId, String sensorType, int hours) {
        String flux = String.format(
            "from(bucket: \"%s\") " +
            "|> range(start: -%dh) " +
            "|> filter(fn: (r) => r[\"_measurement\"] == \"sensor_data\") " +
            "|> filter(fn: (r) => r[\"device_id\"] == \"%s\" and r[\"sensor_type\"] == \"%s\") " +
            "|> mean()",
            bucket, hours, deviceId, sensorType
        );

        QueryApi queryApi = influxDBClient.getQueryApi();
        List<FluxTable> tables = queryApi.query(flux, org);
        
        if (!tables.isEmpty() && !tables.get(0).getRecords().isEmpty()) {
            FluxRecord record = tables.get(0).getRecords().get(0);
            return Double.valueOf(record.getValue().toString());
        }
        return null;
    }

    public Double getMaxValue(String deviceId, String sensorType, int hours) {
        String flux = String.format(
            "from(bucket: \"%s\") " +
            "|> range(start: -%dh) " +
            "|> filter(fn: (r) => r[\"_measurement\"] == \"sensor_data\") " +
            "|> filter(fn: (r) => r[\"device_id\"] == \"%s\" and r[\"sensor_type\"] == \"%s\") " +
            "|> max()",
            bucket, hours, deviceId, sensorType
        );

        QueryApi queryApi = influxDBClient.getQueryApi();
        List<FluxTable> tables = queryApi.query(flux, org);
        
        if (!tables.isEmpty() && !tables.get(0).getRecords().isEmpty()) {
            FluxRecord record = tables.get(0).getRecords().get(0);
            return Double.valueOf(record.getValue().toString());
        }
        return null;
    }

    public Double getMinValue(String deviceId, String sensorType, int hours) {
        String flux = String.format(
            "from(bucket: \"%s\") " +
            "|> range(start: -%dh) " +
            "|> filter(fn: (r) => r[\"_measurement\"] == \"sensor_data\") " +
            "|> filter(fn: (r) => r[\"device_id\"] == \"%s\" and r[\"sensor_type\"] == \"%s\") " +
            "|> min()",
            bucket, hours, deviceId, sensorType
        );

        QueryApi queryApi = influxDBClient.getQueryApi();
        List<FluxTable> tables = queryApi.query(flux, org);
        
        if (!tables.isEmpty() && !tables.get(0).getRecords().isEmpty()) {
            FluxRecord record = tables.get(0).getRecords().get(0);
            return Double.valueOf(record.getValue().toString());
        }
        return null;
    }
}