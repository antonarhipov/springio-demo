package org.example.springio;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ResearchLabService {

    private final ResearchFindingRepository researchFindingRepository;

    public ResearchLabService(ResearchFindingRepository researchFindingRepository) {
        this.researchFindingRepository = researchFindingRepository;
    }

    @Transactional
    public List<ResearchFinding> getFindingForFactory(Long factoryId){
        return researchFindingRepository.findByFactoryIdOrderByCreatedAtDesc(factoryId);
    }
}
