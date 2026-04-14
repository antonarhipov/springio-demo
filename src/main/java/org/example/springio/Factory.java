package org.example.springio;

import jakarta.persistence.*;

import java.math.BigDecimal;
import java.util.LinkedHashSet;
import java.util.Set;

@Entity
@Table(name = "factory")
public class Factory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id", nullable = false)
    private Long id;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "description", length = Integer.MAX_VALUE)
    private String description;

    @Column(name = "map_x", nullable = false)
    private Integer mapX;

    @Column(name = "map_y", nullable = false)
    private Integer mapY;

    @Column(name = "pollution_rating", nullable = false, precision = 8, scale = 2)
    private BigDecimal pollutionRating;

    @Column(name = "power_budget_kw", nullable = false)
    private Integer powerBudgetKw;

    @OneToMany(mappedBy = "factory")
    private Set<Machine> machines = new LinkedHashSet<>();

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Integer getMapX() {
        return mapX;
    }

    public void setMapX(Integer mapX) {
        this.mapX = mapX;
    }

    public Integer getMapY() {
        return mapY;
    }

    public void setMapY(Integer mapY) {
        this.mapY = mapY;
    }

    public BigDecimal getPollutionRating() {
        return pollutionRating;
    }

    public void setPollutionRating(BigDecimal pollutionRating) {
        this.pollutionRating = pollutionRating;
    }

    public Integer getPowerBudgetKw() {
        return powerBudgetKw;
    }

    public void setPowerBudgetKw(Integer powerBudgetKw) {
        this.powerBudgetKw = powerBudgetKw;
    }

    public Set<Machine> getMachines() {
        return machines;
    }

    public void setMachines(Set<Machine> machines) {
        this.machines = machines;
    }

}