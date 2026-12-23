package com.xworkz.eventDeligation.controller;

import com.xworkz.eventDeligation.dto.*;
import com.xworkz.eventDeligation.service.CompanyService;
import com.xworkz.eventDeligation.service.DelegateService;
import com.xworkz.eventDeligation.service.EventRecipientService;
import com.xworkz.eventDeligation.service.EventService;
import com.xworkz.eventDeligation.utils.DelegateExcelService;
import org.springframework.beans.propertyeditors.StringTrimmerEditor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.validation.Valid;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
public class CompanyController {

    private final CompanyService companyService;
    private final DelegateService delegateService;
    private final DelegateExcelService delegateExcelService;
    private final EventService eventService;
    private final EventRecipientService eventRecipientService;

    public CompanyController(CompanyService companyService, DelegateService delegateService, DelegateExcelService delegateExcelService, EventService eventService, EventRecipientService eventRecipientService) {
        this.companyService = companyService;
        this.delegateService = delegateService;
        this.delegateExcelService = delegateExcelService;
        this.eventService = eventService;
        this.eventRecipientService = eventRecipientService;
    }

    @InitBinder
    public void initBinder(WebDataBinder binder) {
        binder.registerCustomEditor(
                String.class,
                new StringTrimmerEditor(true)
        );
    }

    @GetMapping("company/login")
    public String getCompanyLogin() {
        return "company/login";
    }

    @GetMapping("company/dashboard")
    public String companyDashboard(HttpServletResponse response,HttpSession session) {
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        if (session.getAttribute("companyId") == null) {
            return "redirect:/company/login";
        }

        return "company/companyDashboard";
    }

    @GetMapping("company/delegates")
    public String showDelegateManagementPage(HttpServletResponse response,HttpSession session) {
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        if (session.getAttribute("companyId") == null) {
            return "redirect:/company/login";
        }

        return "company/delegateManagement";
    }

    @GetMapping("company/events")
    public String showCompanyEvents(HttpServletResponse response, HttpSession session) {
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
        if (session.getAttribute("companyId") == null) {
            return "redirect:/company/login";
        }
        return "company/eventManagement";
    }

    @GetMapping("company/addEventPage")
    public String showAddEventPage(HttpServletResponse response, HttpSession session) {
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        if (session.getAttribute("companyId") == null) {
            return "redirect:/company/login";
        }

        return "company/addEvent";
    }

    @GetMapping("company/logout")
    public String companyLogout(HttpSession session) {

        session.invalidate();

        return "redirect:/company/login";
    }

    @GetMapping("company/update")
    public String getCompanyUpdatePage(@RequestParam("token") String token, Model model) {

        try {
            CompanyResponseDto company =
                    companyService.validateUpdateToken(token);

            model.addAttribute("company", company);
            model.addAttribute("token", token);

            return "company/updateCompany";

        } catch (IllegalArgumentException e) {
            model.addAttribute("error", e.getMessage());
            return "company/invalidUpdateLink";
        }
    }

    @PostMapping(value = "company/update", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public String updateCompany(@RequestParam("token") String token, @Valid @ModelAttribute CompanyUpdateDto requestDto, BindingResult bindingResult, Model model) {

        if (bindingResult.hasErrors()) {
            try {
                CompanyResponseDto company = companyService.validateUpdateToken(token);

                model.addAttribute("company", company);
                model.addAttribute("token", token);
                model.addAttribute("errors", bindingResult.getFieldErrors());

                return "company/updateCompany";

            } catch (IllegalArgumentException e) {
                model.addAttribute("error", e.getMessage());
                return "company/invalidUpdateLink";
            }
        }

        try {
            companyService.updateCompanyUsingToken(token, requestDto);
            model.addAttribute("success", "Company details updated successfully. Your details are under review.");
            return "company/updateSuccess";

        } catch (Exception e) {
            model.addAttribute("error", e.getMessage());

            try {
                CompanyResponseDto company = companyService.validateUpdateToken(token);
                model.addAttribute("company", company);
                model.addAttribute("token", token);
                return "company/updateCompany";

            } catch (IllegalArgumentException ex) {
                model.addAttribute("error", ex.getMessage());
                return "company/invalidUpdateLink";
            }
        }
    }

    @PostMapping("company/sendOtp")
    public ResponseEntity<String> sendCompanyOtp(@RequestParam String email) {
        try {
            companyService.sendCompanyLoginOtp(email);
            return ResponseEntity.ok("OTP sent successfully to your email");
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();  // Print actual error in Eclipse console
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Unable to send OTP: " + e.getMessage());
        }
    }


    @GetMapping("company/profile")
    public String companyProfile(HttpServletResponse response, HttpSession session, Model model) {
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            return "redirect:/company/login";
        }
        System.out.println("Profile Company ID: "
                + session.getAttribute("companyId"));
        CompanyResponseDto company = companyService.findById(companyId);

        if (company == null) {
            return "redirect:/company/login";
        }

        model.addAttribute("company", company);

        return "company/companyProfile";
    }

    @PostMapping("company/addDelegate")
    @ResponseBody
    public Map<String, Object> addDelegate(@Valid @ModelAttribute DelegateDto delegateDto, BindingResult bindingResult, HttpSession session) {
        Map<String, Object> response = new HashMap<>();
        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        if (bindingResult.hasErrors()) {
            response.put("success", false);
            response.put("message", bindingResult.getFieldError().getDefaultMessage());
            return response;
        }

        try {
            delegateService.saveDelegate(delegateDto, companyId);

            response.put("success", true);
            response.put("message", "Delegate added successfully");

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }
        return response;
    }

    @PostMapping("company/uploadDelegatesExcel")
    @ResponseBody
    public Map<String, Object> uploadDelegatesExcel(
            @RequestParam("file") MultipartFile file, HttpSession session) {

        Map<String, Object> response = new HashMap<>();
        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        if (file == null || file.isEmpty()) {
            response.put("success", false);
            response.put("message", "Please select an Excel file");
            return response;
        }

        try {
            String fileName = file.getOriginalFilename();

            if (fileName == null || !(fileName.toLowerCase().endsWith(".xlsx") || fileName.toLowerCase().endsWith(".xls"))) {

                throw new IllegalArgumentException("Only .xls and .xlsx files are allowed");
            }

            List<DelegateDto> delegates = delegateExcelService.readExcel(file);

            delegateService.saveDelegates(delegates, companyId);

            response.put("success", true);
            response.put("message", "Delegates uploaded successfully");
            response.put("totalRecords", delegates.size());

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            response.put("success", false);
            response.put("message", "Unable to upload delegates");
        }

        return response;
    }

    @GetMapping("company/getDelegates")
    @ResponseBody
    public Map<String, Object> getDelegates(
            @RequestParam(defaultValue = "0") int page,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        int size = 12;

        Map<String, Object> paginationData =
                delegateService.getDelegatesByCompanyId(companyId, page, size);

        response.put("success", true);
        response.putAll(paginationData);

        return response;
    }

    @GetMapping("company/checkDelegateEmail")
    @ResponseBody
    public Map<String, Object> checkDelegateEmail(
            @RequestParam String email) {

        Map<String, Object> response = new HashMap<>();

        boolean exists = delegateService.isDelegateEmailExists(email);

        response.put("exists", exists);
        response.put("available", !exists);

        return response;
    }


    @GetMapping("company/checkDelegateContact")
    @ResponseBody
    public Map<String, Object> checkDelegateContact(
            @RequestParam String contactNumber) {

        Map<String, Object> response = new HashMap<>();

        boolean exists =
                delegateService.isDelegateContactExists(contactNumber);

        response.put("exists", exists);
        response.put("available", !exists);

        return response;
    }

    @PostMapping("company/changeDelegateStatus")
    @ResponseBody
    public Map<String, Object> changeDelegateStatus(@RequestParam Integer delegateId, @RequestParam String status, HttpSession session) {

        Map<String, Object> response = new HashMap<>();
        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        try {
            boolean updated = delegateService.changeDelegateStatus(delegateId, companyId, status);

            if (updated) {
                response.put("success", true);
                response.put("message", "Delegate status updated successfully");
            } else {
                response.put("success", false);
                response.put("message", "Delegate not found");
            }

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }

        return response;
    }

    @PostMapping("company/saveEvent")
    @ResponseBody
    public Map<String, Object> saveEvent(
            @Valid @ModelAttribute EventDto eventDto,
            BindingResult bindingResult,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        // 1. Check company login
        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        // 2. Check DTO validation errors
        if (bindingResult.hasErrors()) {
            Map<String, String> errors = new HashMap<>();

            bindingResult.getFieldErrors().forEach(error ->
                    errors.put(error.getField(), error.getDefaultMessage())
            );

            response.put("success", false);
            response.put("errors", errors);
            return response;
        }

        try {

            // 3. Save event
            boolean saved = eventService.saveEvent(eventDto, companyId);

            if (saved) {
                response.put("success", true);
                response.put("message", "Event/Meeting created successfully");
            } else {
                response.put("success", false);
                response.put("message", "Unable to create Event/Meeting");
            }

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }

        return response;
    }

    @GetMapping("company/getEvents")
    @ResponseBody
    public Map<String, Object> getEvents(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "12") int size,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        if (page < 1 || size < 1) {
            response.put("success", false);
            response.put("message", "Invalid pagination values");
            return response;
        }

        // Prevent excessively large page sizes
        size = Math.min(size, 100);

        List<EventDto> events =
                eventService.getEventsByCompanyId(companyId, page, size);

        long totalRecords = eventService.countEventsByCompanyId(companyId);

        long totalPages = (long) Math.ceil((double) totalRecords / size);

        response.put("success", true);
        response.put("events", events);
        response.put("currentPage", page);
        response.put("pageSize", size);
        response.put("totalRecords", totalRecords);
        response.put("totalPages", totalPages);

        return response;
    }

    @PostMapping("company/updateEvent")
    @ResponseBody
    public Map<String, Object> updateEvent(
            @Valid @ModelAttribute EventDto eventDto,
            BindingResult bindingResult,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        if (bindingResult.hasErrors()) {
            Map<String, String> errors = new HashMap<>();

            bindingResult.getFieldErrors().forEach(error ->
                    errors.put(error.getField(), error.getDefaultMessage())
            );

            response.put("success", false);
            response.put("errors", errors);
            return response;
        }

        try {
            boolean updated = eventService.updateEvent(eventDto, companyId);

            if (updated) {
                response.put("success", true);
                response.put("message", "Event/Meeting updated successfully");
            } else {
                response.put("success", false);
                response.put("message", "Event not found or you are not authorized to update it");
            }

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }

        return response;
    }

    @GetMapping("company/editEventPage")
    public String showEditEventPage(
            @RequestParam("id") Integer eventId,
            HttpSession session,
            Model model) {

        Integer companyId = (Integer) session.getAttribute("companyId");
        if (companyId == null) {
            return "redirect:/company/login";
        }

        EventDto eventDto = eventService.getEventByIdAndCompanyId(eventId, companyId);
        if (eventDto == null) {
            return "redirect:/company/events";
        }

        model.addAttribute("event", eventDto);
        return "company/editEvent";
    }

    @PostMapping("company/cancelEvent")
    @ResponseBody
    public Map<String, Object> cancelEvent(
            @RequestParam Integer eventId,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        boolean cancelled = eventService.cancelEvent(eventId, companyId);

        if (cancelled) {
            response.put("success", true);
            response.put("message", "Event/Meeting cancelled successfully");
        } else {
            response.put("success", false);
            response.put("message", "Event not found or you are not authorized to cancel it");
        }

        return response;
    }

    @GetMapping("company/searchDelegatesForMeeting")
    @ResponseBody
    public Map<String, Object> searchDelegatesForMeeting(
            @RequestParam(defaultValue = "") String search,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "12") int size,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        if (page < 1 || size < 1) {
            response.put("success", false);
            response.put("message", "Invalid pagination values");
            return response;
        }

        size = Math.min(size, 100);
        search = search.trim();

        List<DelegateDto> delegates =
                delegateService.searchActiveDelegatesByCompanyId(
                        companyId, search, page, size);

        long totalRecords =
                delegateService.countActiveDelegatesByCompanyId(
                        companyId, search);

        long totalPages = (long) Math.ceil((double) totalRecords / size);

        response.put("success", true);
        response.put("delegates", delegates);
        response.put("search", search);
        response.put("currentPage", page);
        response.put("pageSize", size);
        response.put("totalRecords", totalRecords);
        response.put("totalPages", totalPages);

        return response;
    }

    @PostMapping("company/addMeetingRecipients")
    @ResponseBody
    public Map<String, Object> addMeetingRecipients(
            @RequestParam Integer eventId,
            @RequestParam List<Integer> delegateIds,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        try {
            boolean saved = eventRecipientService.addRecipients(
                    eventId, delegateIds, companyId);

            response.put("success", saved);
            response.put("message", "Meeting recipients added successfully");

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }

        return response;
    }

    @GetMapping("delegate/eventResponse")
    @ResponseBody
    public String eventResponse(
            @RequestParam String token,
            @RequestParam String response) {

        try {
            eventRecipientService.submitResponse(token, response);

            if ("ATTEND".equals(response)) {
                return "Thank you! Your attendance has been confirmed.";
            }

            return "Your response has been recorded. Thank you.";

        } catch (IllegalArgumentException e) {
            return e.getMessage();
        }
    }

    @PostMapping("company/sendInvitations")
    @ResponseBody
    public Map<String, Object> sendInvitations(
            @RequestParam Integer eventId,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        try {
            boolean sent = eventRecipientService.sendInvitations(
                    eventId, companyId);

            response.put("success", sent);
            response.put("message", sent
                    ? "Invitation emails sent successfully"
                    : "No new emails were sent");

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }

        return response;
    }

    @GetMapping("company/getMeetingRecipients")
    @ResponseBody
    public Map<String, Object> getMeetingRecipients(
            @RequestParam Integer eventId,
            HttpSession session) {

        Map<String, Object> response = new HashMap<>();

        Integer companyId = (Integer) session.getAttribute("companyId");

        if (companyId == null) {
            response.put("success", false);
            response.put("message", "Please login again");
            return response;
        }

        try {
            List<EventRecipientDto> recipients =
                    eventRecipientService.getRecipientDetails(eventId, companyId);

            response.put("success", true);
            response.put("recipients", recipients);

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }

        return response;
    }

    @GetMapping("company/meetingRecipientsPage")
    public String showMeetingRecipientsPage(
            @RequestParam Integer eventId,
            HttpSession session,
            Model model) {

        Integer companyId = (Integer) session.getAttribute("companyId");
        if (companyId == null) {
            return "redirect:/company/login";
        }

        model.addAttribute("eventId", eventId);
        return "delegate/meetingRecipients";
    }

}