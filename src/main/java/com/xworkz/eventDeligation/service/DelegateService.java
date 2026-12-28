package com.xworkz.eventDeligation.service;

import com.xworkz.eventDeligation.dto.DelegateDto;
import com.xworkz.eventDeligation.entity.DelegateEntity;

import java.util.List;
import java.util.Map;

public interface DelegateService {

    boolean saveDelegate(DelegateDto delegateDto, Integer companyId);

    List<DelegateDto> findDelegatesByCompanyId(Integer companyId);
    boolean saveDelegates(List<DelegateDto> delegateDtos, Integer companyId);

    Map<String, Object> getDelegatesByCompanyId(Integer companyId, int page, int size);

    boolean isDelegateEmailExists(String email);

    boolean isDelegateContactExists(String contactNumber);

    boolean changeDelegateStatus(Integer delegateId, Integer companyId, String status);

    List<DelegateDto> searchActiveDelegatesByCompanyId(
            Integer companyId, String search, int page, int size);

    long countActiveDelegatesByCompanyId(
            Integer companyId, String search);

    List<DelegateEntity> getActiveDelegatesByCompanyId(Integer companyId);
}