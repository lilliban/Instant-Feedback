package ch.instantfeedback.feedback;

import ch.instantfeedback.account.AccountService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.UUID;

@Validated
@RestController
@RequestMapping("/api/v1/companies/{companyId}/feedbacks")
public class FeedbackController {

    private final FeedbackService service;
    private final AccountService accounts;

    public FeedbackController(FeedbackService service, AccountService accounts) {
        this.service = service;
        this.accounts = accounts;
    }

    @PostMapping
    public ResponseEntity<FeedbackResponse> submit(
            @PathVariable UUID companyId,
            @RequestHeader("Idempotency-Key") @NotBlank @Size(max = 100) String idempotencyKey,
            @RequestHeader(value = "Authorization", required = false) String authorization,
            @RequestHeader(value = "X-Device-Id", required = false) @Size(max = 100) String deviceId,
            @Valid @RequestBody FeedbackRequest request) {
        UUID userId = authorization == null ? null : accounts.requireUser(authorization);
        // Without an account the device id is the only way to apply the 24 hour rule.
        if (userId == null && (deviceId == null || deviceId.isBlank())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "X-Device-Id is required");
        }
        // A name is published only for a signed-in user who asked for it.
        String authorName = userId != null && Boolean.TRUE.equals(request.showName())
                ? accounts.get(userId).getDisplayName()
                : null;
        FeedbackResponse created = service.submit(companyId, idempotencyKey, request, userId, authorName,
                deviceId == null || deviceId.isBlank() ? null : deviceId);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @GetMapping
    public List<FeedbackResponse> list(@PathVariable UUID companyId) {
        return service.listForCompany(companyId);
    }
}
