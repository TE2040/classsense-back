package com.iot.alert.repository;

import com.iot.alert.model.Alert;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AlertRepository extends JpaRepository<Alert, Long> {
    List<Alert> findByStatus(String status);
    List<Alert> findByType(String type);
    List<Alert> findByDevice(String device);
    
    @Query("SELECT a FROM Alert a WHERE a.status = 'ACTIVE' ORDER BY a.alertTimestamp DESC")
    List<Alert> findActiveAlerts();
   
    
    @Query("SELECT a FROM Alert a WHERE a.alertTimestamp >= CURRENT_DATE ORDER BY a.alertTimestamp DESC")
    List<Alert> findTodaysAlerts();
}