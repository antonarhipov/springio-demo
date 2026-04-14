package org.example.springio;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface MachineRepository extends JpaRepository<Machine, Long> {

    List<Machine> findByFactoryId(Long factoryId);

    List<Machine> findByFactoryIdAndAssignedRecipeId(
            Long factoryId, Long recipeId);

    List<Machine> findByFactoryIdAndAssignedRecipeIsNull(Long factoryId);
}