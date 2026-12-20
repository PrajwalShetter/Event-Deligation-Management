package com.xworkz.eventDeligation.restController;

import com.mysql.cj.protocol.x.XMessage;
import com.xworkz.eventDeligation.constants.CompanyReviewStatus;
import com.xworkz.eventDeligation.dto.CompanyRegistrationDto;
import com.xworkz.eventDeligation.dto.CompanyResponseDto;
import com.xworkz.eventDeligation.dto.ResponseDto;
import com.xworkz.eventDeligation.service.CompanyService;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import javax.validation.Valid;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/")
@Validated
public class CompanyRestController {

    private final CompanyService companyService;

    public CompanyRestController(CompanyService companyService) {
        this.companyService = companyService;
    }

    @PostMapping(value = "company/register", consumes = MediaType.MULTIPART_FORM_DATA_VALUE, produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<ResponseDto<CompanyResponseDto>> registerCompany(@Valid @ModelAttribute CompanyRegistrationDto requestDto) {

        CompanyResponseDto companyResponse = companyService.registerCompany(requestDto);
        ResponseDto<CompanyResponseDto> response = new ResponseDto<>(true, "Company registered successfully. Your details are under review.", companyResponse);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("checkCompanyEmail")
    @ResponseBody
    public String checkEmail(@RequestParam String email) {
        return companyService.existsByEmail(email) ? "Email already exists" : "Email available";
    }

    @GetMapping("checkCompanyPhone")
    @ResponseBody
    public String checkPhone(@RequestParam String phone) {
        return companyService.existsByPhone(phone) ? "Phone already exists" : "Phone available";
    }

    @GetMapping("checkCompanyGstin")
    @ResponseBody
    public String checkGstin(@RequestParam String gstin) {
        return companyService.existsByGstin(gstin) ? "GSTIN already exists" : "GSTIN available";
    }

    @GetMapping("checkCompanyLoginEmail")
    public ResponseEntity<Map<String, Object>> checkCompanyLoginEmail(
            @RequestParam String email) {

        Map<String, Object> response = new HashMap<>();

        CompanyResponseDto company = companyService.findByEmail(email);

        if (company == null) {

            response.put("exists", false);
            response.put("approved", false);
            response.put("message", "Company email not found");

            return ResponseEntity.ok(response);
        }

        boolean approved = CompanyReviewStatus.APPROVED.name().equals(company.getReviewStatus());

        response.put("exists", true);
        response.put("approved", approved);

        if (approved) {
            response.put("message", "Company approved. You can request OTP");
        } else {
            response.put("message", "Your company is not approved yet");
        }

        return ResponseEntity.ok(response);
    }

    @PostMapping("company/verifyOtp")
    @ResponseBody
    public Map<String, Object> verifyCompanyOtp(
            @RequestParam String email,
            @RequestParam String otp,
            HttpSession session,
            HttpServletRequest request) {

        Map<String, Object> response = new HashMap<>();

        try {
            companyService.verifyCompanyLoginOtp(email, otp);

            CompanyResponseDto company = companyService.findByEmail(email);

            // Create company login session
            session.setAttribute("companyId", company.getId());
            session.setAttribute("companyName", company.getCompanyName());

            response.put("success", true);
            response.put("redirectUrl", request.getContextPath() + "/company/dashboard");

        } catch (IllegalArgumentException e) {
            response.put("success", false);
            response.put("message", e.getMessage());
        }

        return response;
    }
}
