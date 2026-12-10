<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Add Event / Meeting</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
</head>
<body class="bg-light d-flex flex-column min-vh-100">

    <jsp:include page="companyNavbar.jsp"/>

    <main class="container py-4 flex-grow-1" style="max-width: 820px;">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="mb-0 fw-bold">Add New Event / Meeting</h4>
            <a href="${pageContext.request.contextPath}/company/events" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-arrow-left me-1"></i> Back to Events
            </a>
        </div>

        <div class="card border-0 shadow-sm">
            <div class="card-body p-4">
                <div id="alertBox"></div>

                <form id="addEventForm" action="${pageContext.request.contextPath}/company/saveEvent" method="post" novalidate>
                    <div class="row g-3">
                        <div class="col-md-4">
                            <label for="type" class="form-label fw-semibold">Type *</label>
                            <select class="form-select" id="type" name="type" required>
                                <option value="" selected disabled>Select Type</option>
                                <option value="EVENT">EVENT (All Active Delegates)</option>
                                <option value="MEETING">MEETING (Selected Delegates)</option>
                            </select>
                            <div class="invalid-feedback" id="err-type">Please select Event or Meeting</div>
                        </div>

                        <div class="col-md-8">
                            <label for="eventName" class="form-label fw-semibold">Event / Meeting Name *</label>
                            <input type="text" class="form-control" id="eventName" name="eventName" minlength="3" maxlength="50" required>
                            <div class="invalid-feedback" id="err-eventName">Event name must be between 3 and 50 characters</div>
                        </div>

                        <div class="col-md-4">
                            <label for="eventDate" class="form-label fw-semibold">Event Date *</label>
                            <input type="date" class="form-control" id="eventDate" name="eventDate" required>
                            <div class="invalid-feedback" id="err-eventDate">Event date is required and cannot be in the past</div>
                        </div>

                        <div class="col-md-4">
                            <label for="startTime" class="form-label fw-semibold">Start Time *</label>
                            <input type="time" class="form-control" id="startTime" name="startTime" required>
                            <div class="invalid-feedback" id="err-startTime">Start time is required</div>
                        </div>

                        <div class="col-md-4">
                            <label for="endTime" class="form-label fw-semibold">End Time *</label>
                            <input type="time" class="form-control" id="endTime" name="endTime" required>
                            <div class="invalid-feedback" id="err-endTime">End time must be after start time</div>
                        </div>

                        <div class="col-md-6">
                            <label for="venue" class="form-label fw-semibold">Venue *</label>
                            <input type="text" class="form-control" id="venue" name="venue" minlength="5" maxlength="255" required>
                            <div class="invalid-feedback" id="err-venue">Venue must be between 5 and 255 characters</div>
                        </div>

                        <div class="col-md-6">
                            <label for="mapLink" class="form-label fw-semibold">Google Maps Link (Optional)</label>
                            <input type="url" class="form-control" id="mapLink" name="mapLink"
                                   pattern="^$|^https://(www\.)?(google\.[a-z.]+/maps|maps\.app\.goo\.gl)/.+$"
                                   placeholder="https://maps.app.goo.gl/...">
                            <div class="invalid-feedback" id="err-mapLink">Enter a valid Google Maps link</div>
                        </div>

                        <div class="col-12">
                            <label for="description" class="form-label fw-semibold">Description *</label>
                            <textarea class="form-control" id="description" name="description" rows="4" minlength="10" maxlength="1000" required></textarea>
                            <div class="invalid-feedback" id="err-description">Description must be between 10 and 1000 characters</div>
                        </div>
                    </div>

                    <div class="d-flex justify-content-end gap-2 mt-4 pt-3 border-top">
                        <a href="${pageContext.request.contextPath}/company/events" class="btn btn-outline-secondary px-4">Cancel</a>
                        <button type="submit" class="btn btn-primary px-4" id="saveBtn">
                            <i class="bi bi-check-lg me-1"></i> Save Event
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/common/footer.jsp" %>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        const CONTEXT_PATH = "${pageContext.request.contextPath}";
        const SAVE_EVENT_URL = CONTEXT_PATH + "/company/saveEvent";
        const EVENTS_PAGE_URL = CONTEXT_PATH + "/company/events";

        document.addEventListener("DOMContentLoaded", () => {
            const todayIso = new Date().toISOString().split("T")[0];
            document.getElementById("eventDate").min = todayIso;

            const form = document.getElementById("addEventForm");
            form.querySelectorAll("input, select, textarea").forEach(el => {
                el.addEventListener("input", () => {
                    validateField(el);
                    if (el.id === "startTime" && document.getElementById("endTime").value) {
                        validateField(document.getElementById("endTime"));
                    }
                });
                el.addEventListener("change", () => validateField(el));
            });
        });

        function validateField(el) {
            const val = el.value.trim();
            const min = el.getAttribute("minlength");

            if (el.required && val.length === 0) {
                el.setCustomValidity("This field is required.");
            } else if (min && val.length < parseInt(min, 10)) {
                el.setCustomValidity("Minimum length not met.");
            } else if (el.id === "endTime") {
                const start = document.getElementById("startTime").value;
                el.setCustomValidity(start && el.value && el.value <= start ? "End time must be after start time." : "");
            } else {
                el.setCustomValidity("");
            }

            if (el.checkValidity()) {
                el.classList.remove("is-invalid");
                el.classList.add("is-valid");
                return true;
            } else {
                el.classList.remove("is-valid");
                el.classList.add("is-invalid");
                return false;
            }
        }

        document.getElementById("addEventForm").addEventListener("submit", async function (e) {
            e.preventDefault();
            const form = e.target;
            document.getElementById("alertBox").innerHTML = "";

            let valid = true;
            form.querySelectorAll("input, select, textarea").forEach(el => {
                if (!validateField(el)) valid = false;
            });
            if (!valid) return;

            const btn = document.getElementById("saveBtn");
            btn.disabled = true;
            let redirecting = false;

            const params = new URLSearchParams();
            params.append("type", document.getElementById("type").value);
            params.append("eventName", document.getElementById("eventName").value.trim());
            params.append("eventDate", document.getElementById("eventDate").value);
            params.append("startTime", document.getElementById("startTime").value);
            params.append("endTime", document.getElementById("endTime").value);
            params.append("venue", document.getElementById("venue").value.trim());
            params.append("mapLink", document.getElementById("mapLink").value.trim());
            params.append("description", document.getElementById("description").value.trim());

            try {
                const res = await fetch(SAVE_EVENT_URL, {
                    method: "POST",
                    headers: { "Content-Type": "application/x-www-form-urlencoded" },
                    body: params.toString()
                });

                if (!res.ok) {
                    throw new Error(`HTTP \${res.status}: Failed to save event.`);
                }

                const data = await res.json();

                if (data.success === false) {
                    if (data.message && data.message.toLowerCase().includes("login")) {
                        showAlert(data.message, "danger");
                        setTimeout(() => window.location.href = CONTEXT_PATH + "/company/login", 1200);
                        return;
                    }

                    if (data.errors) {
                        Object.entries(data.errors).forEach(([field, msg]) => {
                            const input = form.querySelector(`[name="\${field}"]`);
                            const errDiv = document.getElementById(`err-\${field}`);
                            if (input) {
                                input.setCustomValidity(msg);
                                input.classList.remove("is-valid");
                                input.classList.add("is-invalid");
                            }
                            if (errDiv) errDiv.textContent = msg;
                        });
                        throw new Error("Please fix the highlighted validation errors.");
                    }

                    throw new Error(data.message || "Unable to create Event/Meeting");
                }

                redirecting = true;
                showAlert("Event/Meeting saved successfully! Redirecting to Events page...", "success");
                setTimeout(() => {
                    window.location.href = EVENTS_PAGE_URL;
                }, 7000);

            } catch (err) {
                showAlert(err.message, "danger");
            } finally {
                if (!redirecting) {
                    btn.disabled = false;
                }
            }
        });

        function showAlert(msg, type) {
            document.getElementById("alertBox").innerHTML = `
                <div class="alert alert-\${type} alert-dismissible fade show">
                    \${msg}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>`;
        }
    </script>
</body>
</html>