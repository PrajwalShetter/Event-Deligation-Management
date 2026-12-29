package com.xworkz.eventDeligation.service.impl;

import com.xworkz.eventDeligation.dto.DelegateDto;
import com.xworkz.eventDeligation.entity.CompanyEntity;
import com.xworkz.eventDeligation.entity.DelegateEntity;
import com.xworkz.eventDeligation.mapper.DelegateMapper;
import com.xworkz.eventDeligation.repository.CompanyRepo;
import com.xworkz.eventDeligation.repository.DelegateRepo;

import com.xworkz.eventDeligation.service.DelegateService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class DelegateServiceImpl implements DelegateService {

    private final DelegateRepo delegateRepo;
    private final CompanyRepo companyRepo;
    private final DelegateMapper delegateMapper;

    public DelegateServiceImpl(DelegateRepo delegateRepo,
                               CompanyRepo companyRepo,
                               DelegateMapper delegateMapper) {
        this.delegateRepo = delegateRepo;
        this.companyRepo = companyRepo;
        this.delegateMapper = delegateMapper;
    }

    @Override
    @Transactional
    public boolean saveDelegate(DelegateDto delegateDto, Integer companyId) {

        delegateDto.setName(delegateDto.getName().trim());
        delegateDto.setEmail(delegateDto.getEmail().trim().toLowerCase());
        delegateDto.setContactNumber(delegateDto.getContactNumber().trim());
        delegateDto.setDesignation(delegateDto.getDesignation().trim());
        delegateDto.setEmploymentId(delegateDto.getEmploymentId().trim());

        CompanyEntity company = companyRepo.findById(companyId);

        if (company == null) {
            throw new IllegalArgumentException("Company not found");
        }

        if (delegateRepo.existsByEmail(delegateDto.getEmail())) {
            throw new IllegalArgumentException("Email already exists");
        }

        if (delegateRepo.existsByEmploymentIdAndCompanyId(
                delegateDto.getEmploymentId(), companyId)) {
            throw new IllegalArgumentException("Employment ID already exists");
        }

        DelegateEntity delegateEntity = delegateMapper.toEntity(delegateDto);

        delegateEntity.setCompany(company);

        delegateRepo.saveDelegate(delegateEntity);

        return true;
    }

    @Override
    @Transactional(readOnly = true)
    public List<DelegateDto> findDelegatesByCompanyId(Integer companyId) {

        List<DelegateEntity> delegates = delegateRepo.findDelegatesByCompanyId(companyId);

        return delegates.stream()
                .map(delegateMapper::toDto)
                .collect(Collectors.toList());
    }


    @Override
    @Transactional
    public boolean saveDelegates(List<DelegateDto> delegateDtos, Integer companyId) {

        if (delegateDtos == null || delegateDtos.isEmpty()) {
            throw new IllegalArgumentException("Excel file contains no delegate records");
        }

        for (DelegateDto delegateDto : delegateDtos) {

            if (delegateDto.getName() == null ||
                    delegateDto.getEmail() == null ||
                    delegateDto.getContactNumber() == null ||
                    delegateDto.getDesignation() == null ||
                    delegateDto.getEmploymentId() == null) {

                throw new IllegalArgumentException("Excel contains empty delegate fields");
            }

            // Reuse the existing manual registration logic
            saveDelegate(delegateDto, companyId);
        }

        return true;
    }

    @Override
    @Transactional(readOnly = true)
    public Map<String, Object> getDelegatesByCompanyId(
            Integer companyId, int page, int size) {

        List<DelegateEntity> entities =
                delegateRepo.findDelegatesByCompanyId(companyId, page, size);

        List<DelegateDto> delegates = entities.stream()
                .map(delegateMapper::toDto)
                .collect(Collectors.toList());

        long totalRecords =
                delegateRepo.countDelegatesByCompanyId(companyId);

        int totalPages = (int) Math.ceil((double) totalRecords / size);

        Map<String, Object> response = new HashMap<>();

        response.put("delegates", delegates);
        response.put("currentPage", page);
        response.put("pageSize", size);
        response.put("totalRecords", totalRecords);
        response.put("totalPages", totalPages);

        return response;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isDelegateEmailExists(String email) {
        return delegateRepo.existsByEmail(email.trim().toLowerCase());
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isDelegateContactExists(String contactNumber) {
        return delegateRepo.existsByContactNumber(contactNumber.trim());
    }

    @Override
    @Transactional
    public boolean changeDelegateStatus(
            Integer delegateId, Integer companyId, String status) {

        if (!status.equalsIgnoreCase("ACTIVE") &&
                !status.equalsIgnoreCase("INACTIVE")) {
            throw new IllegalArgumentException("Invalid delegate status");
        }

        return delegateRepo.updateDelegateStatus(
                delegateId, companyId, status.toUpperCase());
    }

    @Override
    @Transactional(readOnly = true)
    public List<DelegateDto> searchActiveDelegatesByCompanyId(
            Integer companyId, String search, int page, int size) {

        List<DelegateEntity> delegates =
                delegateRepo.searchActiveDelegatesByCompanyId(
                        companyId, search, page, size);

        return delegates.stream()
                .map(delegateMapper::toDto)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public long countActiveDelegatesByCompanyId(
            Integer companyId, String search) {

        return delegateRepo.countActiveDelegatesByCompanyId(companyId, search);
    }

    @Override
    public List<DelegateEntity> getActiveDelegatesByCompanyId(Integer companyId) {
        return delegateRepo.findActiveDelegatesByCompanyId(companyId);
    }
}