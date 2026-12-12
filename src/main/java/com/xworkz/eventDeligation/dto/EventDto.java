
package com.xworkz.eventDeligation.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;

import javax.validation.constraints.*;
import java.time.LocalDate;
import java.time.LocalTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class EventDto {

    private Integer id;

    @NotBlank(message = "Event name is required")
    @Size(min = 3, max = 50,
            message = "Event name must be between 3 and 50 characters")
    private String eventName;

    @NotBlank(message = "Description is required")
    @Size(min = 10, max = 1000,
            message = "Description must be between 10 and 1000 characters")
    private String description;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    @NotNull(message = "Event date is required")
    @FutureOrPresent(message = "Event date cannot be in the past")
    private LocalDate eventDate;

    @DateTimeFormat(pattern = "HH:mm")
    @NotNull(message = "Start time is required")
    private LocalTime startTime;

    @DateTimeFormat(pattern = "HH:mm")
    @NotNull(message = "End time is required")
    private LocalTime endTime;

    @NotBlank(message = "Venue is required")
    @Size(min = 5, max = 255,
            message = "Venue must be between 5 and 255 characters")
    private String venue;

    @Pattern(
            regexp = "^$|^https://(www\\.)?(google\\.[a-z.]+/maps|maps\\.app\\.goo\\.gl)/.+$",
            message = "Enter a valid Google Maps link"
    )
    private String mapLink;

    @NotBlank(message = "Event type is required")
    @Pattern(
            regexp = "EVENT|MEETING",
            message = "Type must be EVENT or MEETING"
    )
    private String type;
    private String status;
}
