package org.example.springio;

import jakarta.persistence.*;

import java.math.BigDecimal;

@Entity
@Table(name = "machine")
public class Machine {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id", nullable = false)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "factory_id", nullable = false)
    private Factory factory;

    @Column(name = "machine_type", nullable = false, length = 100)
    private String machineType;

    @Column(name = "tier", nullable = false)
    private Integer tier;

    @Column(name = "speed_multipler", nullable = false, precision = 4, scale = 2)
    private BigDecimal speedMultiplier;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assigned_recipe_id")
    private Recipe assignedRecipe;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 50)
    private MachineStatus status = MachineStatus.ACTIVE;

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

    public String getMachineType() {
        return machineType;
    }

    public void setMachineType(String machineType) {
        this.machineType = machineType;
    }

    public Integer getTier() {
        return tier;
    }

    public void setTier(Integer tier) {
        this.tier = tier;
    }

    public BigDecimal getSpeedMultiplier() {
        return speedMultiplier;
    }

    public void setSpeedMultiplier(BigDecimal craftingSpeed) {
        this.speedMultiplier = craftingSpeed;
    }

    public Recipe getAssignedRecipe() {
        return assignedRecipe;
    }

    public void setAssignedRecipe(Recipe assignedRecipe) {
        this.assignedRecipe = assignedRecipe;
    }

    public MachineStatus getStatus() {
        return status;
    }

    public void setStatus(MachineStatus status) {
        this.status = status;
    }

}