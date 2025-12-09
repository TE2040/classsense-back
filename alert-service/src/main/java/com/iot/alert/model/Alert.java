package com.iot.alert.model;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "alerts")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Alert {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String type;
    private Float value;
    private String description;
    private Float threshold;

    @Column(name = "timestamp")
    private LocalDateTime alertTimestamp;

    @Column(name = "status")
    private String status; // Only one status field!

     @Column(name = "severity")
    private String severity;

    private String device;

    // If you want severity and createdAt persisted, add columns to your DB and uncomment below:
    // @Column(name = "severity")
    // private String severity;
    // @Column(name = "created_at")
    // private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        if (alertTimestamp == null) {
            alertTimestamp = LocalDateTime.now();
        }
        // If you add createdAt, set it here
        // if (createdAt == null) {
        //     createdAt = LocalDateTime.now();
        // }
    }
}