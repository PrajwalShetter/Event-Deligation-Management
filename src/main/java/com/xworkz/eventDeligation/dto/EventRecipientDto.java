package com.xworkz.eventDeligation.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class EventRecipientDto {

    private Integer id;
    private String delegateName;
    private String email;
    private String employmentId;
    private String emailStatus;
    private String responseStatus;
}