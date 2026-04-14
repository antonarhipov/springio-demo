package org.example.springio;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ResearchFindingRepository 
        extends JpaRepository<ResearchFinding, Long> {

    List<ResearchFinding> findByFactoryIdOrderByCreatedAtDesc(
            Long factoryId);
}