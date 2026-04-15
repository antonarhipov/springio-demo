package org.example.springio;

import java.io.Serializable;
import java.time.Instant;

/**
 * DTO for {@link ResearchFinding}
 */
public record ResearchFindingDto(Long id, String question, String analysis, Instant createdAt) implements Serializable {
}