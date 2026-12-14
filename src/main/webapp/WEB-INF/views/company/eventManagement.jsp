<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Events & Meetings</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
</head>
<body class="bg-light d-flex flex-column min-vh-100">

    <jsp:include page="companyNavbar.jsp"/>

    <main class="container py-4 flex-grow-1">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <div>
                <h4 class="mb-0 fw-bold">Events & Meetings</h4>
                <small class="text-muted" id="totalRecordsLabel">Total: 0</small>
            </div>
            <a href="${pageContext.request.contextPath}/company/addEventPage" class="btn btn-primary">
                <i class="bi bi-plus-lg me-1"></i> Add Event / Meeting
            </a>
        </div>

        <div id="alertBox"></div>

        <div class="card border-0 shadow-sm">
            <div class="table-responsive">
                <table class="table table-bordered table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>S.No</th>
                            <th>Type</th>
                            <th>Event Name</th>
                            <th>Date</th>
                            <th>Time</th>
                            <th>Venue</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="eventsTableBody">
                        <tr><td colspan="8" class="text-center py-4">Loading...</td></tr>
                    </tbody>
                </table>
            </div>

            <!-- 1-Based Pagination Footer -->
            <div id="paginationFooter" class="card-footer bg-white d-flex flex-wrap justify-content-between align-items-center gap-2 d-none">
                <small class="text-muted" id="paginationInfo">Page 1 of 1</small>
                <nav aria-label="Events pagination">
                    <ul class="pagination pagination-sm mb-0" id="paginationControls"></ul>
                </nav>
            </div>
        </div>
    </main>

<!-- Select Meeting Recipients Modal -->
<div class="modal fade" id="recipientModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-scrollable">
        <div class="modal-content">
            <div class="modal-header">
                <div>
                    <h5 class="modal-title mb-0">Select Meeting Delegates</h5>
                    <small class="text-muted" id="recipientEventInfo"></small>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>

            <div class="modal-body">
                <div id="recipientModalAlert" class="alert alert-danger d-none py-2 small"></div>

                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                    <div class="input-group" style="max-width: 360px;">
                        <span class="input-group-text"><i class="bi bi-search"></i></span>
                        <input type="text" class="form-control" id="delegateSearchInput"
                               placeholder="Search Emp ID, name, email, or designation...">
                        <button type="button" class="btn btn-outline-secondary" id="clearSearchBtn">Clear</button>
                    </div>
                    <span class="badge bg-primary" id="selectedCountBadge">0 Selected</span>
                </div>

                <div class="table-responsive">
                    <table class="table table-bordered table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th style="width: 45px;">
                                    <input type="checkbox" class="form-check-input" id="selectAllPageDelegates">
                                </th>
                                <th>Emp ID</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Designation</th>
                            </tr>
                        </thead>
                        <tbody id="delegatesTableBody">
                            <tr><td colspan="5" class="text-center py-3">Loading delegates...</td></tr>
                        </tbody>
                    </table>
                </div>

                <div id="delegatePaginationBar" class="d-flex flex-wrap justify-content-between align-items-center gap-2 mt-3 d-none">
                    <small class="text-muted" id="delegatePaginationInfo"></small>
                    <ul class="pagination pagination-sm mb-0" id="delegatePaginationControls"></ul>
                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                <button type="button" class="btn btn-success" id="saveRecipientsBtn">
                    <i class="bi bi-person-check me-1"></i> Save Recipients
                </button>
                <button type="button" class="btn btn-primary" id="sendSelectedMailBtn">
                    <i class="bi bi-envelope-paper me-1"></i> Send Mail
                </button>
            </div>
        </div>
    </div>
</div>
    <%@ include file="/WEB-INF/views/common/footer.jsp" %>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

              <script>
                          const CONTEXT_PATH = "${pageContext.request.contextPath}";
                          const GET_EVENTS_URL = CONTEXT_PATH + "/company/getEvents";
                          const CANCEL_EVENT_URL = CONTEXT_PATH + "/company/cancelEvent";
                          const GET_DELEGATES_URL = CONTEXT_PATH + "/company/getDelegates";
                          const ADD_RECIPIENTS_URL = CONTEXT_PATH + "/company/addMeetingRecipients";
                          const SEND_INVITATIONS_URL = CONTEXT_PATH + "/company/sendInvitations";

                          let activeRecipientEvent = null;
                          let currentDelegatesPage = 1;
                          const DELEGATES_PAGE_SIZE = 12;
                          let currentSearchTerm = "";
                          let loadedDelegatesList = [];
                          let allCompanyDelegatesCache = null; // Cached across all pages for full search
                          let selectedDelegateIds = new Set();
                          let savedRecipientsByEventId = new Map();
                          let recipientModalInstance = null;
                          let searchDebounceTimer = null;

                          let eventsList = [];
                          let currentPage = 1;
                          const PAGE_SIZE = 12;

                          document.addEventListener("DOMContentLoaded", () => {
                              loadEvents(1);
                          });

                          function getEventSelectionSet(eventId) {
                              const key = Number(eventId);
                              if (!savedRecipientsByEventId.has(key)) {
                                  savedRecipientsByEventId.set(key, new Set());
                              }
                              return savedRecipientsByEventId.get(key);
                          }

                          function normalizeDate(rawDate) {
                              if (!rawDate) return "";
                              if (Array.isArray(rawDate) && rawDate.length >= 3) {
                                  const [y, m, d] = rawDate;
                                  return `\${y}-\${String(m).padStart(2, "0")}-\${String(d).padStart(2, "0")}`;
                              }
                              return String(rawDate);
                          }

                          function normalizeTime(rawTime) {
                              if (!rawTime) return "";
                              if (Array.isArray(rawTime) && rawTime.length >= 2) {
                                  const [h, m] = rawTime;
                                  return `\${String(h).padStart(2, "0")}:\${String(m).padStart(2, "0")}`;
                              }
                              return String(rawTime).substring(0, 5);
                          }

                          function isExpired(ev) {
                              const dateStr = normalizeDate(ev.eventDate);
                              if (!dateStr) return false;
                              const endStr = normalizeTime(ev.endTime) || normalizeTime(ev.startTime) || "23:59";
                              const dt = new Date(`\${dateStr}T\${endStr}:00`);
                              return !isNaN(dt.getTime()) && new Date() > dt;
                          }

                          function isCancelled(ev) {
                              if (!ev) return false;
                              const raw = String(ev.status ?? ev.eventStatus ?? ev.state ?? "").trim().toUpperCase();
                              return raw === "CANCELLED" || raw === "CANCELED" || raw === "CANCLED" || ev.cancelled === true;
                          }

                          function isMeetingEvent(ev) {
                              return String(ev?.type || "").trim().toUpperCase() === "MEETING";
                          }

                          async function loadEvents(page = 1) {
                              currentPage = page;
                              const tbody = document.getElementById("eventsTableBody");
                              const footer = document.getElementById("paginationFooter");
                              tbody.innerHTML = `<tr><td colspan="8" class="text-center py-4">Loading...</td></tr>`;

                              try {
                                  const url = `\${GET_EVENTS_URL}?page=\${page}&size=\${PAGE_SIZE}`;
                                  const res = await fetch(url);

                                  if (!res.ok) {
                                      const errBody = await res.text();
                                      console.error("Server Error Response:", errBody);
                                      throw new Error(`HTTP \${res.status}: Failed to fetch events`);
                                  }

                                  const data = await res.json();

                                  if (data.success === false) {
                                      showAlert(data.message || "Please login again", "danger");
                                      if ((data.message || "").toLowerCase().includes("login")) {
                                          setTimeout(() => window.location.href = CONTEXT_PATH + "/company/login", 1200);
                                      }
                                      return;
                                  }

                                  eventsList = data.events || [];
                                  const activePage = data.currentPage || page;
                                  const pageSize = data.pageSize || PAGE_SIZE;
                                  const totalRecords = data.totalRecords ?? eventsList.length;
                                  const totalPages = data.totalPages || 1;

                                  document.getElementById("totalRecordsLabel").textContent = `Total: \${totalRecords}`;

                                  if (eventsList.length === 0) {
                                      tbody.innerHTML = `<tr><td colspan="8" class="text-center text-muted py-4">No events or meetings found.</td></tr>`;
                                      footer.classList.add("d-none");
                                      return;
                                  }

                                  const startOffset = (activePage - 1) * pageSize;

                                  tbody.innerHTML = eventsList.map((ev, idx) => {
                                      const serialNo = startOffset + idx + 1;
                                      const expired = isExpired(ev);
                                      const cancelled = isCancelled(ev);
                                      const locked = expired || cancelled;

                                      const statusBadge = cancelled
                                          ? '<span class="badge bg-danger">Cancelled</span>'
                                          : (expired
                                              ? '<span class="badge bg-secondary">Completed</span>'
                                              : '<span class="badge bg-success">Upcoming</span>');

                                      const dateStr = normalizeDate(ev.eventDate);
                                      const startStr = normalizeTime(ev.startTime);
                                      const endStr = normalizeTime(ev.endTime);

                                      const mapHtml = ev.mapLink
                                          ? `<a href="\${esc(ev.mapLink)}" target="_blank" title="Open Map" class="ms-1"><i class="bi bi-geo-alt-fill text-danger"></i></a>`
                                          : "";

                                      return `
                                          <tr class="\${locked ? "table-secondary text-muted" : ""}">
                                              <td>\${serialNo}</td>
                                              <td><span class="badge bg-info text-dark">\${esc(ev.type)}</span></td>
                                              <td class="fw-semibold">\${esc(ev.eventName)}</td>
                                              <td>\${esc(dateStr)}</td>
                                              <td>\${esc(startStr)} - \${esc(endStr)}</td>
                                              <td>\${esc(ev.venue)} \${mapHtml}</td>
                                              <td>\${statusBadge}</td>
                                              <td>
                                                  <button type="button" class="btn btn-sm btn-outline-success" \${locked ? "disabled" : ""} onclick="handleSendMailClick(\${idx}, this)">Send Mail</button>
                                                  <button type="button" class="btn btn-sm btn-outline-secondary" \${locked ? "disabled" : ""} onclick="goToEditEvent(\${idx})">Edit</button>
                                                  <button type="button" class="btn btn-sm btn-outline-danger" \${locked ? "disabled" : ""} onclick="cancelEvent(\${ev.id}, '\${esc(ev.eventName)}')">Cancel</button>
                                              </td>
                                          </tr>
                                      `;
                                  }).join("");

                                  renderPagination(activePage, totalPages, totalRecords, pageSize, eventsList.length);

                              } catch (e) {
                                  console.error("loadEvents error:", e);
                                  tbody.innerHTML = `<tr><td colspan="8" class="text-center text-danger py-3">Error loading events: \${esc(e.message)}</td></tr>`;
                              }
                          }

                          async function handleSendMailClick(eventIndex, btnEl) {
                              const ev = eventsList[eventIndex];
                              if (!ev || isExpired(ev) || isCancelled(ev)) return;

                              if (isMeetingEvent(ev)) {
                                  openRecipientModal(eventIndex);
                                  return;
                              }

                              // For EVENT type, send directly to all delegates
                              const confirmed = confirm(`Send invitation emails to all delegates for event "${ev.eventName}"?`);
                              if (!confirmed) return;

                              if (btnEl) btnEl.disabled = true;
                              try {
                                  await triggerSendInvitationsRequest(ev.id);
                              } catch (err) {
                                  showAlert(err.message || "Failed to send event invitations", "danger");
                              } finally {
                                  if (btnEl) btnEl.disabled = false;
                              }
                          }

                          async function triggerSendInvitationsRequest(eventId) {
                              const params = new URLSearchParams();
                              params.append("eventId", eventId);

                              const res = await fetch(SEND_INVITATIONS_URL, {
                                  method: "POST",
                                  headers: { "Content-Type": "application/x-www-form-urlencoded" },
                                  body: params.toString()
                              });

                              if (!res.ok) {
                                  throw new Error(`HTTP \${res.status}: Failed to send invitations`);
                              }

                              const data = await res.json();
                              if (data.success === false) {
                                  if ((data.message || "").toLowerCase().includes("login")) {
                                      setTimeout(() => window.location.href = CONTEXT_PATH + "/company/login", 1200);
                                  }
                                  throw new Error(data.message || "Unable to send invitations");
                              }

                              showAlert(data.message || "Invitation emails sent successfully", "success");
                              return data;
                          }

                          function renderPagination(activePage, totalPages, totalRecords, pageSize, currentCount) {
                              const footer = document.getElementById("paginationFooter");
                              const info = document.getElementById("paginationInfo");
                              const controls = document.getElementById("paginationControls");

                              const startItem = (activePage - 1) * pageSize + 1;
                              const endItem = (activePage - 1) * pageSize + currentCount;
                              info.textContent = `Showing \${startItem}–\${endItem} of \${totalRecords} (Page \${activePage} of \${totalPages})`;

                              if (totalPages <= 1) {
                                  controls.innerHTML = "";
                                  footer.classList.remove("d-none");
                                  return;
                              }

                              let html = `
                                  <li class="page-item \${activePage <= 1 ? "disabled" : ""}">
                                      <button class="page-link" type="button" onclick="loadEvents(\${activePage - 1})" \${activePage <= 1 ? "disabled" : ""}>Prev</button>
                                  </li>
                              `;

                              for (let i = 1; i <= totalPages; i++) {
                                  html += `
                                      <li class="page-item \${i === activePage ? "active" : ""}">
                                          <button class="page-link" type="button" onclick="loadEvents(\${i})">\${i}</button>
                                      </li>
                                  `;
                              }

                              html += `
                                  <li class="page-item \${activePage >= totalPages ? "disabled" : ""}">
                                      <button class="page-link" type="button" onclick="loadEvents(\${activePage + 1})" \${activePage >= totalPages ? "disabled" : ""}>Next</button>
                                  </li>
                              `;

                              controls.innerHTML = html;
                              footer.classList.remove("d-none");
                          }

                          function showAlert(msg, type) {
                              document.getElementById("alertBox").innerHTML = `
                                  <div class="alert alert-\${type} alert-dismissible fade show">
                                      \${esc(msg)}
                                      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                                  </div>`;
                          }

                          function esc(str) {
                              if (str === null || str === undefined) return "";
                              return String(str).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
                          }

                          function goToEditEvent(index) {
                              const ev = eventsList[index];
                              if (!ev || isExpired(ev) || isCancelled(ev)) return;
                              sessionStorage.setItem("editingEvent", JSON.stringify(ev));
                              window.location.href = `\${CONTEXT_PATH}/company/editEventPage?id=\${ev.id}`;
                          }

                          async function cancelEvent(eventId, eventName) {
                              if (!eventId) return;

                              const confirmed = confirm(`Are you sure you want to cancel "${eventName}"?`);
                              if (!confirmed) return;

                              try {
                                  const params = new URLSearchParams();
                                  params.append("eventId", eventId);

                                  const res = await fetch(CANCEL_EVENT_URL, {
                                      method: "POST",
                                      headers: { "Content-Type": "application/x-www-form-urlencoded" },
                                      body: params.toString()
                                  });

                                  if (!res.ok) {
                                      throw new Error(`HTTP \${res.status}: Failed to cancel event`);
                                  }

                                  const data = await res.json();

                                  if (data.success === false) {
                                      showAlert(data.message || "Unable to cancel event", "danger");
                                      if ((data.message || "").toLowerCase().includes("login")) {
                                          setTimeout(() => window.location.href = CONTEXT_PATH + "/company/login", 1200);
                                      }
                                      return;
                                  }

                                  showAlert(data.message || "Event/Meeting cancelled successfully", "success");
                                  await loadEvents(currentPage);

                              } catch (err) {
                                  showAlert(err.message || "Error cancelling event", "danger");
                              }
                          }

                          function initRecipientModalListeners() {
                              const modalEl = document.getElementById("recipientModal");
                              recipientModalInstance = new bootstrap.Modal(modalEl);

                              const searchInput = document.getElementById("delegateSearchInput");
                              searchInput.addEventListener("input", () => {
                                  clearTimeout(searchDebounceTimer);
                                  searchDebounceTimer = setTimeout(() => {
                                      currentSearchTerm = searchInput.value.trim();
                                      loadDelegatesForMeeting(1);
                                  }, 250);
                              });

                              document.getElementById("clearSearchBtn").addEventListener("click", () => {
                                  searchInput.value = "";
                                  currentSearchTerm = "";
                                  loadDelegatesForMeeting(1);
                              });

                              document.getElementById("selectAllPageDelegates").addEventListener("change", (e) => {
                                  if (!activeRecipientEvent) return;
                                  const selectedSet = getEventSelectionSet(activeRecipientEvent.id);
                                  const checked = e.target.checked;

                                  loadedDelegatesList.forEach(d => {
                                      const id = Number(d.id);
                                      if (checked) selectedSet.add(id);
                                      else selectedSet.delete(id);
                                  });

                                  selectedDelegateIds = selectedSet;
                                  renderDelegatesRows();
                                  updateSelectedCountBadge();
                              });

                              document.getElementById("saveRecipientsBtn").addEventListener("click", saveMeetingRecipients);
                              document.getElementById("sendSelectedMailBtn").addEventListener("click", sendSelectedRecipientsMail);
                          }

                          function openRecipientModal(eventIndex) {
                              const ev = eventsList[eventIndex];
                              if (!ev || isExpired(ev) || isCancelled(ev)) return;

                              if (!recipientModalInstance) {
                                  initRecipientModalListeners();
                              }

                              activeRecipientEvent = ev;
                              allCompanyDelegatesCache = null; // Refresh delegate list on open
                              selectedDelegateIds = getEventSelectionSet(ev.id);
                              currentSearchTerm = "";
                              document.getElementById("delegateSearchInput").value = "";
                              document.getElementById("recipientModalAlert").classList.add("d-none");
                              document.getElementById("recipientEventInfo").textContent =
                                  `\${ev.type || "MEETING"}: \${ev.eventName} (\${normalizeDate(ev.eventDate)})`;

                              updateSelectedCountBadge();
                              recipientModalInstance.show();
                              loadDelegatesForMeeting(1);
                          }

                          async function fetchDelegatesPageRaw(zeroBasedPage) {
                              const params = new URLSearchParams({ page: String(zeroBasedPage) });
                              const res = await fetch(`\${GET_DELEGATES_URL}?\${params.toString()}`);
                              if (!res.ok) {
                                  throw new Error(`HTTP \${res.status}: Failed to fetch delegates`);
                              }
                              const data = await res.json();
                              if (data.success === false) {
                                  if ((data.message || "").toLowerCase().includes("login")) {
                                      setTimeout(() => window.location.href = CONTEXT_PATH + "/company/login", 1200);
                                  }
                                  throw new Error(data.message || "Unable to load delegates");
                              }
                              return data;
                          }

                          async function ensureAllCompanyDelegatesLoaded() {
                              if (Array.isArray(allCompanyDelegatesCache)) {
                                  return allCompanyDelegatesCache;
                              }

                              const firstPage = await fetchDelegatesPageRaw(0);
                              const extractList = (d) => d.delegates || d.content || d.delegateList || d.list || [];

                              let combined = [...extractList(firstPage)];
                              const pageSize = Number(firstPage.pageSize || firstPage.size || DELEGATES_PAGE_SIZE);
                              const totalPages = Number(firstPage.totalPages || 1);

                              for (let p = 1; p < totalPages; p++) {
                                  const nextData = await fetchDelegatesPageRaw(p);
                                  combined = combined.concat(extractList(nextData));
                              }

                              allCompanyDelegatesCache = combined;
                              return allCompanyDelegatesCache;
                          }

                          async function loadDelegatesForMeeting(page = 1) {
                              currentDelegatesPage = page;
                              const tbody = document.getElementById("delegatesTableBody");
                              const pagBar = document.getElementById("delegatePaginationBar");
                              const modalAlert = document.getElementById("recipientModalAlert");
                              modalAlert.classList.add("d-none");

                              tbody.innerHTML = `<tr><td colspan="5" class="text-center py-3">Loading delegates...</td></tr>`;

                              try {
                                  const q = currentSearchTerm.toLowerCase();

                                  if (q) {
                                      // Search across ALL company delegates (beyond the 12 rows on page 0)
                                      const allDelegates = await ensureAllCompanyDelegatesLoaded();
                                      const matches = allDelegates.filter(d => {
                                          const emp = String(d.employmentId ?? d.employment_id ?? d.empId ?? "").toLowerCase();
                                          const nm = String(d.name ?? d.delegateName ?? "").toLowerCase();
                                          const em = String(d.email ?? "").toLowerCase();
                                          const desig = String(d.designation ?? "").toLowerCase();
                                          return emp.includes(q) || nm.includes(q) || em.includes(q) || desig.includes(q);
                                      });

                                      const totalRecords = matches.length;
                                      const totalPages = Math.max(1, Math.ceil(totalRecords / DELEGATES_PAGE_SIZE));
                                      const safePage = Math.min(Math.max(1, page), totalPages);
                                      const startIdx = (safePage - 1) * DELEGATES_PAGE_SIZE;

                                      currentDelegatesPage = safePage;
                                      loadedDelegatesList = matches.slice(startIdx, startIdx + DELEGATES_PAGE_SIZE);

                                      renderDelegatesRows();
                                      renderDelegatesPagination(safePage, totalPages, totalRecords, DELEGATES_PAGE_SIZE, loadedDelegatesList.length);
                                      pagBar.classList.toggle("d-none", totalRecords === 0);
                                      return;
                                  }

                                  // Default browsing: fetch 0-based page from /company/getDelegates
                                  const data = await fetchDelegatesPageRaw(Math.max(0, page - 1));
                                  loadedDelegatesList = data.delegates || data.content || data.delegateList || data.list || [];

                                  const pageSize = Number(data.pageSize || data.size || DELEGATES_PAGE_SIZE);
                                  const totalRecords = Number(data.totalRecords ?? data.totalElements ?? loadedDelegatesList.length);
                                  const totalPages = Number(data.totalPages || Math.max(1, Math.ceil(totalRecords / pageSize)));

                                  renderDelegatesRows();
                                  renderDelegatesPagination(page, totalPages, totalRecords, pageSize, loadedDelegatesList.length);
                                  pagBar.classList.toggle("d-none", totalRecords === 0);

                              } catch (err) {
                                  modalAlert.textContent = err.message;
                                  modalAlert.classList.remove("d-none");
                                  tbody.innerHTML = `<tr><td colspan="5" class="text-center text-danger py-3">\${esc(err.message)}</td></tr>`;
                              }
                          }

                          function renderDelegatesRows() {
                              const tbody = document.getElementById("delegatesTableBody");
                              const selectAllEl = document.getElementById("selectAllPageDelegates");
                              const selectedSet = activeRecipientEvent ? getEventSelectionSet(activeRecipientEvent.id) : new Set();

                              if (loadedDelegatesList.length === 0) {
                                  selectAllEl.checked = false;
                                  tbody.innerHTML = `<tr><td colspan="5" class="text-center text-muted py-3">No matching delegates found.</td></tr>`;
                                  return;
                              }

                              const allOnPageSelected = loadedDelegatesList.every(d => selectedSet.has(Number(d.id)));
                              selectAllEl.checked = allOnPageSelected;

                              tbody.innerHTML = loadedDelegatesList.map(d => {
                                  const id = Number(d.id);
                                  const isChecked = selectedSet.has(id);
                                  const empId = d.employmentId ?? d.employment_id ?? d.empId ?? "";
                                  const name = d.name ?? d.delegateName ?? d.fullName ?? "";
                                  const email = d.email ?? "";
                                  const designation = d.designation ?? "";

                                  return `
                                      <tr>
                                          <td>
                                              <input type="checkbox" class="form-check-input delegate-checkbox"
                                                     data-id="\${id}" \${isChecked ? "checked" : ""}
                                                     onchange="toggleDelegateSelection(\${id}, this.checked)">
                                          </td>
                                          <td>\${esc(empId)}</td>
                                          <td class="fw-semibold">\${esc(name)}</td>
                                          <td>\${esc(email)}</td>
                                          <td>\${esc(designation)}</td>
                                      </tr>
                                  `;
                              }).join("");
                          }

                          function toggleDelegateSelection(delegateId, checked) {
                              if (!activeRecipientEvent) return;
                              const selectedSet = getEventSelectionSet(activeRecipientEvent.id);
                              const id = Number(delegateId);

                              if (checked) selectedSet.add(id);
                              else selectedSet.delete(id);

                              selectedDelegateIds = selectedSet;
                              updateSelectedCountBadge();

                              const allOnPageSelected = loadedDelegatesList.length > 0 &&
                                  loadedDelegatesList.every(d => selectedSet.has(Number(d.id)));
                              document.getElementById("selectAllPageDelegates").checked = allOnPageSelected;
                          }

                          function updateSelectedCountBadge() {
                              const count = activeRecipientEvent ? getEventSelectionSet(activeRecipientEvent.id).size : 0;
                              document.getElementById("selectedCountBadge").textContent = `\${count} Selected`;
                          }

                          function renderDelegatesPagination(activePage, totalPages, totalRecords, pageSize, currentCount) {
                              const info = document.getElementById("delegatePaginationInfo");
                              const controls = document.getElementById("delegatePaginationControls");

                              const startItem = (activePage - 1) * pageSize + 1;
                              const endItem = (activePage - 1) * pageSize + currentCount;
                              info.textContent = `Showing \${startItem}–\${endItem} of \${totalRecords} (Page \${activePage} of \${totalPages})`;

                              if (totalPages <= 1) {
                                  controls.innerHTML = "";
                                  return;
                              }

                              let html = `
                                  <li class="page-item \${activePage <= 1 ? "disabled" : ""}">
                                      <button class="page-link" type="button" onclick="loadDelegatesForMeeting(\${activePage - 1})" \${activePage <= 1 ? "disabled" : ""}>Prev</button>
                                  </li>
                              `;

                              for (let i = 1; i <= totalPages; i++) {
                                  html += `
                                      <li class="page-item \${i === activePage ? "active" : ""}">
                                          <button class="page-link" type="button" onclick="loadDelegatesForMeeting(\${i})">\${i}</button>
                                      </li>
                                  `;
                              }

                              html += `
                                  <li class="page-item \${activePage >= totalPages ? "disabled" : ""}">
                                      <button class="page-link" type="button" onclick="loadDelegatesForMeeting(\${activePage + 1})" \${activePage >= totalPages ? "disabled" : ""}>Next</button>
                                  </li>
                              `;

                              controls.innerHTML = html;
                          }

                          async function saveMeetingRecipients() {
                              const modalAlert = document.getElementById("recipientModalAlert");
                              modalAlert.classList.add("d-none");

                              if (!activeRecipientEvent || !activeRecipientEvent.id) {
                                  modalAlert.textContent = "No meeting selected.";
                                  modalAlert.classList.remove("d-none");
                                  return;
                              }

                              const selectedSet = getEventSelectionSet(activeRecipientEvent.id);
                              if (selectedSet.size === 0) {
                                  modalAlert.textContent = "Please select at least one delegate.";
                                  modalAlert.classList.remove("d-none");
                                  return;
                              }

                              const btn = document.getElementById("saveRecipientsBtn");
                              btn.disabled = true;

                              try {
                                  const params = new URLSearchParams();
                                  params.append("eventId", activeRecipientEvent.id);
                                  selectedSet.forEach(id => params.append("delegateIds", id));

                                  const res = await fetch(ADD_RECIPIENTS_URL, {
                                      method: "POST",
                                      headers: { "Content-Type": "application/x-www-form-urlencoded" },
                                      body: params.toString()
                                  });

                                  if (!res.ok) {
                                      throw new Error(`HTTP \${res.status}: Failed to save recipients`);
                                  }

                                  const data = await res.json();
                                  if (data.success === false) {
                                      throw new Error(data.message || "Unable to add recipients");
                                  }

                                  showAlert(data.message || "Meeting recipients added successfully", "success");

                              } catch (err) {
                                  modalAlert.textContent = err.message;
                                  modalAlert.classList.remove("d-none");
                              } finally {
                                  btn.disabled = false;
                              }
                          }

                          async function sendSelectedRecipientsMail() {
                              const modalAlert = document.getElementById("recipientModalAlert");
                              modalAlert.classList.add("d-none");

                              if (!activeRecipientEvent || !activeRecipientEvent.id) {
                                  modalAlert.textContent = "No meeting selected.";
                                  modalAlert.classList.remove("d-none");
                                  return;
                              }

                              const selectedSet = getEventSelectionSet(activeRecipientEvent.id);
                              if (selectedSet.size === 0) {
                                  modalAlert.textContent = "Please select at least one delegate before sending mail.";
                                  modalAlert.classList.remove("d-none");
                                  return;
                              }

                              const saveBtn = document.getElementById("saveRecipientsBtn");
                              const sendBtn = document.getElementById("sendSelectedMailBtn");
                              if (saveBtn) saveBtn.disabled = true;
                              if (sendBtn) sendBtn.disabled = true;

                              try {
                                  // Save selected recipients first so sendInvitations finds them for this meeting
                                  const params = new URLSearchParams();
                                  params.append("eventId", activeRecipientEvent.id);
                                  selectedSet.forEach(id => params.append("delegateIds", id));

                                  const saveRes = await fetch(ADD_RECIPIENTS_URL, {
                                      method: "POST",
                                      headers: { "Content-Type": "application/x-www-form-urlencoded" },
                                      body: params.toString()
                                  });

                                  if (!saveRes.ok) {
                                      throw new Error(`HTTP \${saveRes.status}: Failed to save recipients`);
                                  }

                                  const saveData = await saveRes.json();
                                  if (saveData.success === false) {
                                      throw new Error(saveData.message || "Unable to save recipients");
                                  }

                                  await triggerSendInvitationsRequest(activeRecipientEvent.id);
                                  recipientModalInstance.hide();

                              } catch (err) {
                                  modalAlert.textContent = err.message;
                                  modalAlert.classList.remove("d-none");
                              } finally {
                                  if (saveBtn) saveBtn.disabled = false;
                                  if (sendBtn) sendBtn.disabled = false;
                              }
                          }
                      </script>
</body>
</html>