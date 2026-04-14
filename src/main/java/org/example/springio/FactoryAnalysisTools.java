package org.example.springio;

import com.fasterxml.jackson.annotation.JsonPropertyDescription;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Description;

import java.math.BigDecimal;
import java.util.List;
import java.util.function.Function;

@Configuration
public class FactoryAnalysisTools {

    // -- DTOs for clean serialization to the AI --

    public record FactoryInfo(
            Long id, String name, String description,
            int powerBudgetKw) {}

    public record MachineInfo(
            Long id, String machineType, int tier,
            BigDecimal speedMultiplier, String status,
            String assignedRecipeName) {}

    public record RecipeInfo(
            Long id, String name, BigDecimal craftingTime,
            int resultCount, String resultItemName,
            String machineType) {}

    public record IngredientInfo(
            String itemName, int quantity) {}

    public record RecipeDetail(
            RecipeInfo recipe, 
            List<IngredientInfo> ingredients) {}

    // -- Tool: List all factories --

    public record ListFactoriesRequest(
            @JsonPropertyDescription("This parameter is not used")
            String _unused) {}

    @Bean
    @Description("List all factories with their basic information")
    public Function<ListFactoriesRequest, List<FactoryInfo>> listFactories(
            FactoryRepository factoryRepo) {
        return request -> factoryRepo.findAll().stream()
                .map(f -> new FactoryInfo(
                        f.getId(), f.getName(),
                        f.getDescription(), f.getPowerBudgetKw()))
                .toList();
    }

    // -- Tool: Get machines in a factory --

    public record GetMachinesRequest(Long factoryId) {}

    @Bean
    @Description("Get all machines in a factory with their assigned "
            + "recipes and status")
    public Function<GetMachinesRequest, List<MachineInfo>> getMachines(
            MachineRepository machineRepo) {
        return request -> machineRepo
                .findByFactoryId(request.factoryId()).stream()
                .map(m -> new MachineInfo(
                        m.getId(), m.getMachineType(), m.getTier(),
                        m.getSpeedMultiplier(), m.getStatus().name(),
                        m.getAssignedRecipe() != null
                                ? m.getAssignedRecipe().getName()
                                : null))
                .toList();
    }

    // -- Tool: Get recipe details with ingredients --

    public record GetRecipeDetailRequest(Long recipeId) {}

    @Bean
    @Description("Get a recipe's full details including all "
            + "required ingredients and quantities")
    public Function<GetRecipeDetailRequest, RecipeDetail> getRecipeDetail(
            RecipeRepository recipeRepo,
            RecipeIngredientRepository ingredientRepo,
            ItemRepository itemRepo) {
        return request -> {
            Recipe r = recipeRepo.findById(request.recipeId())
                    .orElseThrow();

            RecipeInfo info = new RecipeInfo(
                    r.getId(), r.getName(), r.getCraftingTime(),
                    r.getResultCount(),
                    r.getResultItem().getName(),
                    r.getMachineType());

            List<IngredientInfo> ingredients = ingredientRepo
                    .findByRecipeId(r.getId()).stream()
                    .map(ri -> new IngredientInfo(
                            ri.getItem().getName(),
                            ri.getQuantity()))
                    .toList();

            return new RecipeDetail(info, ingredients);
        };
    }

    // -- Tool: Get all recipes (overview) --

    public record ListRecipesRequest(
            @JsonPropertyDescription("This parameter is not used")
            String _unused) {}

    @Bean
    @Description("List all recipes with their result items, "
            + "crafting times, and machine types")
    public Function<ListRecipesRequest, List<RecipeInfo>> listRecipes(
            RecipeRepository recipeRepo) {
        return request -> recipeRepo.findAll().stream()
                .map(r -> new RecipeInfo(
                        r.getId(), r.getName(), r.getCraftingTime(),
                        r.getResultCount(),
                        r.getResultItem().getName(),
                        r.getMachineType()))
                .toList();
    }

    // -- Tool: Find idle machines --

    public record GetIdleMachinesRequest(Long factoryId) {}

    @Bean
    @Description("Find machines in a factory that have no recipe "
            + "assigned and are consuming power without producing")
    public Function<GetIdleMachinesRequest, List<MachineInfo>> 
            getIdleMachines(MachineRepository machineRepo) {
        return request -> machineRepo
                .findByFactoryIdAndAssignedRecipeIsNull(
                        request.factoryId()).stream()
                .map(m -> new MachineInfo(
                        m.getId(), m.getMachineType(), m.getTier(),
                        m.getSpeedMultiplier(), m.getStatus().name(),
                        null))
                .toList();
    }
}