package com.xworkz.eventDeligation.repository;

import com.xworkz.eventDeligation.entity.DelegateEntity;

import java.util.List;

public interface DelegateRepo {

    boolean saveDelegate(DelegateEntity delegateEntity);
    List<DelegateEntity> findDelegatesByCompanyId(Integer companyId);
    List<DelegateEntity> findDelegatesByCompanyId(Integer companyId, int page, int size);
    long countDelegatesByCompanyId(Integer companyId);
    DelegateEntity findById(Integer id);
    boolean existsByEmail(String email);
    boolean existsByEmploymentIdAndCompanyId(String employmentId, Integer companyId);
    boolean existsByContactNumber(String contactNumber);
    boolean updateDelegateStatus(Integer delegateId, Integer companyId, String status);
    List<DelegateEntity> searchActiveDelegatesByCompanyId(Integer companyId, String search, int page, int size);
    long countActiveDelegatesByCompanyId(Integer companyId, String search);
    List<DelegateEntity> findActiveDelegatesByCompanyId(Integer companyId);

}