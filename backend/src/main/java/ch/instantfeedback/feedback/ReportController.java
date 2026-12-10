package ch.instantfeedback.feedback;

import ch.instantfeedback.account.AccountService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

/** Roles ANON and CONSUMER: report a public feedback. */
@Validated
@RestController
@RequestMapping("/api/v1/feedbacks/{feedbackId}/reports")
public class ReportController {

    public record ReportRequest(@NotNull ReportReason reason) {
    }

    private final ReportService service;
    private final AccountService accounts;

    public ReportController(ReportService service, AccountService accounts) {
        this.service = service;
        this.accounts = accounts;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void report(@PathVariable UUID feedbackId,
                       @RequestHeader(value = "Authorization", required = false) String authorization,
                       @RequestHeader(value = "X-Device-Id", required = false) @Size(max = 100) String deviceId,
                       @Valid @RequestBody ReportRequest request) {
        UUID userId = authorization == null ? null : accounts.requireUser(authorization);
        service.report(feedbackId, userId, deviceId, request.reason());
    }
}
