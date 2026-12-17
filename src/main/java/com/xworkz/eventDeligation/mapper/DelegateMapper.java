package com.xworkz.eventDeligation.mapper;

import com.xworkz.eventDeligation.dto.DelegateDto;
import com.xworkz.eventDeligation.entity.DelegateEntity;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface DelegateMapper {

    @Mapping(target = "company", ignore = true)
    DelegateEntity toEntity(DelegateDto delegateDto);

    DelegateDto toDto(DelegateEntity delegateEntity);
}