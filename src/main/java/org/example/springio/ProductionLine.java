package org.example.springio;

import jakarta.persistence.*;

import java.math.BigDecimal;

@Entity
@Table(name = "production_line")
public class ProductionLine {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "factory_id", nullable = false)
    private Factory factory;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "recipe_id", nullable = false)
    private Recipe recipe;

    @Column(nullable = false)
    private String name;

    @Column(name = "machine_count", nullable = false)
    private int machineCount;

    @Column(name = "target_throughput_per_sec", 
            precision = 8, scale = 2)
    private BigDecimal targetThroughputPerSec;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Factory getFactory() {
        return factory;
    }

    public void setFactory(Factory factory) {
        this.factory = factory;
    }

    public Recipe getRecipe() {
        return recipe;
    }

    public void setRecipe(Recipe recipe) {
        this.recipe = recipe;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public int getMachineCount() {
        return machineCount;
    }

    public void setMachineCount(int machineCount) {
        this.machineCount = machineCount;
    }

    public BigDecimal getTargetThroughputPerSec() {
        return targetThroughputPerSec;
    }

    public void setTargetThroughputPerSec(BigDecimal targetThroughputPerSec) {
        this.targetThroughputPerSec = targetThroughputPerSec;
    }
}