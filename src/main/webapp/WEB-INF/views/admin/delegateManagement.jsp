<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Delegate Management | Admin Portal</title>

    <!-- Bootstrap 5 & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">

    <style>
        body {
            background-color: #f4f7fb;
            color: #142b46;
        }
        .table th {
            font-size: 0.8rem;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            color: #5c6c7c;
            white-space: nowrap;
        }
        .table td {
            vertical-align: middle;
        }
    </style>
</head>
<body class="d-flex flex-column min-vh-100">

    <!-- Admin Navbar (adjust path if your admin navbar filename differs) -->
    <jsp:include page="adminNavbar.jsp"/>

    <!-- Main Content Area -->
    <main class="container-fluid px-4 px-lg-5 py-4 flex-grow-1" style="max-width: 1320px;">

        <!-- 1. Page Header & Company Filter -->
        <div class="d-flex flex-wrap justify-content-between align-items-end gap-3 mb-4">
            <div>
                <h2 class="fw-bold mb-1 text-dark">Company-Wise Delegates</h2>
                <p class="text-secondary mb-0">Select a registered company to view its event delegates.</p>
            </div>

            <!-- Company Selection Dropdown -->
            <div style="min-width: 300px; max-width: 400px; width: 100%;">
                <label for="companySelect" class="form-label fw-semibold small text-secondary text-uppercase mb-1">
                    <i class="bi bi-building me-1 text-primary"></i> Select Company
                </label>
                <select id="companySelect" class="form-select shadow-sm bg-white" disabled>
                    <option value="">Loading companies...</option>
                </select>
            </div>
        </div>

        <!-- Feedback Alert Container -->
        <div id="alertContainer"></div>

        <!-- 2. Delegate List Card -->
        <div class="card border-0 shadow-sm rounded-4 overflow-hidden bg-white">
            <div class="card-header bg-white border-bottom py-3 px-4 d-flex flex-wrap justify-content-between align-items-center gap-2">
                <span class="fw-semibold text-dark">
                    <i class="bi bi-people-fill text-primary me-2"></i>
                    Delegates for: <span id="selectedCompanyTitle" class="text-primary">None Selected</span>
                </span>
                <span class="badge bg-primary-subtle text-primary rounded-pill px-3 py-2" id="delegateCountBadge">
                    0 Delegates
                </span>
            </div>

            <div class="card-body p-0">
                <!-- Initial Prompt State (Before selecting a company) -->
                <div id="selectPromptState" class="text-center py-5 px-3">
                    <div class="text-muted mb-3">
                        <i class="bi bi-building-check display-4 opacity-50"></i>
                    </div>
                    <h5 class="fw-bold text-dark">Select a Company</h5>
                    <p class="text-secondary small mb-0">Choose a company from the dropdown above to view its registered delegates.</p>
                </div>

                <!-- Loading State -->
                <div id="tableLoadingState" class="text-center py-5 d-none">
                    <div class="spinner-border text-primary" role="status">
                        <span class="visually-hidden">Loading...</span>
                    </div>
                    <p class="text-muted small mt-2 mb-0">Loading delegates...</p>
                </div>

                <!-- Empty State (Selected company has 0 delegates) -->
                <div id="tableEmptyState" class="text-center py-5 px-3 d-none">
                    <div class="text-muted mb-3">
                        <i class="bi bi-person-x display-4 opacity-50"></i>
                    </div>
                    <h5 class="fw-bold text-dark">No Delegates Found</h5>
                    <p class="text-secondary small mb-0">This company has not registered any event delegates yet.</p>
                </div>

                <!-- Responsive Delegate Table -->
                <div id="tableWrapper" class="table-responsive d-none">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-4">S.No</th>
                                <th>Delegate Name</th>
                                <th>Email</th>
                                <th>Contact Number</th>
                                <th>Designation</th>
                                <th>Employment ID</th>
                                <th class="text-end pe-4">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="delegatesTableBody">
                            <!-- Populated dynamically via JS -->
                        </tbody>
                    </table>
                </div>

                <!-- Pagination Footer -->
                <div id="paginationWrapper" class="card-footer bg-white border-top py-3 px-4 d-flex flex-wrap justify-content-between align-items-center gap-2 d-none">
                    <div class="text-secondary small" id="paginationInfo">
                        Showing 0–0 of 0 delegates
                    </div>
                    <nav aria-label="Delegate pagination">
                        <ul class="pagination pagination-sm mb-0" id="paginationControls">
                            <!-- Populated dynamically via JS -->
                        </ul>
                    </nav>
                </div>
            </div>
        </div>

    </main>

    <!-- View Delegate Details Modal -->
    <div class="modal fade" id="viewDelegateModal" tabindex="-1" aria-labelledby="viewDelegateModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow rounded-4">
                <div class="modal-header bg-light border-bottom px-4 py-3">
                    <h5 class="modal-title fw-bold" id="viewDelegateModalLabel">
                        <i class="bi bi-person-badge text-primary me-2"></i>Delegate Details
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <dl class="row mb-0">
                        <dt class="col-sm-4 text-secondary small text-uppercase">Company</dt>
                        <dd class="col-sm-8 fw-semibold text-primary" id="viewCompany">-</dd>

                        <dt class="col-sm-4 text-secondary small text-uppercase">Name</dt>
                        <dd class="col-sm-8 fw-semibold" id="viewName">-</dd>

                        <dt class="col-sm-4 text-secondary small text-uppercase">Email</dt>
                        <dd class="col-sm-8" id="viewEmail">-</dd>

                        <dt class="col-sm-4 text-secondary small text-uppercase">Contact</dt>
                        <dd class="col-sm-8" id="viewContact">-</dd>

                        <dt class="col-sm-4 text-secondary small text-uppercase">Designation</dt>
                        <dd class="col-sm-8" id="viewDesignation">-</dd>

                        <dt class="col-sm-4 text-secondary small text-uppercase">Employment ID</dt>
                        <dd class="col-sm-8 font-monospace" id="viewEmpId">-</dd>
                    </dl>
                </div>
                <div class="modal-footer bg-light border-top px-4 py-2">
                    <button type="button" class="btn btn-secondary btn-sm px-4" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Existing Footer -->
    <%@ include file="/WEB-INF/views/common/footer.jsp" %>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        // ==========================================
        // 1. Configurable Admin API Endpoints & State
        // ==========================================
        const CONTEXT_PATH = "${pageContext.request.contextPath}";
        const API_ENDPOINTS = {
            GET_COMPANIES: CONTEXT_PATH + "/admin/getCompaniesForDelegates",
            GET_DELEGATES: CONTEXT_PATH + "/admin/getDelegatesByCompany",
            LOGIN_PAGE:    CONTEXT_PATH + "/loginPage"
        };

        let delegatesCache = [];
        let selectedCompanyId = "";
        let selectedCompanyName = "";
        let currentPage = 0;
        const PAGE_SIZE = 12;

        // ==========================================
        // 2. Initialization
        // ==========================================
        document.addEventListener("DOMContentLoaded", function () {
            loadCompanies();

            document.getElementById("companySelect").addEventListener("change", function () {
                selectedCompanyId = this.value;
                selectedCompanyName = this.options[this.selectedIndex]?.text || "";

                if (!selectedCompanyId) {
                    resetToPromptState();
                    return;
                }

                document.getElementById("selectedCompanyTitle").textContent = selectedCompanyName;
                fetchDelegatesByCompany(selectedCompanyId, 0);
            });
        });

        // ==========================================
        // 3. Load Companies Dropdown
        // ==========================================
        async function loadCompanies() {
            const companySelect = document.getElementById("companySelect");

            try {
                const response = await fetch(API_ENDPOINTS.GET_COMPANIES, {
                    method: "GET",
                    headers: { "Accept": "application/json" }
                });

                if (response.status === 401) {
                    showBannerAlert("Session expired. Please login again.", "danger");
                    setTimeout(() => window.location.href = API_ENDPOINTS.LOGIN_PAGE, 1500);
                    return;
                }

                if (!response.ok) {
                    throw new Error("Failed to load companies.");
                }

                const companies = await response.json();

                if (!Array.isArray(companies) || companies.length === 0) {
                    companySelect.innerHTML = `<option value="">No companies available</option>`;
                    return;
                }

                let optionsHtml = `<option value="">-- Choose a Company --</option>`;
                companies.forEach(c => {
                    // Supports id or companyId field names in CompanyResponseDto
                    const id = c.id ?? c.companyId;
                    const name = escapeHtml(c.companyName || "Unnamed Company");
                    const statusBadge = c.reviewStatus ? ` (\${escapeHtml(c.reviewStatus)})` : "";
                    optionsHtml += `<option value="\${id}">\${name}\${statusBadge}</option>`;
                });

                companySelect.innerHTML = optionsHtml;
                companySelect.disabled = false;

            } catch (error) {
                companySelect.innerHTML = `<option value="">Error loading companies</option>`;
                showBannerAlert(error.message || "Unable to fetch company list.", "danger");
            }
        }

        // ==========================================
        // 4. Fetch & Render Paginated Delegates
        // ==========================================
        async function fetchDelegatesByCompany(companyId, page = 0) {
            currentPage = page;

            const promptEl = document.getElementById("selectPromptState");
            const loadingEl = document.getElementById("tableLoadingState");
            const emptyEl = document.getElementById("tableEmptyState");
            const tableWrapper = document.getElementById("tableWrapper");
            const paginationWrapper = document.getElementById("paginationWrapper");
            const tbody = document.getElementById("delegatesTableBody");
            const countBadge = document.getElementById("delegateCountBadge");

            promptEl.classList.add("d-none");
            emptyEl.classList.add("d-none");
            tableWrapper.classList.add("d-none");
            paginationWrapper.classList.add("d-none");
            loadingEl.classList.remove("d-none");

            try {
                const url = `\${API_ENDPOINTS.GET_DELEGATES}?companyId=\${encodeURIComponent(companyId)}&page=\${page}`;
                const response = await fetch(url, {
                    method: "GET",
                    headers: { "Accept": "application/json" }
                });

                if (!response.ok) {
                    throw new Error(`Server error (HTTP \${response.status}): Unable to load delegates.`);
                }

                const data = await response.json();

                if (data.success === false) {
                    loadingEl.classList.add("d-none");
                    showBannerAlert(data.message || "Session expired. Please login again.", "danger");
                    if (data.message && data.message.toLowerCase().includes("login")) {
                        setTimeout(() => window.location.href = API_ENDPOINTS.LOGIN_PAGE, 1500);
                    }
                    return;
                }

                delegatesCache = data.delegates || data.content || [];
                const totalElements = data.totalElements ?? data.totalItems ?? delegatesCache.length;
                const totalPages = data.totalPages ?? Math.ceil(totalElements / PAGE_SIZE);
                const activePage = data.currentPage ?? data.number ?? page;
                currentPage = activePage;

                countBadge.textContent = totalElements + (totalElements === 1 ? " Delegate" : " Delegates");
                loadingEl.classList.add("d-none");

                if (delegatesCache.length === 0) {
                    emptyEl.classList.remove("d-none");
                    return;
                }

                const startOffset = activePage * PAGE_SIZE;

                tbody.innerHTML = delegatesCache.map((delegate, index) => {
                    const serialNo = startOffset + index + 1;
                    const name = escapeHtml(delegate.name || delegate.delegateName || "");
                    const email = escapeHtml(delegate.email || "");
                    const contact = escapeHtml(delegate.contactNumber || "");
                    const designation = escapeHtml(delegate.designation || "");
                    const empId = escapeHtml(delegate.employmentId || "");

                    return `
                        <tr>
                            <td class="ps-4 fw-semibold text-secondary">\${serialNo}</td>
                            <td class="fw-semibold text-dark">\${name}</td>
                            <td>\${email}</td>
                            <td>\${contact}</td>
                            <td><span class="badge bg-light text-dark border fw-normal px-2 py-1">\${designation}</span></td>
                            <td class="font-monospace small">\${empId}</td>
                            <td class="text-end pe-4">
                                <button type="button" class="btn btn-outline-primary btn-sm" title="View Details" onclick="viewDelegate(\${index})">
                                    <i class="bi bi-eye me-1"></i> View
                                </button>
                            </td>
                        </tr>
                    `;
                }).join("");

                tableWrapper.classList.remove("d-none");
                renderPagination(activePage, totalPages, totalElements, delegatesCache.length);

            } catch (error) {
                loadingEl.classList.add("d-none");
                emptyEl.classList.remove("d-none");
                showBannerAlert(error.message || "Unable to fetch delegates for the selected company.", "danger");
            }
        }

        function renderPagination(activePage, totalPages, totalElements, currentCount) {
            const paginationWrapper = document.getElementById("paginationWrapper");
            const paginationInfo = document.getElementById("paginationInfo");
            const paginationControls = document.getElementById("paginationControls");

            const startItem = activePage * PAGE_SIZE + 1;
            const endItem = activePage * PAGE_SIZE + currentCount;
            paginationInfo.textContent = `Showing \${startItem}–\${endItem} of \${totalElements} delegates`;

            if (totalPages <= 1) {
                paginationControls.innerHTML = "";
                paginationWrapper.classList.remove("d-none");
                return;
            }

            let html = `
                <li class="page-item \${activePage === 0 ? "disabled" : ""}">
                    <button class="page-link" type="button" onclick="fetchDelegatesByCompany('\${selectedCompanyId}', \${activePage - 1})" \${activePage === 0 ? "disabled" : ""}>
                        &laquo; Prev
                    </button>
                </li>
            `;

            const maxVisible = 5;
            let startPage = Math.max(0, activePage - Math.floor(maxVisible / 2));
            let endPage = Math.min(totalPages - 1, startPage + maxVisible - 1);
            if (endPage - startPage + 1 < maxVisible) {
                startPage = Math.max(0, endPage - maxVisible + 1);
            }

            for (let i = startPage; i <= endPage; i++) {
                html += `
                    <li class="page-item \${i === activePage ? "active" : ""}">
                        <button class="page-link" type="button" onclick="fetchDelegatesByCompany('\${selectedCompanyId}', \${i})">\${i + 1}</button>
                    </li>
                `;
            }

            html += `
                <li class="page-item \${activePage >= totalPages - 1 ? "disabled" : ""}">
                    <button class="page-link" type="button" onclick="fetchDelegatesByCompany('\${selectedCompanyId}', \${activePage + 1})" \${activePage >= totalPages - 1 ? "disabled" : ""}>
                        Next &raquo;
                    </button>
                </li>
            `;

            paginationControls.innerHTML = html;
            paginationWrapper.classList.remove("d-none");
        }

        function resetToPromptState() {
            delegatesCache = [];
            document.getElementById("selectedCompanyTitle").textContent = "None Selected";
            document.getElementById("delegateCountBadge").textContent = "0 Delegates";
            document.getElementById("tableLoadingState").classList.add("d-none");
            document.getElementById("tableEmptyState").classList.add("d-none");
            document.getElementById("tableWrapper").classList.add("d-none");
            document.getElementById("paginationWrapper").classList.add("d-none");
            document.getElementById("selectPromptState").classList.remove("d-none");
        }

        // ==========================================
        // 5. View Modal & Helpers
        // ==========================================
        function viewDelegate(index) {
            const d = delegatesCache[index];
            if (!d) return;

            document.getElementById("viewCompany").textContent = selectedCompanyName || "-";
            document.getElementById("viewName").textContent = d.name || d.delegateName || "-";
            document.getElementById("viewEmail").textContent = d.email || "-";
            document.getElementById("viewContact").textContent = d.contactNumber || "-";
            document.getElementById("viewDesignation").textContent = d.designation || "-";
            document.getElementById("viewEmpId").textContent = d.employmentId || "-";

            bootstrap.Modal.getOrCreateInstance(document.getElementById("viewDelegateModal")).show();
        }

        function showBannerAlert(message, type = "danger") {
            const container = document.getElementById("alertContainer");
            const icon = type === "success" ? "bi-check-circle-fill" : "bi-exclamation-triangle-fill";
            container.innerHTML = `
                <div class="alert alert-\${type} alert-dismissible fade show shadow-sm mb-4" role="alert">
                    <i class="bi \${icon} me-2"></i> \${escapeHtml(message)}
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            `;
        }

        function escapeHtml(value) {
            if (value === null || value === undefined) return "";
            return String(value)
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/"/g, "&quot;")
                .replace(/'/g, "&#039;");
        }
    </script>
</body>
</html>