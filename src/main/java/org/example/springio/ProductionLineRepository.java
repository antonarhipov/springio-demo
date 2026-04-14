package org.example.springio;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductionLineRepository 
        extends JpaRepository<ProductionLine, Long> {

    List<ProductionLine> findByFactoryId(Long factoryId);
}