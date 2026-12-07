<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Delegate Management | Company Portal</title>

    <!-- Bootstrap 5, Icons & Axios -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/axios/dist/axios.min.js"></script>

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

    <!-- Existing Company Navbar -->
    <jsp:include page="companyNavbar.jsp"/>

    <!-- Main Content Area -->
    <main class="container-fluid px-4 px-lg-5 py-4 flex-grow-1" style="max-width: 1320px;">

        <!-- 1. Page Header -->
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h2 class="fw-bold mb-1 text-dark">Delegate Management</h2>
                <p class="text-secondary mb-0">Manage your company's event delegates.</p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <button type="button" class="btn btn-outline-secondary bg-white shadow-sm px-3" data-bs-toggle="modal" data-bs-target="#uploadExcelModal">
                    <i class="bi bi-file-earmark-excel me-1 text-success"></i> Upload Excel
                </button>
                <button type="button" class="btn btn-primary shadow-sm px-4" data-bs-toggle="modal" data-bs-target="#addDelegateModal">
                    <i class="bi bi-plus-lg me-1"></i> Add Delegate
                </button>
            </div>
        </div>

        <!-- Feedback Alert Container -->
        <div id="alertContainer"></div>

        <!-- 2. Delegate List Card -->
        <div class="card border-0 shadow-sm rounded-4 overflow-hidden bg-white">
            <div class="card-header bg-white border-bottom py-3 px-4 d-flex justify-content-between align-items-center">
                <span class="fw-semibold text-dark">
                    <i class="bi bi-people-fill text-primary me-2"></i>Registered Delegates
                </span>
                <span class="badge bg-primary-subtle text-primary rounded-pill px-3 py-2" id="delegateCountBadge">
                    0 Delegates
                </span>
            </div>

            <div class="card-body p-0">
                <!-- Loading State -->
                <div id="tableLoadingState" class="text-center py-5">
                    <div class="spinner-border text-primary" role="status">
                        <span class="visually-hidden">Loading...</span>
                    </div>
                    <p class="text-muted small mt-2 mb-0">Loading delegates...</p>
                </div>

                <!-- Empty State -->
                <div id="tableEmptyState" class="text-center py-5 px-3 d-none">
                    <div class="text-muted mb-3">
                        <i class="bi bi-person-plus display-4 opacity-50"></i>
                    </div>
                    <h5 class="fw-bold text-dark">No Delegates Registered Yet</h5>
                    <p class="text-secondary small mb-3">Get started by adding a delegate individually or uploading an Excel sheet.</p>
                    <button type="button" class="btn btn-primary btn-sm px-4" data-bs-toggle="modal" data-bs-target="#addDelegateModal">
                        <i class="bi bi-plus-lg me-1"></i> Add First Delegate
                    </button>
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
                                <th>Status</th>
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

    <!-- 3. Add Delegate Modal -->
    <div class="modal fade" id="addDelegateModal" tabindex="-1" aria-labelledby="addDelegateModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow rounded-4">
                <div class="modal-header bg-light border-bottom px-4 py-3">
                    <h5 class="modal-title fw-bold" id="addDelegateModalLabel">
                        <i class="bi bi-person-plus-fill text-primary me-2"></i>Add New Delegate
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <form id="addDelegateForm" action="${pageContext.request.contextPath}/company/addDelegate" method="post" novalidate>
                    <div class="modal-body p-4">
                        <!-- Modal-level backend validation/error alert -->
                        <div id="modalFormAlert" class="alert alert-danger py-2 small d-none" role="alert"></div>

                        <!-- Name: 3 to 50 characters -->
                        <div class="mb-3">
                            <label for="delegateName" class="form-label fw-semibold small text-secondary text-uppercase">Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="delegateName" name="name" placeholder="Enter full name" minlength="3" maxlength="50" required>
                            <div class="invalid-feedback">Name must be between 3 and 50 characters.</div>
                        </div>

                        <!-- Email with Axios Live Uniqueness Check -->
                        <div class="mb-3">
                            <label for="delegateEmail" class="form-label fw-semibold small text-secondary text-uppercase">Email <span class="text-danger">*</span></label>
                            <input type="email" class="form-control" id="delegateEmail" name="email" placeholder="delegate@company.com" required>
                            <div class="invalid-feedback" id="emailFeedback">Please enter a valid email address.</div>
                            <div class="form-text small" id="emailCheckStatus"></div>
                        </div>

                        <!-- Contact Number with Axios Live Uniqueness Check -->
                        <div class="mb-3">
                            <label for="delegateContact" class="form-label fw-semibold small text-secondary text-uppercase">Contact Number <span class="text-danger">*</span></label>
                            <input type="tel" class="form-control" id="delegateContact" name="contactNumber" placeholder="10-digit mobile number" pattern="^[6-9][0-9]{9}$" maxlength="10" required>
                            <div class="invalid-feedback" id="contactFeedback">Enter a valid 10-digit contact number starting with 6–9.</div>
                            <div class="form-text small" id="contactCheckStatus"></div>
                        </div>

                        <!-- Designation: minimum 5 characters -->
                        <div class="mb-3">
                            <label for="delegateDesignation" class="form-label fw-semibold small text-secondary text-uppercase">Designation <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="delegateDesignation" name="designation" placeholder="e.g. Senior Software Engineer" minlength="5" maxlength="100" required>
                            <div class="invalid-feedback">Designation must be at least 5 characters long.</div>
                        </div>

                        <!-- Employment ID -->
                        <div class="mb-1">
                            <label for="delegateEmpId" class="form-label fw-semibold small text-secondary text-uppercase">Employment ID <span class="text-danger">*</span></label>
                            <input type="text" class="form-control font-monospace" id="delegateEmpId" name="employmentId" placeholder="e.g. EMP-1042" minlength="2" maxlength="50" required>
                            <div class="invalid-feedback">Please enter a valid employment ID (at least 2 characters).</div>
                        </div>
                    </div>

                    <div class="modal-footer bg-light border-top px-4 py-3">
                        <button type="button" class="btn btn-outline-secondary px-4" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary px-4" id="saveDelegateBtn">
                            <i class="bi bi-check-lg me-1"></i> Save Delegate
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- 4. Excel Upload Modal -->
    <div class="modal fade" id="uploadExcelModal" tabindex="-1" aria-labelledby="uploadExcelModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow rounded-4">
                <div class="modal-header bg-light border-bottom px-4 py-3">
                    <h5 class="modal-title fw-bold" id="uploadExcelModalLabel">
                        <i class="bi bi-file-earmark-spreadsheet-fill text-success me-2"></i>Upload Delegates via Excel
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <form id="uploadExcelForm" action="${pageContext.request.contextPath}/company/uploadDelegatesExcel" method="post" enctype="multipart/form-data" novalidate>
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label for="excelFileInput" class="form-label fw-semibold small text-secondary text-uppercase">Select Excel File (.xls, .xlsx) <span class="text-danger">*</span></label>
                            <input type="file" class="form-control" id="excelFileInput" name="file" accept=".xls,.xlsx,application/vnd.ms-excel,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" required>
                            <div class="invalid-feedback">Please select a valid .xls or .xlsx Excel file.</div>
                        </div>

                        <!-- Expected Column Order Note -->
                        <div class="alert alert-light border small mb-2">
                            <div class="fw-semibold text-dark mb-1">
                                <i class="bi bi-info-circle-fill text-primary me-1"></i> Expected Excel Column Order:
                            </div>
                            <ol class="mb-2 ps-3 text-secondary">
                                <li>Name</li>
                                <li>Email</li>
                                <li>Contact Number</li>
                                <li>Designation</li>
                                <li>Employment ID</li>
                            </ol>
                            <div class="text-muted border-top pt-2">
                                <strong>Note:</strong> The first row of the sheet must contain column headings.
                            </div>
                        </div>
                    </div>

                    <div class="modal-footer bg-light border-top px-4 py-3">
                        <button type="button" class="btn btn-outline-secondary px-4" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-success px-4" id="uploadExcelBtn">
                            <i class="bi bi-upload me-1"></i> Upload
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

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

                        <dt class="col-sm-4 text-secondary small text-uppercase">Status</dt>
                        <dd class="col-sm-8" id="viewStatus">-</dd>
                    </dl>
                </div>
                <div class="modal-footer bg-light border-top px-4 py-2">
                    <button type="button" class="btn btn-secondary btn-sm px-4" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Toast Container -->
    <div class="toast-container position-fixed bottom-0 end-0 p-3">
        <div id="feedbackToast" class="toast align-items-center border-0 shadow" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="d-flex">
                <div class="toast-body fw-medium" id="feedbackToastBody"></div>
                <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>
        </div>
    </div>

    <!-- Existing Footer -->
    <%@ include file="/WEB-INF/views/common/footer.jsp" %>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        // ==========================================
        // 1. Configurable API Endpoints & State
        // ==========================================
        const CONTEXT_PATH = "${pageContext.request.contextPath}";
        const API_ENDPOINTS = {
            GET_DELEGATES: CONTEXT_PATH + "/company/getDelegates",
            ADD_DELEGATE:  CONTEXT_PATH + "/company/addDelegate",
            UPLOAD_EXCEL:  CONTEXT_PATH + "/company/uploadDelegatesExcel",
            CHECK_EMAIL:   CONTEXT_PATH + "/company/checkDelegateEmail",
            CHECK_CONTACT: CONTEXT_PATH + "/company/checkDelegateContact",
            CHANGE_STATUS: CONTEXT_PATH + "/company/changeDelegateStatus"
        };

        let delegatesCache = [];
        let currentPage = 0;
        const PAGE_SIZE = 12;

        let isEmailAvailable = true;
        let isContactAvailable = true;

        // ==========================================
        // 2. Real-Time Field Validation & Axios Checks
        // ==========================================
        function validateSingleField(field) {
            if (field.type !== "file") {
                const trimmedLength = field.value.trim().length;
                const minLen = field.getAttribute("minlength");
                if (field.required && trimmedLength === 0) {
                    field.setCustomValidity("This field is required.");
                } else if (minLen && trimmedLength < parseInt(minLen, 10)) {
                    field.setCustomValidity("Minimum length not met.");
                } else if (field.id === "delegateEmail" && !isEmailAvailable) {
                    field.setCustomValidity("Email already exists.");
                } else if (field.id === "delegateContact" && !isContactAvailable) {
                    field.setCustomValidity("Contact number already exists.");
                } else {
                    field.setCustomValidity("");
                }
            }

            if (field.checkValidity()) {
                field.classList.remove("is-invalid");
                field.classList.add("is-valid");
                return true;
            } else {
                field.classList.remove("is-valid");
                field.classList.add("is-invalid");
                return false;
            }
        }

        async function checkDelegateEmailAvailability() {
            const emailInput = document.getElementById("delegateEmail");
            const emailFeedback = document.getElementById("emailFeedback");
            const statusEl = document.getElementById("emailCheckStatus");
            const email = emailInput.value.trim();

            isEmailAvailable = true;
            emailInput.setCustomValidity("");
            statusEl.textContent = "";

            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!email || !emailRegex.test(email)) {
                emailFeedback.textContent = "Please enter a valid email address.";
                return validateSingleField(emailInput);
            }

            try {
                statusEl.className = "form-text small text-muted";
                statusEl.textContent = "Checking email availability...";

                const response = await axios.get(API_ENDPOINTS.CHECK_EMAIL, {
                    params: { email: email }
                });
                const data = response.data;

                if (data.exists === true || data.available === false) {
                    isEmailAvailable = false;
                    statusEl.textContent = "";
                    emailFeedback.textContent = data.message || "This email is already registered.";
                } else {
                    isEmailAvailable = true;
                    statusEl.className = "form-text small text-success";
                    statusEl.textContent = data.message || "Email is available.";
                }
            } catch (error) {
                statusEl.textContent = "";
                if (error.response && error.response.data && error.response.data.message) {
                    isEmailAvailable = false;
                    emailFeedback.textContent = error.response.data.message;
                }
            }

            return validateSingleField(emailInput);
        }

        async function checkDelegateContactAvailability() {
            const contactInput = document.getElementById("delegateContact");
            const contactFeedback = document.getElementById("contactFeedback");
            const statusEl = document.getElementById("contactCheckStatus");
            const contact = contactInput.value.trim();

            isContactAvailable = true;
            contactInput.setCustomValidity("");
            statusEl.textContent = "";

            if (!/^[6-9][0-9]{9}$/.test(contact)) {
                contactFeedback.textContent = "Enter a valid 10-digit contact number starting with 6–9.";
                return validateSingleField(contactInput);
            }

            try {
                statusEl.className = "form-text small text-muted";
                statusEl.textContent = "Checking contact number...";

                const response = await axios.get(API_ENDPOINTS.CHECK_CONTACT, {
                    params: { contactNumber: contact }
                });
                const data = response.data;

                if (data.exists === true || data.available === false) {
                    isContactAvailable = false;
                    statusEl.textContent = "";
                    contactFeedback.textContent = data.message || "This contact number is already registered.";
                } else {
                    isContactAvailable = true;
                    statusEl.className = "form-text small text-success";
                    statusEl.textContent = data.message || "Contact number is available.";
                }
            } catch (error) {
                statusEl.textContent = "";
                if (error.response && error.response.data && error.response.data.message) {
                    isContactAvailable = false;
                    contactFeedback.textContent = error.response.data.message;
                }
            }

            return validateSingleField(contactInput);
        }

        function resetFormValidation(form) {
            form.reset();
            form.classList.remove("was-validated");
            isEmailAvailable = true;
            isContactAvailable = true;
            document.getElementById("emailCheckStatus").textContent = "";
            document.getElementById("contactCheckStatus").textContent = "";
            const modalAlert = document.getElementById("modalFormAlert");
            if (modalAlert) modalAlert.classList.add("d-none");

            form.querySelectorAll(".form-control").forEach(input => {
                input.setCustomValidity("");
                input.classList.remove("is-valid", "is-invalid");
            });
        }

        // ==========================================
        // 3. Initialization & Event Listeners
        // ==========================================
        document.addEventListener("DOMContentLoaded", function () {
            fetchDelegates(0);

            const addDelegateForm = document.getElementById("addDelegateForm");
            addDelegateForm.querySelectorAll(".form-control").forEach(input => {
                input.addEventListener("input", () => {
                    if (input.id === "delegateEmail") {
                        isEmailAvailable = true;
                        document.getElementById("emailCheckStatus").textContent = "";
                    }
                    if (input.id === "delegateContact") {
                        isContactAvailable = true;
                        document.getElementById("contactCheckStatus").textContent = "";
                    }
                    validateSingleField(input);
                });

                input.addEventListener("change", () => {
                    if (input.id === "delegateEmail") {
                        checkDelegateEmailAvailability();
                    } else if (input.id === "delegateContact") {
                        checkDelegateContactAvailability();
                    } else {
                        validateSingleField(input);
                    }
                });
            });

            document.getElementById("delegateEmail").addEventListener("blur", checkDelegateEmailAvailability);
            document.getElementById("delegateContact").addEventListener("blur", checkDelegateContactAvailability);

            const excelFileInput = document.getElementById("excelFileInput");
            excelFileInput.addEventListener("change", function () {
                const file = this.files[0];
                if (!file || !/\.(xls|xlsx)$/i.test(file.name)) {
                    this.setCustomValidity("Invalid file type");
                } else {
                    this.setCustomValidity("");
                }
                validateSingleField(this);
            });

            document.getElementById("addDelegateModal").addEventListener("hidden.bs.modal", function () {
                resetFormValidation(addDelegateForm);
            });

            document.getElementById("uploadExcelModal").addEventListener("hidden.bs.modal", function () {
                resetFormValidation(document.getElementById("uploadExcelForm"));
            });
        });

        // ==========================================
        // 4. Feedback Utilities (Alerts & Toasts)
        // ==========================================
        function showToast(message, isSuccess = true) {
            const toastEl = document.getElementById("feedbackToast");
            const toastBody = document.getElementById("feedbackToastBody");

            toastEl.classList.remove("text-bg-success", "text-bg-danger");
            toastEl.classList.add(isSuccess ? "text-bg-success" : "text-bg-danger");
            toastBody.textContent = message;

            const toast = bootstrap.Toast.getOrCreateInstance(toastEl, { delay: 4000 });
            toast.show();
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

        // ==========================================
        // 5. Fetch & Render Paginated Delegates
        // ==========================================
        async function fetchDelegates(page = 0) {
            currentPage = page;

            const loadingEl = document.getElementById("tableLoadingState");
            const emptyEl = document.getElementById("tableEmptyState");
            const tableWrapper = document.getElementById("tableWrapper");
            const paginationWrapper = document.getElementById("paginationWrapper");
            const tbody = document.getElementById("delegatesTableBody");
            const countBadge = document.getElementById("delegateCountBadge");

            loadingEl.classList.remove("d-none");
            emptyEl.classList.add("d-none");
            tableWrapper.classList.add("d-none");
            paginationWrapper.classList.add("d-none");

            try {
                const url = `\${API_ENDPOINTS.GET_DELEGATES}?page=\${page}`;
                const response = await fetch(url, {
                    method: "GET",
                    headers: { "Accept": "application/json" }
                });

                if (!response.ok) {
                    const errText = await extractErrorMessage(response, "Failed to load delegates.");
                    throw new Error(errText);
                }

                const data = await response.json();

                if (data.success === false) {
                    loadingEl.classList.add("d-none");
                    showBannerAlert(data.message || "Session expired. Please login again.", "danger");
                    if (data.message && data.message.toLowerCase().includes("login")) {
                        setTimeout(() => {
                            window.location.href = CONTEXT_PATH + "/company/login";
                        }, 1500);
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

                if (delegatesCache.length === 0 && activePage > 0) {
                    fetchDelegates(activePage - 1);
                    return;
                }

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

                    const currentStatus = (delegate.status || "ACTIVE").toUpperCase();
                    const isActive = currentStatus === "ACTIVE";
                    const statusBadge = isActive
                        ? `<span class="badge bg-success-subtle text-success border border-success-subtle px-2 py-1">Active</span>`
                        : `<span class="badge bg-danger-subtle text-danger border border-danger-subtle px-2 py-1">Inactive</span>`;

                    return `
                        <tr>
                            <td class="ps-4 fw-semibold text-secondary">\${serialNo}</td>
                            <td class="fw-semibold text-dark">\${name}</td>
                            <td>\${email}</td>
                            <td>\${contact}</td>
                            <td><span class="badge bg-light text-dark border fw-normal px-2 py-1">\${designation}</span></td>
                            <td class="font-monospace small">\${empId}</td>
                            <td>\${statusBadge}</td>
                            <td class="text-end pe-4">
                                <div class="btn-group btn-group-sm" role="group" aria-label="Delegate actions">
                                    <button type="button" class="btn btn-outline-primary" title="View" onclick="viewDelegate(\${index})">
                                        <i class="bi bi-eye"></i> View
                                    </button>
                                    <button type="button" class="btn btn-outline-success" title="Mark Active"
                                            onclick="changeDelegateStatus(\${index}, 'ACTIVE')" \${isActive ? "disabled" : ""}>
                                        <i class="bi bi-check-circle"></i> Active
                                    </button>
                                    <button type="button" class="btn btn-outline-danger" title="Mark Inactive"
                                            onclick="changeDelegateStatus(\${index}, 'INACTIVE')" \${!isActive ? "disabled" : ""}>
                                        <i class="bi bi-slash-circle"></i> Inactive
                                    </button>
                                </div>
                            </td>
                        </tr>
                    `;
                }).join("");

                tableWrapper.classList.remove("d-none");
                renderPagination(activePage, totalPages, totalElements, delegatesCache.length);

            } catch (error) {
                loadingEl.classList.add("d-none");
                emptyEl.classList.remove("d-none");
                showBannerAlert(error.message || "Unable to fetch delegates from the server.");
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

            let html = "";

            html += `
                <li class="page-item \${activePage === 0 ? "disabled" : ""}">
                    <button class="page-link" type="button" onclick="fetchDelegates(\${activePage - 1})" \${activePage === 0 ? "disabled" : ""}>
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
                        <button class="page-link" type="button" onclick="fetchDelegates(\${i})">\${i + 1}</button>
                    </li>
                `;
            }

            html += `
                <li class="page-item \${activePage >= totalPages - 1 ? "disabled" : ""}">
                    <button class="page-link" type="button" onclick="fetchDelegates(\${activePage + 1})" \${activePage >= totalPages - 1 ? "disabled" : ""}>
                        Next &raquo;
                    </button>
                </li>
            `;

            paginationControls.innerHTML = html;
            paginationWrapper.classList.remove("d-none");
        }

        // ==========================================
        // 6. Add Single Delegate Submission (@ModelAttribute)
        // ==========================================
        document.getElementById("addDelegateForm").addEventListener("submit", async function (event) {
            event.preventDefault();
            event.stopPropagation();

            const modalAlert = document.getElementById("modalFormAlert");
            modalAlert.classList.add("d-none");

            const nameValid = validateSingleField(document.getElementById("delegateName"));
            const emailValid = await checkDelegateEmailAvailability();
            const contactValid = await checkDelegateContactAvailability();
            const designationValid = validateSingleField(document.getElementById("delegateDesignation"));
            const empIdValid = validateSingleField(document.getElementById("delegateEmpId"));

            if (!nameValid || !emailValid || !contactValid || !designationValid || !empIdValid) {
                return;
            }

            const saveBtn = document.getElementById("saveDelegateBtn");
            const originalBtnHtml = saveBtn.innerHTML;
            saveBtn.disabled = true;
            saveBtn.innerHTML = `<span class="spinner-border spinner-border-sm me-2" role="status" aria-hidden="true"></span>Saving...`;

            const formParams = new URLSearchParams();
            formParams.append("name", document.getElementById("delegateName").value.trim());
            formParams.append("email", document.getElementById("delegateEmail").value.trim());
            formParams.append("contactNumber", document.getElementById("delegateContact").value.trim());
            formParams.append("designation", document.getElementById("delegateDesignation").value.trim());
            formParams.append("employmentId", document.getElementById("delegateEmpId").value.trim());

            try {
                const response = await fetch(API_ENDPOINTS.ADD_DELEGATE, {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/x-www-form-urlencoded",
                        "Accept": "application/json"
                    },
                    body: formParams.toString()
                });

                if (!response.ok) {
                    const errMsg = await extractErrorMessage(response, "Failed to save delegate.");
                    throw new Error(errMsg);
                }

                const result = await response.json();

                if (result.success === false) {
                    if (result.message && result.message.toLowerCase().includes("login")) {
                        showBannerAlert(result.message, "danger");
                        setTimeout(() => {
                            window.location.href = CONTEXT_PATH + "/company/login";
                        }, 1500);
                        return;
                    }
                    throw new Error(result.message || "Failed to save delegate.");
                }

                const modalEl = document.getElementById("addDelegateModal");
                bootstrap.Modal.getInstance(modalEl).hide();

                showToast(result.message || "Delegate added successfully", true);
                showBannerAlert(result.message || "Delegate added successfully", "success");
                await fetchDelegates(0);

            } catch (error) {
                modalAlert.textContent = error.message;
                modalAlert.classList.remove("d-none");
                showToast(error.message, false);
            } finally {
                saveBtn.disabled = false;
                saveBtn.innerHTML = originalBtnHtml;
            }
        });

        // ==========================================
        // 7. Upload Excel File Submission
        // ==========================================
        document.getElementById("uploadExcelForm").addEventListener("submit", async function (event) {
            event.preventDefault();
            event.stopPropagation();

            const fileInput = document.getElementById("excelFileInput");
            const file = fileInput.files[0];

            if (!file || !/\.(xls|xlsx)$/i.test(file.name)) {
                fileInput.setCustomValidity("Invalid file type");
            } else {
                fileInput.setCustomValidity("");
            }

            if (!validateSingleField(fileInput)) {
                return;
            }

            const uploadBtn = document.getElementById("uploadExcelBtn");
            const originalBtnHtml = uploadBtn.innerHTML;
            uploadBtn.disabled = true;
            uploadBtn.innerHTML = `<span class="spinner-border spinner-border-sm me-2" role="status" aria-hidden="true"></span>Uploading...`;

            const formData = new FormData();
            formData.append("file", file);

            try {
                const response = await fetch(API_ENDPOINTS.UPLOAD_EXCEL, {
                    method: "POST",
                    body: formData
                });

                if (!response.ok) {
                    const errMsg = await extractErrorMessage(response, "Excel upload failed.");
                    throw new Error(errMsg);
                }

                const data = await response.json();

                if (data.success === false) {
                    if (data.message && data.message.toLowerCase().includes("login")) {
                        showBannerAlert(data.message, "danger");
                        setTimeout(() => {
                            window.location.href = CONTEXT_PATH + "/company/login";
                        }, 1500);
                        return;
                    }
                    throw new Error(data.message || "Unable to upload delegates");
                }

                const countInfo = data.totalRecords !== undefined ? ` (\${data.totalRecords} records)` : "";
                const successMsg = (data.message || "Delegates uploaded successfully") + countInfo;

                const modalEl = document.getElementById("uploadExcelModal");
                bootstrap.Modal.getInstance(modalEl).hide();

                showToast(successMsg, true);
                showBannerAlert(successMsg, "success");
                await fetchDelegates(0);

            } catch (error) {
                showToast(error.message, false);
                showBannerAlert(error.message, "danger");
            } finally {
                uploadBtn.disabled = false;
                uploadBtn.innerHTML = originalBtnHtml;
            }
        });

        // ==========================================
        // 8. Row Action Handlers (View / Status Toggle)
        // ==========================================
        function viewDelegate(index) {
            const d = delegatesCache[index];
            if (!d) return;

            document.getElementById("viewName").textContent = d.name || d.delegateName || "-";
            document.getElementById("viewEmail").textContent = d.email || "-";
            document.getElementById("viewContact").textContent = d.contactNumber || "-";
            document.getElementById("viewDesignation").textContent = d.designation || "-";
            document.getElementById("viewEmpId").textContent = d.employmentId || "-";
            document.getElementById("viewStatus").textContent = (d.status || "ACTIVE").toUpperCase();

            bootstrap.Modal.getOrCreateInstance(document.getElementById("viewDelegateModal")).show();
        }

        async function changeDelegateStatus(index, newStatus) {
            const d = delegatesCache[index];
            if (!d) return;

            const delegateId = d.id ?? d.delegateId;
            if (!delegateId) {
                showToast("Delegate ID is missing in response DTO.", false);
                return;
            }

            const delegateName = d.name || d.delegateName || "this delegate";
            if (!confirm(`Set \${delegateName} as \${newStatus}?`)) {
                return;
            }

            const formParams = new URLSearchParams();
            formParams.append("delegateId", delegateId);
            formParams.append("status", newStatus);

            try {
                const response = await fetch(API_ENDPOINTS.CHANGE_STATUS, {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/x-www-form-urlencoded",
                        "Accept": "application/json"
                    },
                    body: formParams.toString()
                });

                if (!response.ok) {
                    const errMsg = await extractErrorMessage(response, "Failed to update delegate status.");
                    throw new Error(errMsg);
                }

                const result = await response.json();

                if (result.success === false) {
                    if (result.message && result.message.toLowerCase().includes("login")) {
                        showBannerAlert(result.message, "danger");
                        setTimeout(() => {
                            window.location.href = CONTEXT_PATH + "/company/login";
                        }, 1500);
                        return;
                    }
                    throw new Error(result.message || "Failed to update delegate status.");
                }

                showToast(result.message || "Delegate status updated successfully", true);
                await fetchDelegates(currentPage);

            } catch (error) {
                showToast(error.message, false);
                showBannerAlert(error.message, "danger");
            }
        }

        // ==========================================
        // 9. Response Parsing Helpers
        // ==========================================
        async function extractErrorMessage(response, fallback) {
            try {
                const contentType = response.headers.get("content-type") || "";
                if (contentType.includes("application/json")) {
                    const errJson = await response.json();
                    return errJson.message || errJson.error || fallback;
                }
                if (contentType.includes("text/html")) {
                    return `Server error (HTTP \${response.status}): Endpoint not found or unavailable.`;
                }
                const text = await response.text();
                return text || fallback;
            } catch (e) {
                return fallback;
            }
        }
    </script>
</body>
</html>