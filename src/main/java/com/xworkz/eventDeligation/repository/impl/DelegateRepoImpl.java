package com.xworkz.eventDeligation.repository.impl;

import com.xworkz.eventDeligation.entity.DelegateEntity;
import com.xworkz.eventDeligation.repository.DelegateRepo;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.TypedQuery;
import javax.persistence.NoResultException;
import java.util.List;

@Repository
public class DelegateRepoImpl implements DelegateRepo {

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    public boolean saveDelegate(DelegateEntity delegateEntity) {
        entityManager.persist(delegateEntity);
        return true;
    }

    @Override
    public List<DelegateEntity> findDelegatesByCompanyId(Integer companyId) {

        return entityManager.createQuery(
                        "SELECT d FROM DelegateEntity d WHERE d.company.id = :companyId",
                        DelegateEntity.class)
                .setParameter("companyId", companyId)
                .getResultList();
    }

    @Override
    public DelegateEntity findById(Integer id) {

        return entityManager.find(DelegateEntity.class, id);
    }

    @Override
    public boolean existsByEmail(String email) {

        Long count = entityManager.createQuery(
                        "SELECT COUNT(d) FROM DelegateEntity d WHERE d.email = :email",
                        Long.class)
                .setParameter("email", email)
                .getSingleResult();

        return count > 0;
    }

    @Override
    public boolean existsByEmploymentIdAndCompanyId(
            String employmentId, Integer companyId) {

        Long count = entityManager.createQuery(
                        "SELECT COUNT(d) FROM DelegateEntity d " +
                                "WHERE d.employmentId = :employmentId " +
                                "AND d.company.id = :companyId",
                        Long.class)
                .setParameter("employmentId", employmentId)
                .setParameter("companyId", companyId)
                .getSingleResult();

        return count > 0;
    }

    @Override
    public List<DelegateEntity> findDelegatesByCompanyId(
            Integer companyId, int page, int size) {

        return entityManager.createQuery(
                        "SELECT d FROM DelegateEntity d WHERE d.company.id = :companyId ORDER BY d.id",
                        DelegateEntity.class)
                .setParameter("companyId", companyId)
                .setFirstResult(page * size)
                .setMaxResults(size)
                .getResultList();
    }

    @Override
    public long countDelegatesByCompanyId(Integer companyId) {

        return entityManager.createQuery(
                        "SELECT COUNT(d) FROM DelegateEntity d WHERE d.company.id = :companyId",
                        Long.class)
                .setParameter("companyId", companyId)
                .getSingleResult();
    }

    @Override
    public boolean existsByContactNumber(String contactNumber) {

        Long count = entityManager.createQuery(
                        "SELECT COUNT(d) FROM DelegateEntity d WHERE d.contactNumber = :contactNumber",
                        Long.class)
                .setParameter("contactNumber", contactNumber)
                .getSingleResult();

        return count > 0;
    }

    @Override
    public boolean updateDelegateStatus(
            Integer delegateId, Integer companyId, String status) {

        int updated = entityManager.createQuery(
                        "UPDATE DelegateEntity d SET d.status = :status " +
                                "WHERE d.id = :delegateId AND d.company.id = :companyId")
                .setParameter("status", status)
                .setParameter("delegateId", delegateId)
                .setParameter("companyId", companyId)
                .executeUpdate();

        return updated > 0;
    }

    @Override
    public List<DelegateEntity> searchActiveDelegatesByCompanyId(
            Integer companyId, String search, int page, int size) {

        return entityManager.createQuery(
                        "SELECT d FROM DelegateEntity d " +
                                "WHERE d.company.id = :companyId " +
                                "AND d.status = 'ACTIVE' " +
                                "AND (LOWER(d.name) LIKE LOWER(:search) " +
                                "OR LOWER(d.employmentId) LIKE LOWER(:search)) " +
                                "ORDER BY d.id DESC",
                        DelegateEntity.class)
                .setParameter("companyId", companyId)
                .setParameter("search", "%" + search.trim() + "%")
                .setFirstResult((page - 1) * size)
                .setMaxResults(size)
                .getResultList();
    }

    @Override
    public long countActiveDelegatesByCompanyId(
            Integer companyId, String search) {

        return entityManager.createQuery(
                        "SELECT COUNT(d) FROM DelegateEntity d " +
                                "WHERE d.company.id = :companyId " +
                                "AND d.status = 'ACTIVE' " +
                                "AND (LOWER(d.name) LIKE LOWER(:search) " +
                                "OR LOWER(d.employmentId) LIKE LOWER(:search))",
                        Long.class)
                .setParameter("companyId", companyId)
                .setParameter("search", "%" + search.trim() + "%")
                .getSingleResult();
    }

    @Override
    public List<DelegateEntity> findActiveDelegatesByCompanyId(Integer companyId) {

        return entityManager.createQuery(
                        "SELECT d FROM DelegateEntity d " +
                                "WHERE d.company.id = :companyId " +
                                "AND d.status = 'ACTIVE'",
                        DelegateEntity.class)
                .setParameter("companyId", companyId)
                .getResultList();
    }
}