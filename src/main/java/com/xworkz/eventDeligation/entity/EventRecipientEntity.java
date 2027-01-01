package com.xworkz.eventDeligation.entity;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import javax.persistence.*;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(
        name = "event_recipient_table",
        uniqueConstraints = {
                @UniqueConstraint(
                        columnNames = {"event_id", "delegate_id"}
                )
        }
)
public class EventRecipientEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "event_id", nullable = false)
    private EventEntity event;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "delegate_id", nullable = false)
    private DelegateEntity delegate;

    @Column(name = "email_status", nullable = false)
    private String emailStatus = "PENDING";

    @Column(name = "response_status", nullable = false)
    private String responseStatus = "NO_RESPONSE";

    @Column(name = "sent_date")
    private LocalDateTime sentDate;

    @Column(name = "response_token", unique = true, length = 36)
    private String responseToken;
}