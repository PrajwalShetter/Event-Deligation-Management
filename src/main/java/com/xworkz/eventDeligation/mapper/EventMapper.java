
package com.xworkz.eventDeligation.mapper;

import com.xworkz.eventDeligation.dto.EventDto;
import com.xworkz.eventDeligation.entity.EventEntity;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface EventMapper {

    @Mapping(target = "company", ignore = true)
    @Mapping(target = "createdDate", ignore = true)
    @Mapping(target = "status", ignore = true)
    EventEntity toEntity(EventDto eventDto);

    EventDto toDto(EventEntity eventEntity);
}
