package org.example.springio;

import org.mapstruct.*;

@Mapper(unmappedTargetPolicy = ReportingPolicy.IGNORE, componentModel = MappingConstants.ComponentModel.SPRING)
public interface ResearchFindingMapper {
    ResearchFinding toEntity(ResearchFindingDto researchFindingDto);

    ResearchFindingDto toDto(ResearchFinding researchFinding);

    @BeanMapping(nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
    ResearchFinding partialUpdate(ResearchFindingDto researchFindingDto, @MappingTarget ResearchFinding researchFinding);
}