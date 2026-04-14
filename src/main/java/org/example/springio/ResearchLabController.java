package org.example.springio;


import org.springframework.ai.chat.client.ChatClient;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/research")
public class ResearchLabController {

    private final ChatClient chatClient;
    private final FactoryRepository factoryRepo;
    private final ResearchFindingRepository findingRepo;

    public ResearchLabController(
            ChatClient.Builder builder,
            FactoryRepository factoryRepo,
            ResearchFindingRepository findingRepo) {
        this.factoryRepo = factoryRepo;
        this.findingRepo = findingRepo;
        this.chatClient = builder
                .defaultSystem("""
                    You are a factory production analyst for
                    Nautilus Automation Corporation. You analyze
                    factory data to find bottlenecks, inefficiencies,
                    and logical errors in production setups.
                    
                    When analyzing a factory:
                    1. List its machines and their assignments
                    2. For each recipe, check if the factory has
                       machines producing all required ingredients
                    3. Identify idle machines, mismatched tiers,
                       and supply chain gaps
                    4. Be specific — cite machine IDs, recipe names,
                       and exact numbers
                    """)
                .defaultToolNames("listFactories", "getMachines",
                        "getRecipeDetail", "listRecipes",
                        "getIdleMachines")
                .build();
    }

    public record AnalysisRequest(Long factoryId, String question) {}

    @PostMapping("/analyze")
    public ResearchFinding analyze(@RequestBody AnalysisRequest request) {
        Factory factory = factoryRepo.findById(request.factoryId())
                .orElseThrow();

        String analysis = chatClient.prompt()
                .user(request.question())
                .call()
                .content();

        ResearchFinding finding = new ResearchFinding(
                factory, request.question(), analysis);

        return findingRepo.save(finding);
    }

    @GetMapping("/findings/{factoryId}")
    public List<ResearchFinding> getFindings(
            @PathVariable Long factoryId) {
        return findingRepo
                .findByFactoryIdOrderByCreatedAtDesc(factoryId);
    }
}